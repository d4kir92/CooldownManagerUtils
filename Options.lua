local _, CooldownManagerUtils = ...
local _, _, CreateFrame = CooldownManagerUtils.TraceEnv("options")
local optionsWindow = nil
local cdmButton = nil
local ICON = CooldownManagerUtils:GetAddonIcon()
local DEFAULT_WIDTH = 420
local DEFAULT_HEIGHT = 420
local MIN_WIDTH = 400
local OPTION_DEFAULTS = {
	EXPIRYWARNINGTIME = 5,
	AMMOWARNINGCOUNT = 200,
	COOLDOWNTEXTSCALE = 100,
	COUNTTEXTSCALE = 100,
	ALLOWGROUPDODGEPROC = false
}

CooldownManagerUtils.LANGUAGES = {{"English", "enUS"}, {"Deutsch", "deDE"}, {"Español (España)", "esES"}, {"Español (México)", "esMX"}, {"Français", "frFR"}, {"Italiano", "itIT"}, {"한국어", "koKR"}, {"Português (Brasil)", "ptBR"}, {"Русский", "ruRU"}, {"简体中文", "zhCN"}, {"繁體中文", "zhTW"}}
local languageNames = {}
for _, info in ipairs(CooldownManagerUtils.LANGUAGES) do
	languageNames[info[2]] = info[1]
end

local languageCallbacks = {}
function CooldownManagerUtils:GetLanguage()
	local lang = type(CooldownManagerUtilsGlobalDB) == "table" and CooldownManagerUtilsGlobalDB.LANGUAGE or nil
	if languageNames[lang] then return lang end
	return languageNames[GetLocale()] and GetLocale() or "enUS"
end

function CooldownManagerUtils:GetLanguageName()
	return languageNames[self:GetLanguage()]
end

local LibTrans = CooldownManagerUtils.Trans
function CooldownManagerUtils:Trans(key, lang, ...)
	return LibTrans(self, key, lang or CooldownManagerUtils:GetLanguage(), ...)
end

function CooldownManagerUtils:OnLanguage(callback)
	table.insert(languageCallbacks, callback)
end

function CooldownManagerUtils:SetLanguage(lang)
	if not languageNames[lang] or lang == self:GetLanguage() then return end
	CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}
	CooldownManagerUtilsGlobalDB.LANGUAGE = lang ~= GetLocale() and lang or nil
	for _, callback in ipairs(languageCallbacks) do
		callback()
	end
end

function CooldownManagerUtils:GetOptions()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	CooldownManagerUtilsDB.options = CooldownManagerUtilsDB.options or {}
	return CooldownManagerUtilsDB.options
end

function CooldownManagerUtils:GetOption(key)
	local value = self:GetOptions()[key]
	if value == nil then return OPTION_DEFAULTS[key] end
	return value
end

function CooldownManagerUtils:GetExpiryWarningTime()
	local seconds = tonumber(self:GetOption("EXPIRYWARNINGTIME"))
	if not seconds or seconds <= 0 then return nil end
	return seconds
end

function CooldownManagerUtils:GetAmmoWarningCount()
	return tonumber(self:GetOption("AMMOWARNINGCOUNT")) or 0
end

function CooldownManagerUtils:GetCooldownTextScale()
	local scale = tonumber(self:GetOption("COOLDOWNTEXTSCALE"))
	if not scale or scale < 50 then return 1 end
	return math.min(scale, 300) / 100
end

function CooldownManagerUtils:GetCountTextScale()
	local scale = tonumber(self:GetOption("COUNTTEXTSCALE"))
	if not scale or scale < 50 then return 1 end
	return math.min(scale, 300) / 100
end

function CooldownManagerUtils:IsGroupDodgeProcAllowed()
	return self:GetOption("ALLOWGROUPDODGEPROC") == true
end

function CooldownManagerUtils:ToggleOptions()
	if not optionsWindow then self:InitOptions() end
	if not optionsWindow then return end
	optionsWindow:Toggle()
	if optionsWindow:IsShown() then optionsWindow:Raise() end
end

local function GetVersionText()
	local version = CooldownManagerUtils:GetAddonVersion()
	return version and (" v" .. version) or ""
end

local function SetOption(key, value)
	CooldownManagerUtils:GetOptions()[key] = value
	CooldownManagerUtils:ScheduleReminderUpdate()
end

