local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local TT = E:GetModule("Tooltip")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("Altoholic") then return end

local _G = _G
local pairs = pairs
local unpack = unpack

local hooksecurefunc = hooksecurefunc

-- Altoholic 3.3.002b

local function UpdateItemBorder(border)
	local button = border:GetParent()
	if border:IsShown() then
		local r, g, b = border:GetVertexColor()
		button:SetBackdropBorderColor(r, g, b)
	else
		button:SetBackdropBorderColor(unpack(E.media.bordercolor))
	end
end

local function HandleItemBorder(button)
	local border = button and button.border
	if not border or border.altoSkinned or not button.template then return end
	border.altoSkinned = true

	border:SetTexture()
	hooksecurefunc(border, "SetVertexColor", UpdateItemBorder)
	hooksecurefunc(border, "Show", UpdateItemBorder)
	hooksecurefunc(border, "Hide", UpdateItemBorder)
	UpdateItemBorder(border)
end

local function IconSetInside(icon)
	icon:SetInside()
end

local function AltoItem(item)
	if not item or item.altoSkinned then return end
	item.altoSkinned = true

	local name = item:GetName()
	item:SetTemplate()
	item:StyleButton()

	if item.SetNormalTexture then
		item:SetNormalTexture("")
	end

	local icon = _G[name.."IconTexture"]
	if icon then
		icon:SetInside()
		icon:SetTexCoord(unpack(E.TexCoords))
		hooksecurefunc(icon, "SetAllPoints", IconSetInside)
	end

	local cooldown = _G[name.."Cooldown"]
	if cooldown then
		E:RegisterCooldown(cooldown)
	end

	HandleItemBorder(item)
end

local function IconListItem(item)
	local bg = _G[item:GetName().."_Background"]

	item:SetTemplate()
	item:StyleButton()

	bg:SetDrawLayer("BORDER")
	bg:SetInside()
	bg:SetTexCoord(unpack(E.TexCoords))
end

local function HandleIconButton(button)
	S:HandleButton(button)

	local icon = _G[button:GetName().."IconTexture"]
	icon:SetInside()
	icon:SetTexCoord(unpack(E.TexCoords))
end

local function HandleSortButtons(prefix)
	local i = 1
	local button = _G[prefix..i]
	while button do
		local name = button:GetName()
		_G[name.."Left"]:SetTexture()
		_G[name.."Middle"]:SetTexture()
		_G[name.."Right"]:SetTexture()
		S:HandleButtonHighlight(button)

		i = i + 1
		button = _G[prefix..i]
	end
end

local function HandleMenuItems(prefix)
	local i = 1
	local button = _G[prefix..i]
	while button do
		button:StripTextures()
		S:HandleButtonHighlight(button)

		i = i + 1
		button = _G[prefix..i]
	end
end

local function HandleBorderedList(frame)
	frame:StripTextures()
	frame:SetTemplate("Transparent")

	local name = frame:GetName()
	_G[name.."ScrollFrame"]:StripTextures()
	S:HandleScrollBar(_G[name.."ScrollFrameScrollBar"])
end

local function HandleScrollFrame(name)
	_G[name]:StripTextures()
	S:HandleScrollBar(_G[name.."ScrollBar"])
end

