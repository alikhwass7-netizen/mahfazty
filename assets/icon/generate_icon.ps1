Add-Type -AssemblyName System.Drawing

$width = 1024
$height = 1024
$bitmap = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)

$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

# 1. Background Gradient (FinTech Emerald & Deep Midnight Blue)
$rect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $rect,
    [System.Drawing.Color]::FromArgb(255, 13, 27, 42),
    [System.Drawing.Color]::FromArgb(255, 10, 61, 98),
    45.0
)
$graphics.FillRectangle($bgBrush, $rect)

# 2. Glowing radial circles for modern lighting effect
$glowBrush1 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 16, 185, 129))
$graphics.FillEllipse($glowBrush1, 400, 150, 500, 500)

$glowBrush2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(35, 14, 165, 233))
$graphics.FillEllipse($glowBrush2, 120, 450, 450, 450)

# Helper function to create rounded rectangle
function Get-RoundedRect($r, $radius) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $radius * 2
    $path.AddArc($r.X, $r.Y, $d, $d, 180, 90)
    $path.AddArc($r.X + $r.Width - $d, $r.Y, $d, $d, 270, 90)
    $path.AddArc($r.X + $r.Width - $d, $r.Y + $r.Height - $d, $d, $d, 0, 90)
    $path.AddArc($r.X, $r.Y + $r.Height - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

# 3. Main Modern Wallet Card
$walletRect = New-Object System.Drawing.Rectangle(212, 280, 600, 460)
$walletPath = Get-RoundedRect $walletRect 80

# Wallet Drop Shadow
$shadowRect = New-Object System.Drawing.Rectangle(222, 300, 600, 460)
$shadowPath = Get-RoundedRect $shadowRect 80
$shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(90, 0, 0, 0))
$graphics.FillPath($shadowBrush, $shadowPath)

# Wallet Body Gradient (Emerald Green / Teal)
$walletBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $walletRect,
    [System.Drawing.Color]::FromArgb(255, 16, 185, 129),
    [System.Drawing.Color]::FromArgb(255, 5, 150, 105),
    135.0
)
$graphics.FillPath($walletBrush, $walletPath)

# 4. Top Card Emerging (Golden Credit Card)
$cardRect = New-Object System.Drawing.Rectangle(272, 190, 480, 240)
$cardPath = Get-RoundedRect $cardRect 40
$cardBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $cardRect,
    [System.Drawing.Color]::FromArgb(255, 245, 158, 11),
    [System.Drawing.Color]::FromArgb(255, 217, 119, 6),
    60.0
)
$graphics.FillPath($cardBrush, $cardPath)

# Gold Card Chip
$chipRect = New-Object System.Drawing.Rectangle(320, 240, 70, 55)
$chipPath = Get-RoundedRect $chipRect 10
$chipBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 254, 243, 199))
$graphics.FillPath($chipBrush, $chipPath)

# Re-draw front flap of wallet for layered depth
$flapRect = New-Object System.Drawing.Rectangle(212, 330, 600, 410)
$flapPath = Get-RoundedRect $flapRect 80
$flapBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $flapRect,
    [System.Drawing.Color]::FromArgb(255, 16, 185, 129),
    [System.Drawing.Color]::FromArgb(255, 4, 120, 87),
    90.0
)
$graphics.FillPath($flapBrush, $flapPath)

# Wallet Flap Clip / Clasp (Golden Lock / Clasp)
$claspRect = New-Object System.Drawing.Rectangle(630, 480, 182, 110)
$claspPath = Get-RoundedRect $claspRect 40
$claspBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $claspRect,
    [System.Drawing.Color]::FromArgb(255, 251, 191, 36),
    [System.Drawing.Color]::FromArgb(255, 217, 119, 6),
    45.0
)
$graphics.FillPath($claspBrush, $claspPath)

# Golden clasp circle / button
$claspDotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 255, 255))
$graphics.FillEllipse($claspDotBrush, 730, 520, 32, 32)

# 5. Financial Growth Indicator / Arrow Icon
$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 255, 255, 255), 18)
$pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

# Elegant upward trend line
$graphics.DrawLine($pen, 300, 600, 390, 520)
$graphics.DrawLine($pen, 390, 520, 460, 560)
$graphics.DrawLine($pen, 460, 560, 560, 450)

# Arrow head
$arrowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 255, 255), 18)
$arrowPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$arrowPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$graphics.DrawLine($arrowPen, 490, 450, 560, 450)
$graphics.DrawLine($arrowPen, 560, 450, 560, 520)

# Output path
$outputPath = "assets\icon\app_icon.png"
$bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

$graphics.Dispose()
$bitmap.Dispose()

Write-Output "App Icon successfully created at $outputPath"

