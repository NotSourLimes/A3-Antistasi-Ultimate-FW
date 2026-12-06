[CmdletBinding()]
param([switch]$DeployOnly, [switch]$RhsUsaf, [switch]$Baseline, [switch]$ListOnly, [switch]$FittingRoom, [switch]$WithoutSspcm)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$localRoot = Join-Path $projectRoot '.afw-local'
$testRoot = Join-Path $localRoot 'solo-test'
$deploymentFile = Join-Path $testRoot 'deployment.json'
$profile = Join-Path $testRoot 'profile'

if ($DeployOnly) {
    $fork = (Get-Content -LiteralPath (Join-Path $localRoot 'upstream.json') -Raw | ConvertFrom-Json).RepositoryPath
    $source = Join-Path $fork 'A3A\.hemttout\build'
    $addons = Join-Path $source 'addons'
    if (!(Test-Path -LiteralPath (Join-Path $addons 'a3a_afw_district.pbo') -PathType Leaf)) {
        throw 'Build the Ultimate fork with HEMTT before deploying.'
    }

    # A new build gets a new directory, so a running game can keep using its original PBOs.
    $pboFiles = @(Get-ChildItem -LiteralPath $addons -File -Filter '*.pbo' | Sort-Object Name)
    $hashes = @($pboFiles | Get-FileHash -Algorithm SHA256)
    $hashText = ($hashes | ForEach-Object { $_.Hash }) -join ','
    $digest = [System.Security.Cryptography.SHA256]::Create()
    try {
        $revision = ([System.BitConverter]::ToString($digest.ComputeHash([System.Text.Encoding]::ASCII.GetBytes($hashText)))).Replace('-', '').Substring(0, 16)
    } finally {
        $digest.Dispose()
    }

    $mod = Join-Path $testRoot ('@AFW-' + $revision)
    $modAddons = Join-Path $mod 'addons'
    New-Item -ItemType Directory -Path $modAddons, $profile -Force | Out-Null
    foreach ($file in $pboFiles) {
        $target = Join-Path $modAddons $file.Name
        if (!(Test-Path -LiteralPath $target)) {
            Copy-Item -LiteralPath $file.FullName -Destination $target
        }
    }

    $deployed = @(Get-ChildItem -LiteralPath $modAddons -File -Filter '*.pbo' | Sort-Object Name | Get-FileHash -Algorithm SHA256)
    if (($hashes.Hash -join ',') -ne ($deployed.Hash -join ',')) {
        throw "The staged PBOs differ from the HEMTT output in $modAddons."
    }

    Get-ChildItem -LiteralPath $source -File | Copy-Item -Destination $mod -Force
    [ordered]@{
        ModPath = $mod
        PboCount = $pboFiles.Count
        DistrictSha256 = ($deployed | Where-Object { (Split-Path $_.Path -Leaf) -eq 'a3a_afw_district.pbo' }).Hash
    } | ConvertTo-Json | Set-Content -LiteralPath $deploymentFile -Encoding UTF8
    Write-Host "Deployed $($pboFiles.Count) verified PBOs to $mod"
    exit 0
}

if (!(Test-Path -LiteralPath $deploymentFile -PathType Leaf)) {
    throw 'No local solo test build is deployed. Run scripts\Start-SoloPilot.ps1 -DeployOnly after packing the fork.'
}
$mod = (Get-Content -LiteralPath $deploymentFile -Raw | ConvertFrom-Json).ModPath
if (!(Test-Path -LiteralPath (Join-Path $mod 'addons\a3a_afw_district.pbo') -PathType Leaf)) {
    throw 'The deployed solo test mod is missing. Deploy the HEMTT build again.'
}

$steamFromRegistry = try { Get-ItemPropertyValue -Path 'HKCU:\Software\Valve\Steam' -Name SteamPath -ErrorAction Stop } catch { $null }
$steamDefault = Join-Path ${env:ProgramFiles(x86)} 'Steam'
$steamRoots = @($steamFromRegistry, $steamDefault) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
$libraries = foreach ($steamRoot in $steamRoots) {
    $steamRoot
    $libraryFile = Join-Path $steamRoot 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $libraryFile) {
        foreach ($line in Get-Content -LiteralPath $libraryFile) {
            if ($line -match '^\s*"path"\s+"([^"]+)"') {
                $Matches[1].Replace('\\', '\')
            }
        }
    }
}

$gameExe = $null
$cba = $null
$rhs = $null
foreach ($library in ($libraries | Select-Object -Unique)) {
    if (!(Test-Path -LiteralPath $library -PathType Container)) { continue }
    $apps = Join-Path $library 'steamapps'
    $manifest = Join-Path $apps 'appmanifest_107410.acf'
    if (!$gameExe -and (Test-Path -LiteralPath $manifest)) {
        $manifestText = Get-Content -LiteralPath $manifest -Raw
        if ($manifestText -match '"installdir"\s+"([^"]+)"') {
            $install = Join-Path (Join-Path $apps 'common') $Matches[1]
            $candidate = Join-Path $install 'arma3_x64.exe'
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $gameExe = $candidate }
        }
    }
    if ($RhsUsaf -and !$rhs) {
        $candidate = Join-Path $apps 'workshop\content\107410\843577117'
        if (Test-Path -LiteralPath (Join-Path $candidate 'addons\rhsusf_c_weapons.pbo') -PathType Leaf) { $rhs = $candidate }
    }
    if (!$cba) {
        $candidate = Join-Path $apps 'workshop\content\107410\450814997'
        if (Test-Path -LiteralPath (Join-Path $candidate 'addons\cba_main.pbo') -PathType Leaf) {
            $cba = $candidate
        }
    }
}

