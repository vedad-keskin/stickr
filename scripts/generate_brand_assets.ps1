$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$brandRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$brandMaster = Join-Path $brandRoot 'design/brand/stickr-master.png'
$brandSource = [System.Drawing.Bitmap]::new($brandMaster)

function Save-BrandImage {
    param([string]$Path, [int]$Size, [int]$Inset = 0, [switch]$Monochrome)
    $destination = Join-Path $brandRoot $Path
    New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
    $bitmap = [System.Drawing.Bitmap]::new($Size, $Size)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $attributes = [System.Drawing.Imaging.ImageAttributes]::new()
    try {
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        if ($Monochrome) {
            $graphics.Clear([System.Drawing.Color]::Transparent)
            # Preserve the artwork's light shapes as white ink; its dark navy becomes transparent.
            $matrix = [System.Drawing.Imaging.ColorMatrix]::new()
            $matrix.Matrix00 = 0; $matrix.Matrix11 = 0; $matrix.Matrix22 = 0
            $matrix.Matrix40 = 1; $matrix.Matrix41 = 1; $matrix.Matrix42 = 1
            $matrix.Matrix03 = 1.063; $matrix.Matrix13 = 3.576; $matrix.Matrix23 = 0.361
            $matrix.Matrix33 = 0; $matrix.Matrix43 = -0.30
            $attributes.SetColorMatrix($matrix)
        } else {
            $graphics.Clear([System.Drawing.ColorTranslator]::FromHtml('#020B22'))
        }
        $rect = [System.Drawing.Rectangle]::new($Inset, $Inset, $Size - 2 * $Inset, $Size - 2 * $Inset)
        $graphics.DrawImage($brandSource, $rect, 0, 0, $brandSource.Width, $brandSource.Height, [System.Drawing.GraphicsUnit]::Pixel, $attributes)
        $bitmap.Save($destination, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $attributes.Dispose()
        $graphics.Dispose()
        $bitmap.Dispose()
    }
}

try {
    if ($brandSource.Width -ne $brandSource.Height) { throw 'The approved master must be square.' }
    Copy-Item -LiteralPath $brandMaster -Destination (Join-Path $brandRoot 'assets/logo.png')
    Save-BrandImage 'design/brand/stickr-monochrome.png' 1024 -Monochrome
    # Android 12 masks the outer third: keep the complete crest in the central 192/288 dp.
    Save-BrandImage 'android/app/src/main/res/drawable-nodpi/brand_splash.png' 864 144
    Save-BrandImage 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png' 192
    Save-BrandImage 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png' 384
    Save-BrandImage 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png' 576
    Save-BrandImage 'design/brand/stickr-play-icon.png' 512
    Save-BrandImage 'stickr_web/public/brand/stickr.png' 512
    Push-Location $brandRoot
    try {
        dart run flutter_launcher_icons
        if ($LASTEXITCODE -ne 0) { throw 'Platform icon generation failed.' }
        # The generator resizes maskable web icons without adding their safe-area padding.
        Save-BrandImage 'web/icons/Icon-maskable-192.png' 192 24
        Save-BrandImage 'web/icons/Icon-maskable-512.png' 512 64
    } finally {
        Pop-Location
    }
} finally {
    $brandSource.Dispose()
}
