local _, CooldownManagerUtils = ...
local _, C_Timer, CreateFrame = CooldownManagerUtils.TraceEnv("visibility")

local function IsSupportedClient()
	return CooldownManagerUtils:GetWoWBuildNr() >= 120000 or CooldownManagerUtils:IsForever()
end

local function IsSecret(value)
	return CooldownManagerUtils:IsSecret(value)
end

local function SafeBoolCall(fn, ...)
	if type(fn) ~= "function" then return false end
	local ok, value = pcall(fn, ...)
	if not ok or IsSecret(value) then return false end
	return value == true
end

local function IsVehicleSupported()
	return CooldownManagerUtils:GetWoWBuildNr() >= 30000 and type(UnitInVehicle) == "function"
end

local function IsPetBattleSupported()
	return type(C_PetBattles) == "table" and type(C_PetBattles.IsInBattle) == "function"
end

local CONDITION_GROUPS = {
	{
		key = "combat",
		titleKey = "LID_VISIBILITY_GROUP_COMBAT",
		conditions = {
			{key = "combat", labelKey = "LID_VISIBILITY_COND_COMBAT"},
			{key = "outOfCombat", labelKey = "LID_VISIBILITY_COND_OUT_OF_COMBAT"}
		}
	},
	{
		key = "zones",
		titleKey = "LID_VISIBILITY_GROUP_ZONES",
		conditions = {
			{key = "rested", labelKey = "LID_VISIBILITY_COND_RESTED"},
			{key = "world", labelKey = "LID_VISIBILITY_COND_WORLD"},
			{key = "dungeon", labelKey = "LID_VISIBILITY_COND_DUNGEON"},
			{key = "raid", labelKey = "LID_VISIBILITY_COND_RAID"},
			{key = "bg", labelKey = "LID_VISIBILITY_COND_BG"},
			{key = "arena", labelKey = "LID_VISIBILITY_COND_ARENA"}
		}
	},
	{
		key = "state",
		titleKey = "LID_VISIBILITY_GROUP_STATE",
		conditions = {
			{key = "solo", labelKey = "LID_VISIBILITY_COND_SOLO"},
			{key = "inGroup", labelKey = "LID_VISIBILITY_COND_IN_GROUP"},
			{key = "mounted", labelKey = "LID_VISIBILITY_COND_MOUNTED"},
			{key = "stealthed", labelKey = "LID_VISIBILITY_COND_STEALTHED"},
			{key = "inVehicle", labelKey = "LID_VISIBILITY_COND_VEHICLE", isSupported = IsVehicleSupported}
		}
	}
}

local CONDITION_BY_KEY = {}
local CONDITION_ORDER = {}
for _, group in ipairs(CONDITION_GROUPS) do
	for _, cond in ipairs(group.conditions) do
		CONDITION_BY_KEY[cond.key] = cond
		table.insert(CONDITION_ORDER, cond)
	end
end

local ALPHA_CHOICES = {
	{value = nil, labelKey = "LID_VISIBILITY_ALPHA_DEFAULT"},
	{value = 0.75, label = "75%"},
	{value = 0.5, label = "50%"},
	{value = 0.35, label = "35%"},
	{value = 0.2, label = "20%"},
	{value = 0, labelKey = "LID_VISIBILITY_ALPHA_HIDDEN"}
}

local VISIBILITY_PRESETS = {
	{key = "always", labelKey = "LID_VISIBILITY_PRESET_ALWAYS", rules = {}},
	{key = "outOfCombat", labelKey = "LID_VISIBILITY_PRESET_OOC_ONLY", rules = {combat = 0}},
	{key = "inCombat", labelKey = "LID_VISIBILITY_PRESET_COMBAT_ONLY", rules = {outOfCombat = 0}},
	{key = "fadeInCombat", labelKey = "LID_VISIBILITY_PRESET_FADE_COMBAT", rules = {combat = 0.35}},
	{key = "fadeOutOfCombat", labelKey = "LID_VISIBILITY_PRESET_FADE_OOC", rules = {outOfCombat = 0.35}},
	{key = "notRested", labelKey = "LID_VISIBILITY_PRESET_NOT_RESTED", rules = {rested = 0}},
	{key = "notRestedBG", labelKey = "LID_VISIBILITY_PRESET_NOT_RESTED_BG", rules = {rested = 0, bg = 0}},
	{key = "pveInstances", labelKey = "LID_VISIBILITY_PRESET_PVE_INSTANCES", rules = {world = 0, bg = 0, arena = 0}},
	{key = "raidsOnly", labelKey = "LID_VISIBILITY_PRESET_RAIDS_ONLY", rules = {world = 0, dungeon = 0, bg = 0, arena = 0}},
	{key = "groupOnly", labelKey = "LID_VISIBILITY_PRESET_GROUP_ONLY", rules = {solo = 0}}
}

