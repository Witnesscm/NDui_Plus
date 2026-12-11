local _, ns = ...
local B, C, L, DB, P = unpack(ns)
local S = P:GetModule("Skins")

local function HandleIconButton(self)
	if not self then
		P.Developer_ThrowError("button is nil")
		return
	end

	self:SetNormalTexture(0)
	self:SetPushedTexture(0)
	self.bg = B.ReskinIcon(self.Icon, true)
	local hl = self:GetHighlightTexture()
	hl:SetColorTexture(1, 1, 1, .25)
	hl:SetAllPoints(self.Icon)
end

local function HandleMenu(menu)
	if not menu then return end

	if not menu.__bg then
		B.StripTextures(menu)
		menu.__bg = B.SetBD(menu, .7)

		local openSubmenu = menu.OpenSubmenu
		if type(openSubmenu) == "function" then
			menu.OpenSubmenu = function(self, index)
				openSubmenu(self, index)
				HandleMenu(self.submenu)
			end
		end
	end
end

local function SkinContextMenu()
	for i = 1, 10 do
		HandleMenu(_G["WhatsTrainingMenu"..i])
	end
end

local function HandleCityIcon(self)
	self.border:Hide()
	B.ReskinIcon(self.icon)
end

local function SkinSpellBookPage(page)
	if page.title then
		page.title:SetTextColor(1, .8, 0)
	end
	if page.footer then
		page.footer:SetTextColor(1, 1, 1)
	end
	if page.continues then
		page.continues:SetTextColor(1, 1, 1)
	end
	S:Proxy("ReskinTrimScroll", page.scrollFrame and page.scrollFrame.ScrollBar)
end

