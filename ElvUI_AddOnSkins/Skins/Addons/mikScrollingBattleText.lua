local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("MikScrollingBattleText") then return end

local ipairs, type, unpack = ipairs, type, unpack
local strfind = string.find

local hooksecurefunc = hooksecurefunc

S:AddCallbackForAddon("MSBTOptions", "MikScrollingBattleText", function()
	if not E.private.addOnSkins.MikScrollingBattleText then return end

	local Controls = MSBTOptions.Controls
	local Main = MSBTOptions.Main

	local function SkinSeparators(frame)
		for _, region in ipairs({frame:GetRegions()}) do
			if region:IsObjectType("Texture") then
				local texture = region:GetTexture()
				if type(texture) == "string" and strfind(texture, "SkillFrame%-BotLeft") then
					region:SetTexture(E.media.blankTex)
					region:SetTexCoord(0, 1, 0, 1)
					region:SetVertexColor(unpack(E.media.bordercolor))
					region:SetHeight(E.mult)
				end
			end
		end
	end

	local function SkinCloseButtons(frame)
		for _, child in ipairs({frame:GetChildren()}) do
			if child:IsObjectType("Button") then
				local normal = child:GetNormalTexture()
				local texture = normal and normal:GetTexture()
				if type(texture) == "string" and strfind(texture, "UI%-Panel%-MinimizeButton") then
					S:HandleCloseButton(child, frame)
				end
			end
		end
	end

	local function SkinListbox(listbox)
		local slider = listbox.sliderFrame
		slider.UpButton = listbox.upButton
		slider.DownButton = listbox.downButton
		S:HandleScrollBar(slider, 2, 2)
		slider:GetThumbTexture():Size(16, 24)
		listbox.upButton:Size(16)
		listbox.downButton:Size(16)

		local highlight = listbox.highlightFrame:GetRegions()
		highlight:SetTexture(E.Media.Textures.Highlight)
		highlight:SetBlendMode("BLEND")
		highlight:SetVertexColor(E.media.rgbvaluecolor[1], E.media.rgbvaluecolor[2], E.media.rgbvaluecolor[3], 0.35)
	end

	local listboxFrameSkinned
	local function SkinDropdownListbox(button)
		if listboxFrameSkinned then return end

		local dropdown = button:GetParent()
		for _, child in ipairs({dropdown:GetParent():GetChildren()}) do
			if child.listbox and child.dropdown == dropdown then
				child:SetTemplate("Transparent")
				SkinListbox(child.listbox)
				listboxFrameSkinned = true
				return
			end
		end
	end

	local function SkinDropdown(dropdown)
		dropdown:StripTextures()
		dropdown:CreateBackdrop()
		dropdown.backdrop:ClearAllPoints()
		dropdown.backdrop:Point("TOPLEFT", dropdown, "BOTTOMLEFT", 0, 23)
		dropdown.backdrop:Point("BOTTOMRIGHT", dropdown, "BOTTOMRIGHT", 0, 1)

		local button = dropdown.buttonFrame
		S:HandleNextPrevButton(button, "down")
		button:Size(18)
		button:ClearAllPoints()
		button:Point("RIGHT", dropdown.backdrop, "RIGHT", -2, 0)
		button:HookScript("OnClick", SkinDropdownListbox)
	end

	local function Wrap(name, skin)
		local create = Controls[name]
		Controls[name] = function(...)
			local object = create(...)
			skin(object)
			return object
		end
	end

	Wrap("CreateListbox", SkinListbox)
	Wrap("CreateDropdown", SkinDropdown)
	Wrap("CreateCheckbox", function(checkbox) S:HandleCheckBox(checkbox.checkFrame) end)
	Wrap("CreateOptionButton", function(button) S:HandleButton(button) end)
	Wrap("CreateSlider", function(slider) S:HandleSliderFrame(slider.sliderFrame) end)
	Wrap("CreateEditbox", function(editbox) S:HandleEditBox(editbox.editboxFrame) end)
	Wrap("CreateColorswatch", function(swatch) S:HandleColorSwatch(swatch) end)

	local function SkinPopup(frame)
		SkinCloseButtons(frame)
		SkinSeparators(frame)
	end

	hooksecurefunc(Main, "RegisterPopupFrame", function(frame)
		if frame.template then return end

		frame:SetTemplate("Transparent")
		frame:HookScript("OnShow", SkinPopup)
	end)

	hooksecurefunc(Main, "ShowMainFrame", function()
		local frame = MSBTMainOptionsFrame
		if not frame or frame.template then return end

		for _, region in ipairs({frame:GetRegions()}) do
			if region:IsObjectType("Texture") then
				if region:GetDrawLayer() == "OVERLAY" then
					region:SetTexture(E.media.blankTex)
					region:SetTexCoord(0, 1, 0, 1)
					region:SetVertexColor(unpack(E.media.bordercolor))
					region:SetWidth(E.mult)
				else
					region:SetTexture(nil)
				end
			end
		end

		frame:SetTemplate("Transparent")
		frame:SetHitRectInsets(0, 0, 0, 0)
		SkinCloseButtons(frame)

		for _, child in ipairs({frame:GetChildren()}) do
			if not child.sliderFrame and not child:IsObjectType("Button") then
				child:HookScript("OnShow", SkinSeparators)
				if child:IsShown() then
					SkinSeparators(child)
				end
			end
		end
	end)
end)
