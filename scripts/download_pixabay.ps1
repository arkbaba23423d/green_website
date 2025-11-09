# Download Pixabay images by extracting og:image meta tag from page
param()
$images = @(
    @{ url = 'https://pixabay.com/photos/plastic-recycling-bottles-factory-4096999/'; file = 'images/recycling-plant.jpg' },
    @{ url = 'https://pixabay.com/photos/solar-panels-solar-energy-solar-1933935/'; file = 'images/organic-farm.jpg' },
    @{ url = 'https://pixabay.com/photos/solar-energy-solar-panels-roof-274899/'; file = 'images/solar-school.jpg' },
    @{ url = 'https://pixabay.com/photos/bamboo-toothbrush-eco-friendly-4497703/'; file = 'images/eco-products.jpg' },
    @{ url = 'https://pixabay.com/photos/electric-scooter-transport-vehicle-6595071/'; file = 'images/electric-scooter.jpg' },
    @{ url = 'https://pixabay.com/photos/green-building-sustainability-ecology-4399969/'; file = 'images/green-building.jpg' }
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
$imagesDir = Join-Path $root '..\images' | Resolve-Path -ErrorAction SilentlyContinue
if (-not $imagesDir) {
    New-Item -ItemType Directory -Path (Join-Path $root '..\images') | Out-Null
}

foreach ($item in $images) {
    try {
        Write-Host "Fetching page: $($item.url)" -ForegroundColor Cyan
        $page = Invoke-WebRequest -Uri $item.url -Headers @{ 'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'} -UseBasicParsing -ErrorAction Stop
        $content = $page.Content
        # Try to extract og:image
        $imgUrl = $null
        if ($content -match '<meta\s+property="og:image"\s+content="(?<img>[^"]+)"') { $imgUrl = $matches['img'] }
        elseif ($content -match '<meta\s+name="og:image"\s+content="(?<img>[^"]+)"') { $imgUrl = $matches['img'] }
        else {
            # fallback: look for largest jpg/png link
            $links = ($content -match 'https?:\\/\\/[^\"'']+\.(jpg|jpeg|png)') | Out-Null
            $m = [regex]::Matches($content, 'https?:\\/\\/[^\"'']+\.(jpg|jpeg|png)')
            if ($m.Count -gt 0) { $imgUrl = $m[0].Value }
        }

        if (-not $imgUrl) {
            Write-Host "Could not find image URL on page: $($item.url)" -ForegroundColor Yellow
            continue
        }

        # Normalize URL (unescape slashes if necessary)
        $imgUrl = $imgUrl -replace '&amp;','&'

        $outPath = Join-Path (Join-Path $root '..') $item.file
        Write-Host "Downloading: $imgUrl -> $outPath" -ForegroundColor Green
        Invoke-WebRequest -Uri $imgUrl -OutFile $outPath -Headers @{ 'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'} -UseBasicParsing -ErrorAction Stop
        Write-Host "Saved: $outPath" -ForegroundColor Green
    }
    catch {
        Write-Host "Error downloading $($item.url): $_" -ForegroundColor Red
    }
}

Write-Host "Download script finished." -ForegroundColor Cyan
