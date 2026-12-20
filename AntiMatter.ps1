< # @loraxxi
    ANTIMATTER  //  BY @LORAXXI
    @LORAXXI
    @LORAXXI

    @LORAXXI
    @LORAXXI
#>

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# @loraxxi
# @loraxxi
# @loraxxi
$NativeCode = @'
using System;
using System.Text;
using System.Threading;
using System.Runtime.InteropServices;

public static class AMNative
{
    [StructLayout(LayoutKind.Sequential)]
    public struct MOUSEINPUT { public int dx; public int dy; public uint mouseData; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }

    [StructLayout(LayoutKind.Sequential)]
    public struct KEYBDINPUT { public ushort wVk; public ushort wScan; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }

    [StructLayout(LayoutKind.Explicit)]
    public struct InputUnion { [FieldOffset(0)] public MOUSEINPUT mi; [FieldOffset(0)] public KEYBDINPUT ki; }

    [StructLayout(LayoutKind.Sequential)]
    public struct INPUT { public uint type; public InputUnion U; }

    [DllImport("user32.dll", SetLastError = true)] private static extern uint SendInput(uint nInputs, INPUT[] pInputs, int cbSize);
    [DllImport("user32.dll")] private static extern short GetAsyncKeyState(int vKey);
    [DllImport("user32.dll")] private static extern uint MapVirtualKey(uint uCode, uint uMapType);
    [DllImport("user32.dll")] private static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int count);

    private const uint INPUT_KEYBOARD        = 1;
    private const uint KEYEVENTF_EXTENDEDKEY = 0x0001;
    private const uint KEYEVENTF_KEYUP       = 0x0002;
    private const uint KEYEVENTF_SCANCODE    = 0x0008;

    // @loraxxi
    private static readonly int[] ExtendedVk = { 0x21,0x22,0x23,0x24,0x25,0x26,0x27,0x28,0x2D,0x2E,0x5B,0x5C,0x5D,0x6F,0xA3,0xA5 };
    // @loraxxi
    private static readonly int[] VkOnly     = { 0x03,0x13,0x2C,0x90,0x91 };

    public static bool IsDown(int vk) { return (GetAsyncKeyState(vk) & 0x8000) != 0; }

    // @loraxxi
    private static bool Skip(int vk) { return vk <= 6 || vk == 0x10 || vk == 0x11 || vk == 0x12; }

    public static int FirstDown()
    {
        for (int vk = 1; vk < 255; vk++) { if (Skip(vk)) continue; if (IsDown(vk)) return vk; }
        return 0;
    }

    public static bool AnyDown() { return FirstDown() != 0; }

    private static INPUT Make(int vk, bool up)
    {
        INPUT i = new INPUT();
        i.type = INPUT_KEYBOARD;
        uint flags = 0;
        i.U.ki.wVk = (ushort)vk;

        if (Array.IndexOf(VkOnly, vk) < 0)
        {
            uint sc = MapVirtualKey((uint)vk, 4); // @loraxxi
            if ((sc & 0xFF) != 0)
            {
                i.U.ki.wScan = (ushort)(sc & 0xFF);
                flags |= KEYEVENTF_SCANCODE; // @loraxxi
                if ((sc & 0xFF00) == 0xE000 || Array.IndexOf(ExtendedVk, vk) >= 0) flags |= KEYEVENTF_EXTENDEDKEY;
            }
        }
        if (up) flags |= KEYEVENTF_KEYUP;
        i.U.ki.dwFlags = flags;
        return i;
    }

    public static void Down(int vk)    { INPUT[] a = { Make(vk, false) }; SendInput(1, a, Marshal.SizeOf(typeof(INPUT))); }
    public static void Up(int vk)      { INPUT[] a = { Make(vk, true)  }; SendInput(1, a, Marshal.SizeOf(typeof(INPUT))); }
    public static void Tap(int vk, int holdMs) { Down(vk); Thread.Sleep(holdMs); Up(vk); }

    // @loraxxi
    [DllImport("kernel32.dll")] private static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll")] private static extern bool GetConsoleMode(IntPtr h, out uint m);
    [DllImport("kernel32.dll")] private static extern bool SetConsoleMode(IntPtr h, uint m);
    public static bool EnableVT()
    {
        IntPtr h = GetStdHandle(-11);
        uint m;
        if (!GetConsoleMode(h, out m)) return false;
        if ((m & 0x0004) != 0) return true;
        return SetConsoleMode(h, m | 0x0004);
    }

    public static string ForegroundTitle()
    {
        StringBuilder sb = new StringBuilder(256);
        GetWindowText(GetForegroundWindow(), sb, 256);
        return sb.ToString();
    }
}

// @loraxxi
// @loraxxi
public static class AMArt
{
    private static string[][] G;
    private static int[] X;
    public static int Width;
    public static int Amp = 1; // @loraxxi
    public static int Height { get { return 6 + 2 * Amp + 1; } } // @loraxxi

    public static void Init(string[] glyphs)
    {
        G = new string[glyphs.Length][];
        X = new int[glyphs.Length];
        int x = 0;
        for (int i = 0; i < glyphs.Length; i++)
        {
            G[i] = glyphs[i].Replace("\r", "").Split('\n');
            X[i] = x;
            int w = 0;
            foreach (string r in G[i]) w = Math.Max(w, r.Length);
            x += w;
        }
        Width = x;
    }

    // @loraxxi
    private static void Frame(double t, out char[][] ch, out byte[][] sh)
    {
        int H = Height;
        ch = new char[H][]; sh = new byte[H][];
        for (int y = 0; y < H; y++)
        {
            ch[y] = new char[Width]; sh[y] = new byte[Width];
            for (int x = 0; x < Width; x++) ch[y][x] = ' ';
        }
        for (int i = 0; i < G.Length; i++)
        {
            int off = (int)Math.Round(Amp + Amp * Math.Sin(i * 0.72 - t * 2.6));
            for (int r = 0; r < G[i].Length; r++)
            {
                string row = G[i][r];
                for (int c = 0; c < row.Length; c++)
                {
                    char k = row[c];
                    if (k == ' ') continue;
                    int x = X[i] + c, y = r + off;
                    if (y < 0 || y >= H - 1) continue;
                    ch[y][x] = k;
                    if (k == '\u2588')
                    {
                        double v = Math.Sin(x * 0.11 + y * 0.45 - t * 2.4);
                        sh[y][x] = (byte)(v > 0.25 ? 3 : 2);
                    }
                    else sh[y][x] = 1; // @loraxxi
                }
            }
        }
        int wy = H - 1;
        for (int x = 0; x < Width; x++)
        {
            double v = Math.Sin(x * 0.30 - t * 5.0) + 0.4 * Math.Sin(x * 0.09 + t * 1.6);
            ch[wy][x] = v < -0.45 ? '_' : (v < 0.45 ? '-' : '\u00AF');
            double b = Math.Sin(x * 0.07 - t * 2.2);
            sh[wy][x] = (byte)(b > 0.55 ? 3 : (b > -0.2 ? 2 : 1));
        }
    }