local GLOBAL_OPTION_CONDITIONS = {"combat", "outOfCombat", "rested", "world", "dungeon", "raid", "bg", "arena", "solo", "mounted", "stealthed"}

local currentState = {}
local stateInitialized = false
local combatRegenState = nil
local visibilityClipboard = nil

CooldownManagerUtils.VISIBILITY_VISIBLE_OUT_OF_COMBAT = 3
CooldownManagerUtils.VISIBILITY_CONDITION_GROUPS = CONDITION_GROUPS
CooldownManagerUtils.VISIBILITY_GLOBAL_CONDITIONS = GLOBAL_OPTION_CONDITIONS

local function IsConditionSupported(cond)
	return cond ~= nil and (cond.isSupported == nil or cond.isSupported())
end

local function NormalizeRuleValue(value)
	if value == false or value == nil then return nil end
	if value == true then return 0 end
	local numeric = tonumber(value)
	if not numeric or numeric >= 1 then return nil end
	if numeric <= 0 then return 0 end
	return math.floor(numeric * 100 + 0.5) / 100
end

local function CopyRulesTable(rules)
	if type(rules) ~= "table" then return nil end
	local copy = {}
	local hasAny = false
	for key, value in pairs(rules) do
		if CONDITION_BY_KEY[key] then
			local normalized = NormalizeRuleValue(value)
			if normalized ~= nil then
				copy[key] = normalized
				hasAny = true
			end
		end
	end
	return hasAny and copy or nil
end

local function ReadCurrentVisibilityState(target)
	local inCombat
	if combatRegenState ~= nil then
		inCombat = combatRegenState
	else
		inCombat = SafeBoolCall(InCombatLockdown) or SafeBoolCall(UnitAffectingCombat, "player")
	end
	local rested = SafeBoolCall(IsResting)
	local inInstance, instanceType = false, "none"
	if type(IsInInstance) == "function" then
		local ok, inst, kind = pcall(IsInInstance)
		if ok and not IsSecret(inst) and not IsSecret(kind) then
			inInstance = inst == true
			if type(kind) == "string" then instanceType = kind end
		end
	end

	local inGroup = SafeBoolCall(IsInGroup) or SafeBoolCall(IsInRaid)
	local mounted = SafeBoolCall(IsMounted)
	local stealthed = SafeBoolCall(IsStealthed)
	local inVehicle = IsVehicleSupported() and SafeBoolCall(UnitInVehicle, "player") or false
	local inPetBattle = IsPetBattleSupported() and SafeBoolCall(C_PetBattles.IsInBattle) or false
	local isWorld = not inInstance or instanceType == "none"

	target.combat = inCombat
	target.outOfCombat = not inCombat
	target.rested = rested
	target.world = isWorld
	target.dungeon = inInstance and (instanceType == "party" or instanceType == "scenario")
	target.raid = inInstance and instanceType == "raid"
	target.bg = inInstance and instanceType == "pvp"
	target.arena = inInstance and instanceType == "arena"
	target.solo = not inGroup
	target.inGroup = inGroup
	target.mounted = mounted
	target.stealthed = stealthed
	target.inVehicle = inVehicle
	target.inPetBattle = inPetBattle
end

function CooldownManagerUtils.GetVisibilityState()
	if not stateInitialized then
		ReadCurrentVisibilityState(currentState)
		stateInitialized = true
	end
	return currentState
end

