local _, CooldownManagerUtils = ...
local _, _, CreateFrame = CooldownManagerUtils.TraceEnv("options")
local optionsWindow = nil
local cdmButton = nil
local ICON = CooldownManagerUtils:GetAddonIcon()
local DEFAULT_WIDTH = 680
local DEFAULT_HEIGHT = 500
local MIN_WIDTH = 580
local OPTION_DEFAULTS = {
	EXPIRYWARNINGTIME = 5,
	AMMOWARNINGCOUNT = 200,
	COOLDOWNTEXTSCALE = 100,
	COUNTTEXTSCALE = 100,
	ALLOWGROUPDODGEPROC = false
}

CooldownManagerUtils.LANGUAGES = {{"English", "enUS"}, {"Deutsch", "deDE"}, {"Español (España)", "esES"}, {"Español (México)", "esMX"}, {"Français", "frFR"}, {"Italiano", "itIT"}, {"한국어", "koKR"}, {"Polski", "plPL"}, {"Português (Brasil)", "ptBR"}, {"Русский", "ruRU"}, {"Türkçe", "trTR"}, {"Українська", "ukUA"}, {"简体中文", "zhCN"}, {"繁體中文", "zhTW"}}
local languageNames = {}
for _, info in ipairs(CooldownManagerUtils.LANGUAGES) do
	languageNames[info[2]] = info[1]
end

local languageCallbacks = {}
local function GetGlobalDB()
	CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}
	return CooldownManagerUtilsGlobalDB
end

function CooldownManagerUtils:GetLanguage()
	local lang = type(CooldownManagerUtilsGlobalDB) == "table" and CooldownManagerUtilsGlobalDB.LANGUAGE or nil
	if languageNames[lang] then return lang end
	return languageNames[GetLocale()] and GetLocale() or "enUS"
end

function CooldownManagerUtils:GetLanguageName(lang)
	return languageNames[lang or self:GetLanguage()] or (lang or self:GetLanguage())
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
	local db = GetGlobalDB()
	db.LANGUAGE = lang ~= GetLocale() and lang or nil
	if self.UI ~= nil and self.UI.windows ~= nil then
		for win in pairs(self.UI.windows) do
			if win.RefreshLanguage then win:RefreshLanguage() end
		end
	end
	if self.WhatsNew ~= nil and self.WhatsNew.RefreshLanguage then self.WhatsNew:RefreshLanguage() end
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

local function EnsureDesignAndWhatsNew()
	if CooldownManagerUtils.GetDesign == nil then
		CooldownManagerUtils:InitAddonDesign({
			["getDB"] = GetGlobalDB,
			["key"] = "DESIGN",
			["default"] = "modern"
		})
	end
	if CooldownManagerUtils.WhatsNew == nil then
		local db = GetGlobalDB()
		db.WHATSNEW = db.WHATSNEW or {}
		CooldownManagerUtils.WhatsNew = CooldownManagerUtils:CreateUIWhatsNew({
			["name"] = "CooldownManagerUtilsWhatsNew",
			["title"] = format("|T%d:16:16:0:0|t Cooldown Manager Utils%s", ICON, GetVersionText()),
			["db"] = db.WHATSNEW,
			["since"] = "2026-12-28",
			["getSettings"] = function()
				if not optionsWindow then CooldownManagerUtils:InitOptions() end
				return optionsWindow
			end
		})
	end
end

