param([ValidateSet('en', 'bs')][string]$Language = 'en')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$brandRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$fonts = [System.Drawing.Text.PrivateFontCollection]::new()
$fonts.AddFontFile((Join-Path $brandRoot 'stickr_web/public/fonts/orbitron.ttf'))
$fonts.AddFontFile((Join-Path $brandRoot 'stickr_web/public/fonts/inter.ttf'))
$bitmap = [System.Drawing.Bitmap]::new(1024, 500, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$logo = [System.Drawing.Image]::FromFile((Join-Path $brandRoot 'design/brand/stickr-master.png'))
$cream = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml('#FEE0A8'))
$green = [System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#145234'), 2)
$orange = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml('#EA750A'))
$titleFont = [System.Drawing.Font]::new(($fonts.Families | Where-Object Name -eq 'Orbitron'), 64, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$bodyFont = [System.Drawing.Font]::new(($fonts.Families | Where-Object Name -eq 'Inter'), 27, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$studioFont = [System.Drawing.Font]::new(($fonts.Families | Where-Object Name -eq 'Orbitron'), 15, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
try {
    $graphics.Clear([System.Drawing.ColorTranslator]::FromHtml('#020B22'))
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.DrawRectangle($green, 24, 24, 975, 451)
    $graphics.DrawLine($green, 614, 64, 614, 436)
    $graphics.DrawString('STICKR', $titleFont, $cream, 66, 112)
    $graphics.FillRectangle($orange, 72, 218, 116, 5)
    $tagline = if ($Language -eq 'bs') { "Va$([char]0x0161)e kolekcije.`nVa$([char]0x0161) napredak." } else { "Your collections.`nYour progress." }
    $graphics.DrawString($tagline, $bodyFont, $cream, 70, 250)
    $graphics.DrawString('NIGHTFALL STUDIO', $studioFont, $cream, 72, 404)
    $graphics.DrawImage($logo, [System.Drawing.Rectangle]::new(650, 88, 324, 324))
    $filename = if ($Language -eq 'bs') { 'stickr-play-feature-bs.png' } else { 'stickr-play-feature.png' }
    $destination = Join-Path $brandRoot "design/brand/$filename"
    $bitmap.Save($destination, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Output "Created $destination (1024 x 500, RGB PNG)."
} finally {
    $studioFont.Dispose(); $bodyFont.Dispose(); $titleFont.Dispose()
    $orange.Dispose(); $green.Dispose(); $cream.Dispose(); $logo.Dispose()
    $graphics.Dispose(); $bitmap.Dispose(); $fonts.Dispose()
}