local scratchNextState = {}
function CooldownManagerUtils.RefreshVisibilityState(forceUpdate)
	ReadCurrentVisibilityState(scratchNextState)
	local changed = not stateInitialized
	for key, value in pairs(scratchNextState) do
		if currentState[key] ~= value then
			currentState[key] = value
			changed = true
		end
	end
	stateInitialized = true
	if (changed or forceUpdate) and CooldownManagerUtils.ScheduleReminderUpdate then
		CooldownManagerUtils:ScheduleReminderUpdate()
	end
	return changed
end

function CooldownManagerUtils.SetCombatVisibilityState(inCombat)
	if inCombat == nil then
		combatRegenState = nil
	else
		combatRegenState = inCombat == true
	end
	return CooldownManagerUtils.RefreshVisibilityState()
end

function CooldownManagerUtils.HasVisibilityRules(rules)
	if type(rules) ~= "table" then return false end
	for key, value in pairs(rules) do
		if CONDITION_BY_KEY[key] and NormalizeRuleValue(value) ~= nil then return true end
	end
	return false
end

function CooldownManagerUtils.GetVisibilityRuleKind(rules)
	if type(rules) ~= "table" then return nil end
	local hasFade = false
	for key, value in pairs(rules) do
		if CONDITION_BY_KEY[key] then
			local normalized = NormalizeRuleValue(value)
			if normalized == 0 then return "hide" end
			if normalized ~= nil then hasFade = true end
		end
	end
	return hasFade and "fade" or nil
end

function CooldownManagerUtils.EvaluateVisibilityRules(rules, state)
	if type(rules) ~= "table" then return 1 end
	local activeState = state or CooldownManagerUtils.GetVisibilityState()
	local alpha = 1
	for key, value in pairs(rules) do
		if activeState[key] == true then
			local normalized = NormalizeRuleValue(value)
			if normalized ~= nil and normalized < alpha then
				alpha = normalized
				if alpha <= 0 then return 0 end
			end
		end
	end
	return alpha
end

function CooldownManagerUtils:GetGlobalVisibilityRules()
	local options = self:GetOptions()
	return type(options.visibility) == "table" and options.visibility or nil
end

function CooldownManagerUtils:GetGlobalVisibilityRule(conditionKey)
	local rules = self:GetGlobalVisibilityRules()
	if not rules then return nil end
	return NormalizeRuleValue(rules[conditionKey])
end

function CooldownManagerUtils:SetGlobalVisibilityRule(conditionKey, value)
	if not CONDITION_BY_KEY[conditionKey] then return end
	local options = self:GetOptions()
	local normalized = NormalizeRuleValue(value)
	if normalized == nil then
		if type(options.visibility) == "table" then
			options.visibility[conditionKey] = nil
			if next(options.visibility) == nil then options.visibility = nil end
		end
	else
		if type(options.visibility) ~= "table" then options.visibility = {} end
		options.visibility[conditionKey] = normalized
	end
	self:ScheduleReminderUpdate()
end

function CooldownManagerUtils:GetActiveBuffVisibility()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	if type(CooldownManagerUtilsDB.activeBuffVisibility) ~= "table" then CooldownManagerUtilsDB.activeBuffVisibility = {} end
	return CooldownManagerUtilsDB.activeBuffVisibility
end

function CooldownManagerUtils:GetEntryVisibilityRules(spellID, isActive)
	if not spellID then return nil end
	if isActive then
		local map = CooldownManagerUtilsDB and CooldownManagerUtilsDB.activeBuffVisibility
		return type(map) == "table" and type(map[spellID]) == "table" and map[spellID] or nil
	end
	local profile = self:GetProfile()
	return type(profile.visibility) == "table" and type(profile.visibility[spellID]) == "table" and profile.visibility[spellID] or nil
end

function CooldownManagerUtils:SetEntryVisibilityRules(spellID, isActive, rules)
	if not spellID then return end
	local copy = CopyRulesTable(rules)
	if isActive then
		local map = self:GetActiveBuffVisibility()
		map[spellID] = copy
	else
		local profile = self:GetProfile()
		if copy then
			if type(profile.visibility) ~= "table" then profile.visibility = {} end
			profile.visibility[spellID] = copy
		elseif type(profile.visibility) == "table" then
			profile.visibility[spellID] = nil
			if next(profile.visibility) == nil then profile.visibility = nil end
		end
	end
	self:UpdateReminderBar()
	if self.RefreshReminderSettings then self:RefreshReminderSettings() end