    // @loraxxi
    public static string[] VT(double t, int indent)
    {
        char[][] ch; byte[][] sh; Frame(t, out ch, out sh);
        string[] codes = { "", "\x1b[90m", "\x1b[37m", "\x1b[97m" };
        string[] o = new string[ch.Length];
        string pad = new string(' ', indent);
        for (int y = 0; y < ch.Length; y++)
        {
            StringBuilder b = new StringBuilder(pad);
            int cur = -1;
            for (int x = 0; x < Width; x++)
            {
                int s = sh[y][x];
                if (s != 0 && s != cur) { b.Append(codes[s]); cur = s; }
                b.Append(ch[y][x]);
            }
            b.Append("\x1b[0m");
            o[y] = b.ToString();
        }
        return o;
    }

    // @loraxxi
    public static string[] Plain(double t)
    {
        char[][] ch; byte[][] sh; Frame(t, out ch, out sh);
        string[] o = new string[ch.Length * 2];
        for (int y = 0; y < ch.Length; y++)
        {
            o[y * 2] = new string(ch[y]);
            StringBuilder b = new StringBuilder();
            for (int x = 0; x < Width; x++) b.Append((char)('0' + sh[y][x]));
            o[y * 2 + 1] = b.ToString();
        }
        return o;
    }
}'@
if (-not ('AMNative' -as [type])) { Add-Type -TypeDefinition $NativeCode -Language CSharp }
try { Add-Type -AssemblyName System.Windows.Forms } catch {}

# @loraxxi
# @loraxxi
# @loraxxi
$Script:Root         = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$Script:SettingsPath = Join-Path $Script:Root 'antimatter.settings.json'
$Script:Rng          = New-Object System.Random
$Script:Inv          = [System.Globalization.CultureInfo]::InvariantCulture
$Script:AppTitle     = 'ANTIMATTER // BY @LORAXXI'
$Script:IW           = 68 # @loraxxi

function Get-DefaultSettings {
    [ordered]@{
        QuickMin    = 8 # @loraxxi
        QuickMax    = 18
        ExtraMin    = 3 # @loraxxi
        ExtraMax    = 10
        HoldMin     = 40 # @loraxxi
        HoldMax     = 110
        Countdown   = 5 # @loraxxi
        AutoStopMin = 0 # @loraxxi
        Shuffle     = $true # @loraxxi
        Beep        = $false # @loraxxi
        Animate     = $true # @loraxxi
        StopKey     = 0x77 # @loraxxi
        PauseKey    = 0x76 # @loraxxi
        LastKeys    = @()
        LastBase    = 0
    }
}

function Import-Settings {
    $Script:S = Get-DefaultSettings
    if (Test-Path -LiteralPath $Script:SettingsPath) {
        try {
            $j = Get-Content -LiteralPath $Script:SettingsPath -Raw | ConvertFrom-Json
            foreach ($k in @($Script:S.Keys)) {
                if ($j.PSObject.Properties.Name -contains $k) { $Script:S[$k] = $j.$k }
            }
        } catch { }
    }
    $Script:S.LastKeys = @(@($Script:S.LastKeys) | Where-Object { $null -ne $_ } | ForEach-Object { [int]$_ })
    $Script:S.StopKey  = [int]$Script:S.StopKey
    $Script:S.PauseKey = [int]$Script:S.PauseKey
    $Script:S.Shuffle  = [bool]$Script:S.Shuffle
    $Script:S.Beep     = [bool]$Script:S.Beep
    $Script:S.Animate  = [bool]$Script:S.Animate
}

function Save-Settings {
    try { $Script:S | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $Script:SettingsPath -Encoding UTF8 } catch { }
}

# @loraxxi
# @loraxxi
# @loraxxi
function W([string]$t, [string]$fg = 'Gray', [string]$bg = '') {
    if ($t.Length -eq 0) { return }
    if ($bg) { Write-Host $t -NoNewline -ForegroundColor $fg -BackgroundColor $bg }
    else     { Write-Host $t -NoNewline -ForegroundColor $fg }
}
function WL([string]$t = '', [string]$fg = 'Gray') { Write-Host $t -ForegroundColor $fg }
function At([int]$x, [int]$y) { try { [Console]::SetCursorPosition($x, $y) } catch { } }
function Pad([string]$t, [int]$n) { if ($null -eq $t) { $t = '' }; if ($t.Length -gt $n) { $t.Substring(0, $n) } else { $t.PadRight($n) } }
function Fs($v) { ([double]$v).ToString('0.##', $Script:Inv) + 's' }
function Fmt-Time([double]$ms) { [TimeSpan]::FromMilliseconds($ms).ToString('hh\:mm\:ss') }
function Seg([string]$t, [string]$fg = 'Gray', [string]$bg = '') { [pscustomobject]@{ T = $t; F = $fg; B = $bg } }
function New-MenuItem([string]$k, [string]$label, [string]$desc, [string]$id = '') { [pscustomobject]@{ K = $k; Label = $label; Desc = $desc; Id = $id } }

function Clear-ConsoleInput {
    try { while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) } } catch { }
}

$Script:Glyphs = @{
    'A' = " █████╗ `n██╔══██╗`n███████║`n██╔══██║`n██║  ██║`n╚═╝  ╚═╝"
    'N' = "███╗   ██╗`n████╗  ██║`n██╔██╗ ██║`n██║╚██╗██║`n██║ ╚████║`n╚═╝  ╚═══╝"
    'T' = "████████╗`n╚══██╔══╝`n   ██║   `n   ██║   `n   ██║   `n   ╚═╝   "
    'I' = "██╗`n██║`n██║`n██║`n██║`n╚═╝"
    'M' = "███╗   ███╗`n████╗ ████║`n██╔████╔██║`n██║╚██╔╝██║`n██║ ╚═╝ ██║`n╚═╝     ╚═╝"
    'E' = "███████╗`n██╔════╝`n█████╗  `n██╔══╝  `n███████╗`n╚══════╝"
    'R' = "██████╗ `n██╔══██╗`n██████╔╝`n██╔══██╗`n██║  ██║`n╚═╝  ╚═╝"
}
[AMArt]::Init([string[]]@('ANTIMATTER'.ToCharArray() | ForEach-Object { $Script:Glyphs[[string]$_] }))
$Script:Clock   = [Diagnostics.Stopwatch]::StartNew()
$Script:LogoTop = 1
$Script:LogoIndent = 3
$Script:VT = $false
try { $Script:VT = [AMNative]::EnableVT() } catch { $Script:VT = $false }

