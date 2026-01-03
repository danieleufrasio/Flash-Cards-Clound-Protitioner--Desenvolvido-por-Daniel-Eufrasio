# PowerShell - Rode: powershell -ExecutionPolicy Bypass -File setup_ios_single_image.ps1

$img = "minha_imagem.png"  # Sua imagem AWS aqui

$targetDir = "ios\Runner\Assets.xcassets\LaunchImage.imageset\"
New-Item -ItemType Directory -Force -Path $targetDir

# Redimensiona com .NET (sem dependências externas)
Add-Type -AssemblyName System.Drawing

function Resize-Image {
    param($inputPath, $outputPath, $width, $height)
    $img = [System.Drawing.Image]::FromFile($inputPath)
    $bitmap = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.DrawImage($img, 0, 0, $width, $height)
    $bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $img.Dispose()
    $bitmap.Dispose()
}

Resize-Image $img ($targetDir + "LaunchImage@2x.png") 1024 1024
Resize-Image $img ($targetDir + "LaunchImage.png") 400 400
Resize-Image $img ($targetDir + "LaunchImage@3x.png") 180 180
Resize-Image $img ($targetDir + "LaunchImage@2x~iphone.png") 120 120
Resize-Image $img ($targetDir + "LaunchImage@2x_small.png") 58 58
Resize-Image $img ($targetDir + "LaunchImage@3x_small.png") 87 87

# Contents.json
$json = @'
{
  "images": [
    {"size": "1024x1024", "idiom": "universal", "filename": "LaunchImage@2x.png", "scale": "2x"},
    {"size": "400x400", "idiom": "universal", "filename": "LaunchImage.png", "scale": "1x"},
    {"size": "180x180", "idiom": "iphone", "filename": "LaunchImage@3x.png", "scale": "3x"},
    {"size": "120x120", "idiom": "iphone", "filename": "LaunchImage@2x~iphone.png", "scale": "2x"},
    {"size": "58x58", "idiom": "iphone", "filename": "LaunchImage@2x_small.png", "scale": "2x"},
    {"size": "87x87", "idiom": "iphone", "filename": "LaunchImage@3x_small.png", "scale": "3x"}
  ],
  "info": {"version": 1, "author": "xcode"}
}
'@
$json | Out-File -FilePath ($targetDir + "Contents.json") -Encoding UTF8

Write-Host "✅ LaunchImage pronto! Verifique: $targetDir" -ForegroundColor Green
Write-Host "Agora: flutter build ios --release" -ForegroundColor Yellow
