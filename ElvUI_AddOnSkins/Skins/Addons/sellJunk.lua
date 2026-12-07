local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("SellJunk") then return end

S:AddCallbackForAddon("SellJunk", "SellJunk", function()
	if not E.private.addOnSkins.SellJunk then return end

	local addon = LibStub("AceAddon-3.0"):GetAddon("SellJunk", true)
	if not (addon and addon.sellButton) then return end

	S:HandleButton(addon.sellButton)
end)
