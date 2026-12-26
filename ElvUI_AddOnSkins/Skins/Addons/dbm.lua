local E = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("DBM-Core") then return end

local _G = _G
local hooksecurefunc = hooksecurefunc
local ipairs, unpack = ipairs, unpack
local max = math.max

local function styleIcon(icon, frame, left, size, db)
	if not icon.backdrop then
		icon:CreateBackdrop(nil, nil, true)
		icon.backdrop:SetBackdropColor(0, 0, 0, 0)
		icon:SetTexCoord(unpack(E.TexCoords))
	end

	local align = db.DBMSkinHalf and "BOTTOM" or ""
	local offset = db.dbmIconXOffset + E.Border
	icon:ClearAllPoints()
	if left then
		icon:Point(align .. "RIGHT", frame, align .. "LEFT", -offset, db.DBMSkinHalf and E.Border or 0)
	else
		icon:Point(align .. "LEFT", frame, align .. "RIGHT", offset, db.DBMSkinHalf and E.Border or 0)
	end
	local innerSize = max(1, size - 2 * E.Border)
	icon:SetSize(innerSize, innerSize)
	icon.backdrop:SetShown(icon:IsShown())
end

local function resizeSpark(spark)
	if E.db.addOnSkins.DBMSkinHalf then
		spark:SetHeight(spark:GetParent():GetParent():GetHeight() * 3)
	end
end

local function styleTimer(bar)
	local frame = bar.frame
	if not frame:IsShown() then return end

	local db = E.db.addOnSkins
	local options = bar.owner.Options
	local width = bar.enlarged and options.HugeWidth or options.Width
	local height = bar.enlarged and options.HugeHeight or options.Height
	local prefix = frame:GetName() .. "Bar"
	local progress, spark = _G[prefix], _G[prefix .. "Spark"]
	local name, timer = _G[prefix .. "Name"], _G[prefix .. "Timer"]

	frame:SetSize(width, db.DBMSkinHalf and max(5, height / 4) or height)
	if frame.template ~= db.dbmTemplate then
		frame:SetTemplate(db.dbmTemplate)
	end
	progress:SetInside(frame)
	progress:SetSize(0, 0)
	styleIcon(_G[prefix .. "Icon1"], frame, true, height * db.dbmIconSize, db)
	styleIcon(_G[prefix .. "Icon2"], frame, false, height * db.dbmIconSize, db)

	name:ClearAllPoints()
	timer:ClearAllPoints()
	name:SetJustifyH("LEFT")
	timer:SetJustifyH("RIGHT")
	name:SetShadowColor(0, 0, 0, 0)
	timer:SetShadowColor(0, 0, 0, 0)
	if db.DBMSkinHalf then
		if not spark.elvuiSkinned then
			spark.elvuiSkinned = true
			hooksecurefunc(spark, "SetSize", resizeSpark)
		end
		resizeSpark(spark)
		name:SetPoint("BOTTOMLEFT", progress, "TOPLEFT", 0, db.dbmBarTextYOffset)
		name:SetPoint("BOTTOMRIGHT", timer, "BOTTOMLEFT", -4, 0)
		timer:SetPoint("BOTTOMRIGHT", progress, "TOPRIGHT", 0, db.dbmBarTextYOffset)
	else
		name:SetPoint("LEFT", frame, "LEFT", 4, 0)
		name:SetPoint("RIGHT", timer, "LEFT", -4, 0)
		timer:SetPoint("RIGHT", frame, "RIGHT", -4, 0)
	end
end

local function hookTimer(bar)
	if not bar or bar.elvuiSkinned then return end
	bar.elvuiSkinned = true
	hooksecurefunc(bar, "ApplyStyle", styleTimer)
	styleTimer(bar)
end

local function skinTimers(owner)
	for bar in owner:GetBarIterator() do
		hookTimer(bar)
	end
	hooksecurefunc(owner, "CreateBar", function(self, _, id)
		hookTimer(self:GetBar(id))
	end)
end

local function styleHealthBars()
	local db = E.db.addOnSkins
	local font = E.LSM:Fetch("font", db.dbmFont)
	local index = 1
	local frame = _G.DBM_BossHealth_Bar_1
	while frame do
		local point, anchor, relative = frame:GetPoint()
		if point and frame:IsShown() then
			local prefix = frame:GetName() .. "Bar"
			local bar, name, timer = _G[prefix], _G[prefix .. "Name"], _G[prefix .. "Timer"]
			local spacing = anchor == frame:GetParent() and 8 or 4

			frame:ClearAllPoints()
			frame:Point(point, anchor, relative, 0, DBM.Options.HealthFrameGrowUp and spacing or -spacing)
			frame:Height(db.dbmBarHeight)
			frame:SetTemplate("Transparent")
			_G[prefix .. "Border"]:SetNormalTexture(nil)
			bar:SetStatusBarTexture(E.media.normTex)
			bar:SetInside(frame)

			name:ClearAllPoints()
			name:Point("LEFT", frame, "LEFT", 4, 0)
			name:Point("RIGHT", timer, "LEFT", -4, 0)
			name:SetJustifyH("LEFT")
			name:SetFont(font, db.dbmFontSize, db.dbmFontOutline)
			timer:ClearAllPoints()
			timer:Point("RIGHT", frame, "RIGHT", -4, 0)
			timer:SetFont(font, db.dbmFontSize, db.dbmFontOutline)
		end

		index = index + 1
		frame = _G["DBM_BossHealth_Bar_" .. index]
	end
end