end

function CooldownManagerUtils:SetEntryVisibilityRule(spellID, isActive, conditionKey, value)
	if not spellID or not CONDITION_BY_KEY[conditionKey] then return end
	local current = CopyRulesTable(self:GetEntryVisibilityRules(spellID, isActive)) or {}
	current[conditionKey] = NormalizeRuleValue(value)
	self:SetEntryVisibilityRules(spellID, isActive, current)
end

function CooldownManagerUtils:GetBarVisibilityRules(reminderType)
	if not self.GetReminderSettingsForType then return nil end
	local settings = self.GetReminderSettingsForType(reminderType)
	return type(settings) == "table" and type(settings.visibilityRules) == "table" and settings.visibilityRules or nil
end

function CooldownManagerUtils:SetBarVisibilityRules(reminderType, rules)
	if not self.GetReminderSettingsForType then return end
	local settings = self.GetReminderSettingsForType(reminderType)
	if type(settings) ~= "table" then return end
	settings.visibilityRules = CopyRulesTable(rules)
	if self.ApplyReminderSettingsForType then
		self.ApplyReminderSettingsForType(reminderType)
	else
		self:UpdateReminderBar()
	end
	if self.RefreshReminderSettings then self:RefreshReminderSettings() end
end

function CooldownManagerUtils:SetBarVisibilityRule(reminderType, conditionKey, value)
	if not CONDITION_BY_KEY[conditionKey] then return end
	local current = CopyRulesTable(self:GetBarVisibilityRules(reminderType)) or {}
	current[conditionKey] = NormalizeRuleValue(value)
	self:SetBarVisibilityRules(reminderType, current)
end

function CooldownManagerUtils.EvaluateBarVisibility(frame)
	local baseOpacity = frame and frame.baseOpacity or 1
	if CooldownManagerUtils.IsEditModeActive and CooldownManagerUtils.IsEditModeActive() then return true, baseOpacity end
	local state = CooldownManagerUtils.GetVisibilityState()
	if state.inPetBattle then return false, 0 end

	local visibleSetting = frame and frame.visibleSetting or 0
	local inCombatSetting = Enum and Enum.CooldownViewerVisibleSetting and Enum.CooldownViewerVisibleSetting.InCombat or 1
	local hiddenSetting = Enum and Enum.CooldownViewerVisibleSetting and Enum.CooldownViewerVisibleSetting.Hidden or 2
	if visibleSetting == hiddenSetting then return false, 0 end
	if visibleSetting == inCombatSetting and not state.combat then return false, 0 end
	if visibleSetting == CooldownManagerUtils.VISIBILITY_VISIBLE_OUT_OF_COMBAT and state.combat then return false, 0 end

	local globalAlpha = CooldownManagerUtils.EvaluateVisibilityRules(CooldownManagerUtils:GetGlobalVisibilityRules(), state)
	if globalAlpha <= 0 then return false, 0 end

	local barAlpha = CooldownManagerUtils.EvaluateVisibilityRules(frame and frame.visibilityRules, state)
	if barAlpha <= 0 then return false, 0 end

	local multiplier = math.min(globalAlpha, barAlpha)
	return true, baseOpacity * multiplier
end

function CooldownManagerUtils.EvaluateEntryVisibility(entry, isActive)
	if not entry or (CooldownManagerUtils.IsEditModeActive and CooldownManagerUtils.IsEditModeActive()) then return true, 1 end
	local rules = CooldownManagerUtils:GetEntryVisibilityRules(entry.spellID, isActive == true)
	if not rules then return true, 1 end
	local alpha = CooldownManagerUtils.EvaluateVisibilityRules(rules, CooldownManagerUtils.GetVisibilityState())
	if alpha <= 0 then return false, 0 end
	return true, alpha
end

