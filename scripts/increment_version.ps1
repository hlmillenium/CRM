[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'Increment')]
    [ValidateSet('major', 'minor', 'patch')]
    [string] $Part,

    [Parameter(Mandatory = $true, ParameterSetName = 'SetVersion')]
    [string] $SetVersion,

    [string] $VersionFile = (Join-Path $PSScriptRoot '..\version.json')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        [Parameter(Mandatory = $true)]
        [string] $Content
    )

    $temporaryPath = "$Path.tmp"
    try {
        [System.IO.File]::WriteAllText($temporaryPath, $Content, [System.Text.UTF8Encoding]::new($false))
        Move-Item -LiteralPath $temporaryPath -Destination $Path -Force
    } finally {
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -LiteralPath $temporaryPath -Force
        }
    }
}

if (-not (Test-Path -LiteralPath $VersionFile -PathType Leaf)) {
    throw "No se encontró el archivo de versión: $VersionFile"
}

$versionData = Get-Content -LiteralPath $VersionFile -Raw | ConvertFrom-Json
$currentVersion = [string] $versionData.version
if ($currentVersion -notmatch '\A(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)\z') {
    throw 'version.json no contiene una versión válida con formato MAJOR.MINOR.PATCH.'
}

$newVersion = $null
if ($PSCmdlet.ParameterSetName -eq 'SetVersion') {
    if ($SetVersion -notmatch '\A(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)\z') {
        throw 'SetVersion debe utilizar el formato MAJOR.MINOR.PATCH.'
    }
    $newVersion = $SetVersion
} else {
    $parts = $currentVersion.Split('.') | ForEach-Object { [int64] $_ }
    switch ($Part) {
        'major' {
            $parts[0]++
            $parts[1] = 0
            $parts[2] = 0
        }
        'minor' {
            $parts[1]++
            $parts[2] = 0
        }
        'patch' {
            $parts[2]++
        }
    }
    $newVersion = '{0}.{1}.{2}' -f $parts[0], $parts[1], $parts[2]
}

$updatedJson = [ordered]@{ version = $newVersion } | ConvertTo-Json
Write-Utf8File -Path $VersionFile -Content ($updatedJson + [Environment]::NewLine)

$projectRoot = Split-Path -Parent $VersionFile
$derivedVersionFile = Join-Path $projectRoot 'version.md'
if (Test-Path -LiteralPath $derivedVersionFile -PathType Leaf) {
    $derivedContent = Get-Content -LiteralPath $derivedVersionFile -Raw
    $updatedDerivedContent = [regex]::Replace(
        $derivedContent,
        '(?m)^(\s*(?:version|versi[oó]n)\s*:\s*)\S+\s*$',
        ('${1}' + $newVersion)
    )
    if ($updatedDerivedContent -ne $derivedContent) {
        Write-Utf8File -Path $derivedVersionFile -Content $updatedDerivedContent
    }
}

Write-Output "Versión actualizada: $currentVersion -> $newVersion"
