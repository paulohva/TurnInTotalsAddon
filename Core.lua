--------------------------------------------------------------------------------
-- Turn-in Totals: one line at the top of the quest log with the XP and gold
-- of every quest that is ready to turn in.
--------------------------------------------------------------------------------

local L = {
	label = "Ready to turn in",
	quest = "quest",
	quests = "quests",
	optionName = "Show in the quest log",
	optionTooltip = "Shows the total XP and gold of the quests ready to turn in at the top of the quest log.\n\nOff: the line leaves right away. After a /reload with it off, the addon doesn't touch the quest log at all.",
	headerOptionName = "XP next to each zone",
	headerOptionTooltip = "Next to the + / - of each zone in the quest log, the XP of its quests that are ready to turn in. Left out when the zone name leaves no room for it.",
	of = "of",
	combat = "The options can't be opened in combat. Try again after the fight.",
	noOptions = "This game version has no options panel for addons.",
	rightClick = "Right-click: options",
	summaryTotalName = "Total in the summary",
	summaryTotalTooltip = "At the top of the quest log, \"ready / total\": the quests, XP and gold ready to turn in, and in grey those of all your quests.",
	zoneTotalName = "Total of each zone",
	zoneTotalTooltip = "Next to each zone, \"ready / total\": the XP of its ready quests and, in grey, of all its quests. Zones with nothing ready show their total.",
	goTo = "Go to quest",
	leftClick = "Click: go to a quest",
	hiddenBySearch = "That quest is hidden by the search box.",
}
if GetLocale() == "ptBR" then
	L.label = "Prontas para entregar"
	L.quest = "missão"
	L.quests = "missões"
	L.optionName = "Mostrar no registro de missões"
	L.optionTooltip = "Mostra o total de XP e ouro das missões prontas para entregar no topo do registro de missões.\n\nDesligado: a linha sai na hora. Depois de um /reload com a opção desligada, o addon não mexe mais no registro de missões."
	L.headerOptionName = "XP ao lado de cada zona"
	L.headerOptionTooltip = "Ao lado do + / - de cada zona do registro de missões, a XP das missões dessa zona que estão prontas para entregar. Fica de fora quando o nome da zona não deixa espaço."
	L.of = "de"
	L.combat = "As opções não podem ser abertas em combate. Tente de novo depois da luta."
	L.noOptions = "Esta versão do jogo não tem painel de opções para addons."
	L.rightClick = "Botão direito: opções"
	L.summaryTotalName = "Total no resumo"
	L.summaryTotalTooltip = "No topo do registro de missões, \"prontas / total\": as missões, a XP e o ouro prontos para entregar e, em cinza, os de todas as suas missões."
	L.zoneTotalName = "Total de cada zona"
	L.zoneTotalTooltip = "Ao lado de cada zona, \"prontas / total\": a XP das missões prontas e, em cinza, de todas as missões dela. Zonas sem nada pronto mostram o total."
	L.goTo = "Ir para a missão"
	L.leftClick = "Clique: ir para uma missão"
	L.hiddenBySearch = "Essa missão está escondida pela pesquisa."
end