local function UpdateSpellBookPage(page)
	local legend = page.cityLegend
	if next(legend.entries) and not legend.styled then
		for _, entry in ipairs(legend.entries) do
			HandleCityIcon(entry)
			entry.name:SetTextColor(1, 1, 1)
		end
		legend.styled = true
	end

	for _, row in ipairs(page.rows) do
		if not row.styled then
			B.ReskinIcon(row.icon, true)
			row.iconBorder:Hide()
			row.name:SetTextColor(1, 1, 1)
			row.rank:SetTextColor(1, 1, 1)
			row.level:SetTextColor(1, 1, 1)
			row:HookScript("PostClick", SkinContextMenu)

			row.styled = true
		end

		local category = row.category
		if category.key == "nextLevel" then
			row.level:SetTextColor(.5098, .7725, 1)
		elseif category.key == "notLevel" then
			row.level:SetTextColor(1, .45, .4)
		else
			row.level:SetTextColor(1, 1, 1)
		end
	end

	for _, row in ipairs(page.listRows) do
		if next(row.cityIcons) and not row.styled then
			B.ReskinIcon(row.icon, true)
			row.iconBorder:Hide()
			row:HookScript("PostClick", SkinContextMenu)

			for _, entry in ipairs(row.cityIcons) do
				HandleCityIcon(entry)
			end

			row.styled = true
		end

		local category = row.category
		if category.key == "weaponAvailable" then
			row.name:SetTextColor(1, 1, 1)
		elseif category.key == "weaponNotLevel" then
			row.name:SetTextColor(1, 1, 1)
			row.level:SetTextColor(1, .45, .4)
		elseif category.key == "weaponKnown" then
			row.name:SetTextColor(.5020, .5020, .5020)
		else
			row.name:SetTextColor(1, 1, 1)
		end
	end

	for _, row in ipairs(page.cityTrainers) do
		if not row.styled then
			row.heading:SetTextColor(1, 1, 1)

			row.styled = true
		end
	end

	for _, row in ipairs(page.skillTrainers) do
		if not row.styled then
			row.heading:SetTextColor(1, 1, 1)
			row:HookScript("PostClick", SkinContextMenu)

			row.styled = true
		end
	end

	for _, row in ipairs(page.tiles) do
		if not row.styled then
			B.ReskinIcon(row.icon, true)
			row.iconBorder:Hide()
			row.name:SetTextColor(1, 1, 1)
			row:HookScript("PostClick", SkinContextMenu)

			row.styled = true
		end

		local r, g, b = row.rank:GetTextColor()
		if r < .2 and g >= .3 and b < .1 then
			row.rank:SetTextColor(.1, .8, .1)
		elseif r > .5 and g < .2 and b < .1 then
			row.rank:SetTextColor(1, .45, .4)
		else
			row.rank:SetTextColor(.5, .5, .5)
		end
	end

	for _, row in ipairs(page.blocks) do
		if not row.styled then
			B.ReskinIcon(row.icon, true)
			row.iconBorder:Hide()
			row.name:SetTextColor(1, 1, 1)
			row:HookScript("PostClick", SkinContextMenu)

			row.styled = true
		end

		local r, g, b = row.rank:GetTextColor()
		if r < .2 and g >= .3 and b < .1 then
			row.rank:SetTextColor(.1, .8, .1)
		elseif r > .5 and g < .2 and b < .1 then
			row.rank:SetTextColor(1, .45, .4)
		else
			row.rank:SetTextColor(.5, .5, .5)
		end
	end

	for _, row in ipairs(page.cells) do
		if not row.styled then
			row.icon:RemoveMaskTexture(row.icon:GetMaskTexture(1))
			B.ReskinIcon(row.icon, true)
			row.iconBorder:Hide()
			row.name:SetTextColor(1, 1, 1)
			row.rank:SetTextColor(1, 1, 1)
			row:HookScript("PostClick", SkinContextMenu)

			row.styled = true
		end

		local text = row.rank:GetText()
		if text then
			row.rank:SetText(text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
		end
	end

	for _, row in ipairs(page.groupHeaders) do
		if not row.styled then
			row.count:SetTextColor(1, 1, 1)

			row.styled = true
		end

		local r, g, b = row.title:GetTextColor()
		if r < .2 and g >= .3 and b < .1 then
			row.title:SetTextColor(.65, 1, .4)
		elseif r < .1 and g > .2 and b > .5 then
			row.title:SetTextColor(.5098, .7725, 1)
		elseif r > .3 and g < .2 and b < .1 then
			row.title:SetTextColor(1, .45, .4)
		end
	end
end

local function SkinSpellBookOverlay()
	local overlay = _G.WhatsTrainingOverlay
	if not overlay or overlay.styled then
		return
	end

	local tab = _G.WhatsTrainingLauncher
	if tab then
		B.StripTextures(tab, 0)
		tab.icon:SetAlpha(1)
		tab.icon:SetSize(36, 35)
		tab.icon.SetSize = B.Dummy
		tab.bg = B.ReskinIcon(tab.icon)
		tab:SetHighlightTexture(DB.bdTex)
		local hl = tab:GetHighlightTexture()
		hl:SetAllPoints(tab.icon)
		hl:SetVertexColor(1, 1, 1, .25)
		tab.active:HookScript("OnShow", function()
			tab.bg:SetBackdropBorderColor(DB.r, DB.g, DB.b)
		end)
		tab.active:HookScript("OnHide", function()
			B.SetBorderColor(tab.bg)
		end)
	end

	local returnTab = overlay.returnTab
	if returnTab then
		returnTab:SetAlpha(0)
		for _, child in ipairs({overlay:GetChildren()}) do
			local objType = child:GetObjectType()
			if objType == "Frame" and child.backing and child.art then
				local _, rel = child:GetPoint()
				if rel == returnTab then
					child:SetAlpha(0)
				end
			end
		end
	end

	local frame = _G.WhatsTrainingFrame
	if frame then
		frame.priceDropdown:HookScript("PostClick", SkinContextMenu)
		S:Proxy("StripTextures", frame.displayDropdown)
		S:Proxy("ReskinArrow", frame.displayDropdown, "down")
		frame.displayDropdown:HookScript("PostClick", SkinContextMenu)
		S:Proxy("ReskinInput", frame.searchBox)
		frame.searchBox.__bg:SetPoint("TOPLEFT", -5, -3)
		frame.searchBox.__bg:SetPoint("BOTTOMRIGHT", 2, 3)

		frame.total:SetTextColor(1, 1, 1)
		frame.total:GetParent():HookScript("PostClick", SkinContextMenu)

		local pagingControls = frame.pagingControls
		B.ReskinArrow(pagingControls.PrevPageButton, "left")
		B.ReskinArrow(pagingControls.NextPageButton, "right")
		pagingControls.PageText:SetTextColor(1, 1, 1)

		SkinSpellBookPage(frame)
		SkinSpellBookPage(frame.weaponPage)

		if type(frame.Refresh) == "function" then
			hooksecurefunc(frame, "Refresh", function()
				UpdateSpellBookPage(frame)
				UpdateSpellBookPage(frame.weaponPage)
			end)
		end
	end

	overlay.styled = true
end

local function ReskinStatusBar(bar)
	B.StripTextures(bar)
	bar:SetStatusBarTexture(DB.normTex)
	B.CreateBDFrame(bar, .25)
end

local function SkinMapPane()
	local frame = _G.WhatsTrainingRecipeSources
	if not frame or frame.mapPane then return end

	for _, child in ipairs({frame:GetChildren()}) do
		local objType = child:GetObjectType()
		if objType == "Frame" and child.view and child.marks then
			B.StripTextures(child)
			B.SetBD(child)
			frame.mapPane = child
			break
		end
	end
end

local function HandleRecipeSourcesButton(button)
	if not button.styled then
		if button.CollapseButton then
			B.Reskin(button)
			button.__bg:SetInside(nil, 0, 2)
			ReskinStatusBar(button.RankBar)
		elseif button.mapButton and button.toggle then
			button.mapButton:HookScript("PostClick", SkinMapPane)

			local toggle = button.toggle
			toggle:SetSize(18, 18)
			toggle.bg = B.CreateBDFrame(toggle, .25, true)
			toggle.bg:SetInside(toggle, 2, 2)
			hooksecurefunc(toggle, "SetTexture", function(self, texture)
				if not texture then return end
				if texture == 130838 or strfind(texture, "PlusButton") then
					self:SetAtlas("Soulbinds_Collection_CategoryHeader_Expand")
				elseif texture == 130821 or strfind(texture, "MinusButton") then
					self:SetAtlas("Soulbinds_Collection_CategoryHeader_Collapse")
				end
			end)
			toggle:SetTexture(toggle:GetTexture())
		end

		button.styled = true
	end

	local toggle = button.toggle
	if toggle and toggle.bg then
		toggle.bg:SetShown(toggle:IsShown())
	end
end

local function SkinRecipeSources()
	local frame = _G.WhatsTrainingRecipeSources
	if not frame or frame.styled then return end

	B.StripTextures(frame, 0)
	B.SetBD(frame)
	S:Proxy("ReskinClose", _G.WhatsTrainingRecipeSourcesClose)
	S:Proxy("ReskinIcon", frame.icon)
	frame.icon:SetAlpha(1)
	S:Proxy("Reskin", frame.close)

	for _, child in ipairs({frame:GetChildren()}) do
		if child.Back and child.Track then
			B.ReskinTrimScroll(child)
			break
		end
	end

	for _, button in frame.scroll:EnumerateFrames() do
		HandleRecipeSourcesButton(button)
	end

	hooksecurefunc(frame.scroll, "Update", function(self)
		self:ForEachFrame(HandleRecipeSourcesButton)
	end)

	frame.styled = true
end

local function HandleRecipeListButton(button)
	if not button.styled then
		if button.CollapseButton then
			B.Reskin(button)
			button.__bg:SetInside(nil, 0, 2)
			ReskinStatusBar(button.RankBar)
		elseif button.icon and button.iconBorder and button.sourceLink then
			button.iconBorder:Hide()
			B.ReskinIcon(button.icon)
			button.sourceLink:HookScript("PostClick", SkinRecipeSources)
		end
		button:HookScript("PostClick", SkinContextMenu)

		button.styled = true
	end
end

local function SkinCraftingPage()
	local craftingPage = _G.WhatsTrainingCraftingPage
	if not craftingPage or craftingPage.styled then
		return
	end

	S:Proxy("ReskinSideTab", _G.WhatsTrainingCraftingTab)
	S:Proxy("ReskinSideTab", _G.WhatsTrainingCraftingReturnTab)

	local recipeList = _G.WhatsTrainingCraftingRecipeList
	if recipeList then
		S:Proxy("ReskinInput", recipeList.searchBox)
		S:Proxy("ReskinFilterButton", recipeList.filterDropdown)
		recipeList.filterDropdown:HookScript("PostClick", SkinContextMenu)
		S:Proxy("ReskinTrimScroll", _G.WhatsTrainingCraftingScrollBar)

		hooksecurefunc(recipeList.scrollBox, "Update", function(self)
			self:ForEachFrame(HandleRecipeListButton)
		end)
	end

	craftingPage.styled = true
end

local function SkinCompactFrame(self)
	if not self then
		P.Developer_ThrowError("CompactFrame is nil")
		return
	end

	S:Proxy("ReskinInput", self.searchBox, 22)
	HandleIconButton(self.weaponSkillToggleButton)
	HandleIconButton(self.groupingButton)
	S:Proxy("ReskinScroll", self.scrollBar and self.scrollBar.ScrollBar)

	local groupingPopup = self.groupingPopup
	if groupingPopup then
		B.StripTextures(groupingPopup)
		B.SetBD(groupingPopup)

		for _, child in ipairs({groupingPopup:GetChildren()}) do
			local objType = child:GetObjectType()
			if objType == "CheckButton" then
				if child.text and child.value then
					B.ReskinRadio(child)
				elseif child.text and child.Text then
					B.ReskinCheck(child)
				end
			elseif objType == "Button" and child.Text then
				B.Reskin(child)
			elseif objType == "Frame" and child.icons and child.setting then
				for _, button in ipairs(child.icons) do
					B.ReskinIcon(button.tex)
				end
			end
		end
	end

	if type(self.rows) == "table" then
		for _, row in ipairs(self.rows) do
			row.bg = B.ReskinIcon(row.spell.icon)
			row:HookScript("PostClick", SkinContextMenu)

			if type(row.zoneIcons) == "table" then
				for _, zone in ipairs(row.zoneIcons) do
					zone.bg = B.ReskinIcon(zone.icon)
				end
			end
		end
	end
end

local function SkinSkillsRecipeList(self)
	if not self then
		P.Developer_ThrowError("RecipeList is nil")
		return
	end

	S:Proxy("ReskinScroll", self.scroll and self.scroll.ScrollBar)
	S:Proxy("ReskinInput", self.searchBox, 22)

	if self.filterDropdown then
		B.ReskinFilterButton(self.filterDropdown)
		self.filterDropdown:HookScript("PostClick", SkinContextMenu)
	end

	if type(self.rows) == "table" then
		for _, row in ipairs(self.rows) do
			row.bg = B.ReskinIcon(row.icon)
			row.skill:SetWidth(28)
			hooksecurefunc(row.icon, "SetTexture", function(icon, texture)
				if strfind(texture, "PlusButton") then
					icon:SetAtlas("Soulbinds_Collection_CategoryHeader_Expand")
				elseif strfind(texture, "MinusButton") then
					icon:SetAtlas("Soulbinds_Collection_CategoryHeader_Collapse")
				else
					icon:SetTexCoord(unpack(DB.TexCoord))
				end
				row.bg:SetShown(row.icon:IsShown())
			end)
			row:HookScript("PostClick", SkinContextMenu)
		end
	end
end

local function SkinFloatingFrame()
	local frame = _G.WhatsTrainingFloatingFrame
	if not frame or frame.styled then
		return
	end

	B.StripTextures(frame)
	B.SetBD(frame)
	S:Proxy("ReskinClose", _G.WhatsTrainingFloatingFrameClose)
	HandleIconButton(_G.WhatsTrainingFloatingFrameProfessionToggle)
	SkinCompactFrame(frame.spellsPage)
	SkinSkillsRecipeList(frame.professionsPage and frame.professionsPage.recipeList)

	frame.styled = true
end

function S:WhatsTraining()
	if not S.db["WhatsTraining"] then return end

	P.ReskinTooltip(_G.WhatsTrainingTooltip)
	P.ReskinTooltip(_G.WhatsTrainingForeverTooltip)
	P.ReskinTooltip(_G.WhatsTrainingCompareTooltip)
	P.ReskinTooltip(_G.WhatsTrainingTrainerTooltip)

	if _G.WhatsTrainingSayaadTomeTooltip then
		P.ReskinTooltip(_G.WhatsTrainingSayaadTomeTooltip)
	end

	if _G.WhatsTrainingTomeSpellTooltip then
		P.ReskinTooltip(_G.WhatsTrainingTomeSpellTooltip)
	end

	if type(SlashCmdList.WHATSTRAINING) == "function" then
		hooksecurefunc(SlashCmdList, "WHATSTRAINING", SkinFloatingFrame)
	end

	local minimapButton = _G["LibDBIcon10_WhatsTrainingMinimap"]
	if minimapButton then
		minimapButton:HookScript("PostClick", SkinFloatingFrame)
	else
		local LibDBIcon = LibStub("LibDBIcon-1.0")
		hooksecurefunc(LibDBIcon, "Register", function(_, name)
			if name == "WhatsTrainingMinimap" then
				local button = _G["LibDBIcon10_WhatsTrainingMinimap"]
				if button then
					button:HookScript("PostClick", SkinFloatingFrame)
				end
			end
		end)
	end
end

function S:WhatsTraining_SpellBook()
	if not S.db["WhatsTraining"] then return end

	_G.PlayerSpellsFrame:HookScript("OnShow", SkinSpellBookOverlay)
end

function S:WhatsTraining_Professions()
	if not S.db["WhatsTraining"] then return end

	_G.ProfessionsFrame:HookScript("OnShow", SkinCraftingPage)
end

S:RegisterSkin("WhatsTraining", S.WhatsTraining)
P:AddCallbackForAddon("Blizzard_PlayerSpells", S.WhatsTraining_SpellBook)
P:AddCallbackForAddon("Blizzard_Professions", S.WhatsTraining_Professions)
