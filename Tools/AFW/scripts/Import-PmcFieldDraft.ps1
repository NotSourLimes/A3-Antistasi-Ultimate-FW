# Run from the fork before packing. The companion owns the private fitting profile.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ProjectRoot)
$ErrorActionPreference = 'Stop'
$reader = Join-Path $ProjectRoot 'scripts/Read-PmcDraft.ps1'
if (!(Test-Path -LiteralPath $reader -PathType Leaf)) { throw "Missing project reader: $reader" }
$raw = (& $reader) -join [Environment]::NewLine
$record = ConvertFrom-Json -InputObject $raw
if ($record.name -cne 'PMC Field Draft' -or $record.loadout -isnot [array] -or $record.loadout.Count -ne 10) {
    throw 'A completed ten-slot PMC Field Draft is required. The current issue was preserved.'
}
# Only loadout data goes to source control. Constrain leaves to item class names and counts.
function Test-LoadoutValue($value) {
    if ($value -is [array]) {
        foreach ($item in $value) { if (!(Test-LoadoutValue $item)) { return $false } }
        return $true
    }
    if ($value -is [string]) { return ($value -cmatch '^[a-zA-Z0-9_]*$') }
    return (($value -is [int] -or $value -is [long]) -and $value -ge 0)
}
if (!(Test-LoadoutValue $record.loadout)) { throw 'Invalid loadout data. Original issue retained.' }
foreach ($index in 0,1,2,3,4,5,8,9) {
    if ($record.loadout[$index] -isnot [array]) { throw "Invalid equipment slot $index." }
}
foreach ($index in 6,7) {
    if ($record.loadout[$index] -isnot [string]) { throw "Invalid equipment slot $index." }
}
$target = (Resolve-Path (Join-Path $PSScriptRoot '../../../A3A/addons/afw_district/pmcFieldDraft.sqf')).Path
$data = ConvertTo-Json -InputObject $record.loadout -Depth 50 -Compress
$temp = $target + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
$backup = $temp + '.bak'
try {
    [IO.File]::WriteAllText($temp, $data + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
    [IO.File]::Replace($temp, $target, $backup)
    [IO.File]::Delete($backup)
} finally {
    if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
}
Write-Output "Imported PMC Field Draft to $target. Review the data diff and rebuild before deployment."
