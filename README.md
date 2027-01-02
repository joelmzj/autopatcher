# autopatcher
autopatch apks

Links de Obtainium para mis builds.

<!-- OBTAINIUM_LINKS_START -->
## 📲 Instalar con Obtainium

Añade cualquiera de estas apps a Obtainium con un solo toque (móvil) o manualmente (TV).

### 📺 Añadir manualmente (especial para Android TV)
Los enlaces directos (`obtainium://`) no siempre funcionan en Android TV. Para añadir una app manualmente:
1. Abre Obtainium en tu TV y pulsa **+** (Añadir App).
2. Pega esta URL como fuente:
```text
https://github.com/joelmzj/autopatcher
```
3. Selecciona la fuente **GitHub**.
4. Ve a **Ajustes Avanzados** de la app y configura lo siguiente:
   - **Filter APKs by regular expression**: Pega la cadena regex específica de la app (ver tabla abajo).
   - **Version detection**: Desactivado (OFF).
   - **Release date as version**: Activado (ON).
   - **Use latest asset upload date as release date**: Activado (ON).
   - **Attempt to filter APKs by CPU architecture if possible**: Activado (ON).
5. Guarda la app.

> **Nota:** Si notas que un ID de paquete ha cambiado repentinamente (por ejemplo, por un nuevo parche de clonación), significa que el desarrollador ha modificado el paquete base. Revisa la configuración de esa app.

---

### Instagram (`com.instagram.android`)

