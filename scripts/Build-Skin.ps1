# Regenerates the Oilgate performance overlay skin files (UTF-16 LE, as Rainmeter expects for Unicode text).
# The generated .ini files are plain Rainmeter config and can also be edited directly.
$skins = Join-Path (Split-Path -Parent $PSScriptRoot) 'Rainmeter\Skins\OilgatePerf'

$head = @'
[Rainmeter]
Update=1000
AccurateText=1
DynamicWindowSize=1
BackgroundMode=2
SolidColor=#ColBG#
ContextTitle=Switch to mini bar
ContextAction=[!ActivateConfig "OilgatePerf\Mini" "Mini.ini"][!DeactivateConfig "OilgatePerf\Full"]
ContextTitle2=Task Manager
ContextAction2=["taskmgr.exe"]
ContextTitle3=Resource Monitor
ContextAction3=["resmon.exe"]
ContextTitle4=Edit thresholds
ContextAction4=["#@#Common.inc"]

[Metadata]
Name=Oilgate Performance Overlay
Author=Oilgate
Information=Always-on-top diagnostic panel for Windows 11. Built-in Rainmeter measures, UsageMonitor, Windows thermal zones and nvidia-smi.
Version=1.0
License=Internal

[Variables]
@Include=#@#Common.inc
FCPU=0
FRAM=0
FDSK=0
FSTO=0
FGPU=0
FTMP=0
WCPU=
WRAM=
WDSK=
WSTO=
WGPU=
WTMP=
WOK=

; ================= MEASURES =================

[mUp]
Measure=Uptime
Format=%4!i!d %3!i!h %2!i!m

[mCPU]
Measure=CPU

