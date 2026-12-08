local f = CreateFrame('Frame','SGVFrame',UIParent,'BasicFrameTemplateWithInset')
f:SetSize(570,490); f:SetPoint('CENTER'); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',f.StopMovingOrSizing); f:Hide()
local title=f:CreateFontString(nil,'OVERLAY','GameFontHighlight'); title:SetPoint('TOP',0,-7); title:SetText('Syndicator Gear Viewer')
tinsert(UISpecialFrames,'SGVFrame')
local dd=CreateFrame('Frame','SGVCharacterDropdown',f,'UIDropDownMenuTemplate'); dd:SetPoint('TOP',0,-35); UIDropDownMenu_SetWidth(dd,300)
local status=f:CreateFontString(nil,'OVERLAY','GameFontNormal'); status:SetPoint('TOP',0,-85)
local slots={'HeadSlot','NeckSlot','ShoulderSlot','ShirtSlot','ChestSlot','WaistSlot','LegsSlot','FeetSlot','WristSlot','HandsSlot','Finger0Slot','Finger1Slot','Trinket0Slot','Trinket1Slot','BackSlot','MainHandSlot','SecondaryHandSlot','RangedSlot','TabardSlot'}
local labels={'Head','Neck','Shoulders','Shirt','Chest','Waist','Legs','Feet','Wrists','Hands','Ring 1','Ring 2','Trinket 1','Trinket 2','Back','Main Hand','Off Hand','Ranged','Tabard'}
local left={1,2,3,15,5,4,19,9}; local right={10,6,7,8,11,12,13,14}; local bottom={16,17,18}; local buttons={}; local selected
local function make(id,x,y)
 local b=CreateFrame('Button',nil,f); b:SetSize(38,38); b:SetPoint('TOPLEFT',x,y)
 local icon=b:CreateTexture(nil,'ARTWORK'); icon:SetAllPoints(); b.icon=icon
 local border=b:CreateTexture(nil,'OVERLAY'); border:SetTexture('Interface\\Buttons\\UI-ActionButton-Border'); border:SetBlendMode('ADD'); border:SetPoint('CENTER'); border:SetSize(65,65); border:Hide(); b.border=border
 local label=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); label:SetPoint('LEFT',b,'RIGHT',5,0); label:SetText(labels[id]); b.label=label
 b:SetScript('OnEnter',function(self) GameTooltip:SetOwner(self,'ANCHOR_RIGHT'); if self.link then GameTooltip:SetHyperlink(self.link) else GameTooltip:SetText(labels[id]) end; GameTooltip:Show() end)
 b:SetScript('OnLeave',function() GameTooltip:Hide() end)
 b:RegisterForClicks('LeftButtonUp'); b:SetScript('OnClick',function(self) if self.link and IsShiftKeyDown() and ChatEdit_InsertLink then ChatEdit_InsertLink(self.link) end end)
 buttons[id]=b
end
for i,id in ipairs(left) do make(id,24,-105-(i-1)*40) end
for i,id in ipairs(right) do make(id,330,-105-(i-1)*40) end
for i,id in ipairs(bottom) do make(id,90+(i-1)*155,-440) end
local function chars() return type(SYNDICATOR_DATA)=='table' and SYNDICATOR_DATA.Characters or {} end
local function refresh()
 local c=chars()[selected]; local gear=c and c.equipped
 status:SetText(not c and 'No character selected' or type(gear)~='table' and 'No saved equipment snapshot' or tostring(selected))
 for id,b in pairs(buttons) do
  local entry=type(gear)=='table' and gear[id+1]; local link=type(entry)=='table' and (entry.itemLink or entry.hyperlink or entry.link or entry.itemID or entry.itemId) or entry
  if type(link)=='number' then link='item:'..link end
  if type(link)~='string' or not link:find('item:',1,true) then link=nil end
  b.link=link; b.border:Hide()
  local empty; if GetInventorySlotInfo then local ok,_,tex=pcall(GetInventorySlotInfo,slots[id]); if ok then empty=tex end end; local texture=link and type(entry)=='table' and entry.iconTexture
  b.icon:SetTexture(texture or empty or 'Interface\\Icons\\INV_Misc_QuestionMark'); b.icon:SetDesaturated(not link)
  if link then local q=type(entry)=='table' and entry.quality; if q and q>1 then local colors=ITEM_QUALITY_COLORS; local color=colors and colors[q]; if color then b.border:SetVertexColor(color.r,color.g,color.b); b.border:Show() end end end
 end
end
local function keys() local t={} for k,v in pairs(chars()) do if type(v)=='table' then t[#t+1]=k end end table.sort(t,function(a,b) return tostring(a)<tostring(b) end); return t end
UIDropDownMenu_Initialize(dd,function() for _,k in ipairs(keys()) do local key=k; local info=UIDropDownMenu_CreateInfo(); info.text=tostring(key); info.checked=selected==key; info.func=function() selected=key; UIDropDownMenu_SetText(dd,tostring(key)); refresh() end; UIDropDownMenu_AddButton(info) end end)
f:SetScript('OnShow',function() if not chars()[selected] then selected=keys()[1] end; UIDropDownMenu_SetText(dd,selected and tostring(selected) or 'No characters'); refresh() end)
f:RegisterEvent('GET_ITEM_INFO_RECEIVED'); f:SetScript('OnEvent',function() if f:IsShown() then refresh() end end)
SLASH_SGV1='/sgv'; SlashCmdList.SGV=function() if f:IsShown() then f:Hide() else f:Show() end end

-- Optional Ellesmere skin: preserve our own rarity overlays.
if EllesmereUI and EllesmereUI.RegisterSkin then
 EllesmereUI.RegisterSkin("SyndicatorGearViewer", function(S)
  S.Shell(f)
  if f.Inset and S.Inset then S.Inset(f.Inset) end
  if f.CloseButton and S.CloseButton then S.CloseButton(f.CloseButton) end
  -- Keep the native dropdown to avoid duplicate arrows with Ellesmere.
  if S.Font then
   S.Font(title); S.Font(status)
   for _,b in pairs(buttons) do S.Font(b.label) end
  end
  if S.SquareIcon then
   for _,b in pairs(buttons) do S.SquareIcon(b.icon) end
  end
 end)
end

-- Publish a standard broker launcher, not a private DataBars modification.
local brokerRegistered = false
local function registerBroker()
 if brokerRegistered then return end
 local ldb = LibStub and LibStub:GetLibrary("LibDataBroker-1.1", true)
 if not ldb then return end
 ldb:NewDataObject("Syndicator Gear Viewer", {
  type = "launcher",
  label = "Syndicator Gear Viewer",
  text = "Gear",
  icon = "Interface\\Icons\\INV_Chest_Plate01",
  OnClick = function(_, button)
   if not button or button == "LeftButton" then SlashCmdList.SGV() end
  end,
  OnTooltipShow = function(tip)
   tip:AddLine("Syndicator Gear Viewer")
   tip:AddLine("Left-click to toggle equipped gear", 1, 1, 1)
  end,
 })
 brokerRegistered = true
end
registerBroker()
if not brokerRegistered then
 local loader = CreateFrame("Frame")
 loader:RegisterEvent("ADDON_LOADED")
 loader:RegisterEvent("PLAYER_LOGIN")
 loader:SetScript("OnEvent", function(self)
  registerBroker()
  if brokerRegistered then self:UnregisterAllEvents() end
 end)
end
