<#
.SYNOPSIS
    Phase 6 (Visuals & Display): Auto-upgrades display refresh rate to max native Hz (e.g. 120Hz/144Hz),
    renders a native-resolution True-OLED Liquid Glass wallpaper (PNG + 24-bit BMP for rs-shell),
    cleans dead/broken desktop shortcuts, builds dynamic frosted-glass WinRust Desktop Fences,
    applies the chosen WinRust visual style (default: oxid Liquid Glass), and cleanly reloads the shell.
#>
param(
    [string]$HubRoot,
    [ValidateSet('oxid', 'dock', 'normal', 'tiling', 'win11-dark', 'win11-light', 'ruby', 'lagoon', 'sakura', 'road', 'terminal', 'win7', 'win7-dark', 'win98')]
    [string]$WinRustStyle = 'oxid',
    [switch]$KeepRefreshRate,
    [switch]$SkipWallpaper,
    [switch]$SkipFences
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
Start-Transcript -Path (Join-Path $ctx.LogsDir "07-DesktopVisuals_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 6: HIGH-HZ DISPLAY, OLED LIQUID GLASS WALLPAPER, OXID UI & DYNAMIC FENCES"

$up        = $ctx.UserProfile
$roaming   = Join-Path $up 'AppData\Roaming'
$localApp  = Join-Path $up 'AppData\Local'
$wrRoam    = Join-Path $roaming 'WinRust'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
New-Item -ItemType Directory -Path $wrRoam, 'C:\ProgramData\WinRust' -Force | Out-Null

# 1. Detect Native Resolution & Auto-Upgrade Display Refresh Rate to Max Supported Hz (e.g. 60Hz -> 120Hz/144Hz)
$vc = Get-CimInstance Win32_VideoController | Where-Object { $_.CurrentHorizontalResolution -gt 0 } | Select-Object -First 1
$physW = if ($vc -and $vc.CurrentHorizontalResolution) { [int]$vc.CurrentHorizontalResolution } else { 1920 }
$physH = if ($vc -and $vc.CurrentVerticalResolution)   { [int]$vc.CurrentVerticalResolution }   else { 1080 }

if (-not $KeepRefreshRate) {
    try {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class SovereignDisplayHz {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public ushort dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public uint dmFields;
        public int dmPositionX, dmPositionY;
        public uint dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public ushort dmLogPixels;
        public uint dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public uint dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern bool EnumDisplaySettingsW(string lpszDeviceName, int iModeNum, ref DEVMODE lpDevMode);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int ChangeDisplaySettingsExW(string lpszDeviceName, ref DEVMODE lpDevMode, IntPtr hwnd, uint dwflags, IntPtr lParam);

    public static string UpgradeToMaxHz() {
        DEVMODE cur = new DEVMODE();
        cur.dmSize = (ushort)Marshal.SizeOf(typeof(DEVMODE));
        if (!EnumDisplaySettingsW(null, -1, ref cur)) return "Display mode query unavailable";
        uint bestHz = cur.dmDisplayFrequency;
        DEVMODE best = cur;
        for (int i = 0; ; i++) {
            DEVMODE m = new DEVMODE();
            m.dmSize = (ushort)Marshal.SizeOf(typeof(DEVMODE));
            if (!EnumDisplaySettingsW(null, i, ref m)) break;
            if (m.dmPelsWidth == cur.dmPelsWidth && m.dmPelsHeight == cur.dmPelsHeight && m.dmBitsPerPel == cur.dmBitsPerPel && m.dmDisplayFrequency > bestHz) {
                bestHz = m.dmDisplayFrequency;
                best = m;
            }
        }
        if (bestHz <= cur.dmDisplayFrequency) return "Already at max native refresh rate (" + cur.dmDisplayFrequency + "Hz)";
        best.dmFields = 0x400000; // DM_DISPLAYFREQUENCY
        int rc = ChangeDisplaySettingsExW(null, ref best, IntPtr.Zero, 1, IntPtr.Zero); // CDS_UPDATEREGISTRY
        return "Upgraded " + cur.dmPelsWidth + "x" + cur.dmPelsHeight + " from " + cur.dmDisplayFrequency + "Hz -> " + bestHz + "Hz (rc=" + rc + ")";
    }
}
"@ -ErrorAction SilentlyContinue
        Write-Output ([SovereignDisplayHz]::UpgradeToMaxHz())
    } catch { Write-Output "Refresh rate check note: $($_.Exception.Message)" }
}

# 2. Apply WinRust Visual Style (Default: Oxid Liquid Glass GPU Dock) + Tuned glass.txt + Themed Icon Menus
[System.IO.File]::WriteAllText('C:\ProgramData\WinRust\style.txt', $WinRustStyle, $utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $roaming 'topbar-dock-space.txt'), '1', $utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $wrRoam 'desktop-menu-theme.txt'), '1', $utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $wrRoam 'desktop-bin-hidden.txt'), '1', $utf8NoBom)
$glassCfg = "liquid=1`ntint=28`nclarity=45`nappearance=2`nsearch=1`ntaskview=1`nbell=1`nfill=0`nfloat=1`nshelf=1`nicon=1`ndock=2`nfavorites=1`nrows=2`ndots=1`nseconds=1`nfont=0`nround=75`nrecent=6`nstore=1`nlook=2`nmostused=1`n"
[System.IO.File]::WriteAllText('C:\ProgramData\WinRust\glass.txt', $glassCfg, $utf8NoBom)