[mCPUAvg]
Measure=Calc
Formula=mCPU
AverageSize=15
IfCondition=mCPUAvg >= #CpuCrit#
IfTrueAction=[!SetOption CpuVal FontColor "#ColCrit#"][!SetOption CpuBar BarColor "#ColCrit#"][!SetVariable FCPU 1][!SetVariable WCPU "▲ CPU sustained high · top now: [*mTC1*]@@"]
IfCondition2=(mCPUAvg >= #CpuWarn#) && (mCPUAvg < #CpuCrit#)
IfTrueAction2=[!SetOption CpuVal FontColor "#ColWarn#"][!SetOption CpuBar BarColor "#ColWarn#"][!SetVariable FCPU 0][!SetVariable WCPU ""]
IfCondition3=mCPUAvg < #CpuWarn#
IfTrueAction3=[!SetOption CpuVal FontColor "#ColText#"][!SetOption CpuBar BarColor "#ColAccent#"][!SetVariable FCPU 0][!SetVariable WCPU ""]

[mPerf]
Measure=Plugin
Plugin=UsageMonitor
Category=Processor Information
Counter=% Processor Performance
Name=_Total

[mClock]
Measure=Calc
Formula=mPerf * 2611 / 100000

[mCpuTempK]
Measure=Plugin
Plugin=UsageMonitor
Category=Thermal Zone Information
Counter=Temperature
Name=\_TZ.CPUZ

[mCpuTemp]
Measure=Calc
Formula=(mCpuTempK > 0) ? (mCpuTempK - 273.15) : 0

[mCpuTempAvg]
Measure=Calc
Formula=mCpuTemp
AverageSize=10
IfCondition=mCpuTempAvg >= #CpuTempCrit#
IfTrueAction=[!SetOption CpuTempVal FontColor "#ColCrit#"]
IfCondition2=(mCpuTempAvg >= #CpuTempWarn#) && (mCpuTempAvg < #CpuTempCrit#)
IfTrueAction2=[!SetOption CpuTempVal FontColor "#ColWarn#"]
IfCondition3=mCpuTempAvg < #CpuTempWarn#
IfTrueAction3=[!SetOption CpuTempVal FontColor "#ColOK#"]

[mRamUsed]
Measure=PhysicalMemory

[mRamTotal]
Measure=PhysicalMemory
Total=1

[mRamAvail]
Measure=PhysicalMemory
InvertMeasure=1

[mCommit]
Measure=SwapMemory

[mCommitTotal]
Measure=SwapMemory
Total=1

[mCommitPct]
Measure=Calc
Formula=mCommit / mCommitTotal * 100

[mRamPct]
Measure=Calc
Formula=mRamUsed / mRamTotal * 100

[mRamAvg]
Measure=Calc
Formula=mRamPct
AverageSize=5
IfCondition=(mRamAvg >= #RamCrit#) || (mCommitPct >= #CommitCrit#)
IfTrueAction=[!SetOption RamVal FontColor "#ColCrit#"][!SetOption RamBar BarColor "#ColCrit#"][!SetVariable FRAM 1][!SetVariable WRAM "▲ Memory pressure · top now: [*mTR1*]@@"]
IfCondition2=(mRamAvg >= #RamWarn#) && (mRamAvg < #RamCrit#) && (mCommitPct < #CommitCrit#)
IfTrueAction2=[!SetOption RamVal FontColor "#ColWarn#"][!SetOption RamBar BarColor "#ColWarn#"][!SetVariable FRAM 0][!SetVariable WRAM ""]
IfCondition3=(mRamAvg < #RamWarn#) && (mCommitPct < #CommitCrit#)
IfTrueAction3=[!SetOption RamVal FontColor "#ColText#"][!SetOption RamBar BarColor "#ColAccent#"][!SetVariable FRAM 0][!SetVariable WRAM ""]

; --- NVIDIA RTX A2000 via nvidia-smi (ships with the driver; no admin). Polled every 5 s. ---
[mNvTimer]
Measure=Calc
Formula=1
UpdateDivider=5
OnUpdateAction=[!CommandMeasure mNv "Run"]

[mNv]
Measure=Plugin
Plugin=RunCommand
Program=nvidia-smi.exe
Parameter=--query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu --format=csv,noheader,nounits
State=Hide
OutputType=ANSI
Timeout=4000
RegExpSubstitute=1
Substitute="\s+":""

[mGpuUtil]
Measure=String
String=[mNv]
DynamicVariables=1
RegExpSubstitute=1
Substitute="^(\d+),(\d+),(\d+),(\d+).*$":"\1","^\D.*$":"0","^$":"0"

[mVramUsed]
Measure=String
String=[mNv]
DynamicVariables=1
RegExpSubstitute=1
Substitute="^(\d+),(\d+),(\d+),(\d+).*$":"\2","^\D.*$":"0","^$":"0"

[mVramTotal]
Measure=String
String=[mNv]
DynamicVariables=1
RegExpSubstitute=1
Substitute="^(\d+),(\d+),(\d+),(\d+).*$":"\3","^\D.*$":"4096","^$":"4096"

[mGpuTempRaw]
Measure=String
String=[mNv]
DynamicVariables=1
RegExpSubstitute=1
Substitute="^(\d+),(\d+),(\d+),(\d+).*$":"\4","^\D.*$":"0","^$":"0"

[mGpuNow]
Measure=Calc
Formula=[mGpuUtil]
DynamicVariables=1
MinValue=0
MaxValue=100

[mVramPct]
Measure=Calc
Formula=[mVramUsed] / [mVramTotal] * 100
DynamicVariables=1

[mVramUsedN]
Measure=Calc
Formula=[mVramUsed]
DynamicVariables=1

[mVramTotalN]
Measure=Calc
Formula=[mVramTotal]
DynamicVariables=1

[mGpuTemp]
Measure=Calc
Formula=[mGpuTempRaw]
DynamicVariables=1

[mGpuAvg]
Measure=Calc
Formula=mGpuNow
AverageSize=15
IfCondition=mGpuAvg >= #GpuCrit#
IfTrueAction=[!SetOption GpuVal FontColor "#ColCrit#"][!SetOption GpuBar BarColor "#ColCrit#"][!SetVariable FGPU 1][!SetVariable WGPU "▲ GPU load high · top now: [*mTopGpu*]@@"]
IfCondition2=((mGpuAvg >= #GpuWarn#) && (mGpuAvg < #GpuCrit#)) || ((mVramPct >= #VramWarn#) && (mGpuAvg < #GpuCrit#))
IfTrueAction2=[!SetOption GpuVal FontColor "#ColWarn#"][!SetOption GpuBar BarColor "#ColWarn#"][!SetVariable FGPU 0][!SetVariable WGPU ""]
IfCondition3=(mGpuAvg < #GpuWarn#) && (mVramPct < #VramWarn#)
IfTrueAction3=[!SetOption GpuVal FontColor "#ColText#"][!SetOption GpuBar BarColor "#ColAccent#"][!SetVariable FGPU 0][!SetVariable WGPU ""]

[mGpuTempAvg]
Measure=Calc
Formula=mGpuTemp
AverageSize=10
IfCondition=mGpuTempAvg >= #GpuTempCrit#
IfTrueAction=[!SetOption GpuTempVal FontColor "#ColCrit#"]
IfCondition2=(mGpuTempAvg >= #GpuTempWarn#) && (mGpuTempAvg < #GpuTempCrit#)
IfTrueAction2=[!SetOption GpuTempVal FontColor "#ColWarn#"]
IfCondition3=mGpuTempAvg < #GpuTempWarn#
IfTrueAction3=[!SetOption GpuTempVal FontColor "#ColOK#"]

[mTempFlag]
Measure=Calc
Formula=((mCpuTempAvg >= #CpuTempCrit#) || (mGpuTempAvg >= #GpuTempCrit#)) ? 1 : 0
IfCondition=mTempFlag = 1
IfTrueAction=[!SetVariable FTMP 1][!SetVariable WTMP "▲ Running hot@@"]
IfCondition2=mTempFlag = 0
IfTrueAction2=[!SetVariable FTMP 0][!SetVariable WTMP ""]

; Top GPU-engine user across both adapters (Windows GPU Engine counters)
[mTopGpu]
Measure=Plugin
Plugin=UsageMonitor
Alias=GPU
Index=1
UpdateDivider=3

; --- Storage ---
[mDiskFree]
Measure=FreeDiskSpace
Drive=C:
UpdateDivider=30

[mDiskTotal]
Measure=FreeDiskSpace
Drive=C:
Total=1
UpdateDivider=30

[mDiskUsed]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
UpdateDivider=30

[mFreePct]
Measure=Calc
Formula=mDiskFree / mDiskTotal * 100
IfCondition=mFreePct < #FreeCrit#
IfTrueAction=[!SetOption StoVal FontColor "#ColCrit#"][!SetOption StoBar BarColor "#ColCrit#"][!SetVariable FSTO 1][!SetVariable WSTO "▲ C: nearly full@@"]
IfCondition2=(mFreePct >= #FreeCrit#) && (mFreePct < #FreeWarn#)
IfTrueAction2=[!SetOption StoVal FontColor "#ColWarn#"][!SetOption StoBar BarColor "#ColWarn#"][!SetVariable FSTO 0][!SetVariable WSTO ""]
IfCondition3=mFreePct >= #FreeWarn#
IfTrueAction3=[!SetOption StoVal FontColor "#ColText#"][!SetOption StoBar BarColor "#ColAccent#"][!SetVariable FSTO 0][!SetVariable WSTO ""]

[mDiskIdle]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Name=0 C:

[mDiskBusy]
Measure=Calc
Formula=Clamp(100 - mDiskIdle, 0, 100)

[mDiskBusyAvg]
Measure=Calc
Formula=mDiskBusy
AverageSize=10
IfCondition=mDiskBusyAvg >= #DiskCrit#
IfTrueAction=[!SetOption DiskVal FontColor "#ColCrit#"][!SetVariable FDSK 1][!SetVariable WDSK "▲ Disk busy · top I/O now: [*mTI1*]@@"]
IfCondition2=(mDiskBusyAvg >= #DiskWarn#) && (mDiskBusyAvg < #DiskCrit#)
IfTrueAction2=[!SetOption DiskVal FontColor "#ColWarn#"][!SetVariable FDSK 0][!SetVariable WDSK ""]
IfCondition3=mDiskBusyAvg < #DiskWarn#
IfTrueAction3=[!SetOption DiskVal FontColor "#ColDim#"][!SetVariable FDSK 0][!SetVariable WDSK ""]

[mDiskR]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=Disk Read Bytes/sec
Name=0 C:

[mDiskW]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=Disk Write Bytes/sec
Name=0 C:

; --- Network (adapter carrying the default route) ---
[mNetIn]
Measure=NetIn
Interface=Best

[mNetOut]
Measure=NetOut
Interface=Best

[mAlerts]
Measure=Calc
Formula=#FCPU# + #FRAM# + #FDSK# + #FSTO# + #FGPU# + #FTMP#
DynamicVariables=1
IfCondition=mAlerts = 0
IfTrueAction=[!SetVariable WOK "● No sustained pressure"][!SetOption Status FontColor "#ColOK#"]
IfCondition2=mAlerts > 0
IfTrueAction2=[!SetVariable WOK ""][!SetOption Status FontColor "#ColCrit#"]

'@

$m = New-Object Text.StringBuilder
[void]$m.Append($head)
1..16 | % { [void]$m.Append("[mC$_]`r`nMeasure=CPU`r`nProcessor=$_`r`n`r`n") }
1..5  | % { [void]$m.Append("[mTC$_]`r`nMeasure=Plugin`r`nPlugin=UsageMonitor`r`nAlias=CPU`r`nIndex=$_`r`nUpdateDivider=2`r`n`r`n") }
1..5  | % { [void]$m.Append("[mTR$_]`r`nMeasure=Plugin`r`nPlugin=UsageMonitor`r`nAlias=RAM`r`nIndex=$_`r`nUpdateDivider=3`r`n`r`n") }
1..3  | % { [void]$m.Append("[mTI$_]`r`nMeasure=Plugin`r`nPlugin=UsageMonitor`r`nAlias=IO`r`nIndex=$_`r`nUpdateDivider=2`r`n`r`n") }

$meters = @'
[mStatus]
Measure=String
String=#WCPU##WRAM##WDSK##WSTO##WGPU##WTMP##WOK#
DynamicVariables=1
RegExpSubstitute=1
Substitute="@@$":"","@@":"#CRLF#"

; ================= METERS =================

[Accent]
Meter=Image
X=0
Y=0
W=#W#
H=2
SolidColor=#ColAccent#

[Title]
Meter=String
MeterStyle=sText
X=10
Y=9
FontWeight=700
Text=OILGATE · OILGATE PERF
LeftMouseUpAction=[!ActivateConfig "OilgatePerf\Mini" "Mini.ini"][!Move "#CURRENTCONFIGX#" "#CURRENTCONFIGY#" "OilgatePerf\Mini"][!DeactivateConfig "OilgatePerf\Full"]
DynamicVariables=1
ToolTipText=Click: collapse to mini bar#CRLF#Drag: move#CRLF#Right-click: menu

[Up]
Meter=String
MeterStyle=sDim | sRight
MeasureName=mUp
X=290
Y=1r
Text=up %1

[Status]
Meter=String
MeterStyle=sText
X=10
Y=5R
W=280
ClipString=2
FontColor=#ColOK#
MeasureName=mStatus
Text=%1

; ---- CPU ----
[CpuLbl]
Meter=String
MeterStyle=sLabel
X=10
Y=9R
Text=CPU

[CpuVal]
Meter=String
MeterStyle=sText | sRight
X=290
Y=-1r
Text=[mCPU:0]%  ·  [mClock:2] GHz
DynamicVariables=1

[CpuBar]
Meter=Bar
MeterStyle=sBar
MeasureName=mCPU

[C1]
Meter=Bar
MeterStyle=sCore
MeasureName=mC1
X=10
Y=5R

'@
[void]$m.Append($meters)
2..16 | % { [void]$m.Append("[C$_]`r`nMeter=Bar`r`nMeterStyle=sCore`r`nMeasureName=mC$_`r`n`r`n") }

$meters2 = @'
; ---- MEMORY ----
[RamLbl]
Meter=String
MeterStyle=sLabel
X=10
Y=9R
Text=Memory

[RamVal]
Meter=String
MeterStyle=sText | sRight
X=290
Y=-1r
Text=[mRamUsed:/1073741824,1] / [mRamTotal:/1073741824,1] GB  ·  [mRamPct:0]%
DynamicVariables=1

[RamBar]
Meter=Bar
MeterStyle=sBar
MeasureName=mRamUsed

[RamSub]
Meter=String
MeterStyle=sDim
X=10
Y=3R
Text=available [mRamAvail:/1073741824,1] GB  ·  commit [mCommitPct:0]%
DynamicVariables=1

; ---- GPU ----
[GpuLbl]
Meter=String
MeterStyle=sLabel
X=10
Y=9R
Text=GPU · RTX A2000

[GpuVal]
Meter=String
MeterStyle=sText | sRight
X=290
Y=-1r
Text=[mGpuNow:0]%  ·  VRAM [mVramUsedN:/1024,1] / [mVramTotalN:/1024,1] GB
DynamicVariables=1

[GpuBar]
Meter=Bar
MeterStyle=sBar
MeasureName=mGpuNow

[GpuSub]
Meter=String
MeterStyle=sDim
MeasureName=mTopGpu
X=10
Y=3R
W=280
ClipString=1
Text=top GPU process: %1

; ---- TEMPERATURE ----
[TmpLbl]
Meter=String
MeterStyle=sLabel
X=10
Y=9R
Text=Temp

[GpuTempVal]
Meter=String
MeterStyle=sText | sRight
X=290
Y=-1r
FontColor=#ColOK#
Text=GPU [mGpuTemp:0]°C
DynamicVariables=1

[CpuTempVal]
Meter=String
MeterStyle=sText | sRight
X=215
Y=0r
FontColor=#ColOK#
Text=CPU [mCpuTemp:0]°C
DynamicVariables=1

; ---- STORAGE ----
[StoLbl]
Meter=String
MeterStyle=sLabel
X=10
Y=9R
Text=Disk C:

[StoVal]
Meter=String
MeterStyle=sText | sRight
X=290
Y=-1r
Text=[mDiskFree:/1073741824,1] GB free of [mDiskTotal:/1073741824,0]  ·  [mFreePct:1]%
DynamicVariables=1

[StoBar]
Meter=Bar
MeterStyle=sBar
MeasureName=mDiskUsed

[DiskVal]
Meter=String
MeterStyle=sDim
X=10
Y=3R
Text=busy [mDiskBusy:0]%  ·  read [mDiskR:/1048576,1]  ·  write [mDiskW:/1048576,1] MB/s
DynamicVariables=1

; ---- NETWORK ----
[NetLbl]
Meter=String
MeterStyle=sLabel
X=10
Y=9R
Text=Network

[NetVal]
Meter=String
MeterStyle=sText | sRight
MeasureName=mNetIn
MeasureName2=mNetOut
AutoScale=1
NumOfDecimals=1
X=290
Y=-1r
Text=↓ %1B/s    ↑ %2B/s

'@
[void]$m.Append($meters2)

function Rows($title, $prefix, $count, $fmt) {
  $s = "[${prefix}Lbl]`r`nMeter=String`r`nMeterStyle=sLabel`r`nX=10`r`nY=9R`r`nText=$title`r`n`r`n"
  1..$count | % {
    $s += "[${prefix}${_}n]`r`nMeter=String`r`nMeterStyle=sProcName`r`nMeasureName=m${prefix}$_`r`nText=%1`r`n`r`n"
    $s += "[${prefix}${_}v]`r`nMeter=String`r`nMeterStyle=sProcVal`r`nText=" + ($fmt -f "m${prefix}$_") + "`r`nDynamicVariables=1`r`n`r`n"
  }
  $s
}
[void]$m.Append((Rows 'Top CPU' 'TC' 5 '[{0}:1]%'))
[void]$m.Append((Rows 'Top memory' 'TR' 5 '[{0}:/1048576,0] MB'))
[void]$m.Append((Rows 'Top I/O · file + network + device' 'TI' 3 '[{0}:/1048576,2] MB/s'))
[void]$m.Append("[Pad]`r`nMeter=Image`r`nX=0`r`nY=0R`r`nW=#W#`r`nH=9`r`nSolidColor=0,0,0,0`r`n")

[IO.File]::WriteAllText((Join-Path $skins 'Full\Overlay.ini'), $m.ToString(), [Text.Encoding]::Unicode)

$mini = @'
[Rainmeter]
Update=1000
AccurateText=1
BackgroundMode=2
SolidColor=#ColBG#
ContextTitle=Expand to full panel
ContextAction=[!ActivateConfig "OilgatePerf\Full" "Overlay.ini"][!DeactivateConfig "OilgatePerf\Mini"]
ContextTitle2=Task Manager
ContextAction2=["taskmgr.exe"]

[Metadata]
Name=Oilgate Performance Overlay (mini bar)
Author=Oilgate
Information=Collapsed one-line version. Click to expand.
Version=1.0
License=Internal

[Variables]
@Include=#@#Common.inc

[mCPU]
Measure=CPU
AverageSize=5
IfCondition=mCPU >= #CpuCrit#
IfTrueAction=[!SetOption Cpu FontColor "#ColCrit#"]
IfCondition2=(mCPU >= #CpuWarn#) && (mCPU < #CpuCrit#)
IfTrueAction2=[!SetOption Cpu FontColor "#ColWarn#"]
IfCondition3=mCPU < #CpuWarn#
IfTrueAction3=[!SetOption Cpu FontColor "#ColText#"]

[mRamUsed]
Measure=PhysicalMemory

[mRamTotal]
Measure=PhysicalMemory
Total=1

[mRamPct]
Measure=Calc
Formula=mRamUsed / mRamTotal * 100
IfCondition=mRamPct >= #RamCrit#
IfTrueAction=[!SetOption Ram FontColor "#ColCrit#"]
IfCondition2=(mRamPct >= #RamWarn#) && (mRamPct < #RamCrit#)
IfTrueAction2=[!SetOption Ram FontColor "#ColWarn#"]
IfCondition3=mRamPct < #RamWarn#
IfTrueAction3=[!SetOption Ram FontColor "#ColText#"]

[mDiskIdle]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Name=0 C:

[mDiskBusy]
Measure=Calc
Formula=Clamp(100 - mDiskIdle, 0, 100)
AverageSize=5
IfCondition=mDiskBusy >= #DiskCrit#
IfTrueAction=[!SetOption Dsk FontColor "#ColCrit#"]
IfCondition2=(mDiskBusy >= #DiskWarn#) && (mDiskBusy < #DiskCrit#)
IfTrueAction2=[!SetOption Dsk FontColor "#ColWarn#"]
IfCondition3=mDiskBusy < #DiskWarn#
IfTrueAction3=[!SetOption Dsk FontColor "#ColText#"]

[mCpuTempK]
Measure=Plugin
Plugin=UsageMonitor
Category=Thermal Zone Information
Counter=Temperature
Name=\_TZ.CPUZ

[mCpuTemp]
Measure=Calc
Formula=(mCpuTempK > 0) ? (mCpuTempK - 273.15) : 0
IfCondition=mCpuTemp >= #CpuTempCrit#
IfTrueAction=[!SetOption Tmp FontColor "#ColCrit#"]
IfCondition2=(mCpuTemp >= #CpuTempWarn#) && (mCpuTemp < #CpuTempCrit#)
IfTrueAction2=[!SetOption Tmp FontColor "#ColWarn#"]
IfCondition3=mCpuTemp < #CpuTempWarn#
IfTrueAction3=[!SetOption Tmp FontColor "#ColText#"]

[mTop]
Measure=Plugin
Plugin=UsageMonitor
Alias=CPU
Index=1

[Accent]
Meter=Image
X=0
Y=0
W=#W#
H=2
SolidColor=#ColAccent#

[Hit]
Meter=Image
X=0
Y=2
W=#W#
H=40
SolidColor=0,0,0,1
LeftMouseUpAction=[!ActivateConfig "OilgatePerf\Full" "Overlay.ini"][!Move "#CURRENTCONFIGX#" "#CURRENTCONFIGY#" "OilgatePerf\Full"][!DeactivateConfig "OilgatePerf\Mini"]
DynamicVariables=1
ToolTipText=Click: expand full panel

[Cpu]
Meter=String
MeterStyle=sText
X=10
Y=7
Text=CPU [mCPU:0]%
DynamicVariables=1

[Ram]
Meter=String
MeterStyle=sText
X=84
Y=0r
Text=RAM [mRamPct:0]%
DynamicVariables=1

[Dsk]
Meter=String
MeterStyle=sText
X=160
Y=0r
Text=DISK [mDiskBusy:0]%
DynamicVariables=1

[Tmp]
Meter=String
MeterStyle=sText | sRight
X=290
Y=0r
Text=[mCpuTemp:0]°C
DynamicVariables=1

[Top]
Meter=String
MeterStyle=sDim
MeasureName=mTop
X=10
Y=3R
W=280
ClipString=1
Text=top CPU: %1  [mTop:1]%
DynamicVariables=1
'@
[IO.File]::WriteAllText((Join-Path $skins 'Mini\Mini.ini'), $mini, [Text.Encoding]::Unicode)
'skins written'
