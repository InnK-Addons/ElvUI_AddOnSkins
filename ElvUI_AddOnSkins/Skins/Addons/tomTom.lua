local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("TomTom") then return end

S:AddCallbackForAddon("TomTom", "TomTom", function()
	if not E.private.addOnSkins.TomTom then return end

	local TT = E:GetModule("Tooltip")
	local frame = EnumerateFrames()
	while frame do
		if frame:GetName() == "TomTomTooltip" and not TT:IsHooked(frame, "OnShow") then
			TT:SecureHookScript(frame, "OnShow", "SetStyle")
		end
		frame = EnumerateFrames(frame)
	end

	local function skinBlock()
		if TomTomBlock then
			TomTomBlock:SetTemplate("Transparent")
		end
	end

	S:SecureHook(TomTom, "ShowHideCoordBlock", skinBlock)
	skinBlock()
end)
