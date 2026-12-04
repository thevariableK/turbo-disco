# Links the TurboDisco addon folder into your WoW AddOns directory so edits
# here show up in-game after a /reload. Uses a directory junction (no admin needed).
param(
    [string]$WowPath = "C:\Program Files (x86)\World of Warcraft\_retail_"
)

$addOns = Join-Path $WowPath "Interface\AddOns"
$source = Join-Path $PSScriptRoot "TurboDisco"
$target = Join-Path $addOns "TurboDisco"

if (-not (Test-Path $addOns)) {
    Write-Error "AddOns folder not found at '$addOns'. Pass -WowPath '<your WoW>\_retail_'."
    exit 1
}

if (Test-Path $target) {
    Write-Host "Already exists: $target"
    exit 0
}

New-Item -ItemType Junction -Path $target -Target $source | Out-Null
Write-Host "Linked $target -> $source"
