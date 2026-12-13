<#
.SYNOPSIS
    Copies all files from a source directory to a destination directory, overwriting existing files.
#>

# ---------------- Configuration (edit these as needed) ----------------
$SourceDirectory      = "D:\Projects\GitHub\my-blogs\_site"
$DestinationDirectory = "D:\Projects\GitHub\mahedee.github.io"
$DryRun               = $false   # $true = only show what would be copied
# -----------------------------------------------------------------------

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $SourceDirectory -PathType Container)) {
    throw "Source directory not found: $SourceDirectory"
}
$source = (Resolve-Path -LiteralPath $SourceDirectory).Path

if (-not (Test-Path -LiteralPath $DestinationDirectory)) {
    if (-not $DryRun) {
        New-Item -ItemType Directory -Path $DestinationDirectory -Force | Out-Null
    }
}
$destination = if (Test-Path -LiteralPath $DestinationDirectory) {
    (Resolve-Path -LiteralPath $DestinationDirectory).Path
} else {
    $DestinationDirectory
}

if ($source -eq $destination) {
    throw "Source and destination are the same directory."
}

$files = Get-ChildItem -LiteralPath $source -Recurse -File -Force
$copied = 0

foreach ($file in $files) {
    $relativePath = $file.FullName.Substring($source.Length).TrimStart('\', '/')
    $target = Join-Path $destination $relativePath

    if ($DryRun) {
        Write-Host "[DryRun] $($file.FullName) -> $target"
        continue
    }

    $targetDir = Split-Path $target -Parent
    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }
    # -Force overwrites existing files, including read-only ones
    Copy-Item -LiteralPath $file.FullName -Destination $target -Force
    $copied++
    Write-Host "Copied: $relativePath"
}

Write-Host "Done. $copied of $($files.Count) file(s) copied from '$source' to '$destination'."
