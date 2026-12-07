local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("FishingBuddy") then return end

local _G = _G
local ipairs, select, unpack = ipairs, select, unpack
local find = string.find

local skinned = {}

local function SkinOptionTab(tab)
	tab:GetRegions():SetAlpha(0)
	tab:SetTemplate()
	tab:StyleButton(nil, true)

	local normal = tab:GetNormalTexture()
	if normal then
		normal:SetInside()
		normal:SetTexCoord(unpack(E.TexCoords))
	end
end

local SkinOptions

local function SkinWidget(widget)
	if skinned[widget] then return end

	local objType = widget:GetObjectType()
	local name = widget:GetName()

	if objType == "CheckButton" then
		if name and find(name, "^FishingBuddyOptionTab") then
			SkinOptionTab(widget)
			widget:HookScript("OnClick", SkinOptions)
		else
			S:HandleCheckBox(widget)
		end
	elseif objType == "Slider" then
		S:HandleSliderFrame(widget)
	elseif objType == "Frame" then
		if name and _G[name.."Button"] and _G[name.."Middle"] then
			S:HandleDropDownBox(widget, widget:GetWidth())
		else
			for _, child in ipairs({widget:GetChildren()}) do
				SkinWidget(child)
			end
			return
		end
	else
		return
	end

	skinned[widget] = true
end

SkinOptions = function()
	for _, child in ipairs({FishingOptionsFrame:GetChildren()}) do
		SkinWidget(child)

		local name = child:GetName()
		if name and find(name, "^FishingBuddyOptionTab") and select(2, child:GetPoint()) == FishingOptionsFrame then
			child:ClearAllPoints()
			child:Point("TOPLEFT", FishingOptionsFrame, "TOPRIGHT", -30, -65)
		end
	end
end

S:AddCallbackForAddon("FishingBuddy", "FishingBuddy", function()
	if not E.private.addOnSkins.FishingBuddy then return end

	FishingBuddyFrame:CreateBackdrop("Transparent")
	FishingBuddyFrame.backdrop:Point("TOPLEFT", 11, -12)
	FishingBuddyFrame.backdrop:Point("BOTTOMRIGHT", -32, 76)

	S:SetBackdropHitRect(FishingBuddyFrame)

	FishingBuddyFramePortrait:Kill()
	FishingLocationsFrame:StripTextures()
	FishingOptionsFrame:StripTextures()
	FishingLocationExpandButtonFrame:StripTextures()

	S:HandleCloseButton(FishingBuddyCloseButton, FishingBuddyFrame.backdrop)

	FishingLocsScrollFrame:StripTextures()
	S:HandleScrollBar(FishingLocsScrollFrameScrollBar)

	for i = 1, 2 do
		local tab = _G["FishingBuddyFrameTab"..i]
		if tab then
			S:HandleTab(tab)
			if i == 1 then
				tab:Point("CENTER", FishingBuddyFrame, "BOTTOMLEFT", 54, 62)
			else
				tab:Point("LEFT", FishingBuddyFrameTab1, "RIGHT", -15, 0)
			end
			tab.ClearAllPoints = E.noop
			tab.SetPoint = E.noop
		end
	end

	S:HandleButton(FishingLocationsSwitchButton)
	S:HandleCheckBox(FishingBuddyOptionSLZ)

	S:HandleCollapseExpandButton(FishingLocationsCollapseAllButton)
	for i = 1, 21 do
		local button = _G["FishingLocations"..i]
		if button then
			S:HandleCollapseExpandButton(button)

			local icon = _G["FishingLocations"..i.."Icon"]
			local texture = _G["FishingLocations"..i.."IconTexture"]
			if icon and texture then
				texture:SetTexCoord(unpack(E.TexCoords))
				texture:SetInside(icon)
				icon:SetTemplate()
			end
		end
	end

	SkinOptions()
	FishingOptionsFrame:HookScript("OnShow", SkinOptions)

	FishingWatchDrag:SetClampedToScreen(true)
	FishingWatchDrag:SetClampRectInsets(0, 0, 23, 0)

	FishingWatchTab:CreateBackdrop("Transparent")
	FishingWatchTab.backdrop:Point("TOPLEFT", 4, -11)
	FishingWatchTab.backdrop:Point("BOTTOMRIGHT", -2, 0)
	FishingWatchTab:DisableDrawLayer("BACKGROUND")

	if FishingExtravaganzaFrame then
		FishingExtravaganzaFrame:SetTemplate("Transparent")
	end
end)