# @loraxxi
function Draw-Logo {
    $t = $Script:Clock.Elapsed.TotalSeconds
    if (-not $Script:S.Animate) { $t = 0.9 }
    try {
        if ($Script:VT) {
            $rows = [AMArt]::VT($t, $Script:LogoIndent)
            for ($i = 0; $i -lt $rows.Count; $i++) { [Console]::SetCursorPosition(0, $Script:LogoTop + $i); [Console]::Write($rows[$i]) }
        } else {
            $p = [AMArt]::Plain($t)
            $map = @{ '1' = 'DarkGray'; '2' = 'Gray'; '3' = 'White'; '0' = 'Black' }
            for ($y = 0; $y -lt $p.Count / 2; $y++) {
                At 0 ($Script:LogoTop + $y); W (' ' * $Script:LogoIndent)
                $txt = $p[$y * 2]; $sh = $p[$y * 2 + 1]; $i = 0
                while ($i -lt $txt.Length) {
                    $j = $i; while ($j -lt $txt.Length -and $sh[$j] -eq $sh[$i]) { $j++ }
                    W $txt.Substring($i, $j - $i) $map[[string]$sh[$i]]
                    $i = $j
                }
            }
        }
    } catch { }
}

function Show-Banner([string]$Section = '') {
    [Console]::CursorVisible = $false
    $Host.UI.RawUI.BackgroundColor = 'Black'
    [Console]::Clear()
    Draw-Logo
    At 0 ($Script:LogoTop + [AMArt]::Height)
    W (' ' * $Script:LogoIndent); W ' @LORAXXI ' 'Black' 'White'
    W '   '; W (Get-KeyName $Script:S.StopKey) 'Gray'; W ' = stop' 'DarkGray'; WL
    WL
    if ($Section) { W '   » ' 'DarkGray'; WL $Section 'White'; WL }
}

# @loraxxi
# @loraxxi
# @loraxxi
$Script:KeyNames = @{
    0x08 = 'BACKSPACE'; 0x09 = 'TAB'; 0x0D = 'ENTER'; 0x13 = 'PAUSE'; 0x14 = 'CAPSLOCK'; 0x1B = 'ESC'; 0x20 = 'SPACE'
    0x21 = 'PAGE UP'; 0x22 = 'PAGE DOWN'; 0x23 = 'END'; 0x24 = 'HOME'; 0x25 = 'LEFT'; 0x26 = 'UP'; 0x27 = 'RIGHT'; 0x28 = 'DOWN'
    0x2C = 'PRINTSCR'; 0x2D = 'INSERT'; 0x2E = 'DELETE'; 0x5B = 'L-WIN'; 0x5C = 'R-WIN'; 0x5D = 'MENU'
    0x6A = 'NUM *'; 0x6B = 'NUM +'; 0x6D = 'NUM -'; 0x6E = 'NUM .'; 0x6F = 'NUM /'; 0x90 = 'NUMLOCK'; 0x91 = 'SCROLLLOCK'
    0xA0 = 'L-SHIFT'; 0xA1 = 'R-SHIFT'; 0xA2 = 'L-CTRL'; 0xA3 = 'R-CTRL'; 0xA4 = 'L-ALT'; 0xA5 = 'R-ALT'
    0xBA = ';'; 0xBB = '='; 0xBC = ','; 0xBD = '-'; 0xBE = '.'; 0xBF = '/'; 0xC0 = '`'; 0xDB = '['; 0xDC = '\'; 0xDD = ']'; 0xDE = "'"; 0xE2 = '<>'
}

function Get-KeyName([int]$vk) {
    if ($Script:KeyNames.ContainsKey($vk)) { return $Script:KeyNames[$vk] }
    if (($vk -ge 0x30 -and $vk -le 0x39) -or ($vk -ge 0x41 -and $vk -le 0x5A)) { return [string][char]$vk }
    if ($vk -ge 0x60 -and $vk -le 0x69) { return 'NUM ' + ($vk - 0x60) }
    if ($vk -ge 0x70 -and $vk -le 0x87) { return 'F' + ($vk - 0x6F) }
    try { return ([string][System.Windows.Forms.Keys]$vk).ToUpper() } catch { return ('VK 0x{0:X2}' -f $vk) }
}

# @loraxxi
function Read-KeyCapture {
    Clear-ConsoleInput
    while ([AMNative]::AnyDown()) { Start-Sleep -Milliseconds 15 } # @loraxxi
    $vk = 0
    while ($vk -eq 0) { Start-Sleep -Milliseconds 10; $vk = [AMNative]::FirstDown() }
    while ([AMNative]::IsDown($vk)) { Start-Sleep -Milliseconds 10 } # @loraxxi
    Start-Sleep -Milliseconds 30
    Clear-ConsoleInput
    return $vk
}

# @loraxxi
# @loraxxi
# @loraxxi
# @loraxxi
# @loraxxi
# @loraxxi
function Show-Menu {
    param([string]$Section, [object[]]$Items, [int]$Selected = 0, [string[]]$Info = @(), [switch]$NoEscape)
    Show-Banner $Section
    foreach ($l in $Info) { WL ('   ' + $l) 'Gray' }
    if ($Info.Count) { WL }
    $top = [Console]::CursorTop
    $descRow = $top + $Items.Count + 1
    if ($Selected -ge $Items.Count -or $Selected -lt 0) { $Selected = 0 }

    while ($true) {
        for ($i = 0; $i -lt $Items.Count; $i++) {
            At 0 ($top + $i)
            $txt = Pad ('  {0}   {1}' -f $Items[$i].K, $Items[$i].Label) 62
            if ($i -eq $Selected) { W '   '; W '►' 'White'; W ' '; W $txt 'Black' 'White'; W ' ' }
            else                  { W '     '; W $txt 'Gray'; W ' ' }
        }
        At 0 $descRow; W '   '; W (Pad $Items[$Selected].Desc 80) 'DarkGray'
        At 0 ($descRow + 2)
        $hint = '   press the key shown   ·   W/S move   ·   ENTER/SPACE select'
        if (-not $NoEscape) { $hint += '   ·   ESC back' }
        W (Pad $hint 86) 'DarkGray'

        # @loraxxi
        while (-not [Console]::KeyAvailable) {
            if ($Script:S.Animate) { Draw-Logo }
            Start-Sleep -Milliseconds 70
        }
        $k = [Console]::ReadKey($true)
        if     ($k.Key -eq 'W')         { $Selected = ($Selected - 1 + $Items.Count) % $Items.Count }
        elseif ($k.Key -eq 'S')         { $Selected = ($Selected + 1) % $Items.Count }
        elseif ($k.Key -eq 'Enter' -or $k.Key -eq 'Spacebar') { return $Selected }
        elseif ($k.Key -eq 'Escape' -or $k.Key -eq 'Backspace') { if (-not $NoEscape) { return -1 } }
        else {
            $ch = ([string]$k.KeyChar).ToUpper()
            for ($i = 0; $i -lt $Items.Count; $i++) { if ($ch -and $Items[$i].K -eq $ch) { return $i } }
        }
    }
}

