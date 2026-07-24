$ErrorActionPreference = 'Stop'

$installDir = Join-Path $env:LOCALAPPDATA 'EmacsGlobalKeys'
$sourceRuntime = Join-Path $PSScriptRoot 'bin\AutoHotkey64.exe'
$sourceScript = Join-Path $PSScriptRoot 'EmacsGlobalKeys.ahk'
$sourceGuide = Join-Path $PSScriptRoot 'SHORTCUTS.txt'

foreach ($required in @($sourceRuntime, $sourceScript, $sourceGuide)) {
    if (-not (Test-Path -LiteralPath $required)) {
        throw "Required file not found: $required"
    }
}

New-Item -ItemType Directory -Path $installDir -Force | Out-Null

$runtime = Join-Path $installDir 'AutoHotkey64.exe'
$script = Join-Path $installDir 'EmacsGlobalKeys.ahk'
$guide = Join-Path $installDir 'SHORTCUTS.txt'

if ((Test-Path -LiteralPath $runtime) -and (Test-Path -LiteralPath $script)) {
    Start-Process -FilePath $runtime -ArgumentList ('"' + $script + '" --quit') -Wait
}

Copy-Item -LiteralPath $sourceRuntime -Destination $runtime -Force
Copy-Item -LiteralPath $sourceScript -Destination $script -Force
Copy-Item -LiteralPath $sourceGuide -Destination $guide -Force

$startup = [Environment]::GetFolderPath('Startup')
$shortcutPath = Join-Path $startup 'Emacs Global Keys.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $runtime
$shortcut.Arguments = '"' + $script + '"'
$shortcut.WorkingDirectory = $installDir
$shortcut.Description = 'Emacs and macOS-style global keyboard shortcuts'
$shortcut.Save()

Start-Process -FilePath $runtime -ArgumentList ('/restart "' + $script + '"') -WorkingDirectory $installDir

Add-Type -AssemblyName PresentationFramework
[System.Windows.MessageBox]::Show(
    "Emacs Global Keys is running and will start automatically after Windows sign-in.`n`nEmergency pause/resume: Ctrl+Alt+F12",
    'Emacs Global Keys',
    'OK',
    'Information'
) | Out-Null
