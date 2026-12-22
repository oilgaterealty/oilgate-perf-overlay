-- OilgatePerf V2.8 unified top bar: layout, collapse reflow, theme, BG opacity, PC/Speed health bands,
-- hover drawers, status pills, SYMBOLS/TEXT labels, the far-right control cluster and its dropdowns,
-- and click-to-toggle % <-> original units on every converted AI sub-readout.
-- Plain Lua 5.1, no network. ASCII-only on purpose (glyphs come from skin variables).
-- Persistent toggles live in @Resources\TopBarConfig.inc (written with !WriteKeyValue).
-- V2.4: translucent glass theme, BH 74, drawer joins the bar seamlessly (starts at BH-2, no top stroke).
-- V2.5: pill-free outlined sub-readouts, Grok reset Mid-Right, instant click toggles persisted.
-- V2.6: AUTO theme flicker fix (see applyTheme / Initialize), PILLS ON/OFF, BG 0-100% dropdown,
--       crisp PNG symbols with SYMBOLS/TEXT labels, 2-column control cluster, Settings dropdown.
-- V2.9.1: Claude-to-Grok (any card-to-card) text clearance via CardAdvance; night pill base 150 -> 185 for contrast.
-- V2.9.2: 4-band reset expiry palette retaining existing palette (green > 48h, yellow <= 48h, orange <= 24h,
--         red <= 6h, gray unknown/passed); high-contrast PILLS OFF status inks (SubInk) >= 5.3:1 in Night & Light.
-- V2.9: AI cards are sized from their measured sub-readouts (long reset / dollar text widens its card instead
--       of spilling into the next one); PC PERF and SPEED are placed from their content extents with a tighter
--       SEC_GAP on both sides of each separator; reset countdown pills are colored by time left (ResetBand).

