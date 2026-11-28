[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9_]+$')]
    [string]$Login,
    [Parameter(Mandatory = $true)]
    [string]$Vdf,
    [string]$SteamCmdPath,
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Stop'
$vdfPath = (Resolve-Path -LiteralPath $Vdf).Path
if (-not (Test-Path -LiteralPath $vdfPath -PathType Leaf)) {
    throw 'Vdf must point to a workshop configuration file.'
}
if (-not $SteamCmdPath) {
    $projectRoot = Split-Path -Parent $PSScriptRoot
    foreach ($candidate in @(
        (Join-Path $PSScriptRoot 'steamcmd.exe'),
        (Join-Path $projectRoot 'steamcmd/steamcmd.exe')
    )) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $SteamCmdPath = $candidate
            break
        }
    }
    if (-not $SteamCmdPath) {
        $command = Get-Command steamcmd.exe -ErrorAction SilentlyContinue
        if ($command) { $SteamCmdPath = $command.Source }
    }
}
if (-not $SteamCmdPath) { throw 'SteamCMD not found. Specify -SteamCmdPath.' }
$exe = (Resolve-Path -LiteralPath $SteamCmdPath).Path
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'SteamCmdPath must point to steamcmd.exe.' }
if ($CheckOnly) {
    Write-Output "SteamCMD: $exe"
    Write-Output "VDF: $vdfPath"
    Write-Output 'Paths checked. Login and upload were not executed.'
    exit 0
}

# Inherit the console for Steam password / Steam Guard prompts.
# SteamCMD updates the supplied VDF with the published item ID.
& $exe '+login' $Login '+workshop_build_item' $vdfPath '+quit'
$result = $LASTEXITCODE
if ($result -ne 0) { throw "SteamCMD exited with code $result. Check its upload result and logs." }
Write-Output 'SteamCMD finished. Check its Workshop success/error message above.'