local function Call(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, a, b = pcall(fn, ...)
	if ok then return a, b end
end

local function IsReady(questID)
	if C_QuestLog.ReadyForTurnIn and Call(C_QuestLog.ReadyForTurnIn, questID) then return true end
	return Call(C_QuestLog.IsComplete, questID) and true or false
end

-- quests whose data we already asked the game for: asked once each, since the answer
-- (QUEST_DATA_LOAD_RESULT) can come back inside the request itself and refreshes again
local requested = {}

-- One pass over the whole log (ignores the search box filter and collapsed zones):
--   count, xp, money   the ready quests
--   pending            a ready quest's rewards aren't loaded yet
--   list               each ready quest in log order: { questID, title, level, xp, money }
--   allCount, allXP, allMoney   every quest in the log, ready or not
--   byHeader[header's log index] = { xp, money, readyXP, readyMoney, ready }
local function Collect()
	local count, xp, money, pending = 0, 0, 0, false
	local allCount, allXP, allMoney = 0, 0, 0
	local list, byHeader = {}, {}
	local header, headerTitle
	local numEntries = Call(C_QuestLog.GetNumQuestLogEntries) or 0
	for index = 1, numEntries do
		local info = Call(C_QuestLog.GetInfo, index)
		local questID = info and info.questID
		if info and info.isHeader then
			header = info.questLogIndex or index
			headerTitle = info.title
		elseif questID and questID > 0 and not info.isHidden and not info.isTask then
			local ready = IsReady(questID)
			if HaveQuestRewardData and not Call(HaveQuestRewardData, questID) then
				if ready then pending = true end
				if not requested[questID] then
					requested[questID] = true
					Call(C_QuestLog.RequestLoadQuestByID, questID)
				end
			end
			local questXP = Call(GetQuestLogRewardXP, questID) or 0
			local questMoney = Call(GetQuestLogRewardMoney, questID) or 0
			allCount = allCount + 1
			allXP = allXP + questXP
			allMoney = allMoney + questMoney

			local sums
			if header then
				sums = byHeader[header] or { title = headerTitle, xp = 0, money = 0, readyXP = 0, readyMoney = 0, ready = 0 }
				sums.xp = sums.xp + questXP
				sums.money = sums.money + questMoney
				byHeader[header] = sums
			end

			if ready then
				count = count + 1
				xp = xp + questXP
				money = money + questMoney
				table.insert(list, { questID = questID, title = info.title or ("#" .. questID), level = info.level, xp = questXP, money = questMoney })
				if sums then
					sums.ready = sums.ready + 1
					sums.readyXP = sums.readyXP + questXP
					sums.readyMoney = sums.readyMoney + questMoney
				end
			end
		end
	end
	return {
		count = count, xp = xp, money = money, pending = pending, list = list,
		allCount = allCount, allXP = allXP, allMoney = allMoney, byHeader = byHeader,
	}
end

local function FormatMoney(copper)
	if GetMoneyString then return GetMoneyString(copper, true) end
	return C_CurrencyInfo.GetCoinTextureString(copper)
end

local function FormatNumber(n)
	return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)
end

--------------------------------------------------------------------------------
-- The row above the quest list. Blizzard code never reads anything we write:
-- the row is our own frame (not a child of the list's layout) and room is made
-- only by moving the list's scroll frame down (geometry doesn't carry taint).
-- With the option off at login nothing is created or hooked.
--------------------------------------------------------------------------------

local ROW_HEIGHT = 40       -- label + ready values
local ROW_HEIGHT_TOTAL = 58 -- plus the grey "all quests" row

local line      -- our row, above the search box
local hooked    -- hooksecurefunc can't be undone; the hook does nothing while disabled
local enabled = false
local original  -- the scroll frame's own anchors, to put back exactly
local shifted = 0 -- how far the list is moved down now

local function SaveAnchors(frame)
	local points = {}
	for i = 1, frame:GetNumPoints() do points[i] = { frame:GetPoint(i) } end
	return points
end

-- shift = 0 puts the list back where Blizzard had it
local function ShiftList(shift)
	if not original or shift == shifted then return end
	shifted = shift
	local scroll = QuestScrollFrame
	scroll:ClearAllPoints()
	for _, p in ipairs(original) do
		local point, relativeTo, relativePoint, x, y = unpack(p)
		if point == "TOPLEFT" or point == "TOP" or point == "TOPRIGHT" then
			y = y - shift
		end
		scroll:SetPoint(point, relativeTo, relativePoint, x, y)
	end
end

-- "8,935 XP   1g 23s" (empty parts left out)
local function Rewards(xp, money, empty)
	local parts = {}
	if xp > 0 then table.insert(parts, FormatNumber(xp) .. " XP") end
	if money > 0 then table.insert(parts, FormatMoney(money)) end
	if #parts == 0 then return empty end
	return table.concat(parts, "   ")
end

-- what the clicks do (the quests themselves are in the left-click menu);
-- to the left of the row, over the map
local function ShowTooltip()
	GameTooltip:SetOwner(line, "ANCHOR_NONE")
	GameTooltip:ClearAllPoints()
	GameTooltip:SetPoint("TOPRIGHT", line, "TOPLEFT", -8, 0)
	GameTooltip:SetText(L.label)
	if line.quests and #line.quests > 0 then GameTooltip:AddLine(L.leftClick, 0.5, 0.8, 1) end
	GameTooltip:AddLine(L.rightClick, 0.5, 0.8, 1)
	GameTooltip:Show()
end

local OpenOptions -- defined with the options panel, below; right-click on the line

--------------------------------------------------------------------------------
-- Go to a ready quest: the game's own focus (super tracking, as its quest menu
-- does: the log selects the quest, the map points to it), then the list is
-- brought to it. Its zone is opened through the game (ExpandQuestHeader: the
-- list is rebuilt from the game's own event) and the scrolling is the list's own
-- ScrollToQuest, which writes nothing. Never QuestLogQuests_Update or
-- QuestMapFrame_ShowQuestDetails from here: those would run the map tainted.
--------------------------------------------------------------------------------

local pendingQuest -- its zone is being opened: scroll to it after the list's next update

local function Print(text)
	print("|cffffd100Turn-in Totals|r: " .. text)
end

local function FindTitleButton(questID)
	local pool = QuestScrollFrame and QuestScrollFrame.titleFramePool
	if not pool then return nil end
	for button in pool:EnumerateActive() do
		if button.questID == questID then return button end
	end
end

local function ScrollToQuest(questID)
	if not FindTitleButton(questID) then
		Print(L.hiddenBySearch)
		return
	end
	if QuestScrollFrame.ScrollToQuest then pcall(QuestScrollFrame.ScrollToQuest, QuestScrollFrame, questID) end
end

local function GoToQuest(questID)
	if C_SuperTrack and C_SuperTrack.SetSuperTrackedQuestID then
		Call(C_SuperTrack.SetSuperTrackedQuestID, questID)
	end
	local headerIndex = Call(C_QuestLog.GetHeaderIndexForQuest, questID)
	local header = headerIndex and Call(C_QuestLog.GetInfo, headerIndex)
	if header and header.isCollapsed and ExpandQuestHeader then
		pendingQuest = questID
		ExpandQuestHeader(headerIndex)
	else
		C_Timer.After(0, function() ScrollToQuest(questID) end)
	end
end

-- left-click on the line: the ready quests, pick one to go to it
local function ShowQuestMenu()
	local quests = line.quests or {}
	if #quests == 0 or not (MenuUtil and MenuUtil.CreateContextMenu) then return end
	-- two columns on the right, each right-aligned: XP, then gold
	local rows = {}
	for _, q in ipairs(quests) do
		table.insert(rows, {
			q = q,
			xp = q.xp > 0 and (FormatNumber(q.xp) .. " XP") or "",
			gold = q.money > 0 and FormatMoney(q.money) or "",
		})
	end
	local xpWidth, goldWidth -- the widest of each column, measured once in the menu's own font

	MenuUtil.CreateContextMenu(line, function(_, root)
		root:CreateTitle(L.goTo)
		for _, row in ipairs(rows) do
			local q = row.q
			local color = q.level and GetQuestDifficultyColor and GetQuestDifficultyColor(q.level) or HIGHLIGHT_FONT_COLOR
			local title = q.level and ("[%d] %s"):format(q.level, q.title) or q.title
			local text = ("|cff%02x%02x%02x%s|r"):format(math.floor(color.r * 255 + 0.5),
				math.floor(color.g * 255 + 0.5), math.floor(color.b * 255 + 0.5), title)
			local button = root:CreateButton(text, function() GoToQuest(q.questID) end)
			if button and button.AddInitializer then
				button:AddInitializer(function(frame)
					local font = frame.fontString and frame.fontString:GetFontObject() or "GameFontHighlight"
					local xpText, goldText = frame:AttachFontString(), frame:AttachFontString()
					for _, fs in ipairs({ xpText, goldText }) do
						fs:SetFontObject(font)
						fs:SetHeight(20)
						fs:SetJustifyH("RIGHT")
					end
					if not xpWidth then
						xpWidth, goldWidth = 0, 0
						for _, r in ipairs(rows) do
							xpText:SetText(r.xp)
							xpWidth = math.max(xpWidth, xpText:GetUnboundedStringWidth())
							goldText:SetText(r.gold)
							goldWidth = math.max(goldWidth, goldText:GetUnboundedStringWidth())
						end
					end
					local gap = goldWidth > 0 and 16 or 0
					goldText:SetPoint("RIGHT")
					goldText:SetText(row.gold)
					xpText:SetPoint("RIGHT", -(goldWidth + gap), 0)
					xpText:SetText(row.xp)
					-- manual width: the menu can't size text anchored on both sides by itself
					local titleWidth = frame.fontString and frame.fontString:GetUnboundedStringWidth() or 0
					return titleWidth + 24 + xpWidth + gap + goldWidth, 20
				end)
			end
		end
	end)
end

--------------------------------------------------------------------------------
-- XP next to each zone header. The headers are Blizzard's pooled buttons, so
-- nothing is put on them: our labels live in our own frame (laid over the
-- list, clipping to it, hiding with it) and are only anchored next to each
-- header's + / -. No Blizzard code goes through the scroll frame's children.
--------------------------------------------------------------------------------

local overlay           -- our frame over the quest list
local headerLabels = {} -- reused font strings, one per zone shown

local function HeaderLabel(i)
	local fs = headerLabels[i]
	if not fs then
		fs = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		fs:SetJustifyH("RIGHT")
		fs:SetWordWrap(false)
		headerLabels[i] = fs
	end
	return fs
end

local function HideHeaderLabels()
	for _, fs in ipairs(headerLabels) do
		fs:Hide()
		fs:ClearAllPoints()
	end
end

-- room between the zone name and the + / - (ButtonText starts 8 px in, the button sits 6 px from the right)
local function Fits(header, collapse, fs)
	local title = header.ButtonText
	if not title then return true end
	local titleWidth = title.GetUnboundedStringWidth and title:GetUnboundedStringWidth() or title:GetStringWidth()
	local room = header:GetWidth() - 8 - 6 - collapse:GetWidth() - 6
	return titleWidth + 8 + fs:GetStringWidth() <= room
end

local GREY = "|cff9d9d9d"

-- "ready / total", the total part in grey (same look at the top and next to the zones)
local function XPPair(ready, total)
	return FormatNumber(ready) .. GREY .. " / " .. FormatNumber(total) .. " XP|r"
end
local function MoneyPair(ready, total)
	return FormatMoney(ready) .. GREY .. " / " .. FormatMoney(total) .. "|r"
end

-- what to show next to a zone, longest first (the first that fits wins):
-- ready part in white, the zone's total in grey; gold when its quests give no XP.
-- Without the total option: only the ready part, and nothing for zones with nothing ready.
local function HeaderTexts(sums)
	if not TurnInTotalsDB.showZoneTotal then
		if sums.ready == 0 then return nil end
		if sums.readyXP > 0 then
			local ready = FormatNumber(sums.readyXP)
			return { ready .. " XP", ready }
		elseif sums.readyMoney > 0 then
			return { FormatMoney(sums.readyMoney) }
		end
		return nil
	end
	if sums.xp > 0 then
		local total = FormatNumber(sums.xp)
		if sums.ready > 0 then
			local ready = FormatNumber(sums.readyXP)
			return { ready .. GREY .. " / " .. total .. " XP|r", ready .. GREY .. " / " .. total .. "|r" }
		end
		return { GREY .. total .. " XP|r", GREY .. total .. "|r" }
	elseif sums.money > 0 then
		if sums.ready > 0 then
			return { MoneyPair(sums.readyMoney, sums.money), FormatMoney(sums.readyMoney) }
		end
		return { GREY .. FormatMoney(sums.money) .. "|r" }
	end
end

local function RefreshHeaders(byHeader)
	HideHeaderLabels()
	-- off: our frame goes away too (with it off at login it's never created);
	-- the headers themselves are never changed, so they are Blizzard's as they were
	if not (enabled and TurnInTotalsDB.showHeaderXP) then
		if overlay then overlay:Hide() end
		return
	end
	local pool = QuestScrollFrame and QuestScrollFrame.headerFramePool
	if not pool then return end

	if not overlay then
		overlay = CreateFrame("Frame", nil, QuestScrollFrame)
		overlay:SetAllPoints(QuestScrollFrame)
		overlay:SetClipsChildren(true) -- labels of zones scrolled out of view stay hidden
	end
	overlay:Show()
	overlay:SetFrameLevel(QuestScrollFrame:GetFrameLevel() + 20)

	local used = 0
	for header in pool:EnumerateActive() do
		local sums = byHeader[header.questLogIndex]
		local collapse = header.CollapseButton
		local texts = sums and collapse and header:IsShown() and HeaderTexts(sums)
		if texts then
			used = used + 1
			local fs = HeaderLabel(used)
			fs:SetPoint("RIGHT", collapse, "LEFT", -6, 0)
			local fits = false
			for _, text in ipairs(texts) do
				fs:SetText(text)
				fits = Fits(header, collapse, fs)
				if fits then break end
			end
			fs:SetShown(fits) -- a long zone name wins: its XP is left out
		end
	end
end

local function Plural(n)
	return n == 1 and L.quest or L.quests
end

-- the line's texts: title, first values row, second values row (or nil)
--   ready only:   "Ready to turn in (5 quests)"        / "15,450 XP   1g 63s 75c"
--   with total:   "Ready to turn in (5 of 34 quests)"  / "15,450 / 164,575 XP" / "1g 63s 75c / 23g 80s 70c"
local function LineTexts(r, withTotal)
	if not withTotal then
		return ("%s (%d %s)"):format(L.label, r.count, Plural(r.count)),
			Rewards(r.xp, r.money, r.pending and "..." or "-")
	end
	local title = ("%s (%d %s %d %s)"):format(L.label, r.count, L.of, r.allCount, Plural(r.allCount))
	if r.allXP > 0 then
		return title, XPPair(r.xp, r.allXP), r.allMoney > 0 and MoneyPair(r.money, r.allMoney) or nil
	elseif r.allMoney > 0 then
		return title, MoneyPair(r.money, r.allMoney)
	end
	return title, "-"
end

local refreshing -- a Refresh is running: anything it sets off (events, the list's update) waits

local DoRefresh

local function Refresh()
	if refreshing or not (enabled and line) then return end
	refreshing = true
	local ok, err = pcall(DoRefresh)
	refreshing = false
	if not ok then geterrorhandler()(err) end
end

function DoRefresh()
	local r = Collect()
	line.quests = r.list
	RefreshHeaders(r.byHeader)

	-- with the total option the line also shows when nothing is ready yet
	local withTotal = TurnInTotalsDB.showSummaryTotal and r.allCount > 0
	if r.count > 0 or withTotal then
		local title, values, more = LineTexts(r, withTotal)
		line.Label:SetText(title)
		line.Value:SetText(values)
		line.More:SetText(more)
		line.More:SetShown(more ~= nil)
		local height = more and ROW_HEIGHT_TOTAL or ROW_HEIGHT
		line:SetHeight(height)
		line:Show()
		ShiftList(height)
		if GameTooltip:IsOwned(line) then ShowTooltip() end
	elseif line:IsShown() then
		line:Hide()
		ShiftList(0)
	end

	-- the zone of the quest picked in the menu is open now: on to it, once the list is laid out
	if pendingQuest then
		local questID = pendingQuest
		pendingQuest = nil
		C_Timer.After(0, function() ScrollToQuest(questID) end)
	end
end

-- a child of the quest list's scroll frame, so it hides with it (quest details,
-- campaign overview), but placed at the top of the quests panel, above the search box
local function CreateLine()
	local panel = QuestMapFrame.QuestsFrame
	line = CreateFrame("Frame", nil, QuestScrollFrame)
	line:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
	line:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, 0)
	line:SetHeight(ROW_HEIGHT)
	line:Hide()

	line.Label = line:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	line.Label:SetPoint("TOPLEFT", 10, -4)
	line.Label:SetPoint("RIGHT", -4, 0)
	line.Label:SetJustifyH("LEFT")
	line.Label:SetWordWrap(false)

	-- values on their own line: the label alone fills the width on ptBR / big UI scales
	line.Value = line:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	line.Value:SetPoint("TOPLEFT", line.Label, "BOTTOMLEFT", 0, -4)
	line.Value:SetPoint("RIGHT", -4, 0)
	line.Value:SetJustifyH("LEFT")
	line.Value:SetWordWrap(false)

	-- with the total option, gold gets a row of its own ("ready / total" is longer)
	line.More = line:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	line.More:SetPoint("TOPLEFT", line.Value, "BOTTOMLEFT", 0, -4)
	line.More:SetPoint("RIGHT", -4, 0)
	line.More:SetJustifyH("LEFT")
	line.More:SetWordWrap(false)
	line.More:Hide()

	line:EnableMouse(true)
	line:SetScript("OnEnter", ShowTooltip)
	line:SetScript("OnLeave", function() GameTooltip:Hide() end)
	line:SetScript("OnMouseUp", function(_, button)
		if button == "RightButton" then
			OpenOptions()
		elseif button == "LeftButton" then
			ShowQuestMenu()
		end
	end)
end

local function Install()
	if not (QuestMapFrame and QuestMapFrame.QuestsFrame and QuestScrollFrame) then return end
	if not original then original = SaveAnchors(QuestScrollFrame) end
	if not line then CreateLine() end
	enabled = true
	if not hooked then
		hooksecurefunc("QuestLogQuests_Update", Refresh)
		hooked = true
	end
	Refresh()
end

local function Uninstall()
	enabled = false
	pendingQuest = nil
	HideHeaderLabels()
	if overlay then overlay:Hide() end
	if line and line:IsShown() then
		line:Hide()
		ShiftList(0)
	end
end

local function SetEnabled(value)
	TurnInTotalsDB.showInQuestLog = value and true or false
	if value then Install() else Uninstall() end
end

--------------------------------------------------------------------------------
-- Options panel (Esc > Options > AddOns > Turn-in Totals)
--------------------------------------------------------------------------------

local optionsCategory

local function BuildOptions()
	if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterProxySetting) then return end
	local category
	-- under Zul's Toolkit's options when it's installed (it loads first: OptionalDeps in the
	-- .toc), on its own page otherwise; the addon never needs the toolkit
	local parent, nested = ZulsToolkit_SettingsCategory, false
	if parent and Settings.RegisterVerticalLayoutSubcategory then
		local ok, sub, subLayout = pcall(Settings.RegisterVerticalLayoutSubcategory, parent, "Turn-in Totals")
		if ok and sub then
			category = sub
			nested = true
		end
	end
	if not nested then category = Settings.RegisterVerticalLayoutCategory("Turn-in Totals") end
	optionsCategory = category
	local varType = Settings.VarType and Settings.VarType.Boolean or "boolean"
	local setting = Settings.RegisterProxySetting(category, "TurnInTotals_showInQuestLog", varType,
		L.optionName, true,
		function() return TurnInTotalsDB.showInQuestLog end,
		SetEnabled)
	local main = Settings.CreateCheckbox(category, setting, L.optionTooltip)

	-- a checkbox indented under `parent`, greyed out while `active()` is false
	local function SubOption(key, name, tooltip, default, parent, active)
		local sub = Settings.RegisterProxySetting(category, "TurnInTotals_" .. key, varType, name, default,
			function() return TurnInTotalsDB[key] end,
			function(value)
				TurnInTotalsDB[key] = value and true or false
				Refresh()
			end)
		local initializer = Settings.CreateCheckbox(category, sub, tooltip)
		if initializer and parent and initializer.SetParentInitializer then
			initializer:SetParentInitializer(parent, active)
		end
		return initializer
	end

	local function On() return TurnInTotalsDB.showInQuestLog end
	SubOption("showSummaryTotal", L.summaryTotalName, L.summaryTotalTooltip, false, main, On)
	local zones = SubOption("showHeaderXP", L.headerOptionName, L.headerOptionTooltip, true, main, On)
	SubOption("showZoneTotal", L.zoneTotalName, L.zoneTotalTooltip, true, zones,
		function() return TurnInTotalsDB.showInQuestLog and TurnInTotalsDB.showHeaderXP end)

	if not nested then Settings.RegisterAddOnCategory(category) end
