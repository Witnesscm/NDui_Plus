local _, ns = ...
local B, C, L, DB, P = unpack(ns)
local S = P:GetModule("Skins")

local _G = getfenv(0)

local function reskinFont(self, size)
	if not self then P:Debug("Unknown NWB FontString") return end

	local oldSize = select(2, self:GetFont())
	size = size or oldSize
	self:SetFont(DB.Font[1], size, DB.Font[3])
	self:SetShadowColor(0, 0, 0, 0)
end

local function reskinTooltip(self)
	if not self then P:Debug("Unknown NWB Tooltip") return end

	P.ReskinTooltip(self)
	if self.fs then reskinFont(self.fs) end
end

local function reskinTimer(self)
	if not self then P:Debug("Unknown NWB Timer") return end

	B.StripTextures(self)
	if self.Background then self.Background:SetAlpha(0) end

	for _, key in ipairs({"fs", "fs1", "fs2"}) do
		local fs = self[key]
		if fs then
			reskinFont(fs)
		end
	end
end

local function reskinCheck(self, tbl)
	for _, key in ipairs(tbl) do
		local check = self[key]
		if check then
			B.ReskinCheck(check)
		else
			P:Debug("Unknown NWB Check: %s", key)
		end
	end
end

local function reskinMarker(frame, isTower)
	if not frame then
		P.Developer_ThrowError("Unknown NWB Marker")
		return
	end

	local icon = frame.texture
	local tooltip = frame.tooltip

	if icon and not isTower then B.ReskinIcon(icon) end
	if tooltip then reskinTooltip(tooltip) end

	for _, key in ipairs({"timerFrame", "noLayerFrame"}) do
		local timer = frame[key]
		if timer then
			reskinTimer(timer)
		end
	end

	for _, key in ipairs({"fs", "fs1", "fs2", "fsLayer"}) do
		local fs = frame[key]
		if fs then
			reskinFont(fs)
		end
	end
end

local function reskinMarkers(tbl)
	for k in pairs(tbl) do
		local mark = _G[k.."NWB"]
		if mark then
			reskinMarker(mark)
		end

		local mini = _G[k.."NWBMini"]
		if mini then
			reskinMarker(mini)
		end
	end
end

