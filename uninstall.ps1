$ErrorActionPreference = 'Stop'

$installDir = [System.IO.Path]::GetFullPath((Join-Path $env:LOCALAPPDATA 'EmacsGlobalKeys'))
$runtime = Join-Path $installDir 'AutoHotkey64.exe'
$script = Join-Path $installDir 'EmacsGlobalKeys.ahk'
$shortcutPath = Join-Path ([Environment]::GetFolderPath('Startup')) 'Emacs Global Keys.lnk'

if (Test-Path -LiteralPath $runtime) {
    Start-Process -FilePath $runtime -ArgumentList ('"' + $script + '" --quit') -Wait
}

Remove-Item -LiteralPath $shortcutPath -Force -ErrorAction SilentlyContinue

$expectedInstallDir = [System.IO.Path]::GetFullPath(
    (Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'EmacsGlobalKeys')
)
if (-not [string]::Equals($installDir, $expectedInstallDir, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to remove unexpected path: $installDir"
}
if (Test-Path -LiteralPath $installDir) {
    Remove-Item -LiteralPath $installDir -Recurse -Force
}

Add-Type -AssemblyName PresentationFramework
[System.Windows.MessageBox]::Show(
    'Emacs Global Keys has been removed.',
    'Emacs Global Keys',
    'OK',
    'Information'
) | Out-Null