S:AddCallbackForAddon("Altoholic", "Altoholic", function()
	if not E.private.addOnSkins.Altoholic then return end

	TT:SecureHookScript(AltoTooltip, "OnShow", "SetStyle")
	AltoTooltipStatusBar:SetStatusBarTexture(E.media.normTex)
	E:RegisterStatusBar(AltoTooltipStatusBar)

	hooksecurefunc(Altoholic, "CreateButtonBorder", function(_, frame)
		HandleItemBorder(frame)
	end)

	AltoholicFrame:StripTextures()
	AltoholicFrame:CreateBackdrop("Transparent")
	AltoholicFrame.backdrop:Point("TOPLEFT", 11, -12)
	AltoholicFrame.backdrop:Point("BOTTOMRIGHT", -1, 11)

	AltoholicFramePortrait:Hide()

	S:HandleCloseButton(AltoholicFrameCloseButton, AltoholicFrame.backdrop)

	for i = 1, 5 do
		local tab = _G["AltoholicFrameTab"..i]

		if i == 1 then
			tab:Point("TOPLEFT", AltoholicFrame, "BOTTOMLEFT", 11, 13)
		else
			tab:Point("TOPLEFT", _G["AltoholicFrameTab"..(i - 1)], "TOPRIGHT", -15, 0)
		end

		S:HandleTab(tab)
	end

	S:HandleEditBox(AltoholicFrame_SearchEditBox)
	S:HandleButton(AltoholicFrame_ResetButton)
	AltoholicFrame_ResetButton:Point("TOPLEFT", "$parent_SearchEditBox", "BOTTOMLEFT", -40, -3)
	S:HandleButton(AltoholicFrame_SearchButton)

	local function ClassesItemItemTexure_SetTexCoord(self, left, right, top, bottom)
		if self.customTexCoord then return end
		self.customTexCoord = true
		self:SetTexCoord(left + 0.02, right - 0.02, top + 0.02, bottom - 0.02)
		self.customTexCoord = nil
	end

	for i = 1, 10 do
		local item = _G["AltoholicFrameClassesItem"..i]
		AltoItem(item)

		hooksecurefunc(_G[item:GetName().."IconTexture"], "SetTexCoord", ClassesItemItemTexure_SetTexCoord)
	end

	AltoMsgBox:SetTemplate("Transparent")
	S:HandleButton(AltoMsgBoxYesButton)
	S:HandleButton(AltoMsgBoxNoButton)

	AltoAccountSharing:SetTemplate("Transparent")

	S:HandleEditBox(AltoAccountSharing_AccNameEditBox)
	S:HandleButton(AltoAccountSharing_InfoButton)
	S:HandleCheckBox(AltoAccountSharing_UseTarget)
	S:HandleCheckBox(AltoAccountSharing_UseName)
	S:HandleEditBox(AltoAccountSharing_AccTargetEditBox)
	S:HandleButton(AltoAccountSharing_SendButton)
	S:HandleButton(AltoAccountSharing_CancelButton)

	S:HandleCollapseExpandButton(AltoAccountSharing_ToggleAll, "-")

	S:HandleCheckBox(AltoAccountSharing_CheckAll)

	HandleBorderedList(AltoholicFrameAvailableContent)

	for i = 1, 10 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameAvailableContentEntry"..i.."Collapse"], "-")
		S:HandleCheckBox(_G["AltoholicFrameAvailableContentEntry"..i.."Check"])
	end

	HandleBorderedList(AltoholicFrameSharedContent)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameSharedContentEntry"..i.."Collapse"], "-")
		S:HandleCheckBox(_G["AltoholicFrameSharedContentEntry"..i.."Check"])
	end

	S:HandleCollapseExpandButton(AltoholicSharedContent_ToggleAll, "-")

	HandleBorderedList(AltoholicFrameSharingClients)

	HandleScrollFrame("AltoholicHelp_ScrollFrame")
	HandleScrollFrame("AltoholicSupport_ScrollFrame")
	HandleScrollFrame("AltoholicWhatsNew_ScrollFrame")

	if DataStoreHelp_ScrollFrame then
		HandleScrollFrame("DataStoreHelp_ScrollFrame")
	end

	-- AccountSummary
	AltoholicFrameSummaryScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameSummaryScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameSummaryEntry"..i.."Collapse"], "-")
	end

	-- Activity
	AltoholicFrameActivityScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameActivityScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameActivityEntry"..i.."Collapse"], "-")
	end

	-- AuctionHouse
	AltoholicFrameAuctionsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameAuctionsScrollFrameScrollBar)

	for i = 1, 7 do
		AltoItem(_G["AltoholicFrameAuctionsEntry"..i.."Item"])
		S:HandleButtonHighlight(_G["AltoholicFrameAuctionsEntry"..i.."Highlight"])
	end

	-- BagUsage
	AltoholicFrameBagUsageScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameBagUsageScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameBagUsageEntry"..i.."Collapse"], "-")
	end

	-- Calendar
	S:HandleNextPrevButton(AltoholicFrameCalendar_PrevMonth)
	S:HandleNextPrevButton(AltoholicFrameCalendar_NextMonth)

	AltoholicFrameCalendarScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameCalendarScrollFrameScrollBar)

	for i = 1, 14 do
		local bg = _G["AltoholicFrameCalendarEntry"..i.."_Background"]
		bg:SetTexture(E.media.blankTex)
		bg:SetVertexColor(1, 1, 1, 0.1)
	end

	local function SkinDayButton(_, index)
		local button = _G["AltoCalendarDayButton"..index]
		if not button then return end

		if not button.altoSkinned then
			button.altoSkinned = true

			button:Size(50 - E.Border)
			button:SetTemplate("Default", nil, true)
			button:SetBackdropColor(0, 0, 0, 0)
			button:GetNormalTexture():SetInside()

			local highlight = button:GetHighlightTexture()
			highlight:SetTexture(1, 1, 1, 0.3)
			highlight:SetInside()
		end

		if index > 1 then
			button:ClearAllPoints()
			if index % 7 == 1 then
				button:Point("TOPLEFT", _G["AltoCalendarDayButton"..(index - 7)], "BOTTOMLEFT", 0, -E.Border)
			else
				button:Point("TOPLEFT", _G["AltoCalendarDayButton"..(index - 1)], "TOPRIGHT", E.Border, 0)
			end
		end
	end

	hooksecurefunc(Altoholic.Calendar.Days, "Init", SkinDayButton)

	for i = 1, 42 do
		SkinDayButton(nil, i)
	end

	-- Containers
	S:HandleDropDownBox(AltoholicFrameContainers_SelectContainerView)
	S:HandleDropDownBox(AltoholicFrameContainers_SelectRarity)

	AltoholicFrameContainersScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameContainersScrollFrameScrollBar)

	for i = 1, 7 do
		for j = 1, 14 do
			AltoItem(_G["AltoholicFrameContainersEntry"..i.."Item"..j])
		end
	end

	-- Currencies
	S:HandleDropDownBox(AltoholicFrameCurrencies_SelectCurrencies)

	AltoholicFrameCurrenciesScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameCurrenciesScrollFrameScrollBar)

	for i = 1, 8 do
		for j = 1, 10 do
			IconListItem(_G["AltoholicFrameCurrenciesEntry"..i.."Item"..j])
		end
	end

	-- Equipment
	AltoholicFrameEquipmentScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameEquipmentScrollFrameScrollBar)

	for i = 1, 7 do
		for j = 1, 10 do
			AltoItem(_G["AltoholicFrameEquipmentEntry"..i.."Item"..j])
		end
	end

	-- GuildBank
	for i = 1, 7 do
		for j = 1, 14 do
			AltoItem(_G["AltoGuildBankEntry"..i.."Item"..j])
		end
	end

	-- GuildBankTabs
	AltoholicFrameGuildBankTabsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameGuildBankTabsScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameGuildBankTabsEntry"..i.."Collapse"], "-")
		S:HandleButton(_G["AltoholicFrameGuildBankTabsEntry"..i.."UpdateTab"])
	end

	-- GuildMembers
	AltoholicFrameGuildMembersScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameGuildMembersScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameGuildMembersEntry"..i.."Collapse"], "-")
	end

	for i = 1, 19 do
		AltoItem(_G["AltoholicFrameGuildMembersItem"..i])
	end

	-- GuildProfessions
	AltoholicFrameGuildProfessionsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameGuildProfessionsScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameGuildProfessionsEntry"..i.."Collapse"], "-")
	end

	-- Mails
	AltoholicFrameMailScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameMailScrollFrameScrollBar)

	for i = 1, 7 do
		AltoItem(_G["AltoholicFrameMailEntry"..i.."Item"])
		S:HandleButtonHighlight(_G["AltoholicFrameMailEntry"..i.."Highlight"])
	end

	-- Pets
	S:HandleDropDownBox(AltoholicFramePets_SelectPetView)
	S:HandleRotateButton(AltoholicFramePetsNormal_ModelFrameRotateLeftButton)
	S:HandleRotateButton(AltoholicFramePetsNormal_ModelFrameRotateRightButton)

	for i = 1, 12 do
		local button = _G["AltoholicFramePetsNormal_Button"..i]
		button:SetTemplate()
		button:StyleButton(nil, true)
		button:GetDisabledTexture():SetInside()
		button:SetNormalTexture("")
		button:GetNormalTexture():SetDrawLayer("BORDER")
		button:GetNormalTexture():SetInside()
		button:GetNormalTexture():SetTexCoord(unpack(E.TexCoords))
	end

	S:HandleNextPrevButton(AltoholicFramePetsNormalPrevPage, nil, nil, true)
	AltoholicFramePetsNormalPrevPage:Size(32)
	S:HandleNextPrevButton(AltoholicFramePetsNormalNextPage, nil, nil, true)
	AltoholicFramePetsNormalNextPage:Size(32)

	AltoholicFramePetsAllInOneScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFramePetsAllInOneScrollFrameScrollBar)

	for i = 1, 8 do
		for j = 1, 10 do
			IconListItem(_G["AltoholicFramePetsAllInOneEntry"..i.."Item"..j])
		end
	end

	-- Quests
	AltoholicFrameQuestsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameQuestsScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameQuestsEntry"..i.."Collapse"], "-")
	end

	-- Recipes
	S:HandleCollapseExpandButton(AltoholicFrameRecipesInfo_ToggleAll, "-")
	S:HandleDropDownBox(AltoholicFrameRecipesInfo_SelectColor)
	S:HandleDropDownBox(AltoholicFrameRecipesInfo_SelectSubclass)
	S:HandleDropDownBox(AltoholicFrameRecipesInfo_SelectInvSlot)

	local linkButton = AltoholicFrameRecipesInfo_LinkButton
	linkButton:GetNormalTexture():SetTexCoord(6 / 32, 24 / 32, 12 / 32, 24 / 32)
	linkButton:GetHighlightTexture():Kill()
	linkButton:CreateBackdrop()
	linkButton:Size(19, 14)

	AltoholicFrameRecipesScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameRecipesScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameRecipesEntry"..i.."Collapse"], "-")
		AltoItem(_G["AltoholicFrameRecipesEntry"..i.."Craft"])

		for j = 1, 8 do
			AltoItem(_G["AltoholicFrameRecipesEntry"..i.."Item"..j])
		end
	end

	-- Reputations
	S:HandleDropDownBox(AltoholicFrameReputations_SelectFaction)
	AltoholicFrameReputationsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameReputationsScrollFrameScrollBar)

	for i = 1, 8 do
		for j = 1, 10 do
			IconListItem(_G["AltoholicFrameReputationsEntry"..i.."Item"..j])
		end
	end

	-- Search
	AltoholicFrameSearchScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameSearchScrollFrameScrollBar)

	for i = 1, 7 do
		AltoItem(_G["AltoholicFrameSearchEntry"..i.."Item"])
		S:HandleButtonHighlight(_G["AltoholicFrameSearchEntry"..i.."Highlight"])
	end

	-- Skills
	AltoholicFrameSkillsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameSkillsScrollFrameScrollBar)

	for i = 1, 14 do
		S:HandleCollapseExpandButton(_G["AltoholicFrameSkillsEntry"..i.."Collapse"], "-")
	end

	-- TabCharacters
	S:HandleDropDownBox(AltoholicTabCharacters_SelectRealm)
	S:HandleDropDownBox(AltoholicTabCharacters_SelectChar)

	local tabCharacters = {"_Bags", "_Equipment", "_Quests", "_Talents", "_Auctions", "_Bids", "_Mails", "_Pets", "_Mounts", "_Factions", "_Tokens", "_Cooking", "_FirstAid", "_Prof1", "_Prof2", "_Prof3", "_Prof4"}
	for _, tab in pairs(tabCharacters) do
		AltoItem(_G["AltoholicTabCharacters"..tab])
	end

	HandleSortButtons("AltoholicTabCharacters_Sort")

	-- TabGuildBank
	S:HandleDropDownBox(AltoholicTabGuildBank_SelectGuild)
	S:HandleButton(AltoholicTabGuildBank_DeleteGuildButton)
	S:HandleCheckBox(AltoholicTabGuildBank_HideInTooltip)

	HandleMenuItems("AltoholicTabGuildBankMenuItem")

	-- TabSearch
	HandleMenuItems("AltoholicTabSearchMenuItem")

	AltoholicSearchMenuScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicSearchMenuScrollFrameScrollBar)
	S:HandleEditBox(AltoholicTabSearch_MinLevel)
	S:HandleEditBox(AltoholicTabSearch_MaxLevel)
	S:HandleDropDownBox(AltoholicTabSearch_SelectRarity)
	S:HandleDropDownBox(AltoholicTabSearch_SelectSlot, 140)
	S:HandleDropDownBox(AltoholicTabSearch_SelectLocation, 200)

	HandleSortButtons("AltoholicTabSearch_Sort")

	-- TabSummary
	HandleMenuItems("AltoholicTabSummaryMenuItem")
	HandleSortButtons("AltoholicTabSummary_Sort")

	S:HandleCollapseExpandButton(AltoholicTabSummaryToggleView, "-")

	S:HandleDropDownBox(AltoholicTabSummary_SelectLocation, 200)
	HandleIconButton(AltoholicTabSummary_OptionsDataStore)
	HandleIconButton(AltoholicTabSummary_Options)
	HandleIconButton(AltoholicTabSummary_RequestSharing)

	-- Telents
	S:HandleCheckBox(AltoholicFrameTalents_Primary)
	S:HandleCheckBox(AltoholicFrameTalents_Secondary)

	for i = 1, 3 do
		AltoItem(_G["AltoholicFrameTalents_SpecIcon"..i])
	end

	S:HandleScrollBar(AltoholicFrameTalents_ScrollFrameScrollBar)

	for i = 1, 40 do
		AltoItem(_G["AltoholicFrameTalents_ScrollFrameTalent"..i])
	end
end)

S:AddCallbackForAddon("Altoholic_Achievements", "Altoholic_Achievements", function()
	if not E.private.addOnSkins.Altoholic then return end

	AltoholicFrameAchievementsScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicFrameAchievementsScrollFrameScrollBar)

	for i = 1, 8 do
		for j = 1, 10 do
			IconListItem(_G["AltoholicFrameAchievementsEntry"..i.."Item"..j])
		end
	end

	HandleMenuItems("AltoholicTabAchievementsMenuItem")

	AltoholicAchievementsMenuScrollFrame:StripTextures()
	S:HandleScrollBar(AltoholicAchievementsMenuScrollFrameScrollBar)
end)
