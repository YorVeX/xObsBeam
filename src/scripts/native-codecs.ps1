param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('win-x64', 'linux-x64', 'osx-arm64', 'osx-x64')]
    [string]$RuntimeIdentifier,
    [ValidateSet('Copy', 'Validate')]
    [string]$Action = 'Copy',
    [string]$DestinationPath,
    [string]$SourceDirectory
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
[xml]$inventory = Get-Content -LiteralPath (Join-Path $repoRoot 'lib/NativeCodecs.props') -Raw
$entries = @($inventory.Project.ItemGroup.NativeCodec | Where-Object { $_.Rid -eq $RuntimeIdentifier })
if ($entries.Count -eq 0) { throw "No native codecs defined for $RuntimeIdentifier" }

$files = @($entries | ForEach-Object {
    $path = Join-Path (Join-Path $repoRoot 'lib') $_.Include
    if ($SourceDirectory) { $path = Join-Path $SourceDirectory ([System.IO.Path]::GetFileName($_.Include)) }
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing native codec: $path" }
    $path
})

switch ($Action) {
    'Copy' {
        if (-not $DestinationPath) { throw 'Copy requires DestinationPath' }
        New-Item -ItemType Directory -Force -Path $DestinationPath | Out-Null
        foreach ($file in $files) { Copy-Item -LiteralPath $file -Destination $DestinationPath -Force }
    }
}