- **App:** v460.0.0.45.74
- **Parches:** v0.0.27 (stable) · [SysAdminDoc/HushGram](https://github.com/SysAdminDoc/HushGram)
- **Actualizado:** 2026-12-26 08:07 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.instagram.android%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Instagram%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EInstagram-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Instagram-
```

### Telegram (`org.telegram.messenger.web`)

- **App:** v13.4.6
- **Parches:** v0.0.29 (stable) · [SysAdminDoc/HushTelegram](https://github.com/SysAdminDoc/HushTelegram)
- **Actualizado:** 2026-12-13 05:01 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522org.telegram.messenger.web%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Telegram%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ETelegram-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Telegram-
```

### Pinterest (`com.pinterest`)

- **App:** v14.47.0
- **Parches:** v0.0.17 (stable) · [SysAdminDoc/HushPinterest](https://github.com/SysAdminDoc/HushPinterest)
- **Actualizado:** 2026-12-13 19:47 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.pinterest%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Pinterest%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EPinterest-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Pinterest-
```

### Messenger (`com.facebook.orca`)

- **App:** v591.1.0.72.94
- **Parches:** v0.35.0 (stable) · [SysAdminDoc/HushMessenger](https://github.com/SysAdminDoc/HushMessenger)
- **Actualizado:** 2026-12-26 23:18 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.facebook.orca%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Messenger%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EMessenger-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Messenger-
```

### Facebook (`com.facebook.katana`)

- **App:** v591.1.0.61.56
- **Parches:** v0.30.0 (stable) · [SysAdminDoc/Hushfacebook](https://github.com/SysAdminDoc/Hushfacebook)
- **Actualizado:** 2026-12-30 17:53 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.facebook.katana%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Facebook%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EFacebook-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Facebook-
```

### TikTok (`com.zhiliaoapp.musically`)

- **App:** v48.4.2
- **Parches:** v0.91.0 (stable) · [SysAdminDoc/hushfeed](https://github.com/SysAdminDoc/hushfeed)
- **Actualizado:** 2026-12-30 16:25 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.zhiliaoapp.musically%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522TikTok%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ETikTok-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^TikTok-
```

### YouTubeMusic-Morphe (`app.morphe.android.apps.youtube.music`)

- **App:** v9.40.51
- **Parches:** v2.9.0-dev.9 (dev) · [MorpheApp/morphe-patches](https://github.com/MorpheApp/morphe-patches)
- **Actualizado:** 2027-01-01 17:53 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522app.morphe.android.apps.youtube.music%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTubeMusic-Morphe%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTubeMusic-Morphe-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTubeMusic-Morphe-
```

### YouTubeMusic-anddea (`anddea.youtube.music`)

- **App:** v9.15.51
- **Parches:** v4.4.0-dev.9 (dev) · [anddea/revanced-patches](https://github.com/anddea/revanced-patches)
- **Actualizado:** 2026-11-23 13:56 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522anddea.youtube.music%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTubeMusic-anddea%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTubeMusic-anddea-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTubeMusic-anddea-
```

### YouTube-Morphe (`app.morphe.android.youtube`)

- **App:** v21.40.166
- **Parches:** v2.9.0-dev.9 (dev) · [MorpheApp/morphe-patches](https://github.com/MorpheApp/morphe-patches)
- **Actualizado:** 2027-01-01 17:54 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522app.morphe.android.youtube%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTube-Morphe%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTube-Morphe-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTube-Morphe-
```

### YouTube-anddea (`anddea.youtube`)

- **App:** v21.13.164
- **Parches:** v4.4.0-dev.9 (dev) · [anddea/revanced-patches](https://github.com/anddea/revanced-patches)
- **Actualizado:** 2026-11-23 13:58 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522anddea.youtube%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTube-anddea%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTube-anddea-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTube-anddea-
```

### YouTube-Tablet-Morphe (`app.morphe.android.youtube`)

- **App:** v20.26.46
- **Parches:** v2.9.0-dev.9 (dev) · [MorpheApp/morphe-patches](https://github.com/MorpheApp/morphe-patches)
- **Actualizado:** 2027-01-01 17:54 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522app.morphe.android.youtube%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTube-Tablet-Morphe%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTube-Tablet-Morphe-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTube-Tablet-Morphe-
```

### YouTube-Tablet-anddea (`anddea.youtube`)

- **App:** v20.21.37
- **Parches:** v4.4.0-dev.9 (dev) · [anddea/revanced-patches](https://github.com/anddea/revanced-patches)
- **Actualizado:** 2026-11-23 13:59 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522anddea.youtube%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTube-Tablet-anddea%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTube-Tablet-anddea-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTube-Tablet-anddea-
```

### X (`com.twitter.android`)

- **App:** v12.53.0-prod.01
- **Parches:** v3.13.0 (stable) · [crimera/piko](https://github.com/crimera/piko)
- **Actualizado:** 2026-12-24 21:51 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.twitter.android%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522X%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EX-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^X-
```

### Google-Photos (`com.google.android.apps.photos.x0r`)

- **App:** v8.4.0.1038368332
- **Parches:** v1.169.0-dev.1 (dev) · [k4z3x0r/kazexor-patches](https://github.com/k4z3x0r/kazexor-patches)
- **Actualizado:** 2027-01-01 23:06 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.google.android.apps.photos.x0r%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Google-Photos%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EGoogle-Photos-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Google-Photos-
```

### Google-Photos-Alt (`app.morphe.android.apps.photos`)

- **App:** v8.4.0.1038368332
- **Parches:** v1.3.2 (stable) · [mjyoke1111/gphotos-ultimate](https://github.com/mjyoke1111/gphotos-ultimate)
- **Actualizado:** 2026-12-30 22:32 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522app.morphe.android.apps.photos%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Google-Photos-Alt%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EGoogle-Photos-Alt-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Google-Photos-Alt-
```

### Projectivy-Launcher (`com.spocky.projengmenu`)

- **App:** v4.73
- **Parches:** v1.80.0 (stable) · [gitlab.com/johninnld/nl-morphe-patches](https://gitlab.com/johninnld/nl-morphe-patches)
- **Actualizado:** 2026-11-13 20:55 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.spocky.projengmenu%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Projectivy-Launcher%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EProjectivy-Launcher-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Projectivy-Launcher-
```

### TizenTube-Youtube-original (`com.google.android.youtube.tv`)

- **App:** v2.0.3
- **Parches:** v1.5.0 (stable) · [MOD-PROD/Morphe-Patches-by-Modprod](https://github.com/MOD-PROD/Morphe-Patches-by-Modprod)
- **Actualizado:** 2026-11-12 23:19 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.google.android.youtube.tv%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522TizenTube-Youtube-original%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ETizenTube-Youtube-original-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^TizenTube-Youtube-original-
```

### Stremio-TV (`com.stremio.one`)

- **App:** v1.14.1
- **Parches:** v1.12.0-dev.2 (dev) · [tikkamasalla/stremio-morphe-patches](https://github.com/tikkamasalla/stremio-morphe-patches)
- **Actualizado:** 2026-12-30 17:54 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.stremio.one%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Stremio-TV%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EStremio-TV-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Stremio-TV-
```

### Stremio-Phone (`com.stremio.one`)

- **App:** v2.5.0
- **Parches:** v1.12.0-dev.2 (dev) · [tikkamasalla/stremio-morphe-patches](https://github.com/tikkamasalla/stremio-morphe-patches)
- **Actualizado:** 2026-12-30 17:55 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.stremio.one%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Stremio-Phone%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EStremio-Phone-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Stremio-Phone-
```

### Vix-TV (`com.univision.prendetv`)

- **App:** v4.52.0_tv
- **Parches:** v1.54.0 (stable) · [ajstrick81/morphe-androidtv-patches](https://github.com/ajstrick81/morphe-androidtv-patches)
- **Actualizado:** 2026-11-13 22:10 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.univision.prendetv%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Vix-TV%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EVix-TV-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Vix-TV-
```

### SendFilesToTV-TV (`com.yablio.sendfilestotv`)

- **App:** v1.4.22
- **Parches:** v1.23.1 (stable) · [rushiranpise/morphe-patches](https://github.com/rushiranpise/morphe-patches)
- **Actualizado:** 2026-11-14 00:16 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.yablio.sendfilestotv%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522SendFilesToTV-TV%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ESendFilesToTV-TV-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^SendFilesToTV-TV-
```

### AnExplorer-TV (`dev.dworks.apps.anexplorer`)

- **App:** v6.0.6
- **Parches:** v1.23.1 (stable) · [rushiranpise/morphe-patches](https://github.com/rushiranpise/morphe-patches)
- **Actualizado:** 2026-11-14 12:35 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522dev.dworks.apps.anexplorer%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522AnExplorer-TV%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EAnExplorer-TV-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^AnExplorer-TV-
```

### Tubi-TV (`com.tubitv`)

- **App:** v10.50.5001
- **Parches:** v1.4.0-dev.4 (dev) · [semicoloncolonel/tv-morphe-patches](https://github.com/semicoloncolonel/tv-morphe-patches)
- **Actualizado:** 2026-12-30 17:56 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.tubitv%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Tubi-TV%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ETubi-TV-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Tubi-TV-
```

### Tubi-Phone (`com.tubitv`)

- **App:** v10.50.1
- **Parches:** v1.5.0-dev.27 (dev) · [semicoloncolonel/mobile-morphe-patches](https://github.com/semicoloncolonel/mobile-morphe-patches)
- **Actualizado:** 2026-12-30 17:57 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.tubitv%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Tubi-Phone%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ETubi-Phone-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Tubi-Phone-
```

### Pluto-TV (`tv.pluto.android`)

- **App:** v17.6.0
- **Parches:** v1.4.0-dev.9 (dev) · [semicoloncolonel/tv-morphe-patches](https://github.com/semicoloncolonel/tv-morphe-patches)
- **Actualizado:** 2027-01-02 04:16 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522tv.pluto.android%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Pluto-TV%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EPluto-TV-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Pluto-TV-
```

### Linkedin (`com.linkedin.android`)

- **App:** v4.1.1289
- **Parches:** v2.36.1 (stable) · [amfakh/fakh-patches](https://github.com/amfakh/fakh-patches)
- **Actualizado:** 2026-12-28 20:35 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.linkedin.android%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Linkedin%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ELinkedin-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Linkedin-
```

### Deezer (`deezer.android.app`)

- **App:** v9.0.27.3
- **Parches:** v1.4.0 (stable) · [CasketPizza/MorphePatches](https://github.com/CasketPizza/MorphePatches)
- **Actualizado:** 2026-12-29 18:30 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522deezer.android.app%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Deezer%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EDeezer-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Deezer-
```

### Spotify (`com.spotify.music`)

- **App:** v9.2.8.2987
- **Parches:** v1.170.0-dev.1 (dev) · [k4z3x0r/kazexor-patches](https://github.com/k4z3x0r/kazexor-patches)
- **Actualizado:** 2027-01-02 04:17 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.spotify.music%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Spotify%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ESpotify-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Spotify-
```

### YouTube-lavinhoque33 (`lavinhoque33.youtube`)

- **App:** v21.49.128
- **Parches:** v1.78.0 (stable) · [lavinhoque33/revanced-patches](https://github.com/lavinhoque33/revanced-patches)
- **Actualizado:** 2027-01-01 17:58 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522lavinhoque33.youtube%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTube-lavinhoque33%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTube-lavinhoque33-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTube-lavinhoque33-
```

### YouTubeMusic-lavinhoque33 (`lavinhoque33.youtube.music`)

- **App:** v9.50.51
- **Parches:** v1.78.0 (stable) · [lavinhoque33/revanced-patches](https://github.com/lavinhoque33/revanced-patches)
- **Actualizado:** 2027-01-01 17:58 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522lavinhoque33.youtube.music%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522YouTubeMusic-lavinhoque33%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EYouTubeMusic-lavinhoque33-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^YouTubeMusic-lavinhoque33-
```

### Vk (`com.vkontakte.android`)

- **App:** v8.200
- **Parches:** v1.4.1 (stable) · [PerfLite/VK-Zen](https://github.com/PerfLite/VK-Zen)
- **Actualizado:** 2027-01-01 23:08 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.vkontakte.android%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Vk%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EVk-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Vk-
```

### Truecaller (`com.truecaller`)

- **App:** v26.49.9
- **Parches:** v4.0.0-dev.12 (dev) · [heval99/Heval-Morphe-Patches](https://github.com/heval99/Heval-Morphe-Patches)
- **Actualizado:** 2026-12-29 18:02 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.truecaller%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522Truecaller%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ETruecaller-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^Truecaller-
```

### CapCut (`com.lemon.lvoverseas`)

- **App:** v20.7.0
- **Parches:** v1.28.0 (stable) · [durgesh0505/chiggi_morphe_patches](https://github.com/durgesh0505/chiggi_morphe_patches)
- **Actualizado:** 2026-12-29 18:02 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522com.lemon.lvoverseas%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522CapCut%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255ECapCut-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^CapCut-
```

### VideoPlayer (`video.player.videoplayer`)

- **App:** v2.9.2
- **Parches:** unknown (stable) · [gitlab.com/XiONDiGiTaL/blazeftl-morphe-patches](https://gitlab.com/XiONDiGiTaL/blazeftl-morphe-patches)
- **Actualizado:** 2027-01-02 04:18 UTC
- **Enlace directo (móvil):** [Añadir a Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium%3A%2F%2Fapp%2F%257B%2522id%2522%253A%2522video.player.videoplayer%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fgithub.com%252Fjoelmzj%252Fautopatcher%2522%252C%2522author%2522%253A%2522joelmzj%2522%252C%2522name%2522%253A%2522VideoPlayer%2522%252C%2522additionalSettings%2522%253A%2522%257B%255C%2522useLatestAssetDateAsReleaseDate%255C%2522%253Atrue%252C%255C%2522releaseDateAsVersion%255C%2522%253Atrue%252C%255C%2522versionDetection%255C%2522%253Afalse%252C%255C%2522autoApkFilterByArch%255C%2522%253Atrue%252C%255C%2522apkFilterRegEx%255C%2522%253A%255C%2522%255EVideoPlayer-%255C%2522%257D%2522%257D)
- **Cadena regex (manual):**
```text
^VideoPlayer-
```

---
> **Nota:** Solo se instalan los APKs (no los módulos).
<!-- OBTAINIUM_LINKS_END -->