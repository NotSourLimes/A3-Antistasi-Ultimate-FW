# Read only explicit saves from the owner's fitting profile. No SQF is executed.
$profile = Join-Path (Split-Path -Parent $PSScriptRoot) '.afw-local/solo-test/fitting-profile'
if (Test-Path -LiteralPath $profile) {
    foreach ($rpt in (Get-ChildItem -LiteralPath $profile -Filter '*.rpt' -File | Sort-Object LastWriteTime -Descending)) {
        $chunks = @()
        $complete = $null
        foreach ($hit in (Select-String -LiteralPath $rpt.FullName -SimpleMatch '[AFW PMC ')) {
            if ($hit.Line -match '\[AFW PMC BEGIN\]$') { $chunks = @() }
            if ($hit.Line -match '\[AFW PMC DATA\] (.*)$') { $chunks += $Matches[1] }
            if ($hit.Line -match '\[AFW PMC SAVED\] (\d+)$' -and $chunks.Count -eq [int]$Matches[1]) {
                $draft = ConvertFrom-Json -InputObject ($chunks -join '')
                if ($draft[0] -eq 1 -and $draft[1] -eq 'PMC Field Draft' -and $draft[2].Count -eq 10) {
                    $complete = [ordered]@{name=$draft[1]; loadout=$draft[2]}
                }
            }
        }
        if ($null -ne $complete) { $complete | ConvertTo-Json -Depth 40; return }
    }
}
Write-Output 'No owner draft has been saved from the fitting room.'