S:AddCallbackForAddon("DBM-Core", "DBM-Core", function()
	if not E.private.addOnSkins.DBM then return end

	skinTimers(DBT)
	hooksecurefunc(DBM.BossHealth, "AddBoss", styleHealthBars)
	hooksecurefunc(DBM.BossHealth, "RemoveBoss", styleHealthBars)
	hooksecurefunc(DBM.BossHealth, "RemoveLowest", styleHealthBars)
	hooksecurefunc(DBM.BossHealth, "UpdateSettings", styleHealthBars)

	hooksecurefunc(DBM.RangeCheck, "Show", function()
		if DBMRangeCheck and not DBMRangeCheck.template then
			DBMRangeCheck:SetTemplate("Transparent")
		end
	end)

	local function styleWarning(slot, text)
		if type(text) ~= "string" or not text:find(":12:12|t", 1, true) then return end
		local styled, count = text:gsub("(|T[^|]-):12:12|t", "%1:18:18:0:0:64:64:5:59:5:59|t")
		if count > 0 then slot:SetText(styled) end
	end
	for _, slot in ipairs({DBMWarning1, DBMWarning2, DBMWarning3, DBMSpecialWarning1, DBMSpecialWarning2}) do
		hooksecurefunc(slot, "SetText", styleWarning)
	end

	hooksecurefunc(DBM, "ShowUpdateReminder", function()
		if DBMUpdateReminder.template then return end
		DBMUpdateReminder:SetTemplate("Transparent")
		DBMUpdateReminder:EnableMouse(true)
		local editBox, button = DBMUpdateReminder:GetChildren()
		editBox:Height(22)
		S:HandleEditBox(editBox)
		S:HandleButton(button)
	end)
end)

S:AddCallbackForAddon("DBM-SpellTimers", "DBM-SpellTimers", function()
	if E.private.addOnSkins.DBM and DBTST then
		skinTimers(DBTST)
	end
end)

local function skinControls(parent)
	for _, child in ipairs({parent:GetChildren()}) do
		local kind = child.mytype
		if kind == "area" or kind == "ability" then
			if not child.template then
				child:SetTemplate("Transparent", nil, true)
				child:SetBackdropColor(0, 0, 0, 0)
				if kind == "ability" then
					local button = _G[child:GetName() .. "Button"]
					S:HandleCollapseTexture(button.toggle, true)
				end
			end
			if not child.isStats then skinControls(child) end
		elseif kind == "button" then
			S:HandleButton(child)
		elseif kind == "checkbutton" and not child.isSkinned then
			S:HandleCheckBox(child)
			S:MoveBackdropFillToFrame(child)
			skinControls(child)
		elseif kind == "textbox" then
			S:HandleEditBox(child)
			if child.backdrop then S:MoveBackdropFillToFrame(child) end
		elseif kind == "slider" and not child.template then
			S:HandleSliderFrame(child)
		elseif kind == "dropdown" and not child.backdrop then
			local button = _G[child:GetName() .. "Button"]
			child:StripTextures()
			child:CreateBackdrop()
			child.backdrop:Point("TOPLEFT", 20, -3)
			child.backdrop:Point("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -2)
			S:MoveBackdropFillToFrame(child)
			S:HandleNextPrevButton(button, "down")
		end
	end
end

local function skinList(list, template)
	local track = _G[list:GetName() .. "List"]
	local scroll = _G[track:GetName() .. "ScrollBar"]
	list:SetTemplate(template)
	track:SetBackdrop(nil)
	S:HandleScrollBar(scroll)
	scroll:ClearAllPoints()
	scroll:Point("TOPRIGHT", -3, -18)
	scroll:Point("BOTTOMLEFT", 3, 18)
end

S:AddCallbackForAddon("DBM-GUI", "DBM-GUI", function()
	if not E.private.addOnSkins.DBM then return end

	local frame = DBM_GUI_OptionsFrame
	frame:SetTemplate("Transparent")
	DBM_GUI_OptionsFrameHeader:Hide()
	DBM_GUI_OptionsFrameHeaderText:ClearAllPoints()
	DBM_GUI_OptionsFrameHeaderText:Point("TOP", frame, "TOP", 0, -7)
	DBM_GUI_OptionsFramePanelContainer:SetTemplate("Transparent")

	local function updateTabs(self)
		for i = 1, #self.tabs do
			local tab = _G["DBM_GUI_OptionsFrameTab" .. i]
			S:HandleTab(tab)
			S:UpdateTabSelected(tab, self.tab == i)
		end
	end
	updateTabs(frame)
	hooksecurefunc(frame, "ShowTab", updateTabs)

	S:HandleButton(DBM_GUI_OptionsFrameOkay)
	S:HandleButton(DBM_GUI_OptionsFrameWebsiteButton)
	skinList(DBM_GUI_OptionsFrameList, "Transparent")
	skinList(DBM_GUI_DropDown, "Default")
	for _, button in ipairs(DBM_GUI_OptionsFrameList.buttons) do
		S:HandleCollapseTexture(button.toggle, true)
	end

	local scroll = DBM_GUI_OptionsFramePanelContainerFOVScrollBar
	for _, child in ipairs({scroll:GetChildren()}) do
		if child.backdropInfo then child:SetBackdrop(nil) end
	end
	S:HandleScrollBar(scroll)
	scroll:ClearAllPoints()
	scroll:Point("TOPRIGHT", -3, -16)
	scroll:Point("BOTTOMRIGHT", -3, 16)

	hooksecurefunc(frame, "LayoutPanel", function(_, panel)
		skinControls(panel)
	end)
	if DBM_GUI.currentViewing then skinControls(DBM_GUI.currentViewing) end
end)