# Configure Precision Touchpad 3-finger gestures (Left/Right=Switch Apps, Up=Task View, Down=Show Desktop)
$tpKey = "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\PrecisionTouchPad"
Set-RegValueSafe $tpKey 'ThreeFingerSlideEnabled' 1 'DWord'
Set-RegValueSafe $tpKey 'ThreeFingerLeft'  1 'DWord'
Set-RegValueSafe $tpKey 'ThreeFingerRight' 1 'DWord'
Set-RegValueSafe $tpKey 'ThreeFingerUp'    2 'DWord'
Set-RegValueSafe $tpKey 'ThreeFingerDown'  3 'DWord'
Remove-Item (Join-Path $roaming 'topbar-touchpad-swipes.txt') -Force -ErrorAction SilentlyContinue
Write-Output "Configured WinRust visual style: $WinRustStyle (42px Liquid Glass dock, 3-finger touchpad gestures, dock space, hidden desktop bin & themed icon menus)."

# 2a. Create Native WinRust Desktop Background Quick-Menus (%LOCALAPPDATA%\WinRust\desktop-menu.d\*.tsv)
$menuDir = Join-Path $localApp 'WinRust\desktop-menu.d'
New-Item -ItemType Directory -Path $menuDir -Force | Out-Null
$altExe  = (Get-ChildItem (Join-Path $ctx.ToolsDir 'Altair') -Filter '*altair*.exe' -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'elevator' } | Select-Object -First 1).FullName
$ryExe   = (Get-ChildItem (Join-Path $ctx.ToolsDir 'Rustyard') -Filter 'rustyard.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
$menuAi  = @(
    'AI & Dev',
    'C:\Windows\System32\cmd.exe',
    "Open Rio OLED Terminal`t/c`tstart`t`"`"`t`"C:\Program Files\Rio\rio.exe`"",
    "Open OpenCode (Rio)`t/c`tstart`t`"`"`t`"C:\Program Files\Rio\rio.exe`"`t-e`topencode",
    "Open CC Switch`t/c`tstart`t`"`"`t`"C:\Program Files\CC Switch\cc-switch.exe`""
)
[System.IO.File]::WriteAllText((Join-Path $menuDir '01-ai-dev.tsv'), (($menuAi -join "`n") + "`n"), $utf8NoBom)

$menuTools = @('Pure-Rust Tools', 'C:\Windows\System32\cmd.exe')
if ($altExe) { $menuTools += "Altair App Store`t/c`tstart`t`"`"`t`"$altExe`"" }
if ($ryExe)  { $menuTools += "Rustyard Discovery`t/c`tstart`t`"`"`t`"$ryExe`"" }
$menuTools += "WinRust Disk Analyzer`t/c`tstart`t`"`"`t`"C:\Program Files\winrust-disk\wiztree.exe`""
$menuTools += "Sniffnet Network Monitor`t/c`tstart`t`"`"`t`"C:\Program Files\Sniffnet\sniffnet.exe`""
[System.IO.File]::WriteAllText((Join-Path $menuDir '02-rust-tools.tsv'), (($menuTools -join "`n") + "`n"), $utf8NoBom)

$menuSys = @(
    'Sovereign System',
    'C:\Windows\System32\cmd.exe',
    "Update All Packages (Topgrade)`t/c`tstart`t`"`"`t`"C:\Program Files\Rio\rio.exe`"`t-e`ttopgrade",
    "Oxid Liquid Glass Settings`t/c`tstart`t`"`"`t`"C:\Program Files\topbar\oxid-settings.exe`"",
    "WinRust Settings`t/c`tstart`t`"`"`t`"C:\Program Files\rust-settings\rust-settings.exe`"",
    "WinRust Shortcuts`t/c`tstart`t`"`"`t`"C:\Program Files\rust-shortcuts\rust-shortcuts.exe`""
)
[System.IO.File]::WriteAllText((Join-Path $menuDir '03-system.tsv'), (($menuSys -join "`n") + "`n"), $utf8NoBom)

# Optional: Wire live Antigravity status plugin when Antigravity config exists
if ((Test-Path (Join-Path $up '.gemini')) -and (Get-Command git -ErrorAction SilentlyContinue)) {
    try {
        $agTmp = Join-Path $ctx.InstallersDir 'winrust-antigravity-status'
        if (Test-Path $agTmp) { Remove-Item $agTmp -Recurse -Force -ErrorAction SilentlyContinue }
        git clone --depth 1 https://github.com/Kaankrby/winrust-antigravity-status.git $agTmp 2>$null | Out-Null
        if (Test-Path (Join-Path $agTmp 'install.ps1')) {
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $agTmp 'install.ps1') 2>$null | Out-Null
            Write-Output 'Wired live Antigravity status taskbar plugin.'
        }
    } catch { Write-Output "Antigravity status plugin note: $($_.Exception.Message)" }
}

