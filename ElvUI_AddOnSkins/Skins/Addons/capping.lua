local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("Capping") then return end

local _G = _G
local ipairs, max = ipairs, math.max

local hooksecurefunc = hooksecurefunc

S:AddCallbackForAddon("Capping", "Capping", function()
	if not E.private.addOnSkins.Capping then return end

	local Capping = _G.Capping
	if not Capping then return end

	local tooltipBackground = [[Interface\Tooltips\UI-Tooltip-Background]]
	local moverKeys = {movesb = true, movecb = true, moveseat = true}
	local skinned = {}

	local function skinMover(mover)
		if skinned[mover] then return end
		skinned[mover] = true

		mover:SetTemplate("Transparent")
		S:HandleCloseButton(mover.close)
		mover.close:SetHitRectInsets(0, 0, 0, 0)
		mover.close:Size(16)
		mover.close:ClearAllPoints()

		local point = mover:GetHeight() < 16 and "RIGHT" or "TOPRIGHT"
		mover.close:Point(point, mover, point, 0, 0)
	end

	local function createBorder(parent, region, template)
		local border = CreateFrame("Frame", nil, parent)
		border:SetTemplate(template)
		border:SetFrameLevel(max(parent:GetFrameLevel() - 1, 0))
		border:SetOutside(region)
		return border
	end

	local function skinBar(bar)
		if skinned[bar] then return end
		skinned[bar] = true

		bar.barBorder = createBorder(bar, bar.barback, "Default")
		bar.barBorder:SetBackdropColor(0, 0, 0, 0)
		bar.iconBorder = createBorder(bar, bar.icon, "Default")
		bar.iconBorder:SetShown(bar.icon:IsShown())

		hooksecurefunc(bar.icon, "Show", function() bar.iconBorder:Show() end)
		hooksecurefunc(bar.icon, "Hide", function() bar.iconBorder:Hide() end)
	end

	skinMover(Capping)

	hooksecurefunc(Capping, "StartBar", function(self, name)
		local bar = self:GetBar(name)
		if bar then
			skinBar(bar)
		end
	end)

	hooksecurefunc("UIDropDownMenuButton_OnClick", function(button)
		if not moverKeys[button.arg1] then return end

		for _, child in ipairs({UIParent:GetChildren()}) do
			if not skinned[child] and child.close and child:GetObjectType() == "Button" then
				local backdrop = child:GetBackdrop()
				if backdrop and backdrop.bgFile == tooltipBackground then
					skinMover(child)
				end
			end
		end
	end)

	hooksecurefunc("InterfaceOptionsList_DisplayPanel", function(panel)
		if panel.name ~= "Capping" or skinned[panel] then return end

		for _, child in ipairs({panel:GetChildren()}) do
			if child:GetObjectType() == "Button" then
				skinned[panel] = true
				S:HandleButton(child)
			end
		end
	end)
end)