# @loraxxi
function Read-Number {
    param([string]$Prompt, [double]$Min, [double]$Max, [switch]$Decimal, $Default = $null)
    while ($true) {
        W '   '; W $Prompt 'White'
        if ($null -ne $Default) { W (' [' + $Default + ']') 'DarkGray' }
        W '  › ' 'White'
        [Console]::CursorVisible = $true
        $raw = [Console]::ReadLine()
        [Console]::CursorVisible = $false
        if ($null -eq $raw) { return $null }
        $raw = $raw.Trim().ToLower() -replace ',', '.'
        $raw = $raw -replace '\s*(s|sec|secs|seconds|ms|min)$', ''
        if ($raw -match '^(b|back|q|quit)$') { return $null }
        if ($raw -eq '' -and $null -ne $Default) { return $Default }
        [double]$val = 0
        if ([double]::TryParse($raw, [System.Globalization.NumberStyles]::Float, $Script:Inv, [ref]$val)) {
            if (-not $Decimal -and $val -ne [math]::Floor($val)) { WL '     × whole numbers only' 'DarkGray'; continue }
            if ($val -lt $Min -or $val -gt $Max) { WL ('     × must be between {0} and {1}' -f $Min, $Max) 'DarkGray'; continue }
            if ($Decimal) { return [double]$val } else { return [int]$val }
        }
        WL '     × that is not a number  (type b to go back)' 'DarkGray'
    }
}

function Wait-AnyKey([string]$msg = 'Press any key to return to the menu...') {
    WL; W '   '; W $msg 'DarkGray'
    Clear-ConsoleInput
    [void][Console]::ReadKey($true)
}

# @loraxxi
function Test-ConsoleAbort {
    try {
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Escape') { return $true }
            if ($k.Key -eq 'C' -and ($k.Modifiers -band [ConsoleModifiers]::Control)) { return $true }
        }
    } catch { }
    return $false
}

# @loraxxi
# @loraxxi
# @loraxxi
function Get-RoundOrder([int[]]$Keys, [int]$Avoid) {
    $a = [int[]]$Keys.Clone()
    if ($Script:S.Shuffle -and $a.Count -gt 1) {
        for ($i = $a.Count - 1; $i -gt 0; $i--) { $j = $Script:Rng.Next($i + 1); $t = $a[$i]; $a[$i] = $a[$j]; $a[$j] = $t }
        # @loraxxi
        if ($a[0] -eq $Avoid) {
            $alt = @(); for ($i = 1; $i -lt $a.Count; $i++) { if ($a[$i] -ne $Avoid) { $alt += $i } }
            if ($alt.Count) { $j = $alt[$Script:Rng.Next($alt.Count)]; $t = $a[0]; $a[0] = $a[$j]; $a[$j] = $t }
        }
    }
    return , $a
}

function Write-Row([int]$y, [object[]]$Segs) {
    At 0 $y
    W '   │' 'DarkGray'
    $len = 0
    foreach ($s in $Segs) {
        $t = $s.T
        if ($len + $t.Length -gt $Script:IW) { $t = $t.Substring(0, [math]::Max(0, $Script:IW - $len)) }
        W $t $s.F $s.B
        $len += $t.Length
    }
    if ($len -lt $Script:IW) { W (' ' * ($Script:IW - $len)) }
    W '│' 'DarkGray'
}
function Write-Border([int]$y, [string]$l, [string]$r, [string]$title = '') {
    At 0 $y
    $line = if ($title) { '─ ' + $title + ' ' + ('─' * ($Script:IW - $title.Length - 3)) } else { '─' * $Script:IW }
    W ('   ' + $l + $line + $r) 'DarkGray'
}

function Invoke-Countdown([string[]]$Info) {
    Show-Banner 'GET READY'
    foreach ($l in $Info) { WL ('   ' + $l) 'Gray' }
    WL
    $row = [Console]::CursorTop
    $n = [int]$Script:S.Countdown
    for ($t = $n; $t -gt 0; $t--) {
        At 0 $row
        W '   Click into your target window now...  starting in ' 'White'
        W (' {0,2} ' -f $t) 'Black' 'White'
        At 0 ($row + 2)
        $bar = ('█' * ($n - $t + 1) * 3).PadRight($n * 3, '░')
        W ('   ' + $bar) 'DarkGray'
        $sw = [Diagnostics.Stopwatch]::StartNew()
        while ($sw.ElapsedMilliseconds -lt 1000) {
            if ([AMNative]::IsDown($Script:S.StopKey) -or (Test-ConsoleAbort)) { return $false }
            if ($Script:S.Animate) { Draw-Logo }
            Start-Sleep -Milliseconds 40
        }
    }
    return $true
}

