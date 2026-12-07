local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("DiminishingReturns") then return end

local ipairs, pairs, tostring, unpack = ipairs, pairs, tostring, unpack

local hooksecurefunc = hooksecurefunc

S:AddCallbackForAddon("DiminishingReturns", "DiminishingReturns", function()
	if not E.private.addOnSkins.DiminishingReturns then return end

	local addon = DiminishingReturns
	local hooked = {}

	local function SkinIcons(frame)
		for _, icon in ipairs(frame.activeIcons) do
			if not icon.backdrop then
				icon:CreateBackdrop()
				icon.texture:SetTexCoord(unpack(E.TexCoords))
			end
		end
	end

	local function HookFrame(frame)
		if hooked[frame] or not frame.activeIcons then return end

		hooked[frame] = true
		hooksecurefunc(frame, "SetWidth", SkinIcons)
		SkinIcons(frame)
	end

	local channel = LibStub("LibAdiEvent-1.0").channels[tostring(addon)]
	if channel then
		for frame in pairs(channel) do
			HookFrame(frame)
		end
	end

	local spawn = addon.SpawnGenericFrame
	addon.SpawnGenericFrame = function(...)
		local frame = spawn(...)
		HookFrame(frame)
		return frame
	end
end)
