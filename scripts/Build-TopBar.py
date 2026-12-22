"""Writes the OilgatePerf V2.9.2 unified top bar skin (UTF-16 LE, like the other OilgatePerf skins).

What this does: builds ONE connected horizontal bar: AI USAGE | PC PERF | SPEED | display + action controls.
  * AI USAGE: Gemini (ring = Antigravity weekly; Colab / Flow / 3P left, paid API / reset / free API right),
    OpenAI and Claude (ring = weekly; paid API / reset countdown / 5h meter), Grok (ring + reset Mid-Right).
    Every sub-readout carries a crisp PNG symbol (Colab loop, film reel, OpenAI+Claude duo, open star,
    API key, hourglass, clock) and sits on a translucent status-colored pill (PILLS ON, default) or floats
    as V2.5 text outlined in its pacing color (PILLS OFF).
    Click Colab / Flow / Free API / any API dollar readout to toggle % left <-> original units (persisted).
  * PC PERF: CPU, RAM, GPU, disk busy, C: % FREE; discrete green / orange / red bands.
  * SPEED: last DOWN / UP / PING, graded against the chosen plan.
  * Far-right 2-column control cluster:
      Display column  THEME (Auto/Light/Night)  PILLS (on/off)  BG (opacity dropdown 0-100%)
      Action column   FIX  SPD  [refresh | settings gear]  (gear opens the Settings dropdown)
  * Labels: SYMBOLS (default, symbol only) or TEXT (tiny symbol + word), switchable in Settings.
Every ring is a full 360 degree circle starting at 6:00; as the value drops the arc drains
counterclockwise back to 6:00. Each section collapses with one click to a tiny pill. No hotkeys.
Layout, theme, bands, pills, labels, dropdowns and drawers are handled by @Resources\\TopBarLayout.lua.
V2.9: reset countdown pills are colored by time left (TopBarLayout.lua ResetBand); sections are placed from
measured extents with tighter section gaps.
V2.9.2: 4-band reset expiry palette retaining existing palette tokens (green > 48h, yellow <= 48h, orange <= 24h,
red <= 6h, gray unknown/passed), integer-pixel typographic hierarchy (Semibold 600 sub-readouts/captions/labels +
Bold 700 ring anchors), and >= 5.3:1 WCAG AA contrast in both PILLS ON and PILLS OFF across Light and Night.

Run: python Build-TopBar.py   (ASCII-only source; glyphs are inserted by code point.)
TopBarConfig.inc (owner toggles) is only created when missing; missing V2.6 keys are appended,
existing saved choices are never changed.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKINS = ROOT / 'Skins/OilgatePerf'
FEED = ROOT / 'scripts/update-ai-usage.py'
PYW = 'pythonw.exe'
NODE = r'C:\PROGRA~1\nodejs\node.exe'
MCP = '#@#scripts'
NBSP = '\u00a0'  # Rainmeter trims normal spaces around variable values
MINUS, REFRESH, DOT = '\u2013', '\u21bb', '\u00b7'
BH = 74          # bar height: logos + labels keep ~6px clear bottom padding
RING_Y = 14
LABEL_Y = 55     # label/logo bottom ~67, bar bottom 74
ROW_Y = (14, 27, 40)    # three stacked sub-readout rows (top, mid, bottom), 13 tall, text centered at +6
SUB_H = 13
HIT_Y = 13              # card hover/click areas start here (TopBarLayout.lua maps $MouseX$/$MouseY$ back to a row)
# card geometry (must match TopBarLayout.lua CARD / GM_RING_DX / RIGHT_DX)
GM_LEFT_EDGE = 51       # Gemini left column text is right-aligned to this x (just left of the ring)
GM_RING_DX = 54
GM_RIGHT_DX = 95        # Gemini right column starts here (ring 54..92 + 3px)
GM_W = 144
RIGHT_DX = 42           # OpenAI / Claude / Grok right column starts here (ring 0..38 + 4px)
CARD_W = 85
SUB_ICON = 9            # always-on sub-readout symbol (9x9 PNG)
SUB_GAP = 2             # clean gap between a symbol and its number
ICON_W = SUB_ICON + SUB_GAP   # value text starts this far right of its symbol
DUO_W = 20              # OpenAI + Claude duo mark is 20x9 (two 9px logos + 2px gap; must match duo_9.png)
LBL_ICON = 12           # ring label symbol
BTN_ICON = 10           # button symbol
RESTORE_Y = (BH - 16) // 2
BTN_Y = (7, 29, 51)     # three button rows (16 tall), bottom 67
DRAWER_Y = BH - 2       # drawer / dropdown overlaps the bar bottom border rows: no gap, no double seam
NET_W = 150             # V2.6: SPD moved out of SPEED into the action column
FIX_RED, FIX_GREEN, BUSY = '255,86,96,180', '56,232,168,180', '255,150,40,180'
SPD_BLUE = '0,150,210,180'
MENU_ROWS = 6
BG_STOPS = (0, 10, 25, 50, 75, 100)

# BG transparency: percent -> alpha (0 = fully clear, 100 = solid). Same formula in TopBarLayout.lua.
def bg_alpha(pct):
    return int(round(max(0, min(100, pct)) * 255 / 100))


# interior drop-shadow alpha at BG 100% (Light / Night); scales with BG so BG 0% = alpha 0.
# Same formula as ShadowAlpha() in TopBarLayout.lua (Lua sets #BarShadowFill# live).
SHADOW_A = {'light': 18, 'night': 26}


def shadow_alpha(light, pct):
    import math
    pct = max(0, min(100, pct))
    return int(math.floor(SHADOW_A['light' if light else 'night'] * pct / 100 + 0.5))


def ring_core_alpha(light, pct):
    """Match RingCoreAlpha in TopBarLayout.lua, including half-up rounding."""
    pct = max(0, min(100, pct))
    return int((65 if light else 45) * pct / 100 + 0.5)


def edge_alpha(base, pct):
    import math
    pct = max(0, min(100, pct))
    if pct <= 0:
        return 0
    return int(math.floor(base * ((pct / 100.0) ** 1.5) + 0.5))


NIGHT_BG, LIGHT_BG = '12,16,24', '242,246,252'

CONFIG_DEFAULTS = [
    ('ShowGrok', '1'), ('ShowGemini', '1'), ('ShowOpenAI', '1'), ('ShowClaude', '1'),
    ('ThemeMode', 'Auto'), ('SpeedPlan', 'Standard'),
    ('CollapseAI', '0'), ('CollapsePC', '0'), ('CollapseNet', '0'),
    ('RawCo', '0'), ('RawFl', '0'), ('RawFr', '0'), ('RawGmPd', '1'), ('RawOaApi', '1'), ('RawClApi', '1'),
    ('ShowPills', '1'), ('BgOpacityPct', '25'), ('LabelMode', 'SYMBOLS'),
]
CONFIG = ('[Variables]\n'
          '; OilgatePerf top bar owner toggles. Changed by the bar itself (buttons, Settings menu, right-click); safe to edit by hand.\n'
          '; Raw* = 1 shows original units / dollars, 0 shows % left. ShowPills 1/0. BgOpacityPct 0/10/25/50/75/100. LabelMode SYMBOLS/TEXT.\n'
          + ''.join(f'{k}={v}\n' for k, v in CONFIG_DEFAULTS))

# Sub-readouts: name, card groups, base x var, dx, row, text, pacing color var, symbol, align
#   (Right = text right-aligned to dx with the symbol placed left of it by TopBarLayout.lua)
TOP, MID, BOT = ROW_Y
SUBS = [
    ('GmCo', ['AI', 'Gm'], 'GmX', GM_LEFT_EDGE, TOP, '#GmCoShow#', 'GmColabCol', 'colab', 'Right'),
    ('GmFl', ['AI', 'Gm'], 'GmX', GM_LEFT_EDGE, MID, '#GmFlShow#', 'GmFlowCol', 'reel', 'Right'),
    ('Gm3p', ['AI', 'Gm'], 'GmX', GM_LEFT_EDGE, BOT, '#Gm3pShow#', 'Gm3pCol', 'duo', 'Right'),
    ('GmPd', ['AI', 'Gm'], 'GmX', GM_RIGHT_DX, TOP, '#GmPdShow#', 'GmPaidCol', 'key', 'Left'),
    ('GmRs', ['AI', 'Gm'], 'GmX', GM_RIGHT_DX, MID, '#GeminiResetShort#', 'GmRsCol', 'clock', 'Left'),
    ('GmFr', ['AI', 'Gm'], 'GmX', GM_RIGHT_DX, BOT, '#GmFrShow#', 'GmFreeCol', 'star', 'Left'),
    ('OaApi', ['AI', 'Oa'], 'OaX', RIGHT_DX, TOP, '#OaApiShow#', 'OaApiCol', 'key', 'Left'),
    ('OaRs', ['AI', 'Oa'], 'OaX', RIGHT_DX, MID, '#OpenAIResetShort#', 'OaRsCol', 'clock', 'Left'),
    ('Oa5h', ['AI', 'Oa', 'Oa5h'], 'OaX', RIGHT_DX, BOT, '#Oa5hTxt#', 'Oa5hCol', 'hourglass', 'Left'),
    ('ClApi', ['AI', 'Cl'], 'ClX', RIGHT_DX, TOP, '#ClApiShow#', 'ClApiCol', 'key', 'Left'),
    ('ClRs', ['AI', 'Cl'], 'ClX', RIGHT_DX, MID, '#ClaudeResetShort#', 'ClRsCol', 'clock', 'Left'),
    ('Cl5h', ['AI', 'Cl', 'Cl5h'], 'ClX', RIGHT_DX, BOT, '#Cl5hTxt#', 'Cl5hCol', 'hourglass', 'Left'),
    ('GkRs', ['AI', 'Gk'], 'GkX', RIGHT_DX, MID, '#GrokResetShort#', 'GkRsCol', 'clock', 'Left'),
]
COLOR_ICONS = ('colab', 'duo')   # keep their own brand colors (no tint)

# Ring labels: name, groups, base, ring-center dx, symbol file (relative to #@#), symbol width, tint, word
LABELS = [('Gm', ['AI', 'Gm'], 'GmX', GM_RING_DX + 19, 'icons\\logo_gemini.png', LBL_ICON, False, 'GEMINI'),
          ('Oa', ['AI', 'Oa'], 'OaX', 19, 'icons\\logo_openai.png', LBL_ICON, False, 'OPENAI'),
          ('Cl', ['AI', 'Cl'], 'ClX', 19, 'icons\\logo_claude.png', LBL_ICON, False, 'CLAUDE'),
          ('Gk', ['AI', 'Gk'], 'GkX', 19, 'icons\\logo_grok.png', LBL_ICON, False, 'GROK')]
PCS = [('Cpu', 'mCPUAvg', 'CpuCol', '[mCPUAvg:0]%', 'CPU', 'core'),
       ('Ram', 'mRamPct', 'RamCol', '[mRamPct:0]%', 'RAM', 'ram'),
       ('Gpu', 'mGpu', 'GpuCol', '[mGpu:0]%', 'GPU', 'gpu'),
       ('Dsk', 'mDiskBusy', 'DskCol', '[mDiskBusy:0]%', 'DISK', 'drive'),
       ('Free', 'mFreePct', 'FreeCol', '[mFreePct:0]%', 'C: FREE', 'storage')]
NETS = [('Dn', 'mDnRing', 'SpdDownCol', '#SpdDownTxt#', 'DOWN', 'down'),
        ('Up', 'mUpRing', 'SpdUpCol', '#SpdUpTxt#', 'UP', 'up'),
        ('Ping', 'mPingRing', 'SpdPingCol', '#SpdPingTxt#', 'PING', 'ping')]
for i, (n, *_r, label, icon) in enumerate(PCS):
    LABELS.append((n, ['PC'], 'PCX', 10 + i * 46 + 19, f'icons\\{icon}.png', LBL_ICON, False, label))
for i, (n, *_r, label, icon) in enumerate(NETS):
    LABELS.append((n, ['NET'], 'NETX', 10 + i * 46 + 19, f'icons\\{icon}.png', LBL_ICON, False, label))

# Control buttons: name, column x var, width var, row, symbol, text, fill, hover key, icon-only
BUTTONS = [('Theme', 'DispX', 'DispW', 0, 'moon', '#ThemeLbl#', '#PillBg#', 'Theme', False),
           ('Pills', 'DispX', 'DispW', 1, 'tagpill', '#PillsLbl#', '#PillBg#', 'Pills', False),
           ('BgOp', 'DispX', 'DispW', 2, 'checker', '#BgLbl#', '#PillBg#', 'BgOp', False),
           ('Fix', 'ActX', 'ActW', 0, 'wrench', 'FIX', '#FixFill#', 'Fix', False),
           ('Spd', 'ActX', 'ActW', 1, 'speedo', 'SPD', '#SpdFill#', 'Spd', False),
           ('Ref', 'ActX', 'HalfW', 2, 'refresh', '', '#PillBg#', 'Ref', True),
           ('Set', 'ActX2', 'HalfW', 2, 'gear', '', '#PillBg#', 'Set', True)]


def glass(w, h, r, fill, stroke='#PillStroke#', first=1):
    """Translucent glass capsule: drop depth, tinted fill with crisp border, 1px inner-top highlight.
    w may be a number or a Rainmeter formula string such as '#DispW#'."""
    n = '' if first == 1 else str(first)
    if isinstance(w, (int, float)):
        w1, hi = f'{w - 1}', f'{w - r * 0.8:.1f}'
    else:
        w1, hi = f'({w}-1)', f'({w}-{r * 0.8:.1f})'
    return (f'Shape{n}=Rectangle 0.5,1.5,{w1},{h},{r} | Fill Color #PillShadow# | StrokeWidth 0\n'
            f'Shape{first + 1}=Rectangle 0.5,0.5,{w1},{h - 1},{r} | Fill Color {fill} | StrokeWidth 1 | Stroke Color {stroke}\n'
            f'Shape{first + 2}=Line {r * 0.8:.1f},1.5,{hi},1.5 | StrokeWidth 1 | Stroke Color #PillHi#\n')


def lua(call):
    return f'[!CommandMeasure mLayout "{call}"]'


DRAWER_OFF = lua("Drawer('')")


def hover(key, anchor=None):
    call = f"Drawer('{key}','{anchor}')" if anchor else f"Drawer('{key}')"
    return f'MouseOverAction={lua(call)}\nMouseLeaveAction={DRAWER_OFF}\n'


def X(base, dx):
    return f'(#{base}#-{abs(dx)})' if dx < 0 else f'(#{base}#+{dx})'


def ring(name, groups, base, dx, measure, colvar, valtext):
    """Layered 3D ring: recessed dark track with rim + inner shadow, soft outer glow arc,
    bright main arc, inner colored bevel arc, white specular arc, centered value."""
    g = ' | '.join(groups)
    return f"""