function CooldownManagerUtils.FormatVisibilitySummary(rules, compact)
	if type(rules) ~= "table" then return nil end
	local hiddenParts = {}
	local fadeParts = {}
	local totalCount = 0
	for _, cond in ipairs(CONDITION_ORDER) do
		if IsConditionSupported(cond) then
			local normalized = NormalizeRuleValue(rules[cond.key])
			if normalized ~= nil then
				totalCount = totalCount + 1
				local label = CooldownManagerUtils:Trans(cond.labelKey)
				if normalized == 0 then
					table.insert(hiddenParts, label)
				else
					table.insert(fadeParts, format("%s (%d%%)", label, math.floor(normalized * 100 + 0.5)))
				end
			end
		end
	end

	if totalCount == 0 then return nil end
	if compact then
		if totalCount > 2 then return format(CooldownManagerUtils:Trans("LID_VISIBILITY_RULES_COUNT"), totalCount) end
		local parts = {}
		for _, text in ipairs(hiddenParts) do table.insert(parts, text) end
		for _, text in ipairs(fadeParts) do table.insert(parts, text) end
		return table.concat(parts, ", ")
	end

	local segments = {}
	if #hiddenParts > 0 then
		table.insert(segments, format(CooldownManagerUtils:Trans("LID_VISIBILITY_SUMMARY_HIDDEN"), table.concat(hiddenParts, ", ")))
	end
	if #fadeParts > 0 then
		table.insert(segments, format(CooldownManagerUtils:Trans("LID_VISIBILITY_SUMMARY_FADE"), table.concat(fadeParts, ", ")))
	end
	return table.concat(segments, " | ")
end

function CooldownManagerUtils.CopyVisibilityClipboard(rules)
	visibilityClipboard = CopyRulesTable(rules) or {}
end

function CooldownManagerUtils.HasVisibilityClipboard()
	return visibilityClipboard ~= nil
end

function CooldownManagerUtils.GetVisibilityClipboard()
	return CopyRulesTable(visibilityClipboard)
end

function CooldownManagerUtils.GetVisibilityConditionText(cond, rules)
	local label = CooldownManagerUtils:Trans(cond.labelKey)
	local value = type(rules) == "table" and NormalizeRuleValue(rules[cond.key]) or nil
	if value ~= nil and value > 0 then
		return format("%s (%d%%)", label, math.floor(value * 100 + 0.5))
	end
	return label
end

local function AddConditionAlphaSubmenu(checkbox, condKey, getRules, setRule, refresh)
	if not checkbox or not checkbox.CreateRadio then return end
	for _, choice in ipairs(ALPHA_CHOICES) do
		local choiceValue = choice.value
		local choiceLabel = choice.labelKey and CooldownManagerUtils:Trans(choice.labelKey) or choice.label
		checkbox:CreateRadio(
			choiceLabel,
			function()
				local rules = getRules()
				local cur = type(rules) == "table" and NormalizeRuleValue(rules[condKey]) or nil
				return cur == choiceValue
			end,
			function()
				setRule(condKey, choiceValue)
				return refresh
			end
		)
	end
end

local function AddConditionMenuItem(root, cond, getRules, setRule, refresh)
	if not IsConditionSupported(cond) then return end
	local condKey = cond.key
	local checkbox = root:CreateCheckbox(
		CooldownManagerUtils.GetVisibilityConditionText(cond, getRules()),
		function()
			local rules = getRules()
			return type(rules) == "table" and NormalizeRuleValue(rules[condKey]) ~= nil
		end,
		function()
			local rules = getRules()
			local active = type(rules) == "table" and NormalizeRuleValue(rules[condKey]) ~= nil
			setRule(condKey, active and nil or 0)
			return refresh
		end
	)
	AddConditionAlphaSubmenu(checkbox, condKey, getRules, setRule, refresh)
end