function S:NovaWorldBuffs()
	if type(_G.NWB_EnableDebugState) == "function" then
		_G.NWB_EnableDebugState()
		if _G.NWB then
			_G.NWB.isDebug = nil
		end
	end

	local NWB = _G.NWB
	if not NWB then
		P:Debug("Unknown NWB Addon")
		return
	end

	for _, key in ipairs({"NWBlayerFrame", "NWBLayerMapFrame", "NWBbuffListFrame", "NWBVersionFrame", "NWBCopyFrame", "NWBTimerLogFrame", "NWBLFrame"}) do
		local frame = _G[key]
		if frame then
			B.StripTextures(frame)
			B.SetBD(frame, nil, -12, 12, 12, -12)

			local close = _G[key.."Close"]
			if close then
				B.ReskinClose(close, 0, 0)
			end

			local scroll = _G[key.."ScrollBar"]
			if scroll then
				B.ReskinScroll(scroll)
				scroll:ClearAllPoints()
				scroll:SetPoint("TOPLEFT", frame, "TOPRIGHT", -13, -32)
				scroll:SetPoint("BOTTOMLEFT", frame, "BOTTOMRIGHT", -13, 9)
			end
		end
	end

	if _G.NWBCopyDragFrame then
		B.StripTextures(_G.NWBCopyDragFrame)
	end

	local buttons = {
		"NWBbuffListFrameConfButton",
		"NWBbuffListFrameTimersButton",
		"NWBbuffListFrameWipeButton",
		"NWBlayerFrameConfButton",
		"NWBlayerFrameBuffsButton",
		"NWBlayerFrameMapButton",
		"NWBlayerFrameCopyButton",
		"NWBlayerFrameTimerLogButton",
		"NWBTimerLogRefreshButton",
		"NWBGuildLayersButton",
		"NWBLFrameRefreshButton",
	}

	for _, key in ipairs(buttons) do
		local bu = _G[key]
		if bu then
			B.Reskin(bu)
			if bu.tooltip then reskinTooltip(bu.tooltip) end
		end
	end

	for _, key in ipairs({"NWBbuffListDragTooltip", "NWBlayerDragTooltip", "NWBLayerMapDragTooltip", "NWBVersionDragTooltip", "NWBLDragTooltip"}) do
		local tip = _G[key]
		if tip then
			reskinTooltip(tip)
		end
	end

	hooksecurefunc(NWB, "createBuffsListExtraButtons", function()
		reskinCheck(NWB, {"showStatsButton", "showStatsAllButton"})
		S:Proxy("ReskinSlider", NWB.charsMinLevelSlider)
	end)

	hooksecurefunc(NWB, "createCopyFormatButton", function()
		reskinCheck(NWB, {"copyDiscordButton"})
	end)

	if NWB.createDmfHelperButtons then
		hooksecurefunc(NWB, "createDmfHelperButtons", function()
			reskinCheck(NWB, {"dmfChatCountdown", "dmfAutoResButton"})
		end)
	end

	hooksecurefunc(NWB, "createTimerLogCheckboxes", function()
		reskinCheck(NWB, {"timerLogShowRendButton", "timerLogShowOnyButton", "timerLogShowNefButton"})
	end)

	hooksecurefunc(NWB, "createTimerLogMergeLayersCheckbox", function()
		reskinCheck(NWB, {"timerLogMergeLayersButton"})
	end)

	local minimap = _G.MinimapLayerFrame
	if minimap then
		B.StripTextures(minimap)
		reskinTooltip(minimap.tooltip)

		if minimap.fs then
			minimap.fs:SetFont(DB.Font[1], DB.Font[2], DB.Font[3])
			minimap.fs.SetFont = B.Dummy
		end
	end

	hooksecurefunc(NWB, "createSongflowerMarkers", function()
		reskinMarkers(NWB.songFlowers)
	end)

	hooksecurefunc(NWB, "createTuberMarkers", function()
		reskinMarkers(NWB.tubers)
	end)

	hooksecurefunc(NWB, "createDragonMarkers", function()
		reskinMarkers(NWB.dragons)
	end)

	reskinMarker(_G.NWBDMF)
	reskinMarker(_G.NWBDMFContinent)
	--reskinMarker(_G.nefWorldMapNoLayerFrame)

	local function reskinWorldMapMarker(mark)
		if mark and not mark.styled then
			reskinMarker(mark)
			mark.styled = true
		end
	end

	local function reskinLayerPool(pool)
		if not pool then return end
		for _, layerData in pairs(pool) do
			for layerKey in pairs(layerData) do
				for k in pairs(NWB.worldBuffMapMarkerTypes) do
					reskinWorldMapMarker(_G[k..layerKey.."NWBWorldMap"])
				end
			end
		end
	end

	local function reskinAllWorldMapMarkers()
		if not NWB.data or not NWB.worldBuffMapMarkerTypes then return end

		for k in pairs(NWB.worldBuffMapMarkerTypes) do
			reskinWorldMapMarker(_G[k.."NWBWorldMap"])
		end
		reskinLayerPool(NWB.data.layers)
		reskinLayerPool(NWB.data.layersDisabled)
	end

	if NWB.createWorldbuffMarker then
		hooksecurefunc(NWB, "createWorldbuffMarker", function(_, markType, _, layerKey)
			reskinWorldMapMarker(_G[markType .. (layerKey or "") .. "NWBWorldMap"])
		end)
	end

	hooksecurefunc(NWB, "refreshWorldbuffMarkers", reskinAllWorldMapMarkers)
	reskinAllWorldMapMarkers()

	hooksecurefunc(NWB, "createDisableLayerButton", function(_, count)
		local button = _G["NWBDisableLayerButton" .. count]
		if button then
			B.Reskin(button)
			reskinTooltip(button.tooltip)
		end
	end)

	hooksecurefunc(NWB, "updateFelwoodWorldmapMarker", function(_, type)
		local button = _G[type .. "NWB"]
		if button then
			local i = 1
			local timer = i == 1 and button.timerFrame or button["timerFrame"..i]
			while timer do
				if not timer.styled then
					reskinTimer(timer)
					timer.styled = true
				end

				i = i + 1
				timer = button["timerFrame"..i]
			end
		end
	end)

	for _, key in pairs({"NWBShatDailyMap", "NWBShatHeroicMap"}) do
		local dailyMap = _G[key]
		if dailyMap then
			if dailyMap.textFrame and dailyMap.textFrame.fs then
				B.StripTextures(dailyMap.textFrame)
				reskinFont(dailyMap.textFrame.fs)
			end

			reskinTooltip(dailyMap.tooltip)
		end
	end

	if _G["towersNWBTerokkarMap"] then
		reskinMarker(_G["towersNWBTerokkarMap"], true)
	end

	local function reskinTerokkarMarker(frame)
		if frame and not frame.styled then
			reskinMarker(frame, true)
			frame.styled = true
		end
	end

	if NWB.createTerokkarMarker then
		hooksecurefunc(NWB, "createTerokkarMarker", function(_, markType, _, layerKey)
			reskinTerokkarMarker(_G[markType .. (layerKey or "") .. "NWBTerokkarMap"])
		end)
	end

	local function reskinTerokkarPool(pool)
		if not pool then return end
		for _, layerData in pairs(pool) do
			for layerKey in pairs(layerData) do
				reskinTerokkarMarker(_G["towers" .. layerKey .. "NWBTerokkarMap"])
			end
		end
	end

	local function reskinNWBTerokkarMaps()
		if not NWB.data then return end

		reskinTerokkarPool(NWB.data.layers)
		reskinTerokkarPool(NWB.data.layersDisabled)
	end

	reskinNWBTerokkarMaps()
	hooksecurefunc(NWB, "createTerokkarMarkers", reskinNWBTerokkarMaps)
end

S:RegisterSkin("NovaWorldBuffs", S.NovaWorldBuffs)