function Start-Run {
    param([int[]]$Keys, [string]$Mode, [double]$Base = 0)

    $S = $Script:S
    $isSet = ($Mode -eq 'SET')
    if ($isSet) {
        $lo = $Base + [double]$S.ExtraMin; $hi = $Base + [double]$S.ExtraMax
        $shuf = if ($S.Shuffle -and $Keys.Count -gt 1) { '  ·  shuffled each round' } else { '' }
        $modeText = 'SET KEYS  ·  {0} key(s){1}' -f $Keys.Count, $shuf
        $timing   = '{0} base + random {1}-{2}  =  {3}-{4} between presses' -f (Fs $Base), (Fs $S.ExtraMin), (Fs $S.ExtraMax), (Fs $lo), (Fs $hi)
    } else {
        $lo = [double]$S.QuickMin; $hi = [double]$S.QuickMax
        $modeText = 'QUICK START  ·  1 key'
        $timing   = 'random {0}-{1} between presses' -f (Fs $lo), (Fs $hi)
    }
    $names     = @($Keys | ForEach-Object { Get-KeyName $_ })
    $stopName  = Get-KeyName $S.StopKey
    $pauseName = Get-KeyName $S.PauseKey

    $info = @(
        "MODE     $modeText"
        "KEYS     $($names -join '   ')"
        "TIMING   $timing"
        "HOTKEYS  $stopName = stop   ·   $pauseName = pause/resume   ·   ESC / Ctrl+C here = stop"
    )

    $prevCtrlC = $false
    try { $prevCtrlC = [Console]::TreatControlCAsInput; [Console]::TreatControlCAsInput = $true } catch { }

    $held = 0; $presses = 0; $round = 0; $pausedMs = 0.0
    $reason = 'Stopped by you.'
    $sw = $null

    try {
        if (-not (Invoke-Countdown $info)) { $reason = 'Cancelled before the first press.' }
        else {
            # @loraxxi
            Show-Banner 'RUNNING'
            $y = [Console]::CursorTop
            Write-Border ($y + 0)  '┌' '┐' 'LIVE'
            Write-Border ($y + 5)  '├' '┤'
            Write-Border ($y + 9)  '├' '┤' 'LOG'
            Write-Border ($y + 16) '└' '┘'
            At 0 ($y + 17); W ('     {0} pause/resume   ·   {1} stop (works in any window)   ·   ESC / Ctrl+C here' -f $pauseName, $stopName) 'DarkGray'

            $log       = New-Object System.Collections.Generic.List[string]
            $queue     = New-Object System.Collections.Generic.Queue[int]
            $order     = @(); $pos = 0; $last = -1
            $paused    = $false; $pausePrev = $true # @loraxxi
            $gapMs     = 0.0; $waited = 0.0; $nextVk = 0; $lastHold = 0
            $target    = ''
            $sw        = [Diagnostics.Stopwatch]::StartNew()

            function Add-Log([string]$line) { $log.Add(('{0:HH:mm:ss}  {1}' -f (Get-Date), $line)); while ($log.Count -gt 6) { $log.RemoveAt(0) } }

            function Draw-Slow {
                $active = $sw.ElapsedMilliseconds - $pausedMs
                Write-Row ($y + 2) @((Seg '  MODE     ' 'DarkGray'), (Seg (Pad $modeText 33) 'White'), (Seg 'PRESSES  ' 'DarkGray'), (Seg ([string]$presses) 'White'))
                Write-Row ($y + 3) @((Seg '  TIMING   ' 'DarkGray'), (Seg $timing 'Gray'))
                # @loraxxi
                $segs = @(Seg $(if ($isSet) { '  ORDER    ' } else { '  KEY      ' }) 'DarkGray')
                for ($i = 0; $i -lt $order.Count; $i++) {
                    $n = Get-KeyName $order[$i]
                    if ($i -lt $pos)      { $segs += Seg $n 'DarkGray' }
                    elseif ($i -eq $pos)  { $segs += Seg (' ' + $n + ' ') 'Black' 'White' }
                    else                  { $segs += Seg $n 'Gray' }
                    $segs += Seg '  '
                }
                Write-Row ($y + 6) $segs
                for ($i = 0; $i -lt 6; $i++) {
                    $idx = $log.Count - 6 + $i
                    $txt = if ($idx -ge 0) { $log[$idx] } else { '' }
                    $col = if ($idx -eq $log.Count - 1) { 'White' } elseif ($idx -ge $log.Count - 3) { 'Gray' } else { 'DarkGray' }
                    Write-Row ($y + 10 + $i) @((Seg ('  ' + $txt) $col))
                }
                $Host.UI.RawUI.WindowTitle = 'ANTIMATTER // BY @LORAXXI  ·  {0}  ·  {1} presses' -f $(if ($paused) { 'PAUSED' } else { 'RUNNING' }), $presses
            }

            function Draw-Fast {
                $now    = $sw.ElapsedMilliseconds
                $active = $now - $pausedMs
                $blink  = ([math]::Floor($now / 500) % 2) -eq 0
                if ($paused) { $st = Seg (Pad '○ PAUSED' 33) 'Gray' }
                else         { $st = Seg (Pad '● RUNNING' 33) $(if ($blink) { 'White' } else { 'DarkGray' }) }
                Write-Row ($y + 1) @((Seg '  STATUS   ' 'DarkGray'), $st, (Seg 'ACTIVE   ' 'DarkGray'), (Seg (Fmt-Time $active) 'White'))

                $tgt = if ($target -eq $Host.UI.RawUI.WindowTitle -or $target -like 'ANTIMATTER*') { '(this window - click your target!)' } elseif ($target) { $target } else { '(desktop)' }
                $rl  = if ($isSet) { 'ROUND    ' } else { 'CYCLE    ' }
                Write-Row ($y + 4) @((Seg '  TARGET   ' 'DarkGray'), (Seg (Pad $tgt 33) 'Gray'), (Seg $rl 'DarkGray'), (Seg ([string]$round) 'White'))

                $remain = [math]::Max(0, ($gapMs - $waited) / 1000)
                $segs = @((Seg '  NEXT     ' 'DarkGray'), (Seg (' ' + (Get-KeyName $nextVk) + ' ') 'Black' 'White'),
                          (Seg '  in ' 'DarkGray'), (Seg ($remain.ToString('00.0', $Script:Inv) + 's') 'White'),
                          (Seg ('   of ' + ($gapMs / 1000).ToString('0.0', $Script:Inv) + 's gap') 'DarkGray'))
                if ($paused) { $segs += Seg '   (paused)' 'Gray' }
                Write-Row ($y + 7) $segs

                $pct = if ($gapMs -gt 0) { [math]::Min(1, $waited / $gapMs) } else { 1 }
                $bw = 50; $fill = [int][math]::Round($pct * $bw)
                Write-Row ($y + 8) @((Seg '  '), (Seg ('█' * $fill) 'White'), (Seg ('░' * ($bw - $fill)) 'DarkGray'), (Seg ('  {0,3}%' -f [int]($pct * 100)) 'Gray'))
            }

            # @loraxxi
            :run while ($true) {
                if ($queue.Count -eq 0) {
                    $round++; $order = Get-RoundOrder $Keys $last; $pos = 0
                    foreach ($k in $order) { $queue.Enqueue($k) }
                }
                $vk = $queue.Dequeue()

                # @loraxxi
                $lastHold = $Script:Rng.Next([int]$S.HoldMin, [int]$S.HoldMax + 1)
                $held = $vk
                [AMNative]::Tap($vk, $lastHold)
                $held = 0
                if ($S.Beep) { try { [Console]::Beep(880, 25) } catch { } }
                $presses++; $last = $vk; $pos++

                # @loraxxi
                if ($queue.Count -eq 0) {
                    $round++; $order = Get-RoundOrder $Keys $last; $pos = 0
                    foreach ($k in $order) { $queue.Enqueue($k) }
                }
                $nextVk = $queue.Peek()
                $gap    = $lo + $Script:Rng.NextDouble() * ($hi - $lo)
                $gapMs  = $gap * 1000.0
                $waited = 0.0
                Add-Log ('►  {0}  held {1,3}ms   ·   next: {2} in {3}s' -f (Pad (Get-KeyName $vk) 10), $lastHold, (Get-KeyName $nextVk), $gap.ToString('0.0', $Script:Inv))
                $target = [AMNative]::ForegroundTitle()
                Draw-Slow; Draw-Fast

                # @loraxxi
                $lastTick = $sw.ElapsedMilliseconds; $lastDraw = 0; $lastTitle = 0
                while ($waited -lt $gapMs) {
                    Start-Sleep -Milliseconds 40
                    $now = $sw.ElapsedMilliseconds; $dt = $now - $lastTick; $lastTick = $now

                    if ([AMNative]::IsDown($S.StopKey)) { $reason = "Stopped with $stopName."; break run }
                    if (Test-ConsoleAbort)              { $reason = 'Stopped from the AntiMatter window.'; break run }

                    $p = [AMNative]::IsDown($S.PauseKey)
                    if ($p -and -not $pausePrev) {
                        $paused = -not $paused
                        Add-Log $(if ($paused) { '○  paused' } else { '●  resumed' })
                        Draw-Slow
                    }
                    $pausePrev = $p

                    if ($paused) { $pausedMs += $dt } else { $waited += $dt }

                    if ([double]$S.AutoStopMin -gt 0 -and ($now - $pausedMs) -ge [double]$S.AutoStopMin * 60000) {
                        $reason = 'Auto-stop timer reached ({0} min).' -f $S.AutoStopMin; break run
                    }
                    if ($now - $lastTitle -ge 500) { $target = [AMNative]::ForegroundTitle(); $lastTitle = $now }
                    if ($now - $lastDraw -ge 100)  { Draw-Fast; if ($S.Animate) { Draw-Logo }; $lastDraw = $now }
                }
            }
        }
    }
    finally {
        if ($held -ne 0) { try { [AMNative]::Up($held) } catch { } }
        try { [Console]::TreatControlCAsInput = $prevCtrlC } catch { }
        $Host.UI.RawUI.WindowTitle = $Script:AppTitle
    }

    # @loraxxi
    $t0 = [Diagnostics.Stopwatch]::StartNew()
    while ([AMNative]::IsDown($S.StopKey) -and $t0.ElapsedMilliseconds -lt 3000) { Start-Sleep -Milliseconds 20 }
    Clear-ConsoleInput

    Show-Banner 'SESSION ENDED'
    WL ('   ' + $reason) 'White'
    WL
    $active = if ($sw) { $sw.ElapsedMilliseconds - $pausedMs } else { 0 }
    WL ('   PRESSES   {0}' -f $presses) 'Gray'
    if ($isSet) { WL ('   ROUNDS    {0}' -f [math]::Max(0, $round - 1)) 'Gray' }
    WL ('   ACTIVE    {0}' -f (Fmt-Time $active)) 'Gray'
    WL ('   KEYS      {0}' -f ($names -join '   ')) 'Gray'
    Wait-AnyKey
}

