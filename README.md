# Generador de Videos Corporativos 3D (Mapa de Ecuador)

Proyecto ligero para generar videos corporativos animados en **3D** (`1280×720`, `30 fps`, `.mp4` H.264 + AAC) utilizando **Three.js (WebGL)**, **Canvas 2D**, **Microsoft Edge Headless**, **PowerShell** y **FFmpeg**, sin necesidad de Node.js, Python ni editores externos.

Implementado originalmente para **COMPUMAX — Soluciones Informáticas**.

---

## Estructura del proyecto

```text
.
├── COMPUMAX_Ubicaciones.mp4          # Video final renderizado (28.0 s, 1280×720)
├── render_scene.html                 # Escena 3D (Three.js) + HUD/Textos (Canvas 2D)
├── render_video.ps1                  # Servidor local + Edge Headless + codificación FFmpeg
├── make_music.ps1                    # Sintetizador de música corporativa en WAV (.NET)
├── README.md                         # Documentación general y guía de reutilización
├── AGENTS.md                         # Instrucciones técnicas para agentes de IA
└── assets/
    ├── logo.png                      # Logo de la empresa
    ├── ecuador_provinces.geojson     # Mapa provincial de Ecuador (GeoBoundaries ADM1)
    ├── three.min.js                  # Librería Three.js (UMD)
    └── music.wav                     # Pista musical generada por make_music.ps1
```

---

## Línea de tiempo del video actual (`28.0 s`)

| Tramo | Escena | Descripción |
| :--- | :--- | :--- |
| `0:00 – 0:04.5` | **Intro** | Fondo claro con partículas, entrada del logo y eslogan *"Tu aliado tecnológico."* |
| `0:04.5 – 0:06.0` | **Entrada al mapa** | Transición al mapa 3D extruido de Ecuador con título *"Nuestras ubicaciones"*. |
| `0:06.0 – 0:12.0` | **Ubicación 1** | Zoom a **Pastaza · Puyo** (`COMPUMAX PASTAZA`, edificio 3D + pin + tarjeta). |
| `0:12.0 – 0:18.0` | **Ubicación 2** | Vuelo hacia **Quito · Conocoto** (`COMPUMAX PICHINCHA`, edificio 3D + pin + tarjeta). |
| `0:18.0 – 0:24.5` | **Cobertura Nacional** | Zoom panorámico, título *"Nuestros Sistemas Informáticos en todo el Ecuador"* y pintado secuencial de **Costa** (`#1E5BB8`), **Sierra** (`#D80018`) y **Oriente** (`#002B6B`) con etiquetas. |
| `0:24.5 – 0:28.0` | **Outro** | Cierre geométrico claro con logo y eslogan. |

---

## Cómo adaptarlo para otro video o empresa

1. **Logo:** Reemplaza `assets/logo.png` (preferiblemente PNG con fondo transparente).
2. **Colores y textos (`render_scene.html`):**
   - Paleta principal: `NAVY`, `NAVY_DARK`, `RED`, `WHITE`.
   - Eslogan en `drawIntro(t)` y `drawOutro(t)`.
   - Títulos del mapa en `drawMapHUD(t)`.
3. **Ubicaciones (`render_scene.html`):**
   - Edita el arreglo `LOCATIONS` con `badge`, `subtitle`, `address`, `lon`, `lat` y `provinceName`.
   - Si agregas o quitas ubicaciones, ajusta las constantes de tiempo (`T_LOC1_START`, `T_LOC2_START`, `T_COV_START`, `T_OUTRO_START`, `DURATION`).
4. **Regiones y colores (`render_scene.html`):**
   - Ajusta `REGION_PROVINCES` y `REGION_COLORS` según las regiones o provincias que quieras destacar.
5. **Música (`make_music.ps1`):**
   - Actualiza la duración en la última línea (`[MusicGen]::Generate(..., 28.0)`) para que coincida exactamente con `DURATION` en `render_scene.html`.

---

## Cómo renderizar

### Requisitos en Windows
- **Microsoft Edge** (o Google Chrome)
- **FFmpeg** instalado (por ejemplo vía `winget install Gyan.FFmpeg`)

### Pasos
1. Generar la pista musical (si cambiaste la duración o la melodía):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\make_music.ps1
   ```
2. Renderizar los cuadros 3D y codificar el `.mp4`:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\render_video.ps1
   ```
   *(El script levanta un servidor HTTP temporal en `http://127.0.0.1:8765/`, captura cada cuadro de forma determinista con Edge Headless y genera `COMPUMAX_Ubicaciones.mp4`. Al finalizar puedes borrar la carpeta temporal `frames/`).*
# Generador-de-Videos-Corporativos-3D-Mapa-de-Ecuador-
