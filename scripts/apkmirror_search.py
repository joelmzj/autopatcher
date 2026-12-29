#!/usr/bin/env python3
# apkmirror_search.py
#
# Extrae enlaces de APKMirror a partir del HTML recibido por stdin.

import sys
import re
import json
import html as html_module
import urllib.parse
from collections import Counter

BASE_SITE = "https://www.apkmirror.com"
WINDOW_BYTES = 2500


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _abs_url(url: str) -> str:
    if url.startswith("http"):
        return url
    return urllib.parse.urljoin(BASE_SITE, url)


def _unescape(s: str) -> str:
    return html_module.unescape(s)


def _clean_text(s: str) -> str:
    return re.sub(r'<[^>]+>', '', s).strip()


def _es_universal(c: dict) -> bool:
    a = c["arch"].lower()
    return "universal" in a or "noarch" in a


def _extract_version(clean: str) -> str:
    """
    Extrae la versión del texto del enlace.
    Soporta formatos como:
      - "App Name 88800 (8.8.8)" -> "8.8.8"
      - "App Name (2.0.3-rc0)" -> "2.0.3-rc0"
      - "App Name 5.3" -> "5.3"
    """
    # 1. Buscar si hay paréntesis al final (ej. "(8.8.8)")
    m_paren = re.search(r'\(([^)]+)\)\s*$', clean)
    if m_paren:
        ver = m_paren.group(1).strip()
    else:
        # 2. Si no hay paréntesis, buscar el primer número con formato de versión
        m2 = re.search(r'(\d+\.\d+.*)$', clean)
        if m2:
            ver = m2.group(1).strip()
        else:
            # 3. Fallback: última palabra
            ver = clean.split()[-1]

    # 🔧 FIX: strip channel suffix de APKMirror ("4.1.1278 beta" -> "4.1.1278").
    # Solo strippea cuando el sufijo va SEPARADO POR ESPACIO (canal APKMirror).
    # NO afecta a versiones como "2.0.3-rc0" (sufijo pegado con guion, parte
    # legítima de la versión).
    ver = re.sub(
        r'\s+(beta|alpha|dev|secondary|release|rc)\s*$',
        '', ver, flags=re.IGNORECASE
    ).strip()

    return ver


# ---------------------------------------------------------------------------
# Paso 1: parsear una variante desde la página de release
# ---------------------------------------------------------------------------

def _parse_variant(html: str, match) -> dict:
    url = _abs_url(match.group(1))
    window = html[match.end():match.end() + WINDOW_BYTES]

    tipo = "APK"
    m = re.search(r'class="apkm-badge[^"]*"[^>]*>\s*(BUNDLE|APK)\s*<', window)
    if m:
        tipo = m.group(1)
    elif re.search(r'class="apkm-badge[^"]*"[^>]*>\s*\d+\s*S\s*<', window):
        tipo = "BUNDLE"

    splits = 0
    m = re.search(r'class="apkm-badge[^"]*"[^>]*>\s*(\d+)\s*S\s*<', window)
    if m:
        splits = int(m.group(1))

    celdas = re.findall(r'class="[^"]*dowrap"[^>]*>([^<]+)</div>', window)
    arch        = celdas[0].strip() if len(celdas) > 0 else ""
    min_android = celdas[1].strip() if len(celdas) > 1 else ""
    dpi         = celdas[2].strip() if len(celdas) > 2 else ""

    vc = ""
    m = re.search(r'class="colorLightBlack"[^>]*>\s*(\d{5,})\s*<', window)
    if m:
        vc = m.group(1)

    return {
        "url":         url,
        "tipo":        tipo,
        "splits":      splits,
        "arch":        arch,
        "min_android": min_android,
        "dpi":         dpi,
        "vc":          vc,
    }


# ---------------------------------------------------------------------------
# Filtro por arquitectura
# ---------------------------------------------------------------------------

def _arch_pasa(variant_arch: str, target_arch: str) -> bool:
    if not target_arch:
        return True
    va = variant_arch.lower()
    ta = target_arch.lower()
    if "universal" in va or "noarch" in va:
        return True
    return ta in va


# ---------------------------------------------------------------------------
# Selección de la mejor variante
# ---------------------------------------------------------------------------