[{name}Track]
Meter=Shape
MeterStyle=tTrack
Group={g}
X={X(base, dx)}
Y={RING_Y}

[{name}Glow]
Meter=Roundline
MeterStyle=tArcGlow
Group={g}
MeasureName={measure}
X={X(base, dx)}
Y={RING_Y}
LineColor=#{colvar}#,#GlowA#

[{name}Arc]
Meter=Roundline
MeterStyle=tArc
Group={g}
MeasureName={measure}
X={X(base, dx)}
Y={RING_Y}
LineColor=#{colvar}#

[{name}Bevel]
Meter=Roundline
MeterStyle=tArcBevel
Group={g}
MeasureName={measure}
X={X(base, dx)}
Y={RING_Y}
LineColor=#{colvar}#,205

[{name}Spec]
Meter=Roundline
MeterStyle=tArcSpec
Group={g}
MeasureName={measure}
X={X(base, dx)}
Y={RING_Y}

[{name}Orb]
Meter=Image
Group={g} | OrbGlass
ImageName=#@#icons\\#OrbGlassImg#
X={X(base, dx - 3)}
Y={RING_Y - 3}
W=44
H=44
PreserveAspectRatio=1
DynamicVariables=1

[{name}Val]
Meter=String
MeterStyle=tVal
Group={g}
X={X(base, dx + 19)}
Y={RING_Y + 19}
Text={valtext}
"""


def ring_label(name, groups, icon, iw, tint, word):
    """Symbol (always) + word (TEXT mode only) under a ring. TopBarLayout.lua centers them:
    SYMBOLS mode centers the symbol alone, TEXT mode centers symbol + gap + word."""
    g = ' | '.join(groups)
    tint_line = 'ImageTint=#LogoTint#\n' if tint else ''
    return f"""
