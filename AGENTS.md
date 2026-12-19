# AGENTS.md — AI Coding Agent Playbook for OilgatePerf

This file gives AI coding agents (Claude, Gemini, Codex, Cursor, Windsurf, etc.) everything needed to safely install, customize, extend, and test **OilgatePerf** on a Windows 10/11 PC.

---

## 1. Architecture & File Map

```text
oilgate-perf-overlay/
├── install.ps1                                 # 1-click installer (detects/installs Rainmeter, copies skins, sets ClickThrough=0 & Draggable=1)
├── config/
│   └── ai-usage-sample.json                    # Canonical JSON schema for the optional AI Usage section
├── dist/
│   └── OilgatePerf.rmskin                      # Prebuilt double-click Rainmeter skin package
├── scripts/
│   ├── Build-TopBar.py                         # Generates Skins/OilgatePerf/TopBar/TopBar.ini (UTF-16 LE)
│   ├── Build-Logos.py                          # Renders 4x supersampled PNG icons + Liquid Glass orbs from svg-official/
│   ├── Build-Skin.ps1                          # Generates Skins/OilgatePerf/Full/Overlay.ini
│   ├── update-ai-usage.py                      # Converts JSON feed -> @Resources/AIUsageData.inc
│   ├── run-speedtest.ps1                       # Zero-dependency Cloudflare speed test -> @Resources/state/speedtest.log
│   └── build-rmskin.ps1                        # Rebuilds dist/OilgatePerf.rmskin
└── Skins/OilgatePerf/
    ├── @Resources/
    │   ├── Variables.inc                       # User-configurable ISP plans, CustomAction, Python/PowerShell paths
    │   ├── TopBarConfig.inc                    # Persisted bar state (ThemeMode, SpeedPlan, Collapse*, ShowPills, BgOpacityPct, LabelMode)
    │   ├── Common.inc                          # Shared warning thresholds, fonts, and palette tokens
    │   ├── AIUsageData.inc                     # Generated variables consumed by TopBar.ini & AIUsage.ini
    │   ├── TopBarLayout.lua                    # Dynamic layout, collapse reflow, theme engine, hover drawers, menus, speedtest parser
    │   ├── scripts/                            # Bundled copies of update-ai-usage.py, run-speedtest.ps1, ai-usage-sample.json
    │   ├── state/                              # Runtime state (speedtest.log, topbar-state.json, optional ai-usage.json)
    │   ├── icons/, logos/, svg-official/       # Visual assets
    ├── TopBar/TopBar.ini                       # Primary unified Liquid Glass bar
    ├── Full/Overlay.ini                        # Expanded PC diagnostic panel
    ├── Mini/Mini.ini                           # Compact PC-only bar
    ├── PerfPill/PerfPill.ini                   # Collapsed PC pill
    ├── AIUsage/AIUsage.ini                     # Standalone AI Usage card
    └── AIUsagePill/AIUsagePill.ini             # Collapsed AI Usage pill
```

### Key Rainmeter Path Rules
- Always use Rainmeter's `#@#` variable for `@Resources\` paths inside `.ini` files (never hardcode `C:\Users\<name>\...`).
- Inside Lua (`TopBarLayout.lua`), resolve resource files via `SKIN:GetVariable('@') .. 'state\\speedtest.log'`.
- `TopBar.ini` includes files in this order:
  1. `@Include=#@#Common.inc`
  2. `@Include2=#@#AIUsageData.inc`
  3. `@Include3=#@#TopBarConfig.inc`
  4. `@Include4=#@#Variables.inc`

---

## 2. Optional AI Usage JSON Feed Schema

To wire a user's live AI usage (or any custom quota/budget metrics) into the TopBar:
1. Write a JSON file matching `config/ai-usage-sample.json` to `<SkinsDir>\OilgatePerf\@Resources\state\ai-usage.json`.
2. Run `pythonw.exe "<SkinsDir>\OilgatePerf\@Resources\scripts\update-ai-usage.py"` to regenerate `AIUsageData.inc`.
3. Refresh the skin (`Rainmeter.exe !Refresh "OilgatePerf\TopBar"`).

