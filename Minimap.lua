-- AggroForever - Minimap button + AddOn compartment entry
-- Left-click: settings | Shift+Left-click: unlock/lock bar | Right-click: 6 s test | Drag: move

local ADDON, ns = ...

local MM = {}
ns.Minimap = MM

local ICON = "Interface\\AddOns\\AggroForever\\Media\\minimap"

local button

local function UpdatePosition()
  local angle = math.rad(ns.db.minimapAngle or 275)
  local radius = (Minimap:GetWidth() / 2) + 6
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function ShowTooltip(owner, anchor)
  GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
  GameTooltip:AddLine("Aggro Forever", 0.91, 0.77, 0.36)
  if ns.IsArsenalAggroActive and ns:IsArsenalAggroActive() then
    GameTooltip:AddLine("Paused while Arsenal Forever's Aggro module is on", 0.85, 0.68, 0.35)
  end
  GameTooltip:AddLine("Left-click: settings", 0.8, 0.8, 0.8)
  GameTooltip:AddLine(ns:IsUnlocked() and "Shift+Left-click: lock Proximity Bar"
    or "Shift+Left-click: unlock Proximity Bar", 0.8, 0.8, 0.8)
  GameTooltip:AddLine("Right-click: 6 s test preview", 0.8, 0.8, 0.8)
  GameTooltip:AddLine("Drag: move this button", 0.6, 0.6, 0.6)
  GameTooltip:Show()
end

local function HandleClick(self, btn)
  local shift = IsShiftKeyDown and IsShiftKeyDown()
  if btn == "RightButton" then
    if ns.IsArsenalAggroActive and ns:IsArsenalAggroActive() then
      ns.Print("Paused while Arsenal Forever's Aggro module is on.")
      return
    end
    if ns.Aggro then ns.Aggro:Test() end
  elseif shift then
    ns:ToggleUnlocked()
    ShowTooltip(self)
  else
    ns:OpenSettings()
  end
end

local function DragOnUpdate()
  local mx, my = Minimap:GetCenter()
  local s = Minimap:GetEffectiveScale()
  if not (mx and my and s and s > 0) then return end
  local cx, cy = GetCursorPosition()
  ns.db.minimapAngle = math.deg(math.atan2(cy / s - my, cx / s - mx))
  UpdatePosition()
end

local function Build()
  button = CreateFrame("Button", "AggroForeverMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(24, 24)
  bg:SetPoint("CENTER", 0, 1)
  bg:SetVertexColor(0.08, 0.06, 0.06, 1)

  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(ICON, "CLAMP", "CLAMP", "TRILINEAR")
  icon:SetSize(22, 22)
  icon:SetPoint("CENTER", 0, 1)

  -- At 50px the ring's centre lines up with the button's centre (LibDBIcon layout).
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(50, 50)
  border:SetPoint("TOPLEFT")
  border:SetVertexColor(0.91, 0.77, 0.36, 1)

  button:SetScript("OnClick", HandleClick)
  button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", DragOnUpdate) end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnEnter", function(self) ShowTooltip(self) end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

function MM:Init()
  if not button then Build() end
  UpdatePosition()
  button:SetShown(ns.db.minimapButton)
end

function AggroForever_OnCompartmentClick(_, btn)
  HandleClick((button and button:IsShown()) and button or Minimap, btn)
end

function AggroForever_OnCompartmentEnter(_, menuButton)
  ShowTooltip(menuButton, "ANCHOR_LEFT")
end

function AggroForever_OnCompartmentLeave()
  GameTooltip:Hide()
end