local function AddLanguageSelector(window)
	window.languageRefresh = {}
	for _, method in ipairs({"AddCategory", "AddCheckbox", "AddSlider"}) do
		local add = window[method]
		window[method] = function(self, tab)
			local key = tab.label
			local widget = add(self, tab)
			local element = self.elements[#self.elements]
			local function Refresh()
				local text = CooldownManagerUtils:Trans(key)
				if method == "AddSlider" then
					widget.Label:SetText(text .. ": " .. tostring(widget.value))
				else
					widget.Label:SetText(text)
				end

				CooldownManagerUtils.UI:SetLabel(element, text)
				CooldownManagerUtils.UI:RefreshNewBadge(widget)
				CooldownManagerUtils.UI:RefreshNewBadge(widget:GetParent())
			end

			if method == "AddSlider" then widget.slider:HookScript("OnValueChanged", Refresh) end
			table.insert(self.languageRefresh, Refresh)
			return widget
		end
	end

	function window.LanguageMenu(_, root)
		root:CreateTitle(CooldownManagerUtils:Trans("LID_LANGUAGE"))
		for _, info in ipairs(CooldownManagerUtils.LANGUAGES) do
			local lang = info[2]
			root:CreateRadio(format("%s (%s)", info[1], lang), function() return CooldownManagerUtils:GetLanguage() == lang end, function() CooldownManagerUtils:SetLanguage(lang) end)
		end
	end

	if CooldownManagerUtils:CheckTemplates("WowStyle1DropdownTemplate") then
		window.Language = CreateFrame("DropdownButton", "CooldownManagerUtilsOptions_Language", window.titleBar or window, "WowStyle1DropdownTemplate")
		window.Language:SetScale(0.8)
		window.Language:SetSize(130, 25)
		window.Language:SetPoint("TOPLEFT", window.titleBar or window, "TOPLEFT", 10, -1.25)
		window.Language:SetSelectionText(function() return CooldownManagerUtils:GetLanguageName() end)
		window.Language:SetTooltip(function(tooltip) tooltip:SetText(CooldownManagerUtils:Trans("LID_LANGUAGE")) end)
		window.Language:SetupMenu(window.LanguageMenu)
	else
		window.Language = CooldownManagerUtils:CreateButton("CooldownManagerUtilsOptions_Language", window.titleBar or window)
		window.Language:SetSize(104, 20)
		window.Language:SetPoint("TOPLEFT", window.titleBar or window, "TOPLEFT", 7, -2)
		window.Language.Arrow = window.Language:CreateTexture(nil, "OVERLAY")
		window.Language.Arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
		window.Language.Arrow:SetSize(16, 16)
		window.Language.Arrow:SetPoint("RIGHT", window.Language, "RIGHT", -2, 0)
		window.Language:SetScript("OnClick", function(button)
			if MenuUtil and MenuUtil.CreateContextMenu then
				MenuUtil.CreateContextMenu(button, window.LanguageMenu)
			else
				local current = 1
				for index, info in ipairs(CooldownManagerUtils.LANGUAGES) do
					if info[2] == CooldownManagerUtils:GetLanguage() then current = index end
				end

				CooldownManagerUtils:SetLanguage(CooldownManagerUtils.LANGUAGES[current % #CooldownManagerUtils.LANGUAGES + 1][2])
			end
		end)

		window.Language:SetScript("OnEnter", function(button)
			GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
			GameTooltip:SetText(CooldownManagerUtils:Trans("LID_LANGUAGE"))
			GameTooltip:Show()
		end)

		window.Language:SetScript("OnLeave", GameTooltip_Hide)
	end

	window.Language:SetText(CooldownManagerUtils:GetLanguageName())
	CooldownManagerUtils:OnLanguage(function()
		for _, refresh in ipairs(window.languageRefresh) do
			refresh()
		end

		window.Language:SetText(CooldownManagerUtils:GetLanguageName())
		if window.Language.GenerateMenu then window.Language:GenerateMenu() end
		if window.search then
			window.search.Hint:SetText(CooldownManagerUtils:Trans("LID_SEARCH"))
			window:Filter(window.search:GetText())
		end
	end)
end

function CooldownManagerUtils:InitOptions()
	if optionsWindow then return end
	local options = self:GetOptions()
	optionsWindow = self:CreateUIWindow({
		["name"] = "CooldownManagerUtilsOptions",
		["pTab"] = {"CENTER"},
		["width"] = math.max(MIN_WIDTH, self:GV(options, "WINDOWWIDTH", DEFAULT_WIDTH)),
		["height"] = self:GV(options, "WINDOWHEIGHT", DEFAULT_HEIGHT),
		["minWidth"] = MIN_WIDTH,
		["minHeight"] = 240,
		["onResize"] = function(width, height)
			CooldownManagerUtils:SV(options, "WINDOWWIDTH", width)
			CooldownManagerUtils:SV(options, "WINDOWHEIGHT", height)
		end,
		["title"] = format("|T%d:16:16:0:0|t Cooldown Manager Utils%s", ICON, GetVersionText())
	})

	AddLanguageSelector(optionsWindow)
	optionsWindow:SuspendLayout()
	optionsWindow:AddSearch()
	optionsWindow:AddCategory({
		["label"] = "LID_GENERAL",
		["key"] = "GENERAL",
		["search"] = "GENERAL"
	})

	optionsWindow.minimapCheckbox = optionsWindow:AddCheckbox({
		["label"] = "LID_MMBTN",
		["search"] = "MMBTN",
		["added"] = "2026-09-30",
		["value"] = self:GV(options, "MMBTN", self:GetWoWBuild() ~= "RETAIL"),
		["func"] = function(value)
			CooldownManagerUtils:SV(options, "MMBTN", value)
			if value then
				CooldownManagerUtils:ShowMMBtn("CooldownManagerUtils")
			else
				CooldownManagerUtils:HideMMBtn("CooldownManagerUtils")
			end
		end
	})

	if CooldownViewerSettings then
		optionsWindow.cdmMinimapCheckbox = optionsWindow:AddCheckbox({
			["label"] = "LID_MMBTNCDM",
			["search"] = "MMBTNCDM",
			["added"] = "2026-10-11",
			["value"] = self:GV(self:GetCDMMinimapDB(), "MMBTNCDM", true),
			["func"] = function(value) CooldownManagerUtils:SetCDMMinimapButtonShown(value) end
		})
	end

	optionsWindow:AddCategory({
		["label"] = "LID_BUFFREMINDERS_CATEGORY_EXPIRING",
		["key"] = "EXPIRINGBUFFS",
		["search"] = "EXPIRINGBUFFS"
	})

	optionsWindow:AddSlider({
		["label"] = "LID_EXPIRYWARNINGTIME",
		["search"] = "EXPIRYWARNINGTIME",
		["added"] = "2026-09-30",
		["value"] = self:GetOption("EXPIRYWARNINGTIME"),
		["min"] = 1,
		["max"] = 60,
		["step"] = 1,
		["decimals"] = 0,
		["func"] = function(value) SetOption("EXPIRYWARNINGTIME", value) end
	})

	if self:IsForever() then
		optionsWindow:AddCategory({
			["label"] = "LID_ABILITYREMINDERS",
			["key"] = "PROCREMINDERS",
			["search"] = "PROCREMINDERS OVERPOWER DODGE WARRIOR"
		})

		optionsWindow:AddCheckbox({
			["label"] = "LID_ALLOWGROUPDODGEPROC",
			["tooltip"] = "LID_ALLOWGROUPDODGEPROC_TOOLTIP",
			["search"] = "ALLOWGROUPDODGEPROC OVERPOWER DODGE GROUP WARRIOR STANCE",
			["added"] = "2026-12-28",
			["value"] = self:IsGroupDodgeProcAllowed(),
			["func"] = function(value)
				local allowed = value == true
				if not allowed and CooldownManagerUtils.targetDodgeState then CooldownManagerUtils.targetDodgeState.time = nil end
				SetOption("ALLOWGROUPDODGEPROC", allowed)
			end
		})
	end

	optionsWindow:AddCategory({
		["label"] = "LID_TEXT",
		["key"] = "TEXT",
		["search"] = "TEXT"
	})

	optionsWindow:AddSlider({
		["label"] = "LID_COOLDOWNTEXTSCALE",
		["search"] = "COOLDOWNTEXTSCALE",
		["added"] = "2026-12-15",
		["value"] = self:GetOption("COOLDOWNTEXTSCALE"),
		["min"] = 50,
		["max"] = 300,
		["step"] = 5,
		["decimals"] = 0,
		["func"] = function(value)
			SetOption("COOLDOWNTEXTSCALE", value)
			if CooldownManagerUtils.UpdateTextScales then CooldownManagerUtils:UpdateTextScales() end
		end
	})

	optionsWindow:AddSlider({
		["label"] = "LID_COUNTTEXTSCALE",
		["search"] = "COUNTTEXTSCALE",
		["added"] = "2026-12-15",
		["value"] = self:GetOption("COUNTTEXTSCALE"),
		["min"] = 50,
		["max"] = 300,
		["step"] = 5,
		["decimals"] = 0,
		["func"] = function(value)
			SetOption("COUNTTEXTSCALE", value)
			if CooldownManagerUtils.UpdateTextScales then CooldownManagerUtils:UpdateTextScales() end
		end
	})

	optionsWindow:AddCategory({
		["label"] = "LID_VISIBILITY",
		["key"] = "VISIBILITY",
		["search"] = "VISIBILITY"
	})

	local globalVisSpecs = {
		{key = "combat", label = "LID_VISIBILITY_GLOBAL_COMBAT", search = "VISIBILITY COMBAT"},
		{key = "outOfCombat", label = "LID_VISIBILITY_GLOBAL_OUT_OF_COMBAT", search = "VISIBILITY OUTOFCOMBAT"},
		{key = "rested", label = "LID_VISIBILITY_GLOBAL_RESTED", search = "VISIBILITY RESTED CITIES"},
		{key = "world", label = "LID_VISIBILITY_GLOBAL_WORLD", search = "VISIBILITY WORLD"},
		{key = "dungeon", label = "LID_VISIBILITY_GLOBAL_DUNGEON", search = "VISIBILITY DUNGEON"},
		{key = "raid", label = "LID_VISIBILITY_GLOBAL_RAID", search = "VISIBILITY RAID"},
		{key = "bg", label = "LID_VISIBILITY_GLOBAL_BG", search = "VISIBILITY BG BATTLEGROUND"},
		{key = "arena", label = "LID_VISIBILITY_GLOBAL_ARENA", search = "VISIBILITY ARENA"},
		{key = "solo", label = "LID_VISIBILITY_GLOBAL_SOLO", search = "VISIBILITY SOLO"},
		{key = "mounted", label = "LID_VISIBILITY_GLOBAL_MOUNTED", search = "VISIBILITY MOUNTED"},
		{key = "stealthed", label = "LID_VISIBILITY_GLOBAL_STEALTHED", search = "VISIBILITY STEALTHED"}
	}
	for _, spec in ipairs(globalVisSpecs) do
		local condKey = spec.key
		optionsWindow:AddCheckbox({
			["label"] = spec.label,
			["tooltip"] = "LID_VISIBILITY_GLOBAL_TOOLTIP",
			["search"] = spec.search,
			["added"] = "2026-12-17",
			["value"] = self.GetGlobalVisibilityRule and self:GetGlobalVisibilityRule(condKey) == 0 or false,
			["func"] = function(value)
				if CooldownManagerUtils.SetGlobalVisibilityRule then
					CooldownManagerUtils:SetGlobalVisibilityRule(condKey, value and 0 or nil)
				end
			end
		})
	end

	optionsWindow:ResumeLayout()
end

function CooldownManagerUtils:ToggleCooldownManager()
	if C_AddOns and C_AddOns.LoadAddOn and not C_AddOns.IsAddOnLoaded("Blizzard_CooldownViewer") then C_AddOns.LoadAddOn("Blizzard_CooldownViewer") end
	local frame = CooldownViewerSettings
	if frame and frame.TogglePanel then
		frame:TogglePanel()
	else
		self:ToggleOptions()
	end
end

function CooldownManagerUtils:InitMinimapButton()
	local options = self:GetOptions()
	self:CreateMinimapButton({
		["name"] = "CooldownManagerUtils",
		["icon"] = ICON,
		["dbtab"] = options,
		["vTT"] = {{format("|T%d:16:16:0:0|t Cooldown Manager Utils", ICON), strtrim(GetVersionText())}, {self:Trans("LID_LEFTCLICK"), self:Trans("LID_OPENCOOLDOWNMANAGER")}, {self:Trans("LID_RIGHTCLICK"), self:Trans("LID_OPENSETTINGS")}, {self:Trans("LID_SHIFTRIGHTCLICK"), self:Trans("LID_HIDEMINIMAPBUTTON")}},
		["funcL"] = function() CooldownManagerUtils:ToggleCooldownManager() end,
		["funcR"] = function() CooldownManagerUtils:ToggleOptions() end,
		["funcSR"] = function()
			CooldownManagerUtils:SV(options, "MMBTN", false)
			CooldownManagerUtils:HideMMBtn("CooldownManagerUtils")
			if optionsWindow and optionsWindow.minimapCheckbox then optionsWindow.minimapCheckbox:SetChecked(false) end
		end,
		["dbkey"] = "MMBTN"
	})

	self:InitCDMMinimapButton()
end

function CooldownManagerUtils:GetCDMMinimapDB()
	local options = self:GetOptions()
	options.MMBtnCDM = options.MMBtnCDM or {}
	if options.MMBtnCDM.MMBTNCDM == nil then options.MMBtnCDM.MMBTNCDM = true end
	return options.MMBtnCDM
end

function CooldownManagerUtils:UpdateCDMMinimapButton()
	if not cdmButton then return end
	if InCombatLockdown() then
		if not cdmButton.regenFrame then
			cdmButton.regenFrame = CreateFrame("Frame")
			cdmButton.regenFrame:SetScript("OnEvent", function(sel)
				sel:UnregisterEvent("PLAYER_REGEN_ENABLED")
				CooldownManagerUtils:UpdateCDMMinimapButton()
			end)
		end

		cdmButton.regenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end

	if self:GV(self:GetCDMMinimapDB(), "MMBTNCDM", true) then
		self:ShowMMBtn("CooldownManagerUtilsCDM")
	else
		self:HideMMBtn("CooldownManagerUtilsCDM")
	end
end

function CooldownManagerUtils:SetCDMMinimapButtonShown(value)
	self:SV(self:GetCDMMinimapDB(), "MMBTNCDM", value)
	if optionsWindow and optionsWindow.cdmMinimapCheckbox then optionsWindow.cdmMinimapCheckbox:SetChecked(value) end
	self:UpdateCDMMinimapButton()
end

function CooldownManagerUtils:InitCDMMinimapButton()
	if cdmButton or CooldownViewerSettings == nil then return end
	cdmButton = self:CreateMinimapButton({
		["name"] = "CooldownManagerUtilsCDM",
		["atlas"] = "QuestLog-icon-setting",
		["dbtab"] = self:GetCDMMinimapDB(),
		["vTT"] = {{self:Trans("LID_COOLDOWNMANAGER"), format("|T%d:16:16:0:0|t Cooldown Manager Utils", ICON)}, {self:Trans("LID_LEFTCLICK"), self:Trans("LID_OPENCOOLDOWNMANAGER")}, {self:Trans("LID_RIGHTCLICK"), self:Trans("LID_OPENSETTINGS")}, {self:Trans("LID_SHIFTRIGHTCLICK"), self:Trans("LID_HIDEMINIMAPBUTTON")}},
		["funcR"] = function() CooldownManagerUtils:ToggleOptions() end,
		["funcSR"] = function() CooldownManagerUtils:SetCDMMinimapButtonShown(false) end,
		["addoncomp"] = false,
		["border"] = false,
		["dbkey"] = "MMBTNCDM"
	})

	if not cdmButton then return end
	local secure = CreateFrame("Button", "CooldownManagerUtilsCDMSecureButton", cdmButton, "SecureActionButtonTemplate")
	secure:SetAllPoints(cdmButton)
	secure:SetHighlightTexture(136477)
	secure:RegisterForClicks("AnyUp", "AnyDown")
	secure:RegisterForDrag("LeftButton")
	secure:SetAttribute("type1", "macro")
	secure:SetAttribute("macrotext1", "/cdm")
	secure:HookScript("OnClick", function(sel, btnName, down)
		if btnName == "LeftButton" or down then return end
		local onClick = cdmButton:GetScript("OnClick")
		if onClick then onClick(cdmButton, btnName) end
	end)

	for _, scriptName in ipairs({"OnEnter", "OnLeave", "OnDragStart", "OnDragStop"}) do
		secure:SetScript(scriptName, function()
			if ExecuteFrameScript then
				ExecuteFrameScript(cdmButton, scriptName)
			else
				local func = cdmButton:GetScript(scriptName)
				if func then func(cdmButton) end
			end
		end)
	end
end

CooldownManagerUtils:AddSlash("cmu", function(args)
	local sub = strtrim(args or "")
	if strlower(sub) == "profile" or strlower(sub):match("^profile%s") then
		CooldownManagerUtils:ProfilerCommand(strtrim(sub:sub(8)))
	else
		CooldownManagerUtils:ToggleOptions()
	end
end)
CooldownManagerUtils:AddSlash("cooldownmanagerutils", function() CooldownManagerUtils:ToggleOptions() end)
if CooldownManagerUtils.RegisterBlizzOptions then
	CooldownManagerUtils:RegisterBlizzOptions(function()
		if not optionsWindow or not optionsWindow:IsShown() then
			CooldownManagerUtils:ToggleOptions()
		else
			optionsWindow:Raise()
		end
	end)
end
