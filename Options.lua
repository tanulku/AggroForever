-- AggroForever - Settings window (/aggro, minimap Left-click, Options > AddOns > Aggro Forever)
-- Dark metal window frame over a dark stone body, dark crimson header band with
-- the Aggro bell emblem and Minimap button toggle, and an aged-parchment page.

local ADDON, ns = ...

local O = {}
ns.Options = O

local SERIF = "Fonts\\MORPHEUS.TTF"
local SANS = "Fonts\\FRIZQT__.TTF"
local WHITE = "Interface\\Buttons\\WHITE8x8"

local C = {
  INK = { 0.14, 0.09, 0.04 },
  INK_MUTED = { 0.36, 0.27, 0.19 },
  PARCHMENT = { 0.90, 0.81, 0.61 },
  PARCHMENT_EDGE = { 0.35, 0.23, 0.09 },
  SECTION = { 0.13, 0.05, 0.05 },
  RULE = { 0.75, 0.16, 0.13 },
  GOLD = { 0.91, 0.77, 0.36 },
  LIGHT_TITLE = { 0.91, 0.83, 0.63 },
  LIGHT_TEXT = { 0.85, 0.78, 0.63 },
}

local CHROME_LAYOUTS = { "ButtonFrameTemplateNoPortrait", "PortraitFrameTemplateMinimizable" }
local PARCHMENT_ATLASES = { "QuestBG-Parchment", "QuestDetailsBackgrounds", "Professions-Recipe-Background" }

local frame