# @loraxxi
# @loraxxi
# @loraxxi
function Test-Reserved([int]$vk) { return ($vk -eq $Script:S.StopKey -or $vk -eq $Script:S.PauseKey) }

function Read-KeySet([int]$Count) {
    Show-Banner ('SET KEYS  ·  step 3 of 3  ·  record {0} key(s)' -f $Count)
    WL '   Press each key one at a time - letters, numbers, F-keys, arrows, SPACE, SHIFT, CTRL...' 'Gray'
    WL ('   ESC = cancel   ·   reserved: {0} (stop), {1} (pause)' -f (Get-KeyName $Script:S.StopKey), (Get-KeyName $Script:S.PauseKey)) 'DarkGray'
    WL
    $top = [Console]::CursorTop
    $keys = New-Object System.Collections.Generic.List[int]
    $msgRow = $top + $Count + 1

    function Draw-Slots {
        for ($i = 0; $i -lt $Count; $i++) {
            At 0 ($top + $i)
            W ('   KEY {0:00}   ' -f ($i + 1)) 'DarkGray'
            if ($i -lt $keys.Count)      { W '[ ' 'DarkGray'; W (Pad (Get-KeyName $keys[$i]) 14) 'White'; W ' ]' 'DarkGray'; W '  √ ' 'Gray' }
            elseif ($i -eq $keys.Count)  { W '[ ' 'White'; W (Pad ' press a key...' 14) 'Black' 'White'; W ' ]' 'White'; W '  ◄ ' 'White' }
            else                         { W ('[ ' + (' ' * 14) + ' ]    ') 'DarkGray' }
        }
    }

    while ($keys.Count -lt $Count) {
        Draw-Slots
        $vk = Read-KeyCapture
        At 0 $msgRow; W (' ' * 80)
        if ($vk -eq 0x1B) { return $null }
        if (Test-Reserved $vk) {
            At 0 $msgRow; W ('   × {0} is a reserved hotkey - change it in Settings if you need it.' -f (Get-KeyName $vk)) 'Gray'
            continue
        }
        $keys.Add($vk)
    }
    Draw-Slots
    Start-Sleep -Milliseconds 350
    return , ($keys.ToArray())
}

function Show-Confirm([int[]]$Keys, [double]$Base, [switch]$Replay) {
    $S = $Script:S
    $names = ($Keys | ForEach-Object { Get-KeyName $_ }) -join '   '
    $lo = $Base + [double]$S.ExtraMin; $hi = $Base + [double]$S.ExtraMax
    $info = @(
        ('KEYS     ' + $names)
        ('TIMING   {0} base + random {1}-{2}  =  every {3}-{4}' -f (Fs $Base), (Fs $S.ExtraMin), (Fs $S.ExtraMax), (Fs $lo), (Fs $hi))
        ('ORDER    ' + $(if ($S.Shuffle -and $Keys.Count -gt 1) { 'shuffled every round' } else { 'as recorded' }))
        ('START    ' + $(if ([int]$S.Countdown -gt 0) { '{0}s countdown to switch windows' -f $S.Countdown } else { 'instantly' }))
    )
    $items = @(New-MenuItem '1' 'START' 'Begin pressing keys (after the countdown).')
    if (-not $Replay) { $items += New-MenuItem '2' 'Re-record keys' 'Record the keys again with the same timer.' }
    $items += New-MenuItem '0' 'Back to main menu' 'Discard and go back.'
    $r = Show-Menu $(if ($Replay) { 'REPLAY LAST SETUP' } else { 'SET KEYS  ·  ready' }) $items 0 $info
    if ($r -lt 0) { return 'back' }
    switch ($items[$r].K) { '1' { 'start' } '2' { 'redo' } default { 'back' } }
}

function Invoke-SetKeys {
    $S = $Script:S
    Show-Banner 'SET KEYS  ·  step 1 of 3'
    WL '   How many keys should AntiMatter press?' 'Gray'
    WL '   (type b to go back)' 'DarkGray'; WL
    $n = Read-Number 'Number of keys (1-20)' 1 20
    if ($null -eq $n) { return }

    Show-Banner 'SET KEYS  ·  step 2 of 3'
    WL '   Base timer between each key press, in seconds.' 'Gray'
    WL ('   A random {0}-{1} is added on top every time, so the timing never repeats.' -f (Fs $S.ExtraMin), (Fs $S.ExtraMax)) 'Gray'
    WL ('   Example: type 5  ->  each gap is somewhere between {0} and {1}.' -f (Fs (5 + [double]$S.ExtraMin)), (Fs (5 + [double]$S.ExtraMax))) 'DarkGray'
    WL '   (decimals ok, 0 = only the random part, b = back)' 'DarkGray'; WL
    $base = Read-Number 'Base timer (seconds)' 0 86400 -Decimal
    if ($null -eq $base) { return }

    while ($true) {
        $keys = Read-KeySet $n
        if ($null -eq $keys) { return }
        $r = Show-Confirm $keys $base
        if ($r -eq 'redo') { continue }
        if ($r -eq 'back') { return }
        $S.LastKeys = @($keys); $S.LastBase = $base; Save-Settings
        Start-Run -Keys $keys -Mode 'SET' -Base $base
        return
    }
}

function Invoke-QuickStart {
    $S = $Script:S
    while ($true) {
        Show-Banner 'QUICK START'
        WL '   Press the ONE key you want pressed.' 'White'
        WL ('   It gets pressed right away, then again every {0}-{1} at random.' -f (Fs $S.QuickMin), (Fs $S.QuickMax)) 'Gray'
        WL '   ESC = back' 'DarkGray'; WL
        W '   waiting for key  ' 'Gray'; W ' ... ' 'Black' 'White'
        $vk = Read-KeyCapture
        if ($vk -eq 0x1B) { return }
        if (Test-Reserved $vk) {
            WL; WL; WL ('   × {0} is a reserved hotkey. Pick another key.' -f (Get-KeyName $vk)) 'Gray'
            Start-Sleep -Milliseconds 1400; continue
        }
        Start-Run -Keys @($vk) -Mode 'QUICK'
        return
    }
}