[{name}LIco]
Meter=Image
Group={g}
ImageName=#@#{icon}
X=#{name}LIX#
Y={LABEL_Y + 1 if iw <= 11 else LABEL_Y}
W={iw}
H={iw}
PreserveAspectRatio=1
{tint_line}DynamicVariables=1

[{name}Lbl]
Meter=String
MeterStyle=tLbl
Group={g}
StringAlign=Left
X=#{name}LTX#
Y={LABEL_Y}
Text={word}
"""


def sub(name, groups, base, dx, y, text, colvar, icon, align='Left'):
    """V2.6 sub-readout = optional status pill + always-on symbol + value text.
    PILLS ON: translucent pill tinted in the pacing color behind symbol + text (TopBarLayout.lua sizes it).
    PILLS OFF: V2.5 floating text, crisp #SubFill# letters bordered in the pacing color."""
    g = ' | '.join(groups)
    iw = DUO_W if icon == 'duo' else SUB_ICON
    tint = ''
    if align == 'Right':
        ico_x, txt_x = f'#{name}IX#', X(base, dx)
    else:
        ico_x, txt_x = X(base, dx), X(base, dx + iw + SUB_GAP)
    return f"""
[{name}Pill]
Meter=Shape
Group={g}
X=#{name}PX#
Y={y}
Shape=Rectangle 0,0.5,#{name}PW#,12,6 | Fill Color #PillBase# | StrokeWidth 0
Shape2=Rectangle 0.5,1,(#{name}PW#-1),11,5.5 | Fill Color #{colvar}#,#PillTintA# | StrokeWidth 1 | Stroke Color #{colvar}#,#PillEdgeA#
Shape3=Line 5,1.5,(#{name}PW#-5),1.5 | StrokeWidth 1 | Stroke Color #PillHi#
DynamicVariables=1

[{name}Ico]
Meter=Image
Group={g}
ImageName=#@#icons\\{icon}_9.png
X={ico_x}
Y={y + 2}
W={iw}
H={SUB_ICON}
PreserveAspectRatio=1
{tint}DynamicVariables=1

[{name}Txt]
Meter=String
MeterStyle=tSub
Group={g}
StringAlign={align}Center
X={txt_x}
Y={y + 6}
FontEffectColor=#{colvar}#
Text={text}
"""


