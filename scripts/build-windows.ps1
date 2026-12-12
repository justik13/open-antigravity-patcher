param(
    [string]$Python = "",
    [switch]$SkipInstall
)
$ErrorActionPreference = 'Stop'
$projectRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
if (-not $Python) {
    $localPython = Join-Path $projectRoot '.venv\Scripts\python.exe'
    $Python = if (Test-Path -LiteralPath $localPython) { $localPython } else { 'python' }
}
$sourceDir = Join-Path $projectRoot 'source'
$distDir = Join-Path $projectRoot 'dist'
$workDir = Join-Path $projectRoot 'build'
foreach ($outputDir in @($distDir, $workDir)) {
    $absolute = [System.IO.Path]::GetFullPath($outputDir)
    if (-not $absolute.StartsWith($projectRoot + [System.IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Build output is outside the repository: $absolute"
    }
}
if (-not $SkipInstall) {
    & $Python -m pip install --disable-pip-version-check -r (Join-Path $sourceDir 'requirements-build.txt')
    if ($LASTEXITCODE -ne 0) { throw 'Could not install build dependencies.' }
}
$version = & $Python -c "import sys; sys.path.insert(0, sys.argv[1]); from patcher.constants import VERSION; print(VERSION)" $sourceDir
if ($LASTEXITCODE -ne 0) { throw 'Could not read version.' }
$arguments = @(
    '-m', 'PyInstaller', '--noconfirm', '--clean', '--onefile', '--console', '--noupx',
    '--name', 'Open_AG_Patcher_Windows_x64',
    '--icon', (Join-Path $sourceDir 'icon.ico'),
    '--version-file', (Join-Path $sourceDir 'version.txt'),
    '--paths', $sourceDir, '--distpath', $distDir, '--workpath', $workDir, '--specpath', $workDir,
    (Join-Path $sourceDir 'main.py')
)
& $Python @arguments
if ($LASTEXITCODE -ne 0) { throw 'PyInstaller build failed.' }
$exe = Join-Path $distDir 'Open_AG_Patcher_Windows_x64.exe'
$digest = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
$checksumLine = "$digest  $([System.IO.Path]::GetFileName($exe))"
[System.IO.File]::WriteAllLines((Join-Path $distDir 'SHA256SUMS.txt'), @($checksumLine), [System.Text.UTF8Encoding]::new($false))
Get-Item -LiteralPath $exe, (Join-Path $distDir 'SHA256SUMS.txt') | Select-Object Name, Length
