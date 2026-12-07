local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")
local AS = E:GetModule("AddOnSkins")

if not AS:IsAddonLODorEnabled("Recount") then return end

local _G = _G
local ipairs, unpack = ipairs, unpack

local hooksecurefunc = hooksecurefunc

-- Recount 4.0.1
-- https://www.wowace.com/projects/recount/files/458517

S:AddCallbackForAddon("Recount", "Recount", function()
	if not E.private.addOnSkins.Recount then return end

	local Recount = _G.Recount
	local Colors = Recount.Colors
	local skinned = {}

	local function desaturate(button)
		if not button then return end

		local normal, pushed, highlight = button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture()
		if normal then normal:SetDesaturated(true) end
		if pushed then pushed:SetDesaturated(true) end
		if highlight then highlight:SetDesaturated(true) end
	end

	local function skinCheckBox(check)
		S:HandleCheckBox(check)

		if check.backdrop and check:GetWidth() < 24 then
			check.backdrop:SetInside(check, 2, 2)
		end
	end

	local function skinScrollBar(scrollFrame)
		local bar = _G[scrollFrame:GetName().."ScrollBar"]
		if bar and not bar.backdrop then
			S:HandleScrollBar(bar)
		end
	end

	local function skinChildren(frame)
		for _, child in ipairs({frame:GetChildren()}) do
			if not skinned[child] then
				local objectType = child:GetObjectType()

				if objectType == "CheckButton" then
					skinned[child] = true
					skinCheckBox(child)
				elseif objectType == "Button" and child.Left and child.Middle and child.Right then
					skinned[child] = true
					S:HandleButton(child, true)
				elseif objectType == "Slider" and not child:GetParent():IsObjectType("ScrollFrame") then
					skinned[child] = true
					S:HandleSliderFrame(child)
				elseif objectType == "EditBox" then
					skinned[child] = true
					S:HandleEditBox(child)
				elseif objectType == "ScrollFrame" and child:GetName() then
					skinned[child] = true
					skinScrollBar(child)
				else
					skinChildren(child)
				end
			end
		end
	end

	local function skinLines(frame)
		if not (frame and frame.GraphLib_Lines_Used) then return end

		for _, line in ipairs(frame.GraphLib_Lines_Used) do
			Colors:UnregisterItem(line)
			line:SetVertexColor(unpack(E.media.bordercolor))
		end
	end

	local function skinGrips(frame)
		if frame.DragBottomLeft then
			frame.DragBottomLeft:SetNormalTexture(nil)
			frame.DragBottomLeft:GetHighlightTexture():SetDesaturated(true)
		end
		if frame.DragBottomRight then
			frame.DragBottomRight:SetNormalTexture(nil)
			frame.DragBottomRight:GetHighlightTexture():SetDesaturated(true)
		end
	end

	local function skinCloseButton(frame, x, y)
		S:HandleCloseButton(frame.CloseButton)
		frame.CloseButton:SetHitRectInsets(0, 0, 0, 0)
		frame.CloseButton:ClearAllPoints()
		frame.CloseButton:Point("TOPRIGHT", frame, "TOPRIGHT", x, y)
	end

	local function skinFrame(frame)
		frame:SetTemplate("Transparent")
		Colors:UnregisterItem(frame)

		frame.Title:ClearAllPoints()
		frame.Title:Point("TOPLEFT", frame, "TOPLEFT", 6, -6)

		skinCloseButton(frame, -2, -2)
		skinGrips(frame)
		skinChildren(frame)
	end

	local function tabSelected(texture, r, g)
		texture.tab.selectedTex:SetShown(g > r)
	end

	local function skinTab(tab)
		tab:SetTemplate("Default", true)

		tab.selectedTex = tab:CreateTexture()
		S:HandleSelectedTexture(tab.selectedTex)

		local background = tab.Background
		background:SetAlpha(0)
		background.tab = tab
		hooksecurefunc(background, "SetVertexColor", tabSelected)
		tabSelected(background, background:GetVertexColor())
	end

	local function skinMainFrame(frame)
		frame:SetBackdrop(nil)
		Colors:UnregisterItem(frame)

		local backdrop = CreateFrame("Frame", nil, frame)
		backdrop:SetFrameLevel(frame:GetFrameLevel() - 1)
		backdrop:Point("BOTTOMLEFT", frame, E.PixelMode and 1 or 0, E.PixelMode and 1 or 0)
		backdrop:Point("TOPRIGHT", frame, E.PixelMode and -1 or 0, -(E.PixelMode and 31 or 30))
		backdrop:SetTemplate(E.db.addOnSkins.recountTemplate, E.db.addOnSkins.recountTemplate == "Default" and E.db.addOnSkins.recountTemplateGloss or false)
		frame.backdrop = backdrop

		local header = CreateFrame("Frame", nil, backdrop)
		header:Height(22)
		header:Point("TOPLEFT", frame, E.PixelMode and 1 or 0, -(E.PixelMode and 8 or 7))
		header:Point("TOPRIGHT", frame, E.PixelMode and -1 or 0, 0)
		header:SetTemplate(E.db.addOnSkins.recountTitleTemplate, E.db.addOnSkins.recountTitleTemplate == "Default" and E.db.addOnSkins.recountTitleTemplateGloss or false)
		frame.header = header

		frame.Title:ClearAllPoints()
		frame.Title:Point("LEFT", header, 6, 0)

		S:HandleCloseButton(frame.CloseButton)
		frame.CloseButton:SetHitRectInsets(0, 0, 0, 0)
		frame.CloseButton:ClearAllPoints()
		frame.CloseButton:Point("RIGHT", header, -6, 0)
		frame.CloseButton.Texture:Size(10)

		S:HandleNextPrevButton(frame.RightButton, "right", nil, true)
		S:HandleNextPrevButton(frame.LeftButton, "left", nil, true)
		frame.RightButton:Size(16)
		frame.LeftButton:Size(16)

		for _, button in ipairs({frame.ResetButton, frame.FileButton, frame.ConfigButton, frame.ReportButton}) do
			desaturate(button)
		end

		Recount:SetupMainWindowButtons()

		skinGrips(frame)
		S:HandleScrollBar(Recount_MainWindow_ScrollBarScrollBar)
	end

	local function skinDetailFrame(frame)
		skinFrame(frame)

		S:HandleNextPrevButton(frame.RightButton, "right", nil, true)
		S:HandleNextPrevButton(frame.LeftButton, "left", nil, true)
		frame.RightButton:Size(16)
		frame.LeftButton:Size(16)
		frame.RightButton:ClearAllPoints()
		frame.RightButton:Point("RIGHT", frame.CloseButton, "LEFT", -2, 0)
		frame.LeftButton:ClearAllPoints()
		frame.LeftButton:Point("RIGHT", frame.RightButton, "LEFT", -1, 0)

		desaturate(frame.ReportButton)
		desaturate(frame.SummaryButton)

		skinLines(frame.PieMode)
		skinLines(frame.DeathMode)
		skinLines(frame.SummaryMode)
	end

	local function skinGraphFrame(frame)
		skinFrame(frame)

		desaturate(frame.RefreshButton)
		desaturate(frame.SelectAllButton)
	end

	local function skinConfigFrame(frame)
		skinFrame(frame)
		skinLines(frame)

		for _, key in ipairs({"Data", "Appearance", "Window", "ColorOpt"}) do
			if frame[key] and frame[key].Tab then
				skinTab(frame[key].Tab)
			end
		end
	end

	local function skinWindow(window)
		if skinned[window] then return end
		skinned[window] = true

		local name = window:GetName()
		if window == Recount.MainWindow then
			skinMainFrame(window)
		elseif window == Recount.DetailWindow then
			skinDetailFrame(window)
		elseif window == Recount.GraphWindow then
			skinGraphFrame(window)
		elseif name == "Recount_ConfigWindow" then
			skinConfigFrame(window)
		elseif window.Title and window.CloseButton then
			skinFrame(window)
		end
	end

	hooksecurefunc(Recount, "AddWindow", function(_, window)
		skinWindow(window)
	end)

	for _, name in ipairs({"Recount_MainWindow", "Recount_DetailWindow", "Recount_GraphWindow", "Recount_ConfigWindow", "Recount_ReportWindow", "Recount_DeathGraph"}) do
		if _G[name] then
			skinWindow(_G[name])
		end
	end

	for _, child in ipairs({UIParent:GetChildren()}) do
		if child.tracking and child.Graph and child.Title then
			skinWindow(child)
		end
	end

	hooksecurefunc(Recount, "ShowReport", function()
		if Recount_ReportWindow then
			skinChildren(Recount_ReportWindow)
		end
	end)

	local function scrollBarShown(name, shown)
		local bar = _G[name.."ScrollBar"]
		if not (bar and bar.backdrop) then return end

		bar.backdrop:SetShown(shown)
		local thumb = bar:GetThumbTexture()
		if thumb and thumb.backdrop then
			thumb.backdrop:SetShown(shown)
		end
	end

	hooksecurefunc(Recount, "HideScrollbarElements", function(_, name) scrollBarShown(name, false) end)
	hooksecurefunc(Recount, "ShowScrollbarElements", function(_, name) scrollBarShown(name, true) end)

	scrollBarShown("Recount_MainWindow_ScrollBar", Recount.db.profile.MainWindow.ShowScrollbar)

	local RecountLocale = LibStub("AceLocale-3.0"):GetLocale("Recount")
	local function resetData(self) Recount:ResetData() self:GetParent():Hide() end

	function Recount:ShowReset()
		AS:AcceptFrame(RecountLocale["Reset Recount?"], resetData)
	end
end)