Minimal provider object fields:
```json
{
  "updated_label": "14:30",
  "updated_epoch": 1766000000,
  "providers": {
    "openai": {
      "weekly_pct_left": 64,
      "state": "LIVE",
      "has_5h": true,
      "five_hour_pct_left": 82,
      "api_raw": "$18.50",
      "api_pct": 62,
      "reset_short": "4d",
      "reset_label": "resets Wed 09:00",
      "tip": "Weekly 64% left | 5-hour 82% left | API $18.50 remaining"
    }
  }
}
```
Never write API keys, cookies, or tokens into `ai-usage.json` or `AIUsageData.inc` — only percentages, dollar balances, reset labels, and tooltip text.

---

## 3. Battle-Tested Windows 11 + Rainmeter Lessons (Read Before Editing!)

1. **STOP `Rainmeter.exe` BEFORE editing `Rainmeter.ini`.**
   Rainmeter caches `Rainmeter.ini` in memory and flushes it back to disk on exit. If you edit `Rainmeter.ini` while Rainmeter is running and then restart it, your changes will be silently overwritten.
   - Always run `Stop-Process -Name Rainmeter -Force; Start-Sleep -Milliseconds 1200` -> edit `Rainmeter.ini` -> `Start-Process Rainmeter.exe`.
2. **Keep `ClickThrough=0` and `Draggable=1` on `[OilgatePerf\TopBar]`.**
   Setting `ClickThrough=1` adds the Win32 `WS_EX_TRANSPARENT` (`0x20`) extended window style, which makes mouse clicks pass straight through the overlay so the user can no longer drag or click it.
   - After restarting Rainmeter, verify live via Win32 `GetWindowLongPtr(hWnd, -20)` on the `RainmeterMeterWindow` whose title contains `TopBar.ini`: confirm `(exStyle & 0x20) == 0` (`WS_EX_TRANSPARENT = False`).
3. **Never flash PowerShell or Python console windows.**
   - In Rainmeter `RunCommand` measures, always set `State=Hide`.
   - Use `pythonw.exe` (not `python.exe`) for Python feed scripts, and `powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ...` for PowerShell scripts.
   - If registering a Windows Scheduled Task to poll metrics in the background, use a hidden launcher (`wscript.exe` / `pythonw.exe` / `conhost --headless`) rather than a raw interactive `powershell.exe` task.
4. **Preventing Windows 11 browser stutter with always-on-top overlays.**
   On some Windows 11 laptops (especially Intel iGPU + NVIDIA dGPU hybrids), transparent topmost overlays can trigger Chromium compositor stutter when **Windows Auto Color Management (ACM)** or **DWM Multi-Plane Overlay (MPO)** is active:
   - Disable **Automatically manage color for apps** in Windows Display Settings (or via Win32 `DisplayConfigSetDeviceInfo`).
   - If stutter persists, an Administrator can disable DWM MPO by setting DWORD `HKLM:\SOFTWARE\Microsoft\Windows\Dwm\OverlayTestMode = 5` (takes effect after sign-out/reboot).

---

## 4. Safe Agent Workflow (Install, Customize, Test)

1. **Install cleanly:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```
2. **Customize:**
   - For ISP targets or the quick-action button: edit `@Resources\Variables.inc`.
   - For thresholds/colors: edit `@Resources\Common.inc`.
   - For layout or new meters: edit `scripts/Build-TopBar.py` and `@Resources/TopBarLayout.lua`, then regenerate `TopBar.ini`.
3. **Rebuild `.rmskin` after changes:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\build-rmskin.ps1
   ```
4. **Verify live on Windows:**
   - Confirm `Get-Process Rainmeter` is running.
   - Confirm `Rainmeter.log` has zero `ERRO` entries.
   - Confirm `TopBar.ini` window is visible (`IsWindowVisible = True`) and draggable (`WS_EX_TRANSPARENT = False`).