def _elegir_mejor(candidatos: list, use_vc_priority: bool = False, prefer_specific: bool = False):
    """
    Elige la mejor variante entre las candidatas.

    prefer_specific=False (default):
        Prioriza universal. Orden: APK-universal > BUNDLE-universal > APK > BUNDLE.
        Comportamiento histórico del pipeline.

    prefer_specific=True:
        Prioriza arquitecturas específicas (no-universal). Orden: APK-no-univ
        > BUNDLE-no-univ > APK-univ > BUNDLE-univ. Universal queda como último
        recurso. Útil para apps como Deezer, cuyos parches fallan si el APK
        contiene armeabi-v7a (el universal la incluye).
    """
    if not candidatos:
        return None

    if prefer_specific:
        grupo = [c for c in candidatos if c["tipo"] == "APK"      and not _es_universal(c)]
        if not grupo:
            grupo = [c for c in candidatos if c["tipo"] == "BUNDLE" and not _es_universal(c)]
        if not grupo:
            grupo = [c for c in candidatos if c["tipo"] == "APK"      and _es_universal(c)]
        if not grupo:
            grupo = [c for c in candidatos if c["tipo"] == "BUNDLE" and _es_universal(c)]
    else:
        grupo = [c for c in candidatos if c["tipo"] == "APK"      and _es_universal(c)]
        if not grupo:
            grupo = [c for c in candidatos if c["tipo"] == "BUNDLE" and _es_universal(c)]
        if not grupo:
            grupo = [c for c in candidatos if c["tipo"] == "APK"]
        if not grupo:
            grupo = [c for c in candidatos if c["tipo"] == "BUNDLE"]

    if not grupo:
        return None

    if use_vc_priority:
        grupo.sort(key=lambda c: (int(c["vc"] or 0), -c["splits"]), reverse=True)
        return grupo[0]

    nodpi = [c for c in grupo if c["dpi"].lower() == "nodpi"]
    if nodpi:
        grupo = nodpi
    else:
        dpi480 = [c for c in grupo if c["dpi"].lower() == "480dpi"]
        if dpi480:
            grupo = dpi480
        else:
            con480 = [c for c in grupo if "480" in c["dpi"]]
            if con480:
                grupo = con480

    grupo.sort(key=lambda c: c["splits"])
    min_splits = grupo[0]["splits"]
    grupo = [c for c in grupo if c["splits"] == min_splits]

    grupo.sort(key=lambda c: int(c["vc"] or 0), reverse=True)
    return grupo[0]


# ---------------------------------------------------------------------------
# Modo: variant
# ---------------------------------------------------------------------------

def cmd_variant():
    arch = sys.argv[2] if len(sys.argv) > 2 else ""

    priority_vcs = set()
    if len(sys.argv) > 3 and sys.argv[3]:
        priority_vcs = set(v.strip() for v in sys.argv[3].split(",") if v.strip())

    fallback_arch = sys.argv[4] if len(sys.argv) > 4 else ""

    # 🔧 prefer_specific: "true"/"false" (default "false" = comportamiento actual)
    prefer_specific = (sys.argv[5] if len(sys.argv) > 5 else "").strip().lower() == "true"

    html = sys.stdin.read()
    if not html:
        print("ERROR: HTML vacío en stdin", file=sys.stderr)
        sys.exit(1)

    matches = list(re.finditer(r'href="([^"]*-android-apk-download/)"', html))
    if not matches:
        print("ERROR: no se encontraron variantes en el HTML", file=sys.stderr)
        sys.exit(1)

    variantes = [_parse_variant(html, m) for m in matches]

    print(f"INFO: {len(variantes)} variantes encontradas", file=sys.stderr)
    for v in variantes:
        print(
            f"  - {v['tipo']:6} arch={v['arch']:22} "
            f"dpi={v['dpi']:14} splits={v['splits']:2} "
            f"vc={v['vc']:12} {v['url']}",
            file=sys.stderr,
        )

    if prefer_specific:
        print("INFO: prefer_specific=true (priorizando variantes no-universal)", file=sys.stderr)

    pasan = [v for v in variantes if _arch_pasa(v["arch"], arch)]

    if not pasan and fallback_arch:
        print(f"WARN: No se encontró variante para '{arch}'. Aplicando fallback a '{fallback_arch}'...", file=sys.stderr)
        pasan = [v for v in variantes if _arch_pasa(v["arch"], fallback_arch)]

    if priority_vcs:
        con_vc = [v for v in pasan if v["vc"] in priority_vcs]
        if con_vc:
            print(f"INFO: {len(con_vc)} variantes con vc permitido", file=sys.stderr)
            pasan = con_vc
        else:
            print(f"WARN: whitelist de {len(priority_vcs)} codes no coincide con ninguna variante", file=sys.stderr)
            vcs_presentes = sorted(set(v["vc"] or "?" for v in pasan))
            print(f"WARN: vcs presentes en el HTML: {', '.join(vcs_presentes)}", file=sys.stderr)
            print(f"WARN: whitelist buscada: {', '.join(sorted(priority_vcs))}", file=sys.stderr)
    else:
        print("INFO: sin whitelist, sin filtro por versionCode", file=sys.stderr)

    if not pasan:
        print(f"ERROR: ninguna variante sirve para arch='{arch}' ni fallback='{fallback_arch}'", file=sys.stderr)
        sys.exit(1)

    mejor = _elegir_mejor(pasan, use_vc_priority=bool(priority_vcs), prefer_specific=prefer_specific)
    if not mejor:
        print("ERROR: no se pudo elegir variante", file=sys.stderr)
        sys.exit(1)

    print(f"INFO: elegida {mejor['tipo']} arch={mejor['arch']} dpi={mejor['dpi']} splits={mejor['splits']} vc={mejor['vc']}", file=sys.stderr)
    # Imprime URL y arquitectura real separadas por tabulación para el script de Bash
    print(f"{mejor['url']}\t{mejor['arch']}")