def click(card):
    return 'LeftMouseUpAction=' + lua(f"Click('{card}',$MouseX$,$MouseY$)") + '\n'


def hit(name, groups, base, dx, y, w, h, extra):
    g = ' | '.join(groups)
    return f"""
[{name}]
Meter=Image
Group={g}
X={X(base, dx)}
Y={y}
W={w}
H={h}
SolidColor=0,0,0,1
DynamicVariables=1
{extra}"""


def collapse_hit(prefix, group, wvar, key, anchor):
    return f"""
[{prefix}ColHit]
Meter=Image
Group={group}
X=(#{prefix}X#+#{wvar}#-19)
Y=0
W=18
H=12
SolidColor=0,0,0,1
DynamicVariables=1
LeftMouseUpAction={lua(f"Toggle('{key}')")}
{hover('Col', anchor)}"""


def restore_pill(prefix, group, text, key):
    return f"""
[{prefix}PillBg]
Meter=Shape
Group={group}
Hidden=1
X={X(prefix + 'X', 4)}
Y={RESTORE_Y}
{glass(40, 16, 8, '#PillBg#')}DynamicVariables=1

[{prefix}PillTxt]
Meter=String
MeterStyle=tBtnTxt
Group={group}
Hidden=1
X={X(prefix + 'X', 24)}
Y={RESTORE_Y + 8}
Text={text}

[{prefix}PillHit]
Meter=Image
Group={group}
Hidden=1
X={X(prefix + 'X', 4)}
Y={RESTORE_Y}
W=40
H=16
SolidColor=0,0,0,1
DynamicVariables=1
LeftMouseUpAction={lua(f"Toggle('{key}')")}
"""


def button(name, xvar, wvar, row, icon, text, fill, action, hover_key, icon_only):
    """V2.6.1 floating control icon: zero permanent pill/border box, subtle hover plate only,
    color-coded haloed PNG icon, optional word (TEXT mode), invisible clickable hitbox."""
    y = BTN_Y[row]
    txt = '' if icon_only else f"""
[{name}Txt]
Meter=String
MeterStyle=tBtnTxt
Group=CTL | BtnText
StringAlign=LeftCenter
X=#{name}TX#
Y={y + 8}
Text={text}
"""
    over = lua(f"HoverBtn('{name}',1)") + lua(f"Drawer('{hover_key}')")
    leave = lua(f"HoverBtn('{name}',0)") + DRAWER_OFF
    return f"""
[{name}Bg]
Meter=Shape
Group=CTL
X=#{xvar}#
Y={y}
Shape=Rectangle 0.5,0.5,(#{wvar}#-1),15,6 | Fill Color #{name}Hover# | StrokeWidth 0
DynamicVariables=1

[{name}Ico]
Meter=Image
Group=CTL
ImageName=#@#icons\\{icon}_10.png
X=#{name}IX#
Y={y + 3}
W={BTN_ICON}
H={BTN_ICON}
PreserveAspectRatio=1
DynamicVariables=1
{txt}
[{name}Hit]
Meter=Image
Group=CTL
X=#{xvar}#
Y={y}
W=#{wvar}#
H=16
SolidColor=0,0,0,1
DynamicVariables=1
LeftMouseUpAction={action}
MouseOverAction={over}
MouseLeaveAction={leave}
"""


def layout_vars():
    """Default values for every Lua-driven position variable (overwritten live by TopBarLayout.lua)."""
    out = []
    for n, *_ in SUBS:
        out += [f'{n}PX=0', f'{n}PW=0']
    for n, _g, _b, _dx, _y, _t, _c, _i, align in SUBS:
        if align == 'Right':
            out.append(f'{n}IX=0')
    for n, *_ in LABELS:
        out += [f'{n}LIX=0', f'{n}LTX=0']
    for n, *_ in BUTTONS:
        out += [f'{n}IX=0', f'{n}TX=0', f'{n}Hover=0,0,0,0']
    out += [f'GmHitW={GM_W}', f'OaHitW={CARD_W}', f'ClHitW={CARD_W}', f'GkHitW={CARD_W}']
    return '\n'.join(out) + '\n'