if (!$gameExe) {
    throw 'Arma 3 is not ready in the configured Steam libraries. Check Arma 3 in Steam Downloads.'
}
$gameDir = Split-Path -Parent $gameExe
if (!(Test-Path -LiteralPath (Join-Path $gameDir 'Expansion\Addons\map_tanoabuka.pbo') -PathType Leaf)) {
    throw 'Tanoa terrain is missing. Check the Arma 3 Apex entry under Steam Library > Arma 3 > Properties > DLC.'
}
if (!$cba) {
    throw 'CBA_A3 is missing. Open https://steamcommunity.com/sharedfiles/filedetails/?id=450814997 and click Subscribe.'
}

if ($RhsUsaf -and !$rhs) {
    throw 'RHSUSAF is missing. Open https://steamcommunity.com/sharedfiles/filedetails/?id=843577117 and click Subscribe.'
}
# Steam equipment providers stay external to the AFW pack.
$providers = @(
    @('3702954719','IHPS helmet','characters_f_ihps.pbo',''),
    @('2551407805','BJC uniform','Camel_JEAN.pbo',''),
    @('2629127571','Expansion police','Expansion_Mod_Police.pbo',''),
    @('3333302397','JCA Infantry Arsenal','weapons_f_JCA_IA.pbo',''),
    @('3473383676','JCA Infantry Equipment','vests_f_JCA_IE.pbo',''),
    @('3543364649','JCA Tactical Facewear','','')
)
if ($FittingRoom -and !$WithoutSspcm) {
    $providers += ,@('410206202','Simple Single Player Cheat Menu','SSPCM.pbo','@Simple Single Player Cheat Menu')
}
$optional = @()
if (!$Baseline -and !$RhsUsaf) {
    foreach ($row in $providers) {
        $candidates = @(foreach ($library in ($libraries | Select-Object -Unique)) {if (Test-Path -LiteralPath $library) {Join-Path $library ('steamapps/workshop/content/107410/'+$row[0])}})
        if ($row[3]) {
            $candidates += (Join-Path $gameDir $row[3]),(Join-Path $gameDir ('!Workshop/'+$row[3]))
            foreach ($localMod in @($env:AFW_LOCAL_MODS -split ';' | Where-Object {$_})) {
                $candidates += $localMod,(Join-Path $localMod $row[3])
            }
        }
        $found = $null
        foreach ($candidate in $candidates) {
            $addons = Join-Path $candidate 'addons'
            if (!(Test-Path -LiteralPath $addons -PathType Container)) {continue}
            if ($row[2] -and !(Test-Path -LiteralPath (Join-Path $addons $row[2]) -PathType Leaf)) {continue}
            if (!$row[2] -and !(Get-ChildItem -LiteralPath $addons -Filter '*.pbo' -File | Select-Object -First 1)) {continue}
            $found = (Resolve-Path -LiteralPath $candidate).Path
            break
        }
        if ($found) {$optional += $found}
        elseif ($row[0] -eq '3543364649') {Write-Host 'Standalone Tactical Facewear is absent. The fitting room includes facewear from the loaded providers.'}
        else {Write-Host ("{0} unavailable. Using the baseline slot. https://steamcommunity.com/sharedfiles/filedetails/?id={1}" -f $row[1],$row[0])}
    }
}
$loadedMods = (@($cba) + $optional + @($mod,$rhs) | Where-Object { $_ }) -join ';'
if ($ListOnly) {Write-Output $loadedMods; return}

if (Get-Process -Name arma3_x64 -ErrorAction SilentlyContinue) {
    throw 'Arma 3 is already running. Exit it before starting the isolated solo test.'
}

New-Item -ItemType Directory -Path $profile -Force | Out-Null
$entry = '-setUpHost'
$name = 'AFW-Solo'
if ($FittingRoom) {
    $profile = Join-Path $testRoot 'fitting-profile'
    New-Item -ItemType Directory -Path $profile -Force | Out-Null
    $name = 'AFW-Fitting'
    Write-Host 'Choose LAN, Tanoa, AFW - PMC Fitting Room, and PMC Commander. At the HQ supply crate choose Build PMC loadout.'
}
$arguments = @(
    $entry, '-noSplash', '-skipIntro', '-world=empty', '-showScriptErrors',
    ('-name='+$name), ('"-profiles={0}"' -f $profile), ('"-mod={0}"' -f $loadedMods)
)
if ($FittingRoom) {$arguments += '-ip=127.0.0.1'}
$process = Start-Process -FilePath $gameExe -WorkingDirectory $gameDir -ArgumentList $arguments -WindowStyle Normal -PassThru
Write-Host "Arma 3 started (PID $($process.Id)). Solo profile and RPTs are under $profile."