# ---------------------------------------------------------------------------
# Modo: download
# ---------------------------------------------------------------------------

def _extract_download_url(html: str):
    for attrs in re.findall(r'<a\b([^>]*)>', html):
        if "downloadButton" not in attrs:
            continue
        m = re.search(r'href="([^"]+)"', attrs)
        if m:
            return _abs_url(_unescape(m.group(1)))

    m = re.search(r'href="([^"]*/download/\?key=[^"]+)"', html)
    if m:
        return _abs_url(_unescape(m.group(1)))

    m = re.search(r'href="([^"]*\?key=[^"]+)"', html)
    if m:
        return _abs_url(_unescape(m.group(1)))

    return None


def cmd_download():
    html = sys.stdin.read()
    if not html:
        print("ERROR: HTML vacío en stdin", file=sys.stderr)
        sys.exit(1)

    url = _extract_download_url(html)
    if not url:
        print("ERROR: no se encontró el botón de descarga", file=sys.stderr)
        sys.exit(1)

    print(f"INFO: botón de descarga: {url}", file=sys.stderr)
    print(url)


# ---------------------------------------------------------------------------
# Modo: final
# ---------------------------------------------------------------------------

def _extract_final_url(html: str):
    for attrs in re.findall(r'<a\b([^>]*)>', html):
        if 'id="download-link"' not in attrs:
            continue
        m = re.search(r'href="([^"]+)"', attrs)
        if m:
            return _abs_url(_unescape(m.group(1)))

    m = re.search(r'href="([^"]*download\.php\?id=[^"]+)"', html)
    if m:
        return _abs_url(_unescape(m.group(1)))

    m = re.search(r'href="([^"]*/wp-content/themes/APKMirror/[^"]+)"', html)
    if m:
        return _abs_url(_unescape(m.group(1)))

    return None


def cmd_final():
    html = sys.stdin.read()
    if not html:
        print("ERROR: HTML vacío en stdin", file=sys.stderr)
        sys.exit(1)

    url = _extract_final_url(html)
    if not url:
        print("ERROR: no se encontró el enlace final", file=sys.stderr)
        sys.exit(1)

    print(f"INFO: enlace final: {url}", file=sys.stderr)
    print(url)


# ---------------------------------------------------------------------------
# Modo: uploads
# ---------------------------------------------------------------------------

def cmd_uploads():
    html = sys.stdin.read()
    if not html:
        print("ERROR: HTML vacío en stdin", file=sys.stderr)
        sys.exit(1)

    m = re.search(r'href="([^"]*uploads/\?appcategory=[^"]+)"', html)
    if not m:
        print("ERROR: no se encontró 'uploads/?appcategory=' en el HTML", file=sys.stderr)
        sys.exit(1)

    url = _abs_url(_unescape(m.group(1)))
    print(f"INFO: URL de uploads: {url}", file=sys.stderr)
    print(url)


# ---------------------------------------------------------------------------
# Modo: list
# ---------------------------------------------------------------------------