def build():
    run_feed = '[!CommandMeasure mFeed "Run"]' + lua("Busy('Ref')")
    run_fix = ('[!SetOption FixIco ImageTint "255,150,40"][!SetOption FixTxt Text "..."]'
               '[!UpdateMeter FixIco][!UpdateMeter FixTxt][!Redraw][!CommandMeasure mFix "Run"]')
    run_spd = ('[!SetOption SpdIco ImageTint "255,150,40"][!SetOption SpdTxt Text "..."]'
               '[!UpdateMeter SpdIco][!UpdateMeter SpdTxt][!Redraw][!CommandMeasure mSpeed "Run"]')
    spd_done = ('[!SetOption SpdIco ImageTint ""][!SetOption SpdTxt Text "SPD"]'
                '[!UpdateMeter *][!Redraw]')
    fix_done = ('[!SetOption FixTxt Text "[mFix]"][!SetOption FixIco ImageTint "56,232,168"]'
                '[!UpdateMeter FixIco][!UpdateMeter FixTxt][!Redraw][!Delay 90000][!SetOption FixTxt Text "FIX"]'
                '[!SetOption FixIco ImageTint ""][!UpdateMeter FixIco][!UpdateMeter FixTxt][!Redraw]')
    a25 = bg_alpha(25)
    sh25 = shadow_alpha(False, 25)
    out = [f"""[Rainmeter]
Update=1000
AccurateText=1
DynamicWindowSize=1
BackgroundMode=2
SolidColor=0,0,0,0
MouseLeaveAction={lua('CloseMenu()')}
ContextTitle=Refresh AI usage + PC meters now
ContextAction={run_feed}
ContextTitle2=Theme: cycle Auto / Light / Night
ContextAction2={lua('CycleTheme()')}
ContextTitle3=Show or hide the Grok card
ContextAction3={lua("Toggle('ShowGrok')")}
ContextTitle4=Show or hide the Gemini card
ContextAction4={lua("Toggle('ShowGemini')")}
ContextTitle5=Show or hide the OpenAI card
ContextAction5={lua("Toggle('ShowOpenAI')")}
ContextTitle6=Show or hide the Claude card
ContextAction6={lua("Toggle('ShowClaude')")}
ContextTitle7=Speed plan: switch Standard / Gigabit preset
ContextAction7={lua('SwitchPlan()')}
ContextTitle8=Run internet speed test now
ContextAction8={run_spd}
ContextTitle9=Pills on / off
ContextAction9={lua("Toggle('ShowPills')")}
ContextTitle10=Labels: symbols / text
ContextAction10={lua('ToggleLabels()')}
ContextTitle11=Open PC details panel
ContextAction11=[!ActivateConfig "OilgatePerf\\Full" "Overlay.ini"]
ContextTitle12=Task Manager
ContextAction12=["taskmgr.exe"]

[Metadata]
Name=OilgatePerf unified top bar (V2.9.2)
Author=Oilgate
Information=One connected bar: AI USAGE (Gemini, OpenAI, Claude, Grok % left with pacing colors and crisp symbols; click Colab, Flow, Free API or a dollar readout to toggle % and original units), PC PERF (CPU, RAM, GPU, disk, C: free), SPEED (down, up, ping vs plan), plus a far-right control cluster: Theme, Pills, BG opacity menu, FIX, SPD, refresh and the Settings menu. Hover any part for a one-line-per-item drawer. Each section collapses to a pill with one click. Built by scripts\\Build-TopBar.py.
Version=2.9.2
License=MIT

[Variables]
@Include=#@#Common.inc
@Include2=#@#AIUsageData.inc
@Include3=#@#TopBarConfig.inc
Dot={NBSP}{DOT}{NBSP}
RefGlyph={REFRESH}
BH={BH}
; layout (set live by TopBarLayout.lua)
AIX=0
AIW=432
GmX=6
OaX=157
ClX=249
GkX=341
PCX=433
PCW=242
NETX=676
NETW={NET_W}
CTLX=827
DispX=831
DispW=24
ActX=859
ActW=30
HalfW=14
ActX2=875
BarW=895
Sep1X=432
Sep2X=675
Sep3X=826
{layout_vars()}; click-to-toggle readouts (set live by TopBarLayout.lua from the Pct/Raw pairs in AIUsageData.inc)
GmCoShow=#GmColabPct#
GmFlShow=#GmFlowPct#
GmFrShow=#GmFreePct#
Gm3pShow=#Gm3pTxt#
GmPdShow=#GmPaidRaw#
OaApiShow=#OaApiRaw#
ClApiShow=#ClApiRaw#
DrX=0
DrW=300
DrH=40
MnX=0
MnW=120
MnH=40
; button fills (FIX / SPD recolor while running)
FixFill={FIX_RED}
SpdFill={SPD_BLUE}
ThemeLbl=AUTO
PillsLbl=PILLS ON
BgLbl=BG 25%
; theme (set live by TopBarLayout.lua; Night defaults, BG 25% = alpha {a25})
BarBg={NIGHT_BG},{a25}
BarRim=255,255,255,{edge_alpha(56, 25)}
BarTop=40,50,68,{a25}
BarBot=6,8,14,{a25}
BarStrokeW=1
BarStroke=255,255,255,{edge_alpha(70, 25)}
BarOuter=0,0,0,{edge_alpha(64, 25)}
BarSpec=255,255,255,{edge_alpha(70, 25)}
BarShadow=0,0,0,26
BarShadowFill=0,0,0,{sh25}
SubFill=255,255,255,255
Text=246,250,255
Dim=190,206,224
Edge=0,0,0,242
TrackDeep=4,9,18,174
TrackRim=198,224,255,122
TrackIn=1,5,12,178
RingCore=0,0,0,{ring_core_alpha(False, 25)}
OrbGlassImg=orb_glass_night.png
ArcSpec=255,255,255,188
GlowA=86
PillBg=28,36,50,170
PillStroke=255,255,255,85
PillHi=255,255,255,95
PillShadow=0,0,0,90
PillBase=10,14,22,196
PillTintA=70
PillEdgeA=210
DrawerBg=14,18,26,215
DrawerStroke=255,255,255,62
MenuSel=0,150,210,210
LogoTint=255,255,255
Sep=255,255,255,{edge_alpha(45, 25)}
; PC / speed colors and values (set live by TopBarLayout.lua)
CpuCol=56,232,168
RamCol=56,232,168
GpuCol=56,232,168
DskCol=56,232,168
FreeCol=56,232,168
PlanDown=100
PlanUp=10
PlanTag=100/10
SpdDownFill=0
SpdUpFill=0
SpdPingFill=0
SpdDownTxt=--
SpdUpTxt=--
SpdPingTxt=--
SpdDownCol=118,128,142
SpdUpCol=118,128,142
SpdPingCol=118,128,142
; reset countdown colors by time left (set live by TopBarLayout.lua ResetBand; gray until classified)
GmRsCol=118,128,142
OaRsCol=118,128,142
ClRsCol=118,128,142
GkRsCol=118,128,142

; ---------------------------------------------------------------- styles (V2.9.2 integer-pixel hierarchy)
[tCap]
FontFace=Segoe UI
FontSize=6.75
FontWeight=600
FontColor=#Dim#
StringCase=Upper
AntiAlias=1
StringEffect=Border
FontEffectColor=#Edge#
InlineSetting=CharacterSpacing | 0.35 | 0.35
DynamicVariables=1

[tVal]
FontFace=Segoe UI
FontSize=8.25
FontWeight=700
FontColor=#Text#
StringAlign=CenterCenter
AntiAlias=1
StringEffect=Border
FontEffectColor=#Edge#
DynamicVariables=1

[tLbl]
FontFace=Segoe UI
FontSize=7
FontWeight=600
FontColor=#Text#
StringCase=Upper
AntiAlias=1
StringEffect=Border
FontEffectColor=#Edge#
DynamicVariables=1

; sub-readout: Semibold (600) for open digit counters + slightly tighter width; TopBarLayout.lua sets SubFill on pill
; (PILLS ON) or high-contrast theme-calibrated status ink with #Edge# halo (PILLS OFF) so contrast stays >= 5.3:1
[tSub]
FontFace=Segoe UI
FontSize=7
FontWeight=600
FontColor=#SubFill#
StringAlign=LeftCenter
AntiAlias=1
StringEffect=Border
FontEffectColor=118,128,142
DynamicVariables=1

[tBtnTxt]
FontFace=Segoe UI
FontSize=7.5
FontWeight=600
FontColor=#Text#
StringAlign=CenterCenter
AntiAlias=1
StringEffect=Border
FontEffectColor=#Edge#
DynamicVariables=1

; concentric recess, fine outer lip and inner shadow. Only the BG-linked core fills the center.
[tTrack]
Shape=Ellipse 19,19,16.0 | Fill Color 0,0,0,0 | StrokeWidth 5.2 | Stroke Color #TrackDeep#
Shape2=Ellipse 19,19,18.5 | Fill Color 0,0,0,0 | StrokeWidth 0.85 | Stroke Color #TrackRim#
Shape3=Ellipse 19,19,13.4 | Fill Color 0,0,0,0 | StrokeWidth 1.0 | Stroke Color #TrackIn#
Shape4=Ellipse 19,19,12.2 | Fill Color #RingCore# | StrokeWidth 0
DynamicVariables=1

[tArcGlow]
W=38
H=38
StartAngle=(PI/2)
RotationAngle=(2*PI)
LineStart=12.4
LineLength=19.0
Solid=1
AntiAlias=1
DynamicVariables=1

[tArc]
W=38
H=38
StartAngle=(PI/2)
RotationAngle=(2*PI)
LineStart=14.3
LineLength=18.1
Solid=1
AntiAlias=1
DynamicVariables=1

[tArcBevel]
W=38
H=38
StartAngle=(PI/2)
RotationAngle=(2*PI)
LineStart=13.0
LineLength=13.85
Solid=1
AntiAlias=1
DynamicVariables=1

[tArcSpec]
W=38
H=38
StartAngle=(PI/2)
RotationAngle=(2*PI)
LineStart=17.1
LineLength=17.85
LineColor=#ArcSpec#
Solid=1
AntiAlias=1
DynamicVariables=1

; ---------------------------------------------------------------- measures
; V2.6 theme fix: the Windows light/dark registry value is declared BEFORE the layout script, so it is
; initialized first and TopBarLayout.lua can force-read it in Initialize() (no Night flash after the
; 5-minute feed refresh). Any change calls OsThemeChanged() at once instead of waiting for a poll.
[mOsLight]
Measure=Registry
RegHKey=HKEY_CURRENT_USER
RegKey=Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize
RegValue=AppsUseLightTheme
UpdateDivider=2
OnChangeAction={lua('OsThemeChanged()')}

[mLayout]
Measure=Script
ScriptFile=#@#TopBarLayout.lua

[mGmRing]
Measure=Calc
Formula=#GmWeek#
MinValue=0
MaxValue=100

[mOaRing]
Measure=Calc
Formula=#OaWeek#
MinValue=0
MaxValue=100

[mClRing]
Measure=Calc
Formula=#ClWeek#
MinValue=0
MaxValue=100

[mGkRing]
Measure=Calc
Formula=#GkWeek#
MinValue=0
MaxValue=100

[mCPU]
Measure=CPU
AverageSize=3
MinValue=0
MaxValue=100

[mCPUAvg]
Measure=Calc
Formula=mCPU
AverageSize=15
MinValue=0
MaxValue=100

[mRamUsed]
Measure=PhysicalMemory

[mRamTotal]
Measure=PhysicalMemory
Total=1

[mRamPct]
Measure=Calc
Formula=mRamTotal > 0 ? (mRamUsed / mRamTotal * 100) : 0
MinValue=0
MaxValue=100

[mNvTimer]
Measure=Calc
Formula=1
UpdateDivider=5
OnUpdateAction=[!CommandMeasure mNv "Run"]

[mNv]
Measure=Plugin
Plugin=RunCommand
Program=nvidia-smi.exe
Parameter=--query-gpu=utilization.gpu --format=csv,noheader,nounits
State=Hide
OutputType=ANSI
Timeout=4000
RegExpSubstitute=1
Substitute="\\s+":"","^\\D.*$":"0","^$":"0"

[mGpu]
Measure=Calc
Formula=[mNv]
DynamicVariables=1
AverageSize=3
MinValue=0
MaxValue=100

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
MinValue=0
MaxValue=100

[mDiskFree]
Measure=FreeDiskSpace
Drive=C:
UpdateDivider=30

[mDiskTotal]
Measure=FreeDiskSpace
Drive=C:
Total=1
UpdateDivider=30

; C: shows % FREE (free / total), not % used.
[mFreePct]
Measure=Calc
Formula=mDiskTotal > 0 ? (mDiskFree / mDiskTotal * 100) : 0
MinValue=0
MaxValue=100

[mDnRing]
Measure=Calc
Formula=#SpdDownFill#
DynamicVariables=1
MinValue=0
MaxValue=100

[mUpRing]
Measure=Calc
Formula=#SpdUpFill#
DynamicVariables=1
MinValue=0
MaxValue=100

[mPingRing]
Measure=Calc
Formula=#SpdPingFill#
DynamicVariables=1
MinValue=0
MaxValue=100

[mFeed]
Measure=Plugin
Plugin=RunCommand
Program={PYW}
Parameter="{FEED}" --no-refresh
State=Hide
Timeout=180000
FinishAction=[!Refresh]

[mSpeed]
Measure=Plugin
Plugin=RunCommand
Program={NODE}
Parameter=-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "#SpeedtestScript#"
StartInFolder={MCP}
State=Hide
OutputType=UTF8
Timeout=120000
FinishAction={lua('LoadSpeed()')}{spd_done}

[mFix]
Measure=Plugin
Plugin=RunCommand
Program={NODE}
Parameter=#CustomActionParameter#
StartInFolder={MCP}
State=Hide
OutputType=UTF8
Timeout=300000
RegExpSubstitute=1
Substitute="\\r?\\n":"","^sent:.*$":"OK","^(working|busy).*$":"RUN","^(ok|auto).*$":"OK","^failed.*$":"ERR","^dry-run.*$":"OK"
FinishAction={fix_done}

; ---------------------------------------------------------------- bar backing (one connected translucent glass bar)
; soft drop shadow, see-through tinted glass (alpha from BG 0-100%) with a vertical sheen, dark outer hairline
; + light glass border, and a 1px specular highlight along the inside top edge.
[BarBg]
Meter=Shape
X=0
Y=0
Shape=Rectangle 1.5,2.5,(#BarW#-3),({BH}-2),10 | Fill Color #BarShadowFill# | StrokeWidth 0
Shape2=Rectangle 0.5,0.5,(#BarW#-1),({BH}-1),9 | Fill LinearGradient BarGrad | StrokeWidth #BarStrokeW# | Stroke Color #BarOuter#
Shape3=Rectangle 1.5,1.5,(#BarW#-3),({BH}-3),8 | Fill Color 0,0,0,0 | StrokeWidth #BarStrokeW# | Stroke Color #BarStroke#
Shape4=Line 10,2.5,(#BarW#-10),2.5 | StrokeWidth #BarStrokeW# | Stroke Color #BarSpec#
BarGrad=90 | #BarRim# ; 0.0 | #BarTop# ; 0.14 | #BarBg# ; 0.46 | #BarBot# ; 1.0
DynamicVariables=1

[Sep1]
Meter=Shape
X=#Sep1X#
Y=6
Shape=Line 0,0,0,{BH - 12} | StrokeWidth 1 | Stroke Color #Sep#
DynamicVariables=1

[Sep2]
Meter=Shape
X=#Sep2X#
Y=6
Shape=Line 0,0,0,{BH - 12} | StrokeWidth 1 | Stroke Color #Sep#
DynamicVariables=1

[Sep3]
Meter=Shape
X=#Sep3X#
Y=6
Shape=Line 0,0,0,{BH - 12} | StrokeWidth 1 | Stroke Color #Sep#
DynamicVariables=1
"""]

    # ------------------------------------------------------------ AI USAGE
    out.append(f"""
; ================================================================ AI USAGE
[AICap]
Meter=String
MeterStyle=tCap
Group=AI
X=(#AIX#+7)
Y=1
Text=AI USAGE {DOT} #AIUpdated#

[AIColTxt]
Meter=String
MeterStyle=tBtnTxt
Group=AI
X=(#AIX#+#AIW#-10)
Y=6
FontSize=9
Text={MINUS}
""")
    for c, base, dx, meas, col, val in (('Gm', 'GmX', GM_RING_DX, 'mGmRing', 'GmCol', '#GmWeekTxt#'),
                                         ('Oa', 'OaX', 0, 'mOaRing', 'OaCol', '#OaWeekTxt#'),
                                         ('Cl', 'ClX', 0, 'mClRing', 'ClCol', '#ClWeekTxt#'),
                                         ('Gk', 'GkX', 0, 'mGkRing', 'GkCol', '#GkWeekTxt#')):
        out.append(ring(c, ['AI', c], base, dx, meas, col, val))
    for s in SUBS:
        out.append(sub(*s))

    # ------------------------------------------------------------ PC PERF
    out.append(f"""
; ================================================================ PC PERF
[PCCap]
Meter=String
MeterStyle=tCap
Group=PC
X=(#PCX#+7)
Y=1
Text=PC PERF

[PCColTxt]
Meter=String
MeterStyle=tBtnTxt
Group=PC
X=(#PCX#+#PCW#-10)
Y=6
FontSize=9
Text={MINUS}
""")
    for i, (n, meas, col, val, _label, _icon) in enumerate(PCS):
        out.append(ring(n, ['PC'], 'PCX', 6 + i * 46 + 4, meas, col, val))

    # ------------------------------------------------------------ SPEED
    out.append(f"""
; ================================================================ SPEED (permanent; last test result, SPD in the action column runs a new one)
[NETCap]
Meter=String
MeterStyle=tCap
Group=NET
X=(#NETX#+7)
Y=1
Text=SPEED {DOT} #PlanTag#

[NETColTxt]
Meter=String
MeterStyle=tBtnTxt
Group=NET
X=(#NETX#+#NETW#-10)
Y=6
FontSize=9
Text={MINUS}
""")
    for i, (n, meas, col, val, _label, _icon) in enumerate(NETS):
        out.append(ring(n, ['NET'], 'NETX', 6 + i * 46 + 4, meas, col, val))

    # ------------------------------------------------------------ ring labels (symbol + optional word)
    out.append('\n; ================================================================ ring labels (SYMBOLS / TEXT)\n')
    for n, groups, _base, _c, icon, iw, tint, word in LABELS:
        out.append(ring_label(n, groups, icon, iw, tint, word))

    # ------------------------------------------------------------ controls
    out.append('\n; ================================================================ controls (far right: display column | action column)\n')
    actions = {'Theme': lua('CycleTheme()'), 'Pills': lua("Toggle('ShowPills')"), 'BgOp': lua("OpenMenu('Bg')"),
               'Fix': run_fix, 'Spd': run_spd, 'Ref': run_feed, 'Set': lua("OpenMenu('Set')")}
    for name, xvar, wvar, row, icon, text, fill, hkey, icon_only in BUTTONS:
        out.append(button(name, xvar, wvar, row, icon, text, fill, actions[name], hkey, icon_only))

    # ------------------------------------------------------------ restore pills
    out.append('\n; ================================================================ collapsed pills\n')
    out.append(restore_pill('AI', 'AIPill', 'AI +', 'CollapseAI'))
    out.append(restore_pill('PC', 'PCPill', 'PC +', 'CollapsePC'))
    out.append(restore_pill('NET', 'NETPill', 'NET +', 'CollapseNet'))

    # ------------------------------------------------------------ hover / click hit areas (on top)
    out.append('\n; ================================================================ hit areas\n')
    hh = BH - HIT_Y
    out.append(hit('GmHit', ['AI', 'Gm'], 'GmX', 0, HIT_Y, '#GmHitW#', hh, click('Gm') + hover('Gm')))
    for c in ('Oa', 'Cl'):
        out.append(hit(c + 'Hit', ['AI', c], c + 'X', 0, HIT_Y, f'#{c}HitW#', hh, click(c) + hover(c)))
    out.append(hit('GkHit', ['AI', 'Gk'], 'GkX', 0, HIT_Y, '#GkHitW#', hh, hover('Gk')))
    out.append(hit('PCHit', ['PC'], 'PCX', 0, 13, '(#PCW#-2)', hh,
                   'LeftMouseUpAction=[!ActivateConfig "OilgatePerf\\Full" "Overlay.ini"]\n' + hover('PC')))
    out.append(hit('NETHit', ['NET'], 'NETX', 0, 13, 144, hh, hover('NET')))
    out.append(collapse_hit('AI', 'AI', 'AIW', 'CollapseAI', 'AIX'))
    out.append(collapse_hit('PC', 'PC', 'PCW', 'CollapsePC', 'PCX'))
    out.append(collapse_hit('NET', 'NET', 'NETW', 'CollapseNet', 'NETX'))

    # ------------------------------------------------------------ hover drawer (flush under the section)
    out.append(f"""
; ================================================================ hover drawer (auto width, seamless under its section)
; Starts on the bar's bottom border rows (Y=BH-2) with square top corners and NO top stroke, so the
; translucent drawer glass reads as one piece with the bar: sides + rounded bottom only.
[DrBg]
Meter=Shape
Group=Drawer
Hidden=1
X=#DrX#
Y={DRAWER_Y}
Shape=Path DrFill | Fill Color #DrawerBg# | StrokeWidth 0
DrFill=0.5,0 | LineTo (#DrW#-0.5),0 | LineTo (#DrW#-0.5),(#DrH#-7) | ArcTo (#DrW#-7.5),#DrH#,7,7 | LineTo 7.5,#DrH# | ArcTo 0.5,(#DrH#-7),7,7 | ClosePath 1
Shape2=Path DrEdge | Fill Color 0,0,0,0 | StrokeWidth 1 | Stroke Color #DrawerStroke#
DrEdge=0.5,0 | LineTo 0.5,(#DrH#-7) | ArcTo 7.5,#DrH#,7,7,0,1 | LineTo (#DrW#-7.5),#DrH# | ArcTo (#DrW#-0.5),(#DrH#-7),7,7,0,1 | LineTo (#DrW#-0.5),0 | ClosePath 0
Shape3=Rectangle 1.5,(#DrH#+1),(#DrW#-3),2,2 | Fill Color #BarShadow# | StrokeWidth 0
DynamicVariables=1
""")
    for i in range(1, 9):
        out.append(f"""
[DrB{i}]
Meter=String
Group=Drawer
Hidden=1
X=0
Y=0
W=74
H=13
FontFace=Segoe UI
FontSize=6.75
FontWeight=700
FontColor=12,14,20
StringAlign=Left
Padding=5,1,0,0
AntiAlias=1
SolidColor=118,128,142,235
Text=
DynamicVariables=1

[DrL{i}]
Meter=String
Group=Drawer
Hidden=1
X=0
Y=0
FontFace=Segoe UI
FontSize=8.25
FontWeight=600
FontColor=#Text#
StringAlign=Left
AntiAlias=1
StringEffect=Border
FontEffectColor=#Edge#
Text=
DynamicVariables=1
""")

    # ------------------------------------------------------------ dropdown menus (BG opacity, Settings)
    out.append(f"""
; ================================================================ dropdown menus (BG opacity stops / Settings)
; MenuShield covers the whole bar while a menu is open: any click outside the menu closes it, and the
; skin's MouseLeaveAction closes it when the pointer leaves the window. The menu hangs flush under the
; bar like the hover drawers, and the window grows with it (DynamicWindowSize), so it is never clipped.
[MenuShield]
Meter=Image
Group=Menu
Hidden=1
X=0
Y=0
W=#BarW#
H={BH}
SolidColor=0,0,0,1
DynamicVariables=1
LeftMouseUpAction={lua('CloseMenu()')}

[MnBg]
Meter=Shape
Group=Menu
Hidden=1
X=#MnX#
Y={DRAWER_Y}
Shape=Path MnFill | Fill Color #DrawerBg# | StrokeWidth 0
MnFill=0.5,0 | LineTo (#MnW#-0.5),0 | LineTo (#MnW#-0.5),(#MnH#-7) | ArcTo (#MnW#-7.5),#MnH#,7,7 | LineTo 7.5,#MnH# | ArcTo 0.5,(#MnH#-7),7,7 | ClosePath 1
Shape2=Path MnEdge | Fill Color 0,0,0,0 | StrokeWidth 1 | Stroke Color #DrawerStroke#
MnEdge=0.5,0 | LineTo 0.5,(#MnH#-7) | ArcTo 7.5,#MnH#,7,7,0,1 | LineTo (#MnW#-7.5),#MnH# | ArcTo (#MnW#-0.5),(#MnH#-7),7,7,0,1 | LineTo (#MnW#-0.5),0 | ClosePath 0
Shape3=Rectangle 1.5,(#MnH#+1),(#MnW#-3),2,2 | Fill Color #BarShadow# | StrokeWidth 0
DynamicVariables=1
""")
    for i in range(1, MENU_ROWS + 1):
        out.append(f"""
[Mn{i}]
Meter=String
Group=Menu
Hidden=1
X=0
Y=0
W=100
H=15
FontFace=Segoe UI
FontSize=7.5
FontWeight=700
FontColor=#Text#
StringAlign=Left
StringCase=Upper
Padding=8,1,0,0
AntiAlias=1
SolidColor=0,0,0,1
Text=
DynamicVariables=1
LeftMouseUpAction={lua(f'MenuPick({i})')}
MouseOverAction={lua(f'MenuHover({i})')}
MouseLeaveAction={lua('MenuHover(0)')}
""")
    return ''.join(out)


