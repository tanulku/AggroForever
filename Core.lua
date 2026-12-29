-- AggroForever - Core: startup, defaults, coexistence guard, AddOns panel, and /aggro

local ADDON, ns = ...
_G.AggroForever = ns

local function Print(...)
  print("|cffd93a3aAggro|r |cffe7c45bForever|r:", ...)
end
ns.Print = Print

local SNAP = 20
function ns.SnapX(x)
  local mid = UIParent:GetWidth() / 2
  if math.abs(x - mid) <= SNAP then return mid end
  return x
end

ns.DEFAULTS = {
  aggroGlow = true,       -- out-of-combat hostile NPC aggro proximity warning (Aggro.lua)
  aggroStyle = "vignette", -- "vignette", "frame", "bar", "both", or "framebar"
  aggroOpacity = 0.70,    -- max opacity (0.20-1.00, step 0.10)
  minimapButton = true,   -- Aggro Forever button on the minimap
  minimapAngle = 275,     -- angle around the minimap
}

local function IsArsenalLoaded()
  if _G.ArsenalForever ~= nil then return true end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  elseif IsAddOnLoaded then
    local ok, loaded = pcall(IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  end
  return false
end

local function IsArsenalAggroActive()
  if not ns.arsenalLoaded then return false end
  if type(_G.ArsenalForeverDB) == "table" then
    return _G.ArsenalForeverDB.aggroGlow == true
  end
  return true
end

function ns:IsArsenalAggroActive()
  local active = IsArsenalAggroActive()
  ns.arsenalAggroActive = active
  return active
end

local unlocked = false

function ns:IsUnlocked()
  return unlocked
end

function ns:SetUnlocked(on)
  unlocked = on and true or false
  if ns.Aggro then ns.Aggro:SetUnlocked(unlocked) end
  if ns.Options and ns.Options.Refresh then ns.Options:Refresh() end
  Print(unlocked and "Proximity Bar unlocked: drag it, then /aggro lock (or Shift+Left-click the minimap button)."
    or "Proximity Bar locked.")
end

function ns:ToggleUnlocked()
  self:SetUnlocked(not unlocked)
end

function ns:ResetPosition()
  if ns.Aggro then ns.Aggro:ResetPosition() end
  Print("Proximity Bar back to its default screen position.")
end

function ns:ApplySettings()
  if ns.Minimap then ns.Minimap:Init() end
  if ns.Aggro then ns.Aggro:ApplySettings() end
  if ns.Options and ns.Options.Refresh then ns.Options:Refresh() end
end

function ns:OpenSettings()
  if ns.Options then ns.Options:Toggle() end
end

---------------------------------------------------------------------------
-- Options > AddOns > Aggro Forever
---------------------------------------------------------------------------
local function RegisterSettings()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local canvas = CreateFrame("Frame")
  local title = canvas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Aggro Forever")
  local desc = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetText("Out-of-combat hostile NPC aggro proximity warning (Vignette, Soft Frame, and movable Proximity Bar).")

  local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  open:SetSize(220, 24)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText("Open Aggro Forever settings")
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
    if ns.Options then ns.Options:Show() end
  end)

  local testBtn = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  testBtn:SetSize(120, 24)
  testBtn:SetPoint("LEFT", open, "RIGHT", 8, 0)
  testBtn:SetText("Test preview")
  testBtn:SetScript("OnClick", function()
    if ns.Aggro then ns.Aggro:Test() end
  end)

  local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, canvas, "Aggro Forever")
  if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, arg)
  if event == "ADDON_LOADED" then
    if arg == ADDON then
      AggroForeverDB = AggroForeverDB or {}
      ns.db = AggroForeverDB
      for k, v in pairs(ns.DEFAULTS) do
        if ns.db[k] == nil then ns.db[k] = v end
      end
    end
  elseif event == "PLAYER_LOGIN" then
    ns.arsenalLoaded = IsArsenalLoaded()
    ns.arsenalAggroActive = IsArsenalAggroActive()
    pcall(RegisterSettings)
    ns:ApplySettings()
    if ns.arsenalAggroActive then
      Print("Arsenal Forever is already enabled with Aggro Proximity Glow turned on. Pausing standalone Aggro Forever to avoid duplicate warnings — you can safely disable one of the two.")
    elseif ns.arsenalLoaded then
      Print("Arsenal Forever is also enabled and includes Aggro Proximity Glow (currently off in /af > World). Keeping Aggro Forever active; disable one of the two if you prefer.")
    end
    frame:UnregisterEvent("ADDON_LOADED")
    frame:UnregisterEvent("PLAYER_LOGIN")
  end
end)

---------------------------------------------------------------------------
-- /aggro, /aggroforever
---------------------------------------------------------------------------
SLASH_AGGROFOREVER1 = "/aggro"
SLASH_AGGROFOREVER2 = "/aggroforever"
SlashCmdList.AGGROFOREVER = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "" or msg == "settings" or msg == "options" then
    if ns.Options then ns.Options:Toggle() end
  elseif msg == "on" or msg == "off" then
    ns.db.aggroGlow = (msg == "on")
    ns:ApplySettings()
    Print("aggro warning " .. (ns.db.aggroGlow and "on." or "off (0% CPU)."))
  elseif msg == "test" then
    if ns.Aggro then ns.Aggro:Test() end
  elseif msg == "unlock" then
    ns:SetUnlocked(true)
  elseif msg == "lock" then
    ns:SetUnlocked(false)
  elseif msg == "reset" then
    ns:ResetPosition()
  elseif msg == "debug" then
    if ns.Aggro then ns.Aggro:Debug() end
  else
    Print("out-of-combat hostile NPC aggro proximity warning.")
    print("  /aggro - settings   /aggro on | off - toggle warning   /aggro test - 6 s preview   /aggro unlock | lock | reset - move Proximity Bar")
  end
end
