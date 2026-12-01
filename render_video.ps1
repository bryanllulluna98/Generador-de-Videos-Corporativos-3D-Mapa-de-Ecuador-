$ErrorActionPreference = 'Stop'
$root = "c:\Users\USER\Documents\asdasf"
$framesDir = Join-Path $root "frames"
if (Test-Path $framesDir) { Remove-Item $framesDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $framesDir | Out-Null

$listener = New-Object System.Net.HttpListener
$port = 8765
$listener.Prefixes.Add("http://127.0.0.1:$port/")
$listener.Start()
Write-Host "HTTP server listening on http://127.0.0.1:$port/"

$edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if (-not (Test-Path $edgePath)) {
  $edgePath = "C:\Program Files\Google\Chrome\Application\chrome.exe"
}
$userData = Join-Path $env:TEMP "compumax_edge_profile"
$proc = Start-Process -FilePath $edgePath -ArgumentList @(
  "--headless=new",
  "--enable-webgl",
  "--use-gl=angle",
  "--use-angle=swiftshader",
  "--ignore-gpu-blocklist",
  "--window-size=1280,720",
  "--user-data-dir=$userData",
  "http://127.0.0.1:$port/render_scene.html?render=1"
) -PassThru

$done = $false
$frameCount = 0
$mimeMap = @{
  ".html" = "text/html; charset=utf-8"
  ".js"   = "application/javascript; charset=utf-8"
  ".png"  = "image/png"
  ".geojson" = "application/json; charset=utf-8"
}

try {
  while (-not $done) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    $res = $ctx.Response
    $path = $req.Url.AbsolutePath

    if ($path -eq "/frame" -and $req.HttpMethod -eq "POST") {
      $n = $req.QueryString["n"]
      $outFile = Join-Path $framesDir "frame_$n.jpg"
      $fs = [System.IO.File]::Create($outFile)
      $req.InputStream.CopyTo($fs)
      $fs.Close()
      $frameCount++
      if ($frameCount % 60 -eq 0) { Write-Host "Rendered $frameCount frames..." }
      $res.StatusCode = 200
      $res.Close()
    }
    elseif ($path -eq "/done") {
      Write-Host "Rendering complete! Total frames: $frameCount"
      $res.StatusCode = 200
      $res.Close()
      $done = $true
    }
    elseif ($path -eq "/error") {
      $sr = New-Object System.IO.StreamReader($req.InputStream)
      $errMsg = $sr.ReadToEnd()
      $res.StatusCode = 200
      $res.Close()
      throw "Browser render error: $errMsg"
    }
    else {
      $rel = $path.TrimStart('/').Replace('/', '\')
      $full = Join-Path $root $rel
      if (Test-Path $full -PathType Leaf) {
        $ext = [System.IO.Path]::GetExtension($full).ToLower()
        $res.ContentType = if ($mimeMap.ContainsKey($ext)) { $mimeMap[$ext] } else { "application/octet-stream" }
        $bytes = [System.IO.File]::ReadAllBytes($full)
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
      } else {
        $res.StatusCode = 404
      }
      $res.Close()
    }
  }
}
finally {
  $listener.Stop()
  if ($proc -and -not $proc.HasExited) {
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
  }
}

$ffmpeg = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Filter "ffmpeg.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
$outMp4 = Join-Path $root "COMPUMAX_Ubicaciones.mp4"
$musicWav = Join-Path $root "assets\music.wav"

Write-Host "Encoding MP4 with FFmpeg..."
& $ffmpeg -y -framerate 30 -i (Join-Path $framesDir "frame_%05d.jpg") -i $musicWav `
  -c:v libx264 -pix_fmt yuv420p -crf 18 -preset medium `
  -c:a aac -b:a 192k -shortest -movflags +faststart $outMp4

if ($LASTEXITCODE -ne 0) { throw "FFmpeg failed with exit code $LASTEXITCODE" }
Get-Item $outMp4 | Select-Object Name, Length, FullName
