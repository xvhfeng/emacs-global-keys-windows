#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn
SendMode "Input"
SetWorkingDir A_ScriptDir

; Global Emacs-style editing keys for Windows.
; Native Emacs and terminal windows are excluded because they already provide
; their own Emacs/readline semantics.

global MarkActive := false
global PrefixX := false

if A_Args.Length && A_Args[1] = "--quit"
    ExitApp

A_IconTip := "Emacs Global Keys"
; A_TrayMenu.Delete()
A_TrayMenu.Add("暂停 / 恢复  (Ctrl+Alt+F12)", ToggleLayer)
A_TrayMenu.Add("快捷键说明", ShowHelp)
A_TrayMenu.Add()
A_TrayMenu.Add("退出", (*) => ExitApp())

IsLayerActive() {
    return !WinActive("ahk_exe emacs.exe")
        && !WinActive("ahk_exe emacsclientw.exe")
        && !WinActive("ahk_exe WindowsTerminal.exe")
        && !WinActive("ahk_exe OpenConsole.exe")
        && !WinActive("ahk_exe cmd.exe")
        && !WinActive("ahk_exe powershell.exe")
        && !WinActive("ahk_exe pwsh.exe")
}

ShowNotice(message, duration := 900) {
    ToolTip message
    SetTimer((*) => ToolTip(), -duration)
}

ToggleLayer(*) {
    Suspend -1
    ShowNotice(A_IsSuspended ? "Emacs 全局快捷键：已暂停" : "Emacs 全局快捷键：已启用", 1400)
}

ShowHelp(*) {
    Run A_ScriptDir "\SHORTCUTS.txt"
}

Move(key) {
    global MarkActive
    Send((MarkActive ? "+" : "") . "{" . key . "}")
}

MoveWord(direction) {
    global MarkActive
    Send((MarkActive ? "+" : "") . "^{" . direction . "}")
}

ToggleMark(*) {
    global MarkActive := !MarkActive
    ShowNotice(MarkActive ? "Mark set" : "Mark cleared", 650)
}

ClearMark() {
    global MarkActive := false
}

StartPrefixX(*) {
    global PrefixX := true
    ShowNotice("C-x", 650)
    SetTimer(ClearPrefixX, -1600)
}

ClearPrefixX(*) {
    global PrefixX := false
}

PrefixSend(keys) {
    ClearPrefixX()
    ClearMark()
    Send(keys)
}

KillLine(*) {
    ClearMark()
    ; Select to end of line. If already at EOL, remove the newline.
    Send("+{End}")
    Sleep 25
    Send("^x")
}

KillRegion(*) {
    ClearMark()
    Send("^x")
}

CopyRegion(*) {
    ClearMark()
    Send("^c")
}

KillWord(*) {
    ClearMark()
    Send("^+{Right}")
    Sleep 25
    Send("^x")
}

BackwardKillWord(*) {
    ClearMark()
    Send("^+{Left}")
    Sleep 25
    Send("^x")
}

Cancel(*) {
    global PrefixX := false
    ClearMark()
    Send("{Esc}")
}

SmartCopy(*) {
    if WinActive("ahk_exe emacs.exe") || WinActive("ahk_exe emacsclientw.exe")
        Send("!w")
    else if WinActive("ahk_exe WindowsTerminal.exe") || WinActive("ahk_exe OpenConsole.exe")
        Send("^+c")
    else
        Send("^c")
}

SmartPaste(*) {
    if WinActive("ahk_exe emacs.exe") || WinActive("ahk_exe emacsclientw.exe")
        Send("^y")
    else if WinActive("ahk_exe WindowsTerminal.exe") || WinActive("ahk_exe OpenConsole.exe")
        Send("^+v")
    else
        Send("^v")
}

SwitchInputMethod(*) {
    ; Wait for the source Ctrl key to be released so it does not leak into
    ; the synthetic Win+Space combination.
    KeyWait("Ctrl")
    Send("#{Space}")
}

OpenCommandPalette(*) {
    ; Release the physically held Win key before sending PowerToys Command
    ; Palette's configured Win+Alt+Space activation shortcut.
    if GetKeyState("LWin", "P")
        KeyWait("LWin")
    if GetKeyState("RWin", "P")
        KeyWait("RWin")
    Send("#!{Space}")
}