def cmd_list():
    allow_all = (sys.argv[2].lower() == "true") if len(sys.argv) > 2 else False

    # 🔧 FIX BUG 2: arg opcional 3 = expected_slug (app_slug esperado).
    # Si se pasa, filtramos anchors por ese slug (determinista).
    # Si no se pasa (o está vacío), caemos a "slug mayoritario" (robusto).
    # Los anchors de "related apps" (CapCut, Play Store, Messenger, GSF...) que
    # APKMirror incluye en las páginas de uploads tienen otro slug y se descartan.
    expected_slug = sys.argv[3].strip() if len(sys.argv) > 3 else ""

    html = sys.stdin.read()
    if not html:
        print("ERROR: HTML vacío en stdin", file=sys.stderr)
        sys.exit(1)

    print(f"DEBUG: HTML de uploads = {len(html)} bytes", file=sys.stderr)

    content = html
    m = re.search(r'(?:id="primary"|class="[^"]*listWidget[^"]*")(.*)', html, re.DOTALL)
    if m:
        content = m.group(1)
    print(f"DEBUG: content tras filtro primary = {len(content)} bytes", file=sys.stderr)

    all_anchors = re.findall(r'<a\b([^>]*)>(.*?)</a>', content, re.DOTALL)
    print(f"DEBUG: {len(all_anchors)} anchors totales", file=sys.stderr)

    # 🔧 FIX BUG 2 — paso 1: parsear anchors y clasificar por app_slug.
    # URL típica de release: /apk/{dev}/{slug}/{slug-or-variant}-{ver}-release/
    anchors_with_slug = []
    slug_counter = Counter()
    for attrs, text in all_anchors:
        if "fontBlack" not in attrs:
            continue
        href_m = re.search(r'href="([^"]*-release/)"', attrs)
        if not href_m:
            continue
        href = href_m.group(1)
        slug_m = re.search(r'/apk/[^/]+/([^/]+)/', href)
        slug = slug_m.group(1) if slug_m else ""
        if slug:
            slug_counter[slug] += 1
        anchors_with_slug.append((slug, href, text))

    # Elegir target_slug:
    #   - Si el caller pasó expected_slug → usarlo (determinista)
    #   - Si no → usar el mayoritario (red de seguridad)
    if expected_slug:
        target_slug = expected_slug
        slug_source = "arg"
    elif slug_counter:
        target_slug = slug_counter.most_common(1)[0][0]
        slug_source = "mayoría"
    else:
        target_slug = ""
        slug_source = "ninguno"

    if slug_counter:
        top3 = slug_counter.most_common(3)
        top3_str = ", ".join(f"{s}={c}" for s, c in top3)
        print(f"DEBUG: slugs detectados (top3): {top3_str}", file=sys.stderr)
    if target_slug:
        print(f"DEBUG: slug objetivo: {target_slug} (fuente: {slug_source})", file=sys.stderr)

    # 🔧 FIX BUG 2 — paso 2: filtrar por slug + dedup + extraer versión
    seen = set()
    out = []
    filtered_by_slug = 0
    for slug, href, text in anchors_with_slug:
        if target_slug and slug and slug != target_slug:
            filtered_by_slug += 1
            continue

        clean = _clean_text(text)
        if not clean:
            continue
        low = clean.lower()
        if not allow_all and any(k in low for k in ("beta", "alpha", "secondary")):
            continue

        ver = _extract_version(clean)

        if ver and ver not in seen:
            seen.add(ver)
            full_url = _abs_url(_unescape(href))
            out.append(f"{ver}\t{full_url}")

    if filtered_by_slug > 0:
        print(f"DEBUG: anchors descartados por slug distinto = {filtered_by_slug}", file=sys.stderr)
    print(f"DEBUG: versiones únicas = {len(out)}", file=sys.stderr)
    for line in out[:5]:
        print(f"DEBUG   {line}", file=sys.stderr)

    if out:
        print("\n".join(out))
        sys.exit(0)
    sys.exit(1)


# ---------------------------------------------------------------------------
# Modo: next
# ---------------------------------------------------------------------------

def cmd_next():
    html = sys.stdin.read()
    if not html:
        print("ERROR: HTML vacío en stdin", file=sys.stderr)
        sys.exit(1)

    patterns = [
        r'<a[^>]*class="[^"]*(?:nextpostslink|next)[^"]*"[^>]*href="([^"]+)"',
        r'<a[^>]*href="([^"]+)"[^>]*class="[^"]*(?:nextpostslink|next)[^"]*"',
        r'<a[^>]*rel="next"[^>]*href="([^"]+)"',
        r'<a[^>]*href="([^"]+)"[^>]*rel="next"',
    ]

    for pat in patterns:
        matches = list(re.finditer(pat, html))
        if matches:
            for m in matches:
                url = _abs_url(_unescape(m.group(1)))
                if "/uploads/page/" in url or "/page/" in url:
                    print(f"INFO: siguiente página: {url}", file=sys.stderr)
                    print(url)
                    sys.exit(0)

    print("INFO: no hay más páginas (no se encontró botón 'Next')", file=sys.stderr)
    sys.exit(1)


# ---------------------------------------------------------------------------
# Modo: versioncodes
# ---------------------------------------------------------------------------

