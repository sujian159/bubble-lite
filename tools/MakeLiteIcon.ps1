# 生成带 Lite 角标的 assets\app.ico（256/128/64/48/32/24/16 七帧 + PNG 压缩）
# 用法：pwsh -File tools\MakeLiteIcon.ps1

Add-Type -AssemblyName System.Drawing

$asset = Split-Path -Parent $PSScriptRoot
$src   = Join-Path $asset 'app-1024.png'
$outIco = Join-Path $asset 'app.ico'
$prevDir = Join-Path $env:TEMP 'lite_icons'
New-Item -ItemType Directory -Force -Path $prevDir | Out-Null

$sizes = @(256,128,64,48,32,24,16)

# 每个尺寸的标签参数：胶囊高、字号、文字
function Get-Badge($s) {
    switch ($s) {
        256 { return @{ h = 60.0; text = 'Lite'; font = 42.0 } }
        128 { return @{ h = 32.0; text = 'Lite'; font = 22.5 } }
        64  { return @{ h = 17.0; text = 'Lite'; font = 12.0 } }
        48  { return @{ h = 14.0; text = 'Lite'; font = 9.5 } }
        32  { return @{ h = 11.5; text = 'L';    font = 8.8 } }
        24  { return @{ h = 0.0;  text = 'none'; font = 0.0 } }
        16  { return @{ h = 0.0;  text = 'none'; font = 0.0 } }
    }
}

$img = [Drawing.Image]::FromFile($src)
$frames = @{}

foreach ($s in $sizes) {
    $bmp = New-Object Drawing.Bitmap $s, $s, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([Drawing.Color]::Transparent)
    $g.DrawImage($img, (New-Object Drawing.Rectangle 0, 0, $s, $s))

    $b = Get-Badge $s
    if ($b.text -eq 'none') {
        $pf = Join-Path $prevDir ("icon_{0}.png" -f $s)
        $bmp.Save($pf, [Drawing.Imaging.ImageFormat]::Png)
        $frames[$s] = $pf
        $g.Dispose(); $bmp.Dispose()
        continue
    }
    $bh = $b.h
    $padX = $bh * 0.42
    $margin = [Math]::Max(1.0, $s * 0.075)

    # 先量文字宽度决定胶囊宽
    $tw = 0.0
    $font = $null
    if ($b.text -ne '') {
        $font = New-Object Drawing.Font 'Segoe UI', $b.font, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
        $sz = $g.MeasureString($b.text, $font)
        $tw = $sz.Width * 0.94
    } else {
        $tw = $bh * 1.1
    }
    $bw = [Math]::Max($bh * 1.15, $tw + $padX * 2)
    $x = $s - $margin - $bw
    $y = $s - $margin - $bh

    $rect = New-Object Drawing.RectangleF $x, $y, $bw, $bh
    $r = $bh / 2.0
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
    $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
    $path.CloseFigure()

    $fill = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(205, 18, 24, 36))
    $g.FillPath($fill, $path)
    if ($s -ge 48) {
        $penW = [Math]::Max(1.0, $s / 256.0 * 2.0)
        $pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb(70, 255, 255, 255)), $penW
        $g.DrawPath($pen, $path)
        $pen.Dispose()
    }
    $fill.Dispose()

    if ($font -ne $null) {
        $sf = New-Object Drawing.StringFormat
        $sf.Alignment = [Drawing.StringAlignment]::Center
        $sf.LineAlignment = [Drawing.StringAlignment]::Center
        $tb = New-Object Drawing.SolidBrush ([Drawing.Color]::White)
        $g.DrawString($b.text, $font, $tb, $rect, $sf)
        $tb.Dispose(); $sf.Dispose(); $font.Dispose()
    }
    $path.Dispose()
    $g.Dispose()

    $pf = Join-Path $prevDir ("icon_{0}.png" -f $s)
    $bmp.Save($pf, [Drawing.Imaging.ImageFormat]::Png)
    $frames[$s] = $pf
    $bmp.Dispose()
}
$img.Dispose()

# 拼一张预览：各尺寸横向放大观察
$big = New-Object Drawing.Bitmap 1100, 320, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$bg = [Drawing.Graphics]::FromImage($big)
$bg.Clear([Drawing.Color]::FromArgb(245,245,248))
$x = 20
$scale = 1
foreach ($s in @(256,128,64,48,32,24,16)) {
    $im = [Drawing.Image]::FromFile($frames[$s])
    $show = if ($s -lt 48) { 90 } else { $s }
    $bg.InterpolationMode = 'NearestNeighbor'
    $bg.DrawImage($im, $x, 20, $show, $show)
    $bg.InterpolationMode = 'HighQualityBicubic'
    $im.Dispose()
    $x += $show + 20
}
$bg.Dispose()
$big.Save((Join-Path $prevDir 'preview.png'), [Drawing.Imaging.ImageFormat]::Png)
$big.Dispose()

# 组装 ico（全部 PNG 帧）
$ms = New-Object System.IO.MemoryStream
$bw = New-Object System.IO.BinaryWriter $ms
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
$datas = @()
foreach ($s in $sizes) {
    $bytes = [IO.File]::ReadAllBytes($frames[$s])
    $datas += ,$bytes
    $dim = if ($s -ge 256) { 0 } else { $s }
    $bw.Write([byte]$dim); $bw.Write([byte]$dim)
    $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([UInt16]1); $bw.Write([UInt16]32)
    $bw.Write([UInt32]$bytes.Length); $bw.Write([UInt32]$offset)
    $offset += $bytes.Length
}
foreach ($bytes in $datas) { $bw.Write($bytes) }
$bw.Flush()
[IO.File]::WriteAllBytes($outIco, $ms.ToArray())
$bw.Dispose(); $ms.Dispose()

"ico -> $outIco  $((Get-Item $outIco).Length) 字节"
"preview -> $(Join-Path $prevDir 'preview.png')"