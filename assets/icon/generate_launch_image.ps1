Add-Type -AssemblyName System.Drawing

$src = [System.Drawing.Image]::FromFile("assets\icon\app_icon.png")

# Sizes for LaunchImage
$sizes = @{
    "ios\Runner\Assets.xcassets\LaunchImage.imageset\LaunchImage.png" = 120
    "ios\Runner\Assets.xcassets\LaunchImage.imageset\LaunchImage@2x.png" = 240
    "ios\Runner\Assets.xcassets\LaunchImage.imageset\LaunchImage@3x.png" = 360
}

foreach ($dest in $sizes.Keys) {
    $size = $sizes[$dest]
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    
    # Rounded clip for modern icon appearance in splash
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $r = [int]($size * 0.22)
    $d = $r * 2
    $path.AddArc(0, 0, $d, $d, 180, 90)
    $path.AddArc($size - $d, 0, $d, $d, 270, 90)
    $path.AddArc($size - $d, $size - $d, $d, $d, 0, 90)
    $path.AddArc(0, $size - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    
    $g.SetClip($path)
    $g.DrawImage($src, 0, 0, $size, $size)
    $g.ResetClip()
    
    $bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
}

$src.Dispose()
Write-Output "Launch images created successfully!"