function CooldownManagerUtils:InitOptions()
	if optionsWindow then return end
	EnsureDesignAndWhatsNew()
	local options = self:GetOptions()
	local savedWidth = self:GV(options, "WINDOWWIDTH", DEFAULT_WIDTH)
	if savedWidth < MIN_WIDTH then savedWidth = DEFAULT_WIDTH end
	optionsWindow = self:CreateUIWindow({
		["name"] = "CooldownManagerUtilsOptions",
		["pTab"] = {"CENTER"},
		["width"] = savedWidth,
		["height"] = self:GV(options, "WINDOWHEIGHT", DEFAULT_HEIGHT),
		["minWidth"] = MIN_WIDTH,
		["minHeight"] = 300,
		["navigation"] = "pages",
		["navWidth"] = 192,
		["design"] = self:GetDesign(),
		["onResize"] = function(width, height)
			CooldownManagerUtils:SV(options, "WINDOWWIDTH", width)
			CooldownManagerUtils:SV(options, "WINDOWHEIGHT", height)
		end,
		["title"] = format("|T%d:16:16:0:0|t Cooldown Manager Utils%s", ICON, GetVersionText())
	})

	optionsWindow:SuspendLayout()
	optionsWindow:AddSearch()

	optionsWindow:AddCategory({
		["label"] = "LID_BUFFREMINDERS_CATEGORY_EXPIRING",
		["key"] = "EXPIRINGBUFFS",
		["search"] = "EXPIRINGBUFFS",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\Spell_Holy_BorrowedTime",
		["navSection"] = "LID_NAV_ALERTS"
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
			["search"] = "PROCREMINDERS OVERPOWER DODGE WARRIOR",
			["level"] = 1,
			["navIcon"] = "Interface\\Icons\\Ability_MeleeDamage",
			["navSection"] = "LID_NAV_COMBAT"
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
		["search"] = "TEXT",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\INV_Scroll_03",
		["navSection"] = "LID_NAV_APPEARANCE"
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
		["search"] = "VISIBILITY",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\Ability_Stealth",
		["navSection"] = "LID_NAV_DISPLAY"
	})

	local visibilityGroups = {
		{
			["key"] = "VISIBILITY_COMBAT",
			["label"] = "LID_VISIBILITY_GROUP_COMBAT",
			["specs"] = {
				{key = "combat", label = "LID_VISIBILITY_GLOBAL_COMBAT", search = "VISIBILITY COMBAT"},
				{key = "outOfCombat", label = "LID_VISIBILITY_GLOBAL_OUT_OF_COMBAT", search = "VISIBILITY OUTOFCOMBAT"}
			}
		},
		{
			["key"] = "VISIBILITY_ZONES",
			["label"] = "LID_VISIBILITY_GROUP_ZONES",
			["specs"] = {
				{key = "rested", label = "LID_VISIBILITY_GLOBAL_RESTED", search = "VISIBILITY RESTED CITIES"},
				{key = "world", label = "LID_VISIBILITY_GLOBAL_WORLD", search = "VISIBILITY WORLD"},
				{key = "dungeon", label = "LID_VISIBILITY_GLOBAL_DUNGEON", search = "VISIBILITY DUNGEON"},
				{key = "raid", label = "LID_VISIBILITY_GLOBAL_RAID", search = "VISIBILITY RAID"},
				{key = "bg", label = "LID_VISIBILITY_GLOBAL_BG", search = "VISIBILITY BG BATTLEGROUND"},
				{key = "arena", label = "LID_VISIBILITY_GLOBAL_ARENA", search = "VISIBILITY ARENA"}
			}
		},
		{
			["key"] = "VISIBILITY_STATE",
			["label"] = "LID_VISIBILITY_GROUP_STATE",
			["specs"] = {
				{key = "solo", label = "LID_VISIBILITY_GLOBAL_SOLO", search = "VISIBILITY SOLO"},
				{key = "mounted", label = "LID_VISIBILITY_GLOBAL_MOUNTED", search = "VISIBILITY MOUNTED"},
				{key = "stealthed", label = "LID_VISIBILITY_GLOBAL_STEALTHED", search = "VISIBILITY STEALTHED"}
			}
		}
	}

	for _, group in ipairs(visibilityGroups) do
		optionsWindow:AddCategory({
			["label"] = group.label,
			["key"] = group.key,
			["search"] = group.key,
			["level"] = 2
		})

		for _, spec in ipairs(group.specs) do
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
	end

	optionsWindow:AddCategory({
		["label"] = "LID_GENERAL",
		["key"] = "GENERAL",
		["search"] = "GENERAL",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\Trade_Engineering",
		["navSection"] = "LID_NAV_ADDON"
	})

	optionsWindow:AddAddonGeneralSettings({
		["getDB"] = GetGlobalDB,
		["mmBtnName"] = "CooldownManagerUtils",
		["mmBtnKey"] = "MMBTN",
		["mmBtnAdded"] = "2026-09-30",
		["getMMBtn"] = function()
			return CooldownManagerUtils:GV(CooldownManagerUtils:GetOptions(), "MMBTN", CooldownManagerUtils:GetWoWBuild() ~= "RETAIL")
		end,
		["setMMBtn"] = function(value)
			CooldownManagerUtils:SV(CooldownManagerUtils:GetOptions(), "MMBTN", value)
			if value then
				CooldownManagerUtils:ShowMMBtn("CooldownManagerUtils")
			else
				CooldownManagerUtils:HideMMBtn("CooldownManagerUtils")
			end
		end,
		["compKey"] = "ADDONCOMPARTMENT",
		["designAdded"] = "2026-12-28",
		["compAdded"] = "2026-12-28",
		["whatsNew"] = CooldownManagerUtils.WhatsNew,
		["whatsNewAdded"] = "2026-12-28"
	})

	optionsWindow.minimapCheckbox = optionsWindow.mmBtnCheckbox

	if CooldownViewerSettings then
		optionsWindow.cdmMinimapCheckbox = optionsWindow:AddCheckbox({
			["label"] = "LID_MMBTNCDM",
			["search"] = "MMBTNCDM",
			["added"] = "2026-10-11",
			["value"] = self:GV(self:GetCDMMinimapDB(), "MMBTNCDM", true),
			["func"] = function(value) CooldownManagerUtils:SetCDMMinimapButtonShown(value) end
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
	EnsureDesignAndWhatsNew()
	local options = self:GetOptions()
	local globalDB = GetGlobalDB()
	self:CreateMinimapButton({
		["name"] = "CooldownManagerUtils",
		["icon"] = ICON,
		["dbtab"] = options,
		["addoncompEnabled"] = self:GV(globalDB, "ADDONCOMPARTMENT", true),
		["vTT"] = {{format("|T%d:16:16:0:0|t Cooldown Manager Utils", ICON), strtrim(GetVersionText())}, {self:Trans("LID_LEFTCLICK"), self:Trans("LID_OPENCOOLDOWNMANAGER")}, {self:Trans("LID_RIGHTCLICK"), self:Trans("LID_OPENSETTINGS")}, {self:Trans("LID_SHIFTRIGHTCLICK"), self:Trans("LID_HIDEMINIMAPBUTTON")}},
		["funcL"] = function() CooldownManagerUtils:ToggleCooldownManager() end,
		["funcR"] = function() CooldownManagerUtils:ToggleOptions() end,
		["funcSR"] = function()
			CooldownManagerUtils:SV(options, "MMBTN", false)
			CooldownManagerUtils:HideMMBtn("CooldownManagerUtils")
			if optionsWindow then optionsWindow:SyncMMBtn("CooldownManagerUtils", false) end
		end,
		["dbkey"] = "MMBTN"
	})

	self:InitCDMMinimapButton()
	self:InitOptions()
	if C_Timer and C_Timer.After then
		C_Timer.After(2, function()
			if not InCombatLockdown() and CooldownManagerUtils.WhatsNew then CooldownManagerUtils.WhatsNew:ShowIfNew() end
		end)
	elseif not InCombatLockdown() and CooldownManagerUtils.WhatsNew then
		CooldownManagerUtils.WhatsNew:ShowIfNew()
	end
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