local function Text(parent, size, color, serif, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(serif and SERIF or SANS, size, "")
  fs:SetTextColor(color[1], color[2], color[3])
  fs:SetShadowOffset(0, 0)
  fs:SetJustifyH(justify or "LEFT")
  return fs
end

local function Rule(parent, color, alpha, height)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetColorTexture(color[1], color[2], color[3], alpha or 0.6)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(true) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
  local h = height or 1
  if PixelUtil and PixelUtil.SetHeight then
    PixelUtil.SetHeight(t, h, h)
  else
    t:SetHeight(h)
  end
  return t
end

local function Window(f)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetPoint("TOPLEFT", 3, -3)
  bg:SetPoint("BOTTOMRIGHT", -3, 3)
  bg:SetColorTexture(0.07, 0.06, 0.06, 0.97)
  local rock = f:CreateTexture(nil, "BACKGROUND", nil, -7)
  rock:SetAllPoints(bg)
  rock:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock", "REPEAT", "REPEAT")
  rock:SetHorizTile(true)
  rock:SetVertTile(true)
  rock:SetVertexColor(0.42, 0.38, 0.38, 0.6)

  local applied = false
  if NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
    local ok, border = pcall(CreateFrame, "Frame", nil, f, "NineSlicePanelTemplate")
    if ok and border then
      border:SetAllPoints()
      border:SetFrameLevel(f:GetFrameLevel() + 20)
      for _, layout in ipairs(CHROME_LAYOUTS) do
        if pcall(NineSliceUtil.ApplyLayoutByName, border, layout) then
          applied = true
          break
        end
      end
      if not applied then border:Hide() end
    end
  end
  if not applied then
    f:SetBackdrop({ edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
      insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    f:SetBackdropBorderColor(0.6, 0.58, 0.55, 1)
  end
  f.inset = applied and { top = 26, side = 8, bottom = 8 } or { top = 26, side = 10, bottom = 10 }

  local titleLayer = CreateFrame("Frame", nil, f)
  titleLayer:SetAllPoints()
  titleLayer:SetFrameLevel(f:GetFrameLevel() + 25)
  local title = Text(titleLayer, 12, C.LIGHT_TITLE, false, "CENTER")
  title:SetPoint("TOP", 0, applied and -5 or -9)
  title:SetText("Aggro Forever")

  local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  close:SetFrameLevel(f:GetFrameLevel() + 30)
  close:SetPoint("TOPRIGHT", applied and 1 or -4, applied and 0 or -4)
  close:SetScript("OnClick", function() f:Hide() end)
end

local function EdgeShade(parent, point, size, vertical, flip, alpha)
  local c = C.PARCHMENT_EDGE
  local t = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
  t:SetTexture(WHITE)
  if vertical then
    t:SetPoint(point .. "LEFT")
    t:SetPoint(point .. "RIGHT")
    t:SetHeight(size)
  else
    t:SetPoint("TOP" .. point)
    t:SetPoint("BOTTOM" .. point)
    t:SetWidth(size)
  end
  local ok = false
  if CreateColor and t.SetGradient then
    local dark, clear = CreateColor(c[1], c[2], c[3], alpha), CreateColor(c[1], c[2], c[3], 0)
    ok = pcall(t.SetGradient, t, vertical and "VERTICAL" or "HORIZONTAL",
      flip and dark or clear, flip and clear or dark)
  end
  if not ok then t:SetColorTexture(c[1], c[2], c[3], alpha * 0.4) end
end

local function Page(parent)
  local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  f:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  f:SetBackdropBorderColor(0.12, 0.09, 0.06, 1)
  local page = CreateFrame("Frame", nil, f)
  page:SetPoint("TOPLEFT", 3, -3)
  page:SetPoint("BOTTOMRIGHT", -3, 3)
  page:SetFrameLevel(math.max(0, f:GetFrameLevel()))
  local base = page:CreateTexture(nil, "BACKGROUND", nil, 0)
  base:SetAllPoints()
  base:SetColorTexture(C.PARCHMENT[1], C.PARCHMENT[2], C.PARCHMENT[3], 1)
  if C_Texture and C_Texture.GetAtlasInfo then
    for _, name in ipairs(PARCHMENT_ATLASES) do
      local ok, info = pcall(C_Texture.GetAtlasInfo, name)
      if ok and info then
        local art = page:CreateTexture(nil, "BACKGROUND", nil, 1)
        art:SetAllPoints()
        pcall(art.SetAtlas, art, name)
        break
      end
    end
  end
  EdgeShade(page, "TOP", 26, true, false, 0.55)
  EdgeShade(page, "BOTTOM", 26, true, true, 0.55)
  EdgeShade(page, "LEFT", 30, false, true, 0.6)
  EdgeShade(page, "RIGHT", 30, false, false, 0.6)
  return f
end

local function Section(parent)
  local f = CreateFrame("Frame", nil, parent)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
  bg:SetAllPoints()
  bg:SetColorTexture(C.SECTION[1], C.SECTION[2], C.SECTION[3], 0.94)
  local top = Rule(f, C.RULE, 0.7)
  top:SetPoint("TOPLEFT")
  top:SetPoint("TOPRIGHT")
  local bottom = f:CreateTexture(nil, "ARTWORK")
  bottom:SetColorTexture(0, 0, 0, 0.8)
  bottom:SetPoint("BOTTOMLEFT")
  bottom:SetPoint("BOTTOMRIGHT")
  bottom:SetHeight(1)
  return f
end

local function Heading(parent, text, x, y, width)
  local h = Text(parent, 15, C.INK, true)
  h:SetPoint("TOPLEFT", x, y)
  h:SetText(text)
  local r = Rule(parent, C.RULE, 0.55, 2)
  if PixelUtil and PixelUtil.SetPoint then
    PixelUtil.SetPoint(r, "TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    PixelUtil.SetWidth(r, width)
  else
    r:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    r:SetWidth(width)
  end
  return h
end

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

local function AttachTooltip(widget, tip)
  if not tip then return end
  widget:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(tip, 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Set(key, value)
  ns.db[key] = value
  ns:ApplySettings()
end

local function Check(parent, label, key, tip)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb.label = Text(cb, 12, C.INK)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  cb.label:SetText(label)
  cb:SetScript("OnClick", function(self) Set(key, self:GetChecked() and true or false) end)
  AttachTooltip(cb, tip)
  function cb:Refresh() self:SetChecked(ns.db[key] and true or false) end
  return cb
end

local function LightCheck(parent, label, key, tip)
  local cb = Check(parent, label, key, tip)
  cb.label:SetTextColor(C.LIGHT_TITLE[1], C.LIGHT_TITLE[2], C.LIGHT_TITLE[3])
  return cb
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function Build()
  frame = CreateFrame("Frame", "AggroForeverOptions", UIParent, "BackdropTemplate")
  frame:SetSize(720, 356)
  frame:SetPoint("CENTER", 0, 40)
  -- Same strata as AggroForeverBar (MEDIUM) with SetToplevel(true) so Test/Unlock
  -- brings the Proximity Bar cleanly in front of the settings window.
  frame:SetFrameStrata("MEDIUM")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  tinsert(UISpecialFrames, "AggroForeverOptions")
  Window(frame)
  local inset = frame.inset

  -- Header band with the Aggro bell emblem
  local header = Section(frame)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(58)

  local logo = header:CreateTexture(nil, "ARTWORK")
  logo:SetTexture("Interface\\AddOns\\AggroForever\\Media\\minimap", "CLAMP", "CLAMP", "TRILINEAR")
  logo:SetSize(44, 44)
  logo:SetPoint("LEFT", 10, 0)

  local title = Text(header, 22, C.LIGHT_TITLE, true)
  title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
  title:SetText("AGGRO FOREVER")

  local page = Page(frame)
  page:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  page:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)

  frame.controls = {}
  local function Track(c) frame.controls[#frame.controls + 1] = c; return c end

  local mini = Track(LightCheck(header, "Minimap button", "minimapButton",
    "The Aggro Forever button on the minimap. Hidden, open settings with /aggro."))
  mini:SetPoint("RIGHT", header, "RIGHT", -114, 0)

  local sub = Text(header, 11, C.LIGHT_TEXT)
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
  sub:SetPoint("RIGHT", mini, "LEFT", -12, 0)
  sub:SetWordWrap(false)
  sub:SetText("Out-of-combat hostile NPC aggro proximity warning.")
  frame.subtitle = sub

  -- Left column: Warning
  Heading(page, "Warning", 20, -14, 318)

  local enable = Track(Check(page, "Enable aggro warning", "aggroGlow",
    "Out-of-combat warning when approaching a hostile NPC's estimated aggro radius (amber approaching, pulsing red inside). Watches your target and visible enemy nameplates; hides immediately in combat. 0% CPU when off."))
  enable:SetPoint("TOPLEFT", 20, -42)

  local unlockBtn, resetBtn

  local aggroStyles = (ns.Aggro and ns.Aggro.STYLES) or { { key = "vignette", label = "Vignette" } }
  local function StyleIndex()
    local cur = ns.db and ns.db.aggroStyle or "vignette"
    for i, s in ipairs(aggroStyles) do
      if s.key == cur then return i end
    end
    return 1
  end
  local function UsesBarStyle()
    local k = aggroStyles[StyleIndex()].key
    return k == "bar" or k == "both" or k == "framebar"
  end

  local stylePicker = CreateFrame("Frame", nil, page)
  stylePicker:SetSize(318, 24)
  stylePicker:SetPoint("TOPLEFT", 20, -76)
  stylePicker:EnableMouse(true)
  local styleLbl = Text(stylePicker, 12, C.INK)
  styleLbl:SetPoint("LEFT")
  styleLbl:SetText("Style")
  local styleNext = Button(stylePicker, ">", 24)
  styleNext:SetPoint("RIGHT")
  local styleVal = Text(stylePicker, 12, C.INK, false, "CENTER")
  styleVal:SetWidth(122)
  styleVal:SetPoint("RIGHT", styleNext, "LEFT", -4, 0)
  local stylePrev = Button(stylePicker, "<", 24)
  stylePrev:SetPoint("RIGHT", styleVal, "LEFT", -4, 0)
  function stylePicker:Refresh()
    styleVal:SetText(aggroStyles[StyleIndex()].label)
  end
  local function StepStyle(d)
    local i = (StyleIndex() - 1 + d) % #aggroStyles + 1
    Set("aggroStyle", aggroStyles[i].key)
    stylePicker:Refresh()
    unlockBtn:Refresh()
    resetBtn:Refresh()
  end
  stylePrev:SetScript("OnClick", function() StepStyle(-1) end)
  styleNext:SetScript("OnClick", function() StepStyle(1) end)
  AttachTooltip(stylePicker, "Choose how the out-of-combat aggro warning appears: Vignette, Soft Frame, Proximity Bar, Vignette + Bar, or Soft Frame + Bar. Updates live during Test.")
  Track(stylePicker)

  local opacityStepper = CreateFrame("Frame", nil, page)
  opacityStepper:SetSize(318, 24)
  opacityStepper:SetPoint("TOPLEFT", 20, -110)
  opacityStepper:EnableMouse(true)
  local opLbl = Text(opacityStepper, 12, C.INK)
  opLbl:SetPoint("LEFT")
  opLbl:SetText("Opacity")
  local opPlus = Button(opacityStepper, "+", 24)
  opPlus:SetPoint("RIGHT")
  local opVal = Text(opacityStepper, 12, C.INK, false, "CENTER")
  opVal:SetWidth(122)
  opVal:SetPoint("RIGHT", opPlus, "LEFT", -4, 0)
  local opMinus = Button(opacityStepper, "-", 24)
  opMinus:SetPoint("RIGHT", opVal, "LEFT", -4, 0)
  function opacityStepper:Refresh()
    local pct = math.floor(((ns.db and tonumber(ns.db.aggroOpacity)) or 0.70) * 100 + 0.5)
    opVal:SetText(pct .. "%")
  end
  local function BumpOpacity(d)
    local cur = (ns.db and tonumber(ns.db.aggroOpacity)) or 0.70
    local v = math.floor(math.max(0.20, math.min(1.00, cur + d)) * 10 + 0.5) / 10
    Set("aggroOpacity", v)
    opacityStepper:Refresh()
  end
  opMinus:SetScript("OnClick", function() BumpOpacity(-0.10) end)
  opPlus:SetScript("OnClick", function() BumpOpacity(0.10) end)
  AttachTooltip(opacityStepper, "Maximum opacity for the aggro warning glow or proximity bar (20%–100%, in 10% steps). Updates live during Test.")
  Track(opacityStepper)

  -- Right column: Preview & Bar
  Heading(page, "Preview & Bar", 366, -14, 318)

  local barTip = Text(page, 11, C.INK_MUTED)
  barTip:SetPoint("TOPLEFT", 366, -44)
  barTip:SetWidth(318)
  barTip:SetSpacing(3)
  barTip:SetText("Preview any style for 6 seconds, even while off. When a Bar style is active, Shift+Drag the bar or click Unlock bar to move it.")

  local testBtn = Button(page, "Test", 100, function()
    if ns.Aggro then ns.Aggro:Test() end
  end)
  testBtn:SetPoint("TOPLEFT", 366, -111)
  AttachTooltip(testBtn, "Preview the currently selected aggro warning style for 6 seconds. Works even while disabled.")

  unlockBtn = Track(Button(page, "Unlock bar", 100, function()
    ns:ToggleUnlocked()
    unlockBtn:Refresh()
  end))
  unlockBtn:SetPoint("LEFT", testBtn, "RIGHT", 9, 0)
  function unlockBtn:Refresh()
    local usesBar = UsesBarStyle()
    self:SetText(ns:IsUnlocked() and "Lock bar" or "Unlock bar")
    self:SetEnabled(usesBar)
    self:SetAlpha(usesBar and 1 or 0.45)
  end
  AttachTooltip(unlockBtn, "Unlock or lock the Proximity Bar to drag it anywhere (or hold Shift and drag directly).")

  resetBtn = Track(Button(page, "Reset bar", 100, function()
    ns:ResetPosition()
  end))
  resetBtn:SetPoint("LEFT", unlockBtn, "RIGHT", 9, 0)
  function resetBtn:Refresh()
    local usesBar = UsesBarStyle()
    self:SetEnabled(usesBar)
    self:SetAlpha(usesBar and 1 or 0.45)
  end
  AttachTooltip(resetBtn, "Reset the Proximity Bar back to its default screen position.")

  -- Full-width bottom section: How it works
  Heading(page, "How it works", 20, -152, 664)

  local notes = Text(page, 11, C.INK_MUTED)
  notes:SetPoint("TOPLEFT", 20, -180)
  notes:SetWidth(664)
  notes:SetSpacing(3)
  notes:SetText(
    "Glows amber as you approach a hostile NPC's estimated aggro radius and pulses red once inside. "
    .. "Turn on enemy nameplates (V) for the best coverage; players, pets, and mobs already in combat are skipped, and warnings hide instantly when combat starts. "
    .. "Turning off the warning unregisters all game events (0% CPU)."
  )

  frame:SetScript("OnShow", function(self)
    local paused = ns.IsArsenalAggroActive and ns:IsArsenalAggroActive() or false
    if self.subtitle then
      if paused then
        self.subtitle:SetText("Paused while Arsenal Forever's Aggro module is on")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      else
        self.subtitle:SetText("Out-of-combat hostile NPC aggro proximity warning.")
        self.subtitle:SetTextColor(C.LIGHT_TEXT[1], C.LIGHT_TEXT[2], C.LIGHT_TEXT[3])
      end
    end
    for _, c in ipairs(self.controls) do c:Refresh() end
  end)
  frame:Hide()
end

function O:Refresh()
  if frame and frame:IsShown() then
    for _, c in ipairs(frame.controls) do c:Refresh() end
  end
end

function O:Show()
  if not ns.db then return end
  if not frame then Build() end
  frame:Show()
  if frame.Raise then frame:Raise() end
end

function O:Hide()
  if frame then frame:Hide() end
end

function O:Toggle()
  if frame and frame:IsShown() then self:Hide() else self:Show() end
end