function Invoke-ReplayLast {
    $S = $Script:S
    if (-not $S.LastKeys -or $S.LastKeys.Count -eq 0) {
        Show-Banner 'REPLAY LAST SETUP'
        WL '   No saved setup yet - use  1  Set Keys  first.' 'Gray'
        Wait-AnyKey; return
    }
    $keys = [int[]]$S.LastKeys
    if ((Show-Confirm $keys ([double]$S.LastBase) -Replay) -eq 'start') { Start-Run -Keys $keys -Mode 'SET' -Base ([double]$S.LastBase) }
}

function Edit-Number([string]$title, [string]$desc, [string]$key, [double]$min, [double]$max, [switch]$Decimal, [string]$unit = '') {
    Show-Banner ('SETTINGS  ·  ' + $title)
    WL ('   ' + $desc) 'Gray'
    WL ('   current: {0}{1}   ·   allowed: {2}-{3}   ·   b = cancel' -f $Script:S[$key], $unit, $min, $max) 'DarkGray'; WL
    $v = Read-Number 'New value' $min $max -Decimal:$Decimal
    if ($null -ne $v) { $Script:S[$key] = $v }
}

function Fix-Range([string]$a, [string]$b, [string]$changed) {
    $S = $Script:S
    if ([double]$S[$a] -gt [double]$S[$b]) { if ($changed -eq $a) { $S[$b] = $S[$a] } else { $S[$a] = $S[$b] } }
}

function Edit-Hotkey([string]$key, [string]$label) {
    $other = if ($key -eq 'StopKey') { 'PauseKey' } else { 'StopKey' }
    while ($true) {
        Show-Banner ('SETTINGS  ·  ' + $label)
        WL ('   Press the new {0}.  (current: {1})' -f $label, (Get-KeyName $Script:S[$key])) 'White'
        WL '   It works globally, even when your game/app is focused. Pick a key you never use.' 'Gray'
        WL '   ESC = cancel' 'DarkGray'; WL
        $vk = Read-KeyCapture
        if ($vk -eq 0x1B) { return }
        if ($vk -eq $Script:S[$other]) { WL ('   × {0} is already used by the other hotkey.' -f (Get-KeyName $vk)) 'Gray'; Start-Sleep -Milliseconds 1400; continue }
        $Script:S[$key] = $vk
        WL ('   √ set to {0}' -f (Get-KeyName $vk)) 'White'; Start-Sleep -Milliseconds 700
        return
    }
}

function Show-Settings {
    $sel = 0
    while ($true) {
        $S = $Script:S
        $f = { param($l, $v) '{0,-34}{1}' -f $l, $v }
        $items = @(
            New-MenuItem '1' (& $f 'Quick Start  · min delay'   (Fs $S.QuickMin))  'Shortest random wait between Quick Start presses.' 'QuickMin'
            New-MenuItem '2' (& $f 'Quick Start  · max delay'   (Fs $S.QuickMax))  'Longest random wait between Quick Start presses.' 'QuickMax'
            New-MenuItem '3' (& $f 'Set Keys     · random add min' ('+' + (Fs $S.ExtraMin))) 'Minimum random seconds added on top of your base timer.' 'ExtraMin'
            New-MenuItem '4' (& $f 'Set Keys     · random add max' ('+' + (Fs $S.ExtraMax))) 'Maximum random seconds added on top of your base timer.' 'ExtraMax'
            New-MenuItem '5' (& $f 'Key hold     · min'         ('{0} ms' -f $S.HoldMin))  'How long a key is held down (random between min and max = more human).' 'HoldMin'
            New-MenuItem '6' (& $f 'Key hold     · max'         ('{0} ms' -f $S.HoldMax))  'Raise this if a game ignores very short taps.' 'HoldMax'
            New-MenuItem '7' (& $f 'Start countdown'            (Fs $S.Countdown)) 'Seconds you get to click into your target window before pressing starts.' 'Countdown'
            New-MenuItem '8' (& $f 'Auto-stop after'            $(if ([double]$S.AutoStopMin -gt 0) { '{0} min' -f $S.AutoStopMin } else { 'never' })) 'Stop automatically after this many active minutes (0 = never).' 'AutoStopMin'
            New-MenuItem '9' (& $f 'Shuffle keys each round'    $(if ($S.Shuffle) { 'ON' } else { 'OFF' })) 'ON = new random order every round. OFF = the order you recorded.' 'Shuffle'
            New-MenuItem 'A' (& $f 'Beep on each press'         $(if ($S.Beep) { 'ON' } else { 'OFF' })) 'Short beep from the PC speaker each time a key is pressed.' 'Beep'
            New-MenuItem 'B' (& $f 'Animated wavy logo'         $(if ($S.Animate) { 'ON' } else { 'OFF' })) 'Turn the moving logo off if the console flickers on a slow PC.' 'Animate'
            New-MenuItem 'K' (& $f 'Stop hotkey'                (Get-KeyName $S.StopKey))  'Global key that stops a running session.' 'StopKey'
            New-MenuItem 'P' (& $f 'Pause hotkey'               (Get-KeyName $S.PauseKey)) 'Global key that pauses / resumes a running session.' 'PauseKey'
            New-MenuItem 'R' 'Reset everything to defaults'     'Restore all settings above (your last setup is kept).' 'Reset'
            New-MenuItem '0' 'Back'                             'Return to the main menu. Settings save automatically.' 'Back'
        )
        $r = Show-Menu 'SETTINGS' $items $sel
        if ($r -lt 0) { return }
        $sel = $r
        switch ($items[$r].Id) {
            'QuickMin'    { Edit-Number 'Quick Start min delay' 'Shortest random wait between Quick Start presses, in seconds.' 'QuickMin' 0.1 86400 -Decimal 's'; Fix-Range 'QuickMin' 'QuickMax' 'QuickMin' }
            'QuickMax'    { Edit-Number 'Quick Start max delay' 'Longest random wait between Quick Start presses, in seconds.'  'QuickMax' 0.1 86400 -Decimal 's'; Fix-Range 'QuickMin' 'QuickMax' 'QuickMax' }
            'ExtraMin'    { Edit-Number 'Random add min' 'Minimum random seconds added to the Set Keys base timer.' 'ExtraMin' 0 86400 -Decimal 's'; Fix-Range 'ExtraMin' 'ExtraMax' 'ExtraMin' }
            'ExtraMax'    { Edit-Number 'Random add max' 'Maximum random seconds added to the Set Keys base timer.' 'ExtraMax' 0 86400 -Decimal 's'; Fix-Range 'ExtraMin' 'ExtraMax' 'ExtraMax' }
            'HoldMin'     { Edit-Number 'Key hold min' 'Shortest time a key is held down, in milliseconds.' 'HoldMin' 10 5000 -unit ' ms'; Fix-Range 'HoldMin' 'HoldMax' 'HoldMin' }
            'HoldMax'     { Edit-Number 'Key hold max' 'Longest time a key is held down, in milliseconds.'  'HoldMax' 10 5000 -unit ' ms'; Fix-Range 'HoldMin' 'HoldMax' 'HoldMax' }
            'Countdown'   { Edit-Number 'Start countdown' 'Seconds before the first press (time to click into your game/app).' 'Countdown' 0 60 -unit 's' }
            'AutoStopMin' { Edit-Number 'Auto-stop' 'Stop automatically after this many active minutes. 0 = never.' 'AutoStopMin' 0 10080 -unit ' min' }
            'Shuffle'     { $S.Shuffle = -not $S.Shuffle }
            'Beep'        { $S.Beep = -not $S.Beep }
            'Animate'     { $S.Animate = -not $S.Animate }
            'StopKey'     { Edit-Hotkey 'StopKey'  'STOP hotkey' }
            'PauseKey'    { Edit-Hotkey 'PauseKey' 'PAUSE hotkey' }
            'Reset'       { $lk = $S.LastKeys; $lb = $S.LastBase; $Script:S = Get-DefaultSettings; $Script:S.LastKeys = $lk; $Script:S.LastBase = $lb }
            'Back'        { Save-Settings; return }
        }
        Save-Settings
    }
}