def cmd_versioncodes():
    if len(sys.argv) < 5:
        print("Uso: versioncodes <package> <version> <arch>", file=sys.stderr)
        sys.exit(1)

    target_pkg = sys.argv[2]
    target_ver = sys.argv[3]
    raw_arch = sys.argv[4].lower()

    arch_variants = set()
    # Dividimos por '+' para soportar arquitecturas combinadas (Android TV)
    for a in raw_arch.split("+"):
        a = a.strip()
        arch_variants.update({
            a,
            a.replace("-", "_"),
            a.replace("-", ""),
            a.replace("-", "").upper(),
            a.replace("-", "_").upper(),
        })
        if a == "arm64-v8a":
            arch_variants.update({"arm64", "ARM64", "ARM64_V8A", "arm64_v8a", "ARM64V8A"})
        elif a == "armeabi-v7a":
            arch_variants.update({"arm", "ARM", "ARMEABI_V7A", "armeabi_v7a"})
        elif a == "x86_64":
            arch_variants.update({"x64", "X64", "X86_64", "x86_64"})
        elif a == "x86":
            arch_variants.update({"x86", "X86"})

    raw = sys.stdin.read()
    if not raw:
        sys.exit(1)

    try:
        data = json.loads(raw)
    except Exception as e:
        print(f"ERROR: JSON inválido: {e}", file=sys.stderr)
        sys.exit(1)

    if isinstance(data, list):
        patches = data
    elif isinstance(data, dict):
        patches = data.get("patches", [])
    else:
        sys.exit(1)

    codes = set()

    def _from_dict(vcs_dict):
        for k, v in vcs_dict.items():
            if k.upper() in {x.upper() for x in arch_variants}:
                if v is not None:
                    codes.add(str(v))

    def _from_versioncodes(vcs):
        if vcs is None:
            return
        if isinstance(vcs, dict):
            _from_dict(vcs)
        elif isinstance(vcs, list):
            for v in vcs:
                if v is not None:
                    codes.add(str(v))
        elif isinstance(vcs, (str, int)):
            s = str(vcs)
            if "," in s:
                for part in s.split(","):
                    part = part.strip()
                    if part.isdigit():
                        codes.add(part)
            elif s.isdigit():
                codes.add(s)

    def _from_description(desc):
        if not desc or not isinstance(desc, str):
            return
        for m in re.finditer(r'\b(\d{8,10})\b', desc):
            codes.add(m.group(1))

    def _process_target(tgt):
        if not isinstance(tgt, dict):
            return
        tgt_ver = tgt.get("version")
        if tgt_ver and tgt_ver != target_ver:
            return
        _from_versioncodes(tgt.get("versionCodes"))
        _from_description(tgt.get("description"))
        _from_versioncodes(tgt.get("versionCode"))

    def _process_compatibility(comp):
        if not isinstance(comp, dict):
            return
        pkg = comp.get("packageName") or comp.get("name")
        if pkg != target_pkg:
            return
        _from_versioncodes(comp.get("versionCodes"))
        _from_description(comp.get("description"))
        for tgt in comp.get("targets", []) or []:
            _process_target(tgt)

    def _process_compatible_packages(cp):
        if isinstance(cp, list):
            for entry in cp:
                if not isinstance(entry, dict):
                    continue
                pkg = entry.get("packageName") or entry.get("name")
                if pkg != target_pkg:
                    continue
                _from_versioncodes(entry.get("versionCodes"))
                _from_description(entry.get("description"))
                for tgt in entry.get("targets", []) or []:
                    _process_target(tgt)

    for patch in patches:
        if not isinstance(patch, dict):
            continue
        for comp in patch.get("compatibility", []) or []:
            _process_compatibility(comp)
        _process_compatible_packages(patch.get("compatiblePackages"))
        _from_versioncodes(patch.get("versionCodes"))
        _from_description(patch.get("description"))

    if codes:
        print(",".join(sorted(codes, key=lambda x: int(x))))
        sys.exit(0)
    sys.exit(1)


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    if len(sys.argv) < 2:
        print("Uso: apkmirror_search.py <modo> [args...]", file=sys.stderr)
        sys.exit(1)

    modo = sys.argv[1]

    if modo == "variant":
        cmd_variant()
    elif modo == "download":
        cmd_download()
    elif modo == "final":
        cmd_final()
    elif modo == "uploads":
        cmd_uploads()
    elif modo == "list":
        cmd_list()
    elif modo == "next":
        cmd_next()
    elif modo == "versioncodes":
        cmd_versioncodes()
    else:
        print(f"ERROR: modo desconocido '{modo}'", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()