# 2b. Clean dead BleachBit shell entry & register clean 'Open in Rio Terminal' / 'Open in Antigravity' context menu actions
foreach ($deadCtx in @(
    'HKLM:\SOFTWARE\Classes\AllFilesystemObjects\shell\shred.bleachbit',
    "$($ctx.UserRegRoot)\Software\Classes\AllFilesystemObjects\shell\shred.bleachbit"
)) {
    if (Test-Path $deadCtx) { Remove-Item -Path $deadCtx -Recurse -Force -ErrorAction SilentlyContinue }
}
$clsRoot = "$($ctx.UserRegRoot)\Software\Classes"
$agExe = Join-Path $up 'AppData\Local\Programs\Antigravity\Antigravity.exe'
if (Test-Path $agExe) {
    foreach ($pair in @(
        @{Sub='Directory\shell\OpenInAntigravity'; Arg='"%1"'},
        @{Sub='Directory\Background\shell\OpenInAntigravity'; Arg='"%V"'}
    )) {
        $p = Join-Path $clsRoot $pair.Sub
        New-Item -Path "$p\command" -Force | Out-Null
        Set-ItemProperty -Path $p -Name '(default)' -Value 'Open in Antigravity'
        Set-ItemProperty -Path $p -Name 'Icon' -Value $agExe
        Set-ItemProperty -Path "$p\command" -Name '(default)' -Value "`"$agExe`" $($pair.Arg)"
    }
}
$rioExe = 'C:\Program Files\Rio\rio.exe'
if (Test-Path $rioExe) {
    $p = Join-Path $clsRoot 'Directory\shell\Open Rio here'
    New-Item -Path "$p\command" -Force | Out-Null
    Set-ItemProperty -Path $p -Name '(default)' -Value 'Open in Rio Terminal'
    Set-ItemProperty -Path $p -Name 'Icon' -Value $rioExe
    Set-ItemProperty -Path "$p\command" -Name '(default)' -Value "`"$rioExe`" --working-dir `"%1`""
}

# 3. Clean ONLY Dead/Broken Desktop Shortcuts (target .exe missing; never touches valid apps or personal files)
$ws = New-Object -ComObject WScript.Shell
$deadRemoved = @()
foreach ($deskDir in @((Join-Path $up 'Desktop'), 'C:\Users\Public\Desktop')) {
    if (Test-Path $deskDir) {
        Get-ChildItem $deskDir -Filter '*.lnk' -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                $sc = $ws.CreateShortcut($_.FullName)
                if ($sc.TargetPath -and -not (Test-Path $sc.TargetPath)) {
                    Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
                    $deadRemoved += $_.Name
                }
            } catch {}
        }
    }
}
Write-Output "Cleaned $($deadRemoved.Count) dead desktop shortcut(s): $($deadRemoved -join ', ')"

