; OilgatePerf user configuration ? safe to edit by hand or via an AI agent.
[Variables]
; ISP speed plan presets (used to color-code Download / Upload rings in TopBar)
PlanPreset1Key=Standard
PlanPreset1Down=100
PlanPreset1Up=10
PlanPreset1Label=Standard 100/10

PlanPreset2Key=Gigabit
PlanPreset2Down=1000
PlanPreset2Up=40
PlanPreset2Label=Gigabit 1000/40

; Optional custom quick-action button (defaults to Windows Resource Monitor)
CustomActionProgram=perfmon.exe
CustomActionParameter=/res
CustomActionLabel=RES

; Pluggable AI Usage feed updater (reads config\ai-usage.json or ai-usage-sample.json)
PythonExe=pythonw.exe
AIUsageScript=#@#scripts\update-ai-usage.py

; Portable zero-dependency speed test script (Cloudflare speed endpoints)
PowerShellExe=powershell.exe
SpeedtestScript=#@#scripts\run-speedtest.ps1
