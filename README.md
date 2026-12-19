# OilgatePerf — Liquid Glass PC & AI Usage Overlay for Windows 11

![OilgatePerf TopBar Preview](docs/preview-topbar.png)

A lightweight, always-on-top **Rainmeter** desktop HUD for Windows 11 that shows real-time **PC performance**, **internet speed**, and **optional AI usage quotas** in one sleek, draggable Liquid Glass top bar — with zero admin services, zero telemetry, and 1-click install.

Built by Oilgate and released as a **free MIT open-source giveaway** for both humans and AI coding agents.

---

## What It Shows

- **PC Performance (`PC PERF`)**: Live circular rings for **CPU** (rolling average), **RAM %**, **NVIDIA GPU %** (`nvidia-smi`), **Disk Busy %**, and **C: Drive Free %**, with automatic green / amber / red health bands. Click the PC section to open the full diagnostic panel (`Full/Overlay.ini`).
- **Internet Speed (`SPEED`)**: Download, Upload, and Ping rings compared against your configurable ISP plan preset (`Standard 100/10` or `Gigabit 1000/40` out of the box — edit freely in `Variables.inc`). Click **SPD** to run a zero-dependency Cloudflare speed test silently in the background.
- **Optional AI Usage (`AI USAGE`)**: Pluggable quota & budget rings for **Gemini**, **OpenAI**, **Claude**, and **Grok** with hover drawers and click-to-toggle `%` / raw readouts. Ships with clean sample data (`config/ai-usage-sample.json`) so you — or your AI agent — can wire up any JSON feed in minutes, or hide/collapse any provider with one click.
- **Built-in Controls**:
  - **Theme**: Auto (tracks Windows Light/Dark mode live with zero refresh flicker), Light, or Night
  - **Pills**: Toggle sub-readout pills on/off
  - **BG Opacity**: 0%–100% Liquid Glass background stops
  - **Quick Action (`RES`)**: Opens Windows Resource Monitor by default (fully configurable in `Variables.inc`)
  - **Collapse to Pills**: Collapse any section (`AI`, `PC`, `NET`) independently into a compact pill

### Included Skins
| Skin | Path | Purpose |
|---|---|---|
| **TopBar** (default) | `Skins/OilgatePerf/TopBar/TopBar.ini` | Unified Liquid Glass bar (AI + PC + Speed + Controls) |
| **Full** | `Skins/OilgatePerf/Full/Overlay.ini` | Expanded diagnostic HUD with top CPU / RAM / I/O processes |
| **Mini** | `Skins/OilgatePerf/Mini/Mini.ini` | Compact PC-only performance bar |
| **PerfPill / AIUsage / AIUsagePill** | `Skins/OilgatePerf/*` | Modular standalone cards & collapsed pills |

---

## 1-Click Install

### Option A — Double-Click `.rmskin` (Easiest if you have Rainmeter)
1. Install [Rainmeter](https://www.rainmeter.net/) (4.5+ on Windows 10/11).
2. Download **`dist/OilgatePerf.rmskin`** (or grab it from the latest GitHub Release).
3. Double-click `OilgatePerf.rmskin` → click **Install**.
4. Drag the bar anywhere on your screen (position saves automatically).

### Option B — 1-Click PowerShell Installer (`install.ps1`)
Clone the repo and run `install.ps1` — it auto-detects Rainmeter (or installs it via `winget`), copies all skins, sets `ClickThrough=0` and `Draggable=1` cleanly, and launches the TopBar:

```powershell
git clone https://github.com/oilgaterealty/oilgate-perf-overlay.git
cd oilgate-perf-overlay
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

---

## Customization

- **ISP Plans & Quick Action**: Edit `Skins/OilgatePerf/@Resources/Variables.inc` to set your own download/upload plan targets (`PlanPreset1Down`, `PlanPreset1Up`, etc.) or point `CustomActionProgram` at any tool you like.
- **Thresholds & Colors**: Edit `Skins/OilgatePerf/@Resources/Common.inc`.
- **Wire Up Your Own AI Usage Feed**:
  1. Copy `config/ai-usage-sample.json` to `Skins/OilgatePerf/@Resources/state/ai-usage.json` (or `config/ai-usage.json`).
  2. Have your own script or AI agent update that JSON file on a schedule.
  3. Run `python scripts/update-ai-usage.py` (or click the **Refresh** button on the bar) to regenerate `@Resources/AIUsageData.inc`.
- **Rebuild Assets & Skins**:
  - `scripts/Build-TopBar.py` — regenerates `TopBar.ini`
  - `scripts/Build-Logos.py` — renders crisp 4x supersampled PNG icons & Liquid Glass orb lenses from `svg-official/`
  - `scripts/build-rmskin.ps1` — packages a fresh `dist/OilgatePerf.rmskin`

---

## For AI Coding Agents

Giving this repo to **Claude, Gemini, Codex, Cursor, or another AI coding agent**? Point it at **[`AGENTS.md`](AGENTS.md)** — it contains the full file map, JSON feed schema, safe testing checklist, and battle-tested Windows 11 + Rainmeter gotchas so your agent can install, customize, and wire up new metrics without breaking your desktop.

---

## License — Free Giveaway (MIT)

Released under the **[MIT License](LICENSE)**. This is a free giveaway — fork it, remix it, strip out what you don't need, build your own widgets on top of it, or hand it to your AI agent. Do whatever you want with it.