# 4. Procedurally Render Native-Resolution True-OLED Liquid Glass Wallpaper (PNG + 24-bit BMP for rs-shell)
if (-not $SkipWallpaper) {
    try {
        Add-Type -AssemblyName System.Drawing
        $wallDir = Join-Path $ctx.ToolsDir 'Wallpaper'
        New-Item -ItemType Directory -Path $wallDir -Force | Out-Null
        $wallPng = Join-Path $wallDir 'sovereign_oled_liquid_glass.png'
        $wallBmp = Join-Path $wallDir 'sovereign_oled_liquid_glass.bmp'

        $bmp = New-Object System.Drawing.Bitmap($physW, $physH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

        $sx = $physW / 2880.0
        $sy = $physH / 1920.0

        $bgRect = New-Object System.Drawing.Rectangle(0, 0, $physW, $physH)
        $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            $bgRect,
            [System.Drawing.Color]::FromArgb(255, 6, 11, 24),
            [System.Drawing.Color]::FromArgb(255, 14, 24, 48),
            30.0
        )
        $g.FillRectangle($bgBrush, $bgRect)

        $orbs = @(
            @{X=1850; Y=820;  RX=1150; RY=900; C=[System.Drawing.Color]::FromArgb(195, 0, 145, 255)},
            @{X=2250; Y=1220; RX=980;  RY=780; C=[System.Drawing.Color]::FromArgb(185, 0, 225, 200)},
            @{X=1480; Y=520;  RX=920;  RY=720; C=[System.Drawing.Color]::FromArgb(160, 112, 72, 255)},
            @{X=2480; Y=380;  RX=850;  RY=680; C=[System.Drawing.Color]::FromArgb(155, 56, 189, 248)},
            @{X=1150; Y=1420; RX=860;  RY=680; C=[System.Drawing.Color]::FromArgb(135, 16, 185, 129)},
            @{X=480;  Y=960;  RX=780;  RY=760; C=[System.Drawing.Color]::FromArgb(75,  30, 64, 175)}
        )
        foreach ($o in $orbs) {
            $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
            $gp.AddEllipse([float](($o.X - $o.RX) * $sx), [float](($o.Y - $o.RY) * $sy), [float]($o.RX * 2 * $sx), [float]($o.RY * 2 * $sy))
            $pgb = New-Object System.Drawing.Drawing2D.PathGradientBrush($gp)
            $pgb.CenterColor = $o.C
            $pgb.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
            $g.FillPath($pgb, $gp)
            $pgb.Dispose(); $gp.Dispose()
        }

        $ribbons = @(
            @{P=@(880,1980, 1380,1180, 2040,720,  2960,260);  W=300; A1=95; A2=32; R=56;  G=189; B=248},
            @{P=@(1120,2020,1680,1340, 2220,940,  2980,620);  W=250; A1=88; A2=28; R=45;  G=212; B=191},
            @{P=@(760,1960, 1220,920,  1860,380,  2860,-100); W=220; A1=80; A2=24; R=139; G=92;  B=246},
            @{P=@(1420,2040,1920,1480, 2380,1180, 2980,960);  W=180; A1=75; A2=20; R=14;  G=165; B=233}
        )
        foreach ($rb in $ribbons) {
            $p = New-Object System.Drawing.Drawing2D.GraphicsPath
            $p.AddBezier(
                (New-Object System.Drawing.PointF([float]($rb.P[0] * $sx), [float]($rb.P[1] * $sy))),
                (New-Object System.Drawing.PointF([float]($rb.P[2] * $sx), [float]($rb.P[3] * $sy))),
                (New-Object System.Drawing.PointF([float]($rb.P[4] * $sx), [float]($rb.P[5] * $sy))),
                (New-Object System.Drawing.PointF([float]($rb.P[6] * $sx), [float]($rb.P[7] * $sy)))
            )
            $wScaled = [float]($rb.W * [math]::Min($sx, $sy))
            $penOuter = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb($rb.A2, $rb.R, $rb.G, $rb.B), $wScaled)
            $penOuter.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
            $g.DrawPath($penOuter, $p)
            $penMid = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb($rb.A1, $rb.R, $rb.G, $rb.B), [float]($wScaled * 0.42))
            $g.DrawPath($penMid, $p)
            $penEdge = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(185, 224, 247, 255), [float]([math]::Max(2.0, 4.0 * $sx)))
            $g.DrawPath($penEdge, $p)
            $penOuter.Dispose(); $penMid.Dispose(); $penEdge.Dispose(); $p.Dispose()
        }

        $bmp.Save($wallPng, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Save($wallBmp, [System.Drawing.Imaging.ImageFormat]::Bmp)
        $bgBrush.Dispose(); $g.Dispose(); $bmp.Dispose()

        $deskReg = "$($ctx.UserRegRoot)\Control Panel\Desktop"
        Set-RegValueSafe $deskReg 'WallPaper' $wallPng 'String'
        Set-RegValueSafe $deskReg 'WallpaperStyle' '10' 'String'
        Set-RegValueSafe $deskReg 'TileWallpaper' '0' 'String'

        $rsWallDir = Join-Path $localApp 'rs-shell'
        New-Item -ItemType Directory -Path $rsWallDir -Force | Out-Null
        Copy-Item -Path $wallBmp -Destination (Join-Path $rsWallDir 'wallpaper.bmp') -Force

        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class SovereignWallApi {
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern bool SystemParametersInfoW(uint uiAction, uint uiParam, string pvParam, uint fWinIni);
}
"@ -ErrorAction SilentlyContinue
        [SovereignWallApi]::SystemParametersInfoW(0x0014, 0, $wallPng, 3) | Out-Null
        Write-Output "Rendered & applied ${physW}x${physH} OLED Liquid Glass wallpaper -> $wallPng"
    } catch { Write-Output "Wallpaper note: $($_.Exception.Message)" }
}

