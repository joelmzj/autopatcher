#!/usr/bin/env bash
# utils.sh - Núcleo central de utilidades y cargador modular

MODULE_TEMPLATE_DIR="module"
CWD=$(pwd)
TEMP_DIR="temp"
BIN_DIR="bin"
BUILD_DIR="build"
DL_SRCS=("cache_repo" "direct" "github" "archive" "apkmirror")
BUILD_JSON_FILE="build.json"

if [ -z "${GITHUB_TOKEN-}" ] && command -v gh >/dev/null 2>&1; then
    GITHUB_TOKEN=$(gh auth token 2>/dev/null || true)
fi
if [ "${GITHUB_TOKEN-}" ]; then GH_HEADER="Authorization: token ${GITHUB_TOKEN}"; else GH_HEADER=; fi
NEXT_VER_CODE=${NEXT_VER_CODE:-$(date +'%Y%m%d%H')}
OS=$(uname -o)
DEFAULT_UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36"

RVB_KEYSTORE="${RVB_KEYSTORE-}"
RVB_KEYSTORE_PASS="${RVB_KEYSTORE_PASS-}"
RVB_KEY_ALIAS="${RVB_KEY_ALIAS-}"

require_signing_identity() {
    local bad=0 v
    for v in RVB_KEYSTORE RVB_KEYSTORE_PASS RVB_KEY_ALIAS; do
        if [ -z "${!v-}" ]; then epr "$v is not set"; bad=1; fi
    done
    if [ -n "${RVB_KEYSTORE-}" ] && [ ! -f "$RVB_KEYSTORE" ]; then epr "keystore not found: $RVB_KEYSTORE"; bad=1; fi
    if [ -n "${RVB_KEYSTORE_PASS-}" ] && [[ "$RVB_KEYSTORE_PASS" =~ [^0-9A-Za-z] ]]; then
        epr "RVB_KEYSTORE_PASS must be alphanumeric"
        bad=1
    fi
    if [ -n "${RVB_KEY_ALIAS-}" ] && [[ "$RVB_KEY_ALIAS" =~ [^0-9A-Za-z_.-] ]]; then
        epr "RVB_KEY_ALIAS contains invalid characters"
        bad=1
    fi
    if [ "$bad" -ne 0 ]; then
        epr "no usable signing identity"
        return 1
    fi
    return 0
}

declare -gA __PREBUILTS_CACHE__
declare -g __PREBUILTS_RESULT=""
declare -gA __PATCHES_LIST_CACHE__
declare -gA __PATCH_VER_CACHE__
declare -gA __PKG_VERS_CACHE__
declare -gA __DL_RESP_CACHE__
declare -g __APKMIRROR_RESP__=""
declare -g __APKMIRROR_CAT__=""
declare -g __APKMIRROR_EXAMPLE_URL__=""

# 🔧 FALLBACK VERSIONES: contexto para whitelist por candidata
# Seteadas por build.sh antes de llamar a dl_apkmirror.
declare -g __DL_APKMIRROR_PKG__=""
declare -g __DL_APKMIRROR_JSON__=""
declare -g __DL_APKMIRROR_RAW_JSON__=""

# ==============================================================================
# CARGADOR MODULAR DE SUBSCRIPTS
# ==============================================================================

load_module() {
    local module_path="$1"
    if [ -f "$module_path" ]; then
        source "$module_path"
    else
        echo "FATAL: Módulo requerido no encontrado en $module_path" >&2
        exit 1
    fi
}

load_module "${CWD}/scripts/patch_manager.sh"
load_module "${CWD}/scripts/morphe_cli.sh"
load_module "${CWD}/scripts/cf_get.sh"


# ==============================================================================
# UTILIDADES DE CONFIGURACIÓN TOML
# ==============================================================================

toml_file_to_json() {
    local f="$1"
    if [ ! -f "$f" ]; then return 1; fi
    if [[ "$f" == *.toml ]]; then
        local res=""
        if command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1; then
            local py_bin="python3"
            command -v python3 >/dev/null 2>&1 || py_bin="python"
            res=$("$py_bin" - << 'EOF' "$f" 2>&1
import json, sys, traceback
filename = sys.argv[1]
data = None
try:
    import toml
    with open(filename, 'r', encoding='utf-8') as f_in:
        data = toml.load(f_in)
except Exception as e:
    sys.stderr.write(f"PYTHON_TOML_ERROR: {e}\n")
    traceback.print_exc(file=sys.stderr)
    sys.exit(1)
if data is not None:
    print(json.dumps(data))
else:
    sys.exit(1)
EOF
            )
            local py_exit=$?
            if [ $py_exit -eq 0 ] && [ -n "$res" ]; then
                echo "$res"
                return 0
            else
                echo "[-] Salida de error de Python:" >&2
                echo "$res" >&2
            fi
        fi
        abort "Failed to parse $f using Python"
    elif [[ "$f" == *.json ]]; then
        cat "$f"
    else
        abort "config extension not supported: $f"
    fi
}