function CooldownManagerUtils.BuildVisibilityMenu(root, config)
	local refresh = MenuResponse ~= nil and MenuResponse.Refresh or nil
	local getRules = config.getRules
	local setRule = config.setRule
	local setRules = config.setRules

	if config.title then root:CreateTitle(config.title) end
	if config.subtitle then
		local hint = root:CreateTitle(config.subtitle)
		if hint and hint.SetEnabled then hint:SetEnabled(false) end
	end

	for groupIndex, group in ipairs(CONDITION_GROUPS) do
		if groupIndex > 1 then root:CreateDivider() end
		root:CreateTitle(CooldownManagerUtils:Trans(group.titleKey))
		for _, cond in ipairs(group.conditions) do
			AddConditionMenuItem(root, cond, getRules, setRule, refresh)
		end
	end

	root:CreateDivider()
	local presetSub = root:CreateButton(CooldownManagerUtils:Trans("LID_VISIBILITY_PRESETS"))
	if presetSub and presetSub.CreateButton then
		for _, preset in ipairs(VISIBILITY_PRESETS) do
			local presetRules = preset.rules
			presetSub:CreateButton(CooldownManagerUtils:Trans(preset.labelKey), function()
				setRules(presetRules)
				return refresh
			end)
		end
	end

	if config.allowCopyPaste ~= false then
		local copyBtn = root:CreateButton(CooldownManagerUtils:Trans("LID_VISIBILITY_COPY"), function()
			CooldownManagerUtils.CopyVisibilityClipboard(getRules())
		end)
		if copyBtn and copyBtn.SetEnabled and not CooldownManagerUtils.HasVisibilityRules(getRules()) then
			copyBtn:SetEnabled(false)
		end

		if CooldownManagerUtils.HasVisibilityClipboard() then
			root:CreateButton(CooldownManagerUtils:Trans("LID_VISIBILITY_PASTE"), function()
				setRules(CooldownManagerUtils.GetVisibilityClipboard())
				return refresh
			end)
		end
	end

	local resetBtn = root:CreateButton(CooldownManagerUtils:Trans("LID_VISIBILITY_RESET"), function()
		setRules(nil)
		return refresh
	end)
	if resetBtn and resetBtn.SetEnabled and not CooldownManagerUtils.HasVisibilityRules(getRules()) then
		resetBtn:SetEnabled(false)
	end

	if config.onExtraItems then config.onExtraItems(root) end
end

if IsSupportedClient() then
	local visibilityEventFrame = CreateFrame("Frame")
	local events = {
		"PLAYER_ENTERING_WORLD",
		"PLAYER_REGEN_DISABLED",
		"PLAYER_REGEN_ENABLED",
		"PLAYER_UPDATE_RESTING",
		"ZONE_CHANGED_NEW_AREA",
		"GROUP_ROSTER_UPDATE",
		"PLAYER_MOUNT_DISPLAY_CHANGED",
		"UPDATE_STEALTH",
		"UPDATE_SHAPESHIFT_FORM",
		"PLAYER_CONTROL_GAINED",
		"PLAYER_CONTROL_LOST"
	}
	for _, eventName in ipairs(events) do
		pcall(visibilityEventFrame.RegisterEvent, visibilityEventFrame, eventName)
	end
	if IsVehicleSupported() then
		pcall(visibilityEventFrame.RegisterUnitEvent, visibilityEventFrame, "UNIT_ENTERED_VEHICLE", "player")
		pcall(visibilityEventFrame.RegisterUnitEvent, visibilityEventFrame, "UNIT_EXITED_VEHICLE", "player")
	end
	if IsPetBattleSupported() then
		pcall(visibilityEventFrame.RegisterEvent, visibilityEventFrame, "PET_BATTLE_OPENING_START")
		pcall(visibilityEventFrame.RegisterEvent, visibilityEventFrame, "PET_BATTLE_OPENING_DONE")
		pcall(visibilityEventFrame.RegisterEvent, visibilityEventFrame, "PET_BATTLE_CLOSE")
		pcall(visibilityEventFrame.RegisterEvent, visibilityEventFrame, "PET_BATTLE_OVER")
	end

	visibilityEventFrame:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_REGEN_DISABLED" then
			combatRegenState = true
		elseif event == "PLAYER_REGEN_ENABLED" then
			combatRegenState = false
		elseif event == "PLAYER_ENTERING_WORLD" then
			combatRegenState = nil
		end
		CooldownManagerUtils.RefreshVisibilityState()
		if event == "PLAYER_ENTERING_WORLD" then
			C_Timer.After(0.5, CooldownManagerUtils.RefreshVisibilityState)
		elseif event == "PLAYER_MOUNT_DISPLAY_CHANGED" or event == "PLAYER_CONTROL_GAINED" or event == "PLAYER_CONTROL_LOST" then
			C_Timer.After(0.2, CooldownManagerUtils.RefreshVisibilityState)
		end
	end)
end