# 5. Build Dynamic, DPI-Aware Frosted-Glass WinRust Desktop Fences (%APPDATA%\WinRust\fences.txt)
if (-not $SkipFences) {
    $userDesk = Join-Path $up 'Desktop'
    $pubDesk  = 'C:\Users\Public\Desktop'
    $allItems = @()
    foreach ($d in @($userDesk, $pubDesk)) {
        if (Test-Path $d) { $allItems += Get-ChildItem $d -ErrorAction SilentlyContinue }
    }
    $apps    = @($allItems | Where-Object { -not $_.PSIsContainer -and $_.Extension -in '.lnk', '.url' } | Select-Object -ExpandProperty Name -Unique)
    $folders = @($allItems | Where-Object { $_.PSIsContainer } | Select-Object -ExpandProperty Name -Unique)
    $files   = @($allItems | Where-Object { -not $_.PSIsContainer -and $_.Extension -notin '.lnk', '.url', '.ini' } | Select-Object -ExpandProperty Name -Unique)

    $padX   = [int]([math]::Round($physW * 0.02))
    $topY   = [int]([math]::Round($physH * 0.062))
    $leftW  = [int]([math]::Round($physW * 0.30))
    $topH   = [int]([math]::Round($physH * 0.39))
    $botY   = $topY + $topH + [int]([math]::Round($physH * 0.02))
    $botH   = [int]([math]::Round($physH * 0.42))
    $rightW = [int]([math]::Round($physW * 0.24))
    $rightX = $physW - $rightW - $padX
    $rightH = [int]([math]::Round($physH * 0.43))

    $lines = @()
    if ($apps.Count -gt 0) {
        $lines += "fence`t$padX`t$topY`t$leftW`t$topH"
        $lines += "active`t0"
        $lines += "sheet`tApps & Browsers`titems`ticons`t85"
        foreach ($a in $apps) { $lines += "item`t$a" }
    }
    if ($folders.Count -gt 0 -or $files.Count -gt 0) {
        $lines += "fence`t$padX`t$botY`t$leftW`t$botH"
        $lines += "active`t0"
        if ($folders.Count -gt 0) {
            $lines += "sheet`tProjects & Folders`titems`ticons`t85"
            foreach ($fl in $folders) { $lines += "item`t$fl" }
        }
        if ($files.Count -gt 0) {
            $lines += "sheet`tFiles & Notes`titems`ticons`t85"
            foreach ($fi in $files) { $lines += "item`t$fi" }
        }
    }
    $dlDir = Join-Path $up 'Downloads'
    $lines += "fence`t$rightX`t$topY`t$rightW`t$rightH"
    $lines += "active`t0"
    if (Test-Path $dlDir) { $lines += "sheet`tDownloads`tfolder`t$dlDir`tlist`t85" }
    $lines += "sheet`tTools`tfolder`t$($ctx.ToolsDir)`tlist`t85"

    [System.IO.File]::WriteAllText((Join-Path $wrRoam 'fences.txt'), (($lines -join "`n") + "`n"), $utf8NoBom)
    Write-Output "Generated dynamic WinRust Desktop Fences (Apps=$($apps.Count), Folders=$($folders.Count), Files=$($files.Count) + Live Downloads/Tools)."
}

# 6. Reload WinRust Shell & Topbar Cleanly (Detached via WMI Win32_Process so they survive elevation exit)
Stop-Process -Name 'topbar', 'rust-explorer', 'rs-shell' -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 800
if (Test-Path 'C:\Program Files\topbar\topbar.exe') {
    Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = '"C:\Program Files\topbar\topbar.exe"' } | Out-Null
}
if (Test-Path 'C:\Program Files\rust-explorer\rs-shell.exe') {
    Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = '"C:\Program Files\rust-explorer\rs-shell.exe"' } | Out-Null
}
Start-Sleep -Seconds 2
Write-Banner "PHASE 6 COMPLETED — LIQUID GLASS DESKTOP, HIGH-HZ & FENCES LIVE!"
Stop-Transcript
