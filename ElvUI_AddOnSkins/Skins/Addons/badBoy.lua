local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("BadBoy") then return end

local _G = _G

S:AddCallbackForAddon("BadBoy", "BadBoy", function()
	if not E.private.addOnSkins.BadBoy then return end

	for _, name in ipairs({"BadBoyConfigSilenceButton", "BadBoyConfigPopupButton", "BadBoyConfigNoArtButton"}) do
		if _G[name] then
			S:HandleCheckBox(_G[name])
		end
	end
end)

S:AddCallbackForAddon("BadBoy_CCleaner", "BadBoy_CCleaner", function()
	if not E.private.addOnSkins.BadBoy then return end

	if _G.BadBoyCCleanerNoIconButton then
		S:HandleCheckBox(_G.BadBoyCCleanerNoIconButton)
	end

	local input = _G.BadBoyCCleanerInput
	if input then
		S:HandleEditBox(input)
	end

	if _G.BadBoyCCleanerButton then
		S:HandleButton(_G.BadBoyCCleanerButton)
		if input then
			_G.BadBoyCCleanerButton:Point("LEFT", input, "RIGHT", 6, 0)
		end
	end

	local editBox = _G.BadBoyCCleanerEditBox
	if editBox then
		S:HandleEditBox(editBox)
		editBox.backdrop:Hide()
	end

	local backdrop = _G.BadBoyCCleanerBackdrop
	if backdrop then
		backdrop:SetTemplate("Transparent")
	end

	if _G.BadBoyCCleanerConfigScrollScrollBar then
		S:HandleScrollBar(_G.BadBoyCCleanerConfigScrollScrollBar)
	end
end)