end

-- quest data arriving: one refresh on the next frame for all of it, never from inside
-- the request that asked for it (that recursed until "C stack overflow" on opening the map)
local queued
local function RefreshQueued()
	queued = false
	if enabled and QuestMapFrame and QuestMapFrame:IsVisible() then Refresh() end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("QUEST_DATA_LOAD_RESULT")
events:SetScript("OnEvent", function(_, event, _, success)
	if event == "PLAYER_LOGIN" then
		TurnInTotalsDB = TurnInTotalsDB or {}
		if TurnInTotalsDB.showInQuestLog == nil then TurnInTotalsDB.showInQuestLog = true end
		if TurnInTotalsDB.showHeaderXP == nil then TurnInTotalsDB.showHeaderXP = true end
		if TurnInTotalsDB.showSummaryTotal == nil then TurnInTotalsDB.showSummaryTotal = false end
		if TurnInTotalsDB.showZoneTotal == nil then TurnInTotalsDB.showZoneTotal = true end
		TurnInTotalsDB.showTotals = nil -- one option for both, only in a development build
		pcall(BuildOptions)
		if TurnInTotalsDB.showInQuestLog then Install() end
	elseif success and enabled and not queued and QuestMapFrame and QuestMapFrame:IsVisible() then
		queued = true
		C_Timer.After(0, RefreshQueued)
	end
end)

-- the game's options panel is protected while fighting
-- (assigns the local declared above the line, used by its right-click)
function OpenOptions()
	if not (optionsCategory and Settings and Settings.OpenToCategory) then
		Print(L.noOptions)
	elseif InCombatLockdown and InCombatLockdown() then
		Print(L.combat)
	else
		local id = optionsCategory.GetID and optionsCategory:GetID() or optionsCategory.ID
		if not pcall(Settings.OpenToCategory, id) then Print(L.noOptions) end
	end
end

-- /tit opens the options; /tit totals prints the same texts as the line at the top
SLASH_TURNINTOTALS1 = "/tit"
SlashCmdList.TURNINTOTALS = function(msg)
	if (msg or ""):lower():match("^%s*totals?%s*$") then
		local r = Collect()
		local title, values, more = LineTexts(r, TurnInTotalsDB and TurnInTotalsDB.showSummaryTotal and r.allCount > 0)
		Print(("%s: %s%s"):format(title, values, more and ("   " .. more) or ""))
	else
		OpenOptions()
	end
end