toml_prep() {
    if [ ! -f "$1" ]; then return 1; fi
    __TOML__=$(toml_file_to_json "$1") || abort "failed to parse config file: $1"
}
toml_get_table_names() { jq -r -e 'to_entries[] | select(.value | type == "object") | .key' <<<"$__TOML__" | tr -d '\r'; }
toml_get_table_main() { jq -r -e 'to_entries | map(select(.value | type != "object")) | from_entries' <<<"$__TOML__"; }
toml_get_table() { jq -r -e ".\"${1}\"" <<<"$__TOML__"; }
toml_get() {
    local op quote_placeholder=$'\001'
    op=$(jq -r ".\"${2}\" | values" <<<"$1")
    if [ "$op" ]; then
        op="${op#"${op%%[![:space:]]*}"}"
        op="${op%"${op##*[![:space:]]}"}"
        op=${op//\\\'/$quote_placeholder}
        op=${op//"''"/$quote_placeholder}
        op=${op//"'"/'"'}
        op=${op//$quote_placeholder/$'\''}
        echo "$op"
    else return 1; fi
}


# ==============================================================================
# LOGS Y GESTIÓN DE ERRORES
# ==============================================================================

pr() { echo >&2 -e "\033[0;32m[+] ${1}\033[0m"; }
epr() {
    echo >&2 -e "\033[0;31m[-] ${1}\033[0m"
    if [ "${GITHUB_REPOSITORY-}" ]; then echo >&2 -e "::error::utils.sh [-] ${1}\n"; fi
}
wpr() {
    echo >&2 -e "\033[0;33m[!] ${1}\033[0m"
    if [ "${GITHUB_REPOSITORY-}" ]; then echo >&2 -e "::warning::utils.sh [!] ${1}\n"; fi
}
abort() {
    epr "ABORT: ${1-}"
    if [ "${RVB_CHILD-}" = 1 ]; then
        trap - SIGTERM SIGINT EXIT
        exit 1
    fi
    rm -rf ./${TEMP_DIR}/*tmp.* ./${TEMP_DIR}/*/*tmp.* ./${TEMP_DIR}/*-temporary-files ./${TEMP_DIR}/*.apk-temporary-files ./*-temporary-files
    trap - SIGTERM SIGINT EXIT
    exit 1
}


# ==============================================================================
# ENTORNO JAVA Y PETICIONES HTTP
# ==============================================================================

java() {
    local -a java_env=(PATH="$PATH" HOME="$HOME" LANG="${LANG:-en_US.UTF-8}")
    [ -n "${XDG_DATA_HOME:-}" ] && java_env+=(XDG_DATA_HOME="$XDG_DATA_HOME")
    [ -n "${GITHUB_TOKEN:-}" ]  && java_env+=(GITHUB_TOKEN="$GITHUB_TOKEN")
    [ -n "${GH_TOKEN:-}" ]      && java_env+=(GH_TOKEN="$GH_TOKEN")
    [ -n "${JAVA_HOME:-}" ]     && java_env+=(JAVA_HOME="$JAVA_HOME")
    env -i "${java_env[@]}" java --enable-native-access=ALL-UNNAMED "$@";
}

source_release_api_base() {
    local host=${1,,} src=$2 encoded
    case "$host" in
        github) echo "https://api.github.com/repos/${src}/releases" ;;
        gitlab)
            encoded=$(jq -nr --arg v "$src" '$v | @uri')
            echo "https://gitlab.com/api/v4/projects/${encoded}/releases"
            ;;
        *) return 1 ;;
    esac
}

source_release_list_url() {
    local host=${1,,} src=$2 base
    base=$(source_release_api_base "$host" "$src") || return 1
    case "$host" in
    *) echo "${base}?per_page=100" ;;
    esac
}

source_release_pick_from_list() {
    local host=${1,,} mode=$2
    case "$host" in
        github)
            if [ "$mode" = beta ] || [ "$mode" = dev ]; then
                jq -e -c 'map(select(.prerelease == true and .draft != true and .tag_name != null and .tag_name != "")) | sort_by(.published_at // .created_at // "") | reverse | .[0] // empty'
            else
                jq -e -c 'map(select(.prerelease != true and .draft != true and .tag_name != null and .tag_name != "")) | sort_by(.published_at // .created_at // "") | reverse | .[0] // empty'
            fi
            ;;
        gitlab)
            if [ "$mode" = beta ] || [ "$mode" = dev ]; then
                jq -e -c 'map(select(.tag_name != null and .tag_name != "" and (.tag_name | test("(?i)(dev|alpha|beta|rc)")))) | sort_by(.released_at // .created_at // "") | reverse | .[0] // empty'
            else
                jq -e -c 'map(select(.tag_name != null and .tag_name != "" and (.tag_name | test("(?i)(dev|alpha|beta|rc)") | not))) | sort_by(.released_at // .created_at // "") | reverse | .[0] // empty'
            fi
            ;;
        *) return 1 ;;
    esac
}

# ==============================================================================
# DESCARGA DE APKs DESDE RELEASES DE GITHUB / GITLAB
# ==============================================================================
dl_from_release_page() {
    local url="$1"
    local output="$2"
    local arch="${3:-arm64-v8a}"
    local asset_pattern="${4:-}"

    mkdir -p "$(dirname "$output")"

    if [[ "$url" =~ \.apk(\?|$) ]]; then
        pr "  Descarga directa: $url"
        if [[ "$url" == *github.com/* ]]; then
            gh_req "$url" "$output" >/dev/null || return 1
        else
            req "$url" "$output" >/dev/null || return 1
        fi
        [ -s "$output" ]
        return $?
    fi

    local host path
    if [[ "$url" =~ ^https://github\.com/([^/]+)/([^/]+)/releases/?$ ]]; then
        host="github"
        path="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
    elif [[ "$url" =~ ^https://gitlab\.com/(.+?)/-/releases/?$ ]]; then
        host="gitlab"
        path="${BASH_REMATCH[1]}"
    else
        epr "URL de releases no reconocida: $url"
        return 1
    fi

    local list_url resp release_json
    list_url=$(source_release_list_url "$host" "$path") || return 1
    resp=$(source_release_req "$host" "$list_url" -) || return 1
    release_json=$(source_release_pick_from_list "$host" stable <<<"$resp")

    if [ -z "$release_json" ] || [ "$release_json" = "null" ]; then
        epr "No hay releases en $host/$path"
        return 1
    fi

    local arch_regex
    case "${arch,,}" in
        arm64-v8a)   arch_regex="arm64|armv8|aarch64|arm[-_]?v?8" ;;
        armeabi-v7a) arch_regex="armv7|armeabi|arm[-_]?v?7" ;;
        x86_64)      arch_regex="x86_64|x64" ;;
        x86)         arch_regex="x86" ;;
        *)           arch_regex="${arch,,}" ;;
    esac

    local asset_url
    case "$host" in
        github)
            asset_url=$(echo "$release_json" | jq -r --arg re "$arch_regex" --arg pat "$asset_pattern" '
                [.assets[]? | select(.name | endswith(".apk"))
                | select(if $pat != "" then (.name | contains($pat)) else true end)
                | {url: .browser_download_url, prio: (
                    if (.name | ascii_downcase | test($re)) then 0
                    elif (.name | ascii_downcase | contains("universal")) then 1
                    else 2 end
                )}]
                | sort_by(.prio)
                | .[0].url // empty
            ')
            ;;
        gitlab)
            asset_url=$(echo "$release_json" | jq -r --arg re "$arch_regex" --arg pat "$asset_pattern" '
                [.assets.links[]? | select(.name | endswith(".apk"))
                | select(if $pat != "" then (.name | contains($pat)) else true end)
                | {url: .direct_asset_url, prio: (
                    if (.name | ascii_downcase | test($re)) then 0
                    elif (.name | ascii_downcase | contains("universal")) then 1
                    else 2 end
                )}]
                | sort_by(.prio)
                | .[0].url // empty
            ')
            ;;
    esac

    if [ -z "$asset_url" ] || [ "$asset_url" = "null" ]; then
        epr "No hay assets .apk en el release de $host/$path"
        return 1
    fi

    pr "  Asset elegido: $asset_url"

    if [ "$host" = "github" ]; then
        gh_req "$asset_url" "$output" >/dev/null || return 1
    else
        req "$asset_url" "$output" >/dev/null || return 1
    fi

    [ -s "$output" ]
}

get_apkeditor() {
    if [ -f "$TEMP_DIR/apkeditor.jar" ]; then return 0; fi
    local api_resp dl_url
    api_resp=$(gh_req "https://api.github.com/repos/REAndroid/APKEditor/releases/latest" -) || true
    dl_url=$(echo "$api_resp" | jq -r '.assets[]? | select(.name | endswith(".jar")) | .browser_download_url' | head -1) || true
    if [ -z "$dl_url" ] || [ "$dl_url" = "null" ]; then
        dl_url="https://github.com/REAndroid/APKEditor/releases/download/V1.4.9/APKEditor-1.4.9.jar"
    fi
    gh_req "$dl_url" "$TEMP_DIR/apkeditor.jar" >/dev/null || return 1
}

set_prebuilts() {
    APKSIGNER="${BIN_DIR}/apksigner.jar"
    local arch
    arch=$(uname -m)
    if [ "$arch" = aarch64 ]; then arch=arm64; elif [ "${arch:0:5}" = "armv7" ]; then arch=arm; fi
    HTMLQ="${BIN_DIR}/htmlq/htmlq-${arch}"
    if [ ! -x "$HTMLQ" ] && command -v htmlq >/dev/null 2>&1; then HTMLQ="htmlq"; fi
    AAPT2="${BIN_DIR}/aapt2/aapt2-${arch}"
    if [ ! -x "$AAPT2" ] && command -v aapt2 >/dev/null 2>&1; then AAPT2="aapt2"; fi
    TOML="${BIN_DIR}/toml/tq-${arch}"
    if [ ! -x "$TOML" ] && command -v tq >/dev/null 2>&1; then TOML="tq"; fi

    local sdk_root="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
    if [ -n "$sdk_root" ] && [ -d "$sdk_root/build-tools" ]; then
        local latest_bt
        latest_bt=$(ls -1d "$sdk_root"/build-tools/* 2>/dev/null | sort -V | tail -1)
        if [ -n "$latest_bt" ] && [ -f "$latest_bt/lib/apksigner.jar" ]; then
            APKSIGNER="$latest_bt/lib/apksigner.jar"
        fi
        if [ ! -x "$AAPT2" ] && [ -n "$latest_bt" ] && [ -x "$latest_bt/aapt2" ]; then
            AAPT2="$latest_bt/aapt2"
        fi
    fi
}

_req() {
    local ip="$1" op="$2"
    shift 2
    local dlp="$op"
    local _req_lock=""
    if [ "$op" != - ]; then
        if [ -f "$op" ]; then return; fi
        if command -v flock >/dev/null 2>&1; then
            mkdir -p "${TEMP_DIR}/dllocks"
            exec 204>"${TEMP_DIR}/dllocks/$(tr -cs 'a-zA-Z0-9._-' '_' <<<"$op").lock"
            flock -x 204
            _req_lock=1
            if [ -f "$op" ]; then exec 204>&-; return 0; fi
        fi
        dlp="$(dirname "$op")/tmp.$(basename "$op")"
        if [ -f "$dlp" ]; then
            local wait_c=0
            while [ -f "$dlp" ] && [ $wait_c -lt 300 ]; do 
                sleep 1
                wait_c=$((wait_c+1))
            done
            if [ -f "$op" ]; then return 0; fi
        fi
    fi
    if ! curl -L -c "$TEMP_DIR/cookie.txt" -b "$TEMP_DIR/cookie.txt" \
        --connect-timeout 10 --retry 1 --max-time "${RVB_DL_MAX_TIME:-1800}" \
        --speed-limit 1024 --speed-time 120 \
        --fail -s -S "$@" "$ip" -o "$dlp"; then
        epr "Request failed: $ip"
        if [ "$dlp" != - ]; then rm -f "$dlp"; fi
        if [ -n "$_req_lock" ]; then exec 204>&-; fi
        return 1
    fi
    if [ "$dlp" != - ]; then
        mv -f "$dlp" "$op"
    fi
    if [ -n "$_req_lock" ]; then exec 204>&-; fi
}
req() { _req "$1" "$2" -H "User-Agent: ${DEFAULT_UA}"; }
gh_req() { _req "$1" "$2" -H "$GH_HEADER"; }


# ==============================================================================
# INTEGRACIÓN EXCLUSIVA DE APKMIRROR
# ==============================================================================

get_apkmirror_resp() {
    local url="${1}"
    if [ -n "${__DL_RESP_CACHE__["apkmirror_resp_$url"]:-}" ]; then
        __APKMIRROR_RESP__="${__DL_RESP_CACHE__["apkmirror_resp_$url"]}"
        __APKMIRROR_CAT__="${__DL_RESP_CACHE__["apkmirror_cat_$url"]}"
        return 0
    fi

    local html
    html=$(_cf_get "${url}") || return 1
    if [ -z "$html" ]; then
        epr "Respuesta vacía de APKMirror para: $url"
        return 1
    fi

    __APKMIRROR_RESP__="$html"
    local clean_url="${url%/}"
    __APKMIRROR_CAT__="${clean_url##*/}"
    __DL_RESP_CACHE__["apkmirror_resp_$url"]="$__APKMIRROR_RESP__"
    __DL_RESP_CACHE__["apkmirror_cat_$url"]="$__APKMIRROR_CAT__"
    set +u
    __APKMIRROR_EXAMPLE_URL__="${args[apkmirror_example_url]:-}"
    set -u
}

# ==============================================================================
# 🔧 FALLBACK VERSIONES: dl_apkmirror
# ------------------------------------------------------------------------------
# Cambios respecto a versión anterior:
#   - Arg 2 es `versions_csv` (una o varias versiones, orden descendente,
#     separadas por coma) en lugar de una sola `version`.
#   - Loop interno sobre candidatas (v1 → v2 → ...) hasta encontrar o agotar.
#   - Caché de páginas en `temp/$app/pages/page_N.txt` (reutilizada entre
#     candidatas).
#   - Fail-fast: si v > max_p1 (demasiado nueva) → skip candidata.
#   - Whitelist por candidata: se calcula solo cuando la candidata se
#     encuentra (no se desperdicia en fallidas).
#   - Escribe la versión encontrada en `temp/$app/found_version.txt`.
#
# Contexto requerido (variables globales, seteadas por build.sh):
#   __DL_APKMIRROR_PKG__      - package name (para whitelist)
#   __DL_APKMIRROR_JSON__     - path al JSON del CLI (para whitelist)
#   __DL_APKMIRROR_RAW_JSON__ - path al raw JSON del repo (fallback FIX B)
#
# Retorno:
#   0 = éxito (versión encontrada + APK descargado)
#   1 = fallo (ninguna candidata encontrada O descarga fallida)
# ==============================================================================
dl_apkmirror() {
    local url=$1
    local versions_csv=$2
    local output=$3
    local arch=$4
    local dpi=${5:-}
    local is_bundle=${6:-false}
    local get_latest_ver=${7:-false}
    local version_code=${8:-}       # legacy (no se usa; whitelist se calcula por candidata)
    local tv_version=${9:-false}
    local prefer_specific=${10:-false}

    if [ "$arch" = "arm-v7a" ]; then arch="armeabi-v7a"; fi

    # 🔧 Parsear CSV → array de candidatas (orden descendente)
    local -a candidates
    IFS=',' read -ra candidates <<< "$versions_csv"

    if [ "${#candidates[@]}" -eq 0 ] || [ -z "${candidates[0]:-}" ]; then
        epr "dl_apkmirror: sin versiones candidatas (versions_csv='$versions_csv')"
        return 1
    fi

    # Contexto whitelist por candidata
    local pkg_ctx="${__DL_APKMIRROR_PKG__:-}"
    local json_ctx="${__DL_APKMIRROR_JSON__:-}"
    local raw_json_ctx="${__DL_APKMIRROR_RAW_JSON__:-}"

    # Pista TV (universal primero)
    local primary_search_arch="$arch"
    if [ "$tv_version" = "true" ]; then
        primary_search_arch="arm64-v8a + armeabi-v7a"
        pr "  [TV] Buscando universal primero, fallback a $arch"
    fi

    local search_py="${CWD}/scripts/apkmirror_search.py"
    local cf_py="${CWD}/scripts/cf_get.py"
    local log_stderr="${TEMP_DIR}/search_stderr_$(basename "${output%.apk}").log"

    # Caché de páginas (local a esta app/sesión)
    local cache_dir="$(dirname "$output")/pages"
    mkdir -p "$cache_dir"

    # Estado del loop
    local found_version=""
    local release_url=""

    # ------------------------------------------------------------------
    # Detección de URL directa a release (comportamiento actual)
    # ------------------------------------------------------------------
    if [[ "$url" =~ -release/?$ ]]; then
        pr "URL de release directa detectada en config: $url"
        release_url="$url"
        # Con URL directa, no hay version fallback (la URL fija la versión).
        # Se asume que el usuario la ha fijado a propósito.
        found_version="${candidates[0]}"
    fi

    if [ -z "$release_url" ]; then
        # --------------------------------------------------------------
        # Paso 0a: HTML de la página base de la app
        # --------------------------------------------------------------
        pr "Obteniendo página base de la app: $url"
        local base_html
        base_html=$(python3 "$cf_py" "$url" 2>/dev/null) || {
            epr "No se pudo obtener el HTML de la página base"
            return 1
        }
        if [ -z "$base_html" ]; then
            epr "HTML vacío de la página base"
            return 1
        fi

        # --------------------------------------------------------------
        # Paso 0b: extraer la URL de uploads
        # --------------------------------------------------------------
        local uploads_url
        uploads_url=$(echo "$base_html" | python3 "$search_py" uploads 2>"$log_stderr")
        if [ -s "$log_stderr" ]; then cat "$log_stderr" >&2; fi
        if [ -z "$uploads_url" ] || [[ "$uploads_url" != http* ]]; then
            epr "No se pudo obtener la URL de uploads desde la página base"
            return 1
        fi
        pr "URL de uploads: $uploads_url"

        # --------------------------------------------------------------
        # Paso 0c: búsqueda de versión con fallback, caché y fail-fast
        # --------------------------------------------------------------
        pr "  Versiones candidatas (${#candidates[@]}): ${candidates[*]}"

        # Estado de páginas cacheadas
        local -A page_vers_cache   # page_N → vers_output
        local -A page_next_url     # page_N → next URL (para iterar)
        local last_cached_page=0
        local last_cached_url="$uploads_url"   # URL de la siguiente página a fetchear

        # Helper inline: max y min de una página
        _page_max() { echo "$1" | cut -f1 | sort -V | tail -n1; }
        _page_min() { echo "$1" | cut -f1 | sort -V | head -n1; }

        # Helper: buscar versión en una página de cache
        _grep_ver_in_page() {
            local page_content="$1"
            local ver="$2"
            local clean_ver="${ver//[^0-9.]/}"
            local search_ver="${ver//./-}"
            local match=""
            match=$(echo "$page_content" | awk -v v="$ver" -F'\t' '$1 == v { print $2; exit }')
            if [ -z "$match" ]; then
                match=$(echo "$page_content" | awk -v v="$clean_ver" -F'\t' '$1 == v { print $2; exit }')
            fi
            if [ -z "$match" ]; then
                match=$(echo "$page_content" | awk -v v="$search_ver" -F'\t' '$1 == v { print $2; exit }')
            fi
            echo "$match"
        }

        # Helper: fetchear una página y cachearla + log
        _fetch_page() {
            local page_num="$1"
            local page_url="$2"
            local cache_file="$cache_dir/page_${page_num}.txt"

            pr "    [page $page_num] fetch: $page_url"

            local uploads_html
            uploads_html=$(python3 "$cf_py" "$page_url" 2>/dev/null) || {
                wpr "    No se pudo obtener el HTML de uploads (página $page_num)"
                return 1
            }

            local vers_output
            vers_output=$(echo "$uploads_html" | python3 "$search_py" list true 2>"$log_stderr")
            if [ -s "$log_stderr" ]; then cat "$log_stderr" >&2; fi

            if [ -z "$vers_output" ]; then
                wpr "    Página $page_num sin versiones"
                return 1
            fi

            echo "$vers_output" > "$cache_file"
            page_vers_cache[$page_num]="$vers_output"

            local p_max p_min p_total
            p_max=$(_page_max "$vers_output")
            p_min=$(_page_min "$vers_output")
            p_total=$(echo "$vers_output" | wc -l | tr -d ' ')

            pr "    [page $page_num] max=$p_max min=$p_min total=$p_total"
            pr "    [page $page_num] cacheado en: $cache_file"

            # Guardar next_url (si existe) para iterar hacia adelante
            local next_url
            next_url=$(echo "$uploads_html" | python3 "$search_py" next 2>/dev/null)
            if [ -n "$next_url" ] && [[ "$next_url" == http* ]] && [ "$next_url" != "$page_url" ]; then
                page_next_url[$page_num]="$next_url"
            else
                page_next_url[$page_num]=""
            fi

            return 0
        }

        # ==============================================================
        # LOOP PRINCIPAL DE CANDIDATAS
        # ==============================================================
        local max_pages=15

        # Primero: fetch y cachear la página 1 (base de todo)
        if ! _fetch_page 1 "$uploads_url"; then
            epr "No se pudo obtener la página 1 de uploads"
            return 1
        fi
        last_cached_page=1
        last_cached_url="${page_next_url[1]:-}"

        local candidates_evaluated=0
        local candidates_failed_ff=0

        for candidate in "${candidates[@]}"; do
            [ -z "$candidate" ] && continue
            candidates_evaluated=$((candidates_evaluated + 1))

            pr "  🔎 Candidata #$candidates_evaluated: $candidate"

            # ---------- Fase 1: buscar en caché ----------
            local match_url=""
            local p
            for p in $(echo "${!page_vers_cache[@]}" | tr ' ' '\n' | sort -n); do
                local m
                m=$(_grep_ver_in_page "${page_vers_cache[$p]}" "$candidate")
                if [ -n "$m" ]; then
                    match_url="$m"
                    pr "  ✓ Encontrada en página $p (caché)"
                    break
                fi
            done

            if [ -n "$match_url" ]; then
                release_url="$match_url"
                found_version="$candidate"
                break
            fi

            # ---------- Fase 2: fail-fast (demasiado nueva) ----------
            local max_p1
            max_p1=$(_page_max "${page_vers_cache[1]}")
            if ! printf '%s\n%s\n' "$candidate" "$max_p1" | sort -V -C >/dev/null 2>&1; then
                # sort -V -C devuelve != 0 si NO está ordenado asc
                # → candidate > max_p1 → ausente de APKMirror (demasiado nueva)
                pr "  ✗ Fail-fast: $candidate > max_p1=$max_p1 (ausente de APKMirror)"
                candidates_failed_ff=$((candidates_failed_ff + 1))
                continue
            fi

            # ---------- Fase 3: iterar páginas nuevas ----------
            local found_in_new=false
            while [ "$last_cached_page" -lt "$max_pages" ]; do
                local next_page=$((last_cached_page + 1))

                if [ -z "$last_cached_url" ]; then
                    pr "  → No hay más páginas (última: $last_cached_page)"
                    break
                fi

                if ! _fetch_page "$next_page" "$last_cached_url"; then
                    wpr "  → Fetch falló para página $next_page, agotando búsqueda"
                    break
                fi

                last_cached_page="$next_page"
                last_cached_url="${page_next_url[$next_page]:-}"

                local m2
                m2=$(_grep_ver_in_page "${page_vers_cache[$next_page]}" "$candidate")
                if [ -n "$m2" ]; then
                    release_url="$m2"
                    found_version="$candidate"
                    found_in_new=true
                    pr "  ✓ Encontrada en página $next_page"
                    break
                fi

                # Fail-fast intra-loop: si candidate > max_pN de esta página
                # → no estará en páginas posteriores (todas más viejas)
                local max_pN
                max_pN=$(_page_max "${page_vers_cache[$next_page]}")
                if ! printf '%s\n%s\n' "$candidate" "$max_pN" | sort -V -C >/dev/null 2>&1; then
                    pr "  ✗ Fail-fast: $candidate > max_p$next_page=$max_pN (gap/ausente)"
                    candidates_failed_ff=$((candidates_failed_ff + 1))
                    break
                fi
            done

            if [ "$found_in_new" = "true" ]; then
                break
            fi

            # Si agotó 15 páginas sin encontrar y sin fail-fast → siguiente candidata
            if [ "$last_cached_page" -ge "$max_pages" ]; then
                wpr "  ⚠️  Candidata $candidate agotó $max_pages páginas sin encontrar"
            fi
        done

        # ---------- Resultado de la búsqueda ----------
        if [ -z "$found_version" ] || [ -z "$release_url" ]; then
            epr "No se encontró ninguna candidata en APKMirror"
            epr "  Candidatas evaluadas: $candidates_evaluated (fail-fast: $candidates_failed_ff)"
            epr "  Páginas cacheadas: $last_cached_page"
            return 1
        fi

        pr "  → Versión seleccionada: $found_version"
        pr "  → URL de release: $release_url"

        # Escribir found_version.txt (para build.sh)
        echo "$found_version" > "$(dirname "$output")/found_version.txt"
    fi

    pr "URL de release: $release_url"

    # ------------------------------------------------------------------
    # Paso 1: HTML del release + búsqueda de variante
    # ------------------------------------------------------------------
    pr "Obteniendo página de release..."
    local release_html
    release_html=$(python3 "$cf_py" "$release_url" 2>/dev/null) || {
        epr "No se pudo obtener el HTML del release"
        return 1
    }

    # ----------------------------------------------------------------
    # 🔧 FALLBACK VERSIONES: whitelist POR CANDIDATA
    # Se calcula solo cuando la candidata se encontró (no se desperdicia).
    # Fuentes:
    #   1) JSON del CLI (json_ctx) — contiene versionCodes por target
    #   2) Raw JSON del repo (raw_json_ctx) — fallback FIX B
    # ----------------------------------------------------------------
    local candidate_whitelist=""
    if [ -n "$pkg_ctx" ] && [ -n "$found_version" ]; then
        # Intento 1: JSON del CLI
        if [ -n "$json_ctx" ] && [ -f "$json_ctx" ]; then
            candidate_whitelist=$(cat "$json_ctx" | \
                python3 "$search_py" versioncodes "$pkg_ctx" "$found_version" "$arch" 2>/dev/null || echo "")
        fi

        # Intento 2: raw JSON (fallback FIX B)
        if [ -z "$candidate_whitelist" ] && [ -n "$raw_json_ctx" ] && [ -f "$raw_json_ctx" ]; then
            candidate_whitelist=$(cat "$raw_json_ctx" | \
                python3 "$search_py" versioncodes "$pkg_ctx" "$found_version" "$arch" 2>/dev/null || echo "")
        fi

        if [ -n "$candidate_whitelist" ]; then
            pr "  Whitelist por candidata ($found_version): $candidate_whitelist"
        else
            pr "  (sin whitelist para $found_version)"
        fi
    fi

    pr "Buscando variante (arch='$primary_search_arch', fallback='$arch', prefer_specific='$prefer_specific')..."
    local variant_output
    local real_arch=""

    if [ -n "$candidate_whitelist" ]; then
        variant_output=$(echo "$release_html" | python3 "$search_py" variant \
            "$primary_search_arch" "$candidate_whitelist" "$arch" "$prefer_specific" 2>"$log_stderr")
    else
        variant_output=$(echo "$release_html" | python3 "$search_py" variant \
            "$primary_search_arch" "" "$arch" "$prefer_specific" 2>"$log_stderr")
    fi

    if [ -s "$log_stderr" ]; then
        pr "--- diagnóstico paso 1 ---"; cat "$log_stderr" >&2; pr "--- fin diagnóstico ---"
    fi

    local variant_page_url
    variant_page_url=$(echo "$variant_output" | head -n 1 | cut -f 1)
    real_arch=$(echo "$variant_output" | head -n 1 | cut -f 2)

    if [ -z "$variant_page_url" ] || [[ "$variant_page_url" != http* ]]; then
        epr "Paso 1 falló: no se encontró variante para arch='$primary_search_arch'"
        return 1
    fi
    pr "Variante elegida: $variant_page_url"

    if [ -n "$real_arch" ]; then
        echo "$real_arch" > "${output}.arch.txt"
    fi

    # ------------------------------------------------------------------
    # Paso 2: variante HTML → URL del botón de descarga
    # ------------------------------------------------------------------
    pr "Obteniendo HTML de la variante..."
    local variant_html
    variant_html=$(python3 "$cf_py" "$variant_page_url" 2>/dev/null) || {
        epr "No se pudo obtener el HTML de la variante"
        return 1
    }

    local download_url
    download_url=$(echo "$variant_html" | python3 "$search_py" download 2>"$log_stderr")
    if [ -s "$log_stderr" ]; then cat "$log_stderr" >&2; fi

    if [ -z "$download_url" ] || [[ "$download_url" != http* ]]; then
        epr "Paso 2 falló: no se encontró el botón de descarga"
        return 1
    fi
    pr "Botón de descarga: $download_url"

    # ------------------------------------------------------------------
    # Paso 3: página intermedia → URL final del APK
    # ------------------------------------------------------------------
    pr "Obteniendo HTML intermedio..."
    local step2_html
    step2_html=$(python3 "$cf_py" "$download_url" 2>/dev/null) || {
        epr "No se pudo obtener el HTML intermedio"
        return 1
    }

    local final_url
    final_url=$(echo "$step2_html" | python3 "$search_py" final 2>"$log_stderr")
    if [ -s "$log_stderr" ]; then cat "$log_stderr" >&2; fi

    if [ -z "$final_url" ] || [[ "$final_url" != http* ]]; then
        epr "Paso 3 falló: no se encontró el enlace final"
        return 1
    fi
    pr "Enlace final: $final_url"

    # ------------------------------------------------------------------
    # Descarga final con 3 ciclos y refresh COMPLETO de key
    # ------------------------------------------------------------------
    pr "Descargando APK final..."
    mkdir -p "$(dirname "$output")"

    local CURL_UA="$DEFAULT_UA"

    _try_download_apkmirror() {
        local target_url="$1"
        local referer_url="$2"

        if curl -L -f -s -S --retry 3 --retry-delay 5 \
            --connect-timeout 30 --max-time 1800 \
            -A "$CURL_UA" \
            -e "$referer_url" \
            -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8" \
            -H "Accept-Language: en-US,en;q=0.5" \
            -H "Accept-Encoding: gzip, deflate, br" \
            -H "Connection: keep-alive" \
            -H "Upgrade-Insecure-Requests: 1" \
            -H "Sec-Fetch-Dest: document" \
            -H "Sec-Fetch-Mode: navigate" \
            -H "Sec-Fetch-Site: same-origin" \
            -b "$TEMP_DIR/cookie.txt" \
            -c "$TEMP_DIR/cookie.txt" \
            -o "$output" "$target_url"; then
            if [ -f "$output" ] && [ -s "$output" ]; then
                return 0
            fi
        fi

        pr "Curl falló, reintentando con cf_get.py (multi-target + solver)..."
        if python3 "$cf_py" download "$target_url" "$output" "$referer_url" "$TEMP_DIR/cookie.txt"; then
            if [ -f "$output" ] && [ -s "$output" ]; then
                return 0
            fi
        fi
        return 1
    }

    local max_cycles=3
    local cycle=1
    local backoff=15

    while [ "$cycle" -le "$max_cycles" ]; do
        pr "  [descarga] ciclo $cycle/$max_cycles"

        if _try_download_apkmirror "$final_url" "$download_url"; then
            pr "APK descargada y verificada: $output"
            return 0
        fi

        if [ "$cycle" -ge "$max_cycles" ]; then
            break
        fi

        wpr "  Ciclo $cycle falló. Refresh COMPLETO de key en ${backoff}s..."
        sleep "$backoff"
        backoff=$((backoff * 2))

        local fresh_variant_html fresh_download fresh_step2_html fresh_final
        fresh_variant_html=$(python3 "$cf_py" "$variant_page_url" 2>/dev/null) || true

        if [ -z "$fresh_variant_html" ]; then
            wpr "  No se pudo refrescar la variante (HTML vacío)"
            cycle=$((cycle + 1))
            continue
        fi

        fresh_download=$(echo "$fresh_variant_html" | python3 "$search_py" download 2>/dev/null)
        if [ -z "$fresh_download" ] || [[ "$fresh_download" != http* ]]; then
            wpr "  No se pudo extraer un download_url fresco"
            cycle=$((cycle + 1))
            continue
        fi

        fresh_step2_html=$(python3 "$cf_py" "$fresh_download" 2>/dev/null) || true
        fresh_final=$(echo "$fresh_step2_html" | python3 "$search_py" final 2>/dev/null)
        if [ -z "$fresh_final" ] || [[ "$fresh_final" != http* ]]; then
            wpr "  No se pudo extraer un final_url fresco"
            cycle=$((cycle + 1))
            continue
        fi

        pr "  Nueva key obtenida: ${fresh_final:0:80}..."
        download_url="$fresh_download"
        final_url="$fresh_final"
        cycle=$((cycle + 1))
    done

    epr "No se pudo descargar la APK tras $max_cycles ciclos (CF/403)"
    return 1
}

# ==============================================================================
# RESOLUCIÓN INTELIGENTE DE VERSIONES DESDE EL BUNDLE DE PARCHES
# ==============================================================================

get_latest_apkmirror_version() {
    local url="${1:-}"
    if [ -z "$url" ]; then return 1; fi

    local cf_py="${CWD}/scripts/cf_get.py"
    local search_py="${CWD}/scripts/apkmirror_search.py"
    local log_stderr="${TEMP_DIR}/search_stderr_latest.log"

    local base_html
    base_html=$(python3 "$cf_py" "$url" 2>/dev/null) || return 1
    if [ -z "$base_html" ]; then return 1; fi

    local uploads_url
    uploads_url=$(echo "$base_html" | python3 "$search_py" uploads 2>"$log_stderr")
    if [ -z "$uploads_url" ] || [[ "$uploads_url" != http* ]]; then return 1; fi

    local uploads_html
    uploads_html=$(python3 "$cf_py" "$uploads_url" 2>/dev/null) || return 1
    if [ -z "$uploads_html" ]; then return 1; fi

    local latest_ver
    latest_ver=$(echo "$uploads_html" | python3 "$search_py" list true 2>/dev/null | head -n 1 | cut -f 1)

    echo "$latest_ver"
}

get_latest_release_version() {
    local url="${1:-}"
    if [ -z "$url" ]; then return 1; fi

    local host path
    if [[ "$url" =~ ^https://github\.com/([^/]+)/([^/]+)/releases/?$ ]]; then
        host="github"
        path="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
    elif [[ "$url" =~ ^https://gitlab\.com/(.+?)/-/releases/?$ ]]; then
        host="gitlab"
        path="${BASH_REMATCH[1]}"
    else
        return 1
    fi

    local list_url resp release_json
    list_url=$(source_release_list_url "$host" "$path") || return 1
    resp=$(source_release_req "$host" "$list_url" -) || return 1
    release_json=$(source_release_pick_from_list "$host" stable <<<"$resp")

    local tag
    tag=$(echo "$release_json" | jq -r '.tag_name // empty')
    if [ -z "$tag" ] || [ "$tag" = "null" ]; then
        return 1
    fi

    echo "${tag#v}"
}

# ==============================================================================
# 🔧 FIX B helper: URLs candidatas al raw patches-list.json del repo de parches
# ==============================================================================
get_raw_patches_list_urls() {
    local host="${1,,}"
    local path="$2"
    local channel="${3:-stable}"

    if [ -z "$path" ]; then
        return 1
    fi

    local branches
    if [ "$channel" = "dev" ] || [ "$channel" = "beta" ]; then
        branches=("dev" "main" "master")
    else
        branches=("main" "master")
    fi

    local base_url
    case "$host" in
        github)
            base_url="https://raw.githubusercontent.com/${path}"
            ;;
        gitlab)
            base_url="https://gitlab.com/${path}/-/raw"
            ;;
        *)
            return 1
            ;;
    esac

    local b
    for b in "${branches[@]}"; do
        echo "${base_url}/${b}/patches-list.json"
    done
}

fetch_raw_patches_list() {
    local host="${1,,}"
    local path="$2"
    local channel="${3:-stable}"
    local output="${4:-${TEMP_DIR}/patches-list-raw.json}"

    local -a urls
    mapfile -t urls < <(get_raw_patches_list_urls "$host" "$path" "$channel")

    if [ "${#urls[@]}" -eq 0 ]; then
        return 1
    fi

    local url
    for url in "${urls[@]}"; do
        [ -z "$url" ] && continue

        if ! req "$url" "$output" >/dev/null 2>&1; then
            continue
        fi

        if jq -e '(.patches | type == "array") or (type == "array")' \
                "$output" >/dev/null 2>&1; then
            echo "$output"
            return 0
        fi
    done

    rm -f "$output"
    return 1
}

# ==============================================================================
# 🔧 FALLBACK VERSIONES: resolve_target_version_from_bundle
# ------------------------------------------------------------------------------
# CAMBIO: en lugar de devolver solo `max(pool)`, devuelve TODAS las versiones
# candidatas, una por línea (sin ordenar). El caller (build.sh) aplica
# `sort -V -r` para orden descendente y manejo correcto de sufijos
# (ej. `12.48.1-prod.01` > `12.48.1-beta.01`).
#
# Combinación por modo (sin ordenar, solo pool preferred):
#   mode="auto"         → stable_versions primero, luego exp_versions
#   mode="experimental" → exp_versions primero, luego stable_versions
#
# El orden dentro de cada grupo es el de descubrimiento (arbitrario);
# el caller (build.sh) hace el sort final con `sort -V -r`.
#
# Retorno: exit 0 con versiones separadas por newline (stdout)
#          exit 1 si no hay versiones
# ==============================================================================
resolve_target_version_from_bundle() {
    local json_source="$1"
    local pkg_name="$2"
    local mode="$3"                     # "auto" o "experimental"

    python3 - "$json_source" "$pkg_name" "$mode" << 'EOF'
import urllib.request
import json
import sys
import re

source     = sys.argv[1]
target_pkg = sys.argv[2]
mode       = sys.argv[3]

data = None

if source.startswith("http"):
    try:
        req = urllib.request.urlopen(source)
        data = json.loads(req.read().decode('utf-8'))
    except Exception:
        sys.exit(1)
else:
    try:
        with open(source, 'r', encoding='utf-8') as f:
            data = json.load(f)
    except Exception:
        sys.exit(1)

if not data:
    sys.exit(1)

patches = data.get('patches', []) if isinstance(data, dict) else data
stable_versions = []
exp_versions = []

def _add(lst, v):
    if v and v not in lst:
        lst.append(v)

def _iter_targets_from_compatibility(compatibility):
    if not isinstance(compatibility, list):
        return
    for comp in compatibility:
        if not isinstance(comp, dict):
            continue
        if comp.get('packageName') != target_pkg:
            continue
        for t in comp.get('targets') or []:
            if isinstance(t, dict):
                yield t

def _iter_targets_from_compatible_packages(compat_pkgs):
    if isinstance(compat_pkgs, dict):
        for v in (compat_pkgs.get(target_pkg) or []):
            if isinstance(v, str):
                yield {"version": v, "experimental": False}
    elif isinstance(compat_pkgs, list):
        for pkg in compat_pkgs:
            if not isinstance(pkg, dict):
                continue
            if pkg.get('packageName') == target_pkg:
                for t in pkg.get('targets') or []:
                    if isinstance(t, dict):
                        yield t

for patch in patches:
    if isinstance(patch, str):
        continue

    compat_pkgs   = patch.get('compatiblePackages') or {}
    compatibility = patch.get('compatibility') or []

    targets = list(_iter_targets_from_compatibility(compatibility))
    if not targets:
        targets = list(_iter_targets_from_compatible_packages(compat_pkgs))

    for t in targets:
        ver = t.get('version')
        if not ver:
            continue
        is_exp = bool(t.get('isExperimental', t.get('experimental', False)))
        if is_exp:
            _add(exp_versions, ver)
        else:
            _add(stable_versions, ver)

if not stable_versions and not exp_versions:
    sys.exit(1)

# Combinar según modo (pool preferido primero, el otro como fallback).
# NO ordenamos: build.sh aplica `sort -V -r` para orden descendente
# con manejo correcto de sufijos (prod/beta/rc/...).
if mode == 'experimental':
    preferred = exp_versions
    fallback  = [v for v in stable_versions if v not in exp_versions]
else:
    preferred = stable_versions
    fallback  = [v for v in exp_versions if v not in stable_versions]

ordered = preferred + fallback

if not ordered:
    sys.exit(1)

print("\n".join(ordered))
EOF
}