def merge_config(path):
    """Create TopBarConfig.inc when missing; otherwise append only the keys it lacks (saved values kept)."""
    if not path.exists():
        path.write_text(CONFIG.replace('\n', '\r\n'), encoding='utf-16', newline='')
        return [k for k, _ in CONFIG_DEFAULTS]
    raw = path.read_bytes()
    text = raw.decode('utf-16') if raw[:2] in (b'\xff\xfe', b'\xfe\xff') else raw.decode('utf-8', 'replace')
    have = {ln.split('=', 1)[0].strip() for ln in text.splitlines() if '=' in ln and not ln.lstrip().startswith(';')}
    missing = [(k, v) for k, v in CONFIG_DEFAULTS if k not in have]
    if missing:
        if not text.endswith('\n'):
            text += '\r\n'
        text += ''.join(f'{k}={v}\r\n' for k, v in missing)
        path.write_text(text.replace('\r\n', '\n').replace('\n', '\r\n'), encoding='utf-16', newline='')
    return [k for k, _ in missing]


def main():
    top = SKINS / 'TopBar'
    top.mkdir(parents=True, exist_ok=True)
    text = build().replace('\r\n', '\n').replace('\n', '\r\n')
    (top / 'TopBar.ini').write_text(text, encoding='utf-16', newline='')
    added = merge_config(SKINS / '@Resources/TopBarConfig.inc')
    print('wrote', top / 'TopBar.ini', '| config keys added:', ', '.join(added) or 'none')


if __name__ == '__main__':
    main()
