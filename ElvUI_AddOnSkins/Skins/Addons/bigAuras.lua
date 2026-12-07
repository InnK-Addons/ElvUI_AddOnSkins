local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("BigAuras") then return end

local pairs = pairs
local unpack = unpack
local hooksecurefunc = hooksecurefunc

S:AddCallbackForAddon("BigAuras", "BigAuras", function()
	if not E.private.addOnSkins.BigAuras then return end

	local BA = _G.BigAuras
	if not (BA and BA.getOrCreate) then return end

	local function IconSetTexture(icon, texture)
		local frame = icon.bigAurasFrame
		if not frame then return end

		if texture then
			icon:SetTexCoord(unpack(E.TexCoords))
			frame.backdrop:Show()
		else
			frame.backdrop:Hide()
		end
	end

	local function SkinFrame(frame)
		if frame.isSkinned then return end

		frame:CreateBackdrop()
		frame.backdrop:Hide()
		frame.Icon.bigAurasFrame = frame
		hooksecurefunc(frame.Icon, "SetTexture", IconSetTexture)

		frame.isSkinned = true
	end

	hooksecurefunc("SetPortraitToTexture", function(texture)
		local frame = type(texture) == "table" and texture.bigAurasFrame
		if frame then
			texture:SetTexCoord(0, 1, 0, 1)
			frame.backdrop:Hide()
		end
	end)

	hooksecurefunc(BA, "getOrCreate", function(self, unit)
		local frame = self.frames[unit]
		if frame then
			SkinFrame(frame)
		end
	end)

	for _, frame in pairs(BA.frames) do
		SkinFrame(frame)
	end
end)
