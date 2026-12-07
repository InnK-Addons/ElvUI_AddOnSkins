local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("Quartz") then return end

local _G = _G
local ipairs, pairs, unpack, max = ipairs, pairs, unpack, math.max

local hooksecurefunc = hooksecurefunc

-- Quartz 3.0.3.1
-- https://www.wowace.com/projects/quartz/files/441489

S:AddCallbackForAddon("Quartz", "Quartz", function()
	if not E.private.addOnSkins.Quartz then return end

	local Quartz3 = LibStub("AceAddon-3.0"):GetAddon("Quartz3", true)
	if not Quartz3 then return end

	local CastBar = Quartz3.CastBarTemplate.template
	local tooltipBackground = [[Interface\Tooltips\UI-Tooltip-Background]]
	local skinned = {}

	local function updateIconBorder(icon)
		icon.IconBorder:SetShown(icon:IsShown() and icon:GetTexture() ~= nil)
	end

	local function skinIcon(parent, icon)
		if not parent.IconBorder then
			parent.IconBorder = CreateFrame("Frame", nil, parent)
			parent.IconBorder:SetTemplate()
			parent.IconBorder:SetFrameLevel(max(parent:GetFrameLevel() - 1, 0))
			icon.IconBorder = parent.IconBorder
			hooksecurefunc(icon, "SetTexture", updateIconBorder)
		end

		parent.IconBorder:SetOutside(icon)
		updateIconBorder(icon)
		icon:SetTexCoord(unpack(E.TexCoords))
	end

	local function skinCastBar(bar)
		if not skinned[bar] then
			skinned[bar] = true

			bar:SetBackdrop(nil)
			bar.SetBackdrop = E.noop
			bar.SetBackdropColor = E.noop
			bar.SetBackdropBorderColor = E.noop
			bar.Bar:CreateBackdrop("Transparent")
		end

		skinIcon(bar, bar.Icon)
	end

	local function skinStatusBar(bar, icon)
		if not skinned[bar] then
			skinned[bar] = true

			bar:SetBackdrop(nil)
			bar:CreateBackdrop("Transparent")
		end

		skinIcon(bar, icon)
	end

	local function skinFrameBar(frame)
		if not frame then return end

		frame:SetBackdrop(nil)
		if not frame.backdrop then
			frame:CreateBackdrop("Transparent")
		end
	end

	local function isQuartzBar(child)
		if skinned[child] then return true end
		if child:GetObjectType() ~= "StatusBar" then return end

		local backdrop = child:GetBackdrop()
		return backdrop and backdrop.bgFile == tooltipBackground
	end

	local function skinChildBars(iconKey, textKey)
		for _, child in ipairs({UIParent:GetChildren()}) do
			if child[iconKey] and child[textKey] and isQuartzBar(child) then
				skinStatusBar(child, child[iconKey])
			end
		end
	end

	for _, bar in pairs(Quartz3.CastBarTemplate.bars) do
		skinCastBar(bar)
	end

	hooksecurefunc(Quartz3.CastBarTemplate, "new", function(_, _, _, name)
		local bar = Quartz3.CastBarTemplate.bars[name]
		if bar then
			skinCastBar(bar)
		end
	end)

	hooksecurefunc(CastBar, "ApplySettings", skinCastBar)
	hooksecurefunc(CastBar, "Unlock", skinCastBar)

	local GCD = Quartz3:GetModule("GCD", true)
	if GCD then
		hooksecurefunc(GCD, "ApplySettings", function() skinFrameBar(_G.Quartz3GCDBar) end)
		skinFrameBar(_G.Quartz3GCDBar)
	end

	local Swing = Quartz3:GetModule("Swing", true)
	if Swing then
		hooksecurefunc(Swing, "ApplySettings", function() skinFrameBar(_G.Quartz3SwingBar) end)
		skinFrameBar(_G.Quartz3SwingBar)
	end

	local Buff = Quartz3:GetModule("Buff", true)
	if Buff then
		hooksecurefunc(Buff, "ApplySettings", function() skinChildBars("icon", "timetext") end)
		skinChildBars("icon", "timetext")
	end

	local Mirror = Quartz3:GetModule("Mirror", true)
	if Mirror then
		hooksecurefunc(Mirror, "ApplySettings", function() skinChildBars("Icon", "TimeText") end)
		skinChildBars("Icon", "TimeText")
	end

	hooksecurefunc(Quartz3, "ShowUnlockDialog", function()
		local dialog = _G.Quartz3UnlockDialog
		if not dialog or skinned[dialog] then return end
		skinned[dialog] = true

		dialog:StripTextures()
		dialog:SetTemplate("Transparent")
		S:HandleButton(_G.Quartz3UnlockDialogLock)
	end)
end)
