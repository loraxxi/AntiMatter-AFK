# AntiMatter

**ANTIMATTER // BY @LORAXXI** — a Windows console keyboard presser with a monochrome animated ASCII banner.

AntiMatter is a small PowerShell application with embedded C# for Windows keyboard input. The interface stays in the Windows console; it is not a web app and does not require a package installation.
<img width="733" height="321" alt="image" src="https://github.com/user-attachments/assets/1fe092d6-c733-4e4d-9d88-f706b27beac8" />

## Run it

1. Keep `AntiMatter.bat` and `AntiMatter.ps1` together in the same folder.
2. Double-click `AntiMatter.bat`.
3. Choose **Set Keys** or **Quick Start** from the menu.
4. During the countdown, switch focus to the application that should receive the key presses.

Requires Windows 10/11, Windows PowerShell, and a console that supports normal Windows console input. If the target game is running as administrator, AntiMatter may also need to be started elevated: right-click `AntiMatter.bat` and choose **Run as administrator**. Only use the automation where permitted by the target application and its rules.

## What it does

### Set Keys

Choose how many keys to use, enter a base delay in seconds, then physically press each key when prompted. The selected keys are pressed in repeated rounds. The gap before each press is the base delay plus a random amount between the configured extra-delay minimum and maximum (3–10 seconds by default). When shuffle is enabled, the key order is randomized each round. The engine avoids repeating the last key of one round as the first key of the next round when possible.

### Quick Start

Choose one key. AntiMatter begins after the countdown and presses that key at random intervals between 8 and 18 seconds by default.

### Stop and pause

- **F8** stops the run; **F7** pauses/resumes it. On many 60% keyboards these are **Fn+8** and **Fn+7**.
- The stop and pause keys can be changed in Settings. Those hotkeys are checked globally, so they work while another window is in front.
- **Esc** or **Ctrl+C** also stops when the AntiMatter console itself is focused.
- A countdown gives you time to switch to the target window. Input is sent to the currently focused application; AntiMatter does not select a target window for you.

## Menu controls

- Press the number or letter printed next to an option to select it directly.
- **W/S** moves the selection; **Enter/Space** selects it.
- **Esc/Backspace** goes back.

## Settings

Settings are saved beside the script in `antimatter.settings.json`. The file is generated automatically; it is intentionally excluded from the release archive/repository by `.gitignore`. Delete it to restore defaults.

Defaults include:

| Setting | Default | Purpose |
| --- | ---: | --- |
| Quick Start delay | 8–18 s | Random interval for Quick Start |
| Set Keys extra delay | 3–10 s | Random amount added to the chosen base delay |
| Key hold | 40–110 ms | Random duration for each simulated key press |
| Countdown | 5 s | Time to switch to the target window |
| Auto-stop | Off | Optional run limit in minutes; zero means no time limit |
| Shuffle | On | Shuffle selected keys each round |
| Beep | Off | Beep on a key press |
| Animated logo | On | Toggle the moving ASCII banner |
| Stop / pause | F8 / F7 | Global run-control hotkeys |

The Settings menu can change timing ranges and key behavior, assign different stop/pause hotkeys, or reset settings. The last Set Keys selection and base delay are retained for **Replay Last Setup**.

## How the code is organized

The main implementation is `AntiMatter.ps1`. It uses PowerShell for the menus, configuration, prompts, timing loop, and console drawing. At startup, PowerShell compiles the embedded C# source with `Add-Type`; this avoids a separate native helper executable.

### Embedded C# input layer: `AMNative`

`AMNative` calls Windows APIs through P/Invoke:

- `SendInput` sends key-down and key-up events, which are paired to form a press.
- `MapVirtualKey` maps virtual-key codes to scan codes. Scan codes are used where available for compatibility with applications that read physical-style keyboard input; a small set of special keys is sent by virtual-key code.
- `GetAsyncKeyState` polls physical keys. The script uses this for global stop/pause checks and for capturing a user's chosen keys/hotkeys.
- Foreground-window title access supports the run display.
- Console-mode APIs try to enable ANSI/VT colors for the animated banner. If that is unavailable, the script falls back to ordinary console colors.

The input layer simulates keyboard events; it does not read or transmit typed text, access the network, or interact with a service. Windows or a target application may still block synthetic input, especially across administrator privilege levels.

### Animated art: `AMArt`

`AMArt` takes the per-letter block-character glyphs for **ANTIMATTER**, lays them out in a fixed-width canvas, and builds frames from elapsed time. Each letter bobs vertically on a sine wave; a second wave controls the underline, and the block shading shifts between gray and white. `VT()` produces ANSI-colored rows. `Plain()` provides a non-VT representation for the fallback renderer. PowerShell's `Draw-Logo` places those rows in the console during menu idle time and the run/countdown loop.

### PowerShell UI and run flow

- `Get-DefaultSettings`, `Import-Settings`, and `Save-Settings` define defaults and persist user preferences as JSON.
- `Show-Menu`, `Read-Number`, and `Read-KeyCapture` implement the keyboard-only menus and prompts.
- `Invoke-SetKeys`, `Invoke-QuickStart`, and `Invoke-ReplayLast` collect or reuse a setup.
- `Start-Run` owns the countdown, run timer, key ordering, delays, simulated presses, live status display, pause/stop handling, optional beep, and final summary.
- `Show-Settings` and `Show-Help` provide the settings editor and in-app guide.
- `Start-AntiMatter` initializes the console and settings, then dispatches the main menu choices.

The `.bat` launcher sets the console title and UTF-8 code page, then starts the PowerShell script with `-NoProfile` and `-ExecutionPolicy Bypass`. That execution-policy flag applies to that launch command; follow your organization's security rules and review the script before running software from an untrusted source.

## Repository files

- `AntiMatter.ps1` — console UI, settings, run engine, and embedded C# helper.
- `AntiMatter.bat` — Windows launcher.
- `README.md` — usage and implementation notes.
- `LICENSE` — MIT License.
- `.gitignore` — excludes the local JSON settings file and temporary files.

## License

AntiMatter is released under the MIT License. See [LICENSE](LICENSE).


Need Help ? 
Massage Me On Telegram @loraxxi
