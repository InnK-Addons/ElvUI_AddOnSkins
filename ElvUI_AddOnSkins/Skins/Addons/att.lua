local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")
local TT = E:GetModule("Tooltip")

if not AS:IsAddonLODorEnabled("ATT") then return end

local _G = _G
local ipairs = ipairs
local unpack = unpack
local hooksecurefunc = hooksecurefunc

S:AddCallbackForAddon("ATT", "ATT", function()
	if not E.private.addOnSkins.ATT then return end

	local ATT = _G.ATT
	if not (ATT and ATT.ApplyIconTextureBorder) then return end

	if _G.ATTGameTooltip then
		TT:SecureHookScript(_G.ATTGameTooltip, "OnShow", "SetStyle")
	end

	local function SkinIcon(icon)
		if not icon.texture then return end

		if not icon.isSkinned then
			icon:SetTemplate()
			icon.texture:SetInside()
			icon.isSkinned = true
		end

		icon.texture:SetTexCoord(unpack(E.TexCoords))
	end

	local function SkinAnchors()
		for i = 1, 41 do
			local anchor = _G["ATTAnchor"..i]
			if anchor and not anchor.isSkinned then
				anchor:SetTemplate(nil, nil, true)
				anchor:SetBackdropColor(0.8, 0, 0, 1)
				anchor.isSkinned = true

				for _, icon in ipairs(anchor.icons or {}) do
					SkinIcon(icon)
				end
			end
		end
	end

	hooksecurefunc(ATT, "ApplyIconTextureBorder", function(_, icon)
		SkinIcon(icon)
	end)

	if _G.ATTAnchor1 then
		SkinAnchors()
	else
		hooksecurefunc(ATT, "CreateAnchors", SkinAnchors)
	end

	local function SkinListButtons(self)
		for _, button in ipairs(self.btns or {}) do
			local normal = button:GetNormalTexture()
			local texture = normal and normal:GetTexture()
			if texture and texture ~= "" then
				normal:SetTexture(E.Media.Textures.Highlight)
				normal:SetTexCoord(0, 1, 0, 1)
				normal:SetVertexColor(1, 0.82, 0, 0.35)
			end
		end
	end

	local function SkinOptions()
		local scrollFrame = _G.ATTScrollFrame
		if not scrollFrame or scrollFrame.isSkinned then return end

		scrollFrame:SetBackdrop(nil)
		scrollFrame:CreateBackdrop("Transparent")
		scrollFrame.backdrop:Point("TOPLEFT", -2, 5)
		scrollFrame.backdrop:Point("BOTTOMRIGHT", 2, -5)
		S:HandleScrollBar(_G.ATTScrollFrameScrollBar)

		for _, button in ipairs(ATT.btns or {}) do
			local highlight = button:GetHighlightTexture()
			if highlight then
				highlight:SetTexture(E.Media.Textures.Highlight)
				highlight:SetTexCoord(0, 1, 0, 1)
				highlight:SetVertexColor(1, 1, 1, 0.35)
			end
		end

		hooksecurefunc(ATT, "UpdateScrollBar", SkinListButtons)
		SkinListButtons(ATT)

		scrollFrame.isSkinned = true
	end

	if _G.ATTScrollFrame then
		SkinOptions()
	else
		hooksecurefunc(ATT, "CreateAbilityEditor", SkinOptions)
	end
end)
