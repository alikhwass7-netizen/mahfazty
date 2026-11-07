Add-Type -AssemblyName System.Drawing

$rawDir = Join-Path $PSScriptRoot "..\assets\screenshots\raw"
$outDir = Join-Path $PSScriptRoot "..\assets\screenshots\app_store"

if (-not (Test-Path $rawDir)) {
    New-Item -ItemType Directory -Force -Path $rawDir | Out-Null
}
if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$images = Get-ChildItem -Path $rawDir -Include *.png, *.jpg, *.jpeg -File

if ($images.Count -eq 0) {
    Write-Host "لا توجد صور في مجلد: assets\screenshots\raw" -ForegroundColor Yellow
    Write-Host "ضع لقطات الشاشة المأخوذة من الهاتف داخل assets\screenshots\raw ثم أعد تشغيل السكربت." -ForegroundColor Cyan
    exit 0
}

# Standard Apple App Store 6.7" / 6.9" dimensions
$targetWidth = 1290
$targetHeight = 2796

# Rounded rectangle helper
function Draw-RoundedRect($graphics, $brush, $rect, $radius) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $radius * 2
    $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
    $path.AddArc($rect.X + $rect.Width - $d, $rect.Y, $d, $d, 270, 90)
    $path.AddArc($rect.X + $rect.Width - $d, $rect.Y + $rect.Height - $d, $d, $d, 0, 90)
    $path.AddArc($rect.X, $rect.Y + $rect.Height - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $graphics.FillPath($brush, $path)
    return $path
}

$count = 0
foreach ($imgFile in $images) {
    $count++
    $outPath = Join-Path $outDir ("app_store_screenshot_" + $count + ".png")
    
    $canvas = New-Object System.Drawing.Bitmap($targetWidth, $targetHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($canvas)
    
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    # 1. Background Gradient (FinTech Emerald to Dark Slate)
    $bgRect = New-Object System.Drawing.Rectangle(0, 0, $targetWidth, $targetHeight)
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        $bgRect,
        [System.Drawing.Color]::FromArgb(255, 15, 118, 110),
        [System.Drawing.Color]::FromArgb(255, 4, 47, 46),
        45.0
    )
    $g.FillRectangle($bgBrush, $bgRect)

    # 2. Glowing Ambient Lighting Circles
    $glowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(35, 20, 184, 166))
    $g.FillEllipse($glowBrush, 200, 150, 900, 900)

    # 3. Load user screenshot
    $srcImg = [System.Drawing.Image]::FromFile($imgFile.FullName)

    # Frame properties (iPhone Screen placement)
    $phoneWidth = 1060
    $phoneHeight = [int]($phoneWidth * ($srcImg.Height / $srcImg.Width))
    if ($phoneHeight -gt 2250) {
        $phoneHeight = 2250
        $phoneWidth = [int]($phoneHeight * ($srcImg.Width / $srcImg.Height))
    }

    $phoneX = [int](($targetWidth - $phoneWidth) / 2)
    $phoneY = [int]($targetHeight - $phoneHeight - 120)

    # Phone drop shadow
    $shadowRect = New-Object System.Drawing.Rectangle($phoneX + 10, $phoneY + 25, $phoneWidth, $phoneHeight)
    $shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(100, 0, 0, 0))
    $null = Draw-RoundedRect $g $shadowBrush $shadowRect 60

    # Draw screenshot inside rounded frame
    $screenRect = New-Object System.Drawing.Rectangle($phoneX, $phoneY, $phoneWidth, $phoneHeight)
    
    $clipPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 60 * 2
    $clipPath.AddArc($screenRect.X, $screenRect.Y, $d, $d, 180, 90)
    $clipPath.AddArc($screenRect.X + $screenRect.Width - $d, $screenRect.Y, $d, $d, 270, 90)
    $clipPath.AddArc($screenRect.X + $screenRect.Width - $d, $screenRect.Y + $screenRect.Height - $d, $d, $d, 0, 90)
    $clipPath.AddArc($screenRect.X, $screenRect.Y + $screenRect.Height - $d, $d, $d, 90, 90)
    $clipPath.CloseFigure()

    $g.SetClip($clipPath)
    $g.DrawImage($srcImg, $screenRect)
    $g.ResetClip()

    # Sleek Phone Outer Border
    $borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(80, 255, 255, 255), 6)
    $g.DrawPath($borderPen, $clipPath)

    # Top Dynamic Island Pill
    $islandWidth = 240
    $islandHeight = 65
    $islandX = [int](($targetWidth - $islandWidth) / 2)
    $islandY = $phoneY + 25
    $islandRect = New-Object System.Drawing.Rectangle($islandX, $islandY, $islandWidth, $islandHeight)
    $islandBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 10, 10, 10))
    $null = Draw-RoundedRect $g $islandBrush $islandRect 32

    # Save final result
    $canvas.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $srcImg.Dispose()
    $canvas.Dispose()
    $g.Dispose()

    Write-Host "تم إنشاء سكرين شوت معتمدة لـ App Store: $outPath" -ForegroundColor Green
}

Write-Host "`nتم الانتهاء بنجاح! المقاس: 1290x2796 بكسل جاهزة للرفع المباشر على App Store Connect." -ForegroundColor Cyan

