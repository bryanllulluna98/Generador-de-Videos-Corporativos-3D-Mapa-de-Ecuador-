# AGENTS.md — Guía técnica para agentes

Este repositorio genera videos corporativos 3D en `.mp4` mediante renderizado determinista cuadro a cuadro en el navegador y codificación con FFmpeg.

## Arquitectura clave

1. **Escena (`render_scene.html`)**
   - Combina un canvas WebGL (`#gl-canvas`, Three.js `0.160.0` UMD en `assets/three.min.js`) con un canvas de interfaz 2D (`#overlay-canvas`) y los compone en `compCanvas` (`1280×720`).
   - En modo render (`?render=1`), avanza cuadro por cuadro a `FPS = 30` (`t = f / FPS`) y envía cada JPEG por `POST /frame?n=XXXXX` al servidor local, finalizando con `POST /done`.
   - Para previsualizar un instante concreto en navegador, usar `?t=8.5`.
2. **Mapa de Ecuador (`assets/ecuador_provinces.geojson`)**
   - Contiene las 24 provincias (GeoBoundaries ADM1 simplificado).
   - **Galápagos se omite intencionalmente** en `initAssets()` para mantener el encuadre en el Ecuador continental.
   - Usar siempre `normName()` (NFD sin tildes + minúsculas) al comparar nombres de provincias (`Bolívar`, `Cañar`, `Los Ríos`, `Manabí`, `Sucumbíos`, `Santo Domingo de los Tsáchilas`).
3. **Orquestador (`render_video.ps1`)**
   - Inicia `System.Net.HttpListener` en `http://127.0.0.1:8765/`.
   - Ejecuta `msedge.exe` con `--headless=new --enable-webgl --use-gl=angle --use-angle=swiftshader`.
   - Busca `ffmpeg.exe` dentro de `$env:LOCALAPPDATA\Microsoft\WinGet\Packages` y codifica con `-c:v libx264 -pix_fmt yuv420p -crf 18 -c:a aac -b:a 192k -movflags +faststart`.
4. **Música (`make_music.ps1`)**
   - Sintetiza `assets/music.wav` (44.1 kHz estéreo) usando C# inline en PowerShell.

## Reglas al modificar este proyecto

- **Sincronizar duración:** Si modificas `DURATION` en `render_scene.html`, actualiza exactamente el mismo valor en la llamada `[MusicGen]::Generate(..., <segundos>)` de `make_music.ps1` y vuelve a ejecutar `make_music.ps1` antes de `render_video.ps1`.
- **Ejecución de `render_video.ps1`:** Requiere permiso fuera de sandbox si el entorno restringe `System.Net.HttpListener` (enlace de puerto local `8765`).
- **Limpieza:** `render_video.ps1` crea la carpeta `frames/` con cientos de archivos `.jpg`; elimínala después de verificar que el `.mp4` final quedó correcto.
- **Verificación:** Inspecciona siempre el `.mp4` resultante tras un nuevo render para confirmar encuadres, tiempos de transición y legibilidad de tarjetas/etiquetas.