; This emergency toggle remains available even while all other hotkeys are suspended.
#SuspendExempt
^!F12::ToggleLayer()
#SuspendExempt False

; C-x prefix commands. These variants must appear before the base bindings.
#HotIf IsLayerActive() && PrefixX
^s::PrefixSend("^s")        ; C-x C-s: save
^f::PrefixSend("^o")        ; C-x C-f: open/find file
^w::PrefixSend("^+s")       ; C-x C-w: save as
^c::PrefixSend("!{F4}")     ; C-x C-c: close application
h::PrefixSend("^a")         ; C-x h: select all
u::PrefixSend("^z")         ; C-x u: undo
k::PrefixSend("^w")         ; C-x k: close document/tab

; Main Emacs editing layer.
#HotIf IsLayerActive()
^a::Move("Home")            ; beginning of line
^e::Move("End")             ; end of line
^b::Move("Left")            ; backward char
^f::Move("Right")           ; forward char
^p::Move("Up")              ; previous line
^n::Move("Down")            ; next line
!b::MoveWord("Left")        ; backward word
!f::MoveWord("Right")       ; forward word
!+,::Move("Home")           ; M-< (practical approximation)
!+.::Move("End")            ; M-> (practical approximation)

^d::Send("{Delete}")        ; delete char
^h::Send("{Backspace}")     ; backward delete char
^k::KillLine()               ; kill to end of line
^w::KillRegion()             ; kill region
!w::CopyRegion()             ; copy region
!d::KillWord()               ; kill next word
!Backspace::BackwardKillWord()
^y::Send("^v")              ; yank (paste)
^/::Send("^z")              ; undo
^g::Cancel()                 ; keyboard quit
^s::Send("^f")              ; incremental search approximation
^r::Send("+{F3}")           ; previous search result approximation
^v::Move("PgDn")            ; next page
!v::Move("PgUp")            ; previous page
^j::Send("{Enter}")         ; newline
^o::Send("{Enter}{Up}")     ; open line approximation
^x::StartPrefixX()           ; Emacs C-x prefix (replaces Windows Cut)

#HotIf

; Mac-style global copy/paste. On a Mac-layout keyboard, Command is exposed to
; Windows as the Win key. Ctrl+Space is reserved for switching input methods.
; Sending an otherwise unused virtual key while Win is held prevents a bare
; Win press from opening Start, without breaking Win-based combinations.
~LWin::Send("{Blind}{vkE8}")
~RWin::Send("{Blind}{vkE8}")
#c::SmartCopy()
#v::SmartPaste()
#n::Send("^n")               ; new document/window
#o::Send("^o")               ; open
#s::Send("^s")               ; save
#+s::Send("^+s")             ; save as
#p::Send("^p")               ; print
#f::Send("^f")               ; find
#/::Send("^/")               ; toggle line comment in code editors
#a::Send("^a")               ; select all
#x::Send("^x")               ; cut
#z::Send("^z")               ; undo
#+z::Send("^y")              ; redo
#t::Send("^t")               ; new tab
#w::Send("^w")               ; close tab/document
#q::Send("!{F4}")            ; quit application
#r::Send("^r")               ; refresh/reload
#l::Send("^l")               ; address/location bar
#4::Send("#+s")              ; region screenshot (Win+Shift+S)
#5::Send("#!r")              ; start/stop recording (Win+Alt+R)
; 按 Win + Esc 呼出开始菜单（也可以改成 #m、#` 等你顺手的键）
; $#Esc::Send("{LWin down}{RWin up}^{Esc}")
#Esc up::SendInput("{Blind}{LWin up}{RWin up}^{Esc}")

;这是松开esc和lwin后 弹出开始菜单
; #Esc:: {
;    KeyWait("LWin")   ; 等待物理 Win 键松开（如果按住不放则可去掉这行改用下面的 Send）
;   Send("{LWin up}{RWin up}^{Esc}")
; }



;把thinkpad的右手边的prtsc改为Rwin
; 仅在 AutoHotkey v2 中适用（推荐）
PrintScreen::Send("{RWin}")

#Space::OpenCommandPalette()
^Space::SwitchInputMethod()