function Show-Help {
    $S = $Script:S
    Show-Banner 'HELP'
    $lines = @(
        ,@('WHAT IT DOES', 'White')
        ,@('  Presses keyboard keys for you, like a real keyboard (Windows SendInput + scan codes),', 'Gray')
        ,@('  with random timing so it never looks robotic.', 'Gray')
        ,@('', 'Gray')
        ,@('1  SET KEYS', 'White')
        ,@('  Choose how many keys and a base timer, then press the keys one by one.', 'Gray')
        ,@(('  Every gap = your timer + random {0}-{1}.  Order is shuffled each round, and the same' -f (Fs $S.ExtraMin), (Fs $S.ExtraMax)), 'Gray')
        ,@('  key is never pressed twice in a row between rounds.', 'Gray')
        ,@('', 'Gray')
        ,@('2  QUICK START', 'White')
        ,@(('  One key, no questions. Pressed right away, then every {0}-{1} at random.' -f (Fs $S.QuickMin), (Fs $S.QuickMax)), 'Gray')
        ,@('', 'Gray')
        ,@('MENUS', 'White')
        ,@('  Press the key shown next to an option, or W/S + ENTER/SPACE.  ESC / BACKSPACE = back.', 'Gray')
        ,@('', 'Gray')
        ,@('HOTKEYS (work in any window)', 'White')
        ,@(('  {0} = stop    {1} = pause/resume    ESC or Ctrl+C in this window = stop' -f (Get-KeyName $S.StopKey), (Get-KeyName $S.PauseKey)), 'Gray')
        ,@('', 'Gray')
        ,@('TIPS', 'White')
        ,@('  · Use the countdown to click into your target window - keys go to whatever is focused.', 'Gray')
        ,@('  · Game running as admin? Right-click AntiMatter.bat > Run as administrator.', 'Gray')
        ,@('  · 60% keyboard: F7/F8 = Fn+7 / Fn+8, or pick other hotkeys in Settings.', 'Gray')
        ,@('  · Game ignores taps? Raise "Key hold" in Settings (e.g. 80-150 ms).', 'Gray')
        ,@('  · Settings + last setup are saved in antimatter.settings.json next to the script.', 'Gray')
        ,@('  · Some online games forbid automation tools - check the rules before using it there.', 'DarkGray')
    )
    foreach ($l in $lines) { WL ('   ' + $l[0]) $l[1] }
    Wait-AnyKey
}

# @loraxxi
# @loraxxi
# @loraxxi
function Set-WindowLayout {
    try {
        $raw = $Host.UI.RawUI
        $w = 94; $h = 46
        $max = $raw.MaxPhysicalWindowSize
        $w = [math]::Min($w, $max.Width); $h = [math]::Min($h, $max.Height)
        if ($raw.BufferSize.Width -lt $w) { $raw.BufferSize = New-Object System.Management.Automation.Host.Size($w, [math]::Max($raw.BufferSize.Height, $h)) }
        if ($raw.WindowSize.Width -lt $w -or $raw.WindowSize.Height -lt $h) { $raw.WindowSize = New-Object System.Management.Automation.Host.Size($w, $h) }
    } catch { }
    try { $Host.UI.RawUI.ForegroundColor = 'Gray'; $Host.UI.RawUI.BackgroundColor = 'Black' } catch { }
}

function Start-AntiMatter {
    $Host.UI.RawUI.WindowTitle = $Script:AppTitle
    Set-WindowLayout
    Import-Settings
    $sel = 0
    while ($true) {
        $S = $Script:S
        $lastDesc = if ($S.LastKeys.Count) {
            ('{0}   ·   {1} + random {2}-{3}' -f (($S.LastKeys | ForEach-Object { Get-KeyName $_ }) -join ' '), (Fs $S.LastBase), (Fs $S.ExtraMin), (Fs $S.ExtraMax))
        } else { 'No saved setup yet.' }
        $items = @(
            New-MenuItem '1' 'Set Keys'          ''
            New-MenuItem '2' 'Quick Start'       ('One key, starts right away, random {0}-{1} between presses.' -f (Fs $S.QuickMin), (Fs $S.QuickMax))
            New-MenuItem '3' 'Settings'          'Delays, key hold time, hotkeys, countdown, auto-stop, shuffle, beep.'
            New-MenuItem '4' 'Replay Last Setup' $lastDesc
            New-MenuItem '5' 'Help'              'How it works, hotkeys and tips.'
            New-MenuItem '0' 'Exit'              'Close AntiMatter.'
        )
        $r = Show-Menu 'MAIN MENU' $items $sel -NoEscape
        $sel = $r
        switch ($items[$r].K) {
            '1' { Invoke-SetKeys }
            '2' { Invoke-QuickStart }
            '3' { Show-Settings }
            '4' { Invoke-ReplayLast }
            '5' { Show-Help }
            '0' { Save-Settings; [Console]::Clear(); [Console]::CursorVisible = $true; WL '  AntiMatter closed. bye.' 'DarkGray'; return }
        }
    }
}

try {
    Start-AntiMatter
}
catch {
    try { [Console]::TreatControlCAsInput = $false } catch { }
    [Console]::CursorVisible = $true
    WL
    WL '  ── AntiMatter crashed ──' 'White'
    WL ('  ' + $_.Exception.Message) 'Gray'
    WL ('  line ' + $_.InvocationInfo.ScriptLineNumber + ': ' + $_.InvocationInfo.Line.Trim()) 'DarkGray'
    WL
    WL '  Press any key to close...' 'DarkGray'
    try { [void][Console]::ReadKey($true) } catch { }
    exit 1
}
