local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("Postal") then return end

local _G = _G
local ipairs, pairs = ipairs, pairs

local hooksecurefunc = hooksecurefunc

local function SkinArrow(button, noBackdrop)
	if not button or button.isSkinned then return end

	S:HandleNextPrevButton(button, "down", nil, noBackdrop)
	button:Size(20)
end

local function SkinMain()
	if not Postal_ModuleMenuButton then return end

	SkinArrow(Postal_ModuleMenuButton, true)
	Postal_ModuleMenuButton:ClearAllPoints()
	Postal_ModuleMenuButton:Point("TOPRIGHT", MailFrame, "TOPRIGHT", -22, -1)
end

local function SkinSelect()
	if not PostalSelectOpenButton then return end

	S:HandleButton(PostalSelectOpenButton, true)
	S:HandleButton(PostalSelectReturnButton, true)

	for i = 1, INBOXITEMS_TO_DISPLAY do
		local checkBox = _G["PostalInboxCB"..i]
		if checkBox then
			S:HandleCheckBox(checkBox)
		end
	end
end

local function SkinOpenAll()
	if not PostalOpenAllButton then return end

	S:HandleButton(PostalOpenAllButton, true)

	if Postal_OpenAllMenuButton then
		SkinArrow(Postal_OpenAllMenuButton)
		Postal_OpenAllMenuButton:Size(PostalOpenAllButton:GetHeight())
		Postal_OpenAllMenuButton:ClearAllPoints()
		Postal_OpenAllMenuButton:Point("LEFT", PostalOpenAllButton, "RIGHT", 2, 0)
	end
end

local function SkinBlackBook()
	if not Postal_BlackBookButton then return end

	SkinArrow(Postal_BlackBookButton, true)
	Postal_BlackBookButton:Size(16)
	Postal_BlackBookButton:ClearAllPoints()
	Postal_BlackBookButton:Point("RIGHT", SendMailNameEditBox, "RIGHT", -1, 0)
	Postal_BlackBookButton:SetFrameLevel(SendMailNameEditBox:GetFrameLevel() + 2)
end

local function SkinDoNotWant()
	for i = 1, INBOXITEMS_TO_DISPLAY do
		local expire = _G["MailItem"..i.."ExpireTime"]
		if expire then
			for _, icon in ipairs({expire:GetChildren()}) do
				if icon.texture and icon.id then
					icon:ClearAllPoints()
					icon:Point("RIGHT", expire, "LEFT", -2, 0)
				end
			end
		end
	end
end

local function SkinAboutFrame()
	if not PostalAboutFrame then return end

	PostalAboutFrame:SetTemplate("Transparent")

	if PostalAboutScrollScrollBar then
		S:HandleScrollBar(PostalAboutScrollScrollBar)
	end

	for _, child in ipairs({PostalAboutFrame:GetChildren()}) do
		if child:IsObjectType("Button") then
			S:HandleCloseButton(child)
		end
	end
end

S:AddCallbackForAddon("Postal", "Postal", function()
	if not E.private.addOnSkins.Postal then return end

	local Postal = LibStub("AceAddon-3.0"):GetAddon("Postal", true)
	if not Postal then return end

	SkinMain()
	if Postal.OnInitialize then
		hooksecurefunc(Postal, "OnInitialize", SkinMain)
	end

	for name, func in pairs({Select = SkinSelect, OpenAll = SkinOpenAll, BlackBook = SkinBlackBook, DoNotWant = SkinDoNotWant}) do
		local module = Postal:GetModule(name, true)
		if module then
			func()
			if module.OnEnable then
				hooksecurefunc(module, "OnEnable", func)
			end
		end
	end

	if Postal.CreateAboutFrame then
		hooksecurefunc(Postal, "CreateAboutFrame", SkinAboutFrame)
	else
		SkinAboutFrame()
	end
end)