local BH = 74
local DRAWER_Y = BH - 2
local CARD = { Gm = 144, Oa = 85, Cl = 85, Gk = 85 }
local CARD_ORDER = { 'Gm', 'Oa', 'Cl', 'Gk' }
local CARD_SHOW = { Gm = 'ShowGemini', Oa = 'ShowOpenAI', Cl = 'ShowClaude', Gk = 'ShowGrok' }
-- click geometry (matches Build-TopBar.py): hit areas start at HIT_Y; rows are 13 tall from ROW_Y0
local HIT_Y, ROW_Y0, ROW_H = 13, 14, 13
local GM_RING_DX, RING_W, RIGHT_DX = 54, 38, 42
-- converted readout -> persisted flag (1 = original units), default, Pct/Raw stem, display variable, meter
local TOGGLES = {
  Co = { flag = 'RawCo', def = '0', stem = 'GmColab', show = 'GmCoShow', meter = 'GmCoTxt' },
  Fl = { flag = 'RawFl', def = '0', stem = 'GmFlow', show = 'GmFlShow', meter = 'GmFlTxt' },
  Fr = { flag = 'RawFr', def = '0', stem = 'GmFree', show = 'GmFrShow', meter = 'GmFrTxt' },
  GmPd = { flag = 'RawGmPd', def = '1', stem = 'GmPaid', show = 'GmPdShow', meter = 'GmPdTxt' },
  OaApi = { flag = 'RawOaApi', def = '1', stem = 'OaApi', show = 'OaApiShow', meter = 'OaApiTxt' },
  ClApi = { flag = 'RawClApi', def = '1', stem = 'ClApi', show = 'ClApiShow', meter = 'ClApiTxt' },
}
local CARD_GAP, PAD = 7, 6
-- V2.9.1 inter-card clearance: every card's orb glass starts ORB_LEFT px left of its X, and a right-column value
-- (e.g. Claude's '15h 19m' reset) must end at least TEXT_CLEAR px before the NEXT card's first visible pixel.
-- Only applies when a long value would otherwise crowd the next card; short values keep the plain CARD_GAP.
local ORB_LEFT, TEXT_CLEAR = 3, 12
local EDGE_IN = 9   -- keep drawers/menus off the bar's rounded corners so the join stays flush
local PC_W, NET_W, PILL_W = 242, 150, 40
local MAX_ROWS = 8
local BADGE_W, LINE_DX = 78, 90

-- V2.6 sub-readouts (must match Build-TopBar.py SUBS): name, card, x base, dx, align, symbol width, 5h row
local SUB_GAP, SUB_ICON, DUO_W = 2, 9, 20
local SUBS = {
  { 'GmCo', 'Gm', 'GmX', 51, 'Right', SUB_ICON }, { 'GmFl', 'Gm', 'GmX', 51, 'Right', SUB_ICON },
  { 'Gm3p', 'Gm', 'GmX', 51, 'Right', DUO_W },
  { 'GmPd', 'Gm', 'GmX', 95, 'Left', SUB_ICON }, { 'GmRs', 'Gm', 'GmX', 95, 'Left', SUB_ICON },
  { 'GmFr', 'Gm', 'GmX', 95, 'Left', SUB_ICON },
  { 'OaApi', 'Oa', 'OaX', 42, 'Left', SUB_ICON }, { 'OaRs', 'Oa', 'OaX', 42, 'Left', SUB_ICON },
  { 'Oa5h', 'Oa', 'OaX', 42, 'Left', SUB_ICON, true },
  { 'ClApi', 'Cl', 'ClX', 42, 'Left', SUB_ICON }, { 'ClRs', 'Cl', 'ClX', 42, 'Left', SUB_ICON },
  { 'Cl5h', 'Cl', 'ClX', 42, 'Left', SUB_ICON, true },
  { 'GkRs', 'Gk', 'GkX', 42, 'Left', SUB_ICON },
}
local SUB_COL_VAR = {
  GmCo = 'GmColabCol', GmFl = 'GmFlowCol', Gm3p = 'Gm3pCol',
  GmPd = 'GmPaidCol', GmRs = 'GmRsCol', GmFr = 'GmFreeCol',
  OaApi = 'OaApiCol', OaRs = 'OaRsCol', Oa5h = 'Oa5hCol',
  ClApi = 'ClApiCol', ClRs = 'ClRsCol', Cl5h = 'Cl5hCol',
  GkRs = 'GkRsCol',
}
-- ring labels: name, section ('AI' card key / 'PC' / 'NET'), x base, ring center dx, symbol width
local LABELS = {
  { 'Gm', 'Gm', 'GmX', 73, 12 }, { 'Oa', 'Oa', 'OaX', 19, 12 }, { 'Cl', 'Cl', 'ClX', 19, 12 }, { 'Gk', 'Gk', 'GkX', 19, 12 },
  { 'Cpu', 'PC', 'PCX', 29, 12 }, { 'Ram', 'PC', 'PCX', 75, 12 }, { 'Gpu', 'PC', 'PCX', 121, 12 },
  { 'Dsk', 'PC', 'PCX', 167, 12 }, { 'Free', 'PC', 'PCX', 213, 12 },
  { 'Dn', 'NET', 'NETX', 29, 12 }, { 'Up', 'NET', 'NETX', 75, 12 }, { 'Ping', 'NET', 'NETX', 121, 12 },
}
-- control buttons: name, column x var, width var, icon-only
local BUTTONS = {
  { 'Theme', 'DispX', 'DispW' }, { 'Pills', 'DispX', 'DispW' }, { 'BgOp', 'DispX', 'DispW' },
  { 'Fix', 'ActX', 'ActW' }, { 'Spd', 'ActX', 'ActW' },
  { 'Ref', 'ActX', 'HalfW', true }, { 'Set', 'ActX2', 'HalfW', true },
}
local BTN_ICON = 10
-- control cluster widths: SYMBOLS (icons only) vs TEXT (icon + word)
local CTL = { SYMBOLS = { disp = 24, act = 30 }, TEXT = { disp = 62, act = 46 } }
local BG_STOPS = { 0, 10, 25, 50, 75, 100 }
local MENU_ROWS = 6

-- V2.9 section geometry. Visible content of an expanded section relative to its X (orb glass images:
-- first orb at +7, last orb ends at +235 (PC) / +143 (SPEED)). SEC_GAP = clear px on each side of a separator.
local SEC_GAP = 5
local PC_CONTENT, NET_CONTENT = { 7, 235 }, { 7, 143 }

-- V2.9 reset countdown pills: color by time left (existing palette only). Minutes; overridable in TopBarConfig.inc.
local RESET_SUBS = { GmRs = 'GeminiResetShort', OaRs = 'OpenAIResetShort', ClRs = 'ClaudeResetShort', GkRs = 'GrokResetShort' }

local GREEN, YELLOW, ORANGE, RED, GRAY = '56,232,168', '255,190,60', '255,150,40', '255,86,96', '118,128,142'
local SUB_INK_NIGHT = {
  ['56,232,168'] = '56,232,168',
  ['255,190,60'] = '255,196,68',
  ['255,150,40'] = '255,158,56',
  ['255,86,96'] = '255,104,112',
  ['170,120,255'] = '186,142,255',
  ['118,128,142'] = '182,194,210',
  ['150,160,175'] = '194,204,218',
}
local SUB_INK_LIGHT = {
  ['56,232,168'] = '10,116,76',
  ['255,190,60'] = '142,86,0',
  ['255,150,40'] = '166,70,0',
  ['255,86,96'] = '178,26,40',
  ['170,120,255'] = '106,50,186',
  ['118,128,142'] = '64,74,90',
  ['150,160,175'] = '76,86,102',
}

function SubInk(col, light)
  col = tostring(col or GRAY)
  if light then return SUB_INK_LIGHT[col] or '15,23,42' end
  return SUB_INK_NIGHT[col] or '246,250,255'
end
local PLANS = {
  Standard = { tonumber(V('PlanPreset1Down', '100')) or 100, tonumber(V('PlanPreset1Up', '10')) or 10, V('PlanPreset1Label', 'Standard 100/10') },
  Gigabit  = { tonumber(V('PlanPreset2Down', '1000')) or 1000, tonumber(V('PlanPreset2Up', '40')) or 40, V('PlanPreset2Label', 'Gigabit 1000/40') },
}

local cfgPath, counter, lastTheme, cache = nil, 0, nil, {}
local themeChanges, themeInit, lastLight = 0, nil, nil
local applySubColors
local speed = { down = nil, up = nil, ping = nil, at = nil, failed = false }
local menu, menuItems, menuHover = nil, {}, 0

local function V(name, default)
  local v = SKIN:GetVariable(name)
  if v == nil or v == '' then return default end
  return v
end

local function N(name, default)
  return tonumber(V(name, '')) or default
end

local function set(name, value)
  value = tostring(value)
  if cache[name] ~= value then
    cache[name] = value
    SKIN:Bang('!SetVariable', name, value)
  end
end

local function M(name)
  local m = SKIN:GetMeasure(name)
  return m and m:GetValue() or 0
end

local function fmt(v, d)
  return string.format('%.' .. (d or 0) .. 'f', v)
end

local function persist(key, value)
  SKIN:Bang('!SetVariable', key, value)
  SKIN:Bang('!WriteKeyValue', 'Variables', key, value, cfgPath)
end

-- ---------------------------------------------------------------- BG opacity
-- percent -> alpha: 0 = completely clear, 100 = completely solid (same formula as Build-TopBar.py bg_alpha)
function BgAlpha(pct)
  pct = math.max(0, math.min(100, tonumber(pct) or 25))
  return math.floor(pct * 255 / 100 + 0.5)
end

local function bgPct()
  local p = N('BgOpacityPct', 25)
  for _, s in ipairs(BG_STOPS) do if s == p then return p end end
  return 25
end

-- ---------------------------------------------------------------- theme
-- V2.6 AUTO fix. Root cause of the old flicker: the skin refreshes itself every 5 minutes (mFeed
-- FinishAction=[!Refresh]). Initialize() then read mOsLight BEFORE that Registry measure had ever updated
-- (it was declared after this script and had UpdateDivider=5), so it saw 0 = Night, painted Night, and
-- ~10 s later the counter%10 poll read the real value and flipped to Light. Every 5 minutes.
-- Now: mOsLight is declared first, Initialize() forces !UpdateMeasure mOsLight before reading it, the OS
-- value is read every update (cheap; idempotent via the theme key) plus OnChangeAction for instant
-- follow, and a manual LIGHT / NIGHT never consults the registry, so nothing fights an override.
local function osLight()
  local m = SKIN:GetMeasure('mOsLight')
  if not m then return false end
  return m:GetValue() >= 1   -- AppsUseLightTheme: 1 = Light, 0 = Night
end

local THEMES = {
  light = { BarStroke = '255,255,255,190', BarOuter = '0,0,0,50', BarSpec = '255,255,255,200', BarShadow = '0,0,0,18',
            SubFill = '15,23,42,255',
            Text = '14,18,26', Dim = '50,60,76', Edge = '255,255,255,245',
            TrackDeep = '10,20,36,100', TrackRim = '255,255,255,218', TrackIn = '5,12,24,145',
            ArcSpec = '255,255,255,205', GlowA = '74',
            PillBg = '255,255,255,170', PillStroke = '0,0,0,62', PillHi = '255,255,255,225', PillShadow = '0,0,0,45',
            PillBase = '255,255,255,182', PillTintA = '76', PillEdgeA = '235',
            DrawerBg = '242,246,252,225', DrawerStroke = '0,0,0,62', MenuSel = '0,120,190,220',
            LogoTint = '22,26,34', Sep = '0,0,0,45' },
  night = { BarStroke = '255,255,255,70', BarOuter = '0,0,0,64', BarSpec = '255,255,255,70', BarShadow = '0,0,0,26',
            SubFill = '255,255,255,255',
            Text = '246,250,255', Dim = '190,206,224', Edge = '0,0,0,242',
            TrackDeep = '4,9,18,174', TrackRim = '198,224,255,122', TrackIn = '1,5,12,178',
            ArcSpec = '255,255,255,188', GlowA = '86',
            PillBg = '28,36,50,170', PillStroke = '255,255,255,85', PillHi = '255,255,255,135', PillShadow = '0,0,0,90',
            PillBase = '10,14,22,196', PillTintA = '70', PillEdgeA = '210',
            DrawerBg = '14,18,26,215', DrawerStroke = '255,255,255,62', MenuSel = '0,150,210,210',
            LogoTint = '255,255,255', Sep = '255,255,255,45' },
}

-- interior drop-shadow alpha at BG 100% (Light / Night). V2.6.1: the shadow under the glass scales with BG
-- opacity, so BG 0% composites to a completely clear interior (alpha 0) in both themes.
local SHADOW_A = { light = 18, night = 26 }
function ShadowAlpha(light, pct)
  pct = math.max(0, math.min(100, tonumber(pct) or 25))
  return math.floor(SHADOW_A[light and 'light' or 'night'] * pct / 100 + 0.5)
end

-- Keep the well much lighter than the surrounding glass. Match ring_core_alpha in the builder.
function RingCoreAlpha(light, pct)
  pct = math.max(0, math.min(100, tonumber(pct) or 25))
  return math.floor((light and 65 or 45) * pct / 100 + 0.5)
end

-- edge border / specular / separator alpha scales subtly with BG opacity (0 at BG 0% = true borderless float)
function EdgeAlpha(base, pct)
  pct = math.max(0, math.min(100, tonumber(pct) or 25))
  if pct <= 0 then return 0 end
  return math.floor(base * ((pct / 100) ^ 1.5) + 0.5)
end

-- returns the bar fill + border colors for a theme + BG percent: at BG 0% every fill and stroke is 0 (borderless float)
function BarColors(light, pct)
  local p = math.max(0, math.min(100, tonumber(pct) or 25))
  local a = BgAlpha(p)
  local sh = '0,0,0,' .. ShadowAlpha(light, p)
  local alpha = RingCoreAlpha(light, p)
  local core = (light and alpha > 0 and '255,255,255,' or '0,0,0,') .. alpha
  local sw = (p <= 0) and '0' or '1'
  local bo = '0,0,0,' .. EdgeAlpha(light and 50 or 64, p)
  local bs = '255,255,255,' .. EdgeAlpha(light and 190 or 70, p)
  local bsp = '255,255,255,' .. EdgeAlpha(light and 200 or 70, p)
  local sep = (light and '0,0,0,' or '255,255,255,') .. EdgeAlpha(45, p)
  local rimA = EdgeAlpha(light and 235 or 56, p)
  if light then
    return { BarRim = '255,255,255,' .. rimA, BarBg = '242,246,252,' .. a, BarTop = '255,255,255,' .. a, BarBot = '226,232,242,' .. a,
             RingCore = core, BarShadowFill = sh, BarStrokeW = sw, BarOuter = bo, BarStroke = bs, BarSpec = bsp, Sep = sep }
  end
  return { BarRim = '255,255,255,' .. rimA, BarBg = '12,16,24,' .. a, BarTop = '40,50,68,' .. a, BarBot = '6,8,14,' .. a,
           RingCore = core, BarShadowFill = sh, BarStrokeW = sw, BarOuter = bo, BarStroke = bs, BarSpec = bsp, Sep = sep }
end

local function applyTheme()
  local mode = V('ThemeMode', 'Auto')
  local light
  if mode == 'Light' then light = true
  elseif mode == 'Night' then light = false
  else light = osLight() end
  local pct = bgPct()
  local key = mode .. (light and 'L' or 'D') .. pct
  if key == lastTheme then return false end
  if lastLight ~= nil and lastLight ~= light then themeChanges = themeChanges + 1 end
  lastLight = light
  lastTheme = key
  themeInit = themeInit or key
  for k, v in pairs(THEMES[light and 'light' or 'night']) do set(k, v) end
  for k, v in pairs(BarColors(light, pct)) do set(k, v) end
  set('OrbGlassImg', light and 'orb_glass_light.png' or 'orb_glass_night.png')
  set('ThemeLbl', string.upper(mode))
  set('BgLbl', 'BG ' .. pct .. '%')
  return true
end

function OsThemeChanged()
  if applyTheme() then applySubColors(); SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw') end
end

-- ---------------------------------------------------------------- speed (last result from health\speedtest.log)
local function utcToLocal(y, mo, d, h, mi, s)
  local t = os.time({ year = y, month = mo, day = d, hour = h, min = mi, sec = s })
  local now = os.time()
  local offset = os.difftime(now, os.time(os.date('!*t', now)))
  return t + offset
end

function LoadSpeed()
  local f = io.open(SKIN:GetVariable('@') .. 'state\\speedtest.log', 'r')
  speed.failed = false
  if f then
    for line in f:lines() do
      local dn = line:match('"down_mbps":([%d%.]+)')
      if dn then
        speed.down = tonumber(dn)
        speed.up = tonumber(line:match('"up_mbps":([%d%.]+)'))
        speed.ping = tonumber(line:match('"ping_ms":([%d%.]+)'))
        local y, mo, d, h, mi, s = line:match('"at":"(%d+)%-(%d+)%-(%d+)T(%d+):(%d+):(%d+)')
        speed.at = y and utcToLocal(tonumber(y), tonumber(mo), tonumber(d), tonumber(h), tonumber(mi), tonumber(s)) or nil
        speed.failed = false
      elseif line:match('"error"') then
        speed.failed = true
      end
    end
    f:close()
  end
  ApplySpeed()
end

local function speedBand(v, plan)
  if not v then return 'NO TEST', GRAY end
  local r = v / plan
  if r >= 0.8 then return 'ON PLAN', GREEN end
  if r >= 0.5 then return 'BELOW PLAN', ORANGE end
  return 'SLOW', RED
end

local function pingBand(p)
  if not p then return 'NO TEST', GRAY end
  if p >= 100 then return 'HIGH PING', RED end
  if p >= 60 then return 'BELOW PLAN', ORANGE end
  return 'ON PLAN', GREEN
end

function ApplySpeed()
  local plan = PLANS[V('SpeedPlan', 'Standard')] or PLANS.Standard
  set('PlanDown', plan[1]); set('PlanUp', plan[2]); set('PlanTag', plan[1] .. '/' .. plan[2])
  local function fill(v, p) if not v then return 0 end return math.max(0, math.min(100, v / p * 100)) end
  set('SpdDownFill', fmt(fill(speed.down, plan[1]), 1))
  set('SpdUpFill', fmt(fill(speed.up, plan[2]), 1))
  set('SpdPingFill', speed.ping and fmt(math.max(0, math.min(100, 100 - speed.ping / 2)), 1) or 0)
  set('SpdDownTxt', speed.down and fmt(speed.down) or '--')
  set('SpdUpTxt', speed.up and fmt(speed.up) or '--')
  set('SpdPingTxt', speed.ping and fmt(speed.ping) or '--')
  local _, c1 = speedBand(speed.down, plan[1]); set('SpdDownCol', c1)
  local _, c2 = speedBand(speed.up, plan[2]); set('SpdUpCol', c2)
  local _, c3 = pingBand(speed.ping); set('SpdPingCol', c3)
end

-- ---------------------------------------------------------------- reset countdown bands (V2.9)
-- The feed writes compact countdowns (update-ai-usage.py reset_short): '2d 11h', '3h 15m', '26m', '--' when the
-- reset is unknown or already passed, and a leading '~' when the reset time is an estimate. Parts are floored,
-- so the parsed value is the lower bound of the real time left. The text itself is never changed here
-- (the '~' estimate mark stays visible); only the pill / outline color follows the band.
-- Returns band, color, minutes (nil when unknown), estimated flag.
function ResetMinutes(txt)
  txt = tostring(txt or ''):gsub('^%s+', ''):gsub('%s+$', '')
  local est = false
  if txt:sub(1, 1) == '~' then est = true; txt = txt:sub(2) end
  local d, h = txt:match('^(%d+)d%s+(%d+)h$')
  if d then return tonumber(d) * 1440 + tonumber(h) * 60, est end
  local h2, m = txt:match('^(%d+)h%s+(%d+)m$')
  if h2 then return tonumber(h2) * 60 + tonumber(m), est end
  local m2 = txt:match('^(%d+)m$')
  if m2 then return tonumber(m2), est end
  return nil, est
end

function ResetBand(txt)
  local mins, est = ResetMinutes(txt)
  if mins == nil or mins <= 0 then return 'UNKNOWN', GRAY, nil, est end
  if mins <= N('ResetUrgentMin', 360) then return 'URGENT', RED, mins, est end
  if mins <= N('ResetCautionMin', 1440) then return 'CAUTION', ORANGE, mins, est end
  if mins <= N('ResetSoonMin', 2880) then return 'SOON', YELLOW, mins, est end
  return 'NORMAL', GREEN, mins, est
end

local function applyResetColors()
  for sub, var in pairs(RESET_SUBS) do
    local _, col = ResetBand(V(var, '--'))
    set(sub .. 'Col', col)
  end
end

-- ---------------------------------------------------------------- PC health bands
local function loadBand(v, warn, crit)
  if v >= crit then return 'CRITICAL', RED end
  if v >= warn then return 'HIGH', ORANGE end
  if v >= warn - 15 then return 'WARM', GREEN end
  return 'NORMAL', GREEN
end

local function freeBand(v)
  if v < N('FreeCrit', 5) then return 'CRITICAL', RED end
  if v < N('FreeWarn', 10) then return 'LOW SPACE', ORANGE end
  return 'HEALTHY', GREEN
end

local pc = {}
local function readPC()
  pc.cpu = M('mCPUAvg'); pc.ram = M('mRamPct'); pc.gpu = M('mGpu'); pc.disk = M('mDiskBusy'); pc.free = M('mFreePct')
  pc.ramUsed = M('mRamUsed') / 1073741824; pc.ramTotal = M('mRamTotal') / 1073741824
  pc.freeGB = M('mDiskFree') / 1073741824; pc.totalGB = M('mDiskTotal') / 1073741824
  local b
  b, pc.cpuCol = loadBand(pc.cpu, N('CpuWarn', 65), N('CpuCrit', 85)); pc.cpuB = b
  b, pc.ramCol = loadBand(pc.ram, N('RamWarn', 80), N('RamCrit', 90)); pc.ramB = b
  b, pc.gpuCol = loadBand(pc.gpu, N('GpuWarn', 75), N('GpuCrit', 90)); pc.gpuB = b
  b, pc.diskCol = loadBand(pc.disk, N('DiskWarn', 50), N('DiskCrit', 80)); pc.diskB = b
  b, pc.freeCol = freeBand(pc.free); pc.freeB = b
  set('CpuCol', pc.cpuCol); set('RamCol', pc.ramCol); set('GpuCol', pc.gpuCol); set('DskCol', pc.diskCol); set('FreeCol', pc.freeCol)
end

local function writeState()
  local f = io.open(SKIN:GetVariable('@') .. 'state\\topbar-state.json', 'w')
  if not f then return end
  local plan = PLANS[V('SpeedPlan', 'Standard')] or PLANS.Standard
  f:write(string.format('{"at":%d,"cpu_pct":%.1f,"ram_pct":%.1f,"gpu_pct":%.1f,"disk_busy_pct":%.1f,'
    .. '"c_free_pct":%.1f,"c_free_gb":%.1f,"c_total_gb":%.1f,"cpu_band":"%s","ram_band":"%s","gpu_band":"%s",'
    .. '"disk_band":"%s","c_free_band":"%s","speed_plan":"%s","plan_down_mbps":%d,"plan_up_mbps":%d,'
    .. '"down_mbps":%s,"up_mbps":%s,"ping_ms":%s,"speed_at":%s,"theme":"%s","theme_mode":"%s","os_light":%d,'
    .. '"theme_init":"%s","theme_changes":%d,"pills":%s,"label_mode":"%s","bg_pct":%d,"bg_alpha":%d,"version":"2.9.2"}\n',
    os.time(), pc.cpu or 0, pc.ram or 0, pc.gpu or 0, pc.disk or 0, pc.free or 0, pc.freeGB or 0, pc.totalGB or 0,
    pc.cpuB or '', pc.ramB or '', pc.gpuB or '', pc.diskB or '', pc.freeB or '', V('SpeedPlan', 'Standard'),
    plan[1], plan[2], speed.down or 'null', speed.up or 'null', speed.ping or 'null', speed.at or 'null',
    lastTheme or '', V('ThemeMode', 'Auto'), osLight() and 1 or 0, themeInit or '', themeChanges,
    V('ShowPills', '1') == '0' and 'false' or 'true', V('LabelMode', 'SYMBOLS'), bgPct(), BgAlpha(bgPct())))
  f:close()
end

-- ---------------------------------------------------------------- visibility helpers
local function labelMode()
  return V('LabelMode', 'SYMBOLS') == 'TEXT' and 'TEXT' or 'SYMBOLS'
end

local function pillsOn()
  return V('ShowPills', '1') ~= '0'
end

local function cardVisible(card)
  if V('CollapseAI', '0') == '1' then return false end
  return V(CARD_SHOW[card], '1') ~= '0'
end

local function sectionVisible(sec)
  if sec == 'PC' then return V('CollapsePC', '0') ~= '1' end
  if sec == 'NET' then return V('CollapseNet', '0') ~= '1' end
  return cardVisible(sec)
end

local function subVisible(s)
  if not cardVisible(s[2]) then return false end
  if s[7] and V(s[2] .. 'Has5h', '1') == '0' then return false end
  return true
end

local function showMeter(name, on) SKIN:Bang(on and '!ShowMeter' or '!HideMeter', name) end

-- PILLS ON: show each visible pill, drop the text border, use SubFill on status-tinted capsule.
-- PILLS OFF: hide pills, draw theme-calibrated high-contrast status ink (SubInk) with crisp #Edge# halo (>= 5.3:1).
applySubColors = function()
  local on = pillsOn()
  local light = (lastLight == true)
  for _, s in ipairs(SUBS) do
    local name = s[1]
    local colVar = SUB_COL_VAR[name]
    if on then
      SKIN:Bang('!SetOption', name .. 'Txt', 'FontColor', '#SubFill#')
      SKIN:Bang('!SetOption', name .. 'Txt', 'FontEffectColor', '#' .. colVar .. '#')
    else
      SKIN:Bang('!SetOption', name .. 'Txt', 'FontColor', SubInk(V(colVar, GRAY), light))
      SKIN:Bang('!SetOption', name .. 'Txt', 'FontEffectColor', '#Edge#')
    end
  end
end

local function applyPills()
  local on = pillsOn()
  for _, s in ipairs(SUBS) do
    local vis = subVisible(s)
    showMeter(s[1] .. 'Pill', on and vis)
    SKIN:Bang('!SetOption', s[1] .. 'Txt', 'StringEffect', on and 'None' or 'Border')
  end
  applySubColors()
  set('PillsLbl', on and 'PILLS ON' or 'PILLS OFF')
end

-- size each pill around symbol + value, and park the right-aligned column's symbols left of their text
local function layoutSubs()
  for _, s in ipairs(SUBS) do
    local name, base, dx, align, iw = s[1], s[3], s[4], s[5], s[6]
    local m = SKIN:GetMeter(name .. 'Txt')
    if m then
      local tx, tw = m:GetX(), m:GetW()
      local ix
      if align == 'Right' then
        ix = tx - SUB_GAP - iw
        set(name .. 'IX', ix)
      else
        ix = N(base, 0) + dx
      end
      set(name .. 'PX', ix - 3)
      set(name .. 'PW', math.max(0, tx + tw - ix + 6))
    end
  end
end

-- SYMBOLS: symbol centered under the ring, word hidden. TEXT: symbol + 2px gap + word, centered together.
local function layoutLabels()
  local textMode = labelMode() == 'TEXT'
  for _, l in ipairs(LABELS) do
    local name, sec, base, c, iw = l[1], l[2], l[3], l[4], l[5]
    local center = N(base, 0) + c
    local vis = sectionVisible(sec)
    showMeter(name .. 'Lbl', textMode and vis)
    local ix
    if textMode then
      local m = SKIN:GetMeter(name .. 'Lbl')
      local w = m and m:GetW() or 0
      if w <= 0 then w = 34 end
      ix = math.floor(center - (iw + 2 + w) / 2 + 0.5)
      if CARD[sec] then ix = math.max(N(base, 0) + 1 - CARD_GAP, ix) end
    else
      ix = math.floor(center - iw / 2 + 0.5)
    end
    set(name .. 'LIX', ix)
    set(name .. 'LTX', ix + iw + 2)
  end
end

-- control cluster: symbol centered (SYMBOLS / icon-only) or symbol + word centered (TEXT)
local function layoutButtons()
  local textMode = labelMode() == 'TEXT'
  for _, b in ipairs(BUTTONS) do
    local name, xv, wv, iconOnly = b[1], b[2], b[3], b[4]
    local x, w = N(xv, 0), N(wv, 24)
    local ix
    if iconOnly or not textMode then
      ix = x + math.floor((w - BTN_ICON) / 2)
    else
      local m = SKIN:GetMeter(name .. 'Txt')
      local tw = m and m:GetW() or 0
      if tw <= 0 then tw = 24 end
      ix = x + math.floor((w - (BTN_ICON + 3 + tw)) / 2)
    end
    set(name .. 'IX', ix)
    set(name .. 'TX', ix + BTN_ICON + 3)
    if not iconOnly then showMeter(name .. 'Txt', textMode) end
  end
end

-- ---------------------------------------------------------------- layout / collapse reflow
local function showGroup(g, on) SKIN:Bang(on and '!ShowMeterGroup' or '!HideMeterGroup', g) end

-- V2.9 measured card extent, relative to the card X: lo <= 0 (Gemini's right-aligned left column may reach
-- past the card's left edge), hi >= CARD width (a long right-column value widens the card). Pill padding (3 px)
-- is included whether pills are on or off, so toggling pills never moves anything.
-- Third result (V2.9.1): tail = right edge of the card's last right-column glyph (0 when none), relative to X.
function CardVisRight(c)
  local visHi = (c == 'Gm' and GM_RING_DX or 0) + 41
  for _, s in ipairs(SUBS) do
    if s[2] == c and subVisible(s) and s[5] ~= 'Right' then
      local m = SKIN:GetMeter(s[1] .. 'Txt')
      local tw = m and m:GetW() or 0
      if tw > 0 then visHi = math.max(visHi, s[4] + s[6] + SUB_GAP + tw + 3) end
    end
  end
  for _, l in ipairs(LABELS) do
    if l[2] == c then
      if labelMode() == 'TEXT' then
        local m = SKIN:GetMeter(l[1] .. 'Lbl')
        local w = m and m:GetW() or 0
        if w > 0 then visHi = math.max(visHi, l[4] + math.ceil((l[5] + 2 + w) / 2)) end
      else
        visHi = math.max(visHi, l[4] + math.ceil(l[5] / 2))
      end
    end
  end
  return visHi
end

function CardExtent(c)
  local lo, hi, tail = 0, CARD[c], 0
  for _, s in ipairs(SUBS) do
    if s[2] == c and subVisible(s) then
      local m = SKIN:GetMeter(s[1] .. 'Txt')
      local tw = m and m:GetW() or 0
      if tw > 0 then
        if s[5] == 'Right' then
          lo = math.min(lo, s[4] - tw - SUB_GAP - s[6] - 3)
        else
          hi = math.max(hi, s[4] + s[6] + SUB_GAP + tw + 3)
          tail = math.max(tail, s[4] + s[6] + SUB_GAP + tw)
        end
      end
    end
  end
  if labelMode() == 'TEXT' then
    for _, l in ipairs(LABELS) do
      if l[2] == c then
        local m = SKIN:GetMeter(l[1] .. 'Lbl')
        local w = m and m:GetW() or 0
        if w > 0 then hi = math.max(hi, l[4] + math.ceil((l[5] + 2 + w) / 2)) end
      end
    end
  end
  return lo, hi, tail
end

-- V2.9.1: X advance from a card (extent hi, glyph tail) to the next card (extent lo_next). Normally
-- hi + CARD_GAP; widened only as far as needed so the tail glyph keeps TEXT_CLEAR px before the next card's
-- leftmost visible pixel (its orb glass at -ORB_LEFT, or a left column reaching further).
function CardAdvance(hi, tail, loNext)
  local leftVis = math.min(loNext or 0, -ORB_LEFT)
  return math.max(hi + CARD_GAP, tail + TEXT_CLEAR - leftVis + (loNext or 0))
end

local extentKey = ''
local function extentsNow()
  local parts = {}
  for _, c in ipairs(CARD_ORDER) do
    if cardVisible(c) then
      local lo, hi, tail = CardExtent(c)
      local visHi = CardVisRight(c)
      parts[#parts + 1] = c .. lo .. ':' .. hi .. ':' .. tail .. ':' .. visHi
    end
  end
  return table.concat(parts, ',')
end

function Relayout()
  local x = 0
  -- AI USAGE
  set('AIX', x)
  local aiW
  if V('CollapseAI', '0') == '1' then
    showGroup('AI', false); showGroup('AIPill', true)
    aiW = PILL_W + 8
  else
    showGroup('AIPill', false); showGroup('AI', true)
    for _, c in ipairs(CARD_ORDER) do
      if V(CARD_SHOW[c], '1') == '0' then showGroup(c, false) end
    end
    if V('OaHas5h', '1') == '0' then showGroup('Oa5h', false) end
    if V('ClHas5h', '1') == '0' then showGroup('Cl5h', false) end
    -- measure the current texts before placing the cards (string widths do not depend on X)
    applyPills(); layoutLabels()
    SKIN:Bang('!UpdateMeterGroup', 'AI')
    local vis = {}
    for _, c in ipairs(CARD_ORDER) do
      if V(CARD_SHOW[c], '1') ~= '0' then
        local lo, hi, tail = CardExtent(c)
        vis[#vis + 1] = { c, lo, hi, tail, CardVisRight(c) }
      end
    end
    local cx = x + PAD
    local right = x + PAD
    for i, e in ipairs(vis) do
      local cardX = cx - e[2]
      set(e[1] .. 'X', cardX)
      local nxt = vis[i + 1]
      if nxt then
        right = cardX + e[3]
        local adv = CardAdvance(e[3], e[4], nxt[2])
        set(e[1] .. 'HitW', math.min(e[3], adv))
        cx = cardX + adv
      else
        right = cardX + e[5]
        set(e[1] .. 'HitW', e[5])
      end
    end
    extentKey = extentsNow()
    aiW = math.max(right - x + SEC_GAP, 96)
  end
  set('AIW', aiW); x = x + aiW
  set('Sep1X', x); x = x + 1
  -- PC PERF: first orb SEC_GAP px after the separator, next separator SEC_GAP px after the last orb
  local pcW
  if V('CollapsePC', '0') == '1' then
    showGroup('PC', false); showGroup('PCPill', true)
    set('PCX', x); pcW = PILL_W + 8
  else
    showGroup('PCPill', false); showGroup('PC', true)
    local px = x + SEC_GAP - PC_CONTENT[1]
    set('PCX', px)
    pcW = PC_CONTENT[2] + SEC_GAP
    x = px
  end
  set('PCW', pcW); x = x + pcW
  set('Sep2X', x); x = x + 1
  -- SPEED
  local netW
  if V('CollapseNet', '0') == '1' then
    showGroup('NET', false); showGroup('NETPill', true)
    set('NETX', x); netW = PILL_W + 8
  else
    showGroup('NETPill', false); showGroup('NET', true)
    local nx = x + SEC_GAP - NET_CONTENT[1]
    set('NETX', nx)
    netW = NET_CONTENT[2] + SEC_GAP
    x = nx
  end
  set('NETW', netW); x = x + netW
  set('Sep3X', x); x = x + 1
  -- controls: display column | action column (far right edge)
  local cw = CTL[labelMode()]
  set('CTLX', x)
  set('DispX', x + 4); set('DispW', cw.disp)
  local ax = x + 4 + cw.disp + 4
  local half = math.floor((cw.act - 2) / 2)
  set('ActX', ax); set('ActW', cw.act); set('HalfW', half); set('ActX2', ax + cw.act - half)
  x = ax + cw.act + 6
  set('BarW', x)
  applyPills()
  layoutLabels()
  layoutButtons()
  SKIN:Bang('!UpdateMeter', '*')
  layoutSubs()
  SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

-- ---------------------------------------------------------------- toggles (persisted)
function Toggle(key)
  persist(key, V(key, (key == 'ShowPills' or key:sub(1, 4) == 'Show') and '1' or '0') == '1' and '0' or '1')
  Drawer('')
  Relayout()
end

function ToggleLabels()
  persist('LabelMode', labelMode() == 'TEXT' and 'SYMBOLS' or 'TEXT')
  Drawer('')
  Relayout()
end

function CycleTheme()
  local nxt = { Auto = 'Light', Light = 'Night', Night = 'Auto' }
  persist('ThemeMode', nxt[V('ThemeMode', 'Auto')] or 'Auto')
  applyTheme()
  applySubColors()
  SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

function SetBg(pct)
  pct = tonumber(pct) or 25
  persist('BgOpacityPct', tostring(pct))
  applyTheme()
  SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

local function nextBg()
  local p = bgPct()
  for i, s in ipairs(BG_STOPS) do
    if s == p then return BG_STOPS[i % #BG_STOPS + 1] end
  end
  return 25
end

function SwitchPlan()
  persist('SpeedPlan', V('SpeedPlan', 'Standard') == 'Standard' and 'Gigabit' or 'Standard')
  ApplySpeed()
  SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

function Busy(name)
  SKIN:Bang('!SetOption', name .. 'Ico', 'ImageTint', ORANGE)
  SKIN:Bang('!UpdateMeter', name .. 'Ico'); SKIN:Bang('!Redraw')
end

function HoverBtn(name, on)
  local col = '0,0,0,0'
  if tonumber(on) == 1 then
    col = (V('LogoTint', '255,255,255') == '255,255,255') and '255,255,255,44' or '0,0,0,32'
  end
  set(name .. 'Hover', col)
  SKIN:Bang('!UpdateMeter', name .. 'Bg')
  SKIN:Bang('!Redraw')
end

-- ---------------------------------------------------------------- dropdown menus (BG opacity, Settings)
local function menuRows(which)
  local rows = {}
  if which == 'Bg' then
    local cur = bgPct()
    local note = { [0] = '  clear', [25] = '  default', [100] = '  solid' }
    for _, s in ipairs(BG_STOPS) do
      table.insert(rows, { text = s .. '%' .. (note[s] or ''), sel = (s == cur),
                           act = function() SetBg(s); return 'close' end })
    end
  elseif which == 'Set' then
    local dot = V('Dot', ' - ')
    local plan = PLANS[V('SpeedPlan', 'Standard')] or PLANS.Standard
    rows = {
      { text = 'Labels' .. dot .. labelMode(), act = function() ToggleLabels() end },
      { text = 'Pills' .. dot .. (pillsOn() and 'ON' or 'OFF'), act = function() Toggle('ShowPills') end },
      { text = 'Theme' .. dot .. string.upper(V('ThemeMode', 'Auto')), act = function() CycleTheme() end },
      { text = 'BG opacity' .. dot .. bgPct() .. '%', act = function() SetBg(nextBg()) end },
      { text = 'Grok card' .. dot .. (V('ShowGrok', '1') ~= '0' and 'ON' or 'OFF'), act = function() Toggle('ShowGrok') end },
      { text = 'ISP' .. dot .. plan[3], act = function() SwitchPlan() end },
    }
  end
  return rows
end

local function renderMenu()
  if not menu then return end
  menuItems = menuRows(menu)
  local hl = V('Text', '246,250,255')
  local hoverCol = (V('LogoTint', '255,255,255') == '255,255,255') and '255,255,255,38' or '0,0,0,28'
  local maxW = 0
  for i = 1, MENU_ROWS do
    local r = menuItems[i]
    local mn = 'Mn' .. i
    if r then
      -- V2.6.1: a hidden meter reports W=0, so show the row BEFORE measuring it (first open used to
      -- measure every row as 0 and size the panel at its 96 px floor, clipping the ISP row until hover)
      SKIN:Bang('!SetOption', mn, 'Text', r.text)
      SKIN:Bang('!SetOption', mn, 'W', '')
      SKIN:Bang('!ShowMeter', mn)
      SKIN:Bang('!UpdateMeter', mn)
      local m = SKIN:GetMeter(mn)
      if m and m:GetW() > maxW then maxW = m:GetW() end
    end
  end
  -- anchor: right-aligned under its button, kept on the bar's straight bottom edge
  local ax, aw
  if menu == 'Bg' then ax, aw = N('DispX', 0), N('DispW', 24) else ax, aw = N('ActX', 0), N('ActW', 30) end
  local w = math.max(maxW + 18, aw + 8, 96)
  local barW = N('BarW', 0)
  local mx = math.max(EDGE_IN, math.min(ax + aw - w, barW - EDGE_IN - w))
  for i = 1, MENU_ROWS do
    local r = menuItems[i]
    local mn = 'Mn' .. i
    if r then
      SKIN:Bang('!SetOption', mn, 'X', mx + 4)
      SKIN:Bang('!SetOption', mn, 'Y', DRAWER_Y + 4 + (i - 1) * 16)
      SKIN:Bang('!SetOption', mn, 'W', w - 16)
      if r.sel then
        SKIN:Bang('!SetOption', mn, 'SolidColor', V('MenuSel', '0,150,210,210'))
        SKIN:Bang('!SetOption', mn, 'FontColor', '255,255,255')
      else
        SKIN:Bang('!SetOption', mn, 'SolidColor', (menuHover == i) and hoverCol or '0,0,0,1')
        SKIN:Bang('!SetOption', mn, 'FontColor', hl)
      end
      SKIN:Bang('!ShowMeter', mn)
    else
      SKIN:Bang('!HideMeter', mn)
    end
  end
  set('MnX', mx); set('MnW', w); set('MnH', 8 + #menuItems * 16)
  SKIN:Bang('!ShowMeter', 'MenuShield'); SKIN:Bang('!ShowMeter', 'MnBg')
  SKIN:Bang('!UpdateMeterGroup', 'Menu'); SKIN:Bang('!Redraw')
end

function OpenMenu(which)
  if menu == which then CloseMenu(); return end
  Drawer('')
  menu, menuHover = which, 0
  renderMenu()
end

function CloseMenu()
  if not menu then return end
  menu, menuItems, menuHover = nil, {}, 0
  SKIN:Bang('!HideMeterGroup', 'Menu')
  SKIN:Bang('!UpdateMeterGroup', 'Menu'); SKIN:Bang('!Redraw')
end

function MenuPick(i)
  local r = menuItems[tonumber(i) or 0]
  if not r then return end
  local keep = menu
  local res = r.act()
  if res == 'close' then CloseMenu() return end
  menu = keep
  renderMenu()
end

function MenuHover(i)
  i = tonumber(i) or 0
  if not menu or menuHover == i then return end
  menuHover = i
  renderMenu()
end

function MenuOpen()
  return menu or ''
end

-- ---------------------------------------------------------------- hover drawers
local function aiRows(ids)
  local rows = {}
  for _, id in ipairs(ids) do
    table.insert(rows, { V(id .. 'Badge', 'STALE'), V(id .. 'BCol', GRAY), V(id .. 'Line', id .. ' no reading') })
  end
  return rows
end

local function rowsFor(key)
  local dot = V('Dot', ' - ')
  if key == 'Gm' then return aiRows({ 'GmW', 'GmCo', 'GmFl', 'Gm3p', 'GmPd', 'GmFr' }), 'GmX' end
  if key == 'Oa' then
    local ids = { 'OaW' }
    if V('OaHas5h', '1') == '1' then table.insert(ids, 'Oa5') end
    table.insert(ids, 'OaApi')
    return aiRows(ids), 'OaX'
  end
  if key == 'Cl' then
    local ids = { 'ClW' }
    if V('ClHas5h', '1') == '1' then table.insert(ids, 'Cl5') end
    table.insert(ids, 'ClApi')
    return aiRows(ids), 'ClX'
  end
  if key == 'Gk' then return aiRows({ 'GkW' }), 'GkX' end
  if key == 'PC' then
    readPC()
    return {
      { pc.cpuB, pc.cpuCol, 'CPU  ' .. fmt(pc.cpu) .. '% busy' .. dot .. '15-second average' },
      { pc.ramB, pc.ramCol, 'RAM  ' .. fmt(pc.ram) .. '% in use' .. dot .. fmt(pc.ramUsed, 1) .. ' of ' .. fmt(pc.ramTotal, 1) .. ' GB' },
      { pc.gpuB, pc.gpuCol, 'GPU  ' .. fmt(pc.gpu) .. '% busy' .. dot .. 'RTX A2000' },
      { pc.diskB, pc.diskCol, 'Disk  ' .. fmt(pc.disk) .. '% busy' .. dot .. 'C: drive reads and writes' },
      { pc.freeB, pc.freeCol, 'C: free  ' .. fmt(pc.free) .. '%' .. dot .. fmt(pc.freeGB) .. ' GB free of ' .. fmt(pc.totalGB) .. ' GB' },
    }, 'PCX'
  end
  if key == 'NET' then
    local plan = PLANS[V('SpeedPlan', 'Standard')] or PLANS.Standard
    local b1, c1 = speedBand(speed.down, plan[1])
    local b2, c2 = speedBand(speed.up, plan[2])
    local b3, c3 = pingBand(speed.ping)
    local when = speed.at and os.date('%a %m/%d %H:%M', speed.at) or 'never'
    local function pct(v, p) return v and (' (' .. fmt(v / p * 100) .. '% of plan)') or '' end
    return {
      { b1, c1, 'Download  ' .. (speed.down and fmt(speed.down, 1) or '--') .. ' Mbps' .. dot .. 'plan ' .. plan[1] .. pct(speed.down, plan[1]) },
      { b2, c2, 'Upload  ' .. (speed.up and fmt(speed.up, 1) or '--') .. ' Mbps' .. dot .. 'plan ' .. plan[2] .. pct(speed.up, plan[2]) },
      { b3, c3, 'Ping  ' .. (speed.ping and fmt(speed.ping) or '--') .. ' ms' .. dot .. 'under 60 ms is ideal' },
      { '', GRAY, plan[3] .. dot .. 'last test ' .. when .. (speed.failed and (dot .. 'newest test failed') or '') .. dot .. 'SPD (far right) runs a new test' },
    }, 'NETX'
  end
  if key == 'Ref' then return { { '', GRAY, 'Refresh: reloads AI usage and PC meters now (no speed test)' } }, 'CTLX' end
  if key == 'Theme' then
    local mode = V('ThemeMode', 'Auto')
    local now = (mode == 'Auto') and (dot .. 'Windows is ' .. (osLight() and 'Light' or 'Night') .. ' now') or ''
    return { { '', GRAY, 'Theme ' .. string.upper(mode) .. dot .. 'click: Auto, Light, Night' .. dot .. 'Auto follows Windows' .. now } }, 'CTLX'
  end
  if key == 'Pills' then return { { '', GRAY, 'Pills ' .. (pillsOn() and 'ON' or 'OFF') .. dot .. 'click: status-colored pill boxes on / off' } }, 'CTLX' end
  if key == 'BgOp' then return { { '', GRAY, 'Background ' .. bgPct() .. '%' .. dot .. 'click: pick 0% (clear) to 100% (solid)' } }, 'CTLX' end
  if key == 'Set' then return { { '', GRAY, 'Settings: labels, pills, theme, background, Grok card, ISP plan' } }, 'CTLX' end
  if key == 'Fix' then return { { '', GRAY, 'FIX: sends AI usage, PC and Wi-Fi/speed state to the agent Jev picks' }, { '', GRAY, 'OK = sent' .. dot .. 'RUN = one is already working' .. dot .. 'ERR = see fix-requests log' } }, 'CTLX' end
  if key == 'Spd' then return { { '', GRAY, 'SPD: runs an internet speed test now (about 20 seconds)' .. dot .. 'plan in Settings' } }, 'CTLX' end
  if key == 'Col' then return { { '', GRAY, 'Collapse this section to a small pill' .. dot .. 'click the pill to bring it back' } }, nil end
  return nil, nil
end

function Drawer(key, anchor)
  if key == nil or key == '' then
    SKIN:Bang('!HideMeterGroup', 'Drawer')
    SKIN:Bang('!UpdateMeterGroup', 'Drawer'); SKIN:Bang('!Redraw')
    return
  end
  if menu then return end   -- an open dropdown owns the space under the bar
  local rows, xvar = rowsFor(key)
  if not rows then return end
  local x0 = N(anchor or xvar or 'AIX', 0)
  local y0 = DRAWER_Y + 6
  local barW = N('BarW', 0)
  local anyBadge = false
  for _, r in ipairs(rows) do if r[1] ~= '' then anyBadge = true end end
  local lineDx = anyBadge and LINE_DX or 10
  for i = 1, MAX_ROWS do
    local b, l = 'DrB' .. i, 'DrL' .. i
    local r = rows[i]
    if r then
      local y = y0 + (i - 1) * 16
      SKIN:Bang('!SetOption', l, 'Text', r[3])
      SKIN:Bang('!SetOption', l, 'ClipString', '0')
      SKIN:Bang('!SetOption', l, 'W', '')
      SKIN:Bang('!SetOption', l, 'X', x0 + lineDx)
      SKIN:Bang('!SetOption', l, 'Y', y)
      SKIN:Bang('!ShowMeter', l)
      if r[1] ~= '' then
        SKIN:Bang('!SetOption', b, 'Text', r[1])
        SKIN:Bang('!SetOption', b, 'SolidColor', r[2] .. ',235')
        SKIN:Bang('!SetOption', b, 'X', x0 + 8)
        SKIN:Bang('!SetOption', b, 'Y', y)
        SKIN:Bang('!ShowMeter', b)
      else
        SKIN:Bang('!HideMeter', b)
      end
    else
      SKIN:Bang('!HideMeter', b); SKIN:Bang('!HideMeter', l)
    end
  end
  SKIN:Bang('!UpdateMeterGroup', 'Drawer')
  local maxW = 0
  for i = 1, math.min(#rows, MAX_ROWS) do
    local m = SKIN:GetMeter('DrL' .. i)
    if m and m:GetW() > maxW then maxW = m:GetW() end
  end
  local n = math.min(#rows, MAX_ROWS)
  local w = lineDx + maxW + 10
  -- V2.6.1: never wider than the bar's straight bottom edge. When every section is collapsed the bar is
  -- only ~215-269 px, so long lines word-wrap (ClipString=2, fixed W, auto height) and the drawer grows down.
  local avail = barW - 2 * EDGE_IN
  local h1 = 0
  for i = 1, n do
    local m = SKIN:GetMeter('DrL' .. i)
    local h = m and m.GetH and m:GetH() or 0
    if h > h1 then h1 = h end
  end
  if h1 <= 0 then h1 = 14 end
  if barW > 0 and w > avail then
    local tw = math.max(40, avail - lineDx - 10)
    for i = 1, n do
      SKIN:Bang('!SetOption', 'DrL' .. i, 'ClipString', '2')
      SKIN:Bang('!SetOption', 'DrL' .. i, 'W', tw)
    end
    SKIN:Bang('!UpdateMeterGroup', 'Drawer')
    w = lineDx + tw + 10
  end
  -- stack rows by their real (possibly wrapped) height; one-line rows keep the 16 px rhythm
  local y = y0
  for i = 1, n do
    local m = SKIN:GetMeter('DrL' .. i)
    local h = m and m.GetH and m:GetH() or h1
    local lines = math.max(1, math.floor(h / h1 + 0.5))
    SKIN:Bang('!SetOption', 'DrL' .. i, 'Y', y)
    SKIN:Bang('!SetOption', 'DrB' .. i, 'Y', y)
    y = y + 16 + (lines - 1) * h1
  end
  -- keep the drawer on the bar's straight bottom edge (off the rounded corners) so the join is seamless
  local nx = math.max(EDGE_IN, math.min(x0, barW - EDGE_IN - w))
  if nx < EDGE_IN then nx = EDGE_IN end
  if nx ~= x0 then
    x0 = nx
    for i = 1, n do
      SKIN:Bang('!SetOption', 'DrL' .. i, 'X', x0 + lineDx)
      SKIN:Bang('!SetOption', 'DrB' .. i, 'X', x0 + 8)
    end
  end
  set('DrX', x0); set('DrW', w); set('DrH', 12 + (y - y0))
  SKIN:Bang('!ShowMeter', 'DrBg')
  SKIN:Bang('!UpdateMeterGroup', 'Drawer'); SKIN:Bang('!Redraw')
end

-- ---------------------------------------------------------------- click-to-toggle % <-> original units
-- V2.6: the CO / FL / FR / 3P letter prefixes are replaced by PNG symbols, so they are stripped here.
-- Only the four known tags are stripped, so a bare value such as '40 CU' or '12 left' is never eaten.
local TAGS = { CO = true, FL = true, FR = true, ['3P'] = true }
function StripTag(v)
  v = tostring(v or '')
  local tag = v:sub(1, 2)
  if TAGS[tag] and v:sub(3, 3) == ' ' then return v:sub(4) end
  return v
end

local function applyToggles()
  for _, t in pairs(TOGGLES) do
    local raw = V(t.flag, t.def) == '1'
    local fallback = V(t.stem .. 'Txt', '--')
    set(t.show, StripTag(V(t.stem .. (raw and 'Raw' or 'Pct'), fallback)))
  end
  set('Gm3pShow', StripTag(V('Gm3pTxt', '--')))
end

function ToggleRaw(key)
  local t = TOGGLES[key]
  if not t then return end
  persist(t.flag, V(t.flag, t.def) == '1' and '0' or '1')
  applyToggles()
  -- V2.9: a longer / shorter value can change its card's measured width: reflow the whole bar at once
  SKIN:Bang('!UpdateMeter', t.meter)
  if extentsNow() ~= extentKey then Relayout() return end
  -- V2.6.1: measure the new value, then move its symbol + pill BEFORE the redraw, so the very first frame
  -- keeps the 2 px symbol gap and the pill still wraps the value (no wait for the next 1 s Update)
  SKIN:Bang('!UpdateMeter', t.meter)
  layoutSubs()
  local sub = t.meter:sub(1, -4)
  SKIN:Bang('!UpdateMeter', sub .. 'Ico'); SKIN:Bang('!UpdateMeter', sub .. 'Pill')
  SKIN:Bang('!UpdateMeter', t.meter); SKIN:Bang('!Redraw')
end

-- $MouseX$/$MouseY$ are relative to the card's hit area (Y starts at HIT_Y): map to column + row.
function Click(card, mx, my)
  mx = tonumber(mx) or -1
  local y = (tonumber(my) or -100) + HIT_Y
  local row = math.floor((y - ROW_Y0) / ROW_H) + 1
  if row < 1 or row > 3 then return end
  local key
  if card == 'Gm' then
    if mx < GM_RING_DX then key = ({ 'Co', 'Fl' })[row]
    elseif mx >= GM_RING_DX + RING_W then key = ({ 'GmPd', nil, 'Fr' })[row] end
  elseif card == 'Oa' or card == 'Cl' then
    if mx >= RIGHT_DX - 3 and row == 1 then key = card .. 'Api' end
  end
  if key then ToggleRaw(key) end
end

-- ---------------------------------------------------------------- lifecycle
function Initialize()
  cfgPath = SKIN:GetVariable('@') .. 'TopBarConfig.inc'
  -- theme fix: read the real Windows value before the first paint (mOsLight is declared before mLayout)
  SKIN:Bang('!UpdateMeasure', 'mOsLight')
  applyTheme()
  applyToggles()
  applyResetColors()
  LoadSpeed()
  Relayout()
end

function Update()
  counter = counter + 1
  local thChanged = applyTheme()
  applyToggles()
  applyResetColors()
  applySubColors()
  if thChanged then SKIN:Bang('!UpdateMeter', '*') end
  if V('CollapseAI', '0') ~= '1' and extentsNow() ~= extentKey then Relayout() end
  readPC()
  layoutLabels()
  layoutButtons()
  layoutSubs()
  if counter % 30 == 2 then writeState() end
  return counter
end
