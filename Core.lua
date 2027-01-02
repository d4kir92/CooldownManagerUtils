local _, CooldownManagerUtils = ...
local hooksecurefunc, C_Timer, CreateFrame = CooldownManagerUtils.TraceEnv("core")
CooldownManagerUtils:SetAddonOutput()
CooldownManagerUtils:SetVersion()
local ICON_SIZE = 50
local BUFF_ICON_SIZE = 40
local DEFAULT_ICON_PADDING = 5
local ICON_PADDING_OFFSET = -4
local ICON_SCALE_MIN = 50
local ICON_SCALE_MAX = 400
local ICON_COUNTDOWN_FONT = "GameFontHighlightHugeOutline"
local GROUP_COUNT_FONT_SIZE = 10
local DEFAULT_REMINDER_X = 0
local DEFAULT_REMINDER_Y = -180
local REMINDER_CATEGORY_ORDER = {
	expiringBuff = 1,
	trackedBuff = 2,
	hidden = 3
}

local OBSOLETE_REMINDER_SPELLS = {
	[78] = true,
	[284] = true,
	[285] = true,
	[1608] = true,
	[11564] = true,
	[11565] = true,
	[11566] = true,
	[11567] = true,
	[25286] = true,
	[29707] = true,
	[30324] = true,
	[47449] = true,
	[47450] = true
}

local COOLDOWN_AURA_CATEGORIES = {"Essential", "Utility", "TrackedBuff", "TrackedBar", "HiddenActive", "HiddenPassive"}
CooldownManagerUtils.retailProcCategories = {"Essential", "Utility"}
local CLASS_AURA_FALLBACKS = {
	DRUID = {
		{
			spellID = 1126,
			groupBuff = true
		}
	},
	EVOKER = {
		{
			spellID = 364342,
			groupBuff = true
		}
	},
	MAGE = {
		{
			spellID = 1459,
			groupBuff = true
		}
	},
	PALADIN = {
		{
			spellID = 1044
		},
		{
			spellID = 1022
		},
		{
			spellID = 5599
		},
		{
			spellID = 10278
		}
	},
	PRIEST = {
		{
			spellID = 21562,
			groupBuff = true
		}
	},
	SHAMAN = {
		{
			spellID = 462854,
			groupBuff = true
		}
	},
	WARLOCK = {
		{
			spellID = 18788,
			auraSpellIDs = {18789, 18790, 18791, 18792}
		}
	},
	WARRIOR = {
		{
			spellID = 6673,
			groupBuff = true
		},
		{
			spellID = 97462,
			auraSpellID = 97463
		}
	}
}

CooldownManagerUtils.foreverBattleShoutSpecs = {
	[66] = true,
	[70] = true,
	[71] = true,
	[72] = true,
	[73] = true,
	[103] = true,
	[104] = true,
	[250] = true,
	[251] = true,
	[252] = true,
	[259] = true,
	[260] = true,
	[261] = true,
	[263] = true,
	[268] = true,
	[269] = true,
	[577] = true,
	[581] = true
}

CooldownManagerUtils.foreverBattleShoutFallbackClasses = {
	ROGUE = true,
	WARRIOR = true
}

local RACIAL_AURA_FALLBACKS = {
	{
		spellID = 20594
	},
	{
		spellID = 20600
	},
	{
		spellID = 20580
	},
	{
		spellID = 58984
	},
	{
		spellID = 20572
	},
	{
		spellID = 33697
	},
	{
		spellID = 33702
	},
	{
		spellID = 26297
	},
	{
		spellID = 20577
	},
	{
		spellID = 20589,
		foreverOnly = true
	},
	{
		spellID = 28880
	},
	{
		spellID = 59542
	},
	{
		spellID = 59543
	},
	{
		spellID = 59544
	},
	{
		spellID = 59545
	},
	{
		spellID = 59547
	},
	{
		spellID = 59548
	},
	{
		spellID = 68992
	},
	{
		spellID = 265221
	},
	{
		spellID = 274738
	},
	{
		spellID = 291944
	},
	{
		spellID = 1259799
	},
	{
		spellID = 1299026
	},
	{
		spellID = 1260270
	},
	{
		spellID = 1259812
	},
	{
		spellID = 1259813
	},
	{
		spellID = 1259817
	},
	{
		spellID = 1259821
	},
	{
		spellID = 1259823
	},
	{
		spellID = 1259416,
		auraSpellIDs = {1308663}
	},
	{
		spellID = 1259705,
		auraSpellIDs = {1270842}
	},
	{
		spellID = 1259686,
		auraSpellIDs = {1259688, 1270893}
	}
}

local WEAPON_ENCHANT_FAMILIES = {
	PALADIN = {
		{
			spells = {433568},
			enchants = {7143}
		},
		{
			spells = {433583},
			enchants = {7144}
		}
	},
	SHAMAN = {
		{
			spells = {8017, 8018, 8019, 10399, 16314, 16315, 16316, 25479, 25485},
			enchants = {29, 6, 1, 503, 1663, 683, 1664}
		},
		{
			spells = {8024, 8027, 8030, 16339, 16341, 16342, 25489, 58785, 58789, 58790},
			enchants = {5, 4, 3, 523, 1665, 1666, 2634, 3779, 3780, 3781}
		},
		{
			spells = {8033, 8038, 10456, 16355, 16356, 25500, 58794, 58795, 58796},
			enchants = {2, 12, 524, 1667, 1668, 2635, 3782, 3783, 3784}
		},
		{
			spells = {8232, 8235, 10486, 16362, 25505, 58801, 58803, 58804},
			enchants = {283, 284, 525, 1669, 2636, 3785, 3786, 3787}
		},
		{
			spells = {51730, 51988, 51991, 51992, 51993, 51994},
			enchants = {3345, 3346, 3347, 3348, 3349, 3350}
		},
		{
			spells = {318038}
		},
		{
			spells = {33757}
		},
		{
			spells = {382021}
		},
		{
			spells = {457481},
			shield = true
		},
		{
			spells = {462757},
			shield = true
		}
	},
	WARLOCK = {
		{
			spells = {758, 17945, 17947, 17949},
			enchants = {1803, 1823, 1824, 1825},
			iconItems = {13701, 13700, 13699, 1254},
			item = true,
			labelKey = "LID_WEAPON_FIRESTONE"
		},
		{
			spells = {1237152, 1237156, 1237159},
			enchants = {8059, 8060, 8061},
			iconItems = {13603, 13602, 5522},
			item = true,
			labelKey = "LID_WEAPON_SPELLSTONE"
		}
	},
	ROGUE = {
		{
			spells = {8679, 8686, 8688, 11338, 11339, 11340},
			enchants = {323, 324, 325, 623, 624, 625},
			iconItems = {8928, 8927, 8926, 6950, 6949, 6947},
			item = true
		},
		{
			spells = {2823, 2824, 11355, 11356, 25351},
			enchants = {7, 8, 626, 627, 2630},
			iconItems = {20844, 8985, 8984, 2893, 2892},
			item = true
		},
		{
			spells = {3408, 11202},
			enchants = {22, 603},
			iconItems = {3776, 3775},
			item = true
		},
		{
			spells = {5761, 8693, 11399},
			enchants = {35, 23, 643},
			iconItems = {9186, 6951, 5237},
			item = true
		},
		{
			spells = {13219, 13225, 13226, 13227},
			enchants = {703, 704, 705, 706},
			iconItems = {10922, 10921, 10920, 10918},
			item = true
		}
	},
	ITEM = {
		{
			spells = {2828, 2829, 2830, 9900, 16138, 22756, 28891, 29452, 29453},
			iconItems = {23529, 23528, 12404, 7964, 2871, 2863, 2862},
			item = true,
			weaponItem = true,
			labelKey = "LID_WEAPON_SHARPENING_STONE"
		},
		{
			spells = {3112, 3113, 3114, 9903, 16622, 34339, 34340},
			iconItems = {28421, 28420, 12643, 7965, 3241, 3240, 3239},
			item = true,
			weaponItem = true,
			labelKey = "LID_WEAPON_WEIGHTSTONE"
		},
		{
			spells = {25117, 25119, 25121, 25122, 28898, 28019},
			iconItems = {22522, 23123, 20749, 20750, 20746, 20744},
			item = true,
			weaponItem = true,
			labelKey = "LID_WEAPON_WIZARD_OIL"
		},
		{
			spells = {25118, 25120, 25123, 28013},
			iconItems = {22521, 20748, 20747, 20745},
			item = true,
			weaponItem = true,
			labelKey = "LID_WEAPON_MANA_OIL"
		}
	},
	merged = {}
}

local HIT_CHARGE_AURAS = {
	DRUID = {
		{
			spells = {16689, 16810, 16811, 16812, 16813, 17329, 27009, 53312},
			lockout = 1,
			schoolMask = 1
		}
	},
	SHAMAN = {
		{
			spells = {324, 325, 905, 945, 8134, 10431, 10432, 25469, 25472, 49280, 49281},
			lockout = 3.5,
			castCharges = 3
		},
		{
			spells = {52127, 52129, 52131, 52134, 52136, 52138, 24398, 33736, 57960, 408510},
			lockout = 3.5,
			castCharges = 3,
			healCrit = true
		}
	}
}

CooldownManagerUtils.foreverReactiveAbilityFamilies = {
	WARRIOR = {
		{
			spells = {7384, 7887, 11584, 11585},
			dodgeWindow = 5,
			dodgeStance = 1
		},
		{
			spells = {6572, 6574, 7379, 11600, 11601, 25288, 25269, 30357, 57823}
		},
		{
			spells = {402927}
		},
		{
			spells = {5308, 20658, 20660, 20661, 20662},
			execute = true
		}
	},
	ROGUE = {
		{
			spells = {14251}
		},
		{
			spells = {1329283, 1329549},
			readyOnly = true
		}
	},
	HUNTER = {
		{
			spells = {1495, 14269, 14270, 14271, 36916, 53339}
		},
		{
			spells = {19306, 20909, 20910, 27067, 48998, 48999}
		}
	},
	SHAMAN = {
		{
			spells = {17364},
			cooldownReset = true,
			talentSpell = 1223031
		},
		{
			spells = {408505},
			instantCastSpell = 403,
			stackAura = 408505,
			minStacks = 5,
			allowPassive = true,
			alwaysUsableGlow = true
		}
	},
	WARLOCK = {
		{
			spells = {17941},
			instantCastSpell = 686,
			stackAura = 17941,
			talentSpell = 18094,
			allowPassive = true,
			alwaysUsableGlow = true
		}
	},
	DRUID = {
		{
			spells = {16870},
			auraProc = true,
			talentSpell = 16864,
			allowPassive = true,
			alwaysUsableGlow = true
		}
	}
}

CooldownManagerUtils.cooldownResetState = {}
CooldownManagerUtils.targetDodgeState = {}
CooldownManagerUtils.reactivePresenceCache = {}
CooldownManagerUtils.foreverWarriorDebuffs = {6343, 1160}

local MINIMAP_TRACKING_SPELLS = {
	[2481] = true,
	[2383] = true,
	[2580] = true,
	[8387] = true,
	[8388] = true,
	[43308] = true,
	[1494] = true,
	[19878] = true,
	[19879] = true,
	[19880] = true,
	[19882] = true,
	[19883] = true,
	[19884] = true,
	[19885] = true,
	[229533] = true
}

local PALADIN_BLESSING_FAMILIES = {
	{
		spells = {19740, 19834, 19835, 19836, 19837, 19838, 25291, 27140, 48931, 48932}
	},
	{
		spells = {25782, 25916, 27141, 48933, 48934}
	},
	{
		spells = {19742, 19850, 19852, 19853, 19854, 25290, 27142, 48935, 48936}
	},
	{
		spells = {25894, 25918, 27143, 48937, 48938}
	},
	{
		spells = {20217}
	},
	{
		spells = {25898}
	},
	{
		spells = {20911, 20912, 20913, 20914, 27168}
	},
	{
		spells = {25899}
	},
	{
		spells = {1038}
	},
	{
		spells = {25895}
	},
	{
		spells = {19977, 19978, 19979, 27144, 32770}
	},
	{
		spells = {25890}
	}
}

local PALADIN_OTHER_BLESSING_AURA_SPELLS = {1022, 1044, 5599, 6940, 10278, 20729, 27147, 27148, 48949, 48950}
local PALADIN_SEAL_FAMILIES = {
	{
		spells = {21084, 20154, 20287, 20288, 20289, 20290, 20291, 20292, 20293, 27155}
	},
	{
		spells = {21082, 20162, 20305, 20306, 20307, 20308, 27158}
	},
	{
		spells = {20164, 31895}
	},
	{
		spells = {20165, 20347, 20348, 20349, 27160}
	},
	{
		spells = {20166, 20356, 20357, 27166}
	},
	{
		spells = {20375, 20915, 20918, 20919, 20920, 27170}
	},
	{
		spells = {31801}
	},
	{
		spells = {53736, 348704}
	},
	{
		spells = {31892}
	},
	{
		spells = {53720, 348700}
	},
	{
		spells = {1311649, 1311656, 20163, 20419, 20421, 20422, 20423}
	}
}

CooldownManagerUtils.PALADIN_AURA_FAMILIES = {
	{
		spells = {465, 10290, 643, 10291, 1032, 10292, 10293, 27149, 48941, 48942}
	},
	{
		spells = {7294, 10298, 10299, 10300, 10301, 27150, 54043}
	},
	{
		spells = {19746}
	},
	{
		spells = {19876, 19895, 19896, 27151, 48943}
	},
	{
		spells = {19888, 19897, 19898, 27152, 48945}
	},
	{
		spells = {19891, 19899, 19900, 27153, 48947}
	},
	{
		spells = {20218}
	},
	{
		spells = {32223}
	}
}

function CooldownManagerUtils.IsPaladinAuraSpell(spellID)
	if type(spellID) ~= "number" then return false end
	local lookup = CooldownManagerUtils.paladinAuraSpellLookup
	if not lookup then
		lookup = {}
		for _, family in ipairs(CooldownManagerUtils.PALADIN_AURA_FAMILIES) do
			for _, familySpellID in ipairs(family.spells) do
				lookup[familySpellID] = true
			end
		end

		CooldownManagerUtils.paladinAuraSpellLookup = lookup
	end
	return lookup[spellID] == true
end

local HUNTER_ASPECT_FAMILIES = {
	{
		spells = {13165, 14318, 14319, 14320, 14321, 14322, 25296, 27044}
	},
	{
		spells = {13163}
	},
	{
		spells = {5118}
	},
	{
		spells = {13159}
	},
	{
		spells = {13161, 1299445, 1299446, 1299447}
	},
	{
		spells = {20043, 20190, 27045, 49071}
	},
	{
		spells = {34074, 415423}
	},
	{
		spells = {61846, 61847}
	},
	{
		spells = {469145}
	}
}

local TIMING = {
	WEAPON_ENCHANT_LEARN_WINDOW = 0.5,
	WEAPON_ENCHANT_LATE_CAST_WINDOW = 0.2,
	WEAPON_ENCHANT_REFRESH_MS = 5000,
	AURA_EXPIRY_GRACE = 0.1,
	GROUP_BUFF_UPDATE_DELAY = 0.5,
	GROUP_BUFF_REFRESH_INTERVAL = 2
}

local WEAPON_ENCHANT_INVENTORY_SLOTS = {INVSLOT_MAINHAND or 16, INVSLOT_OFFHAND or 17, INVSLOT_RANGED or 18}
local WEAPON_ENCHANT_SLOT_NAMES = {"MainHand", "OffHand", "Ranged"}
local WEAPON_ENCHANT_SLOT_BY_INVENTORY = {
	[INVSLOT_MAINHAND or 16] = "MainHand",
	[INVSLOT_OFFHAND or 17] = "OffHand",
	[INVSLOT_RANGED or 18] = "Ranged"
}

local WEAPON_ENCHANT_REQUIRED_SLOTS = {
	MainHand = INVSLOT_MAINHAND or 16,
	OffHand = INVSLOT_OFFHAND or 17
}

local eventFrame = CreateFrame("Frame")
CooldownManagerUtils.reminderFrames = {}
CooldownManagerUtils.auraInstanceSpells = {}
local reminderOptionsFrame
local editModeActive = false
local updatePending = false
local presenceCache = {}
local groupBuffCache = {}
local groupUpdatePending = false
local auraExpirationCache = {}
local auraChargeCache = {}
local hitChargeAuraBySpell
local availableBuffsByName = {}
local weaponEnchantState = {}
local recentWeaponEnchantChanges = {}
local recentPlayerCasts = {}
local weaponEnchantFallbackNames
local weaponEnchantFamilyBySpell
local paladinBlessingSpellLookup
local paladinBlessingAuraSpells
local paladinSealSpellLookup
local paladinSealAuraSpells
local paladinSealPresent
local paladinSealExpiration
local paladinSealDuration
local hunterAspectSpellLookup
local hunterAspectAuraSpells
local hunterAspectPresent
local hunterAspectExpiration
local hunterAspectDuration
local activeLayoutKey
local activeLayoutData
local snapTargets = {}
local snapTargetLookup = {}
local snapPreviewFrame
local snapScanFrame
local snapScanCursor
local SNAP = {
	DISTANCE = 8,
	CORNER_DISTANCE_SQ = 8 * 8 * 2,
	SELECTION_PADDING = 2,
	LINE_WIDTH = 1.5
}
local snapExclusions = {}
local snapSidesCache = setmetatable({}, {
	__mode = "k"
})

local topLevelParent = {}
SNAP.CORNER_POINTS = {"TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT"}
SNAP.DIAGONAL_CORNERS = {
	TOPLEFT = "BOTTOMRIGHT",
	TOPRIGHT = "BOTTOMLEFT",
	BOTTOMLEFT = "TOPRIGHT",
	BOTTOMRIGHT = "TOPLEFT"
}

local reminderSettingDefaults = {
	fixedIconPositions = 1,
	orientation = 0,
	iconDirection = 1,
	iconSize = 100,
	iconPadding = DEFAULT_ICON_PADDING,
	opacity = 100,
	visibleSetting = 0,
	showTimer = 1,
	showTooltips = 1,
	showGlow = 1,
	checkGroupBuffs = 1,
	combineWeaponItems = 0,
	cooldownDisplayTime = 5
}

local function IsSupportedClient()
	return CooldownManagerUtils:GetWoWBuildNr() >= 120000 or CooldownManagerUtils:IsForever()
end

local function IsSecret(value)
	return CooldownManagerUtils:IsSecret(value)
end

local function GetReminderSpellInfo(spellID)
	if C_Spell and C_Spell.GetSpellInfo then return C_Spell.GetSpellInfo(spellID) end
	local name, _, iconID = _G.GetSpellInfo(spellID)
	if name then
		return {
			name = name,
			iconID = iconID
		}
	end
end

local function GetSpecKey()
	if GetSpecialization and GetSpecializationInfo then
		local specializationIndex = GetSpecialization()
		if specializationIndex then
			local specializationID = GetSpecializationInfo(specializationIndex)
			if specializationID then return tostring(specializationID) end
		end
	end

	local _, class = UnitClass("player")
	return class or "DEFAULT"
end

local function AddCandidate(candidates, seen, spellID)
	if type(spellID) ~= "number" or seen[spellID] then return end
	seen[spellID] = true
	table.insert(candidates, spellID)
end

local function GetSpellPredicate(predicate, spellID)
	if type(predicate) ~= "function" then return false end
	local ok, result = pcall(predicate, spellID)
	if not ok or IsSecret(result) then return false end
	return result == true
end

CooldownManagerUtils.spellNameCache = {}
local function GetSpellNameSafe(spellID)
	if type(spellID) ~= "number" then return end
	local cached = CooldownManagerUtils.spellNameCache[spellID]
	if cached then return cached end
	local spellInfo = GetReminderSpellInfo(spellID)
	local name = spellInfo and spellInfo.name
	if IsSecret(name) or type(name) ~= "string" then return end
	CooldownManagerUtils.spellNameCache[spellID] = name
	return name
end
CooldownManagerUtils.GetSpellNameSafe = GetSpellNameSafe

function CooldownManagerUtils.AddReactiveProcTooltip(tooltip, spellID)
	if not tooltip or type(spellID) ~= "number" then return end
	local family = CooldownManagerUtils.GetForeverReactiveAbilityFamily(spellID)
	if not family then return end
	local talentName = family.talentSpell and GetSpellNameSafe(family.talentSpell) or nil
	if family.cooldownReset then
		if talentName then
			tooltip:AddLine(format(CooldownManagerUtils:Trans("LID_PROCREMINDER_COOLDOWN_RESET_TALENT"), talentName), 0.25, 0.85, 0.75, true)
		else
			tooltip:AddLine(CooldownManagerUtils:Trans("LID_PROCREMINDER_COOLDOWN_RESET"), 0.25, 0.85, 0.75, true)
		end
	elseif talentName then
		tooltip:AddLine(format(CooldownManagerUtils:Trans("LID_PROCREMINDER_TALENT"), talentName), 0.25, 0.85, 0.75, true)
	end
end

function CooldownManagerUtils:HasRetailProcAbilities()
	if self:IsForever() then return false end
	if not C_SpellActivationOverlay or type(C_SpellActivationOverlay.IsSpellOverlayed) ~= "function" then return false end
	return C_CooldownViewer ~= nil and type(C_CooldownViewer.GetCooldownViewerCategorySet) == "function" and type(C_CooldownViewer.GetCooldownViewerCooldownInfo) == "function" and Enum ~= nil and Enum.CooldownViewerCategory ~= nil
end

function CooldownManagerUtils.GetPlayerClass()
	if CooldownManagerUtils.playerClass == nil then
		local _, class = UnitClass("player")
		if class then CooldownManagerUtils.playerClass = class end
	end
	return CooldownManagerUtils.playerClass
end

function CooldownManagerUtils:HasClassReactiveAbilities()
	if self.hasClassReactiveAbilities ~= nil then return self.hasClassReactiveAbilities end
	local result = false
	if self:HasRetailProcAbilities() then
		result = true
	elseif self:IsForever() then
		local class = self.GetPlayerClass()
		if not class then return false end
		result = self.foreverReactiveAbilityFamilies[class] ~= nil
	end
	self.hasClassReactiveAbilities = result
	return result
end

function CooldownManagerUtils:HasReactiveAbilities()
	if self.hasReactiveAbilities ~= nil then return self.hasReactiveAbilities end
	local result = self:HasClassReactiveAbilities() or self:IsForever()
	self.hasReactiveAbilities = result
	return result
end

function CooldownManagerUtils.GetForeverReactiveAbilityFamily(spellID)
	if not CooldownManagerUtils:IsForever() or type(spellID) ~= "number" then return end
	local _, class = UnitClass("player")
	for _, family in ipairs(CooldownManagerUtils.foreverReactiveAbilityFamilies[class] or {}) do
		for _, familySpellID in ipairs(family.spells) do
			if familySpellID == spellID then return family end
		end
	end
end

local function IsPaladinBlessingSpell(spellID)
	if type(spellID) ~= "number" then return false end
	if not paladinBlessingSpellLookup then
		paladinBlessingSpellLookup = {}
		for _, family in ipairs(PALADIN_BLESSING_FAMILIES) do
			for _, familySpellID in ipairs(family.spells) do
				paladinBlessingSpellLookup[familySpellID] = true
			end
		end
	end
	return paladinBlessingSpellLookup[spellID] == true
end

local function GetPaladinBlessingAuraSpells()
	if paladinBlessingAuraSpells then return paladinBlessingAuraSpells end
	local spells = {}
	local seen = {}
	for _, family in ipairs(PALADIN_BLESSING_FAMILIES) do
		for _, spellID in ipairs(family.spells) do
			AddCandidate(spells, seen, spellID)
		end
	end

	for _, spellID in ipairs(PALADIN_OTHER_BLESSING_AURA_SPELLS) do
		AddCandidate(spells, seen, spellID)
	end

	paladinBlessingAuraSpells = spells
	return spells
end

local function IsPaladinSealSpell(spellID)
	if type(spellID) ~= "number" then return false end
	if not paladinSealSpellLookup then
		paladinSealSpellLookup = {}
		for _, family in ipairs(PALADIN_SEAL_FAMILIES) do
			for _, familySpellID in ipairs(family.spells) do
				paladinSealSpellLookup[familySpellID] = true
			end
		end
	end
	return paladinSealSpellLookup[spellID] == true
end

local function GetPaladinSealAuraSpells()
	if paladinSealAuraSpells then return paladinSealAuraSpells end
	local spells = {}
	local seen = {}
	for _, family in ipairs(PALADIN_SEAL_FAMILIES) do
		for _, spellID in ipairs(family.spells) do
			AddCandidate(spells, seen, spellID)
		end
	end

	paladinSealAuraSpells = spells
	return spells
end

local function IsHunterAspectSpell(spellID)
	if type(spellID) ~= "number" then return false end
	if not hunterAspectSpellLookup then
		hunterAspectSpellLookup = {}
		for _, family in ipairs(HUNTER_ASPECT_FAMILIES) do
			for _, familySpellID in ipairs(family.spells) do
				hunterAspectSpellLookup[familySpellID] = true
			end
		end
	end
	return hunterAspectSpellLookup[spellID] == true
end

local function GetHunterAspectAuraSpells()
	if hunterAspectAuraSpells then return hunterAspectAuraSpells end
	local spells = {}
	local seen = {}
	for _, family in ipairs(HUNTER_ASPECT_FAMILIES) do
		for _, spellID in ipairs(family.spells) do
			AddCandidate(spells, seen, spellID)
		end
	end

	hunterAspectAuraSpells = spells
	return spells
end

local function GetLearnedAuras()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	local learned = CooldownManagerUtilsDB.learnedAuras
	if type(learned) ~= "table" then
		learned = {}
		CooldownManagerUtilsDB.learnedAuras = learned
	end

	learned.spells = learned.spells or {}
	learned.names = learned.names or {}
	learned.durations = learned.durations or {}
	learned.charges = learned.charges or {}
	return learned
end

local function LearnPlayerAura(aura)
	if IsSecret(aura) or type(aura) ~= "table" then return false end
	local spellID, name, sourceUnit, isHelpful = aura.spellId, aura.name, aura.sourceUnit, aura.isHelpful
	if IsSecret(spellID) or IsSecret(name) or IsSecret(sourceUnit) or IsSecret(isHelpful) then return false end
	if isHelpful == false or sourceUnit ~= "player" or type(spellID) ~= "number" or type(name) ~= "string" then return false end
	local learned = GetLearnedAuras()
	if learned.spells[spellID] and learned.names[name] then return false end
	learned.spells[spellID] = true
	learned.names[name] = learned.names[name] or spellID
	return true
end

local function LearnCurrentPlayerAuras()
	if not C_UnitAuras or type(C_UnitAuras.GetAuraDataByIndex) ~= "function" then return false end
	local changed = false
	for index = 1, 255 do
		local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", index, "HELPFUL")
		if not ok or (not IsSecret(aura) and aura == nil) then break end
		if LearnPlayerAura(aura) then changed = true end
	end
	return changed
end

local function IsLearnedBuffSpell(spellID)
	if type(spellID) ~= "number" then return false end
	local learned = GetLearnedAuras()
	if learned.spells[spellID] then return true end
	local name = GetSpellNameSafe(spellID)
	return name ~= nil and learned.names[name] ~= nil
end

local function GetLearnedWeaponEnchants()
	local learned = GetLearnedAuras()
	learned.weaponSpells = learned.weaponSpells or {}
	learned.weaponNames = learned.weaponNames or {}
	return learned
end

local function GetWeaponEnchantFamilies()
	local _, class = UnitClass("player")
	class = class or "NONE"
	local families = WEAPON_ENCHANT_FAMILIES.merged[class]
	if families then return families end
	families = {}
	for _, family in ipairs(WEAPON_ENCHANT_FAMILIES[class] or {}) do
		table.insert(families, family)
	end

	for _, family in ipairs(WEAPON_ENCHANT_FAMILIES.ITEM) do
		table.insert(families, family)
	end

	WEAPON_ENCHANT_FAMILIES.merged[class] = families
	return families
end

local function GetWeaponEnchantFamily(spellID)
	if type(spellID) ~= "number" then return end
	if not weaponEnchantFamilyBySpell then
		weaponEnchantFamilyBySpell = {}
		for _, family in ipairs(GetWeaponEnchantFamilies()) do
			for _, familySpellID in ipairs(family.spells) do
				weaponEnchantFamilyBySpell[familySpellID] = family
			end
		end
	end
	return weaponEnchantFamilyBySpell[spellID]
end

function CooldownManagerUtils.GetWeaponEnchantIcon(spellID, fallbackIconID)
	local family = GetWeaponEnchantFamily(spellID)
	if not family or not family.iconItems then return fallbackIconID end
	if family.iconID == nil then
		family.iconID = false
		local getItemInfoInstant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
		for _, itemID in ipairs(getItemInfoInstant and family.iconItems or {}) do
			local ok, _, _, _, _, icon = pcall(getItemInfoInstant, itemID)
			if ok and not IsSecret(icon) and icon then
				family.iconID = icon
				break
			end
		end
	end
	return family.iconID or fallbackIconID
end

local function GetWeaponEnchantFallbackIDs()
	local spellIDs = {}
	for _, family in ipairs(GetWeaponEnchantFamilies()) do
		for _, spellID in ipairs(family.spells) do
			table.insert(spellIDs, spellID)
		end
	end
	return spellIDs
end

local function GetWeaponEnchantFallbackNames()
	if weaponEnchantFallbackNames then return weaponEnchantFallbackNames end
	local names = {}
	for _, family in ipairs(GetWeaponEnchantFamilies()) do
		local name = GetSpellNameSafe(family.spells[1])
		if name and not names[name] then names[name] = family end
	end

	weaponEnchantFallbackNames = names
	return names
end

local function GetWeaponEnchantCatalogFamily(spellID, spellName)
	local family = GetWeaponEnchantFamily(spellID)
	if family then return family end
	spellName = spellName or GetSpellNameSafe(spellID)
	if spellName then return GetWeaponEnchantFallbackNames()[spellName] end
end

local function IsWeaponEnchantSpell(spellID)
	return GetWeaponEnchantCatalogFamily(spellID) ~= nil
end

local function IsForeignWeaponEnchant(family, enchantID)
	for _, otherFamily in ipairs(GetWeaponEnchantFamilies()) do
		if otherFamily ~= family then
			for _, otherEnchantID in ipairs(otherFamily.enchants or {}) do
				if otherEnchantID == enchantID then return true end
			end
		end
	end
	return false
end

local function AddTemporaryWeaponEnchant(enchants, slot, enchantID, remaining, source)
	if IsSecret(enchantID) then
		enchants.hasSecret = true
		return
	end

	if type(enchantID) ~= "number" then return end
	local key = slot .. ":" .. enchantID
	if enchants.slots[key] then return end
	enchants.slots[key] = true
	table.insert(enchants, {
		slot = slot,
		key = key,
		enchantID = enchantID,
		source = source,
		remaining = not IsSecret(remaining) and type(remaining) == "number" and remaining or nil
	})
end

local function GetTemporaryWeaponEnchants()
	local enchants = {
		slots = {}
	}

	if C_Item and type(C_Item.GetWeaponEnchantInfo) == "function" and Enum and Enum.WeaponSlot then
		local enchantTypes = Enum.ItemEnchantType or {}
		local permanentType = enchantTypes.Permanent or 1
		for _, slotName in ipairs(WEAPON_ENCHANT_SLOT_NAMES) do
			local slot = Enum.WeaponSlot[slotName]
			if slot ~= nil then
				local ok, list = pcall(C_Item.GetWeaponEnchantInfo, slot)
				if ok and IsSecret(list) then
					enchants.hasSecret = true
				elseif ok and type(list) == "table" then
					for _, info in pairs(list) do
						if type(info) == "table" and info.hasEnchant == true and info.enchantType ~= permanentType then
							local source = enchantTypes.Imbue ~= nil and (info.enchantType == enchantTypes.Temporary and "item" or "imbue") or nil
							AddTemporaryWeaponEnchant(enchants, slotName, info.enchantID, info.timeLeft, source)
						end
					end
				end
			end
		end
	end

	if C_PaperDollInfo and type(C_PaperDollInfo.GetTemporaryEnchantmentInfo) == "function" then
		for _, slot in ipairs(WEAPON_ENCHANT_INVENTORY_SLOTS) do
			local ok, info = pcall(C_PaperDollInfo.GetTemporaryEnchantmentInfo, slot)
			if ok and IsSecret(info) then
				enchants.hasSecret = true
			elseif ok and type(info) == "table" then
				AddTemporaryWeaponEnchant(enchants, WEAPON_ENCHANT_SLOT_BY_INVENTORY[slot], info.enchantID, info.remainingTimeMs)
			end
		end
	end

	if #enchants == 0 and type(GetWeaponEnchantInfo) == "function" then
		local ok, hasMainHand, mainHandRemaining, _, mainHandID, hasOffHand, offHandRemaining, _, offHandID = pcall(GetWeaponEnchantInfo)
		if ok and (IsSecret(hasMainHand) or IsSecret(hasOffHand)) then
			enchants.hasSecret = true
		else
			if ok and hasMainHand then AddTemporaryWeaponEnchant(enchants, "MainHand", mainHandID, mainHandRemaining) end
			if ok and hasOffHand then AddTemporaryWeaponEnchant(enchants, "OffHand", offHandID, offHandRemaining) end
		end
	end
	return enchants
end

local function RecordWeaponEnchantChanges(silent)
	local now = GetTime()
	local current = GetTemporaryWeaponEnchants()
	if silent then wipe(recentWeaponEnchantChanges) end
	local seenKeys = {}
	for _, enchant in ipairs(current) do
		seenKeys[enchant.key] = true
		local previous = weaponEnchantState[enchant.key]
		local changed = not previous
		if not changed and enchant.remaining and previous.remaining then
			local expected = previous.remaining - (now - previous.time) * 1000
			changed = enchant.remaining - expected > TIMING.WEAPON_ENCHANT_REFRESH_MS
		end

		if changed and not silent then
			table.insert(recentWeaponEnchantChanges, {
				enchantID = enchant.enchantID,
				time = now
			})
		end

		weaponEnchantState[enchant.key] = {
			enchantID = enchant.enchantID,
			remaining = enchant.remaining,
			time = now
		}
	end

	if current.hasSecret then return end
	for key in pairs(weaponEnchantState) do
		if not seenKeys[key] then weaponEnchantState[key] = nil end
	end
end

local function PruneRecentEvents(list, now)
	for index = #list, 1, -1 do
		if now - list[index].time > TIMING.WEAPON_ENCHANT_LEARN_WINDOW * 2 then table.remove(list, index) end
	end
end

local function PruneLearnedEnchantIDs(list, key, family)
	local enchantIDs = list[key]
	if type(enchantIDs) ~= "table" or not family then
		list[key] = nil
		return
	end

	for enchantID in pairs(enchantIDs) do
		if IsForeignWeaponEnchant(family, enchantID) then enchantIDs[enchantID] = nil end
	end

	if not next(enchantIDs) then list[key] = nil end
end

local function PruneLearnedWeaponEnchants()
	local learned = GetLearnedWeaponEnchants()
	for spellID in pairs(learned.weaponSpells) do
		PruneLearnedEnchantIDs(learned.weaponSpells, spellID, GetWeaponEnchantCatalogFamily(spellID))
	end

	for spellName in pairs(learned.weaponNames) do
		PruneLearnedEnchantIDs(learned.weaponNames, spellName, GetWeaponEnchantFallbackNames()[spellName])
	end
end

local function LearnWeaponEnchant(spellID, spellName, enchantID)
	local family = GetWeaponEnchantCatalogFamily(spellID, spellName)
	if not family or IsForeignWeaponEnchant(family, enchantID) then return false end
	local learned = GetLearnedWeaponEnchants()
	local changed = false
	learned.weaponSpells[spellID] = learned.weaponSpells[spellID] or {}
	if not learned.weaponSpells[spellID][enchantID] then
		learned.weaponSpells[spellID][enchantID] = true
		changed = true
	end

	if spellName then
		learned.weaponNames[spellName] = learned.weaponNames[spellName] or {}
		if not learned.weaponNames[spellName][enchantID] then
			learned.weaponNames[spellName][enchantID] = true
			changed = true
		end
	end
	return changed
end

local function MatchWeaponEnchantLearning()
	local now = GetTime()
	PruneRecentEvents(recentPlayerCasts, now)
	PruneRecentEvents(recentWeaponEnchantChanges, now)
	local learnedNew = false
	for changeIndex = #recentWeaponEnchantChanges, 1, -1 do
		local change = recentWeaponEnchantChanges[changeIndex]
		local bestCast, bestDelta
		for _, cast in ipairs(recentPlayerCasts) do
			local delta = change.time - cast.time
			if delta >= -TIMING.WEAPON_ENCHANT_LATE_CAST_WINDOW and delta <= TIMING.WEAPON_ENCHANT_LEARN_WINDOW and (not bestDelta or math.abs(delta) < bestDelta) then bestCast, bestDelta = cast, math.abs(delta) end
		end

		if bestCast then
			if LearnWeaponEnchant(bestCast.spellID, bestCast.name, change.enchantID) then learnedNew = true end
			table.remove(recentWeaponEnchantChanges, changeIndex)
		end
	end
	return learnedNew
end

local function GetKnownWeaponEnchantIDs()
	local knownEnchantIDs = {}
	for _, family in ipairs(GetWeaponEnchantFamilies()) do
		for _, enchantID in ipairs(family.enchants or {}) do
			knownEnchantIDs[enchantID] = true
		end
	end

	for _, enchantIDs in pairs(GetLearnedWeaponEnchants().weaponSpells) do
		for enchantID in pairs(enchantIDs) do
			knownEnchantIDs[enchantID] = true
		end
	end
	return knownEnchantIDs
end

local function GetEntryWeaponEnchantIDs(entry)
	local learned = GetLearnedWeaponEnchants()
	local enchantIDs = {}
	local function AddSpell(spellID)
		local family = GetWeaponEnchantFamily(spellID)
		for _, enchantID in ipairs(family and family.enchants or {}) do
			enchantIDs[enchantID] = true
		end

		for enchantID in pairs(learned.weaponSpells[spellID] or {}) do
			enchantIDs[enchantID] = true
		end
	end

	AddSpell(entry.spellID)
	for _, candidateSpellID in ipairs(entry.candidates) do
		AddSpell(candidateSpellID)
	end

	for enchantID in pairs(learned.weaponNames[entry.name] or {}) do
		enchantIDs[enchantID] = true
	end
	return enchantIDs
end

local function GetWeaponEnchantEntryKind(entry)
	local family = GetWeaponEnchantFamily(entry.spellID)
	for _, candidateSpellID in ipairs(entry.candidates) do
		family = family or GetWeaponEnchantFamily(candidateSpellID)
	end

	if family and family.shield then return "shield" end
	if family and family.weaponItem then return "item" end
	return "weapon"
end

local function GetEquippedWeaponEnchantSlotKind(inventorySlot)
	local itemID = GetInventoryItemID("player", inventorySlot)
	if type(itemID) ~= "number" then return end
	local getItemInfoInstant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
	if not getItemInfoInstant then return inventorySlot == WEAPON_ENCHANT_REQUIRED_SLOTS.MainHand and "weapon" or nil end
	local _, _, _, equipLoc, _, classID = getItemInfoInstant(itemID)
	if equipLoc == "INVTYPE_SHIELD" then return "shield" end
	if classID == (Enum and Enum.ItemClass and Enum.ItemClass.Weapon or 2) then return "weapon" end
end

local function AddAuraMappingSpell(mapping, spellID)
	if type(spellID) ~= "number" then return end
	AddCandidate(mapping.candidates, mapping.seen, spellID)
end

local function AddCooldownAuraMapping(knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources, info)
	if type(info) ~= "table" or info.hasAura ~= true or info.selfAura ~= true then return end
	local mapping = {
		candidates = {},
		seen = {}
	}

	AddAuraMappingSpell(mapping, info.overrideSpellID)
	AddAuraMappingSpell(mapping, info.overrideTooltipSpellID)
	AddAuraMappingSpell(mapping, info.spellID)
	if type(info.linkedSpellIDs) == "table" then
		for _, linkedSpellID in ipairs(info.linkedSpellIDs) do
			AddAuraMappingSpell(mapping, linkedSpellID)
		end
	end

	local sourceSpellID = info.overrideSpellID or info.spellID
	if type(sourceSpellID) == "number" then
		knownAuraSources[sourceSpellID] = info.spellID or sourceSpellID
		unlearnedAuraSources[sourceSpellID] = true
		if not IsSecret(info.isKnown) and type(info.isKnown) == "boolean" then learnedAuraSources[sourceSpellID] = info.isKnown end
	end

	for _, mappedSpellID in ipairs(mapping.candidates) do
		knownAuraSpells[mappedSpellID] = knownAuraSpells[mappedSpellID] or {
			candidates = {},
			seen = {}
		}

		local target = knownAuraSpells[mappedSpellID]
		for _, candidateSpellID in ipairs(mapping.candidates) do
			AddCandidate(target.candidates, target.seen, candidateSpellID)
		end
	end
end

local function AddCooldownCategoryMappings(cooldownViewer, category, knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources, seenCooldownIDs)
	local categoryOK, cooldownIDs = pcall(cooldownViewer.GetCooldownViewerCategorySet, category, true)
	if not categoryOK or type(cooldownIDs) ~= "table" then return end
	for _, cooldownID in ipairs(cooldownIDs) do
		if not seenCooldownIDs[cooldownID] then
			seenCooldownIDs[cooldownID] = true
			local infoOK, info = pcall(cooldownViewer.GetCooldownViewerCooldownInfo, cooldownID)
			if infoOK then AddCooldownAuraMapping(knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources, info) end
		end
	end
end

local function AddGroupBuffMappings(cooldownViewer, knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	if type(cooldownViewer.GetGroupBuffItems) ~= "function" then return end
	local itemsOK, items = pcall(cooldownViewer.GetGroupBuffItems)
	if not itemsOK or type(items) ~= "table" then return end
	for _, item in ipairs(items) do
		local spellID = type(item) == "table" and item.spellID
		if type(spellID) == "number" then
			knownAuraSources[spellID] = spellID
			unlearnedAuraSources[spellID] = true
			knownAuraSpells[spellID] = knownAuraSpells[spellID] or {
				candidates = {},
				seen = {}
			}

			local mapping = knownAuraSpells[spellID]
			mapping.groupBuff = true
			AddCandidate(mapping.candidates, mapping.seen, spellID)
		end
	end
end

local function AddClassAuraFallbackMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local _, class = UnitClass("player")
	local definitions = CLASS_AURA_FALLBACKS[class]
	if not definitions then return end
	for _, definition in ipairs(definitions) do
		local spellID = definition.spellID
		local mapping = {
			candidates = {},
			seen = {},
			groupBuff = definition.groupBuff
		}

		AddCandidate(mapping.candidates, mapping.seen, spellID)
		AddCandidate(mapping.candidates, mapping.seen, definition.auraSpellID)
		for _, auraSpellID in ipairs(definition.auraSpellIDs or {}) do
			AddCandidate(mapping.candidates, mapping.seen, auraSpellID)
		end

		knownAuraSpells[spellID] = mapping
		knownAuraSources[spellID] = spellID
		unlearnedAuraSources[spellID] = true
	end
end

local function AddRacialAuraFallbackMappings(knownAuraSpells, knownAuraSources)
	for _, definition in ipairs(RACIAL_AURA_FALLBACKS) do
		if not definition.foreverOnly or CooldownManagerUtils:IsForever() then
			local spellID = definition.spellID
			local mapping = {
				candidates = {},
				seen = {}
			}

			AddCandidate(mapping.candidates, mapping.seen, spellID)
			for _, auraSpellID in ipairs(definition.auraSpellIDs or {}) do
				AddCandidate(mapping.candidates, mapping.seen, auraSpellID)
			end

			knownAuraSpells[spellID] = mapping
			knownAuraSources[spellID] = spellID
		end
	end
end

local function AddPaladinBlessingMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local _, class = UnitClass("player")
	if class ~= "PALADIN" then return end
	for _, family in ipairs(PALADIN_BLESSING_FAMILIES) do
		local mapping = {
			candidates = {},
			seen = {},
			groupBuff = true,
			paladinBlessing = true,
			allVersions = #family.spells > 1
		}

		for _, spellID in ipairs(family.spells) do
			AddCandidate(mapping.candidates, mapping.seen, spellID)
			knownAuraSpells[spellID] = mapping
			knownAuraSources[spellID] = family.spells[1]
			unlearnedAuraSources[spellID] = true
		end
	end
end

local function AddPaladinSealMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local _, class = UnitClass("player")
	if class ~= "PALADIN" then return end
	for _, family in ipairs(PALADIN_SEAL_FAMILIES) do
		local mapping = {
			candidates = {},
			seen = {},
			paladinSeal = true,
			allVersions = #family.spells > 1
		}

		for _, spellID in ipairs(family.spells) do
			AddCandidate(mapping.candidates, mapping.seen, spellID)
			knownAuraSpells[spellID] = mapping
			knownAuraSources[spellID] = family.spells[1]
			unlearnedAuraSources[spellID] = true
		end
	end

	for _, family in ipairs(CooldownManagerUtils.PALADIN_AURA_FAMILIES) do
		local mapping = {
			candidates = {},
			seen = {},
			paladinAura = true,
			allVersions = #family.spells > 1
		}

		for _, spellID in ipairs(family.spells) do
			AddCandidate(mapping.candidates, mapping.seen, spellID)
			knownAuraSpells[spellID] = mapping
			knownAuraSources[spellID] = family.spells[1]
			unlearnedAuraSources[spellID] = true
		end
	end
end

local function AddHunterAspectMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local _, class = UnitClass("player")
	if class ~= "HUNTER" then return end
	for _, family in ipairs(HUNTER_ASPECT_FAMILIES) do
		local mapping = {
			candidates = {},
			seen = {},
			hunterAspect = true,
			allVersions = #family.spells > 1
		}

		for _, spellID in ipairs(family.spells) do
			AddCandidate(mapping.candidates, mapping.seen, spellID)
			knownAuraSpells[spellID] = mapping
			knownAuraSources[spellID] = family.spells[1]
			unlearnedAuraSources[spellID] = true
		end
	end
end

function CooldownManagerUtils.AddForeverReactiveAbilityMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	if not CooldownManagerUtils:IsForever() then return end
	local _, class = UnitClass("player")
	for _, family in ipairs(CooldownManagerUtils.foreverReactiveAbilityFamilies[class] or {}) do
		local mapping = {
			candidates = {},
			seen = {},
			reactiveAbility = true,
			allowPassive = family.allowPassive == true
		}

		for _, spellID in ipairs(family.spells) do
			AddCandidate(mapping.candidates, mapping.seen, spellID)
			knownAuraSpells[spellID] = mapping
			knownAuraSources[spellID] = family.spells[1]
			unlearnedAuraSources[spellID] = true
		end
	end
end

CooldownManagerUtils.SHAMAN_TOTEM_FAMILIES = {
	{
		slot = 1,
		spells = {8227, 8249, 10526, 16387},
		auraSpells = {8230, 8250, 10521, 15036},
		builtin = true
	},
	{
		slot = 1,
		spells = {8181, 10478, 10479},
		auraSpells = {8182, 10476, 10477},
		exactAuraOnly = true,
		builtin = true
	},
	{
		slot = 1,
		spells = {3599, 6363, 6364, 6365, 10437, 10438}
	},
	{
		slot = 1,
		spells = {8190, 10585, 10586, 10587}
	},
	{
		slot = 2,
		spells = {8075, 8160, 8161, 10442, 25361},
		auraSpells = {8076, 8162, 8163, 10441, 25362},
		builtin = true
	},
	{
		slot = 2,
		spells = {8071, 8154, 8155, 10406, 10407, 10408},
		auraSpells = {8072, 8156, 8157, 10403, 10404, 10405},
		builtin = true
	},
	{
		slot = 2,
		spells = {8143},
		builtin = true
	},
	{
		slot = 2,
		spells = {2484}
	},
	{
		slot = 2,
		spells = {5730, 6390, 6391, 6392, 10427, 10428}
	},
	{
		slot = 2,
		spells = {425874},
		auraSpells = {425876, 436390}
	},
	{
		slot = 3,
		spells = {5675, 10495, 10496, 10497, 24854},
		auraSpells = {5677, 10491, 10493, 10494, 24853},
		builtin = true
	},
	{
		slot = 3,
		spells = {5394, 6375, 6377, 10462, 10463},
		auraSpells = {5672, 6371, 6372, 10460, 10461},
		builtin = true
	},
	{
		slot = 3,
		spells = {8184, 10537, 10538},
		auraSpells = {8185, 10534, 10535},
		exactAuraOnly = true,
		builtin = true
	},
	{
		slot = 3,
		spells = {8166},
		builtin = true
	},
	{
		slot = 3,
		spells = {8170},
		builtin = true
	},
	{
		slot = 3,
		spells = {16190, 17354, 17359, 1325256},
		auraSpells = {16191, 17355, 17360, 1325257}
	},
	{
		slot = 4,
		spells = {8512, 10613, 10614},
		auraSpells = {8515, 10609, 10612},
		builtin = true
	},
	{
		slot = 4,
		spells = {8835, 10627, 25359},
		auraSpells = {8836, 10626, 25360},
		builtin = true
	},
	{
		slot = 4,
		spells = {10595, 10600, 10601},
		auraSpells = {10596, 10598, 10599},
		exactAuraOnly = true,
		builtin = true
	},
	{
		slot = 4,
		spells = {15107, 15111, 15112},
		auraSpells = {15108, 15109, 15110},
		builtin = true
	},
	{
		slot = 4,
		spells = {8177},
		auraSpells = {8178}
	},
	{
		slot = 4,
		spells = {6495},
		auraSpells = {6495}
	}
}

function CooldownManagerUtils.GetShamanTotemFamily(spellID)
	if not CooldownManagerUtils:IsForever() or type(spellID) ~= "number" then return end
	local lookup = CooldownManagerUtils.shamanTotemFamilyBySpell
	if not lookup then
		lookup = {}
		for _, family in ipairs(CooldownManagerUtils.SHAMAN_TOTEM_FAMILIES) do
			for _, familySpellID in ipairs(family.spells) do
				lookup[familySpellID] = family
			end

			for _, auraSpellID in ipairs(family.auraSpells or {}) do
				lookup[auraSpellID] = family
			end
		end

		CooldownManagerUtils.shamanTotemFamilyBySpell = lookup
	end
	return lookup[spellID]
end

function CooldownManagerUtils.AddForeverShamanTotemMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	if not CooldownManagerUtils:IsForever() then return end
	local _, class = UnitClass("player")
	if class ~= "SHAMAN" then return end
	for _, family in ipairs(CooldownManagerUtils.SHAMAN_TOTEM_FAMILIES) do
		if family.builtin then
			local mapping = {
				candidates = {},
				seen = {},
				shamanTotem = family
			}

			for _, spellID in ipairs(family.spells) do
				AddCandidate(mapping.candidates, mapping.seen, spellID)
				knownAuraSpells[spellID] = mapping
			end

			for _, auraSpellID in ipairs(family.auraSpells or {}) do
				AddCandidate(mapping.candidates, mapping.seen, auraSpellID)
				knownAuraSpells[auraSpellID] = mapping
			end

			local baseSpellID = family.spells[1]
			knownAuraSources[baseSpellID] = baseSpellID
			unlearnedAuraSources[baseSpellID] = true
		end
	end
end

local function BuildKnownAuraSpellLookup()
	local knownAuraSpells = {}
	local knownAuraSources = {}
	local unlearnedAuraSources = {}
	local learnedAuraSources = {}
	AddRacialAuraFallbackMappings(knownAuraSpells, knownAuraSources)
	AddClassAuraFallbackMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	AddPaladinBlessingMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	AddPaladinSealMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	AddHunterAspectMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	CooldownManagerUtils.AddForeverReactiveAbilityMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	CooldownManagerUtils.AddForeverShamanTotemMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	for _, spellID in ipairs(GetWeaponEnchantFallbackIDs()) do
		knownAuraSources[spellID] = spellID
		unlearnedAuraSources[spellID] = true
		if GetWeaponEnchantFamily(spellID).item then learnedAuraSources[spellID] = true end
	end

	local cooldownViewer = C_CooldownViewer
	local categoryEnum = Enum and Enum.CooldownViewerCategory
	if not cooldownViewer or not categoryEnum or not cooldownViewer.GetCooldownViewerCategorySet or not cooldownViewer.GetCooldownViewerCooldownInfo then return knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources end
	AddGroupBuffMappings(cooldownViewer, knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local seenCooldownIDs = {}
	for _, categoryName in ipairs(COOLDOWN_AURA_CATEGORIES) do
		local category = categoryEnum[categoryName]
		if category ~= nil then AddCooldownCategoryMappings(cooldownViewer, category, knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources, seenCooldownIDs) end
	end
	return knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources
end

local function IsPlayerBuffSpell(spellID, baseSpellID, knownAuraSpells)
	if not C_Spell then return false end
	if MINIMAP_TRACKING_SPELLS[spellID] or MINIMAP_TRACKING_SPELLS[baseSpellID] then return true end
	if spellID == 1283391 or baseSpellID == 1283391 then return true end -- Campfire Nearby (passive aura)
	local customMapping = knownAuraSpells[spellID] or knownAuraSpells[baseSpellID]
	if customMapping and (customMapping.custom or customMapping.allowPassive) then return true end
	if GetSpellPredicate(C_Spell.IsSpellPassive, spellID) then return false end
	if knownAuraSpells[spellID] or knownAuraSpells[baseSpellID] then return true end
	if IsLearnedBuffSpell(spellID) or IsLearnedBuffSpell(baseSpellID) then return true end
	if IsWeaponEnchantSpell(spellID) or IsWeaponEnchantSpell(baseSpellID) then return true end
	if GetSpellPredicate(C_Spell.IsSelfBuff, spellID) then return true end
	if not GetSpellPredicate(C_Spell.IsSpellHelpful, spellID) then return false end
	if type(C_Spell.GetSpellMaxCumulativeAuraApplications) ~= "function" then return false end
	local ok, applications = pcall(C_Spell.GetSpellMaxCumulativeAuraApplications, spellID)
	return ok and not IsSecret(applications) and type(applications) == "number" and applications > 0
end

local function IsGroupBuffMapping(knownAuraSpells, ...)
	for index = 1, select("#", ...) do
		local mapping = knownAuraSpells[select(index, ...)]
		if mapping and mapping.groupBuff then return true end
	end
	return false
end

local function IsPaladinBlessingMapping(knownAuraSpells, ...)
	for index = 1, select("#", ...) do
		local mapping = knownAuraSpells[select(index, ...)]
		if mapping and mapping.paladinBlessing then return true end
	end
	return false
end

local function IsPaladinSealMapping(knownAuraSpells, ...)
	for index = 1, select("#", ...) do
		local mapping = knownAuraSpells[select(index, ...)]
		if mapping and mapping.paladinSeal then return true end
	end
	return false
end

local function IsHunterAspectMapping(knownAuraSpells, ...)
	for index = 1, select("#", ...) do
		local mapping = knownAuraSpells[select(index, ...)]
		if mapping and mapping.hunterAspect then return true end
	end
	return false
end

local function AddAvailableSpell(spellID, baseSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID, learned)
	if type(spellID) ~= "number" or not IsPlayerBuffSpell(spellID, baseSpellID, knownAuraSpells) then return end
	local isLearned = learned ~= false
	local sourceSpellID = spellID
	local groupBuff = IsGroupBuffMapping(knownAuraSpells, spellID, baseSpellID)
	local paladinBlessing = IsPaladinBlessingMapping(knownAuraSpells, spellID, baseSpellID)
	local paladinSeal = IsPaladinSealMapping(knownAuraSpells, spellID, baseSpellID)
	local paladinAura = CooldownManagerUtils.IsPaladinAuraSpell(spellID) or CooldownManagerUtils.IsPaladinAuraSpell(baseSpellID)
	local hunterAspect = IsHunterAspectMapping(knownAuraSpells, spellID, baseSpellID)
	local custom = CooldownManagerUtils.IsCustomMapping(knownAuraSpells, spellID, baseSpellID)
	local reactiveFamily = CooldownManagerUtils.GetForeverReactiveAbilityFamily(spellID) or CooldownManagerUtils.GetForeverReactiveAbilityFamily(baseSpellID)
	local totemFamily = CooldownManagerUtils.GetShamanTotemFamily(spellID) or CooldownManagerUtils.GetShamanTotemFamily(baseSpellID)
	local family = GetWeaponEnchantFamily(spellID) or GetWeaponEnchantFamily(baseSpellID)
	if family then
		spellID = family.spells[1]
	elseif reactiveFamily then
		spellID = reactiveFamily.spells[1]
	elseif totemFamily then
		spellID = totemFamily.spells[1]
	end

	local candidates = {}
	local seenCandidates = {}
	AddCandidate(candidates, seenCandidates, spellID)
	AddCandidate(candidates, seenCandidates, sourceSpellID)
	AddCandidate(candidates, seenCandidates, baseSpellID)
	for _, familySpellID in ipairs(family and family.spells or {}) do
		AddCandidate(candidates, seenCandidates, familySpellID)
	end

	for _, familySpellID in ipairs(reactiveFamily and reactiveFamily.spells or {}) do
		AddCandidate(candidates, seenCandidates, familySpellID)
	end

	if totemFamily then
		for _, familySpellID in ipairs(totemFamily.spells) do
			AddCandidate(candidates, seenCandidates, familySpellID)
		end

		for _, auraSpellID in ipairs(totemFamily.auraSpells or {}) do
			AddCandidate(candidates, seenCandidates, auraSpellID)
		end
	end

	local auraMapping = knownAuraSpells[spellID] or knownAuraSpells[baseSpellID]
	if auraMapping then
		for _, auraSpellID in ipairs(auraMapping.candidates) do
			AddCandidate(candidates, seenCandidates, auraSpellID)
		end
	end

	if C_Spell.GetBaseSpell then
		local ok, result = pcall(C_Spell.GetBaseSpell, spellID)
		if ok and not IsSecret(result) then AddCandidate(candidates, seenCandidates, result) end
	end

	local spellName = GetSpellNameSafe(spellID)
	local targetDebuff = auraMapping and auraMapping.targetDebuff
	if spellName and not targetDebuff then AddCandidate(candidates, seenCandidates, GetLearnedAuras().names[spellName]) end
	local weaponEnchant = family ~= nil or IsWeaponEnchantSpell(sourceSpellID) or IsWeaponEnchantSpell(baseSpellID)
	local minimapTracking = MINIMAP_TRACKING_SPELLS[sourceSpellID] == true or MINIMAP_TRACKING_SPELLS[baseSpellID] == true
	local labelKey = family and family.labelKey or nil
	local unifiedTooltip = family ~= nil and (family.labelKey ~= nil or family.item == true and #family.spells > 1)
	local catalogRanks = not reactiveFamily and spellName and CooldownManagerUtils:GetClassSpellCatalog().ranks[spellName] or nil
	local allVersions = family ~= nil and #family.spells > 1 or totemFamily ~= nil and #totemFamily.spells > 1 or auraMapping ~= nil and auraMapping.allVersions == true or type(catalogRanks) == "table" and #catalogRanks > 1
	local existing = availableBuffsBySpellID[spellID] or (not (reactiveFamily and reactiveFamily.auraProc) and spellName and availableBuffsByName[spellName])
	if existing then
		availableBuffsBySpellID[spellID] = existing
		availableBuffsBySpellID[sourceSpellID] = existing
		if family then
			for _, familySpellID in ipairs(family.spells) do
				availableBuffsBySpellID[familySpellID] = existing
			end
		end
		if totemFamily then
			for _, familySpellID in ipairs(totemFamily.spells) do
				availableBuffsBySpellID[familySpellID] = existing
			end

			for _, auraSpellID in ipairs(totemFamily.auraSpells or {}) do
				availableBuffsBySpellID[auraSpellID] = existing
			end
		end
		existing.weaponEnchant = existing.weaponEnchant or weaponEnchant
		existing.minimapTracking = existing.minimapTracking or minimapTracking
		existing.groupBuff = existing.groupBuff or groupBuff
		existing.paladinBlessing = existing.paladinBlessing or paladinBlessing
		existing.paladinSeal = existing.paladinSeal or paladinSeal
		existing.paladinAura = existing.paladinAura or paladinAura
		existing.hunterAspect = existing.hunterAspect or hunterAspect
		existing.reactiveAbility = existing.reactiveAbility or reactiveFamily ~= nil
		existing.auraProc = existing.auraProc or (reactiveFamily ~= nil and reactiveFamily.auraProc == true)
		existing.shamanTotem = existing.shamanTotem or totemFamily
		existing.custom = existing.custom and custom
		existing.targetDebuff = existing.targetDebuff or targetDebuff
		existing.labelKey = existing.labelKey or labelKey
		existing.unifiedTooltip = existing.unifiedTooltip or unifiedTooltip
		existing.allVersions = existing.allVersions or allVersions
		existing.isLearned = existing.isLearned or isLearned
		local existingCandidates = {}
		for _, candidateSpellID in ipairs(existing.candidates) do
			existingCandidates[candidateSpellID] = true
		end

		for _, candidateSpellID in ipairs(candidates) do
			AddCandidate(existing.candidates, existingCandidates, candidateSpellID)
		end
		return
	end

	local spellInfo = GetReminderSpellInfo(spellID)
	if not spellInfo or not spellInfo.name or not spellInfo.iconID then return end
	local entry = {
		spellID = spellID,
		name = spellInfo.name,
		iconID = CooldownManagerUtils.GetWeaponEnchantIcon(spellID, spellInfo.iconID),
		defaultCategory = "hidden",
		weaponEnchant = weaponEnchant,
		minimapTracking = minimapTracking,
		groupBuff = groupBuff,
		paladinBlessing = paladinBlessing,
		paladinSeal = paladinSeal,
		paladinAura = paladinAura,
		hunterAspect = hunterAspect,
		reactiveAbility = reactiveFamily ~= nil,
		auraProc = reactiveFamily ~= nil and reactiveFamily.auraProc == true,
		shamanTotem = totemFamily,
		targetDebuff = targetDebuff,
		labelKey = labelKey,
		unifiedTooltip = unifiedTooltip,
		allVersions = allVersions,
		custom = custom,
		isLearned = isLearned,
		candidates = candidates
	}

	availableBuffsBySpellID[spellID] = entry
	availableBuffsBySpellID[sourceSpellID] = entry
	if family then
		for _, familySpellID in ipairs(family.spells) do
			availableBuffsBySpellID[familySpellID] = entry
		end
	end
	if totemFamily then
		for _, familySpellID in ipairs(totemFamily.spells) do
			availableBuffsBySpellID[familySpellID] = entry
		end

		for _, auraSpellID in ipairs(totemFamily.auraSpells or {}) do
			availableBuffsBySpellID[auraSpellID] = entry
		end
	end
	if not entry.auraProc then availableBuffsByName[entry.name] = entry end
	table.insert(availableBuffs, entry)
end

local function AddFlyoutSpells(flyoutID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	if type(GetFlyoutInfo) ~= "function" or type(GetFlyoutSlotInfo) ~= "function" then return end
	local _, _, numSlots, isKnown = GetFlyoutInfo(flyoutID)
	if not isKnown or type(numSlots) ~= "number" then return end
	for slotIndex = 1, numSlots do
		local baseSpellID, overrideSpellID, isKnownSlot = GetFlyoutSlotInfo(flyoutID, slotIndex)
		if isKnownSlot then AddAvailableSpell(overrideSpellID or baseSpellID, baseSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID) end
	end
end

local function AddSpellBookSkillLine(skillLineIndex, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex)
	if not skillLineInfo or skillLineInfo.shouldHide or skillLineInfo.isGuild then return end
	local playerBank = Enum.SpellBookSpellBank.Player
	local spellType = Enum.SpellBookItemType.Spell
	local flyoutType = Enum.SpellBookItemType.Flyout
	local firstItem = skillLineInfo.itemIndexOffset + 1
	local lastItem = firstItem + skillLineInfo.numSpellBookItems - 1
	for itemIndex = firstItem, lastItem do
		local itemInfo = C_SpellBook.GetSpellBookItemInfo(itemIndex, playerBank)
		if itemInfo and not itemInfo.isPassive then
			if itemInfo.itemType == spellType and itemInfo.spellID and (not itemInfo.isOffSpec or IsLearnedBuffSpell(itemInfo.spellID) or IsLearnedBuffSpell(itemInfo.actionID)) then
				AddAvailableSpell(itemInfo.spellID, itemInfo.actionID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
			elseif itemInfo.itemType == flyoutType and not itemInfo.isOffSpec then
				AddFlyoutSpells(itemInfo.actionID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
			end
		end
	end
end

local function AddMinimapTrackingSpells(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	if not C_Minimap or type(C_Minimap.GetNumTrackingTypes) ~= "function" or type(C_Minimap.GetTrackingFilter) ~= "function" then return end
	local countOK, count = pcall(C_Minimap.GetNumTrackingTypes)
	if not countOK or IsSecret(count) or type(count) ~= "number" then return end
	for index = 1, count do
		local filterOK, filter = pcall(C_Minimap.GetTrackingFilter, index)
		local spellID = filterOK and not IsSecret(filter) and type(filter) == "table" and filter.spellID
		if not IsSecret(spellID) and type(spellID) == "number" then
			MINIMAP_TRACKING_SPELLS[spellID] = true
			AddAvailableSpell(spellID, spellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
		end
	end
end

local function AddKnownAuraSources(knownAuraSources, unlearnedAuraSources, learnedAuraSources, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local isSpellKnown = C_SpellBook.IsSpellKnownOrInSpellBook
	local playerBank = Enum.SpellBookSpellBank.Player
	for spellID, baseSpellID in pairs(knownAuraSources) do
		local isKnown = learnedAuraSources[spellID]
		if type(isKnown) ~= "boolean" and type(isSpellKnown) == "function" then
			local knownOK, result = pcall(isSpellKnown, spellID, playerBank, true)
			if knownOK and not IsSecret(result) and type(result) == "boolean" then isKnown = result end
			if isKnown == false then isKnown = CooldownManagerUtils.AddKnownSpellRanks(spellID, knownAuraSpells[spellID]) end
			if isKnown == false and knownAuraSpells[spellID] and knownAuraSpells[spellID].allowPassive then isKnown = CooldownManagerUtils.IsForeverPassiveTalentLearned(spellID) end
		end

		if type(isKnown) == "boolean" and (isKnown or unlearnedAuraSources[spellID]) then AddAvailableSpell(spellID, baseSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID, isKnown) end
	end
end

function CooldownManagerUtils.GetTalentSpellLearnedState(spellID, learned)
	if type(learned) == "boolean" then return learned end
	local isSpellKnown = C_SpellBook and C_SpellBook.IsSpellKnownOrInSpellBook
	if type(isSpellKnown) ~= "function" then return false end
	local playerBank = Enum.SpellBookSpellBank.Player
	local knownOK, result = pcall(isSpellKnown, spellID, playerBank, true)
	return knownOK and not IsSecret(result) and result == true
end

function CooldownManagerUtils.AddTalentSpell(spellID, learned, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	if IsSecret(spellID) or type(spellID) ~= "number" or spellID <= 0 then return end
	AddAvailableSpell(spellID, spellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID, CooldownManagerUtils.GetTalentSpellLearnedState(spellID, learned))
end

function CooldownManagerUtils.ForEachTraitTalentSpell(callback)
	if not C_ClassTalents or type(C_ClassTalents.GetActiveConfigID) ~= "function" or not C_Traits or type(C_Traits.GetConfigInfo) ~= "function" or type(C_Traits.GetTreeNodes) ~= "function" or type(C_Traits.GetNodeInfo) ~= "function" or type(C_Traits.GetEntryInfo) ~= "function" or type(C_Traits.GetDefinitionInfo) ~= "function" then return false end
	local configOK, configID = pcall(C_ClassTalents.GetActiveConfigID)
	if not configOK or IsSecret(configID) or type(configID) ~= "number" then return false end
	local infoOK, configInfo = pcall(C_Traits.GetConfigInfo, configID)
	if not infoOK or type(configInfo) ~= "table" or type(configInfo.treeIDs) ~= "table" then return false end
	local found = false
	for _, treeID in ipairs(configInfo.treeIDs) do
		local nodesOK, nodeIDs = pcall(C_Traits.GetTreeNodes, treeID)
		if nodesOK and type(nodeIDs) == "table" then
			for _, nodeID in ipairs(nodeIDs) do
				local nodeOK, nodeInfo = pcall(C_Traits.GetNodeInfo, configID, nodeID)
				if nodeOK and type(nodeInfo) == "table" and nodeInfo.isVisible ~= false and type(nodeInfo.entryIDs) == "table" then
					for _, entryID in ipairs(nodeInfo.entryIDs) do
						local entryOK, entryInfo = pcall(C_Traits.GetEntryInfo, configID, entryID)
						local definitionID = entryOK and type(entryInfo) == "table" and entryInfo.definitionID
						if type(definitionID) == "number" then
							local definitionOK, definitionInfo = pcall(C_Traits.GetDefinitionInfo, definitionID)
							local spellID = definitionOK and type(definitionInfo) == "table" and definitionInfo.spellID
							if type(spellID) == "number" then
								callback(spellID, nil)
								found = true
							end
						end
					end
				end
			end
		end
	end
	return found
end

function CooldownManagerUtils.ForEachSpecializationTalentSpell(callback)
	local getTalentInfo = C_SpecializationInfo and C_SpecializationInfo.GetTalentInfo
	if type(getTalentInfo) ~= "function" then return end
	local _, _, classID = UnitClass("player")
	local getSpecCount = C_SpecializationInfo.GetNumSpecializationsForClassID
	local specCount = type(getSpecCount) == "function" and classID and getSpecCount(classID) or type(GetNumTalentTabs) == "function" and GetNumTalentTabs() or 3
	local groupIndex = type(C_SpecializationInfo.GetActiveSpecGroup) == "function" and C_SpecializationInfo.GetActiveSpecGroup() or nil
	for specializationIndex = 1, specCount do
		local talentCount = type(GetNumTalents) == "function" and GetNumTalents(specializationIndex) or 100
		if type(talentCount) ~= "number" then talentCount = 100 end
		for talentIndex = 1, talentCount do
			local talentOK, talentInfo = pcall(getTalentInfo, {
				specializationIndex = specializationIndex,
				talentIndex = talentIndex,
				isInspect = false,
				isPet = false,
				groupIndex = groupIndex
			})

			if talentOK and type(talentInfo) == "table" then
				local learned = type(talentInfo.known) == "boolean" and talentInfo.known or type(talentInfo.rank) == "number" and talentInfo.rank > 0
				callback(talentInfo.spellID, learned)
			elseif type(GetNumTalents) ~= "function" then
				break
			end
		end
	end
end

function CooldownManagerUtils.ForEachTalentSpell(callback)
	if not CooldownManagerUtils.ForEachTraitTalentSpell(callback) then CooldownManagerUtils.ForEachSpecializationTalentSpell(callback) end
end

function CooldownManagerUtils.AddUnlearnedTalentSpells(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	CooldownManagerUtils.ForEachTalentSpell(function(spellID, learned) CooldownManagerUtils.AddTalentSpell(spellID, learned, knownAuraSpells, availableBuffs, availableBuffsBySpellID) end)
end

function CooldownManagerUtils:GetCustomBuffs()
	CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}
	CooldownManagerUtilsGlobalDB.customBuffs = CooldownManagerUtilsGlobalDB.customBuffs or {}
	local _, class = UnitClass("player")
	class = class or "DEFAULT"
	CooldownManagerUtilsGlobalDB.customBuffs[class] = CooldownManagerUtilsGlobalDB.customBuffs[class] or {}
	return CooldownManagerUtilsGlobalDB.customBuffs[class]
end

function CooldownManagerUtils.IsCustomMapping(knownAuraSpells, ...)
	for index = 1, select("#", ...) do
		local mapping = knownAuraSpells[select(index, ...)]
		if mapping and mapping.custom then return true end
	end
	return false
end

function CooldownManagerUtils.AddClassCatalogSpell(catalog, spellID)
	if IsSecret(spellID) or type(spellID) ~= "number" or spellID <= 0 or catalog.byID[spellID] then return end
	if GetSpellPredicate(C_Spell.IsSpellPassive, spellID) then return end
	local spellName = GetSpellNameSafe(spellID)
	if not spellName then return end
	local spellInfo = GetReminderSpellInfo(spellID)
	local spell = {
		spellID = spellID,
		name = spellName,
		iconID = spellInfo and spellInfo.iconID
	}

	catalog.byID[spellID] = spell
	catalog.ranks[spellName] = catalog.ranks[spellName] or {}
	table.insert(catalog.ranks[spellName], spellID)
	table.insert(catalog.spells, spell)
end

function CooldownManagerUtils:GetClassSpellCatalog()
	if self.classSpellCatalog then return self.classSpellCatalog end
	local catalog = {
		spells = {},
		byID = {},
		ranks = {}
	}

	if not C_Spell or not C_SpellBook or not C_SpellBook.GetSpellBookSkillLineInfo or not C_SpellBook.GetSpellBookItemInfo or not Enum or not Enum.SpellBookSpellBank or not Enum.SpellBookItemType then return catalog end
	local itemTypes = Enum.SpellBookItemType
	local playerBank = Enum.SpellBookSpellBank.Player
	local generalLine = Enum.SpellBookSkillLineIndex and Enum.SpellBookSkillLineIndex.General or 1
	local numSkillLines = type(C_SpellBook.GetNumSpellBookSkillLines) == "function" and C_SpellBook.GetNumSpellBookSkillLines() or 3
	for skillLineIndex = 1, numSkillLines do
		local skillLineInfo = skillLineIndex ~= generalLine and C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex)
		if skillLineInfo and not skillLineInfo.isGuild then
			local firstItem = skillLineInfo.itemIndexOffset + 1
			for itemIndex = firstItem, firstItem + skillLineInfo.numSpellBookItems - 1 do
				local itemInfo = C_SpellBook.GetSpellBookItemInfo(itemIndex, playerBank)
				if itemInfo and (itemInfo.itemType == itemTypes.Spell or itemInfo.itemType == itemTypes.FutureSpell) then
					self.AddClassCatalogSpell(catalog, itemInfo.spellID)
					self.AddClassCatalogSpell(catalog, itemInfo.actionID)
				elseif itemInfo and itemInfo.itemType == itemTypes.Flyout and type(GetFlyoutInfo) == "function" and type(GetFlyoutSlotInfo) == "function" then
					local _, _, numSlots = GetFlyoutInfo(itemInfo.actionID)
					for slotIndex = 1, type(numSlots) == "number" and numSlots or 0 do
						local baseSpellID, overrideSpellID = GetFlyoutSlotInfo(itemInfo.actionID, slotIndex)
						self.AddClassCatalogSpell(catalog, overrideSpellID or baseSpellID)
					end
				end
			end
		end
	end

	self.ForEachTalentSpell(function(spellID) CooldownManagerUtils.AddClassCatalogSpell(catalog, spellID) end)
	self.classSpellCatalog = catalog
	return catalog
end

function CooldownManagerUtils.GetSpellRankNumber(spellID)
	local sources = {C_Spell and C_Spell.GetSpellSubtext, _G.GetSpellSubtext, _G.GetSpellRank}
	for index = 1, 3 do
		local source = sources[index]
		if type(source) == "function" then
			local ok, result = pcall(source, spellID)
			local rank = ok and not IsSecret(result) and type(result) == "string" and tonumber(result:match("(%d+)"))
			if rank then return rank end
		end
	end

	if type(_G.GetSpellInfo) == "function" then
		local ok, _, rankText = pcall(_G.GetSpellInfo, spellID)
		local rank = ok and not IsSecret(rankText) and type(rankText) == "string" and tonumber(rankText:match("(%d+)"))
		if rank then return rank end
	end
	return 0
end

function CooldownManagerUtils.IsSpellRankKnown(spellID)
	if C_SpellBook and C_SpellBook.IsSpellKnownOrInSpellBook and GetSpellPredicate(C_SpellBook.IsSpellKnownOrInSpellBook, spellID) then return true end
	if type(IsPlayerSpell) == "function" then
		local ok, result = pcall(IsPlayerSpell, spellID)
		if ok and result == true then return true end
	end

	if type(IsSpellKnown) == "function" then
		local ok, result = pcall(IsSpellKnown, spellID)
		if ok and result == true then return true end
	end
	return false
end

function CooldownManagerUtils.AddKnownSpellRanks(spellID, mapping)
	local spellName = GetSpellNameSafe(spellID)
	if not spellName then return false end
	local isKnown = false
	for _, rankSpellID in ipairs(CooldownManagerUtils:GetClassSpellCatalog().ranks[spellName] or {}) do
		if mapping then AddCandidate(mapping.candidates, mapping.seen, rankSpellID) end
		if not isKnown and CooldownManagerUtils.IsSpellRankKnown(rankSpellID) then isKnown = true end
	end
	return isKnown
end

function CooldownManagerUtils:GetDisplaySpellID(entry)
	if not entry or type(entry.spellID) ~= "number" then return entry and entry.spellID end
	if entry.displaySpellID then return entry.displaySpellID end
	if entry.enchantProc or entry.auraProc then
		entry.displaySpellID = entry.spellID
		return entry.spellID
	end
	if entry.healthstone then
		local bestHealthstone = entry.spellID
		for _, createSpellID in ipairs(self.CREATE_HEALTHSTONE_SPELLS) do
			if self.IsSpellRankKnown(createSpellID) then bestHealthstone = createSpellID end
		end
		entry.displaySpellID = bestHealthstone
		return bestHealthstone
	end
	local spellName = entry.name or GetSpellNameSafe(entry.spellID)
	local bestSpellID, bestRank, bestOrder = entry.spellID, -1, -1
	local catalogRanks = spellName and self:GetClassSpellCatalog().ranks[spellName] or {}
	local catalogOrder = {}
	for index, rankSpellID in ipairs(catalogRanks) do
		catalogOrder[rankSpellID] = index
	end

	local function Consider(spellID)
		if type(spellID) ~= "number" or IsSecret(spellID) or GetSpellNameSafe(spellID) ~= spellName or not self.IsSpellRankKnown(spellID) then return end
		local rank = self.GetSpellRankNumber(spellID)
		local order = catalogOrder[spellID] or 0
		if rank > bestRank or rank == bestRank and (order > bestOrder or order == bestOrder and spellID > bestSpellID) then
			bestSpellID, bestRank, bestOrder = spellID, rank, order
		end
	end

	if spellName then
		Consider(entry.spellID)
		for _, candidateSpellID in ipairs(entry.candidates or {}) do
			Consider(candidateSpellID)
		end

		for _, rankSpellID in ipairs(catalogRanks) do
			Consider(rankSpellID)
		end
	end

	entry.displaySpellID = bestSpellID
	return bestSpellID
end

function CooldownManagerUtils:FindClassSpells(query)
	local results = {}
	query = strtrim(query or "")
	if query == "" then return results end
	local catalog = self:GetClassSpellCatalog()
	local spellID = tonumber(query)
	if spellID then
		local spell = catalog.byID[spellID]
		local spellName = GetSpellNameSafe(spellID)
		if not spell and spellName and (not catalog.ranks[spellName] or not GetSpellPredicate(C_Spell.IsSpellPassive, spellID)) then
			local spellInfo = GetReminderSpellInfo(spellID)
			spell = {
				spellID = spellID,
				name = spellName,
				iconID = spellInfo and spellInfo.iconID
			}
		end

		if spell then table.insert(results, spell) end
		return results
	end

	local needle = query:lower()
	local seenNames = {}
	for _, spell in ipairs(catalog.spells) do
		if not seenNames[spell.name] and spell.name:lower():find(needle, 1, true) then
			seenNames[spell.name] = true
			table.insert(results, spell)
		end
	end

	for seenSpellID in pairs(self:GetSeenAuras()) do
		local spellName = GetSpellNameSafe(seenSpellID)
		if spellName and not seenNames[spellName] and spellName:lower():find(needle, 1, true) then
			seenNames[spellName] = true
			local spellInfo = GetReminderSpellInfo(seenSpellID)
			table.insert(results, {
				spellID = seenSpellID,
				name = spellName,
				iconID = spellInfo and spellInfo.iconID
			})
		end
	end

	table.sort(results, function(left, right) return left.name < right.name end)
	return results
end

function CooldownManagerUtils:GetEntryDisplayName(entry)
	if not entry then return "" end
	if entry.labelKey then return self:Trans(entry.labelKey) end
	return entry.name or ""
end

function CooldownManagerUtils:EntryMatchesFilter(entry, filter)
	if not entry then return false end
	if not filter or filter == "" then return true end
	local displayName = self:GetEntryDisplayName(entry)
	if displayName ~= "" and displayName:lower():find(filter, 1, true) then return true end
	if entry.name and entry.name:lower():find(filter, 1, true) then return true end
	if tostring(entry.spellID) == filter then return true end
	for _, candidateSpellID in ipairs(entry.candidates or {}) do
		if tostring(candidateSpellID) == filter then return true end
		local candidateName = GetSpellNameSafe(candidateSpellID)
		if candidateName and candidateName:lower():find(filter, 1, true) then return true end
	end
	return false
end

function CooldownManagerUtils:SetEntryTooltip(tooltip, entry, displaySpellID, showSpellID)
	if not tooltip then return end
	if entry and entry.unifiedTooltip then
		tooltip:SetText(self:GetEntryDisplayName(entry), 1, 1, 1)
		tooltip:AddLine(self:Trans("LID_BUFFREMINDER_ALL_VERSIONS"), 1, 0.82, 0, true)
	else
		if displaySpellID then tooltip:SetSpellByID(displaySpellID) end
		if tooltip:NumLines() == 0 and entry then tooltip:SetText(self:GetEntryDisplayName(entry)) end
		if entry and entry.allVersions then tooltip:AddLine(self:Trans("LID_BUFFREMINDER_ALL_VERSIONS"), 0.25, 0.85, 0.75, true) end
	end
	if showSpellID and displaySpellID then tooltip:AddLine("ID: " .. tostring(displaySpellID), 0.5, 0.5, 0.5) end
end

function CooldownManagerUtils:GetBuffEntry(spellID, spellName)
	return self.availableBuffsBySpellID and self.availableBuffsBySpellID[spellID] or spellName and availableBuffsByName[spellName] or nil
end

function CooldownManagerUtils:GetBuffSpellListing(spellID, spellName)
	local entry = self:GetBuffEntry(spellID, spellName)
	if entry and entry.custom then return "custom" end
	if entry then return "listed" end
	if self:GetCustomBuffs()[spellID] then return "custom" end
end

function CooldownManagerUtils.AddCustomBuffSpells(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local catalog = CooldownManagerUtils:GetClassSpellCatalog()
	for spellID in pairs(CooldownManagerUtils:GetCustomBuffs()) do
		local spellName = GetSpellNameSafe(spellID)
		local classSpell = spellName and catalog.ranks[spellName] ~= nil
		if spellName and not availableBuffsBySpellID[spellID] and not availableBuffsByName[spellName] and (not classSpell or not GetSpellPredicate(C_Spell and C_Spell.IsSpellPassive, spellID)) then
			local mapping = {
				candidates = {},
				seen = {},
				custom = true
			}

			AddCandidate(mapping.candidates, mapping.seen, spellID)
			for _, rankSpellID in ipairs(catalog.ranks[spellName] or {}) do
				AddCandidate(mapping.candidates, mapping.seen, rankSpellID)
			end

			local isLearned = not classSpell
			for _, candidateSpellID in ipairs(mapping.candidates) do
				if CooldownManagerUtils.GetTalentSpellLearnedState(candidateSpellID) then
					isLearned = true
					break
				end
			end

			knownAuraSpells[spellID] = mapping
			AddAvailableSpell(spellID, spellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID, isLearned)
		end
	end
end

CooldownManagerUtils.SOULSTONE_AURA = 20707
CooldownManagerUtils.FOREVER_MAGICAL_AWARENESS = 1297774
CooldownManagerUtils.SOULSTONE_AURAS = {20707, 20762, 20763, 20764, 20765, 27239, 47883}
CooldownManagerUtils.CREATE_SOULSTONE_SPELLS = {693, 20752, 20755, 20756, 20757, 27238, 47884}

function CooldownManagerUtils.IsSoulstoneSpellID(spellID)
	if type(spellID) ~= "number" then return false end
	for _, candidateSpellID in ipairs(CooldownManagerUtils.SOULSTONE_AURAS) do
		if candidateSpellID == spellID then return true end
	end
	return false
end

function CooldownManagerUtils.AddSoulstoneEntry(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local _, class = UnitClass("player")
	local spellID = CooldownManagerUtils.SOULSTONE_AURA
	if class ~= "WARLOCK" or not GetSpellNameSafe(spellID) then return end
	knownAuraSpells[spellID] = knownAuraSpells[spellID] or {candidates = CooldownManagerUtils.SOULSTONE_AURAS}
	local learned = CooldownManagerUtils.IsSpellRankKnown(spellID)
	for _, createSpellID in ipairs(CooldownManagerUtils.CREATE_SOULSTONE_SPELLS) do
		if learned then break end
		learned = CooldownManagerUtils.IsSpellRankKnown(createSpellID)
	end

	AddAvailableSpell(spellID, spellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID, learned)
	local entry = availableBuffsBySpellID[spellID]
	if entry then
		entry.soulstone = true
		entry.allVersions = true
	end
end

CooldownManagerUtils.HEALTHSTONE_SPELL_ID = 6201
CooldownManagerUtils.CREATE_HEALTHSTONE_SPELLS = {6201, 6202, 5699, 11729, 11730, 27230, 47871, 47878, 452982}
CooldownManagerUtils.HEALTHSTONE_ITEMS = {5512, 19004, 19005, 5511, 19006, 19007, 5509, 19008, 19009, 5510, 19010, 19011, 9421, 19012, 19013, 22103, 22104, 22105, 36889, 36890, 36891, 36892, 36893, 36894, 224464, 235895}
CooldownManagerUtils.healthstoneCache = {}

function CooldownManagerUtils.InvalidateHealthstoneCache()
	CooldownManagerUtils.healthstoneCache.valid = false
end

function CooldownManagerUtils.GetHealthstoneState()
	local cache = CooldownManagerUtils.healthstoneCache
	local now = GetTime()
	if cache.valid and cache.time and now - cache.time < TIMING.GROUP_BUFF_REFRESH_INTERVAL then return cache.present end
	local getItemCount = C_Item and C_Item.GetItemCount or _G.GetItemCount
	if type(getItemCount) ~= "function" then return end
	local present = false
	for _, itemID in ipairs(CooldownManagerUtils.HEALTHSTONE_ITEMS) do
		local ok, count = pcall(getItemCount, itemID, false, false, false, false)
		if ok and not IsSecret(count) and type(count) == "number" and count > 0 then
			present = true
			break
		end
	end

	cache.present = present
	cache.time = now
	cache.valid = true
	return present
end

function CooldownManagerUtils.AddHealthstoneEntry(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local _, class = UnitClass("player")
	local spellID = CooldownManagerUtils.HEALTHSTONE_SPELL_ID
	if class ~= "WARLOCK" or not GetSpellNameSafe(spellID) then return end
	knownAuraSpells[spellID] = knownAuraSpells[spellID] or {candidates = CooldownManagerUtils.CREATE_HEALTHSTONE_SPELLS}
	local learned = false
	for _, createSpellID in ipairs(CooldownManagerUtils.CREATE_HEALTHSTONE_SPELLS) do
		if CooldownManagerUtils.IsSpellRankKnown(createSpellID) then
			learned = true
			break
		end
	end

	AddAvailableSpell(spellID, spellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID, learned)
	local entry = availableBuffsBySpellID[spellID]
	if entry then
		entry.healthstone = true
		entry.labelKey = "LID_HEALTHSTONE"
		entry.unifiedTooltip = true
		entry.allVersions = true
		for _, createSpellID in ipairs(CooldownManagerUtils.CREATE_HEALTHSTONE_SPELLS) do
			availableBuffsBySpellID[createSpellID] = entry
		end
	end
end

function CooldownManagerUtils:AddCustomBuff(spellID)
	if type(spellID) ~= "number" or not GetSpellNameSafe(spellID) then return false end
	self:GetCustomBuffs()[spellID] = true
	self:RefreshAvailableBuffs()
	return true
end

function CooldownManagerUtils:RemoveCustomBuff(entry)
	if type(entry) ~= "table" then return end
	local customBuffs = self:GetCustomBuffs()
	local removed = {}
	for spellID in pairs(customBuffs) do
		if spellID == entry.spellID or GetSpellNameSafe(spellID) == entry.name then table.insert(removed, spellID) end
	end

	table.insert(removed, entry.spellID)
	for _, profiles in pairs(CooldownManagerUtilsDB and CooldownManagerUtilsDB.cooldownManagerProfiles or {}) do
		for _, profile in pairs(profiles) do
			for _, spellID in ipairs(removed) do
				if type(profile) == "table" and profile.selected then profile.selected[spellID] = nil end
				if type(profile) == "table" and profile.layout then profile.layout[spellID] = nil end
			end
		end
	end

	for _, spellID in ipairs(removed) do
		customBuffs[spellID] = nil
		presenceCache[spellID] = nil
		CooldownManagerUtils.reactivePresenceCache[spellID] = nil
	end

	self:RefreshAvailableBuffs()
end

function CooldownManagerUtils:GetCooldownManagerLayoutKey()
	local settings = CooldownViewerSettings
	if not settings or type(settings.GetLayoutManager) ~= "function" then return "starter" end
	local manager = settings:GetLayoutManager()
	if not manager or type(manager.GetActiveLayoutID) ~= "function" then return "starter" end
	local ok, layoutID = pcall(manager.GetActiveLayoutID, manager)
	if ok and not IsSecret(layoutID) and layoutID ~= nil then return "layout:" .. tostring(layoutID) end
	return "starter"
end

CooldownManagerUtils.prunedProfiles = setmetatable({}, {
	__mode = "k"
})

function CooldownManagerUtils.PruneObsoleteReminderSpells(profile)
	if CooldownManagerUtils.prunedProfiles[profile] then return end
	for spellID in pairs(OBSOLETE_REMINDER_SPELLS) do
		if profile.selected[spellID] ~= nil then profile.selected[spellID] = nil end
		if profile.layout[spellID] ~= nil then profile.layout[spellID] = nil end
		if type(profile.visibility) == "table" and profile.visibility[spellID] ~= nil then profile.visibility[spellID] = nil end
	end
	CooldownManagerUtils.prunedProfiles[profile] = true
end

function CooldownManagerUtils:GetProfile()
	local now = GetTime()
	local specKey = GetSpecKey()
	local cachedProfile = self.activeCooldownManagerProfile
	if self.profileCacheTime == now and cachedProfile and self.activeCooldownManagerSpecKey == specKey and CooldownManagerUtilsDB and self.profileCacheDB == CooldownManagerUtilsDB and cachedProfile.layoutVersion == 4 and cachedProfile.selected and cachedProfile.layout then return cachedProfile end
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	CooldownManagerUtilsDB.cooldownManagerProfiles = CooldownManagerUtilsDB.cooldownManagerProfiles or {}
	local layoutKey = self:GetCooldownManagerLayoutKey()
	local profiles = CooldownManagerUtilsDB.cooldownManagerProfiles
	profiles[specKey] = profiles[specKey] or {}
	local profile = profiles[specKey][layoutKey]
	if type(profile) ~= "table" then
		local template
		if self.activeCooldownManagerSpecKey == specKey then template = self.activeCooldownManagerProfile end
		if not template and CooldownManagerUtilsDB.profiles then template = CooldownManagerUtilsDB.profiles[specKey] end
		if not template and activeLayoutData and activeLayoutData.profiles then template = activeLayoutData.profiles[specKey] end
		profile = template and CopyTable(template) or {
			selected = {}
		}

		profiles[specKey][layoutKey] = profile
	end

	self.activeCooldownManagerSpecKey = specKey
	self.activeCooldownManagerLayoutKey = layoutKey
	self.activeCooldownManagerProfile = profile
	if profile.layoutVersion ~= 4 then
		profile.selected = {}
		profile.layout = {}
		profile.layoutVersion = 4
	end

	profile.selected = profile.selected or {}
	profile.layout = profile.layout or {}
	CooldownManagerUtils.PruneObsoleteReminderSpells(profile)
	self.profileCacheTime = now
	self.profileCacheDB = CooldownManagerUtilsDB
	return profile
end

function CooldownManagerUtils:OnCooldownManagerLayoutChanged()
	local previousSpecKey = self.activeCooldownManagerSpecKey
	local previousLayoutKey = self.activeCooldownManagerLayoutKey
	self.profileCacheTime = nil
	self:GetProfile()
	if previousSpecKey == self.activeCooldownManagerSpecKey and previousLayoutKey == self.activeCooldownManagerLayoutKey then return end
	if self.CaptureReminderRestorePoint then self:CaptureReminderRestorePoint() end
	if self.RefreshReminderSettings then self:RefreshReminderSettings() end
	self:UpdateReminderBar()
end

function CooldownManagerUtils:ScheduleCooldownManagerLayoutCheck()
	if self.cooldownManagerLayoutCheckPending then return end
	self.cooldownManagerLayoutCheckPending = true
	C_Timer.After(0, function()
		CooldownManagerUtils.cooldownManagerLayoutCheckPending = nil
		CooldownManagerUtils:OnCooldownManagerLayoutChanged()
	end)
end

function CooldownManagerUtils:GetReminderLayout(spellID)
	return self:GetProfile().layout[spellID]
end

function CooldownManagerUtils:SaveReminderLayout(categories)
	local profile = self:GetProfile()
	local layout = CopyTable(profile.layout)
	local selected = CopyTable(profile.selected)
	for _, category in ipairs(categories) do
		if not category.readOnly then
			for order, entry in ipairs(category.entries) do
				layout[entry.spellID] = {
					category = category.key,
					order = order
				}

				if category.key ~= "hidden" and category.key ~= "enchantProc" and category.key ~= "itemProc" then
					selected[entry.spellID] = true
				else
					selected[entry.spellID] = nil
				end
			end
		end
	end

	profile.layout = layout
	profile.selected = selected
	if self.reminderFrames.ability then self.reminderFrames.ability.auraContainerFilterDirty = true end
	self:UpdateReminderBar()
end

function CooldownManagerUtils:IsReminderSelected(spellID)
	return self:GetProfile().selected[spellID] == true
end

function CooldownManagerUtils:SetReminderSelected(spellID, selected)
	local profile = self:GetProfile()
	if selected then
		profile.selected[spellID] = true
	else
		profile.selected[spellID] = nil
		presenceCache[spellID] = nil
		CooldownManagerUtils.reactivePresenceCache[spellID] = nil
	end

	self:UpdateReminderBar()
end

function CooldownManagerUtils.AddRetailProcAbilities(availableBuffs, availableBuffsBySpellID)
	if not CooldownManagerUtils:HasRetailProcAbilities() then return end
	local cooldownViewer = C_CooldownViewer
	local categoryEnum = Enum.CooldownViewerCategory
	local seenCooldownIDs = {}
	for _, categoryName in ipairs(CooldownManagerUtils.retailProcCategories) do
		local category = categoryEnum[categoryName]
		local categoryOK, cooldownIDs = false, nil
		if category ~= nil then categoryOK, cooldownIDs = pcall(cooldownViewer.GetCooldownViewerCategorySet, category, true) end
		if categoryOK and type(cooldownIDs) == "table" then
			for _, cooldownID in ipairs(cooldownIDs) do
				if not seenCooldownIDs[cooldownID] then
					seenCooldownIDs[cooldownID] = true
					local infoOK, info = pcall(cooldownViewer.GetCooldownViewerCooldownInfo, cooldownID)
					local spellID = infoOK and type(info) == "table" and info.spellID
					if not IsSecret(spellID) and type(spellID) == "number" and not availableBuffsBySpellID[spellID] then
						local overrideSpellID = not IsSecret(info.overrideSpellID) and type(info.overrideSpellID) == "number" and info.overrideSpellID or nil
						local spellInfo = GetReminderSpellInfo(spellID)
						if spellInfo and spellInfo.name and not (overrideSpellID and availableBuffsBySpellID[overrideSpellID]) then
							local candidates = {}
							local seenCandidates = {}
							AddCandidate(candidates, seenCandidates, spellID)
							AddCandidate(candidates, seenCandidates, overrideSpellID)
							if type(info.linkedSpellIDs) == "table" then
								for _, linkedSpellID in ipairs(info.linkedSpellIDs) do
									if not IsSecret(linkedSpellID) then AddCandidate(candidates, seenCandidates, linkedSpellID) end
								end
							end

							local entry = {
								spellID = spellID,
								name = spellInfo.name,
								iconID = spellInfo.iconID,
								defaultCategory = "hidden",
								reactiveAbility = true,
								isLearned = IsSecret(info.isKnown) or info.isKnown ~= false,
								candidates = candidates
							}

							availableBuffsBySpellID[spellID] = entry
							if overrideSpellID then availableBuffsBySpellID[overrideSpellID] = entry end
							table.insert(availableBuffs, entry)
						end
					end
				end
			end
		end
	end
end

function CooldownManagerUtils:MigrateReminderSelection(availableBuffsBySpellID)
	if next(availableBuffsBySpellID) == nil then return end
	local profile = self:GetProfile()
	local selected, layout = profile.selected, profile.layout
	local staleSpellIDs = {}
	for spellID in pairs(selected) do
		local reactiveFamily = self.GetForeverReactiveAbilityFamily(spellID)
		local isExactProc = (self.GetEnchantProcBySpellID and self.GetEnchantProcBySpellID(spellID) ~= nil) or (reactiveFamily and reactiveFamily.auraProc == true)
		local spellName = not isExactProc and GetSpellNameSafe(spellID) or nil
		local entry = availableBuffsBySpellID[spellID] or (spellName and availableBuffsByName[spellName])
		if entry and entry.spellID ~= spellID and not entry.enchantProc and not entry.auraProc then table.insert(staleSpellIDs, {spellID, entry.spellID}) end
	end

	for _, pair in ipairs(staleSpellIDs) do
		local oldSpellID, newSpellID = pair[1], pair[2]
		if layout[newSpellID] == nil and layout[oldSpellID] ~= nil then
			layout[newSpellID] = layout[oldSpellID]
			selected[newSpellID] = true
		end

		if type(profile.visibility) == "table" and profile.visibility[oldSpellID] ~= nil then
			if profile.visibility[newSpellID] == nil then profile.visibility[newSpellID] = profile.visibility[oldSpellID] end
			profile.visibility[oldSpellID] = nil
		end

		selected[oldSpellID] = nil
		layout[oldSpellID] = nil
		presenceCache[oldSpellID] = nil
		CooldownManagerUtils.reactivePresenceCache[oldSpellID] = nil
	end
end

function CooldownManagerUtils.AddForeverWarriorDebuffMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local _, class = UnitClass("player")
	if class ~= "WARRIOR" or not CooldownManagerUtils:IsForever() then return end
	for _, spellID in ipairs(CooldownManagerUtils.foreverWarriorDebuffs) do
		local mapping = {
			candidates = {spellID},
			seen = {[spellID] = true},
			targetDebuff = true
		}

		CooldownManagerUtils.AddKnownSpellRanks(spellID, mapping)
		for _, rankSpellID in ipairs(mapping.candidates) do
			knownAuraSpells[rankSpellID] = mapping
		end

		knownAuraSources[spellID] = spellID
		unlearnedAuraSources[spellID] = true
	end
end

CooldownManagerUtils.AMMO_SPELL_ID = 75
CooldownManagerUtils.AMMO_FALLBACK_ICON = 132382
CooldownManagerUtils.ammoCountCache = {}
function CooldownManagerUtils.InvalidateAmmoCache()
	CooldownManagerUtils.ammoCountCache.valid = false
end

function CooldownManagerUtils.GetAmmoSlot()
	if CooldownManagerUtils.cachedAmmoSlot ~= nil then return CooldownManagerUtils.cachedAmmoSlot or nil end
	if type(GetInventorySlotInfo) ~= "function" then return end
	local ok, slot = pcall(GetInventorySlotInfo, "AmmoSlot")
	if ok and type(slot) == "number" then
		CooldownManagerUtils.cachedAmmoSlot = slot
		return slot
	end
	CooldownManagerUtils.cachedAmmoSlot = false
end

function CooldownManagerUtils.UsesAmmo()
	return CooldownManagerUtils.GetPlayerClass() == "HUNTER" and CooldownManagerUtils.GetAmmoSlot() ~= nil
end

function CooldownManagerUtils.GetAmmoCount()
	local slot = CooldownManagerUtils.GetAmmoSlot()
	if not slot then return end
	local cache = CooldownManagerUtils.ammoCountCache
	local now = GetTime()
	if cache.valid and cache.time and now - cache.time < TIMING.GROUP_BUFF_REFRESH_INTERVAL then return cache.count, cache.iconID end
	local itemID = GetInventoryItemID("player", slot)
	local count, iconID
	if not itemID then
		count = 0
	else
		local getItemCount = C_Item and C_Item.GetItemCount or _G.GetItemCount
		local rawCount = type(getItemCount) == "function" and getItemCount(itemID) or GetInventoryItemCount("player", slot)
		count = tonumber(rawCount) or 0
		iconID = GetInventoryItemTexture("player", slot)
	end
	cache.count = count
	cache.iconID = iconID
	cache.time = now
	cache.valid = true
	return count, iconID
end

function CooldownManagerUtils.GetAmmoState(entry)
	local count, iconID = CooldownManagerUtils.GetAmmoCount()
	if not count then return end
	entry.ammoCount = count
	entry.iconID = iconID or CooldownManagerUtils.AMMO_FALLBACK_ICON
	return count > CooldownManagerUtils:GetAmmoWarningCount()
end

function CooldownManagerUtils.AddAmmoEntry(availableBuffs, availableBuffsBySpellID)
	if not CooldownManagerUtils.UsesAmmo() then return end
	local spellID = CooldownManagerUtils.AMMO_SPELL_ID
	if availableBuffsBySpellID[spellID] then return end
	local _, iconID = CooldownManagerUtils.GetAmmoCount()
	local entry = {
		spellID = spellID,
		name = CooldownManagerUtils:Trans("LID_AMMO"),
		iconID = iconID or CooldownManagerUtils.AMMO_FALLBACK_ICON,
		defaultCategory = "hidden",
		ammo = true,
		isLearned = true,
		candidates = {spellID}
	}

	availableBuffsBySpellID[spellID] = entry
	table.insert(availableBuffs, entry)
end

function CooldownManagerUtils:RefreshAvailableBuffs()
	if InCombatLockdown() then
		self.pendingSourceRefresh = true
		return
	end

	if not C_SpellBook or not C_SpellBook.GetSpellBookSkillLineInfo or not C_SpellBook.GetSpellBookItemInfo or not Enum or not Enum.SpellBookSpellBank or not Enum.SpellBookItemType then
		self.availableBuffs = {}
		self.availableBuffsBySpellID = {}
		return
	end

	local availableBuffs = {}
	local availableBuffsBySpellID = {}
	wipe(availableBuffsByName)
	weaponEnchantFallbackNames = nil
	self.spellBookSignature = CooldownManagerUtils.GetSpellBookSignature()
	self.classSpellCatalog = nil
	self.activeBuffEntries = nil
	self.InvalidateMinimapTrackingCache()
	self.InvalidateAmmoCache()
	self.InvalidateHealthstoneCache()
	LearnCurrentPlayerAuras()
	local knownAuraSpells, knownAuraSources, unlearnedAuraSources, learnedAuraSources = BuildKnownAuraSpellLookup()
	CooldownManagerUtils.AddForeverWarriorDebuffMappings(knownAuraSpells, knownAuraSources, unlearnedAuraSources)
	local skillLineEnum = Enum.SpellBookSkillLineIndex
	local generalLine = skillLineEnum and skillLineEnum.General or 1
	local numSkillLines = type(C_SpellBook.GetNumSpellBookSkillLines) == "function" and C_SpellBook.GetNumSpellBookSkillLines() or 3
	for skillLineIndex = 1, numSkillLines do
		if skillLineIndex ~= generalLine then AddSpellBookSkillLine(skillLineIndex, knownAuraSpells, availableBuffs, availableBuffsBySpellID) end
	end

	CooldownManagerUtils.AddUnlearnedTalentSpells(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	AddMinimapTrackingSpells(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local wellFedSpellID = GetReminderSpellInfo(19705) and 19705 or 1284617
	knownAuraSpells[wellFedSpellID] = {candidates = {wellFedSpellID}}
	AddAvailableSpell(wellFedSpellID, wellFedSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	local wellFedEntry = availableBuffsBySpellID[wellFedSpellID]
	if wellFedEntry then
		wellFedEntry.unifiedTooltip = true
		wellFedEntry.allVersions = true
	end
	local campfireSpellID = 1283391 -- Campfire Nearby
	if GetReminderSpellInfo(campfireSpellID) then
		knownAuraSpells[campfireSpellID] = knownAuraSpells[campfireSpellID] or {candidates = {campfireSpellID}}
		AddAvailableSpell(campfireSpellID, campfireSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	end
	CooldownManagerUtils.AddAmmoEntry(availableBuffs, availableBuffsBySpellID)
	CooldownManagerUtils.AddSoulstoneEntry(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	CooldownManagerUtils.AddHealthstoneEntry(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	if self:IsForever() then
		local censerSpellID = self.FOREVER_MAGICAL_AWARENESS
		if GetReminderSpellInfo(censerSpellID) then
			knownAuraSpells[censerSpellID] = knownAuraSpells[censerSpellID] or {candidates = {censerSpellID}}
			AddAvailableSpell(censerSpellID, censerSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
		end
		for _, foreverAuraSpellID in ipairs(self.FOREVER_ACTIVE_AURA_SUGGESTIONS) do
			knownAuraSpells[foreverAuraSpellID] = knownAuraSpells[foreverAuraSpellID] or {candidates = {foreverAuraSpellID}}
			AddAvailableSpell(foreverAuraSpellID, foreverAuraSpellID, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
			local foreverEntry = availableBuffsBySpellID[foreverAuraSpellID]
			if foreverEntry and foreverAuraSpellID == self.FOREVER_BOOSTED_REST then foreverEntry.harmful = true end
		end
	end
	AddKnownAuraSources(knownAuraSources, unlearnedAuraSources, learnedAuraSources, knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	CooldownManagerUtils.AddRetailProcAbilities(availableBuffs, availableBuffsBySpellID)
	if CooldownManagerUtils.AddOwnedEnchantProcEntries then CooldownManagerUtils.AddOwnedEnchantProcEntries(availableBuffs, availableBuffsBySpellID) end
	CooldownManagerUtils.AddCustomBuffSpells(knownAuraSpells, availableBuffs, availableBuffsBySpellID)
	table.sort(availableBuffs, function(left, right) return CooldownManagerUtils:GetEntryDisplayName(left) < CooldownManagerUtils:GetEntryDisplayName(right) end)
	self:MigrateReminderSelection(availableBuffsBySpellID)
	self.availableBuffs = availableBuffs
	self.availableBuffsBySpellID = availableBuffsBySpellID
	self.pendingSourceRefresh = nil
	if self.RefreshReminderSettings then self:RefreshReminderSettings() end
	self:UpdateReminderBar()
end

function CooldownManagerUtils:ScheduleAvailableBuffsRefresh()
	if self.sourceRefreshScheduled then return end
	self.sourceRefreshScheduled = true
	C_Timer.After(0, function()
		CooldownManagerUtils.sourceRefreshScheduled = nil
		CooldownManagerUtils:RefreshAvailableBuffs()
		if CooldownManagerUtils.pendingSourceRefresh then CooldownManagerUtils:ScheduleReminderUpdate() end
	end)
end

function CooldownManagerUtils.GetSpellBookSignature()
	if not C_SpellBook or not C_SpellBook.GetSpellBookSkillLineInfo or not C_SpellBook.GetSpellBookItemInfo or not Enum or not Enum.SpellBookSpellBank then return end
	local playerBank = Enum.SpellBookSpellBank.Player
	local numSkillLines = type(C_SpellBook.GetNumSpellBookSkillLines) == "function" and C_SpellBook.GetNumSpellBookSkillLines() or 3
	local hash, count = numSkillLines, 0
	for skillLineIndex = 1, numSkillLines do
		local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex)
		if skillLineInfo then
			local firstItem = skillLineInfo.itemIndexOffset + 1
			for itemIndex = firstItem, firstItem + skillLineInfo.numSpellBookItems - 1 do
				local itemInfo = C_SpellBook.GetSpellBookItemInfo(itemIndex, playerBank)
				if itemInfo then
					count = count + 1
					hash = (hash * 31 + (tonumber(itemInfo.itemType) or 0) * 7 + (tonumber(itemInfo.actionID) or 0)) % 2147483629
				end
			end
		end
	end

	return count .. ":" .. hash
end

function CooldownManagerUtils:OnSpellsChanged()
	if self.spellBookSignature == nil or self.spellBookSignature ~= CooldownManagerUtils.GetSpellBookSignature() then self:ScheduleAvailableBuffsRefresh() end
end

function CooldownManagerUtils:GetAvailableBuffs()
	return self.availableBuffs or {}
end

local function GetActiveEditModeLayout()
	if not C_EditMode or type(C_EditMode.GetLayouts) ~= "function" then return end
	local ok, layouts = pcall(C_EditMode.GetLayouts)
	if not ok or type(layouts) ~= "table" or type(layouts.activeLayout) ~= "number" then return end
	local presets = EditModePresetLayoutManager and EditModePresetLayoutManager.presetLayoutInfo
	local presetCount = type(presets) == "table" and #presets or (Enum.EditModePresetLayoutsMeta and Enum.EditModePresetLayoutsMeta.NumValues) or 2
	local presetType = Enum.EditModeLayoutType and Enum.EditModeLayoutType.Preset or 0
	if layouts.activeLayout <= presetCount then return "preset:" .. layouts.activeLayout, presetType end
	local layoutInfo = type(layouts.layouts) == "table" and layouts.layouts[layouts.activeLayout - presetCount]
	if type(layoutInfo) ~= "table" or type(layoutInfo.layoutName) ~= "string" then return end
	return tostring(layoutInfo.layoutType) .. ":" .. layoutInfo.layoutName, layoutInfo.layoutType
end

local function GetLayoutStore(layoutType)
	local characterType = Enum.EditModeLayoutType and Enum.EditModeLayoutType.Character or 2
	local root
	if layoutType == characterType then
		CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
		root = CooldownManagerUtilsDB
	else
		CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}
		root = CooldownManagerUtilsGlobalDB
	end

	root.editModeLayouts = root.editModeLayouts or {}
	return root.editModeLayouts
end

local function ResolveActiveLayoutData()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	local key, layoutType = GetActiveEditModeLayout()
	if not key then
		key = "default"
		layoutType = Enum.EditModeLayoutType and Enum.EditModeLayoutType.Character or 2
	end

	local store = GetLayoutStore(layoutType)
	local data = store[key]
	if type(data) ~= "table" then
		local template = activeLayoutData
		if not template and (CooldownManagerUtilsDB.position or CooldownManagerUtilsDB.reminderSettings) then
			template = {
				position = CooldownManagerUtilsDB.position,
				settings = CooldownManagerUtilsDB.reminderSettings
			}
		end

		data = {
			positions = {
				buff = template and (template.positions and template.positions.buff or template.position) and CopyTable(template.positions and template.positions.buff or template.position) or nil,
				ability = template and template.positions and template.positions.ability and CopyTable(template.positions.ability) or nil
			},
			barSettings = {
				buff = template and (template.barSettings and template.barSettings.buff or template.settings) and CopyTable(template.barSettings and template.barSettings.buff or template.settings) or {},
				ability = template and template.barSettings and template.barSettings.ability and CopyTable(template.barSettings.ability) or {}
			}
		}

		store[key] = data
		CooldownManagerUtilsDB.position = nil
		CooldownManagerUtilsDB.reminderSettings = nil
	end

	data.positions = type(data.positions) == "table" and data.positions or {
		buff = data.position
	}

	data.barSettings = type(data.barSettings) == "table" and data.barSettings or {
		buff = type(data.settings) == "table" and data.settings or {}
	}

	data.barSettings.buff = type(data.barSettings.buff) == "table" and data.barSettings.buff or {}
	data.barSettings.ability = type(data.barSettings.ability) == "table" and data.barSettings.ability or {}
	data.barSettings.expiring = type(data.barSettings.expiring) == "table" and data.barSettings.expiring or {}
	data.barSettings.active = type(data.barSettings.active) == "table" and data.barSettings.active or {}
	data.barSettings.bars = type(data.barSettings.bars) == "table" and data.barSettings.bars or {}
	data.position = nil
	data.settings = nil
	local changed = key ~= activeLayoutKey or data ~= activeLayoutData
	activeLayoutKey = key
	activeLayoutData = data
	return data, changed
end

local function GetActiveLayoutData()
	return activeLayoutData or ResolveActiveLayoutData()
end

local function RestorePosition(frame)
	local position = GetActiveLayoutData().positions[frame.reminderType]
	local defaultY = frame.reminderType == "ability" and DEFAULT_REMINDER_Y - 60 or frame.reminderType == "expiring" and DEFAULT_REMINDER_Y + 60 or frame.reminderType == "active" and DEFAULT_REMINDER_Y + 120 or frame.reminderType == "bars" and DEFAULT_REMINDER_Y + 200 or DEFAULT_REMINDER_Y
	frame:ClearAllPoints()
	if position then
		local relativeTo = position.relativeTo and _G[position.relativeTo] or UIParent
		if position.relativeSelection and relativeTo.Selection then
			frame.snapTarget = relativeTo
			relativeTo = relativeTo.Selection
		end

		frame:SetPoint(position.point or "CENTER", relativeTo, position.relativePoint or "CENTER", position.x or DEFAULT_REMINDER_X, position.y or defaultY)
	else
		frame:SetPoint("CENTER", UIParent, "CENTER", DEFAULT_REMINDER_X, defaultY)
	end
end

local function SavePosition(frame)
	local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
	local relativeName = relativeTo and relativeTo ~= UIParent and relativeTo:GetName() or nil
	local relativeSelection
	if frame.snapTarget and relativeTo == frame.snapTarget.Selection then
		relativeName = frame.snapTarget:GetName()
		relativeSelection = relativeName and true or nil
	end

	if relativeTo and relativeTo ~= UIParent and not relativeName then
		local centerX, centerY = frame:GetCenter()
		local parentCenterX, parentCenterY = UIParent:GetCenter()
		point = "CENTER"
		relativePoint = "CENTER"
		x = centerX - parentCenterX
		y = centerY - parentCenterY
	end

	GetActiveLayoutData().positions[frame.reminderType] = {
		point = point,
		relativeTo = relativeName,
		relativeSelection = relativeSelection,
		relativePoint = relativePoint,
		x = x,
		y = y
	}
end

local function GetReminderSettings(reminderType)
	local settings = GetActiveLayoutData().barSettings[reminderType or "buff"]
	for key, value in pairs(reminderSettingDefaults) do
		if settings[key] == nil then settings[key] = value end
	end

	settings.hideWhenInactive = nil
	settings.iconSize = math.min(math.max(settings.iconSize, ICON_SCALE_MIN), ICON_SCALE_MAX)
	return settings
end

local function ApplyReminderSettings(frame)
	local settings = GetReminderSettings(frame.reminderType)
	frame.orientationSetting = settings.orientation
	frame.iconDirection = settings.iconDirection
	frame.iconScale = settings.iconSize / 100
	frame.iconPadding = settings.iconPadding
	local fixedIconPositions = settings.fixedIconPositions == 1
	if frame.fixedIconPositions ~= fixedIconPositions then frame.auraContainerFilterDirty = true end
	frame.fixedIconPositions = fixedIconPositions
	frame.visibleSetting = settings.visibleSetting
	frame.showTimer = settings.showTimer == 1
	frame.showTooltips = settings.showTooltips == 1
	frame.showGlow = settings.showGlow == 1
	frame.checkGroupBuffs = settings.checkGroupBuffs == 1
	frame.combineWeaponItems = settings.combineWeaponItems == 1
	frame.cooldownDisplayTime = settings.cooldownDisplayTime
	frame.baseOpacity = settings.opacity / 100
	frame.visibilityRules = settings.visibilityRules
	frame:SetAlpha(frame.baseOpacity)
	CooldownManagerUtils:UpdateReminderBar()
	if reminderOptionsFrame and reminderOptionsFrame:IsShown() and reminderOptionsFrame.owner == frame and reminderOptionsFrame.Refresh then reminderOptionsFrame:Refresh() end
end

CooldownManagerUtils.GetReminderSettingsForType = GetReminderSettings
function CooldownManagerUtils.ApplyReminderSettingsForType(reminderType)
	local frame = CooldownManagerUtils.reminderFrames[reminderType]
	if frame then
		ApplyReminderSettings(frame)
	else
		CooldownManagerUtils:UpdateReminderBar()
	end
end

local function IsSnapEnabled()
	return not EditModeManagerFrame or EditModeManagerFrame.snapEnabled ~= false
end

local function GetUIParentScaleFactor(region)
	return region:GetEffectiveScale() / UIParent:GetEffectiveScale()
end

local function GetScaledSelectionSides(frame)
	local selection = frame and frame.Selection
	if not selection or not selection:IsShown() then return end
	local left, bottom, width, height = selection:GetRect()
	if not left then return end
	local factor = GetUIParentScaleFactor(selection)
	local sides = snapSidesCache[frame]
	if not sides then
		sides = {}
		snapSidesCache[frame] = sides
	end

	sides.left = left * factor
	sides.right = (left + width) * factor
	sides.bottom = bottom * factor
	sides.top = (bottom + height) * factor
	sides.centerX = (sides.left + sides.right) / 2
	sides.centerY = (sides.bottom + sides.top) / 2
	return sides
end

local function UpdateTopLevelParent()
	local left, bottom, width, height = UIParent:GetRect()
	topLevelParent.left = left
	topLevelParent.bottom = bottom
	topLevelParent.width = width
	topLevelParent.height = height
	topLevelParent.right = left + width
	topLevelParent.top = bottom + height
	topLevelParent.centerX, topLevelParent.centerY = UIParent:GetCenter()
end

local function IsRegionAnchoredTo(region, anchor, depth)
	if depth > 20 then return false end
	for index = 1, region:GetNumPoints() do
		local _, relativeTo = region:GetPoint(index)
		if not relativeTo then return false end
		if relativeTo == anchor then return true end
		local forbidden = relativeTo.IsForbidden and relativeTo:IsForbidden()
		if not forbidden and IsRegionAnchoredTo(relativeTo, anchor, depth + 1) then return true end
	end
	return false
end

local function IsMagneticTarget(frame, target)
	if target == frame then return false end
	local forbidden = target.IsForbidden and target:IsForbidden()
	if forbidden or not target:IsVisible() then return false end
	local excluded = snapExclusions[target]
	if excluded == nil then
		excluded = IsRegionAnchoredTo(target, frame, 0)
		snapExclusions[target] = excluded
	end
	return not excluded
end

local function GetGridLines(verticalLines)
	local gridLines = EditModeMagnetismManager and EditModeMagnetismManager.magneticGridLines
	if type(gridLines) ~= "table" then return end
	return verticalLines and gridLines.vertical or gridLines.horizontal
end

local function FindClosestGridLine(sides, verticalLines)
	local parent = topLevelParent
	local checkPoints
	if verticalLines then
		checkPoints = {{"LEFT", "LEFT", sides.left, parent.left}, {"RIGHT", "RIGHT", sides.right, parent.right}, {"CENTER", "CENTER", sides.centerX, parent.centerX}, {"LEFT", "CENTER", sides.left, parent.centerX}, {"RIGHT", "CENTER", sides.right, parent.centerX}}
	else
		checkPoints = {{"TOP", "TOP", sides.top, parent.top}, {"BOTTOM", "BOTTOM", sides.bottom, parent.bottom}, {"CENTER", "CENTER", sides.centerY, parent.centerY}, {"TOP", "CENTER", sides.top, parent.centerY}, {"BOTTOM", "CENTER", sides.bottom, parent.centerY}}
	end

	local closestDistance, closestPoint, closestRelativePoint
	local closestOffset = 0
	for _, checkPoint in ipairs(checkPoints) do
		local distance = math.abs(checkPoint[4] - checkPoint[3])
		if not closestDistance or distance < closestDistance then closestDistance, closestPoint, closestRelativePoint = distance, checkPoint[1], checkPoint[2] end
	end

	local gridLines = GetGridLines(verticalLines)
	if gridLines then
		for _, gridLineOffset in pairs(gridLines) do
			if type(gridLineOffset) == "number" then
				for index = 1, 3 do
					local checkPoint = checkPoints[index]
					local distance = math.abs(gridLineOffset - checkPoint[3])
					if distance < closestDistance then
						closestDistance, closestPoint, closestRelativePoint = distance, checkPoint[1], checkPoint[1]
						if closestPoint == "TOP" then
							closestOffset = gridLineOffset - parent.top
						elseif closestPoint == "RIGHT" then
							closestOffset = gridLineOffset - parent.right
						elseif closestPoint == "CENTER" then
							closestOffset = gridLineOffset - (verticalLines and parent.centerX or parent.centerY)
						else
							closestOffset = gridLineOffset
						end
					end
				end
			end
		end
	end
	return closestDistance, closestPoint, closestRelativePoint, closestOffset
end

local function CheckReplaceMagneticFrameInfo(current, target, sides, point, relativePoint, distance, offset, isHorizontal)
	local scaledDistance = distance * UIParent:GetEffectiveScale()
	if scaledDistance > SNAP.DISTANCE then return current end
	if not current or scaledDistance < current.distance then
		return {
			target = target,
			sides = sides,
			point = point,
			relativePoint = relativePoint,
			distance = scaledDistance,
			offset = offset,
			isHorizontal = isHorizontal
		}
	end
	return current
end

local function GetCornerPosition(sides, corner)
	local x = corner:find("LEFT") and sides.left or sides.right
	local y = corner:find("TOP") and sides.top or sides.bottom
	return x, y
end

local function GetCornerMagneticFrameInfo(sides, relativeInfo)
	if not relativeInfo then return end
	local relativeSides = relativeInfo.sides
	local closestPoint, closestRelativePoint, closestSqrDistance
	for _, point in ipairs(SNAP.CORNER_POINTS) do
		local x, y = GetCornerPosition(sides, point)
		for _, relativePoint in ipairs(SNAP.CORNER_POINTS) do
			if SNAP.DIAGONAL_CORNERS[point] ~= relativePoint then
				local relativeX, relativeY = GetCornerPosition(relativeSides, relativePoint)
				local sqrDistance = (x - relativeX) * (x - relativeX) + (y - relativeY) * (y - relativeY)
				if sqrDistance <= SNAP.CORNER_DISTANCE_SQ and (not closestSqrDistance or sqrDistance < closestSqrDistance) then closestPoint, closestRelativePoint, closestSqrDistance = point, relativePoint, sqrDistance end
			end
		end
	end

	if not closestSqrDistance then return end
	return {
		target = relativeInfo.target,
		sides = relativeSides,
		point = closestPoint,
		relativePoint = closestRelativePoint,
		distance = math.sqrt(closestSqrDistance),
		offset = 0,
		isHorizontal = relativeInfo.isHorizontal,
		isCornerSnap = true
	}
end

local function GetMagneticFrameInfos(frame)
	local sides = GetScaledSelectionSides(frame)
	if not sides then return end
	UpdateTopLevelParent()
	local distance, point, relativePoint, offset = FindClosestGridLine(sides, true)
	local horizontalInfo = CheckReplaceMagneticFrameInfo(nil, UIParent, nil, point, relativePoint, distance, offset, true)
	distance, point, relativePoint, offset = FindClosestGridLine(sides, false)
	local verticalInfo = CheckReplaceMagneticFrameInfo(nil, UIParent, nil, point, relativePoint, distance, offset, false)
	local horizontalCornerInfo, verticalCornerInfo
	for _, target in ipairs(snapTargets) do
		if IsMagneticTarget(frame, target) then
			local targetSides = GetScaledSelectionSides(target)
			if targetSides then
				local verticallyAligned = sides.top >= targetSides.bottom and sides.bottom <= targetSides.top
				local horizontallyAligned = sides.right >= targetSides.left and sides.left <= targetSides.right
				if verticallyAligned and (sides.right < targetSides.left or sides.left > targetSides.right) then
					if targetSides.right < sides.left then
						distance, point, relativePoint = sides.left - targetSides.right, "LEFT", "RIGHT"
					else
						distance, point, relativePoint = targetSides.left - sides.right, "RIGHT", "LEFT"
					end

					horizontalInfo = CheckReplaceMagneticFrameInfo(horizontalInfo, target, targetSides, point, relativePoint, distance, 0, true)
					horizontalCornerInfo = CheckReplaceMagneticFrameInfo(horizontalCornerInfo, target, targetSides, point, relativePoint, distance, 0, true)
				end

				if horizontallyAligned and (sides.bottom > targetSides.top or sides.top < targetSides.bottom) then
					if targetSides.bottom > sides.top then
						distance, point, relativePoint = targetSides.bottom - sides.top, "TOP", "BOTTOM"
					else
						distance, point, relativePoint = sides.bottom - targetSides.top, "BOTTOM", "TOP"
					end

					verticalInfo = CheckReplaceMagneticFrameInfo(verticalInfo, target, targetSides, point, relativePoint, distance, 0, false)
					verticalCornerInfo = CheckReplaceMagneticFrameInfo(verticalCornerInfo, target, targetSides, point, relativePoint, distance, 0, false)
				end
			end
		end
	end

	local horizontalCorner = GetCornerMagneticFrameInfo(sides, horizontalCornerInfo)
	local verticalCorner = GetCornerMagneticFrameInfo(sides, verticalCornerInfo)
	if horizontalCorner and (not verticalCorner or horizontalCorner.distance < verticalCorner.distance) then
		return {horizontalCorner}
	elseif verticalCorner then
		return {verticalCorner}
	elseif horizontalInfo and horizontalInfo.target == UIParent and verticalInfo and verticalInfo.target == UIParent then
		return {horizontalInfo, verticalInfo}
	elseif horizontalInfo and (not verticalInfo or horizontalInfo.distance < verticalInfo.distance) then
		return {horizontalInfo}
	elseif verticalInfo then
		return {verticalInfo}
	end
end

local function GetPreviewLineAnchors(info)
	local relativePoint = info.relativePoint
	if relativePoint:find("CENTER") then return {info.isHorizontal and "CenterVertical" or "CenterHorizontal"} end
	local anchors = {}
	if relativePoint:find("TOP") then table.insert(anchors, "Top") end
	if relativePoint:find("BOTTOM") then table.insert(anchors, "Bottom") end
	if relativePoint:find("LEFT") then table.insert(anchors, "Left") end
	if relativePoint:find("RIGHT") then table.insert(anchors, "Right") end
	return anchors
end

local function SetupPreviewLine(line, info, lineAnchor)
	local parent = topLevelParent
	local offsetX, offsetY = 0, 0
	if info.target == UIParent then
		if lineAnchor == "CenterHorizontal" then
			offsetY = info.offset
		elseif lineAnchor == "CenterVertical" then
			offsetX = info.offset
		elseif lineAnchor == "Top" then
			offsetY = parent.height + info.offset - parent.centerY
		elseif lineAnchor == "Bottom" then
			offsetY = info.offset - parent.centerY
		elseif lineAnchor == "Right" then
			offsetX = parent.width + info.offset - parent.centerX
		else
			offsetX = info.offset - parent.centerX
		end
	else
		local sides = info.sides
		if lineAnchor == "Top" then
			offsetY = sides.top - parent.centerY
		elseif lineAnchor == "Bottom" then
			offsetY = sides.bottom - parent.centerY
		elseif lineAnchor == "CenterHorizontal" then
			offsetY = sides.centerY - parent.centerY
		elseif lineAnchor == "Left" then
			offsetX = sides.left - parent.centerX
		elseif lineAnchor == "Right" then
			offsetX = sides.right - parent.centerX
		else
			offsetX = sides.centerX - parent.centerX
		end
	end

	line:ClearAllPoints()
	if lineAnchor == "Top" or lineAnchor == "Bottom" or lineAnchor == "CenterHorizontal" then
		line:SetStartPoint("LEFT", UIParent, offsetX, offsetY)
		line:SetEndPoint("RIGHT", UIParent, offsetX, offsetY)
	else
		line:SetStartPoint("TOP", UIParent, offsetX, offsetY)
		line:SetEndPoint("BOTTOM", UIParent, offsetX, offsetY)
	end

	line:SetThickness(PixelUtil.GetNearestPixelSize(SNAP.LINE_WIDTH, line:GetEffectiveScale(), SNAP.LINE_WIDTH))
	line:Show()
end

local function GetSnapPreviewFrame()
	if snapPreviewFrame then return snapPreviewFrame end
	local preview = CreateFrame("Frame", nil, UIParent)
	preview:SetPoint("TOPLEFT", UIParent)
	preview:SetPoint("BOTTOMRIGHT", UIParent)
	preview:SetFrameStrata("HIGH")
	preview:EnableMouse(false)
	preview.Lines = {}
	preview:Hide()
	snapPreviewFrame = preview
	return preview
end

local function UpdateSnapPreview(frame)
	local preview = GetSnapPreviewFrame()
	local infos = IsSnapEnabled() and GetMagneticFrameInfos(frame)
	local count = 0
	if infos then
		for _, info in ipairs(infos) do
			for _, lineAnchor in ipairs(GetPreviewLineAnchors(info)) do
				count = count + 1
				local line = preview.Lines[count]
				if not line then
					line = preview:CreateLine()
					line:SetColorTexture(1, 0, 0, 1)
					preview.Lines[count] = line
				end

				SetupPreviewLine(line, info, lineAnchor)
			end
		end
	end

	for index = count + 1, #preview.Lines do
		preview.Lines[index]:Hide()
	end

	preview:SetShown(count > 0)
end

local function HideSnapPreview()
	if snapPreviewFrame then snapPreviewFrame:Hide() end
end

local function GetSelectionPadding(point, forYOffset, factor)
	if forYOffset then
		if point:find("TOP") then return SNAP.SELECTION_PADDING * factor end
		if point:find("BOTTOM") then return -SNAP.SELECTION_PADDING * factor end
	else
		if point:find("LEFT") then return -SNAP.SELECTION_PADDING * factor end
		if point:find("RIGHT") then return SNAP.SELECTION_PADDING * factor end
	end
	return 0
end

local function GetCombinedSelectionOffset(frame, info, forYOffset)
	local factor = GetUIParentScaleFactor(frame)
	local offset = info.offset - GetSelectionPadding(info.point, forYOffset, factor)
	if info.target ~= UIParent then offset = offset + GetSelectionPadding(info.relativePoint, forYOffset, GetUIParentScaleFactor(info.target.Selection)) end
	return offset / factor
end

local function GetCombinedCenterOffset(frame, relativeRegion)
	local factor = GetUIParentScaleFactor(frame)
	local relativeFactor = GetUIParentScaleFactor(relativeRegion)
	local centerX, centerY = frame:GetCenter()
	local relativeX, relativeY = relativeRegion:GetCenter()
	return (centerX * factor - relativeX * relativeFactor) / factor, (centerY * factor - relativeY * relativeFactor) / factor
end

local function SnapToMagneticFrame(frame, info)
	local relativeRegion = info.target == UIParent and UIParent or info.target.Selection
	local offsetX, offsetY
	if info.isCornerSnap then
		offsetX = GetCombinedSelectionOffset(frame, info, false)
		offsetY = GetCombinedSelectionOffset(frame, info, true)
	else
		offsetX, offsetY = GetCombinedCenterOffset(frame, relativeRegion)
		if info.isHorizontal then
			offsetX = GetCombinedSelectionOffset(frame, info, false)
		else
			offsetY = GetCombinedSelectionOffset(frame, info, true)
		end
	end

	frame:ClearAllPoints()
	frame:SetPoint(info.point, relativeRegion, info.relativePoint, offsetX, offsetY)
	frame.snapTarget = info.target ~= UIParent and info.target or nil
end

local function ApplyMagnetism(frame)
	if not IsSnapEnabled() then return end
	local infos = GetMagneticFrameInfos(frame)
	if not infos then return end
	for _, info in ipairs(infos) do
		SnapToMagneticFrame(frame, info)
	end
end

local function AddSnapTarget(target)
	if not target or target.isDragging or snapTargetLookup[target] then return end
	local forbidden = target.IsForbidden and target:IsForbidden()
	if forbidden or type(target.Selection) ~= "table" or not target.Selection.ShowHighlighted then return end
	snapTargetLookup[target] = true
	table.insert(snapTargets, target)
end

local function StopSnapTargetScan()
	if snapScanFrame then snapScanFrame:SetScript("OnUpdate", nil) end
	snapScanCursor = nil
end

local function RefreshSnapTargets()
	StopSnapTargetScan()
	wipe(snapTargets)
	wipe(snapTargetLookup)
	local children = {UIParent:GetChildren()}
	for _, target in ipairs(children) do
		AddSnapTarget(target)
	end

	if type(EnumerateFrames) ~= "function" then return end
	if not snapScanFrame then snapScanFrame = CreateFrame("Frame") end
	snapScanCursor = nil
	snapScanFrame:SetScript("OnUpdate", function(self)
		local started = debugprofilestop()
		repeat
			snapScanCursor = EnumerateFrames(snapScanCursor)
			if not snapScanCursor then
				self:SetScript("OnUpdate", nil)
				return
			end

			AddSnapTarget(snapScanCursor)
		until debugprofilestop() - started >= 1.5
	end)

	for _ = 1, 50 do
		snapScanCursor = EnumerateFrames(snapScanCursor)
		if not snapScanCursor then
			StopSnapTargetScan()
			break
		end

		AddSnapTarget(snapScanCursor)
	end
end

local function CreateSettingLabel(parent, text)
	local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightMedium")
	label:SetPoint("LEFT")
	label:SetSize(100, 32)
	label:SetJustifyH("LEFT")
	label:SetText(text)
	return label
end

local function CreateDropdownSetting(parent, layoutIndex, labelText, key, values, getText)
	local row = CreateFrame("Frame", nil, parent, "ResizeLayoutFrame")
	row.fixedHeight = 32
	row.layoutIndex = layoutIndex
	row.Label = CreateSettingLabel(row, labelText)
	row.Dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
	row.Dropdown:SetPoint("LEFT", row.Label, "RIGHT", 5, 0)
	row.Dropdown:SetSize(225, 30)
	row.Dropdown:SetupMenu(function(_, rootDescription)
		for _, value in ipairs(values) do
			rootDescription:CreateRadio(getText(value), function(option)
				local owner = parent:GetParent().owner
				return owner and GetReminderSettings(owner.reminderType)[key] == option
			end, function(option)
				local panel = parent:GetParent()
				GetReminderSettings(panel.owner.reminderType)[key] = option
				if panel.RevertChanges then panel.RevertChanges:SetEnabled(true) end
				ApplyReminderSettings(panel.owner)
			end, value)
		end
	end)

	row.Refresh = function(self) self.Dropdown:GenerateMenu() end
	row:Show()
	return row
end

local function CreateSliderSetting(parent, layoutIndex, labelText, key, minimum, maximum, step, suffix, optionKey, tooltipText)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(343, 32)
	row.layoutIndex = layoutIndex
	row.Label = CreateSettingLabel(row, labelText)
	row.Slider = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
	row.Slider:SetPoint("LEFT", row.Label, "RIGHT", 5, 0)
	row.Slider:SetSize(200, 32)
	row.Slider.MinText:Hide()
	row.Slider.MaxText:Hide()
	if tooltipText then
		local function ShowTooltip(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(labelText)
			GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
			GameTooltip:Show()
		end
		row:EnableMouse(true)
		row:HookScript("OnEnter", ShowTooltip)
		row:HookScript("OnLeave", function() GameTooltip:Hide() end)
		row.Slider:HookScript("OnEnter", ShowTooltip)
		row.Slider:HookScript("OnLeave", function() GameTooltip:Hide() end)
		if row.Slider.Slider then
			row.Slider.Slider:HookScript("OnEnter", ShowTooltip)
			row.Slider.Slider:HookScript("OnLeave", function() GameTooltip:Hide() end)
		end
	end
	local formatter = function(value) return value .. suffix end
	local formatters = {
		[MinimalSliderWithSteppersMixin.Label.Right] = CreateMinimalSliderFormatter(MinimalSliderWithSteppersMixin.Label.Right, formatter)
	}

	local steps = (maximum - minimum) / step
	row.Slider:Init(optionKey and CooldownManagerUtils:GetOption(optionKey) or reminderSettingDefaults[key], minimum, maximum, steps, formatters)
	row.cbrHandles = EventUtil.CreateCallbackHandleContainer()
	row.cbrHandles:RegisterCallback(row.Slider, MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(self, value)
		if self.refreshing then return end
		local panel = parent:GetParent()
		local rounded = math.floor(value / step + 0.5) * step
		if optionKey then
			CooldownManagerUtils:GetOptions()[optionKey] = rounded
		else
			GetReminderSettings(panel.owner.reminderType)[key] = rounded
		end
		if panel.RevertChanges then panel.RevertChanges:SetEnabled(true) end
		ApplyReminderSettings(panel.owner)
		if optionKey then CooldownManagerUtils:ScheduleReminderUpdate() end
	end, row)

	row.Refresh = function(self)
		self.refreshing = true
		local owner = parent:GetParent().owner
		if optionKey == "AMMOWARNINGCOUNT" then
			self:SetShown((owner.reminderType == "buff" or owner.reminderType == "expiring") and CooldownManagerUtils.UsesAmmo())
		else
			self:SetShown((not optionKey or owner.reminderType == "expiring") and not ((owner.reminderType == "active" or owner.reminderType == "bars") and key == "cooldownDisplayTime"))
		end
		self.Slider:SetValue(optionKey and CooldownManagerUtils:GetOption(optionKey) or GetReminderSettings(owner.reminderType)[key])
		self.refreshing = nil
	end

	row:Show()
	return row
end

local function CreateCheckboxSetting(parent, layoutIndex, labelText, key)
	local row = CreateFrame("Frame", nil, parent, "ResizeLayoutFrame")
	row.fixedHeight = 32
	row.widthPadding = -5
	row.layoutIndex = layoutIndex
	row.Button = CreateFrame("CheckButton", nil, row)
	row.Button:SetPoint("LEFT", -5, 0)
	row.Button:SetSize(32, 32)
	row.Button:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	row.Button:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	row.Button:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	row.Button:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	row.Button:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
	row.Label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightMedium")
	row.Label:SetPoint("LEFT", row.Button, "RIGHT", 5, 0)
	row.Label:SetSize(300, 32)
	row.Label:SetJustifyH("LEFT")
	row.Label:SetText(labelText)
	row.Button:SetScript("OnClick", function(self)
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
		local panel = parent:GetParent()
		GetReminderSettings(panel.owner.reminderType)[key] = self:GetChecked() and 1 or 0
		if panel.RevertChanges then panel.RevertChanges:SetEnabled(true) end
		ApplyReminderSettings(panel.owner)
	end)

	row.Refresh = function(self)
		local owner = parent:GetParent().owner
		local iconOnly = key == "showGlow" or key == "checkGroupBuffs"
		self:SetShown(not (iconOnly and (owner.reminderType == "active" or owner.reminderType == "bars")) and not (key == "fixedIconPositions" and owner.reminderType == "bars") and (key ~= "combineWeaponItems" or owner.reminderType == "buff" or owner.reminderType == "expiring"))
		self.Button:SetChecked(GetReminderSettings(owner.reminderType)[key] == 1)
	end

	row:Show()
	return row
end

local function CreateReminderOptionsFrame(owner)
	if reminderOptionsFrame then
		reminderOptionsFrame.owner = owner
		return reminderOptionsFrame
	end

	local panel = CreateFrame("Frame", "CooldownManagerUtilsReminderOptions", UIParent, "ResizeLayoutFrame")
	panel:SetSize(300, 350)
	panel:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -250, 250)
	panel:SetFrameStrata("DIALOG")
	panel:SetFrameLevel(200)
	panel.widthPadding = 40
	panel.heightPadding = 40
	panel:SetClampedToScreen(true)
	panel:EnableMouse(true)
	panel:SetMovable(true)
	panel:SetDontSavePosition(true)
	panel:RegisterForDrag("LeftButton")
	panel:SetScript("OnDragStart", panel.StartMoving)
	panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
	panel.Border = CreateFrame("Frame", nil, panel, "DialogBorderTranslucentTemplate")
	panel.Border.ignoreInLayout = true
	panel.Title = panel:CreateFontString(nil, nil, "GameFontHighlightLarge")
	panel.Title:SetPoint("TOP", 0, -15)
	panel.owner = owner
	panel.Close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
	panel.Close:SetPoint("TOPRIGHT")
	panel.Close.ignoreInLayout = true
	panel.Close:SetScript("OnClick", function() panel:Hide() end)
	panel.Settings = CreateFrame("Frame", nil, panel, "VerticalLayoutFrame")
	panel.Settings:SetPoint("TOP", panel.Title, "BOTTOM", 0, -12)
	panel.Settings.spacing = 2
	panel.controls = {}
	local orientationValues = {0, 1}
	local directionValues = {0, 1}
	local visibilityValues = {0, 1, 3, 2}
	local function OrientationText(value)
		return value == 0 and (_G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ORIENTATION_HORIZONTAL or HORIZONTAL or "Horizontal") or (_G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ORIENTATION_VERTICAL or VERTICAL or "Vertical")
	end

	local function DirectionText(value)
		local vertical = GetReminderSettings(panel.owner.reminderType).orientation == 1
		if vertical then return value == 0 and (_G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_DIRECTION_DOWN or "Down") or (_G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_DIRECTION_UP or "Up") end
		return value == 0 and (_G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_DIRECTION_LEFT or "Left") or (_G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_DIRECTION_RIGHT or "Right")
	end

	local function VisibilityText(value)
		if value == 1 then return _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_VISIBLE_SETTING_IN_COMBAT or "In combat" end
		if value == 3 then return CooldownManagerUtils:Trans("LID_VISIBILITY_OUT_OF_COMBAT") end
		if value == 2 then return _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_VISIBLE_SETTING_HIDDEN or HIDDEN or "Hidden" end
		return _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_VISIBLE_SETTING_ALWAYS or ALWAYS or "Always"
	end

	local function CreateVisibilityRulesSetting(parent, layoutIndex)
		local row = CreateFrame("Frame", nil, parent, "ResizeLayoutFrame")
		row.fixedHeight = 32
		row.layoutIndex = layoutIndex
		row.Label = CreateSettingLabel(row, CooldownManagerUtils:Trans("LID_VISIBILITY_RULES"))
		row.Dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
		row.Dropdown:SetPoint("LEFT", row.Label, "RIGHT", 5, 0)
		row.Dropdown:SetSize(225, 30)
		row.Dropdown:SetSelectionText(function()
			local currentOwner = panel.owner
			local rules = currentOwner and CooldownManagerUtils:GetBarVisibilityRules(currentOwner.reminderType)
			return CooldownManagerUtils.FormatVisibilitySummary(rules, true) or CooldownManagerUtils:Trans("LID_VISIBILITY_NONE")
		end)
		row.Dropdown:SetupMenu(function(_, rootDescription)
			local currentOwner = panel.owner
			if not currentOwner or not CooldownManagerUtils.BuildVisibilityMenu then return end
			local reminderType = currentOwner.reminderType
			CooldownManagerUtils.BuildVisibilityMenu(rootDescription, {
				getRules = function() return CooldownManagerUtils:GetBarVisibilityRules(reminderType) end,
				setRule = function(condKey, value)
					CooldownManagerUtils:SetBarVisibilityRule(reminderType, condKey, value)
					if panel.RevertChanges then panel.RevertChanges:SetEnabled(true) end
					row.Dropdown:UpdateText()
				end,
				setRules = function(rules)
					CooldownManagerUtils:SetBarVisibilityRules(reminderType, rules)
					if panel.RevertChanges then panel.RevertChanges:SetEnabled(true) end
					row.Dropdown:UpdateText()
				end
			})
		end)
		row.Refresh = function(self)
			self.Label:SetText(CooldownManagerUtils:Trans("LID_VISIBILITY_RULES"))
			self.Dropdown:GenerateMenu()
			if self.Dropdown.UpdateText then self.Dropdown:UpdateText() end
		end
		row:Show()
		return row
	end

	local labels = {
		orientation = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ORIENTATION or "Orientation",
		direction = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_DIRECTION or "Icon direction",
		size = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_SIZE or "Icon size",
		padding = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_ICON_PADDING or "Icon padding",
		opacity = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_OPACITY or OPACITY or "Opacity",
		visibility = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_VISIBLE_SETTING or "Visibility",
		showTimer = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_SHOW_TIMER or "Show timer",
		showTooltips = _G.HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_SHOW_TOOLTIPS or "Show tooltips"
	}

	table.insert(panel.controls, CreateDropdownSetting(panel.Settings, 1, labels.orientation, "orientation", orientationValues, OrientationText))
	table.insert(panel.controls, CreateDropdownSetting(panel.Settings, 2, labels.direction, "iconDirection", directionValues, DirectionText))
	table.insert(panel.controls, CreateSliderSetting(panel.Settings, 3, labels.size, "iconSize", ICON_SCALE_MIN, ICON_SCALE_MAX, 10, "%"))
	table.insert(panel.controls, CreateSliderSetting(panel.Settings, 4, labels.padding, "iconPadding", 0, 14, 1, ""))
	table.insert(panel.controls, CreateSliderSetting(panel.Settings, 5, labels.opacity, "opacity", 10, 100, 1, "%"))
	table.insert(panel.controls, CreateDropdownSetting(panel.Settings, 6, labels.visibility, "visibleSetting", visibilityValues, VisibilityText))
	table.insert(panel.controls, CreateVisibilityRulesSetting(panel.Settings, 7))
	table.insert(panel.controls, CreateCheckboxSetting(panel.Settings, 8, labels.showTimer, "showTimer"))
	table.insert(panel.controls, CreateSliderSetting(panel.Settings, 9, CooldownManagerUtils:Trans("LID_COOLDOWN_DISPLAY_TIME"), "cooldownDisplayTime", 0, 60, 1, "", nil, CooldownManagerUtils:Trans("LID_COOLDOWN_DISPLAY_TIME_TOOLTIP")))
	table.insert(panel.controls, CreateCheckboxSetting(panel.Settings, 10, labels.showTooltips, "showTooltips"))
	table.insert(panel.controls, CreateCheckboxSetting(panel.Settings, 11, CooldownManagerUtils:Trans("LID_BUFFREMINDERS_SHOW_GLOW"), "showGlow"))
	table.insert(panel.controls, CreateCheckboxSetting(panel.Settings, 12, CooldownManagerUtils:Trans("LID_BUFFREMINDERS_CHECK_GROUP_BUFFS"), "checkGroupBuffs"))
	table.insert(panel.controls, CreateSliderSetting(panel.Settings, 13, CooldownManagerUtils:Trans("LID_EXPIRYWARNINGTIME"), "expiryWarningTime", 1, 60, 1, "", "EXPIRYWARNINGTIME", CooldownManagerUtils:Trans("LID_EXPIRYWARNINGTIME_TOOLTIP")))
	table.insert(panel.controls, CreateCheckboxSetting(panel.Settings, 14, CooldownManagerUtils:Trans("LID_FIXED_ICON_POSITIONS"), "fixedIconPositions"))
	table.insert(panel.controls, CreateSliderSetting(panel.Settings, 15, CooldownManagerUtils:Trans("LID_AMMOWARNINGCOUNT"), "ammoWarningCount", 0, 1000, 10, "", "AMMOWARNINGCOUNT", CooldownManagerUtils:Trans("LID_AMMOWARNINGCOUNT_TOOLTIP")))
	table.insert(panel.controls, CreateCheckboxSetting(panel.Settings, 16, CooldownManagerUtils:Trans("LID_COMBINE_WEAPON_ITEMS"), "combineWeaponItems"))
	panel.Buttons = CreateFrame("Frame", nil, panel, "VerticalLayoutFrame")
	panel.Buttons:SetPoint("TOP", panel.Settings, "BOTTOM", 0, -12)
	panel.Buttons.spacing = 2
	panel.RevertChanges = CreateFrame("Button", nil, panel.Buttons, "EditModeSystemSettingsDialogButtonTemplate")
	panel.RevertChanges.layoutIndex = 1
	panel.RevertChanges:SetText(_G.HUD_EDIT_MODE_REVERT_CHANGES or "Änderungen verwerfen")
	panel.RevertChanges:SetEnabled(false)
	panel.RevertChanges:SetScript("OnClick", function(self)
		if not panel.originalSettings then return end
		local settings = GetReminderSettings(panel.owner.reminderType)
		wipe(settings)
		for key, value in pairs(panel.originalSettings) do
			settings[key] = type(value) == "table" and CopyTable(value) or value
		end

		if panel.owner.reminderType == "expiring" then CooldownManagerUtils:GetOptions().EXPIRYWARNINGTIME = panel.originalExpiryWarningTime end
		CooldownManagerUtils:GetOptions().AMMOWARNINGCOUNT = panel.originalAmmoWarningCount
		self:SetEnabled(false)
		ApplyReminderSettings(panel.owner)
	end)

	panel.Divider = panel.Buttons:CreateTexture(nil, "ARTWORK")
	panel.Divider:SetSize(330, 16)
	panel.Divider:SetTexture("Interface\\FriendsFrame\\UI-FriendsFrame-OnlineDivider")
	panel.Divider.layoutIndex = 2
	panel.Reset = CreateFrame("Button", nil, panel.Buttons, "EditModeSystemSettingsDialogExtraButtonTemplate")
	panel.Reset.layoutIndex = 3
	panel.Reset:SetText(_G.HUD_EDIT_MODE_RESET_POSITION or RESET_POSITION or "Reset position")
	panel.Reset:SetScript("OnClick", function()
		local frame = panel.owner
		frame.snapTarget = nil
		GetActiveLayoutData().positions[frame.reminderType] = nil
		RestorePosition(frame)
	end)

	panel.EditModeClose = CreateFrame("Button", "CooldownManagerUtilsEditModeClose", UIParent, "InsecureActionButtonTemplate")
	panel.EditModeClose:Hide()
	panel.EditModeClose:SetAttribute("useOnKeyDown", false)
	panel.EditModeClose:SetAttribute("type", "click")
	panel.EditModeClose:SetAttribute("clickbutton", EditModeManagerFrame and EditModeManagerFrame.CloseButton)
	panel.CooldownSettings = CreateFrame("Button", nil, panel.Buttons, "EditModeSystemSettingsDialogExtraButtonTemplate, InsecureActionButtonTemplate")
	panel.CooldownSettings.layoutIndex = 4
	panel.CooldownSettings:SetText(_G.HUD_EDIT_MODE_COOLDOWN_VIEWER_SETTINGS or "Cooldown Settings")
	panel.CooldownSettings:RegisterForClicks("LeftButtonUp")
	panel.CooldownSettings:SetAttribute("useOnKeyDown", false)
	panel.CooldownSettings:SetAttribute("type", "macro")
	if _G.SLASH_COOLDOWNMANAGER1 then
		panel.CooldownSettings:SetAttribute("macrotext", (_G.SLASH_CLICK1 or "/click") .. " CooldownManagerUtilsEditModeClose\n" .. _G.SLASH_COOLDOWNMANAGER1)
	else
		panel.CooldownSettings:SetEnabled(false)
	end

	panel.CooldownSettings:SetScript("PostClick", function()
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
		CooldownManagerUtils:ShowReminderSettingsTab(panel.owner.reminderType)
	end)

	panel.Refresh = function(self)
		for _, control in ipairs(self.controls) do
			control:Refresh()
		end

		if self:IsShown() then self:Layout() end
	end

	panel:SetScript("OnShow", function(self)
		self.Title:SetText(CooldownManagerUtils:Trans(self.owner.labelKey))
		self.originalSettings = CopyTable(GetReminderSettings(self.owner.reminderType))

		self.originalExpiryWarningTime = CooldownManagerUtils:GetOption("EXPIRYWARNINGTIME")
		self.originalAmmoWarningCount = CooldownManagerUtils:GetOptions().AMMOWARNINGCOUNT
		self.RevertChanges:SetEnabled(false)
		self:Refresh()
		self:Layout()
	end)

	panel:Hide()
	panel:SetScript("OnHide", function() if editModeActive and panel.owner and panel.owner.Selection then panel.owner:HighlightSystem() end end)
	panel:SetScript("OnUpdate", function(self)
		local dialog = EditModeSystemSettingsDialog
		local attached = dialog and dialog:IsShown() and dialog.attachedToSystem or nil
		if attached and attached ~= self.blizzardDialogSystem then
			self:Hide()
			return
		end

		self.blizzardDialogSystem = attached
	end)

	panel.AvoidBlizzardDialog = function(self)
		local dialog = EditModeSystemSettingsDialog
		if not dialog or not dialog:IsShown() then return end
		local dLeft, dBottom, dWidth, dHeight = dialog:GetRect()
		local pLeft, pBottom, pWidth, pHeight = self:GetRect()
		if not dLeft or not pLeft then return end
		local ratio = dialog:GetEffectiveScale() / self:GetEffectiveScale()
		dLeft, dBottom, dWidth, dHeight = dLeft * ratio, dBottom * ratio, dWidth * ratio, dHeight * ratio
		if pLeft >= dLeft + dWidth or pLeft + pWidth <= dLeft or pBottom >= dBottom + dHeight or pBottom + pHeight <= dBottom then return end
		local parentTop = UIParent:GetTop() * UIParent:GetEffectiveScale() / self:GetEffectiveScale()
		self:ClearAllPoints()
		if dBottom + dHeight + pHeight <= parentTop then
			self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", dLeft, dBottom + dHeight)
		else
			self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", dLeft, dBottom)
		end
	end

	panel.ShowFor = function(self)
		local dialog = EditModeSystemSettingsDialog
		self.blizzardDialogSystem = dialog and dialog:IsShown() and dialog.attachedToSystem or nil
		if not self:IsShown() then self:Show() end
		if InCombatLockdown() then self:AvoidBlizzardDialog() end
	end

	reminderOptionsFrame = panel
	return panel
end

local function IsNativeSelectionAvailable()
	return EditModeSystemSelectionMixin ~= nil
end

local function SetupAddonEditModeFrame(frame)
	frame:SetMovable(true)
	frame.Selection = CreateFrame("Frame", nil, frame, "EditModeSystemSelectionTemplate")
	frame.Selection:SetAllPoints()
	frame.Selection:SetSystem(frame)
	frame.Selection:Hide()
	frame.GetSystemName = function(self) return CooldownManagerUtils:Trans(self.labelKey) end
	frame.HighlightSystem = function(self)
		self.Selection:ShowHighlighted()
		self.isSelected = false
	end

	frame.SelectSystem = function(self)
		if reminderOptionsFrame and reminderOptionsFrame:IsShown() and reminderOptionsFrame.owner ~= self then reminderOptionsFrame:Hide() end
		self.Selection:ShowSelected()
		self.isSelected = true
		CreateReminderOptionsFrame(self):ShowFor()
	end

	frame.ClearHighlight = function(self)
		self.Selection:Hide()
		self.isSelected = false
	end

	frame.OnDragStart = function(self)
		if not self.isSelected then return end
		self.snapTarget = nil
		wipe(snapExclusions)
		self:StartMoving()
		self.isDragging = true
		self:SetScript("OnUpdate", UpdateSnapPreview)
	end

	frame.OnDragStop = function(self)
		if not self.isDragging then return end
		self:SetScript("OnUpdate", nil)
		HideSnapPreview()
		self:StopMovingOrSizing()
		self.isDragging = false
		ApplyMagnetism(self)
		SavePosition(self)
	end

	frame.Selection:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then frame:SelectSystem() end end)
	if EditModeSystemSettingsDialog and EditModeSystemSettingsDialog.CloseButton then
		local clicker = CreateFrame("Button", nil, frame.Selection, "InsecureActionButtonTemplate")
		clicker:SetAllPoints()
		clicker:RegisterForClicks("LeftButtonUp")
		clicker:RegisterForDrag("LeftButton")
		clicker:SetAttribute("useOnKeyDown", false)
		clicker:SetAttribute("type", "click")
		clicker:SetAttribute("clickbutton", EditModeSystemSettingsDialog.CloseButton)
		clicker:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then frame:SelectSystem() end end)
		clicker:SetScript("OnDragStart", function() frame:OnDragStart() end)
		clicker:SetScript("OnDragStop", function() frame:OnDragStop() end)
		clicker:SetScript("OnEnter", function() frame.Selection:OnEnter() end)
		clicker:SetScript("OnLeave", function() frame.Selection:OnLeave() end)
		frame.Selection.Clicker = clicker
	end

	RestorePosition(frame)
	ApplyReminderSettings(frame)
end

CooldownManagerUtils.COOLDOWN_TEXT_FONT_NAME = "CooldownManagerUtilsCooldownFont"
CooldownManagerUtils.COUNT_TEXT_FONT_NAME = "CooldownManagerUtilsCountFont"

function CooldownManagerUtils.GetBaseCountdownFontInfo()
	local info = CooldownManagerUtils.baseCountdownFontInfo
	if info then return info.path, info.size, info.flags, info.source end
	local source = _G[ICON_COUNTDOWN_FONT] or _G.NumberFontNormal
	local path, size, flags
	if source and type(source.GetFont) == "function" then path, size, flags = source:GetFont() end
	if type(path) ~= "string" or path == "" then path = "Fonts\\FRIZQT__.TTF" end
	if type(size) ~= "number" or size <= 0 then size = 20 end
	if type(flags) ~= "string" then flags = "OUTLINE" end
	CooldownManagerUtils.baseCountdownFontInfo = {
		path = path,
		size = size,
		flags = flags,
		source = source
	}
	return path, size, flags, source
end

function CooldownManagerUtils.EnsureTextFonts()
	local path, baseSize, flags, source = CooldownManagerUtils.GetBaseCountdownFontInfo()
	local cooldownScale = CooldownManagerUtils.GetCooldownTextScale and CooldownManagerUtils:GetCooldownTextScale() or 1
	local countScale = CooldownManagerUtils.GetCountTextScale and CooldownManagerUtils:GetCountTextScale() or 1
	local cooldownSize = math.max(6, math.floor(baseSize * cooldownScale + 0.5))
	local countSize = math.max(6, math.floor(GROUP_COUNT_FONT_SIZE * countScale + 0.5))
	if type(CreateFont) == "function" then
		local cooldownFont = _G[CooldownManagerUtils.COOLDOWN_TEXT_FONT_NAME]
		if not cooldownFont then
			cooldownFont = CreateFont(CooldownManagerUtils.COOLDOWN_TEXT_FONT_NAME)
			if source and cooldownFont.CopyFontObject then cooldownFont:CopyFontObject(source) end
		end
		if cooldownFont and cooldownFont.SetFont then cooldownFont:SetFont(path, cooldownSize, flags) end
		local countFont = _G[CooldownManagerUtils.COUNT_TEXT_FONT_NAME]
		if not countFont then
			countFont = CreateFont(CooldownManagerUtils.COUNT_TEXT_FONT_NAME)
			if source and countFont.CopyFontObject then countFont:CopyFontObject(source) end
		end
		if countFont and countFont.SetFont then countFont:SetFont(path, countSize, flags) end
		return cooldownFont, countFont, path, cooldownSize, countSize, flags
	end
	return nil, nil, path, cooldownSize, countSize, flags
end

function CooldownManagerUtils.ApplyCooldownFont(cooldown)
	if not cooldown then return end
	local cooldownFont, _, path, cooldownSize, _, flags = CooldownManagerUtils.EnsureTextFonts()
	local fontName = cooldownFont and CooldownManagerUtils.COOLDOWN_TEXT_FONT_NAME or (_G[ICON_COUNTDOWN_FONT] and ICON_COUNTDOWN_FONT or nil)
	if fontName and type(cooldown.SetCountdownFont) == "function" then pcall(cooldown.SetCountdownFont, cooldown, fontName) end
	if type(cooldown.GetRegions) ~= "function" then return end
	local ok, regions = pcall(function() return {cooldown:GetRegions()} end)
	if not ok or type(regions) ~= "table" then return end
	for _, region in ipairs(regions) do
		local isFont = region and (not region.IsForbidden or not region:IsForbidden()) and type(region.GetObjectType) == "function" and region:GetObjectType() == "FontString"
		if isFont and cooldownFont and type(region.SetFontObject) == "function" then
			pcall(region.SetFontObject, region, cooldownFont)
		elseif isFont and type(region.SetFont) == "function" then
			pcall(region.SetFont, region, path, cooldownSize, flags)
		end
	end
end

function CooldownManagerUtils.ApplyCountFont(fontString)
	if not fontString then return end
	local _, countFont, path, _, countSize, flags = CooldownManagerUtils.EnsureTextFonts()
	if countFont and type(fontString.SetFontObject) == "function" then
		pcall(fontString.SetFontObject, fontString, countFont)
	elseif type(fontString.SetFont) == "function" then
		pcall(fontString.SetFont, fontString, path, countSize, flags)
	end
end

function CooldownManagerUtils:UpdateTextScales()
	CooldownManagerUtils.EnsureTextFonts()
	for _, frame in pairs(self.reminderFrames) do
		for _, icon in ipairs(frame.icons or {}) do
			if icon.Cooldown then CooldownManagerUtils.ApplyCooldownFont(icon.Cooldown) end
			if icon.GroupCount then CooldownManagerUtils.ApplyCountFont(icon.GroupCount) end
		end
	end
	self:ScheduleReminderUpdate()
end

local function CreateReminderIcon(parent, index)
	local icon = CreateFrame("Frame", nil, parent)
	icon:SetSize(parent.iconBaseSize, parent.iconBaseSize)
	icon:SetMouseClickEnabled(false)
	icon.Texture = icon:CreateTexture(nil, "ARTWORK")
	icon.Texture:SetAllPoints()
	icon.Mask = icon:CreateMaskTexture()
	icon.Mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
	icon.Mask:SetAllPoints()
	icon.Texture:AddMaskTexture(icon.Mask)
	icon.Overlay = icon:CreateTexture(nil, "OVERLAY")
	icon.Overlay:SetAtlas("UI-HUD-CoolDownManager-IconOverlay")
	local overlayInset = parent.iconBaseSize == ICON_SIZE and 9 or 8
	icon.Overlay:SetPoint("TOPLEFT", -overlayInset, overlayInset - 1)
	icon.Overlay:SetPoint("BOTTOMRIGHT", overlayInset, 1 - overlayInset)
	icon.Cooldown = CreateFrame("Cooldown", nil, icon)
	icon.Cooldown:SetAllPoints()
	icon.Cooldown:SetSwipeTexture("Interface\\HUD\\UI-HUD-CoolDownManager-Icon-Swipe")
	icon.Cooldown:SetEdgeTexture("Interface\\Cooldown\\UI-HUD-ActionBar-SecondaryCooldown")
	icon.Cooldown:SetSwipeColor(0, 0, 0, 0.7)
	icon.Cooldown:SetDrawSwipe(true)
	icon.Cooldown:SetDrawEdge(false)
	CooldownManagerUtils.ApplyCooldownFont(icon.Cooldown)
	icon.Cooldown:SetScript("OnCooldownDone", function(cooldown)
		if not cooldown.updating then
			CooldownManagerUtils.InvalidateSpellCooldownCache()
			CooldownManagerUtils:ScheduleReminderUpdate()
		end
	end)
	icon.Cooldown:SetScript("OnUpdate", function(cooldown, elapsed)
		if not cooldown.displayTime or cooldown.displayTime <= 0 then return end
		cooldown.displayElapsed = (cooldown.displayElapsed or 0) + elapsed
		if cooldown.displayElapsed < 0.1 then return end
		cooldown.displayElapsed = 0
		CooldownManagerUtils.UpdateCooldownDisplayAlpha(cooldown)
	end)
	icon.CountFrame = CreateFrame("Frame", nil, icon)
	icon.CountFrame:SetAllPoints()
	icon.CountFrame:SetFrameLevel(icon.Cooldown:GetFrameLevel() + 2)
	local _, countFont = CooldownManagerUtils.EnsureTextFonts()
	local countFontName = countFont and CooldownManagerUtils.COUNT_TEXT_FONT_NAME or (_G[ICON_COUNTDOWN_FONT] and ICON_COUNTDOWN_FONT or "NumberFontNormal")
	icon.GroupCount = icon.CountFrame:CreateFontString(nil, "OVERLAY", countFontName)
	CooldownManagerUtils.ApplyCountFont(icon.GroupCount)
	icon.GroupCount:SetPoint("BOTTOMRIGHT", -2, 2)
	icon.GroupCount:Hide()
	icon:SetScript("OnEnter", function(self)
		if not self.spellID or parent.showTooltips == false then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		CooldownManagerUtils:SetEntryTooltip(GameTooltip, self.entry, self.spellID, false)
		if parent.reminderType == "ability" then CooldownManagerUtils.AddReactiveProcTooltip(GameTooltip, self.spellID) end
		GameTooltip:Show()
	end)

	icon:SetScript("OnLeave", GameTooltip_Hide)
	parent.icons[index] = icon
	return icon
end

function CooldownManagerUtils:CreateReminderBar(reminderType)
	reminderType = reminderType or "buff"
	if self.reminderFrames[reminderType] then return self.reminderFrames[reminderType] end
	local nativeSelection = IsNativeSelectionAvailable()
	local template = nativeSelection and nil or "BackdropTemplate"
	local frameName = reminderType == "ability" and "CooldownManagerUtilsAbilityReminderFrame" or reminderType == "expiring" and "CooldownManagerUtilsExpiringReminderFrame" or reminderType == "active" and "CooldownManagerUtilsActiveBuffFrame" or reminderType == "bars" and "CooldownManagerUtilsTrackedBarFrame" or "CooldownManagerUtilsReminderFrame"
	local frame = CreateFrame("Frame", frameName, UIParent, template)
	frame:SetFrameStrata("MEDIUM")
	frame:SetClampedToScreen(true)
	frame.icons = {}
	frame.reminderType = reminderType
	frame.iconBaseSize = reminderType == "ability" and ICON_SIZE or BUFF_ICON_SIZE
	frame.labelKey = reminderType == "ability" and "LID_PROCREMINDER_EDITMODE" or reminderType == "expiring" and "LID_EXPIRINGBUFFS_EDITMODE" or reminderType == "active" and "LID_ACTIVEBUFFS" or reminderType == "bars" and "LID_TRACKEDBARS" or "LID_BUFFREMINDERS_EDITMODE"
	self.reminderFrames[reminderType] = frame
	if nativeSelection then
		SetupAddonEditModeFrame(frame)
	else
		frame:SetMovable(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetBackdrop({
			bgFile = "Interface\\Buttons\\WHITE8X8",
			edgeFile = "Interface\\Buttons\\WHITE8X8",
			edgeSize = 2
		})

		frame:SetBackdropColor(0, 0, 0, 0)
		frame:SetBackdropBorderColor(0.2, 0.6, 1, 0)
		frame.Label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		frame.Label:SetPoint("CENTER")
		frame.Label:SetText(self:Trans(frame.labelKey))
		frame.Label:Hide()
		frame:SetScript("OnDragStart", function(mover) if editModeActive then mover:StartMoving() end end)
		frame:SetScript("OnDragStop", function(mover)
			mover:StopMovingOrSizing()
			SavePosition(mover)
		end)

		RestorePosition(frame)
	end
	return frame
end

local function GetSavedEntry(spellID)
	local entry = CooldownManagerUtils.availableBuffsBySpellID and CooldownManagerUtils.availableBuffsBySpellID[spellID]
	if entry then return entry end
	local spellInfo = GetReminderSpellInfo(spellID)
	if not spellInfo or not spellInfo.name then return end
	local enchantProc = CooldownManagerUtils.GetEnchantProcBySpellID and CooldownManagerUtils.GetEnchantProcBySpellID(spellID)
	local reactiveFamily = CooldownManagerUtils.GetForeverReactiveAbilityFamily(spellID)
	return {
		spellID = spellID,
		name = spellInfo.name,
		iconID = CooldownManagerUtils.GetWeaponEnchantIcon(spellID, spellInfo.iconID),
		weaponEnchant = IsWeaponEnchantSpell(spellID),
		minimapTracking = MINIMAP_TRACKING_SPELLS[spellID] == true,
		paladinBlessing = IsPaladinBlessingSpell(spellID),
		paladinSeal = IsPaladinSealSpell(spellID),
		paladinAura = CooldownManagerUtils.IsPaladinAuraSpell(spellID),
		hunterAspect = IsHunterAspectSpell(spellID),
		reactiveAbility = enchantProc ~= nil or reactiveFamily ~= nil,
		enchantProc = enchantProc,
		auraProc = reactiveFamily ~= nil and reactiveFamily.auraProc == true,
		groupBuff = IsPaladinBlessingSpell(spellID),
		candidates = enchantProc and enchantProc.auraSpellIDs or {spellID}
	}
end

local function GetTrackedWeaponEnchantEntries(entry)
	local trackedEntries = {
		[entry.spellID] = entry
	}

	for spellID in pairs(CooldownManagerUtils:GetProfile().selected) do
		local trackedEntry = GetSavedEntry(spellID)
		if trackedEntry and trackedEntry.weaponEnchant then trackedEntries[trackedEntry.spellID] = trackedEntry end
	end
	return trackedEntries
end

local function GetWeaponEnchantState(entry)
	local current = GetTemporaryWeaponEnchants()
	if current.hasSecret then return nil end
	local trackedEntries = GetTrackedWeaponEnchantEntries(entry)
	local entryEnchantIDs = {}
	local entryKinds = {}
	for spellID, trackedEntry in pairs(trackedEntries) do
		entryEnchantIDs[spellID] = GetEntryWeaponEnchantIDs(trackedEntry)
		entryKinds[spellID] = GetWeaponEnchantEntryKind(trackedEntry)
	end

	local knownEnchantIDs = GetKnownWeaponEnchantIDs()
	local activeEntries = {}
	local imbuedSlots = {
		weapon = {},
		shield = {},
		item = {}
	}

	for _, enchant in ipairs(current) do
		for spellID, enchantIDs in pairs(entryEnchantIDs) do
			if enchantIDs[enchant.enchantID] then
				activeEntries[spellID] = true
				imbuedSlots[entryKinds[spellID]][enchant.slot] = true
			end
		end

		if not knownEnchantIDs[enchant.enchantID] then
			if enchant.source ~= "item" then
				imbuedSlots.weapon[enchant.slot] = true
				imbuedSlots.shield[enchant.slot] = true
			end

			if enchant.source ~= "imbue" then imbuedSlots.item[enchant.slot] = true end
		end
	end

	local kind = entryKinds[entry.spellID]
	local slotKind = kind == "item" and "weapon" or kind
	local missing = false
	for slotName, inventorySlot in pairs(WEAPON_ENCHANT_REQUIRED_SLOTS) do
		if GetEquippedWeaponEnchantSlotKind(inventorySlot) == slotKind and not imbuedSlots[kind][slotName] then missing = true end
	end

	if not missing then return true end
	if not activeEntries[entry.spellID] then return false end
	for spellID in pairs(trackedEntries) do
		if not activeEntries[spellID] and entryKinds[spellID] == kind then return true end
	end
	return false
end

local function IsAuraSecretNow(spellID)
	if not C_Secrets or type(C_Secrets.ShouldSpellAuraBeSecret) ~= "function" then return false end
	local ok, secret = pcall(C_Secrets.ShouldSpellAuraBeSecret, spellID)
	if not ok then return false end
	if IsSecret(secret) then return true end
	return secret == true
end

local function SetPaladinSealExpiration(expirationTime)
	if paladinSealExpiration == expirationTime then return end
	paladinSealExpiration = expirationTime
	if not expirationTime then return end
	C_Timer.After(math.max(expirationTime - GetTime(), 0) + TIMING.AURA_EXPIRY_GRACE, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
end

local function TrackPaladinSealAura(aura)
	local expirationTime, duration = aura.expirationTime, aura.duration
	if IsSecret(expirationTime) or IsSecret(duration) then return end
	if type(duration) == "number" and duration > 0 then paladinSealDuration = duration end
	if type(expirationTime) ~= "number" or expirationTime <= 0 then expirationTime = nil end
	SetPaladinSealExpiration(expirationTime)
end

local function GetPaladinSealState()
	if not C_UnitAuras or type(C_UnitAuras.GetPlayerAuraBySpellID) ~= "function" then return end
	local lastSpellID = CooldownManagerUtils.lastActivePaladinSealSpellID
	if lastSpellID and not IsAuraSecretNow(lastSpellID) then
		local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, lastSpellID)
		if ok and not IsSecret(aura) and aura then
			TrackPaladinSealAura(aura)
			paladinSealPresent = true
			return true
		end
	end

	local unknown = false
	for _, spellID in ipairs(GetPaladinSealAuraSpells()) do
		if IsAuraSecretNow(spellID) then
			unknown = true
		else
			local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
			if not ok or IsSecret(aura) then
				unknown = true
			elseif aura then
				CooldownManagerUtils.lastActivePaladinSealSpellID = spellID
				TrackPaladinSealAura(aura)
				paladinSealPresent = true
				return true
			end
		end
	end

	if unknown then
		if paladinSealExpiration and GetTime() >= paladinSealExpiration then
			paladinSealPresent = false
			SetPaladinSealExpiration(nil)
		end
		return paladinSealPresent
	end

	paladinSealPresent = false
	SetPaladinSealExpiration(nil)
	return false
end

local function SetHunterAspectExpiration(expirationTime)
	if hunterAspectExpiration == expirationTime then return end
	hunterAspectExpiration = expirationTime
	if not expirationTime then return end
	C_Timer.After(math.max(expirationTime - GetTime(), 0) + TIMING.AURA_EXPIRY_GRACE, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
end

local function TrackHunterAspectAura(aura)
	local expirationTime, duration = aura.expirationTime, aura.duration
	if IsSecret(expirationTime) or IsSecret(duration) then return end
	if type(duration) == "number" and duration > 0 then hunterAspectDuration = duration end
	if type(expirationTime) ~= "number" or expirationTime <= 0 then expirationTime = nil end
	SetHunterAspectExpiration(expirationTime)
end

local function GetHunterAspectState()
	if not C_UnitAuras or type(C_UnitAuras.GetPlayerAuraBySpellID) ~= "function" then return end
	local lastSpellID = CooldownManagerUtils.lastActiveHunterAspectSpellID
	if lastSpellID and not IsAuraSecretNow(lastSpellID) then
		local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, lastSpellID)
		if ok and not IsSecret(aura) and aura then
			TrackHunterAspectAura(aura)
			hunterAspectPresent = true
			return true
		end
	end

	local unknown = false
	for _, spellID in ipairs(GetHunterAspectAuraSpells()) do
		if IsAuraSecretNow(spellID) then
			unknown = true
		else
			local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
			if not ok or IsSecret(aura) then
				unknown = true
			elseif aura then
				CooldownManagerUtils.lastActiveHunterAspectSpellID = spellID
				TrackHunterAspectAura(aura)
				hunterAspectPresent = true
				return true
			end
		end
	end

	if unknown then
		if hunterAspectExpiration and GetTime() >= hunterAspectExpiration then
			hunterAspectPresent = false
			SetHunterAspectExpiration(nil)
		end
		return hunterAspectPresent
	end

	hunterAspectPresent = false
	SetHunterAspectExpiration(nil)
	return false
end

local function SetAuraExpiration(entrySpellID, expirationTime)
	if auraExpirationCache[entrySpellID] == expirationTime then return end
	auraExpirationCache[entrySpellID] = expirationTime
	if not expirationTime then return end
	C_Timer.After(math.max(expirationTime - GetTime(), 0) + TIMING.AURA_EXPIRY_GRACE, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
end

local function GetHitChargeAura(entry)
	if not hitChargeAuraBySpell then
		hitChargeAuraBySpell = {}
		local _, class = UnitClass("player")
		for _, definition in ipairs(HIT_CHARGE_AURAS[class] or {}) do
			for _, spellID in ipairs(definition.spells) do
				hitChargeAuraBySpell[spellID] = definition
			end
		end
	end

	local definition = hitChargeAuraBySpell[entry.spellID]
	for _, candidateSpellID in ipairs(entry.candidates) do
		definition = definition or hitChargeAuraBySpell[candidateSpellID]
	end
	return definition
end

function CooldownManagerUtils:TraceAuraCharges(spellID, reason, charges, detail)
	if not self.traceAuraCharges then return end
	print(string.format("CMU %.2f spell=%s %s charges=%s %s", GetTime(), tostring(spellID), reason, tostring(charges), detail or ""))
end

CooldownManagerUtils:AddSlash("cmucharges", function()
	CooldownManagerUtils.traceAuraCharges = not CooldownManagerUtils.traceAuraCharges
	print("CMU charge trace: " .. (CooldownManagerUtils.traceAuraCharges and "ON" or "OFF"))
end)

local function GetAuraChargeCount(aura)
	local count = 0
	for _, key in ipairs({"charges", "applications"}) do
		local value = aura[key]
		if not IsSecret(value) and type(value) == "number" and value > count then count = value end
	end
	return count
end

local function TrackAuraCharges(entry, aura)
	local definition = GetHitChargeAura(entry)
	if not definition then return end
	local state = auraChargeCache[entry.spellID]
	if state and state.refreshPendingUntil and GetTime() < state.refreshPendingUntil then return end
	local charges = GetAuraChargeCount(aura)
	if not state or state.charges ~= charges then CooldownManagerUtils:TraceAuraCharges(entry.spellID, "read", charges) end
	if charges <= 0 then
		auraChargeCache[entry.spellID] = nil
		return
	end

	local learnedCharges = GetLearnedAuras().charges
	learnedCharges[entry.spellID] = math.max(learnedCharges[entry.spellID] or 0, charges)
	state = state or {
		lockout = definition.lockout,
		lockoutUntil = 0,
		schoolMask = definition.schoolMask,
		healCrit = definition.healCrit
	}

	state.charges = charges
	auraChargeCache[entry.spellID] = state
end

local function ResetAuraCharges(entry)
	local definition = GetHitChargeAura(entry)
	local charges = definition and (definition.castCharges or GetLearnedAuras().charges[entry.spellID])
	if definition then CooldownManagerUtils:TraceAuraCharges(entry.spellID, "cast reset", charges) end
	auraChargeCache[entry.spellID] = charges and {
		charges = charges,
		lockout = definition.lockout,
		lockoutUntil = GetTime() + 0.5,
		schoolMask = definition.schoolMask,
		healCrit = definition.healCrit,
		refreshPendingUntil = GetTime() + 0.5
	} or nil
end

local function TrackAuraExpiration(entry, aura, unit)
	TrackAuraCharges(entry, aura)
	local instanceID = aura.auraInstanceID
	local harmfulAura = entry.harmful or not IsSecret(aura.isHarmful) and aura.isHarmful == true
	local isPlayerUnit = unit == nil or unit == "player"
	if not isPlayerUnit and type(unit) == "string" then
		local unitOK, sameUnit = pcall(UnitIsUnit, unit, "player")
		isPlayerUnit = unitOK and not IsSecret(sameUnit) and sameUnit == true
	end
	if isPlayerUnit and not harmfulAura and not IsSecret(instanceID) and type(instanceID) == "number" then CooldownManagerUtils.auraInstanceSpells[instanceID] = entry.spellID end
	local expirationTime, duration = aura.expirationTime, aura.duration
	if IsSecret(expirationTime) or IsSecret(duration) then return end
	if type(duration) == "number" and duration > 0 then GetLearnedAuras().durations[entry.spellID] = duration end
	if type(expirationTime) ~= "number" or expirationTime <= 0 then expirationTime = nil end
	SetAuraExpiration(entry.spellID, expirationTime)
end

CooldownManagerUtils.minimapTrackingCache = {}
function CooldownManagerUtils.InvalidateMinimapTrackingCache()
	CooldownManagerUtils.minimapTrackingCache.valid = false
end

local function GetMinimapTrackingState()
	if not C_Minimap or type(C_Minimap.GetNumTrackingTypes) ~= "function" or type(C_Minimap.GetTrackingFilter) ~= "function" or type(C_Minimap.GetTrackingInfo) ~= "function" then return nil end
	local cache = CooldownManagerUtils.minimapTrackingCache
	local now = GetTime()
	if cache.valid and cache.time and now - cache.time < TIMING.GROUP_BUFF_REFRESH_INTERVAL then return cache.state end
	local countOK, count = pcall(C_Minimap.GetNumTrackingTypes)
	if not countOK or IsSecret(count) or type(count) ~= "number" then return nil end
	local found = false
	local unknown = false
	local state
	for index = 1, count do
		local infoOK, info = pcall(C_Minimap.GetTrackingInfo, index)
		if infoOK and not IsSecret(info) and type(info) == "table" then
			local active = info.active
			local activeSecret = IsSecret(active)
			if activeSecret or active == true or not found then
				local spellID = info.spellID
				if IsSecret(spellID) or type(spellID) ~= "number" then
					local filterOK, filter = pcall(C_Minimap.GetTrackingFilter, index)
					if filterOK and not IsSecret(filter) and type(filter) == "table" then
						spellID = filter.spellID
					else
						spellID = nil
					end
				end

				if not IsSecret(spellID) and type(spellID) == "number" then
					found = true
					if activeSecret then
						unknown = true
					elseif active == true then
						state = true
						break
					end
				end
			end
		end
	end

	if state == nil and found and not unknown then state = false end
	cache.state = state
	cache.time = now
	cache.valid = true
	return state
end

function CooldownManagerUtils.GetSpellBaseCooldownSeconds(spellID)
	if type(GetSpellBaseCooldown) ~= "function" then return nil end
	local ok, cooldownMS = pcall(GetSpellBaseCooldown, spellID)
	if not ok or IsSecret(cooldownMS) or type(cooldownMS) ~= "number" or cooldownMS <= 1500 then return nil end
	return cooldownMS / 1000
end

function CooldownManagerUtils.GetSpellCooldownEnd(spellID)
	local startTime, duration
	if C_Spell and type(C_Spell.GetSpellCooldown) == "function" then
		local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
		if not ok or type(info) ~= "table" then return end
		if not IsSecret(info.isOnGCD) and info.isOnGCD == true then return 0 end
		startTime, duration = info.startTime, info.duration
	elseif type(_G.GetSpellCooldown) == "function" then
		local ok, start, length = pcall(_G.GetSpellCooldown, spellID)
		if not ok then return end
		startTime, duration = start, length
	else
		return
	end

	if IsSecret(startTime) or IsSecret(duration) or type(startTime) ~= "number" or type(duration) ~= "number" then return end
	if startTime <= 0 or duration <= 1.5 then return 0 end
	return startTime + duration, duration
end

function CooldownManagerUtils:OnCooldownResetSpellCast(spellID)
	local state = self.cooldownResetState[spellID]
	if not state then
		state = {}
		self.cooldownResetState[spellID] = state
	end

	local now = GetTime()
	local changed = state.activeUntil ~= nil
	state.activeUntil = nil
	local endTime, duration = self.GetSpellCooldownEnd(spellID)
	if endTime and endTime > now then
		state.endTime = endTime
		if duration and duration > 1.5 then state.knownDuration = duration end
		state.secretWindowStart = nil
		state.secretWindowEnd = nil
	else
		local cdDuration = state.knownDuration or self.GetSpellBaseCooldownSeconds(spellID)
		if cdDuration and cdDuration > 1.5 then
			local windowEnd = now + cdDuration - 0.5
			if windowEnd > now + 0.2 then
				state.secretWindowStart = now + 0.2
				state.secretWindowEnd = windowEnd
				C_Timer.After(0.25, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
				C_Timer.After(windowEnd - now + 0.05, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
				changed = true
			end
		end
	end

	if changed then self:ScheduleReminderUpdate() end
end

function CooldownManagerUtils:UpdateCooldownResetSpell(spellID, now)
	local endTime, duration = self.GetSpellCooldownEnd(spellID)
	if not endTime then return end
	local state = self.cooldownResetState[spellID]
	if not state then
		state = {}
		self.cooldownResetState[spellID] = state
	end

	state.secretWindowStart = nil
	state.secretWindowEnd = nil
	if endTime > now then
		if duration and duration > 1.5 then state.knownDuration = duration end
		if state.activeUntil then
			state.activeUntil = nil
			self:ScheduleReminderUpdate()
		end
	elseif state.endTime and state.endTime > now + 0.5 then
		state.activeUntil = state.endTime
		C_Timer.After(state.endTime - now + 0.05, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
		self:ScheduleReminderUpdate()
	end

	state.endTime = endTime
end

function CooldownManagerUtils:UpdateCooldownResetFamilies()
	if not self:IsForever() then return end
	local _, class = UnitClass("player")
	local now = GetTime()
	for _, family in ipairs(self.foreverReactiveAbilityFamilies[class] or {}) do
		if family.cooldownReset then
			for _, spellID in ipairs(family.spells) do
				self:UpdateCooldownResetSpell(spellID, now)
			end
		end
	end
end

function CooldownManagerUtils.GetCooldownResetSpellState(spellID, now)
	local state = CooldownManagerUtils.cooldownResetState[spellID]
	if not state then return false end
	if state.activeUntil and state.activeUntil > now then return true end
	if not state.secretWindowEnd then return false end
	if now >= state.secretWindowEnd then
		state.secretWindowStart = nil
		state.secretWindowEnd = nil
		return false
	end

	if now < (state.secretWindowStart or 0) then return false end
	local onCooldown, _, _, _, _, secret, isZero = CooldownManagerUtils.GetSpellCooldownState(spellID)
	if not secret then
		if onCooldown then return false end
		state.activeUntil = state.secretWindowEnd
		state.secretWindowStart = nil
		state.secretWindowEnd = nil
		return true
	end

	if isZero == nil or not C_CurveUtil or type(C_CurveUtil.EvaluateColorValueFromBoolean) ~= "function" then return false end
	local ok, alpha = pcall(C_CurveUtil.EvaluateColorValueFromBoolean, isZero, 1, 0)
	if ok then return true, alpha end
	return false
end

function CooldownManagerUtils.IsCooldownResetActive(family)
	local now = GetTime()
	for _, spellID in ipairs(family.spells) do
		local active, alpha = CooldownManagerUtils.GetCooldownResetSpellState(spellID, now)
		if active then return true, alpha end
	end
	return false
end

function CooldownManagerUtils.HasSpellBookSpellName(spellName)
	if not C_SpellBook or not C_SpellBook.GetSpellBookSkillLineInfo or not C_SpellBook.GetSpellBookItemInfo or not Enum or not Enum.SpellBookSpellBank or not Enum.SpellBookItemType then return false end
	local playerBank = Enum.SpellBookSpellBank.Player
	local spellType = Enum.SpellBookItemType.Spell
	local generalLine = Enum.SpellBookSkillLineIndex and Enum.SpellBookSkillLineIndex.General or 1
	local numSkillLines = type(C_SpellBook.GetNumSpellBookSkillLines) == "function" and C_SpellBook.GetNumSpellBookSkillLines() or 3
	for skillLineIndex = 1, numSkillLines do
		local skillLineInfo = skillLineIndex ~= generalLine and C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex)
		if skillLineInfo and not skillLineInfo.isGuild then
			local firstItem = skillLineInfo.itemIndexOffset + 1
			for itemIndex = firstItem, firstItem + skillLineInfo.numSpellBookItems - 1 do
				local itemInfo = C_SpellBook.GetSpellBookItemInfo(itemIndex, playerBank)
				if itemInfo and itemInfo.itemType == spellType and not itemInfo.isOffSpec and (GetSpellNameSafe(itemInfo.spellID) == spellName or GetSpellNameSafe(itemInfo.actionID) == spellName) then return true end
			end
		end
	end
	return false
end

function CooldownManagerUtils.TraitNodeMatchesSpellName(configID, nodeID, spellName)
	local nodeOK, nodeInfo = pcall(C_Traits.GetNodeInfo, configID, nodeID)
	local activeRank = nodeOK and type(nodeInfo) == "table" and (nodeInfo.activeRank or nodeInfo.ranksPurchased)
	if type(activeRank) ~= "number" or activeRank <= 0 or type(nodeInfo.entryIDs) ~= "table" then return false end
	local activeEntryID = type(nodeInfo.activeEntry) == "table" and nodeInfo.activeEntry.entryID or nil
	for _, entryID in ipairs(nodeInfo.entryIDs) do
		if not activeEntryID or activeEntryID == entryID then
			local entryOK, entryInfo = pcall(C_Traits.GetEntryInfo, configID, entryID)
			local definitionID = entryOK and type(entryInfo) == "table" and entryInfo.definitionID
			if type(definitionID) == "number" then
				local definitionOK, definitionInfo = pcall(C_Traits.GetDefinitionInfo, definitionID)
				local talentSpellID = definitionOK and type(definitionInfo) == "table" and definitionInfo.spellID
				if talentSpellID and GetSpellNameSafe(talentSpellID) == spellName then return true end
			end
		end
	end
	return false
end

function CooldownManagerUtils.HasTraitTalentName(spellName)
	if not C_ClassTalents or type(C_ClassTalents.GetActiveConfigID) ~= "function" or not C_Traits or type(C_Traits.GetConfigInfo) ~= "function" or type(C_Traits.GetTreeNodes) ~= "function" or type(C_Traits.GetNodeInfo) ~= "function" or type(C_Traits.GetEntryInfo) ~= "function" or type(C_Traits.GetDefinitionInfo) ~= "function" then return false end
	local configOK, configID = pcall(C_ClassTalents.GetActiveConfigID)
	if not configOK or IsSecret(configID) or type(configID) ~= "number" then return false end
	local infoOK, configInfo = pcall(C_Traits.GetConfigInfo, configID)
	if not infoOK or type(configInfo) ~= "table" or type(configInfo.treeIDs) ~= "table" then return false end
	for _, treeID in ipairs(configInfo.treeIDs) do
		local nodesOK, nodeIDs = pcall(C_Traits.GetTreeNodes, treeID)
		if nodesOK and type(nodeIDs) == "table" then
			for _, nodeID in ipairs(nodeIDs) do
				if CooldownManagerUtils.TraitNodeMatchesSpellName(configID, nodeID, spellName) then return true end
			end
		end
	end
	return false
end

function CooldownManagerUtils.HasSpecializationTalentName(spellName)
	local getTalentInfo = C_SpecializationInfo and C_SpecializationInfo.GetTalentInfo
	if type(getTalentInfo) ~= "function" then return false end
	local _, _, classID = UnitClass("player")
	local getSpecCount = C_SpecializationInfo.GetNumSpecializationsForClassID
	local specCount = type(getSpecCount) == "function" and classID and getSpecCount(classID) or type(GetNumTalentTabs) == "function" and GetNumTalentTabs() or 3
	local groupIndex = type(C_SpecializationInfo.GetActiveSpecGroup) == "function" and C_SpecializationInfo.GetActiveSpecGroup() or nil
	for specializationIndex = 1, specCount do
		local talentCount = type(GetNumTalents) == "function" and GetNumTalents(specializationIndex) or 100
		if type(talentCount) ~= "number" then talentCount = 100 end
		for talentIndex = 1, talentCount do
			local talentOK, talentInfo = pcall(getTalentInfo, {
				specializationIndex = specializationIndex,
				talentIndex = talentIndex,
				isInspect = false,
				isPet = false,
				groupIndex = groupIndex
			})

			if talentOK and type(talentInfo) == "table" then
				local learned = type(talentInfo.known) == "boolean" and talentInfo.known or type(talentInfo.rank) == "number" and talentInfo.rank > 0
				if learned and (talentInfo.name == spellName or GetSpellNameSafe(talentInfo.spellID) == spellName) then return true end
			elseif type(GetNumTalents) ~= "function" then
				break
			end
		end
	end
	return false
end

function CooldownManagerUtils.IsForeverPassiveTalentLearned(spellID)
	if CooldownManagerUtils.IsSpellRankKnown(spellID) then return true end
	local spellName = GetSpellNameSafe(spellID)
	if spellName and (CooldownManagerUtils.HasSpellBookSpellName(spellName) or CooldownManagerUtils.HasTraitTalentName(spellName) or CooldownManagerUtils.HasSpecializationTalentName(spellName)) then return true end
	local family = CooldownManagerUtils.GetForeverReactiveAbilityFamily(spellID)
	local talentSpellID = family and family.talentSpell
	if talentSpellID and talentSpellID ~= spellID then
		if CooldownManagerUtils.IsSpellRankKnown(talentSpellID) then return true end
		local talentName = GetSpellNameSafe(talentSpellID)
		if talentName and (CooldownManagerUtils.HasSpellBookSpellName(talentName) or CooldownManagerUtils.HasTraitTalentName(talentName) or CooldownManagerUtils.HasSpecializationTalentName(talentName)) then return true end
	end
	if C_UnitAuras and type(C_UnitAuras.GetPlayerAuraBySpellID) == "function" and not IsAuraSecretNow(spellID) then
		local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
		if ok and not IsSecret(aura) and aura ~= nil then return true end
	end
	return false
end

function CooldownManagerUtils.GetInstantCastStackProcState(family)
	if not family then return false end
	local auraSpellID = family.stackAura
	if auraSpellID and C_UnitAuras and type(C_UnitAuras.GetPlayerAuraBySpellID) == "function" and not IsAuraSecretNow(auraSpellID) then
		local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, auraSpellID)
		if ok and not IsSecret(aura) then
			if aura == nil then return false end
			if not family.minStacks then return true end
			local stacks = aura.applications
			if not IsSecret(stacks) and type(stacks) == "number" then return stacks >= family.minStacks end
		end
	end

	local castSpellID = family.instantCastSpell
	if not castSpellID or not C_Spell or type(C_Spell.GetSpellInfo) ~= "function" then return false end
	local spellName = GetSpellNameSafe(castSpellID)
	local spellInfo
	if spellName then
		local ok, info = pcall(C_Spell.GetSpellInfo, spellName)
		if ok and not IsSecret(info) and type(info) == "table" then spellInfo = info end
	end

	if not spellInfo then
		local ok, info = pcall(C_Spell.GetSpellInfo, castSpellID)
		if ok and not IsSecret(info) and type(info) == "table" then spellInfo = info end
	end

	local castTime = spellInfo and spellInfo.castTime
	if not IsSecret(castTime) and type(castTime) == "number" then return castTime == 0 end
	return false
end

function CooldownManagerUtils.GetReactiveAbilityState(entry)
	local family = CooldownManagerUtils.GetForeverReactiveAbilityFamily(entry.spellID)
	if family then
		if family.cooldownReset then return CooldownManagerUtils.IsCooldownResetActive(family) end
		if family.instantCastSpell then return CooldownManagerUtils.GetInstantCastStackProcState(family) end
		if family.execute or family.readyOnly then return CooldownManagerUtils.GetTargetAbilityState(entry, family) end
	end

	local overlay = C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed
	if type(overlay) ~= "function" then overlay = nil end
	local isSpellUsable = family and (C_Spell and C_Spell.IsSpellUsable or _G.IsUsableSpell)
	if type(isSpellUsable) ~= "function" then isSpellUsable = nil end
	if not overlay and not isSpellUsable then return end
	local resolved = false
	for _, spellID in ipairs(entry.candidates) do
		if overlay then
			local ok, active = pcall(overlay, spellID)
			if ok and not IsSecret(active) then
				resolved = true
				if active == true then return true end
			end
		end

		if isSpellUsable then
			local ok, usable, insufficientPower = pcall(isSpellUsable, spellID)
			if ok and not IsSecret(usable) then
				resolved = true
				if usable == true or (not IsSecret(insufficientPower) and insufficientPower == true) then return true end
			end
		end
	end

	if CooldownManagerUtils.IsTargetDodgeActive(family) then return true end
	if resolved then return false end
end

function CooldownManagerUtils.IsTargetDodgeActive(family)
	if not family or not family.dodgeWindow then return false end
	if family.dodgeStance and GetShapeshiftForm() == family.dodgeStance then return false end
	local dodgeTime = CooldownManagerUtils.targetDodgeState.time
	return dodgeTime ~= nil and GetTime() - dodgeTime < family.dodgeWindow
end

function CooldownManagerUtils:OnTargetDodge()
	local _, class = UnitClass("player")
	local window
	for _, family in ipairs(self.foreverReactiveAbilityFamilies[class] or {}) do
		if family.dodgeWindow and (not window or family.dodgeWindow > window) then window = family.dodgeWindow end
	end

	if not window then return end
	self.targetDodgeState.time = GetTime()
	C_Timer.After(window + 0.05, function() CooldownManagerUtils:ScheduleReminderUpdate() end)
	self:ScheduleReminderUpdate()
end

function CooldownManagerUtils.FindReadableAuraByName(unit, name, filter)
	if not name or not C_UnitAuras then return end
	filter = filter or "HELPFUL"
	if type(C_UnitAuras.GetAuraDataBySpellName) == "function" then
		local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, filter)
		if ok and not IsSecret(aura) then return aura end
	end

	if type(C_UnitAuras.GetAuraDataByIndex) ~= "function" then return end
	return CooldownManagerUtils.GetAuraNameIndex(unit, filter)[name]
end

CooldownManagerUtils.BUFF_NAME_ALIAS_PAIRS = {{1126, 21849}, {1459, 23028}, {1243, 21562}, {14752, 27681}, {976, 27683}}
function CooldownManagerUtils.GetBuffNameAliases(name)
	local aliases = CooldownManagerUtils.buffNameAliases
	if not aliases then
		aliases = {}
		if CooldownManagerUtils:IsForever() then
			for _, pair in ipairs(CooldownManagerUtils.BUFF_NAME_ALIAS_PAIRS) do
				local single, group = GetSpellNameSafe(pair[1]), GetSpellNameSafe(pair[2])
				if single and group and single ~= group then
					aliases[single] = group
					aliases[group] = single
				end
			end
		end

		CooldownManagerUtils.buffNameAliases = aliases
	end
	return aliases[name]
end

function CooldownManagerUtils.FindEntryAuraByName(unit, name, filter)
	local aura = CooldownManagerUtils.FindReadableAuraByName(unit, name, filter)
	if aura then return aura end
	local alias = name and CooldownManagerUtils.GetBuffNameAliases(name)
	if alias then return CooldownManagerUtils.FindReadableAuraByName(unit, alias, filter) end
end

CooldownManagerUtils.auraNameIndex = {}
function CooldownManagerUtils.GetAuraNameIndex(unit, filter)
	local cache = CooldownManagerUtils.auraNameIndex
	local now = GetTime()
	if cache.time ~= now then
		cache.time = now
		for _, units in pairs(cache) do
			if type(units) == "table" then
				for _, names in pairs(units) do
					names[1] = nil
					for key in pairs(names) do
						names[key] = nil
					end
				end
			end
		end
	end

	cache[filter] = cache[filter] or {}
	local names = cache[filter][unit]
	if not names then
		names = {}
		cache[filter][unit] = names
	end

	if names[1] then return names end
	names[1] = true
	for index = 1, 255 do
		local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, index, filter)
		if not ok or (not IsSecret(aura) and aura == nil) then break end
		if not IsSecret(aura) and not IsSecret(aura.name) and type(aura.name) == "string" and names[aura.name] == nil then names[aura.name] = aura end
	end
	return names
end

CooldownManagerUtils.ownActiveTotems = setmetatable({}, {
	__mode = "k"
})

CooldownManagerUtils.outOfRangeTotemStart = setmetatable({}, {
	__mode = "k"
})

function CooldownManagerUtils.GetActiveTotemInfo(family, entry)
	if not family or not family.slot or type(GetTotemInfo) ~= "function" then return false end
	if CooldownManagerUtils.GetPlayerClass() ~= "SHAMAN" then return false end
	local ok, haveTotem, totemName, startTime, duration, icon = pcall(GetTotemInfo, family.slot)
	if not ok or IsSecret(haveTotem) or not haveTotem then return false end
	if not IsSecret(duration) and type(duration) == "number" and duration <= 0 then return false end
	local matched = false
	local expectedIcon = entry and entry.iconID
	if not expectedIcon then
		local info = GetReminderSpellInfo(family.spells[1])
		expectedIcon = info and info.iconID
	end

	if not IsSecret(icon) and icon ~= nil and expectedIcon ~= nil and icon == expectedIcon then
		matched = true
	elseif not IsSecret(totemName) and type(totemName) == "string" and totemName ~= "" then
		local baseName = GetSpellNameSafe(family.spells[1]) or (entry and entry.name)
		if baseName and (totemName == baseName or totemName:sub(1, #baseName + 1) == baseName .. " ") then matched = true end
	end

	if not matched then return false end
	local validStart, expirationTime, totalDuration
	if not IsSecret(startTime) and not IsSecret(duration) and type(startTime) == "number" and type(duration) == "number" and duration > 0 then
		validStart = startTime
		expirationTime = startTime + duration
		totalDuration = duration
		if expirationTime <= GetTime() then return false end
	end
	return true, expirationTime, totalDuration, validStart
end

function CooldownManagerUtils.GetShamanTotemState(entry)
	local family = entry.shamanTotem
	if not family then return end
	local totemActive, totemExpiration, totemDuration, totemStart = CooldownManagerUtils.GetActiveTotemInfo(family, entry)
	local hadOwnTotem = CooldownManagerUtils.ownActiveTotems[entry] == true
	if totemActive then
		CooldownManagerUtils.ownActiveTotems[entry] = true
	else
		CooldownManagerUtils.ownActiveTotems[entry] = nil
		CooldownManagerUtils.outOfRangeTotemStart[entry] = nil
	end

	local function ApplyTotemTiming(aura)
		if totemActive and totemExpiration and totemDuration then
			GetLearnedAuras().durations[entry.spellID] = totemDuration
			SetAuraExpiration(entry.spellID, totemExpiration)
			local auraExp = aura and aura.expirationTime
			if not aura or IsSecret(auraExp) or type(auraExp) ~= "number" or auraExp <= 0 then
				local synthetic = entry.totemAura or {}
				entry.totemAura = synthetic
				synthetic.expirationTime = totemExpiration
				synthetic.duration = totemDuration
				synthetic.applications = aura and aura.applications or nil
				return synthetic
			end
		end
		return aura
	end

	if not family.auraSpells then
		if totemActive then return true, ApplyTotemTiming(nil) end
		SetAuraExpiration(entry.spellID, nil)
		auraChargeCache[entry.spellID] = nil
		return false
	end

	local unknown = false
	local foundAura
	if C_UnitAuras and type(C_UnitAuras.GetPlayerAuraBySpellID) == "function" then
		for _, auraSpellID in ipairs(family.auraSpells) do
			if IsAuraSecretNow(auraSpellID) then
				unknown = true
			else
				local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, auraSpellID)
				if not ok or IsSecret(aura) then
					unknown = true
				elseif aura then
					foundAura = aura
					break
				end
			end
		end
	end

	if not foundAura and C_UnitAuras then
		local auraName = GetSpellNameSafe(family.auraSpells[1])
		if auraName then
			local namedAura = CooldownManagerUtils.FindReadableAuraByName("player", auraName)
			if namedAura and (not family.exactAuraOnly or (not IsSecret(namedAura.icon) and namedAura.icon == entry.iconID)) then foundAura = namedAura end
		end
	end

	if foundAura then
		CooldownManagerUtils.outOfRangeTotemStart[entry] = nil
		TrackAuraExpiration(entry, foundAura)
		return true, ApplyTotemTiming(foundAura)
	end

	if unknown then
		if totemActive then
			local outOfRangeStart = CooldownManagerUtils.outOfRangeTotemStart[entry]
			if outOfRangeStart and totemStart and math.abs(totemStart - outOfRangeStart) < 0.1 then
				SetAuraExpiration(entry.spellID, nil)
				auraChargeCache[entry.spellID] = nil
				return false
			end
			CooldownManagerUtils.outOfRangeTotemStart[entry] = nil
			return true, ApplyTotemTiming(nil)
		end

		if hadOwnTotem then
			SetAuraExpiration(entry.spellID, nil)
			auraChargeCache[entry.spellID] = nil
			return false
		end
		return nil
	end

	if totemActive and totemStart and GetTime() - totemStart >= 1 then CooldownManagerUtils.outOfRangeTotemStart[entry] = totemStart end
	SetAuraExpiration(entry.spellID, nil)
	auraChargeCache[entry.spellID] = nil
	return false
end

local function GetReadableAuraState(entry)
	if entry.reactiveAbility and not entry.enchantProc and not entry.auraProc then return CooldownManagerUtils.GetReactiveAbilityState(entry) end
	if entry.ammo then return CooldownManagerUtils.GetAmmoState(entry) end
	if entry.healthstone then return CooldownManagerUtils.GetHealthstoneState() end
	if entry.minimapTracking then return GetMinimapTrackingState() end
	if entry.weaponEnchant then return GetWeaponEnchantState(entry) end
	if entry.soulstone then return CooldownManagerUtils.GetSoulstoneState(entry) end
	if entry.shamanTotem then return CooldownManagerUtils.GetShamanTotemState(entry) end
	if not entry.activeBuff and entry.spellID == CooldownManagerUtils.FOREVER_BOOSTED_REST and CooldownManagerUtils.IsBoostedRestUnavailable() then return true end
	if not C_UnitAuras then return end
	if entry.harmful then
		if type(C_UnitAuras.GetUnitAuraBySpellID) ~= "function" then return end
		local secret = false
		for _, spellID in ipairs(entry.candidates or {entry.spellID}) do
			local ok, aura = pcall(C_UnitAuras.GetUnitAuraBySpellID, "player", spellID)
			if not ok or IsSecret(aura) then
				secret = true
			elseif aura then
				TrackAuraExpiration(entry, aura)
				return true, aura
			end
		end

		local namedAura = CooldownManagerUtils.FindReadableAuraByName("player", entry.name, "HARMFUL")
		if namedAura then
			TrackAuraExpiration(entry, namedAura)
			return true, namedAura
		end

		if secret or IsAuraSecretNow(entry.spellID) then return end
		SetAuraExpiration(entry.spellID, nil)
		return false
	end

	if type(C_UnitAuras.GetPlayerAuraBySpellID) ~= "function" then return end
	local unknown = false
	for _, spellID in ipairs(entry.candidates) do
		if IsAuraSecretNow(spellID) then
			unknown = true
		else
			local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
			if not ok or IsSecret(aura) then
				unknown = true
			elseif aura then
				TrackAuraExpiration(entry, aura)
				return true, aura
			end
		end
	end

	local aura = not entry.enchantProc and not entry.auraProc and CooldownManagerUtils.FindEntryAuraByName("player", entry.name)
	if not aura and not entry.enchantProc and not entry.auraProc and (entry.activeBuff or entry.custom) then aura = CooldownManagerUtils.FindReadableAuraByName("player", entry.name, "HARMFUL") end
	if aura then
		TrackAuraExpiration(entry, aura)
		return true, aura
	end

	if unknown then return nil end
	SetAuraExpiration(entry.spellID, nil)
	auraChargeCache[entry.spellID] = nil
	return false
end

CooldownManagerUtils.COOLDOWN_VIEWER_BUFF_FRAMES = {"BuffIconCooldownViewer", "BuffBarCooldownViewer"}
CooldownManagerUtils.COOLDOWN_VIEWER_SPELL_FIELDS = {"spellID", "overrideSpellID", "overrideTooltipSpellID", "linkedSpellID"}
CooldownManagerUtils.COOLDOWN_VIEWER_ITEM_DATA_HOOKS = {"OnCooldownIDSet", "OnCooldownIDCleared", "ResetCooldownData", "SetOverrideSpell", "SetLinkedSpell"}
CooldownManagerUtils.VIEWER_SPELL_STATES_MAX_AGE = 1
CooldownManagerUtils.hookedViewerItems = {}

function CooldownManagerUtils.InvalidateViewerSpellStates()
	CooldownManagerUtils.viewerSpellStatesDirty = true
end

function CooldownManagerUtils.OnViewerItemActiveStateChanged()
	CooldownManagerUtils.viewerSpellStatesDirty = true
	CooldownManagerUtils:ScheduleReminderUpdate()
end

function CooldownManagerUtils.HookCooldownViewerItem(item)
	if CooldownManagerUtils.hookedViewerItems[item] or type(item.OnActiveStateChanged) ~= "function" then return end
	CooldownManagerUtils.hookedViewerItems[item] = true
	hooksecurefunc(item, "OnActiveStateChanged", CooldownManagerUtils.OnViewerItemActiveStateChanged)
	for _, method in ipairs(CooldownManagerUtils.COOLDOWN_VIEWER_ITEM_DATA_HOOKS) do
		if type(item[method]) == "function" then hooksecurefunc(item, method, CooldownManagerUtils.InvalidateViewerSpellStates) end
	end
end

function CooldownManagerUtils.CountActiveViewerItems()
	local count = 0
	for _, viewerName in ipairs(CooldownManagerUtils.COOLDOWN_VIEWER_BUFF_FRAMES) do
		local viewer = _G[viewerName]
		local pool = type(viewer) == "table" and viewer.itemFramePool
		if type(pool) == "table" and type(pool.GetNumActive) == "function" then
			count = count + (pool:GetNumActive() or 0)
		else
			return
		end
	end
	return count
end

CooldownManagerUtils.viewerSpellStates = {}
function CooldownManagerUtils.BuildViewerSpellStates()
	local addon = CooldownManagerUtils
	local now = GetTime()
	local states = addon.viewerSpellStates
	if addon.viewerSpellStatesTime == now then return states end
	addon.viewerSpellStatesTime = now
	local activeCount = addon.CountActiveViewerItems()
	if not addon.viewerSpellStatesDirty and activeCount and activeCount == addon.viewerSpellStatesCount and addon.viewerSpellStatesBuiltAt and now - addon.viewerSpellStatesBuiltAt < addon.VIEWER_SPELL_STATES_MAX_AGE then return states end
	addon.viewerSpellStatesDirty = false
	addon.viewerSpellStatesCount = activeCount
	addon.viewerSpellStatesBuiltAt = now
	wipe(states)
	local isSecret = type(issecretvalue) == "function" and issecretvalue or nil
	local fields = CooldownManagerUtils.COOLDOWN_VIEWER_SPELL_FIELDS
	for _, viewerName in ipairs(CooldownManagerUtils.COOLDOWN_VIEWER_BUFF_FRAMES) do
		local viewer = _G[viewerName]
		local pool = type(viewer) == "table" and viewer.itemFramePool
		if type(pool) == "table" and type(pool.EnumerateActive) == "function" then
			for item in pool:EnumerateActive() do
				CooldownManagerUtils.HookCooldownViewerItem(item)
				local info = item.cooldownInfo
				local active = item.isActive
				if item.cooldownID and type(info) == "table" and not (isSecret and isSecret(active)) and type(active) == "boolean" then
					for index = 1, #fields do
						local spellID = info[fields[index]]
						if type(spellID) == "number" and not (isSecret and isSecret(spellID)) and (active or states[spellID] == nil) then states[spellID] = active end
					end

					local linked = info.linkedSpellIDs
					if type(linked) == "table" and not (isSecret and isSecret(linked)) then
						for index = 1, #linked do
							local spellID = linked[index]
							if type(spellID) == "number" and not (isSecret and isSecret(spellID)) and (active or states[spellID] == nil) then states[spellID] = active end
						end
					end
				end
			end
		end
	end
	return states
end

function CooldownManagerUtils.GetCooldownViewerAuraState(entry)
	local states = CooldownManagerUtils.BuildViewerSpellStates()
	local state = states[entry.spellID]
	if state then return true end
	for _, candidateSpellID in ipairs(entry.candidates) do
		local candidateState = states[candidateSpellID]
		if candidateState then return true end
		if candidateState == false then state = false end
	end
	return state
end

local function GetAuraState(entry)
	local present, aura = GetReadableAuraState(entry)
	if present ~= nil or entry.weaponEnchant or (entry.reactiveAbility and not entry.enchantProc and not entry.auraProc) or entry.minimapTracking or entry.ammo or entry.healthstone then return present, aura end
	local viewerState = CooldownManagerUtils.GetCooldownViewerAuraState(entry)
	if viewerState ~= nil then
		if not viewerState then
			auraChargeCache[entry.spellID] = nil
			SetAuraExpiration(entry.spellID, nil)
		end
		return viewerState
	end
	local chargeState = auraChargeCache[entry.spellID]
	if chargeState and chargeState.charges <= 0 then
		auraChargeCache[entry.spellID] = nil
		SetAuraExpiration(entry.spellID, nil)
		return false
	end

	local expirationTime = auraExpirationCache[entry.spellID]
	if not expirationTime or GetTime() < expirationTime then return nil end
	SetAuraExpiration(entry.spellID, nil)
	return false
end

local function GetGroupUnits()
	if IsInRaid() then
		local units = {}
		for index = 1, GetNumGroupMembers() do
			table.insert(units, "raid" .. index)
		end
		return units
	end

	if not IsInGroup() then return end
	local units = {"player"}
	for index = 1, GetNumSubgroupMembers() do
		table.insert(units, "party" .. index)
	end
	return units
end

local function IsGroupUnit(unit)
	return not IsSecret(unit) and type(unit) == "string" and (unit:find("^party%d") ~= nil or unit:find("^raid%d") ~= nil)
end

local function GetUnitFlag(unitFunction, unit)
	if type(unitFunction) ~= "function" then return end
	local ok, value = pcall(unitFunction, unit)
	if not ok or IsSecret(value) then return end
	return value and true or false
end

function CooldownManagerUtils.HasAttackableTarget()
	local ok, canAttack = pcall(UnitCanAttack, "player", "target")
	return ok and not IsSecret(canAttack) and canAttack == true and GetUnitFlag(UnitIsDeadOrGhost, "target") ~= true
end

function CooldownManagerUtils.GetTargetDebuff(entry)
	if not CooldownManagerUtils.HasAttackableTarget() or not C_UnitAuras or type(C_UnitAuras.GetUnitAuraBySpellID) ~= "function" then return end
	local unknown = false
	for _, spellID in ipairs(entry.candidates) do
		local ok, aura = pcall(C_UnitAuras.GetUnitAuraBySpellID, "target", spellID)
		if ok and not IsSecret(aura) and aura then return true, aura end
		if not ok or IsSecret(aura) or IsAuraSecretNow(spellID) then unknown = true end
	end

	local aura = CooldownManagerUtils.FindReadableAuraByName("target", entry.name, "HARMFUL")
	if aura then return true, aura end
	if not unknown then return false end
end

function CooldownManagerUtils.IsPlayerFlying()
	local now = GetTime()
	if CooldownManagerUtils.playerFlyingTime == now then return CooldownManagerUtils.playerFlyingValue end
	local result = false
	local ok, flying = pcall(IsFlying)
	if ok and not IsSecret(flying) and flying then
		result = true
	else
		result = GetUnitFlag(UnitOnTaxi, "player") == true
	end
	CooldownManagerUtils.playerFlyingTime = now
	CooldownManagerUtils.playerFlyingValue = result
	return result
end

function CooldownManagerUtils.CheckFlyingState()
	local flying = CooldownManagerUtils.IsPlayerFlying()
	if flying == CooldownManagerUtils.playerFlying then return end
	CooldownManagerUtils.playerFlying = flying
	CooldownManagerUtils:ScheduleReminderUpdate()
end

function CooldownManagerUtils.EntryContainsSpell(entry, spellID)
	if entry.spellID == spellID then return true end
	for _, candidateSpellID in ipairs(entry.candidates) do
		if candidateSpellID == spellID then return true end
	end
	return false
end

function CooldownManagerUtils.IsForeverBattleShout(entry)
	return CooldownManagerUtils:IsForever() and CooldownManagerUtils.EntryContainsSpell(entry, 6673)
end

function CooldownManagerUtils.GetUnitSpecializationID(unit)
	if unit == "player" and type(GetSpecialization) == "function" and type(GetSpecializationInfo) == "function" then
		local specializationIndex = GetSpecialization()
		if specializationIndex then
			local ok, specializationID = pcall(GetSpecializationInfo, specializationIndex)
			if ok and not IsSecret(specializationID) and type(specializationID) == "number" then return specializationID end
		end
	end

	local specializationInfo = C_SpecializationInfo
	if specializationInfo and type(specializationInfo.GetInspectSpecialization) == "function" then
		local ok, specializationID = pcall(specializationInfo.GetInspectSpecialization, unit)
		if ok and not IsSecret(specializationID) and type(specializationID) == "number" and specializationID > 0 then return specializationID end
	end
end

function CooldownManagerUtils.IsForeverBattleShoutUnitEligible(unit, entry)
	if not CooldownManagerUtils.IsForeverBattleShout(entry) then return true end
	local specializationID = CooldownManagerUtils.GetUnitSpecializationID(unit)
	if specializationID then return CooldownManagerUtils.foreverBattleShoutSpecs[specializationID] == true end
	local ok, _, class = pcall(UnitClass, unit)
	return ok and not IsSecret(class) and CooldownManagerUtils.foreverBattleShoutFallbackClasses[class] == true
end

function CooldownManagerUtils.IsUnitInForeverBattleShoutRange(unit)
	if unit == "player" then return true end
	if type(UnitDistanceSquared) == "function" then
		local ok, distanceSquared, checkedDistance = pcall(UnitDistanceSquared, unit)
		if ok and not IsSecret(distanceSquared) and not IsSecret(checkedDistance) and checkedDistance == true and type(distanceSquared) == "number" then return distanceSquared <= 529 end
	end

	if type(CheckInteractDistance) == "function" and (type(InCombatLockdown) ~= "function" or not InCombatLockdown()) then
		local ok, inRange = pcall(CheckInteractDistance, unit, 4)
		if ok and not IsSecret(inRange) then return inRange == true end
	end
	return false
end

local function IsUnitInBuffRange(unit, entry)
	if CooldownManagerUtils.IsForeverBattleShout(entry) then return CooldownManagerUtils.IsUnitInForeverBattleShoutRange(unit) end
	if unit == "player" then return true end
	local checked = false
	if C_Spell and type(C_Spell.IsSpellInRange) == "function" then
		local spells = {entry.spellID}
		for _, spellID in ipairs(entry.candidates) do
			if spellID ~= entry.spellID then table.insert(spells, spellID) end
		end
		if type(entry.name) == "string" then table.insert(spells, entry.name) end
		for _, spell in ipairs(spells) do
			local ok, inRange = pcall(C_Spell.IsSpellInRange, spell, unit)
			if ok and not IsSecret(inRange) and type(inRange) == "boolean" then
				checked = true
				if inRange then return true end
			end
		end
	end

	if not checked and type(IsSpellInRange) == "function" and type(entry.name) == "string" then
		local ok, inRange = pcall(IsSpellInRange, entry.name, unit)
		if ok and not IsSecret(inRange) and inRange ~= nil then
			checked = true
			if inRange == 1 or inRange == true then return true end
		end
	end

	if checked then return false end
	if type(UnitInRange) == "function" then
		local ok, inRange, checkedRange = pcall(UnitInRange, unit)
		if ok and not IsSecret(inRange) and not IsSecret(checkedRange) and checkedRange == true then return inRange == true end
	end
	return true
end

local function GetUnitPaladinBlessingState(unit)
	local unknown = false
	for _, spellID in ipairs(GetPaladinBlessingAuraSpells()) do
		if IsAuraSecretNow(spellID) then
			unknown = true
		else
			local ok, aura = pcall(C_UnitAuras.GetUnitAuraBySpellID, unit, spellID)
			if not ok or IsSecret(aura) then
				unknown = true
			elseif aura then
				local sourceUnit = aura.sourceUnit
				if IsSecret(sourceUnit) then
					unknown = true
				elseif sourceUnit == "player" then
					return "present"
				end
			end
		end
	end
	return unknown and "unknown" or "missing"
end

function CooldownManagerUtils.GetPlayerPaladinBlessingState()
	local state = GetUnitPaladinBlessingState("player")
	if state ~= "unknown" then CooldownManagerUtils.paladinBlessingPresent = state == "present" end
	return CooldownManagerUtils.paladinBlessingPresent
end

function CooldownManagerUtils.GetPaladinAuraState()
	if not C_UnitAuras or type(C_UnitAuras.GetPlayerAuraBySpellID) ~= "function" then return end
	local unknown = false
	for _, family in ipairs(CooldownManagerUtils.PALADIN_AURA_FAMILIES) do
		for _, spellID in ipairs(family.spells) do
			if IsAuraSecretNow(spellID) then
				unknown = true
			else
				local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
				if not ok or IsSecret(aura) then
					unknown = true
				elseif aura then
					local sourceUnit = aura.sourceUnit
					if IsSecret(sourceUnit) then
						unknown = true
					elseif sourceUnit == "player" then
						CooldownManagerUtils.paladinAuraPresent = true
						return true
					end
				end
			end
		end

		local name = GetSpellNameSafe(family.spells[1])
		if name and type(C_UnitAuras.GetAuraDataBySpellName) == "function" then
			local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, "player", name, "HELPFUL|PLAYER")
			if not ok or IsSecret(aura) then
				unknown = true
			elseif aura then
				CooldownManagerUtils.paladinAuraPresent = true
				return true
			end
		end
	end

	if unknown then return CooldownManagerUtils.paladinAuraPresent end
	CooldownManagerUtils.paladinAuraPresent = false
	return false
end

CooldownManagerUtils.BUFF_TARGET_LEVEL_RANGE = 10
function CooldownManagerUtils.GetEntryMinBuffLevel(entry)
	if entry.minBuffLevel ~= nil then return entry.minBuffLevel or nil end
	local getLevel = C_Spell and C_Spell.GetSpellLevelLearned or _G.GetSpellLevelLearned
	local minLevel
	if type(getLevel) == "function" then
		for _, spellID in ipairs(entry.candidates) do
			if CooldownManagerUtils.IsSpellRankKnown(spellID) then
				local ok, level = pcall(getLevel, spellID)
				if ok and not IsSecret(level) and type(level) == "number" and level > 0 and (not minLevel or level < minLevel) then minLevel = level end
			end
		end
	end

	entry.minBuffLevel = minLevel or false
	return minLevel
end

function CooldownManagerUtils.IsUnitBuffLevelEligible(unit, entry)
	if unit == "player" or not CooldownManagerUtils:IsForever() then return true end
	local minLevel = CooldownManagerUtils.GetEntryMinBuffLevel(entry)
	if not minLevel then return true end
	local ok, level = pcall(UnitLevel, unit)
	if not ok or IsSecret(level) or type(level) ~= "number" or level <= 0 then return true end
	return level >= minLevel - CooldownManagerUtils.BUFF_TARGET_LEVEL_RANGE
end

function CooldownManagerUtils.GetUnitBuffState(unit, entry)
	if GetUnitFlag(UnitIsConnected, unit) == false or GetUnitFlag(UnitIsDeadOrGhost, unit) == true or GetUnitFlag(UnitIsVisible, unit) == false then return "unchecked" end
	if not CooldownManagerUtils.IsForeverBattleShoutUnitEligible(unit, entry) then return "unchecked" end
	if not CooldownManagerUtils.IsUnitBuffLevelEligible(unit, entry) then return "unchecked" end
	if not IsUnitInBuffRange(unit, entry) then return "unchecked" end
	if entry.paladinBlessing then return GetUnitPaladinBlessingState(unit) end
	local unknown = false
	for _, spellID in ipairs(entry.candidates) do
		if IsAuraSecretNow(spellID) then
			unknown = true
		else
			local ok, aura = pcall(C_UnitAuras.GetUnitAuraBySpellID, unit, spellID)
			if not ok or IsSecret(aura) then
				unknown = true
			elseif aura then
				return "present"
			end
		end
	end

	if CooldownManagerUtils.FindEntryAuraByName(unit, entry.name) then return "present" end
	return unknown and "unknown" or "missing"
end

function CooldownManagerUtils.IsPlayerSourceUnit(source)
	if IsSecret(source) then return nil end
	if source == nil or source == "player" then return true end
	if type(source) ~= "string" then return false end
	local unitOK, sameUnit = pcall(UnitIsUnit, source, "player")
	if not unitOK or IsSecret(sameUnit) then return nil end
	return sameUnit == true
end

function CooldownManagerUtils.GetSoulstoneState(entry)
	local unknown = false
	local getAura = C_UnitAuras and C_UnitAuras.GetUnitAuraBySpellID
	local auraIDs = type(getAura) == "function" and CooldownManagerUtils.SOULSTONE_AURAS or {}
	for _, unit in ipairs(GetGroupUnits() or {"player"}) do
		if GetUnitFlag(UnitExists, unit) then
			for _, spellID in ipairs(auraIDs) do
				local ok, aura = pcall(getAura, unit, spellID)
				if not ok or IsSecret(aura) then
					unknown = true
				elseif aura then
					local isOwn = CooldownManagerUtils.IsPlayerSourceUnit(aura.sourceUnit)
					if isOwn == nil then
						unknown = true
					elseif isOwn then
						TrackAuraExpiration(entry, aura, unit)
						return true, aura
					end
				end
			end

			local namedAura = CooldownManagerUtils.FindReadableAuraByName(unit, entry.name, "HELPFUL|PLAYER")
			if namedAura then
				TrackAuraExpiration(entry, namedAura, unit)
				return true, namedAura
			end
		end
	end

	if unknown then return nil end
	SetAuraExpiration(entry.spellID, nil)
	return false
end

function CooldownManagerUtils.IsBoostedRestUnavailable()
	if type(GetXPExhaustion) ~= "function" or type(UnitXPMax) ~= "function" then return false end
	local okRested, rested = pcall(GetXPExhaustion)
	local okMax, maxXP = pcall(UnitXPMax, "player")
	if not okRested or not okMax or IsSecret(rested) or IsSecret(maxXP) or type(rested) ~= "number" or type(maxXP) ~= "number" or maxXP <= 0 then return false end
	return rested / maxXP > CooldownManagerUtils.BOOSTED_REST_MAX_RESTED
end

CooldownManagerUtils.TANK_SHIELD_SPELLS = {467, 2947, 8316}
function CooldownManagerUtils.GetTankShieldNames()
	if CooldownManagerUtils.tankShieldNames then return CooldownManagerUtils.tankShieldNames end
	local names, complete = {}, true
	local doesExist = C_Spell and type(C_Spell.DoesSpellExist) == "function" and C_Spell.DoesSpellExist
	for _, spellID in ipairs(CooldownManagerUtils.TANK_SHIELD_SPELLS) do
		local name = GetSpellNameSafe(spellID)
		if name then
			names[name] = true
		elseif not doesExist or doesExist(spellID) then
			complete = false
		end
	end

	if complete then CooldownManagerUtils.tankShieldNames = names end
	return names
end

function CooldownManagerUtils.UpdateTankShieldState(entry)
	entry.tankOnly = false
	local names = CooldownManagerUtils.GetTankShieldNames()
	if not names[entry.name] or not C_UnitAuras or type(C_UnitAuras.GetAuraDataBySpellName) ~= "function" or type(UnitGroupRolesAssigned) ~= "function" then return false end
	local units = GetGroupUnits() or {"player"}
	local tanks = {}
	for _, unit in ipairs(units) do
		local ok, role = pcall(UnitGroupRolesAssigned, unit)
		if ok and not IsSecret(role) and role == "TANK" and GetUnitFlag(UnitExists, unit) then table.insert(tanks, unit) end
	end
	if #tanks == 0 then return false end
	entry.tankOnly = true
	local total, have, missing, unknown = 0, 0, 0, false
	for _, unit in ipairs(tanks) do
		if GetUnitFlag(UnitIsConnected, unit) ~= false and GetUnitFlag(UnitIsDeadOrGhost, unit) ~= true and GetUnitFlag(UnitIsVisible, unit) ~= false and IsUnitInBuffRange(unit, entry) then
			total = total + 1
			local present, unreadable = false, false
			for name in pairs(names) do
				local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, "HELPFUL")
				if not ok or IsSecret(aura) then
					unreadable = true
				elseif aura then
					present = true
				end
			end
			if present then
				have = have + 1
			elseif unreadable then
				unknown = true
			else
				missing = missing + 1
			end
		end
	end
	local cached = groupBuffCache[entry.spellID]
	if not unknown or missing > 0 then
		groupBuffCache[entry.spellID] = {total = total, have = have, missing = missing, tankOnly = true}
	elseif not cached or not cached.tankOnly then
		groupBuffCache[entry.spellID] = nil
	end
	return true
end

function CooldownManagerUtils.UpdateGroupBuffState(entry, sharedPaladinState, checkGroupBuffs)
	if CooldownManagerUtils.UpdateTankShieldState(entry) then return end
	if entry.paladinBlessing and sharedPaladinState and sharedPaladinState.resolved then
		groupBuffCache[entry.spellID] = sharedPaladinState.state
		return
	end

	local units = checkGroupBuffs ~= false and entry.groupBuff and C_UnitAuras and type(C_UnitAuras.GetUnitAuraBySpellID) == "function" and GetGroupUnits()
	if not units then
		groupBuffCache[entry.spellID] = nil
		if entry.paladinBlessing and sharedPaladinState then
			sharedPaladinState.resolved = true
			sharedPaladinState.state = nil
		end
		return
	end

	local total, have, missing, unknown = 0, 0, 0, false
	for _, unit in ipairs(units) do
		if GetUnitFlag(UnitExists, unit) then
			local state = CooldownManagerUtils.GetUnitBuffState(unit, entry)
			if state ~= "unchecked" then total = total + 1 end
			if state == "present" then
				have = have + 1
			elseif state == "missing" then
				missing = missing + 1
			elseif state == "unknown" then
				unknown = true
			end
		end
	end

	local cached = groupBuffCache[entry.spellID]
	if unknown then
		if cached then
			cached.total = total
			cached.have = math.min(cached.have, total)
		end

		if entry.paladinBlessing and sharedPaladinState then
			sharedPaladinState.resolved = true
			sharedPaladinState.state = cached
		end
		return
	end

	local state = {
		total = total,
		have = have,
		missing = missing
	}

	groupBuffCache[entry.spellID] = state
	if entry.paladinBlessing and sharedPaladinState then
		sharedPaladinState.resolved = true
		sharedPaladinState.state = state
	end
end

function CooldownManagerUtils.IsGroupBuffMissing(entry)
	local state = groupBuffCache[entry.spellID]
	return state ~= nil and state.missing > 0
end

function CooldownManagerUtils.EntryMatchesSpell(entry, spellID, spellName)
	if entry.spellID == spellID or (spellName and entry.name == spellName) then return true end
	for _, candidateSpellID in ipairs(entry.candidates) do
		if candidateSpellID == spellID then return true end
	end
	return false
end

CooldownManagerUtils.spellCooldownCache = {}
CooldownManagerUtils.spellCooldownCacheGen = 0
function CooldownManagerUtils.InvalidateSpellCooldownCache()
	CooldownManagerUtils.spellCooldownCacheGen = CooldownManagerUtils.spellCooldownCacheGen + 1
end

function CooldownManagerUtils.GetSpellCooldownState(spellID)
	if not C_Spell then return false end
	local now = GetTime()
	local gen = CooldownManagerUtils.spellCooldownCacheGen
	local cache = CooldownManagerUtils.spellCooldownCache
	local slot = cache[spellID]
	if slot and slot.time == now and slot.gen == gen then return slot[1], slot[2], slot[3], slot[4], slot[5], slot[6], slot[7] end
	if not slot then
		slot = {}
		cache[spellID] = slot
	end

	local onCooldown, durationObject, startTime, duration, modRate, isSecret, secretIsZero = false
	local resolved = false
	if C_Spell.GetSpellCooldownDuration then
		local ok, durObj = pcall(C_Spell.GetSpellCooldownDuration, spellID, true)
		if ok and durObj and durObj.IsZero then
			local zeroOK, isZero = pcall(durObj.IsZero, durObj)
			if zeroOK and not IsSecret(isZero) then
				resolved = true
				if not isZero then
					onCooldown, durationObject = true, durObj
				end
			elseif zeroOK then
				resolved = true
				onCooldown, durationObject, isSecret, secretIsZero = false, durObj, true, isZero
			end
		end
	end

	if not resolved and C_Spell.GetSpellCooldown then
		local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
		if ok and type(info) == "table" and (IsSecret(info.isOnGCD) or info.isOnGCD ~= true) and (IsSecret(info.isEnabled) or info.isEnabled ~= false) then
			local start, length = info.startTime, info.duration
			if IsSecret(start) or IsSecret(length) then
				onCooldown = not IsSecret(info.isActive) and info.isActive == true
			elseif type(start) == "number" and type(length) == "number" and start > 0 and length > 1.5 and start + length > now then
				onCooldown = true
				startTime = start
				duration = length
				modRate = not IsSecret(info.modRate) and info.modRate or 1
			end
		end
	end

	slot.time = now
	slot.gen = gen
	slot[1], slot[2], slot[3], slot[4], slot[5], slot[6], slot[7] = onCooldown, durationObject, startTime, duration, modRate, isSecret, secretIsZero
	return onCooldown, durationObject, startTime, duration, modRate, isSecret, secretIsZero
end

function CooldownManagerUtils.IsReactiveSpellUsable(spellID, allowInsufficientPower)
	local isSpellUsable = C_Spell and C_Spell.IsSpellUsable or _G.IsUsableSpell
	if type(isSpellUsable) ~= "function" then return false end
	local ok, usable, insufficientPower = pcall(isSpellUsable, spellID)
	if not ok or IsSecret(usable) then return false end
	if usable == true then return true end
	return allowInsufficientPower == true and not IsSecret(insufficientPower) and insufficientPower == true
end

function CooldownManagerUtils.GetTargetAbilityState(entry, family)
	if not CooldownManagerUtils.HasAttackableTarget() then return false end
	local spellID = CooldownManagerUtils:GetDisplaySpellID(entry)
	if not CooldownManagerUtils.IsReactiveSpellUsable(spellID, family.execute) then return false end
	if family.readyOnly then
		local onCooldown, _, _, _, _, secret, isZero = CooldownManagerUtils.GetSpellCooldownState(spellID)
		if not secret then return not onCooldown end
		local evaluate = C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean
		if not evaluate then return false end
		local ok, alpha = pcall(evaluate, isZero, 1, 0)
		if ok then return true, alpha end
		return false
	end

	if type(UnitHealthPercent) ~= "function" or not C_CurveUtil or not C_CurveUtil.CreateCurve or not Enum or not Enum.LuaCurveType or not Enum.LuaCurveType.Step then return false end
	if not CooldownManagerUtils.executeHealthCurve then
		local curve = C_CurveUtil.CreateCurve()
		curve:SetType(Enum.LuaCurveType.Step)
		curve:AddPoint(0, 1)
		curve:AddPoint(0.20000001, 0)
		CooldownManagerUtils.executeHealthCurve = curve
	end

	local ok, alpha = pcall(UnitHealthPercent, "target", false, CooldownManagerUtils.executeHealthCurve)
	if not ok then return false end
	if IsSecret(alpha) then return true, alpha end
	return alpha == 1
end

function CooldownManagerUtils.HasInsufficientPower(spellID)
	local isSpellUsable = C_Spell and C_Spell.IsSpellUsable or _G.IsUsableSpell
	if type(isSpellUsable) ~= "function" then return false end
	local ok, _, insufficientPower = pcall(isSpellUsable, spellID)
	if not ok or IsSecret(insufficientPower) then return false end
	return insufficientPower == true
end

function CooldownManagerUtils.IsCooldownAboveDisplayTime(spellID, threshold)
	if not threshold or threshold <= 0 then return false end
	local onCooldown, durationObject, startTime, duration, modRate = CooldownManagerUtils.GetSpellCooldownState(spellID)
	local remaining
	if durationObject and durationObject.GetRemainingDuration then
		local ok, value = pcall(durationObject.GetRemainingDuration, durationObject)
		if ok and not IsSecret(value) and type(value) == "number" then remaining = value end
	elseif onCooldown and startTime and duration then
		remaining = startTime + duration / (modRate or 1) - GetTime()
	end
	if not remaining or remaining <= threshold then return false end
	local at = GetTime() + remaining - threshold
	local addon = CooldownManagerUtils
	addon.cooldownDisplayUpdates = addon.cooldownDisplayUpdates or {}
	local pending = addon.cooldownDisplayUpdates[spellID]
	if not pending or at < pending - 0.05 then
		addon.cooldownDisplayUpdates[spellID] = at
		C_Timer.After(math.max(at - GetTime(), 0) + 0.01, function()
			if CooldownManagerUtils.cooldownDisplayUpdates[spellID] ~= at then return end
			CooldownManagerUtils.cooldownDisplayUpdates[spellID] = nil
			CooldownManagerUtils:ScheduleReminderUpdate()
		end)
	end
	return true
end

function CooldownManagerUtils.UpdateCooldownDisplayAlpha(cooldown)
	local threshold = cooldown.displayTime or 0
	local target = cooldown:GetParent()
	local maxAlpha = target.entryVisibilityAlpha or 1
	cooldown:SetAlpha(threshold > 0 and 1 or 0)
	if cooldown.useVisibilityAlpha then
		if IsSecret(cooldown.visibilityAlpha) then
			if not pcall(target.SetAlpha, target, cooldown.visibilityAlpha) then target:SetAlpha(0) end
			if target.Overlay then target.Overlay:SetAlpha(maxAlpha) end
			if target.CountFrame then target.CountFrame:SetAlpha(maxAlpha) end
		else
			local alpha = (tonumber(cooldown.visibilityAlpha) or 0) * maxAlpha
			target:SetAlpha(alpha)
		end
		return
	end

	if threshold <= 0 or not cooldown.filterIcon or not cooldown.displayDuration and not cooldown.displayEndTime then target:SetAlpha(maxAlpha) return end
	local durationObject = cooldown.displayDuration
	if durationObject and durationObject.EvaluateRemainingDuration and C_CurveUtil and C_CurveUtil.CreateCurve then
		if cooldown.displayCurveThreshold ~= threshold or cooldown.displayCurveAlpha ~= maxAlpha then
			local curve = C_CurveUtil.CreateCurve()
			curve:AddPoint(0, maxAlpha)
			curve:AddPoint(threshold, maxAlpha)
			curve:AddPoint(threshold + 0.001, 0)
			cooldown.displayCurve = curve
			cooldown.displayCurveThreshold = threshold
			cooldown.displayCurveAlpha = maxAlpha
		end
		local ok, alpha = pcall(durationObject.EvaluateRemainingDuration, durationObject, cooldown.displayCurve)
		if ok and pcall(target.SetAlpha, target, alpha) then return end
	end
	local remaining
	if durationObject and durationObject.GetRemainingDuration then
		local ok, value = pcall(durationObject.GetRemainingDuration, durationObject)
		if ok and not IsSecret(value) and type(value) == "number" then remaining = value end
	elseif cooldown.displayEndTime then
		remaining = cooldown.displayEndTime - GetTime()
	end
	target:SetAlpha(remaining and remaining <= threshold and maxAlpha or 0)
end

function CooldownManagerUtils.UpdateIconCooldown(icon, spellID, showTimer, displayTime)
	local cooldown = icon.Cooldown
	cooldown.updating = true
	cooldown:SetHideCountdownNumbers(not showTimer)
	local onCooldown, durationObject, startTime, duration, modRate, isSecret, secretIsZero = CooldownManagerUtils.GetSpellCooldownState(spellID)
	cooldown.displayTime = displayTime or 0
	cooldown.filterIcon = showTimer and not editModeActive
	cooldown.displayDuration = durationObject
	cooldown.displayEndTime = startTime and duration and startTime + duration / (modRate or 1) or nil
	cooldown.displayElapsed = 0
	CooldownManagerUtils.UpdateCooldownDisplayAlpha(cooldown)
	if (onCooldown or isSecret) and durationObject and cooldown.SetCooldownFromDurationObject then
		cooldown:SetCooldownFromDurationObject(durationObject)
	elseif onCooldown and startTime then
		cooldown:SetCooldown(startTime, duration, modRate or 1)
	else
		cooldown:Clear()
	end

	cooldown.updating = nil
	return onCooldown, isSecret, secretIsZero
end

function CooldownManagerUtils.SetIconDesaturation(texture, desaturated, isSecret, secretIsZero)
	if desaturated or not isSecret then
		texture:SetDesaturated(desaturated == true)
		return
	end

	local evaluate = C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean
	if type(evaluate) ~= "function" then
		texture:SetDesaturated(false)
		return
	end

	local ok, value = pcall(evaluate, secretIsZero, 0, 1)
	if not ok or not pcall(texture.SetDesaturation, texture, value) then texture:SetDesaturated(false) end
end

function CooldownManagerUtils.UpdateIconGlow(icon, show, birth, cooldownSecret, secretIsZero)
	local alert = icon.SpellAlert
	if not show then
		if alert then
			alert.ProcStartAnim:Stop()
			alert.ProcLoop:Stop()
			alert:Hide()
		end
		return
	end

	if not alert then
		alert = CreateFrame("Frame", nil, icon, "ActionButtonSpellAlertTemplate")
		local alertSize = icon:GetWidth() * 1.4
		alert:SetSize(alertSize, alertSize)
		alert:SetPoint("CENTER")
		alert:SetFrameLevel(icon.Cooldown:GetFrameLevel() + 1)
		alert:HookScript("OnShow", function(self) if not self.ProcStartAnim:IsPlaying() and not self.ProcLoop:IsPlaying() then self.ProcLoop:Play() end end)
		icon.SpellAlert = alert
		birth = true
	end

	if not alert:IsShown() then
		alert:Show()
		birth = true
	end

	local alpha = 1
	if cooldownSecret then
		alpha = 0
		local evaluate = C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean
		if type(evaluate) == "function" then
			local ok, value = pcall(evaluate, secretIsZero, 1, 0)
			if ok then alpha = value end
		end
	end

	if not pcall(alert.SetAlpha, alert, alpha) then alert:SetAlpha(0) end
	if not alert:IsVisible() then return end
	if birth then
		alert.ProcLoop:Stop()
		alert.ProcStartAnim:Play()
	elseif not alert.ProcStartAnim:IsPlaying() and not alert.ProcLoop:IsPlaying() then
		alert.ProcLoop:Play()
	end
end

function CooldownManagerUtils.ScheduleExpiryWarning(warningAt)
	local pending = CooldownManagerUtils.expiryWarningAt
	if pending and pending > GetTime() and pending <= warningAt then return end
	CooldownManagerUtils.expiryWarningAt = warningAt
	C_Timer.After(math.max(warningAt - GetTime(), 0) + TIMING.AURA_EXPIRY_GRACE, function()
		if CooldownManagerUtils.expiryWarningAt == warningAt then CooldownManagerUtils.expiryWarningAt = nil end
		CooldownManagerUtils:ScheduleReminderUpdate()
	end)
end

CooldownManagerUtils.SHAMAN_SHIELD_EXTRA_SPELLS = {192106}
CooldownManagerUtils.SHAMAN_SHIELD_NAME_SPELLS = {324, 192106, 408510, 52127}
function CooldownManagerUtils.GetShamanShieldSpellLookup()
	if CooldownManagerUtils.shamanShieldSpellLookup then return CooldownManagerUtils.shamanShieldSpellLookup end
	local lookup = {}
	for _, definition in ipairs(HIT_CHARGE_AURAS.SHAMAN) do
		for _, shieldSpellID in ipairs(definition.spells) do
			lookup[shieldSpellID] = true
		end
	end

	for _, shieldSpellID in ipairs(CooldownManagerUtils.SHAMAN_SHIELD_EXTRA_SPELLS) do
		lookup[shieldSpellID] = true
	end

	CooldownManagerUtils.shamanShieldSpellLookup = lookup
	return lookup
end

function CooldownManagerUtils.IsShamanShieldName(spellName)
	if type(spellName) ~= "string" then return false end
	for _, shieldSpellID in ipairs(CooldownManagerUtils.SHAMAN_SHIELD_NAME_SPELLS) do
		if spellName == GetSpellNameSafe(shieldSpellID) then return true end
	end
	return false
end

function CooldownManagerUtils.IsShamanShieldSpell(spellID, spellName)
	if type(spellID) == "number" and CooldownManagerUtils.GetShamanShieldSpellLookup()[spellID] == true then return true end
	return CooldownManagerUtils.IsShamanShieldName(spellName or GetSpellNameSafe(spellID))
end

CooldownManagerUtils.entryKindCache = setmetatable({}, {
	__mode = "k"
})

CooldownManagerUtils.ENTRY_KIND_NAME_SPELLS = {324, 192106, 408510, 52127, 168, 7302, 6117, 30482}
function CooldownManagerUtils.GetEntryKind(entry)
	local cache = CooldownManagerUtils.entryKindCache
	local kind = cache[entry]
	local count = #entry.candidates
	local now = GetTime()
	if kind and kind.count == count and kind.name == entry.name and kind.spellID == entry.spellID and (not kind.retryAt or now < kind.retryAt) then return kind end
	kind = kind or {}
	kind.count, kind.name, kind.spellID = count, entry.name, entry.spellID
	kind.shamanShield = CooldownManagerUtils.ComputeShamanShieldEntry(entry)
	kind.mageArmor = CooldownManagerUtils.ComputeMageArmorEntry(entry)
	kind.retryAt = nil
	local doesExist = C_Spell and type(C_Spell.DoesSpellExist) == "function" and C_Spell.DoesSpellExist
	for _, spellID in ipairs(CooldownManagerUtils.ENTRY_KIND_NAME_SPELLS) do
		if GetSpellNameSafe(spellID) == nil and (not doesExist or doesExist(spellID)) then kind.retryAt = now + 5 end
	end

	cache[entry] = kind
	return kind
end

function CooldownManagerUtils.IsShamanShieldEntry(entry)
	return CooldownManagerUtils.GetEntryKind(entry).shamanShield
end

function CooldownManagerUtils.IsMageArmorEntry(entry)
	return CooldownManagerUtils.GetEntryKind(entry).mageArmor
end

function CooldownManagerUtils.ComputeShamanShieldEntry(entry)
	if CooldownManagerUtils.IsShamanShieldSpell(entry.spellID, entry.name) then return true end
	for _, candidateSpellID in ipairs(entry.candidates) do
		if CooldownManagerUtils.IsShamanShieldSpell(candidateSpellID) then return true end
	end
	return false
end

function CooldownManagerUtils.GetShamanShieldState(selected)
	if CooldownManagerUtils.GetPlayerClass() ~= "SHAMAN" then return end
	local unknown = false
	if C_UnitAuras and type(C_UnitAuras.GetPlayerAuraBySpellID) == "function" then
		for spellID in pairs(CooldownManagerUtils.GetShamanShieldSpellLookup()) do
			if IsAuraSecretNow(spellID) then
				unknown = true
			else
				local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
				if not ok or IsSecret(aura) then
					unknown = true
				elseif aura then
					return true
				end
			end
		end
	end

	local checkedNames = {}
	for _, spellID in ipairs(CooldownManagerUtils.SHAMAN_SHIELD_NAME_SPELLS) do
		local name = GetSpellNameSafe(spellID)
		if name and not checkedNames[name] then
			checkedNames[name] = true
			if CooldownManagerUtils.FindReadableAuraByName("player", name) then return true end
		end
	end

	local selectedUnknown = false
	for spellID in pairs(selected) do
		local entry = GetSavedEntry(spellID)
		if entry and CooldownManagerUtils.IsShamanShieldEntry(entry) then
			local present = GetAuraState(entry)
			if present ~= nil then presenceCache[entry.spellID] = present end
			if presenceCache[entry.spellID] == true then return true end
			if presenceCache[entry.spellID] == nil then selectedUnknown = true end
		end
	end

	if not unknown then
		CooldownManagerUtils.shamanShieldCastOnly = nil
		return false
	end

	if CooldownManagerUtils.shamanShieldCastOnly then return true end
	if selectedUnknown then return nil end
	return false
end

CooldownManagerUtils.MAGE_ARMOR_SPELLS = {168, 7300, 7301, 7302, 7320, 10219, 10220, 27124, 43008, 6117, 22782, 22783, 27125, 43023, 43024, 30482, 43045, 43046}
CooldownManagerUtils.MAGE_ARMOR_BASE_SPELLS = {168, 7302, 6117, 30482}
function CooldownManagerUtils.IsMageArmorSpell(spellID)
	if type(spellID) ~= "number" then return false end
	if not CooldownManagerUtils.mageArmorSpellLookup then
		local lookup = {}
		for _, armorSpellID in ipairs(CooldownManagerUtils.MAGE_ARMOR_SPELLS) do
			lookup[armorSpellID] = true
		end

		CooldownManagerUtils.mageArmorSpellLookup = lookup
	end
	return CooldownManagerUtils.mageArmorSpellLookup[spellID] == true
end

function CooldownManagerUtils.ComputeMageArmorEntry(entry)
	if CooldownManagerUtils.IsMageArmorSpell(entry.spellID) then return true end
	if entry.name then
		for _, spellID in ipairs(CooldownManagerUtils.MAGE_ARMOR_BASE_SPELLS) do
			if entry.name == GetSpellNameSafe(spellID) then return true end
		end
	end

	for _, candidateSpellID in ipairs(entry.candidates) do
		if CooldownManagerUtils.IsMageArmorSpell(candidateSpellID) then return true end
	end
	return false
end

function CooldownManagerUtils.GetMageArmorState(selected)
	local _, class = UnitClass("player")
	if class ~= "MAGE" then return end
	local unknown = false
	if C_UnitAuras and type(C_UnitAuras.GetPlayerAuraBySpellID) == "function" then
		for _, spellID in ipairs(CooldownManagerUtils.MAGE_ARMOR_SPELLS) do
			if IsAuraSecretNow(spellID) then
				unknown = true
			else
				local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
				if not ok or IsSecret(aura) then
					unknown = true
				elseif aura then
					return true
				end
			end
		end
	end

	for _, spellID in ipairs(CooldownManagerUtils.MAGE_ARMOR_BASE_SPELLS) do
		local name = GetSpellNameSafe(spellID)
		if name and CooldownManagerUtils.FindReadableAuraByName("player", name) then return true end
	end

	for spellID in pairs(selected) do
		local entry = GetSavedEntry(spellID)
		if entry and CooldownManagerUtils.IsMageArmorEntry(entry) then
			local present = GetAuraState(entry)
			if present ~= nil then presenceCache[entry.spellID] = present end
			if presenceCache[entry.spellID] == true then return true end
			if presenceCache[entry.spellID] == nil then unknown = true end
		end
	end

	if unknown then return nil end
	return false
end

CooldownManagerUtils.REMINDER_BAR_SCRATCH_KEYS = {"entries", "seenEntries", "sharedPaladinState", "sharedPaladinSealState", "sharedHunterAspectState", "sharedShamanShieldState", "sharedMinimapTrackingState", "expiringEntries", "visibleEntries", "visibilityAlphas", "entryAlphas", "enchantEntries", "enchantAuras"}
CooldownManagerUtils.reminderBarScratch = {}
function CooldownManagerUtils.GetReminderBarScratch(reminderType)
	local scratch = CooldownManagerUtils.reminderBarScratch[reminderType]
	if not scratch then
		scratch = {}
		for _, key in ipairs(CooldownManagerUtils.REMINDER_BAR_SCRATCH_KEYS) do
			scratch[key] = {}
		end

		CooldownManagerUtils.reminderBarScratch[reminderType] = scratch
		return scratch
	end

	for _, key in ipairs(CooldownManagerUtils.REMINDER_BAR_SCRATCH_KEYS) do
		wipe(scratch[key])
	end
	return scratch
end

function CooldownManagerUtils:UpdateReminderBarType(reminderType)
	local frame = self:CreateReminderBar(reminderType)
	local visibilityAllowed, barAlpha = true, frame.baseOpacity or 1
	if CooldownManagerUtils.EvaluateBarVisibility then
		visibilityAllowed, barAlpha = CooldownManagerUtils.EvaluateBarVisibility(frame)
	elseif Enum and Enum.CooldownViewerVisibleSetting then
		local visibleSetting = frame.visibleSetting
		if visibleSetting == Enum.CooldownViewerVisibleSetting.InCombat then
			visibilityAllowed = InCombatLockdown() and true or false
		elseif visibleSetting == Enum.CooldownViewerVisibleSetting.Hidden then
			visibilityAllowed = false
		end
	end

	frame.visibilityAllowed = visibilityAllowed
	if editModeActive then
		frame:SetAlpha(frame.baseOpacity or 1)
	elseif visibilityAllowed then
		frame:SetAlpha(barAlpha)
	else
		frame:Hide()
	end
	if reminderType == "active" then return CooldownManagerUtils.UpdateActiveBuffBar(frame, visibilityAllowed) end
	if reminderType == "bars" then return CooldownManagerUtils.UpdateTrackedBarFrame(frame, visibilityAllowed) end
	local profile = self:GetProfile()
	local selected = profile.selected
	local scratch = CooldownManagerUtils.GetReminderBarScratch(reminderType)
	local entries = scratch.entries
	local seenEntries = scratch.seenEntries
	local sharedPaladinState = scratch.sharedPaladinState
	local sharedPaladinSealState = scratch.sharedPaladinSealState
	local sharedHunterAspectState = scratch.sharedHunterAspectState
	local sharedShamanShieldState = scratch.sharedShamanShieldState
	local sharedMinimapTrackingState = scratch.sharedMinimapTrackingState
	local expiringEntries = scratch.expiringEntries
	local visibleEntries = scratch.visibleEntries
	local visibilityAlphas = scratch.visibilityAlphas
	local entryAlphas = scratch.entryAlphas
	local enchantEntries = scratch.enchantEntries
	local enchantAuras = scratch.enchantAuras
	local useAbilityAuraContainer = reminderType == "ability" and not editModeActive and not frame.auraContainerUnsupported
	local warningTime = reminderType == "expiring" and self:GetExpiryWarningTime()
	local layouts = profile.layout
	local playerClass = self.GetPlayerClass()
	if editModeActive or (GetUnitFlag(UnitIsDeadOrGhost, "player") ~= true and not self.IsPlayerFlying()) then
		local hasSelectedEntries = false
		local itemEnchantShown = false
		local tankShieldNames
		for spellID in pairs(selected) do
			local entry = GetSavedEntry(spellID)
			local available = self.availableBuffsBySpellID
			if entry and available and next(available) ~= nil and available[entry.spellID] ~= entry then entry = nil end
			if entry and entry.enchantProc and not self:IsEnchantProcOwned(entry.enchantProc) then entry = nil end
			local entryLayout = entry and layouts[entry.spellID]
			local entryBarType = entry and (entry.reactiveAbility and "ability" or entryLayout and entryLayout.category == "expiringBuff" and "expiring" or "buff")
			if entry and entry.isLearned ~= false and entryBarType == reminderType and not seenEntries[entry] then
				seenEntries[entry] = true
				hasSelectedEntries = true
				local entryAllowed, entryAlpha = true, 1
				if not editModeActive and CooldownManagerUtils.EvaluateEntryVisibility then
					entryAllowed, entryAlpha = CooldownManagerUtils.EvaluateEntryVisibility(entry, false)
				end
				entryAlphas[entry] = entryAlpha
				local show, targetAura
				local skipOverrides = false
				if not entryAllowed then
					show = false
					skipOverrides = true
				elseif entry.enchantProc or entry.auraProc then
					show = CooldownManagerUtils.EvaluateAbilityEnchantEntry(frame, entry, useAbilityAuraContainer, enchantEntries, enchantAuras)
					skipOverrides = true
				elseif entry.targetDebuff then
					local present
					present, targetAura = CooldownManagerUtils.GetTargetDebuff(entry)
					show = present == false
					skipOverrides = true
				elseif entry.reactiveAbility then
					local present, alpha = CooldownManagerUtils.GetReactiveAbilityState(entry)
					if present ~= nil then CooldownManagerUtils.reactivePresenceCache[entry.spellID] = present end
					show = CooldownManagerUtils.reactivePresenceCache[entry.spellID] == true
					visibilityAlphas[entry] = alpha
					skipOverrides = true
				elseif entry.minimapTracking then
					if not sharedMinimapTrackingState.resolved then
						sharedMinimapTrackingState.present = GetMinimapTrackingState()
						sharedMinimapTrackingState.resolved = true
					end
					if sharedMinimapTrackingState.present ~= nil then presenceCache[entry.spellID] = sharedMinimapTrackingState.present end
					show = presenceCache[entry.spellID] == false
					entry.tankOnly = false
					if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
					skipOverrides = true
				elseif entry.ammo then
					local present = CooldownManagerUtils.GetAmmoState(entry)
					if present ~= nil then presenceCache[entry.spellID] = present end
					show = presenceCache[entry.spellID] == false
					entry.tankOnly = false
					if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
					skipOverrides = true
				elseif entry.healthstone then
					local present = CooldownManagerUtils.GetHealthstoneState()
					if present ~= nil then presenceCache[entry.spellID] = present end
					show = presenceCache[entry.spellID] == false
					entry.tankOnly = false
					if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
					skipOverrides = true
				elseif not editModeActive and entry.hunterAspect then
					if not sharedHunterAspectState.resolved then
						sharedHunterAspectState.present = GetHunterAspectState()
						sharedHunterAspectState.resolved = true
					end
					if sharedHunterAspectState.present ~= nil then
						show = not sharedHunterAspectState.present
						entry.tankOnly = false
						if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
						skipOverrides = true
					end
				elseif not editModeActive and entry.paladinSeal then
					if not sharedPaladinSealState.resolved then
						sharedPaladinSealState.present = GetPaladinSealState()
						sharedPaladinSealState.resolved = true
					end
					if sharedPaladinSealState.present ~= nil then
						show = not sharedPaladinSealState.present
						entry.tankOnly = false
						if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
						skipOverrides = true
					end
				elseif not editModeActive and entry.paladinAura then
					if not sharedPaladinSealState.auraResolved then
						sharedPaladinSealState.auraPresent = CooldownManagerUtils.GetPaladinAuraState()
						sharedPaladinSealState.auraResolved = true
					end
					if sharedPaladinSealState.auraPresent ~= nil then
						show = not sharedPaladinSealState.auraPresent
						entry.tankOnly = false
						if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
						skipOverrides = true
					end
				end

				if not skipOverrides then
					local present = GetAuraState(entry)
					if present ~= nil then presenceCache[entry.spellID] = present end
					if not tankShieldNames then tankShieldNames = CooldownManagerUtils.GetTankShieldNames() end
					if entry.groupBuff or tankShieldNames[entry.name] then
						CooldownManagerUtils.UpdateGroupBuffState(entry, sharedPaladinState, frame.checkGroupBuffs)
					else
						entry.tankOnly = false
						if groupBuffCache[entry.spellID] ~= nil then groupBuffCache[entry.spellID] = nil end
					end
					local cached = presenceCache[entry.spellID]
					local unknownAura = cached == nil and not entry.weaponEnchant and not entry.minimapTracking and not entry.ammo and not entry.healthstone
					show = cached == false or unknownAura or CooldownManagerUtils.IsGroupBuffMissing(entry)
				end

				if not skipOverrides and (entry.tankOnly or entry.paladinBlessing and frame.checkGroupBuffs and IsInGroup()) then
					show = CooldownManagerUtils.IsGroupBuffMissing(entry)
				elseif not skipOverrides and entry.paladinBlessing then
					if not sharedPaladinState.selfResolved then
						sharedPaladinState.selfPresent = CooldownManagerUtils.GetPlayerPaladinBlessingState()
						sharedPaladinState.selfResolved = true
					end

					if sharedPaladinState.selfPresent ~= nil then show = not sharedPaladinState.selfPresent end
				end

				if not skipOverrides and entry.paladinAura then
					if not sharedPaladinSealState.auraResolved then
						sharedPaladinSealState.auraPresent = CooldownManagerUtils.GetPaladinAuraState()
						sharedPaladinSealState.auraResolved = true
					end

					if sharedPaladinSealState.auraPresent ~= nil then show = not sharedPaladinSealState.auraPresent end
				end

				if not skipOverrides and entry.paladinSeal then
					if not sharedPaladinSealState.resolved then
						sharedPaladinSealState.present = GetPaladinSealState()
						sharedPaladinSealState.resolved = true
					end

					if sharedPaladinSealState.present ~= nil then show = not sharedPaladinSealState.present end
				end

				if not skipOverrides and entry.hunterAspect then
					if not sharedHunterAspectState.resolved then
						sharedHunterAspectState.present = GetHunterAspectState()
						sharedHunterAspectState.resolved = true
					end

					if sharedHunterAspectState.present ~= nil then show = not sharedHunterAspectState.present end
				end

				if not skipOverrides and playerClass == "SHAMAN" and CooldownManagerUtils.IsShamanShieldEntry(entry) then
					if not sharedShamanShieldState.resolved then
						sharedShamanShieldState.present = CooldownManagerUtils.GetShamanShieldState(selected)
						sharedShamanShieldState.resolved = true
					end

					if sharedShamanShieldState.present ~= nil then show = not sharedShamanShieldState.present end
				end

				if not skipOverrides and playerClass == "MAGE" and CooldownManagerUtils.IsMageArmorEntry(entry) then
					if not sharedShamanShieldState.mageArmorResolved then
						sharedShamanShieldState.mageArmorPresent = CooldownManagerUtils.GetMageArmorState(selected)
						sharedShamanShieldState.mageArmorResolved = true
					end

					if sharedShamanShieldState.mageArmorPresent ~= nil then show = not sharedShamanShieldState.mageArmorPresent end
				end

				if show and frame.combineWeaponItems and entry.weaponEnchant and GetWeaponEnchantEntryKind(entry) == "item" then
					if itemEnchantShown then show = false end
					itemEnchantShown = true
				end

				if not show and entryAllowed and warningTime and not entry.reactiveAbility then
					local expirationTime, duration
					if entry.targetDebuff then
						if targetAura and not IsSecret(targetAura.expirationTime) and not IsSecret(targetAura.duration) then
							expirationTime, duration = targetAura.expirationTime, targetAura.duration
						end
					elseif entry.paladinSeal then
						expirationTime, duration = sharedPaladinSealState.present and paladinSealExpiration, paladinSealDuration
					elseif entry.hunterAspect then
						expirationTime, duration = sharedHunterAspectState.present and hunterAspectExpiration, hunterAspectDuration
					elseif not entry.tankOnly and not entry.minimapTracking and not entry.weaponEnchant and not entry.ammo and not entry.healthstone and presenceCache[entry.spellID] == true then
						expirationTime, duration = auraExpirationCache[entry.spellID], GetLearnedAuras().durations[entry.spellID]
					end

					local remaining = expirationTime and expirationTime - GetTime()
					if remaining and remaining > 0 then
						if remaining <= warningTime then
							show = true
							if not duration or duration < remaining then duration = remaining end
							if duration > warningTime then duration = warningTime end
							local expiringState = entry.expiringState or {}
							entry.expiringState = expiringState
							expiringState.expirationTime = expirationTime
							expiringState.duration = duration
							expiringEntries[entry] = expiringState
						else
							CooldownManagerUtils.ScheduleExpiryWarning(expirationTime - warningTime)
						end
					end
				end

				if not editModeActive and show and frame.showTimer and not expiringEntries[entry] and not entry.ammo and not entry.enchantProc and not entry.auraProc and CooldownManagerUtils.IsCooldownAboveDisplayTime(self:GetDisplaySpellID(entry), frame.cooldownDisplayTime) then show = false end
				if entry.tankOnly and InCombatLockdown() then show = false end
				if editModeActive or show then visibleEntries[entry] = true end
				if frame.fixedIconPositions or visibleEntries[entry] then table.insert(entries, entry) end
			end
		end
		frame.hasSelectedEntries = hasSelectedEntries
	end

	CooldownManagerUtils.reminderSortLayouts = layouts
	table.sort(entries, CooldownManagerUtils.CompareReminderEntries)
	if #enchantEntries > 1 then table.sort(enchantEntries, CooldownManagerUtils.CompareReminderEntries) end
	local geometry = CooldownManagerUtils.GetReminderBarGeometry(frame)
	if reminderType == "ability" then
		for index, icon in ipairs(frame.icons) do
			if icon.auraContainer and (editModeActive or not frame.fixedIconPositions or index > #entries) then
				pcall(icon.auraContainer.Hide, icon.auraContainer)
			end
		end
		if (editModeActive or frame.fixedIconPositions) and frame.auraContainer then
			pcall(frame.auraContainer.Hide, frame.auraContainer)
		end
	end
	local previousGlowingSpells = frame.glowingSpells or {}
	local glowingSpells = frame.spareGlowingSpells or {}
	wipe(glowingSpells)
	frame.spareGlowingSpells = previousGlowingSpells
	local hasVisibleIcons = false
	local hasPowerCheckIcons = false
	for index, entry in ipairs(entries) do
		local icon = CooldownManagerUtils.PlaceReminderIcon(frame, index, geometry)
		if entry.enchantProc or entry.auraProc then
			if CooldownManagerUtils.UpdateAbilityEnchantSlot(frame, icon, entry, geometry, visibleEntries[entry], entryAlphas[entry] or 1, enchantAuras[entry]) then hasVisibleIcons = true end
		elseif not visibleEntries[entry] then
			if icon.auraContainer then pcall(icon.auraContainer.Hide, icon.auraContainer) end
			icon.entry = nil
			icon.desatCheckPower = nil
			CooldownManagerUtils.UpdateIconGlow(icon, false)
			icon:Hide()
		else
			if icon.auraContainer then pcall(icon.auraContainer.Hide, icon.auraContainer) end
			hasVisibleIcons = true
			local expiring = expiringEntries[entry]
			local previewPresent = editModeActive and not expiring and not entry.reactiveAbility and presenceCache[entry.spellID] == true and not CooldownManagerUtils.IsGroupBuffMissing(entry)
			local onCooldown, cooldownSecret, cooldownSecretIsZero
			local displaySpellID = CooldownManagerUtils:GetDisplaySpellID(entry)
			local visibilityAlpha = visibilityAlphas[entry]
			local entryAlpha = editModeActive and 1 or (entryAlphas[entry] or 1)
			icon.entryVisibilityAlpha = entryAlpha
			if icon.Overlay then icon.Overlay:SetAlpha(1) end
			if icon.CountFrame then icon.CountFrame:SetAlpha(1) end
			icon.Cooldown.useVisibilityAlpha = not editModeActive and (IsSecret(visibilityAlpha) or visibilityAlpha ~= nil)
			icon.Cooldown.visibilityAlpha = visibilityAlpha
			local reactiveFamily = entry.reactiveAbility and CooldownManagerUtils.GetForeverReactiveAbilityFamily(entry.spellID) or nil
			local skipCooldownPower = entry.ammo or reactiveFamily and reactiveFamily.instantCastSpell ~= nil
			if expiring then
				icon.Cooldown.displayTime = 0
				icon:SetAlpha(entryAlpha)
				icon.Cooldown:SetAlpha(1)
				icon.Cooldown:SetHideCountdownNumbers(false)
				icon.Cooldown:SetCooldown(expiring.expirationTime - expiring.duration, expiring.duration)
			elseif skipCooldownPower then
				icon.Cooldown.displayTime = 0
				icon:SetAlpha(entryAlpha)
				icon.Cooldown:Clear()
			else
				onCooldown, cooldownSecret, cooldownSecretIsZero = CooldownManagerUtils.UpdateIconCooldown(icon, displaySpellID, frame.showTimer ~= false, frame.cooldownDisplayTime)
			end

			icon.Texture:SetTexture(entry.iconID)
			local desatBase = previewPresent or onCooldown or false
			local checkPower = not skipCooldownPower and not desatBase
			local insufficientPower = checkPower and CooldownManagerUtils.HasInsufficientPower(displaySpellID) or false
			icon.desatBase = desatBase
			icon.desatCheckPower = checkPower
			icon.desatPower = insufficientPower
			icon.desatCooldownSecret = cooldownSecret
			icon.desatCooldownSecretIsZero = cooldownSecretIsZero
			if checkPower then hasPowerCheckIcons = true end
			CooldownManagerUtils.SetIconDesaturation(icon.Texture, desatBase or insufficientPower, cooldownSecret, cooldownSecretIsZero)
			local textureAlpha = previewPresent and 0.5 or 1
			if icon.Cooldown.useVisibilityAlpha and IsSecret(visibilityAlpha) then textureAlpha = textureAlpha * entryAlpha end
			icon.Texture:SetAlpha(textureAlpha)
			icon:SetMouseClickEnabled(false)
			icon:SetMouseMotionEnabled(frame.showTooltips ~= false)
			icon.entry = entry
			icon.spellID = displaySpellID
			local groupState = groupBuffCache[entry.spellID]
			local ammoCount = entry.ammo and entry.ammoCount
			local stackBadge = reactiveFamily and reactiveFamily.minStacks
			icon.GroupCount:SetText(entry.tankOnly and "Tank" or ammoCount or stackBadge or groupState and (groupState.have .. "/" .. groupState.total) or "")
			icon.GroupCount:SetShown(entry.tankOnly or ammoCount ~= nil or stackBadge ~= nil or groupState ~= nil)
			icon:Show()
			local glow = (editModeActive or visibilityAllowed) and frame.showGlow and not previewPresent and not onCooldown and not expiring
			if entry.reactiveAbility and not editModeActive then glow = glow and (reactiveFamily and reactiveFamily.alwaysUsableGlow or CooldownManagerUtils.IsReactiveSpellUsable(displaySpellID) or CooldownManagerUtils.IsTargetDodgeActive(reactiveFamily)) end
			if glow then glowingSpells[entry.spellID] = true end
			CooldownManagerUtils.UpdateIconGlow(icon, glow, not previousGlowingSpells[entry.spellID], cooldownSecret, cooldownSecretIsZero)
		end
	end

	frame.hasPowerCheckIcons = hasPowerCheckIcons
	frame.glowingSpells = glowingSpells
	if reminderType == "ability" and not editModeActive then
		if frame.fixedIconPositions then
			frame.auraContainerFilterDirty = nil
			CooldownManagerUtils.FinishReminderBar(frame, #entries, geometry, visibilityAllowed and hasVisibleIcons)
		elseif #enchantEntries > 0 then
			CooldownManagerUtils.FinishAbilityEnchantFlowBar(frame, #entries, enchantEntries, entryAlphas, geometry, visibilityAllowed, hasVisibleIcons)
		else
			if frame.auraContainer then pcall(frame.auraContainer.Hide, frame.auraContainer) end
			CooldownManagerUtils.FinishReminderBar(frame, #entries, geometry, visibilityAllowed and hasVisibleIcons)
		end
	else
		CooldownManagerUtils.FinishReminderBar(frame, #entries, geometry, visibilityAllowed and hasVisibleIcons)
	end
end

function CooldownManagerUtils.EvaluateAbilityEnchantEntry(frame, entry, useAbilityAuraContainer, enchantEntries, enchantAuras)
	if editModeActive then return true end
	if useAbilityAuraContainer then
		if frame.fixedIconPositions then return true end
		table.insert(enchantEntries, entry)
		return false
	end
	local present, aura = GetAuraState(entry)
	if present ~= nil then presenceCache[entry.spellID] = present end
	enchantAuras[entry] = aura
	return presenceCache[entry.spellID] == true
end

function CooldownManagerUtils.UpdateAbilityEnchantSlot(frame, icon, entry, geometry, visible, entryAlpha, enchantAura)
	if editModeActive then
		icon.desatCheckPower = nil
		icon.entryVisibilityAlpha = 1
		if icon.Overlay then icon.Overlay:SetAlpha(1) end
		if icon.CountFrame then icon.CountFrame:SetAlpha(1) end
		icon.Cooldown.useVisibilityAlpha = false
		icon.Cooldown.visibilityAlpha = nil
		icon.Cooldown.displayTime = 0
		icon.Cooldown:Clear()
		icon:SetAlpha(1)
		icon.Texture:SetTexture(entry.iconID)
		icon.Texture:SetDesaturated(false)
		icon.Texture:SetAlpha(1)
		icon:SetMouseClickEnabled(false)
		icon:SetMouseMotionEnabled(frame.showTooltips ~= false)
		icon.entry = entry
		icon.spellID = entry.spellID
		icon.GroupCount:SetText("")
		icon.GroupCount:Hide()
		CooldownManagerUtils.UpdateIconGlow(icon, frame.showGlow == true)
		icon:Show()
		return true
	end
	if not visible then
		if icon.auraContainer then pcall(icon.auraContainer.Hide, icon.auraContainer) end
		icon.desatCheckPower = nil
		CooldownManagerUtils.UpdateIconGlow(icon, false)
		icon:Hide()
		return false
	end
	local slot = frame.fixedIconPositions and CooldownManagerUtils.GetActiveAuraContainer(frame, icon, entry, nil, false) or nil
	if slot then
		if icon.auraContainerEntry ~= entry or frame.auraContainerFilterDirty then
			pcall(slot.SetAuraGroupCandidateFilters, slot, CooldownManagerUtils.ACTIVE_CONTAINER_GROUP, {
				includeSpellIDs = CooldownManagerUtils.GetActiveBuffSpellFilter(entry, false, nil, false)
			})
			icon.auraContainerEntry = entry
		end
		pcall(function()
			slot:ClearAllPoints()
			slot:SetPoint("TOPLEFT", icon, "TOPLEFT", 0, 0)
			slot:SetFlowLayoutAnchorPoint("TOPLEFT")
			slot:SetScale(geometry.scale)
			slot:SetAlpha(entryAlpha)
			slot:Show()
		end)
		icon.desatCheckPower = nil
		CooldownManagerUtils.UpdateIconGlow(icon, false)
		icon:Hide()
		return true
	end
	local present, aura = presenceCache[entry.spellID], enchantAura
	if frame.fixedIconPositions and aura == nil then
		local state, currentAura = GetAuraState(entry)
		if state ~= nil then presenceCache[entry.spellID] = state end
		present, aura = presenceCache[entry.spellID], currentAura
	end
	if present == true then
		icon:SetMouseMotionEnabled(frame.showTooltips ~= false)
		CooldownManagerUtils.UpdateActiveBuffIcon(icon, entry, true, frame.showTimer ~= false, aura)
		icon:SetAlpha(entryAlpha)
		icon.desatCheckPower = nil
		CooldownManagerUtils.UpdateIconGlow(icon, frame.visibilityAllowed == true and frame.showGlow == true)
		return true
	end
	icon.desatCheckPower = nil
	CooldownManagerUtils.UpdateIconGlow(icon, false)
	icon:Hide()
	return false
end

function CooldownManagerUtils.FinishAbilityEnchantFlowBar(frame, reactiveCount, enchantEntries, entryAlphas, geometry, visibilityAllowed, hasVisibleIcons)
	local container = CooldownManagerUtils.GetActiveAuraContainer(frame, frame, nil, enchantEntries, false)
	if container then
		for index = reactiveCount + 1, #frame.icons do
			frame.icons[index].desatCheckPower = nil
			CooldownManagerUtils.UpdateIconGlow(frame.icons[index], false)
			frame.icons[index]:Hide()
		end
		local keyParts = {}
		local enchantAlpha = 1
		for _, entry in ipairs(enchantEntries) do
			table.insert(keyParts, tostring(entry.spellID))
			local alpha = entryAlphas[entry] or 1
			if alpha < enchantAlpha then enchantAlpha = alpha end
		end
		local activeVisKey = table.concat(keyParts, ",")
		if frame.activeVisibilityKey ~= activeVisKey then
			frame.activeVisibilityKey = activeVisKey
			frame.auraContainerFilterDirty = true
		end
		CooldownManagerUtils.LayoutActiveAuraContainer(frame, container, geometry, reactiveCount > 0, enchantEntries, false)
		pcall(container.SetAlpha, container, enchantAlpha)
		pcall(container.SetShown, container, true)
		CooldownManagerUtils.FinishReminderBar(frame, reactiveCount > 0 and reactiveCount or #enchantEntries, geometry, visibilityAllowed)
		return
	end

	local count = reactiveCount
	for _, entry in ipairs(enchantEntries) do
		local present, aura = GetAuraState(entry)
		if present ~= nil then presenceCache[entry.spellID] = present end
		if presenceCache[entry.spellID] == true then
			count = count + 1
			local icon = CooldownManagerUtils.PlaceReminderIcon(frame, count, geometry)
			icon:SetMouseMotionEnabled(frame.showTooltips ~= false)
			CooldownManagerUtils.UpdateActiveBuffIcon(icon, entry, true, frame.showTimer ~= false, aura)
			icon:SetAlpha(entryAlphas[entry] or 1)
			icon.desatCheckPower = nil
			CooldownManagerUtils.UpdateIconGlow(icon, visibilityAllowed and frame.showGlow == true)
			hasVisibleIcons = true
		end
	end
	CooldownManagerUtils.FinishReminderBar(frame, count, geometry, visibilityAllowed and hasVisibleIcons)
end

function CooldownManagerUtils.CompareReminderEntries(left, right)
	local layouts = CooldownManagerUtils.reminderSortLayouts
	local leftLayout = layouts[left.spellID]
	local rightLayout = layouts[right.spellID]
	local leftCategory = leftLayout and leftLayout.category or left.defaultCategory or "hidden"
	local rightCategory = rightLayout and rightLayout.category or right.defaultCategory or "hidden"
	local leftCategoryOrder = REMINDER_CATEGORY_ORDER[leftCategory] or 5
	local rightCategoryOrder = REMINDER_CATEGORY_ORDER[rightCategory] or 5
	if leftCategoryOrder ~= rightCategoryOrder then return leftCategoryOrder < rightCategoryOrder end
	local leftOrder = leftLayout and leftLayout.order or math.huge
	local rightOrder = rightLayout and rightLayout.order or math.huge
	if leftOrder ~= rightOrder then return leftOrder < rightOrder end
	return CooldownManagerUtils:GetEntryDisplayName(left) < CooldownManagerUtils:GetEntryDisplayName(right)
end

function CooldownManagerUtils.GetReminderBarGeometry(frame)
	local geometry = frame.reminderGeometry or {}
	frame.reminderGeometry = geometry
	geometry.scale = frame.iconScale or 1
	geometry.padding = ((frame.iconPadding or DEFAULT_ICON_PADDING) + ICON_PADDING_OFFSET) * geometry.scale
	geometry.size = frame.iconBaseSize * geometry.scale
	geometry.horizontal = not Enum or not Enum.CooldownViewerOrientation or frame.orientationSetting == nil or frame.orientationSetting == Enum.CooldownViewerOrientation.Horizontal
	if geometry.horizontal then
		geometry.forward = not Enum or not Enum.CooldownViewerIconDirection or frame.iconDirection == nil or frame.iconDirection == Enum.CooldownViewerIconDirection.Right
	else
		geometry.forward = Enum and Enum.CooldownViewerIconDirection and frame.iconDirection == Enum.CooldownViewerIconDirection.Left
	end
	return geometry
end

function CooldownManagerUtils.PlaceReminderIcon(frame, index, geometry)
	local icon = frame.icons[index] or CreateReminderIcon(frame, index)
	local forward = geometry.forward
	icon:SetScale(geometry.scale)
	icon:ClearAllPoints()
	local offset = (index - 1) * (geometry.size + geometry.padding) / geometry.scale
	if geometry.horizontal then
		icon:SetPoint(forward and "LEFT" or "RIGHT", frame, forward and "LEFT" or "RIGHT", forward and offset or -offset, 0)
	else
		icon:SetPoint(forward and "TOP" or "BOTTOM", frame, forward and "TOP" or "BOTTOM", 0, forward and -offset or offset)
	end
	return icon
end

function CooldownManagerUtils.FinishReminderBar(frame, count, geometry, visibilityAllowed)
	for index = count + 1, #frame.icons do
		frame.icons[index].desatCheckPower = nil
		CooldownManagerUtils.UpdateIconGlow(frame.icons[index], false)
		frame.icons[index]:Hide()
	end

	local extent = count > 0 and count * geometry.size + (count - 1) * geometry.padding or 180
	frame:SetSize(geometry.horizontal and extent or geometry.size, geometry.horizontal and geometry.size or extent)
	if frame.Label then frame.Label:SetShown(editModeActive and count == 0) end
	if frame.SetBackdropColor then frame:SetBackdropColor(0.05, 0.15, 0.25, editModeActive and 0.65 or 0) end
	if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(0.2, 0.65, 1, editModeActive and 1 or 0) end
	if not frame.Selection then frame:EnableMouse(editModeActive) end
	frame:SetShown(editModeActive or (count > 0 and visibilityAllowed))
end

CooldownManagerUtils.ACTIVE_BUFF_SUGGESTIONS = {1022, 5599, 10278, 1044, 6940, 10060, 33206, 47788, 102342, 116849, 29166, 2825, 32182, 80353, 264667, 390386, 97463, 31821, 204018, 357170, 369459, 64901}

CooldownManagerUtils.FOREVER_ACTIVE_AURA_SUGGESTIONS = {1229741, 1229451, 429959}
CooldownManagerUtils.FOREVER_MAELSTROM_AURA = 408505
CooldownManagerUtils.FOREVER_BOOSTED_REST = 1229451
CooldownManagerUtils.BOOSTED_REST_MAX_RESTED = 0.05

function CooldownManagerUtils:GetActiveBuffList()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	if type(CooldownManagerUtilsDB.activeBuffs) ~= "table" then CooldownManagerUtilsDB.activeBuffs = {} end
	return CooldownManagerUtilsDB.activeBuffs
end

function CooldownManagerUtils:GetSeenAuras()
	CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}
	if type(CooldownManagerUtilsGlobalDB.seenAuras) ~= "table" then CooldownManagerUtilsGlobalDB.seenAuras = {} end
	return CooldownManagerUtilsGlobalDB.seenAuras
end

function CooldownManagerUtils:GetSeenDebuffs()
	CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}
	if type(CooldownManagerUtilsGlobalDB.seenDebuffs) ~= "table" then CooldownManagerUtilsGlobalDB.seenDebuffs = {} end
	return CooldownManagerUtilsGlobalDB.seenDebuffs
end

function CooldownManagerUtils.RecordSeenAura(aura)
	if IsSecret(aura) or type(aura) ~= "table" then return end
	local spellID, helpful, harmful = aura.spellId, aura.isHelpful, aura.isHarmful
	if IsSecret(spellID) or type(spellID) ~= "number" then return end
	local seen
	if not IsSecret(helpful) and helpful == true then
		seen = CooldownManagerUtils:GetSeenAuras()
	elseif CooldownManagerUtils:IsForever() and not IsSecret(harmful) and harmful == true then
		seen = CooldownManagerUtils:GetSeenDebuffs()
	end
	if seen and not seen[spellID] and GetSpellNameSafe(spellID) then seen[spellID] = true end
end

function CooldownManagerUtils.RecordCurrentSeenAuras()
	if not C_UnitAuras or type(C_UnitAuras.GetAuraDataByIndex) ~= "function" then return end
	for _, filter in ipairs(CooldownManagerUtils:IsForever() and {"HELPFUL", "HARMFUL"} or {"HELPFUL"}) do
		for index = 1, 255 do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", index, filter)
			if not ok or (not IsSecret(aura) and aura == nil) then break end
			CooldownManagerUtils.RecordSeenAura(aura)
		end
	end
end

function CooldownManagerUtils.CreateActiveBuffSpell(spellID)
	if type(spellID) ~= "number" or IsSecret(spellID) then return end
	local spellName = GetSpellNameSafe(spellID)
	if not spellName then return end
	local forever = CooldownManagerUtils:IsForever()
	local maelstromAura = CooldownManagerUtils.FOREVER_MAELSTROM_AURA
	if forever and spellName == GetSpellNameSafe(maelstromAura) then spellID = maelstromAura end
	local enchantProc = CooldownManagerUtils.GetEnchantProcBySpellID and CooldownManagerUtils.GetEnchantProcBySpellID(spellID)
	if enchantProc then spellID = enchantProc.spellID end
	local _, playerClass = UnitClass("player")
	local soulstone = playerClass == "WARLOCK" and CooldownManagerUtils.IsSoulstoneSpellID(spellID)
	if soulstone then spellID = CooldownManagerUtils.SOULSTONE_AURA end
	local shamanTotem = CooldownManagerUtils.GetShamanTotemFamily(spellID)
	local spellInfo = GetReminderSpellInfo(spellID)
	local kind = CooldownManagerUtils:GetActiveBuffKinds()[spellID]
	return {
		spellID = spellID,
		name = spellName,
		iconID = spellInfo and spellInfo.iconID or 134400,
		activeKind = kind or "buff",
		harmful = kind == "debuff" or forever and spellID == CooldownManagerUtils.FOREVER_BOOSTED_REST,
		enchantProc = enchantProc,
		soulstone = soulstone,
		shamanTotem = shamanTotem
	}
end

function CooldownManagerUtils:GetActiveBuffKinds()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	if type(CooldownManagerUtilsDB.activeBuffKinds) ~= "table" then CooldownManagerUtilsDB.activeBuffKinds = {} end
	return CooldownManagerUtilsDB.activeBuffKinds
end

function CooldownManagerUtils:BuildActiveEntries()
	local all = {}
	local icons = {}
	local bars = {}
	local seenNames = {}
	local seenSpells = {}
	local catalogRanks = self:GetClassSpellCatalog().ranks
	for _, spellID in ipairs(self:GetActiveBuffList()) do
		local spell = self.CreateActiveBuffSpell(spellID)
		local duplicate = spell and (spell.enchantProc and seenSpells[spell.spellID] or not spell.enchantProc and seenNames[spell.name])
		if spell and (not spell.enchantProc or self:IsEnchantProcOwned(spell.enchantProc)) and not duplicate then
			if spell.enchantProc then
				seenSpells[spell.spellID] = true
			else
				seenNames[spell.name] = true
			end
			spell.activeBuff = true
			spell.candidates = {}
			local seen = {}
			AddCandidate(spell.candidates, seen, spell.spellID)
			if spell.enchantProc then
				for _, auraSpellID in ipairs(spell.enchantProc.auraSpellIDs) do
					AddCandidate(spell.candidates, seen, auraSpellID)
				end
			elseif spell.soulstone then
				for _, auraSpellID in ipairs(CooldownManagerUtils.SOULSTONE_AURAS) do
					AddCandidate(spell.candidates, seen, auraSpellID)
				end
			elseif spell.shamanTotem then
				for _, totemSpellID in ipairs(spell.shamanTotem.spells) do
					AddCandidate(spell.candidates, seen, totemSpellID)
				end

				for _, auraSpellID in ipairs(spell.shamanTotem.auraSpells or {}) do
					AddCandidate(spell.candidates, seen, auraSpellID)
				end
			end
			if not spell.enchantProc then
				for _, rankSpellID in ipairs(catalogRanks[spell.name] or {}) do
					AddCandidate(spell.candidates, seen, rankSpellID)
				end
			end
			table.insert(all, spell)
			table.insert(spell.activeKind == "bar" and bars or icons, spell)
		end
	end

	self.activeBuffEntries = icons
	self.trackedBarEntries = bars
	self.allActiveEntries = all
	if self.reminderFrames.active then self.reminderFrames.active.auraContainerFilterDirty = true end
end

function CooldownManagerUtils:GetActiveBuffEntries()
	if self.activeBuffEntries then return self.activeBuffEntries end
	if self.sourceRefreshScheduled and not self.availableBuffs then return {} end
	self:BuildActiveEntries()
	return self.activeBuffEntries
end

function CooldownManagerUtils:GetTrackedBarEntries()
	self:GetActiveBuffEntries()
	return self.trackedBarEntries or {}
end

function CooldownManagerUtils:GetAllActiveEntries()
	self:GetActiveBuffEntries()
	return self.allActiveEntries or {}
end

function CooldownManagerUtils:HasActiveDebuffEntries()
	for _, entry in ipairs(self:GetActiveBuffEntries()) do
		if entry.harmful then return true end
	end
	return false
end

function CooldownManagerUtils:OnActiveBuffsChanged()
	self.activeBuffEntries = nil
	local activeFrame = self.reminderFrames.active
	if activeFrame then activeFrame.auraContainerFilterDirty = true end
	if self.RefreshReminderSettings then self:RefreshReminderSettings() end
	self:ScheduleReminderUpdate()
end

function CooldownManagerUtils:IsActiveBuffTracked(spellID, spellName)
	local targetEnchantProc = self.GetEnchantProcBySpellID and self.GetEnchantProcBySpellID(spellID) ~= nil
	for _, entry in ipairs(self:GetAllActiveEntries()) do
		if entry.spellID == spellID or not targetEnchantProc and not entry.enchantProc and spellName and entry.name == spellName then return true end
	end
	return false
end

function CooldownManagerUtils:AddActiveBuff(spellID)
	local spell = self.CreateActiveBuffSpell(spellID)
	if not spell or self:IsActiveBuffTracked(spell.spellID, spell.name) then return false end
	local list = self:GetActiveBuffList()
	for _, existingID in ipairs(list) do
		if existingID == spell.spellID then return false end
	end
	table.insert(list, spell.spellID)
	local kinds = self:GetActiveBuffKinds()
	if kinds[spell.spellID] == nil and self:GetSeenDebuffs()[spell.spellID] and not self:GetSeenAuras()[spell.spellID] then kinds[spell.spellID] = "debuff" end
	self:OnActiveBuffsChanged()
	return true
end

function CooldownManagerUtils:RemoveActiveBuff(entry)
	if type(entry) ~= "table" then return end
	local list = self:GetActiveBuffList()
	for index = #list, 1, -1 do
		local listedEnchantProc = self.GetEnchantProcBySpellID and self.GetEnchantProcBySpellID(list[index]) ~= nil
		if list[index] == entry.spellID or not entry.enchantProc and not listedEnchantProc and GetSpellNameSafe(list[index]) == entry.name then
			self:GetActiveBuffKinds()[list[index]] = nil
			if CooldownManagerUtilsDB and type(CooldownManagerUtilsDB.activeBuffVisibility) == "table" then
				CooldownManagerUtilsDB.activeBuffVisibility[list[index]] = nil
			end
			table.remove(list, index)
		end
	end

	self:OnActiveBuffsChanged()
end

function CooldownManagerUtils:SetActiveBuffOrder(buffEntries, debuffEntries, barEntries)
	local list = self:GetActiveBuffList()
	local kinds = self:GetActiveBuffKinds()
	local hiddenEnchants = {}
	local hiddenKinds = {}
	for _, spellID in ipairs(list) do
		local enchantProc = self.GetEnchantProcBySpellID and self.GetEnchantProcBySpellID(spellID)
		if enchantProc and not self:IsEnchantProcOwned(enchantProc) then
			table.insert(hiddenEnchants, enchantProc.spellID)
			hiddenKinds[enchantProc.spellID] = kinds[spellID] or kinds[enchantProc.spellID]
		end
	end

	wipe(list)
	wipe(kinds)
	local seen = {}
	local function AddEntries(entries, kind)
		for _, entry in ipairs(entries or {}) do
			if not seen[entry.spellID] then
				seen[entry.spellID] = true
				table.insert(list, entry.spellID)
				if kind then kinds[entry.spellID] = kind end
			end
		end
	end

	AddEntries(buffEntries)
	AddEntries(debuffEntries, "debuff")
	AddEntries(barEntries, "bar")
	for _, spellID in ipairs(hiddenEnchants) do
		if not seen[spellID] then
			seen[spellID] = true
			table.insert(list, spellID)
			if hiddenKinds[spellID] then kinds[spellID] = hiddenKinds[spellID] end
		end
	end

	self:OnActiveBuffsChanged()
end

function CooldownManagerUtils:FindActiveBuffSpells(query)
	local results = {}
	local seenNames = {}
	local seenSpells = {}
	local function Add(spellID, needle)
		local spell = CooldownManagerUtils.CreateActiveBuffSpell(spellID)
		if not spell or (spell.enchantProc and seenSpells[spell.spellID] or not spell.enchantProc and seenNames[spell.name]) or needle and not spell.name:lower():find(needle, 1, true) then return end
		if spell.enchantProc then
			seenSpells[spell.spellID] = true
		else
			seenNames[spell.name] = true
		end
		table.insert(results, spell)
	end

	query = strtrim(query or "")
	local spellID = tonumber(query)
	if spellID then
		Add(spellID)
		return results
	end

	local needle = query ~= "" and query:lower() or nil
	for _, suggestedSpellID in ipairs(self.ACTIVE_BUFF_SUGGESTIONS) do
		Add(suggestedSpellID, needle)
	end

	if self:IsForever() then
		for _, suggestedSpellID in ipairs(self.FOREVER_ACTIVE_AURA_SUGGESTIONS) do
			Add(suggestedSpellID, needle)
		end

		local _, class = UnitClass("player")
		if class == "SHAMAN" then Add(self.FOREVER_MAELSTROM_AURA, needle) end
		if self.GetOwnedEnchantProcEntries then
			for _, entry in ipairs(self:GetOwnedEnchantProcEntries()) do
				Add(entry.spellID, needle)
			end
		end
	end

	for seenSpellID in pairs(self:GetSeenAuras()) do
		Add(seenSpellID, needle)
	end

	for seenSpellID in pairs(self:GetSeenDebuffs()) do
		Add(seenSpellID, needle)
	end

	if needle then
		for _, spell in ipairs(self:GetClassSpellCatalog().spells) do
			Add(spell.spellID, needle)
		end
	end

	table.sort(results, function(left, right) return left.name < right.name end)
	return results
end

function CooldownManagerUtils.UpdateActiveBuffIcon(icon, entry, present, showTimer, aura)
	local cooldown = icon.Cooldown
	cooldown.updating = true
	cooldown.displayTime = 0
	cooldown.filterIcon = nil
	cooldown:SetAlpha(1)
	cooldown:SetHideCountdownNumbers(not showTimer)
	local expirationTime = present and auraExpirationCache[entry.spellID]
	local duration = expirationTime and GetLearnedAuras().durations[entry.spellID]
	if duration and expirationTime > GetTime() and duration >= expirationTime - GetTime() then
		cooldown:SetCooldown(expirationTime - duration, duration)
	else
		cooldown:Clear()
	end

	cooldown.updating = nil
	icon:SetAlpha(1)
	icon.Texture:SetTexture(entry.iconID)
	icon.Texture:SetDesaturated(not present)
	icon.Texture:SetAlpha(present and 1 or 0.5)
	icon:SetMouseClickEnabled(false)
	icon.spellID = entry.spellID
	local count = aura and aura.applications
	local showCount = not IsSecret(count) and type(count) == "number" and count > 1
	icon.GroupCount:SetText(showCount and count or "")
	icon.GroupCount:SetShown(showCount)
	CooldownManagerUtils.UpdateIconGlow(icon, false)
	icon:Show()
end

CooldownManagerUtils.ACTIVE_CONTAINER_GROUP = "activeBuffs"
CooldownManagerUtils.ACTIVE_DEBUFF_CONTAINER_GROUP = "activeDebuffs"

function CooldownManagerUtils.GetActiveBuffSpellFilter(onlyEntry, harmful, entriesOverride, isActiveMode)
	local includeSpellIDs = {}
	local names = {}
	local activeMode = isActiveMode ~= false
	for _, entry in ipairs(onlyEntry and {onlyEntry} or entriesOverride or CooldownManagerUtils:GetActiveBuffEntries()) do
		local entryAllowed = editModeActive or not CooldownManagerUtils.EvaluateEntryVisibility or CooldownManagerUtils.EvaluateEntryVisibility(entry, activeMode)
		if (entry.harmful == true) == harmful and entryAllowed then
			if not entry.enchantProc and not entry.auraProc then names[entry.name] = true end
			includeSpellIDs[entry.spellID] = true
			for _, candidateSpellID in ipairs(entry.candidates) do
				includeSpellIDs[candidateSpellID] = true
			end
		end
	end

	for seenSpellID in pairs(harmful and CooldownManagerUtils:GetSeenDebuffs() or CooldownManagerUtils:GetSeenAuras()) do
		local seenName = GetSpellNameSafe(seenSpellID)
		if seenName and names[seenName] then includeSpellIDs[seenSpellID] = true end
	end
	return includeSpellIDs
end

function CooldownManagerUtils.InitializeActiveAuraButton(button, showTimer, showTooltips, iconSize, showGlow)
	iconSize = iconSize or BUFF_ICON_SIZE
	button:SetSize(iconSize, iconSize)
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetAllPoints()
	local mask = button:CreateMaskTexture()
	mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
	mask:SetAllPoints(icon)
	icon:AddMaskTexture(mask)
	button:SetIcon(icon)
	local overlay = button:CreateTexture(nil, "OVERLAY")
	overlay:SetAtlas("UI-HUD-CoolDownManager-IconOverlay")
	local overlayInset = iconSize == ICON_SIZE and 9 or 8
	overlay:SetPoint("TOPLEFT", -overlayInset, overlayInset - 1)
	overlay:SetPoint("BOTTOMRIGHT", overlayInset, 1 - overlayInset)
	local cooldownFont, countFont, fontPath, cooldownSize, countSize, fontFlags = CooldownManagerUtils.EnsureTextFonts()
	local font = cooldownFont and CooldownManagerUtils.COOLDOWN_TEXT_FONT_NAME or (_G[ICON_COUNTDOWN_FONT] and ICON_COUNTDOWN_FONT or "NumberFontNormal")
	local countFontName = countFont and CooldownManagerUtils.COUNT_TEXT_FONT_NAME or font
	local function Inbound(object)
		if type(GetForbiddenObjectTable) == "function" then return GetForbiddenObjectTable(object) end
		return object
	end

	local cooldown
	local cooldownOK = pcall(function()
		cooldown = CreateFrame("Cooldown", nil, button)
		cooldown:SetAllPoints()
		cooldown:SetSwipeTexture("Interface\\HUD\\UI-HUD-CoolDownManager-Icon-Swipe")
		cooldown:SetSwipeColor(0, 0, 0, 0.7)
		cooldown:SetDrawSwipe(true)
		cooldown:SetDrawEdge(false)
		if cooldown.SetCountdownFont then cooldown:SetCountdownFont(font) end
		cooldown:SetHideCountdownNumbers(not showTimer)
		button:SetDurationCooldown(Inbound(cooldown))
	end)

	if not cooldownOK then
		if cooldown then pcall(cooldown.Hide, cooldown) end
		if showTimer then
			local duration = button:CreateFontString(nil, "OVERLAY", font)
			if not cooldownFont and duration.SetFont then duration:SetFont(fontPath, cooldownSize, fontFlags) end
			duration:SetPoint("CENTER", 0, 0)
			pcall(button.SetDurationText, button, duration)
		end
	end

	if showGlow and type(button.AddAuraShownAnimation) == "function" then
		local glowFrame
		local glowOK = pcall(function()
			glowFrame = CreateFrame("Frame", nil, button)
			local alertSize = iconSize * 1.4
			glowFrame:SetSize(alertSize, alertSize)
			glowFrame:SetPoint("CENTER")
			if cooldown then glowFrame:SetFrameLevel(cooldown:GetFrameLevel() + 1) end
			local glowTexture = glowFrame:CreateTexture(nil, "ARTWORK")
			glowTexture:SetAllPoints()
			glowTexture:SetAtlas("UI-HUD-ActionBar-Proc-Loop-Flipbook")
			glowTexture:SetAlpha(0)
			local glowAnim = glowFrame:CreateAnimationGroup()
			glowAnim:SetLooping("REPEAT")
			local glowAlpha = glowAnim:CreateAnimation("Alpha")
			glowAlpha:SetTarget(glowTexture)
			glowAlpha:SetOrder(1)
			glowAlpha:SetDuration(1)
			glowAlpha:SetFromAlpha(1)
			glowAlpha:SetToAlpha(1)
			local glowFlip = glowAnim:CreateAnimation("FlipBook")
			glowFlip:SetTarget(glowTexture)
			glowFlip:SetOrder(1)
			glowFlip:SetDuration(1)
			glowFlip:SetFlipBookRows(6)
			glowFlip:SetFlipBookColumns(5)
			glowFlip:SetFlipBookFrames(30)
			if glowFlip.SetFlipBookFrameWidth then glowFlip:SetFlipBookFrameWidth(0) end
			if glowFlip.SetFlipBookFrameHeight then glowFlip:SetFlipBookFrameHeight(0) end
			button:AddAuraShownAnimation(Inbound(glowAnim))
		end)
		if not glowOK and glowFrame then pcall(glowFrame.Hide, glowFrame) end
	end

	local countParent = button
	if cooldownOK then
		pcall(function()
			local countFrame = CreateFrame("Frame", nil, button)
			countFrame:SetAllPoints()
			countFrame:SetFrameLevel(cooldown:GetFrameLevel() + 2)
			countParent = countFrame
		end)
	end

	local count = countParent:CreateFontString(nil, "OVERLAY", countFontName)
	if not countFont and count.SetFont then count:SetFont(fontPath, countSize, fontFlags) end
	count:SetPoint("BOTTOMRIGHT", -2, 2)
	if not pcall(button.SetApplicationCount, button, Inbound(count)) then count:Hide() end
	if not showTooltips then pcall(button.EnableMouse, button, false) end
end

function CooldownManagerUtils.CreateActiveAuraContainer(frame, showTimer, showTooltips, entry, hasDebuffGroup, entriesOverride, isActiveMode, showGlow)
	local ok, container = pcall(CreateFrame, "AuraContainer", nil, frame, "CustomAuraContainerTemplate")
	if not ok or not container then return end
	local iconSize = frame.iconBaseSize or BUFF_ICON_SIZE
	local setupOK = pcall(function()
		container:SetUnit("player")
		local function AddGroup(group, filter, harmful)
			container:AddAuraGroup(group, filter, {
				initializeFrame = function(button) CooldownManagerUtils.InitializeActiveAuraButton(button, showTimer, showTooltips, iconSize, showGlow) end,
				candidateFilters = {
					includeSpellIDs = CooldownManagerUtils.GetActiveBuffSpellFilter(entry, harmful, entriesOverride, isActiveMode)
				}
			})
		end

		if not entry or not entry.harmful then AddGroup(CooldownManagerUtils.ACTIVE_CONTAINER_GROUP, "HELPFUL", false) end
		if hasDebuffGroup then AddGroup(CooldownManagerUtils.ACTIVE_DEBUFF_CONTAINER_GROUP, "HARMFUL", true) end

		container:SetEnabled(true)
	end)

	if not setupOK then
		pcall(container.Hide, container)
		return
	end
	return container
end

function CooldownManagerUtils.GetActiveAuraContainer(frame, state, entry, entriesOverride, isActiveMode)
	if state.auraContainerUnsupported then return end
	local hasDebuffGroup = entry and entry.harmful or not entry and isActiveMode ~= false and CooldownManagerUtils:HasActiveDebuffEntries()
	local showGlow = isActiveMode == false and frame.showGlow == true
	local cooldownScale = CooldownManagerUtils.GetCooldownTextScale and math.floor(CooldownManagerUtils:GetCooldownTextScale() * 100 + 0.5) or 100
	local countScale = CooldownManagerUtils.GetCountTextScale and math.floor(CooldownManagerUtils:GetCountTextScale() * 100 + 0.5) or 100
	local iconSize = frame.iconBaseSize or BUFF_ICON_SIZE
	local key = ((frame.showTimer ~= false and 1 or 0) + (frame.showTooltips ~= false and 2 or 0) + (hasDebuffGroup == true and 4 or 0) + (showGlow and 8 or 0)) .. ":" .. cooldownScale .. ":" .. countScale .. ":" .. iconSize
	if state.auraContainer and state.auraContainerKey == key then return state.auraContainer end
	if state.auraContainer then
		pcall(state.auraContainer.SetEnabled, state.auraContainer, false)
		pcall(state.auraContainer.Hide, state.auraContainer)
		state.auraContainer = nil
	end

	local container = CooldownManagerUtils.CreateActiveAuraContainer(frame, frame.showTimer ~= false, frame.showTooltips ~= false, entry, hasDebuffGroup, entriesOverride, isActiveMode, showGlow)
	if not container then
		state.auraContainerUnsupported = true
		return
	end

	state.auraContainer = container
	state.auraContainerKey = key
	state.auraContainerHasDebuffGroup = hasDebuffGroup
	state.auraContainerFilterDirty = nil
	return container
end

function CooldownManagerUtils.LayoutActiveAuraContainer(frame, container, geometry, trailingAttach, entriesOverride, isActiveMode)
	local axis = AnchorUtil.FlowLayoutAxis
	local direction = AnchorUtil.FlowDirection
	local flowAnchorPoint, horizontalDirection, verticalDirection = "TOPLEFT", direction.Right, direction.Down
	local containerPoint, relativePoint = "CENTER", "CENTER"
	local gap = geometry.padding / geometry.scale
	local xOff, yOff = 0, 0
	if geometry.horizontal then
		if geometry.forward then
			if trailingAttach then
				containerPoint, relativePoint, xOff = "TOPLEFT", "TOPRIGHT", gap
			end
		else
			flowAnchorPoint, horizontalDirection = "TOPRIGHT", direction.Left
			if trailingAttach then
				containerPoint, relativePoint, xOff = "TOPRIGHT", "TOPLEFT", -gap
			end
		end
	else
		if geometry.forward then
			if trailingAttach then
				containerPoint, relativePoint, yOff = "TOPLEFT", "BOTTOMLEFT", -gap
			end
		else
			flowAnchorPoint, verticalDirection = "BOTTOMLEFT", direction.Up
			if trailingAttach then
				containerPoint, relativePoint, yOff = "BOTTOMLEFT", "TOPLEFT", gap
			end
		end
	end

	local attachFlag = trailingAttach == true
	if not frame.auraContainerFilterDirty and frame.auraLayoutContainer == container and frame.auraLayoutPoint == flowAnchorPoint and frame.auraLayoutTrailing == attachFlag and frame.auraLayoutScale == geometry.scale and frame.auraLayoutPadding == geometry.padding and frame.auraLayoutHorizontal == geometry.horizontal and frame.auraLayoutDebuff == frame.auraContainerHasDebuffGroup then return end
	frame.auraLayoutContainer = container
	frame.auraLayoutPoint = flowAnchorPoint
	frame.auraLayoutTrailing = attachFlag
	frame.auraLayoutScale = geometry.scale
	frame.auraLayoutPadding = geometry.padding
	frame.auraLayoutHorizontal = geometry.horizontal
	frame.auraLayoutDebuff = frame.auraContainerHasDebuffGroup
	local ok = pcall(function()
		container:ClearAllPoints()
		container:SetPoint(containerPoint, frame, relativePoint, xOff, yOff)
		container:SetScale(geometry.scale)
		container:SetFlowLayoutAxis(geometry.horizontal and axis.Horizontal or axis.Vertical)
		container:SetFlowLayoutAnchorPoint(flowAnchorPoint)
		container:SetFlowLayoutGrowthDirection(horizontalDirection, verticalDirection)
		local function UpdateGroup(group, harmful)
			container:SetAuraGroupLayout(group, {
				elementSpacing = gap,
				lineSpacing = gap,
				groupSpacing = gap
			})

			if frame.auraContainerFilterDirty then
				container:SetAuraGroupCandidateFilters(group, {
					includeSpellIDs = CooldownManagerUtils.GetActiveBuffSpellFilter(nil, harmful, entriesOverride, isActiveMode)
				})
			end
		end

		UpdateGroup(CooldownManagerUtils.ACTIVE_CONTAINER_GROUP, false)
		if frame.auraContainerHasDebuffGroup then UpdateGroup(CooldownManagerUtils.ACTIVE_DEBUFF_CONTAINER_GROUP, true) end
	end)
	if ok then frame.auraContainerFilterDirty = nil end
end

function CooldownManagerUtils.UpdateActiveBuffBar(frame, visibilityAllowed)
	local entries = CooldownManagerUtils:GetActiveBuffEntries()
	local geometry = CooldownManagerUtils.GetReminderBarGeometry(frame)
	for index, icon in ipairs(frame.icons) do
		if icon.auraContainer and (not frame.fixedIconPositions or editModeActive or index > #entries) then
			pcall(icon.auraContainer.Hide, icon.auraContainer)
		end
	end

	local container
	if frame.fixedIconPositions then
		if frame.auraContainer then pcall(frame.auraContainer.Hide, frame.auraContainer) end
	else
		container = CooldownManagerUtils.GetActiveAuraContainer(frame, frame)
	end
	if container then
		local allowedCount = 0
		local keyParts = {}
		for _, entry in ipairs(entries) do
			if editModeActive or not CooldownManagerUtils.EvaluateEntryVisibility or CooldownManagerUtils.EvaluateEntryVisibility(entry, true) then
				allowedCount = allowedCount + 1
				table.insert(keyParts, tostring(entry.spellID))
			end
		end
		local activeVisKey = table.concat(keyParts, ",")
		if frame.activeVisibilityKey ~= activeVisKey then
			frame.activeVisibilityKey = activeVisKey
			frame.auraContainerFilterDirty = true
		end
		CooldownManagerUtils.LayoutActiveAuraContainer(frame, container, geometry)
		pcall(container.SetShown, container, not editModeActive and allowedCount > 0)
		if not editModeActive then
			for _, icon in ipairs(frame.icons) do
				CooldownManagerUtils.UpdateIconGlow(icon, false)
				icon:Hide()
			end

			CooldownManagerUtils.FinishReminderBar(frame, allowedCount, geometry, visibilityAllowed and allowedCount > 0)
			return
		end
	end

	local count = 0
	local hasVisibleIcons = false
	for _, entry in ipairs(entries) do
		local entryAllowed, entryAlpha = true, 1
		if not editModeActive and CooldownManagerUtils.EvaluateEntryVisibility then
			entryAllowed, entryAlpha = CooldownManagerUtils.EvaluateEntryVisibility(entry, true)
		end
		local present, aura
		if editModeActive or entryAllowed then
			present, aura = GetAuraState(entry)
			if present ~= nil then presenceCache[entry.spellID] = present end
		end
		local show = editModeActive or (entryAllowed and presenceCache[entry.spellID] == true)
		if frame.fixedIconPositions or show then
			count = count + 1
			local icon = CooldownManagerUtils.PlaceReminderIcon(frame, count, geometry)
			local slot
			if frame.fixedIconPositions and not editModeActive then
				if entryAllowed then
					slot = CooldownManagerUtils.GetActiveAuraContainer(frame, icon, entry)
				elseif icon.auraContainer then
					pcall(icon.auraContainer.Hide, icon.auraContainer)
				end
			end

			if slot then
				if icon.auraContainerEntry ~= entry or frame.auraContainerFilterDirty then
					local group = entry.harmful and CooldownManagerUtils.ACTIVE_DEBUFF_CONTAINER_GROUP or CooldownManagerUtils.ACTIVE_CONTAINER_GROUP
					pcall(slot.SetAuraGroupCandidateFilters, slot, group, {
						includeSpellIDs = CooldownManagerUtils.GetActiveBuffSpellFilter(entry, entry.harmful == true)
					})
					icon.auraContainerEntry = entry
				end
				pcall(function()
					slot:ClearAllPoints()
					slot:SetPoint("TOPLEFT", icon, "TOPLEFT", 0, 0)
					slot:SetFlowLayoutAnchorPoint("TOPLEFT")
					slot:SetScale(geometry.scale)
					slot:SetAlpha(entryAlpha)
					slot:Show()
				end)
				icon:Hide()
				hasVisibleIcons = true
			elseif show then
				icon:SetMouseMotionEnabled(frame.showTooltips ~= false)
				CooldownManagerUtils.UpdateActiveBuffIcon(icon, entry, presenceCache[entry.spellID] == true, frame.showTimer ~= false, aura)
				icon:SetAlpha(editModeActive and 1 or entryAlpha)
				hasVisibleIcons = true
			else
				icon:Hide()
			end
		end
	end

	if frame.fixedIconPositions and not editModeActive then frame.auraContainerFilterDirty = nil end
	if frame.glowingSpells then wipe(frame.glowingSpells) end
	CooldownManagerUtils.FinishReminderBar(frame, count, geometry, visibilityAllowed and hasVisibleIcons)
end

function CooldownManagerUtils.GetEntryAuraState(entry)
	local present, aura = GetAuraState(entry)
	if present ~= nil then presenceCache[entry.spellID] = present end
	return presenceCache[entry.spellID], aura
end

function CooldownManagerUtils.GetEntryExpiration(entry)
	local expirationTime = auraExpirationCache[entry.spellID]
	return expirationTime, expirationTime and GetLearnedAuras().durations[entry.spellID]
end

function CooldownManagerUtils.IsEditModeActive()
	return editModeActive
end

function CooldownManagerUtils:UpdateReminderBar()
	if self.sourceRefreshScheduled and not self.availableBuffs then return end
	self.SyncAuraInstances()
	self:UpdateReminderBarType("buff")
	self:UpdateReminderBarType("expiring")
	self:UpdateReminderBarType("active")
	self:UpdateReminderBarType("bars")
	if self:HasReactiveAbilities() then self:UpdateReminderBarType("ability") end
end

function CooldownManagerUtils:NeedsAbilityBarUpdate()
	if not self:HasReactiveAbilities() then return false end
	if editModeActive then return true end
	local frame = self.reminderFrames.ability
	if not frame then return true end
	if frame:IsShown() then return true end
	if frame.visibilityAllowed == false then return false end
	return frame.hasSelectedEntries ~= false
end

function CooldownManagerUtils:RefreshVisibleIconPower(reminderType)
	local frame = self.reminderFrames[reminderType]
	if not frame or not frame:IsShown() or not frame.hasPowerCheckIcons then return end
	for _, icon in ipairs(frame.icons) do
		if icon:IsShown() and icon.desatCheckPower and icon.spellID then
			local power = CooldownManagerUtils.HasInsufficientPower(icon.spellID)
			if power ~= icon.desatPower then
				icon.desatPower = power
				CooldownManagerUtils.SetIconDesaturation(icon.Texture, icon.desatBase or power, icon.desatCooldownSecret, icon.desatCooldownSecretIsZero)
			end
		end
	end
end

function CooldownManagerUtils.RunScheduledReminderUpdate()
	local addon = CooldownManagerUtils
	local full = addon.pendingFullUpdate
	local ability = addon.pendingAbilityUpdate
	local usability = addon.pendingUsabilityUpdate
	updatePending = false
	addon.pendingFullUpdate = nil
	addon.pendingAbilityUpdate = nil
	addon.pendingUsabilityUpdate = nil
	if full or (not ability and not usability) then
		addon:UpdateReminderBar()
		return
	end

	if usability then
		addon:RefreshVisibleIconPower("buff")
		addon:RefreshVisibleIconPower("expiring")
	end

	if ability and addon:NeedsAbilityBarUpdate() then addon:UpdateReminderBarType("ability") end
end

function CooldownManagerUtils:ScheduleReminderUpdate()
	self.pendingFullUpdate = true
	if updatePending then return end
	updatePending = true
	C_Timer.After(0, CooldownManagerUtils.RunScheduledReminderUpdate)
end

function CooldownManagerUtils:ScheduleAbilityUpdate()
	if self.pendingFullUpdate or not self:NeedsAbilityBarUpdate() then return end
	self.pendingAbilityUpdate = true
	if updatePending then return end
	updatePending = true
	C_Timer.After(0, CooldownManagerUtils.RunScheduledReminderUpdate)
end

function CooldownManagerUtils:OnUsableUpdate()
	if self.pendingFullUpdate then return end
	if self:NeedsAbilityBarUpdate() then
		self.pendingAbilityUpdate = true
		self.pendingUsabilityUpdate = true
		if updatePending then return end
		updatePending = true
		C_Timer.After(0, CooldownManagerUtils.RunScheduledReminderUpdate)
		return
	end

	local buffFrame = self.reminderFrames.buff
	local expiringFrame = self.reminderFrames.expiring
	local hasBuffPower = buffFrame and buffFrame:IsShown() and buffFrame.hasPowerCheckIcons
	local hasExpiringPower = expiringFrame and expiringFrame:IsShown() and expiringFrame.hasPowerCheckIcons
	if not hasBuffPower and not hasExpiringPower then return end
	local now = GetTime()
	if self.lastPowerRefreshTime == now then return end
	self.lastPowerRefreshTime = now
	if hasBuffPower then self:RefreshVisibleIconPower("buff") end
	if hasExpiringPower then self:RefreshVisibleIconPower("expiring") end
end

function CooldownManagerUtils:ScheduleGroupBuffUpdate()
	if groupUpdatePending then return end
	groupUpdatePending = true
	C_Timer.After(TIMING.GROUP_BUFF_UPDATE_DELAY, function()
		groupUpdatePending = false
		CooldownManagerUtils:ScheduleReminderUpdate()
	end)
end

function CooldownManagerUtils:OnWeaponEnchantUpdate(silent)
	RecordWeaponEnchantChanges(silent)
	if not silent and MatchWeaponEnchantLearning() then self:RefreshAvailableBuffs() end
	self:ScheduleReminderUpdate()
end

CooldownManagerUtils.AURA_INSTANCE_MATCH_WINDOW = 1
CooldownManagerUtils.pendingAuraCasts = {}
CooldownManagerUtils.recentAuraInstances = {}

function CooldownManagerUtils.GetPlayerAuraInstanceSet()
	local getInstanceIDs = C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs
	if type(getInstanceIDs) ~= "function" then return end
	local ok, instanceIDs = pcall(getInstanceIDs, "player", "HELPFUL")
	if not ok or IsSecret(instanceIDs) or type(instanceIDs) ~= "table" then return end
	local addon = CooldownManagerUtils
	local instanceSet = addon.auraInstanceSetBuffer
	if not instanceSet or instanceSet == addon.lastAuraInstanceSet then
		instanceSet = addon.auraInstanceSetSpare ~= addon.lastAuraInstanceSet and addon.auraInstanceSetSpare or {}
	end

	addon.auraInstanceSetSpare = addon.auraInstanceSetBuffer
	addon.auraInstanceSetBuffer = instanceSet
	wipe(instanceSet)
	for _, instanceID in ipairs(instanceIDs) do
		if IsSecret(instanceID) or type(instanceID) ~= "number" then return end
		instanceSet[instanceID] = true
	end
	return instanceSet
end

function CooldownManagerUtils.PruneAuraInstanceMatches(now, current)
	local window = CooldownManagerUtils.AURA_INSTANCE_MATCH_WINDOW
	local pending, recent = CooldownManagerUtils.pendingAuraCasts, CooldownManagerUtils.recentAuraInstances
	for index = #pending, 1, -1 do
		if now - pending[index].time > window then table.remove(pending, index) end
	end

	for index = #recent, 1, -1 do
		local instanceID = recent[index].instanceID
		if now - recent[index].time > window or not current[instanceID] or CooldownManagerUtils.auraInstanceSpells[instanceID] then table.remove(recent, index) end
	end
end

function CooldownManagerUtils.MatchPendingAuraCast()
	local pending, recent = CooldownManagerUtils.pendingAuraCasts, CooldownManagerUtils.recentAuraInstances
	if #pending ~= 1 or #recent ~= 1 then return end
	CooldownManagerUtils.auraInstanceSpells[recent[1].instanceID] = pending[1].spellID
	wipe(pending)
	wipe(recent)
end

function CooldownManagerUtils.SyncAuraInstances()
	local current = CooldownManagerUtils.GetPlayerAuraInstanceSet()
	if not current then return end
	local instanceSpells = CooldownManagerUtils.auraInstanceSpells
	local previous = CooldownManagerUtils.lastAuraInstanceSet
	local now = GetTime()
	if previous then
		for instanceID in pairs(current) do
			if not previous[instanceID] and not instanceSpells[instanceID] then
				table.insert(CooldownManagerUtils.recentAuraInstances, {
					instanceID = instanceID,
					time = now
				})
			end
		end
	end

	CooldownManagerUtils.lastAuraInstanceSet = current
	CooldownManagerUtils.PruneAuraInstanceMatches(now, current)
	CooldownManagerUtils.MatchPendingAuraCast()
	local keep = CooldownManagerUtils.auraSyncKeep or {}
	local removed = CooldownManagerUtils.auraSyncRemoved or {}
	CooldownManagerUtils.auraSyncKeep = keep
	CooldownManagerUtils.auraSyncRemoved = removed
	wipe(keep)
	wipe(removed)
	for _, cast in ipairs(CooldownManagerUtils.pendingAuraCasts) do
		keep[cast.spellID] = true
	end

	for instanceID, spellID in pairs(instanceSpells) do
		if current[instanceID] then
			keep[spellID] = true
		else
			removed[instanceID] = spellID
		end
	end

	for instanceID, spellID in pairs(removed) do
		instanceSpells[instanceID] = nil
		if not keep[spellID] and presenceCache[spellID] ~= false then
			presenceCache[spellID] = false
			SetAuraExpiration(spellID, nil)
		end
	end
end

function CooldownManagerUtils.GetExclusiveSpellFamily(spellID, spellName)
	if IsHunterAspectSpell(spellID) then return "hunterAspect" end
	if IsPaladinSealSpell(spellID) then return "paladinSeal" end
	if CooldownManagerUtils.IsPaladinAuraSpell(spellID) then return "paladinAura" end
	if CooldownManagerUtils.IsShamanShieldSpell(spellID, spellName) then return "shamanShield" end
	if CooldownManagerUtils.IsMageArmorSpell(spellID) then return "mageArmor" end
end

function CooldownManagerUtils.GetEntryExclusiveFamily(entry)
	local family = CooldownManagerUtils.GetExclusiveSpellFamily(entry.spellID, entry.name)
	for _, candidateSpellID in ipairs(entry.candidates) do
		family = family or CooldownManagerUtils.GetExclusiveSpellFamily(candidateSpellID)
	end
	return family
end

function CooldownManagerUtils:OnActiveBuffCast(spellID, spellName, castTime)
	local castFamily = self.GetExclusiveSpellFamily(spellID, spellName)
	local changed = false
	for _, entry in ipairs(self:GetAllActiveEntries()) do
		if GetReadableAuraState(entry) == nil then
			if self.EntryMatchesSpell(entry, spellID, spellName) then
				presenceCache[entry.spellID] = true
				table.insert(self.pendingAuraCasts, {
					spellID = entry.spellID,
					time = castTime
				})
				local duration = GetLearnedAuras().durations[entry.spellID]
				SetAuraExpiration(entry.spellID, duration and castTime + duration or nil)
				changed = true
			elseif castFamily and presenceCache[entry.spellID] == true and self.GetEntryExclusiveFamily(entry) == castFamily then
				presenceCache[entry.spellID] = false
				SetAuraExpiration(entry.spellID, nil)
				changed = true
			end
		end
	end
	return changed
end

function CooldownManagerUtils:OnPlayerSpellCast(spellID)
	self.InvalidateAmmoCache()
	self.InvalidateHealthstoneCache()
	self.InvalidateSpellCooldownCache()
	if IsSecret(spellID) or type(spellID) ~= "number" then return end
	local reactiveFamily = self.GetForeverReactiveAbilityFamily(spellID)
	if reactiveFamily and reactiveFamily.dodgeWindow and self.targetDodgeState.time then
		self.targetDodgeState.time = nil
		self:ScheduleReminderUpdate()
	end
	if reactiveFamily and reactiveFamily.cooldownReset then self:OnCooldownResetSpellCast(spellID) end

	local spellName = GetSpellNameSafe(spellID)
	if GetWeaponEnchantCatalogFamily(spellID, spellName) then
		table.insert(recentPlayerCasts, {
			spellID = spellID,
			name = spellName,
			time = GetTime()
		})
	end

	if MatchWeaponEnchantLearning() then self:RefreshAvailableBuffs() end
	C_Timer.After(0.3, function() CooldownManagerUtils:OnWeaponEnchantUpdate() end)
	local changed = false
	local castTime = GetTime()
	if IsPaladinSealSpell(spellID) then
		paladinSealPresent = true
		SetPaladinSealExpiration(paladinSealDuration and castTime + paladinSealDuration or nil)
		changed = true
	end

	if self.IsPaladinAuraSpell(spellID) then
		self.paladinAuraPresent = true
		changed = true
	end

	if IsHunterAspectSpell(spellID) then
		hunterAspectPresent = true
		SetHunterAspectExpiration(hunterAspectDuration and castTime + hunterAspectDuration or nil)
		changed = true
	end

	local castShamanShield = self.GetPlayerClass() == "SHAMAN" and self.IsShamanShieldSpell(spellID, spellName)
	local matchedShamanShield = false
	for selectedSpellID in pairs(self:GetProfile().selected) do
		local entry = GetSavedEntry(selectedSpellID)
		local matchesCast = entry and not entry.targetDebuff and CooldownManagerUtils.EntryMatchesSpell(entry, spellID, spellName)
		if castShamanShield and matchesCast and self.IsShamanShieldEntry(entry) then matchedShamanShield = true end
		if matchesCast and (GetReadableAuraState(entry) == nil or (GetHitChargeAura(entry) and GetHitChargeAura(entry).castCharges)) then
			presenceCache[entry.spellID] = true
			changed = true
			local groupState = groupBuffCache[entry.spellID]
			if groupState and not entry.tankOnly and not entry.paladinBlessing then
				groupState.have = groupState.total
				groupState.missing = 0
			end

			if not entry.weaponEnchant then
				local duration = GetLearnedAuras().durations[entry.spellID]
				SetAuraExpiration(entry.spellID, duration and castTime + duration or nil)
				ResetAuraCharges(entry)
			end
		elseif castShamanShield and entry and not matchesCast and self.IsShamanShieldEntry(entry) then
			if presenceCache[entry.spellID] ~= false or auraChargeCache[entry.spellID] ~= nil then changed = true end
			presenceCache[entry.spellID] = false
			SetAuraExpiration(entry.spellID, nil)
			auraChargeCache[entry.spellID] = nil
		end
	end

	if castShamanShield then
		local castOnly = not matchedShamanShield and true or nil
		if self.shamanShieldCastOnly ~= castOnly then changed = true end
		self.shamanShieldCastOnly = castOnly
	end

	if self:OnActiveBuffCast(spellID, spellName, castTime) then changed = true end
	if changed then
		self:ScheduleReminderUpdate()
	elseif self:NeedsAbilityBarUpdate() then
		self:ScheduleAbilityUpdate()
	end
end

function CooldownManagerUtils:OnPlayerCombatEvent(action, schoolMask)
	if IsSecret(action) or (action ~= "WOUND" and action ~= "HEAL_CRIT") then return end
	local now = GetTime()
	local changed = false
	for spellID, state in pairs(auraChargeCache) do
		if (action == "WOUND" or state.healCrit) and state.charges > 0 and now >= state.lockoutUntil and (not state.schoolMask or not IsSecret(schoolMask) and schoolMask == state.schoolMask) then
			state.charges = state.charges - 1
			self:TraceAuraCharges(spellID, action .. " counted", state.charges, "school=" .. (IsSecret(schoolMask) and "secret" or tostring(schoolMask)))
			state.lockoutUntil = now + state.lockout
			changed = true
		elseif (action == "WOUND" or state.healCrit) and state.charges > 0 then
			self:TraceAuraCharges(spellID, action .. " ignored", state.charges, string.format("lockout=%.2f", math.max(state.lockoutUntil - now, 0)))
		end
	end

	if changed then self:ScheduleReminderUpdate() end
end

function CooldownManagerUtils:OnTargetCombatEvent(action)
	if not self:IsForever() or IsSecret(action) or action ~= "DODGE" then return end
	if self.combatLogActive then return end
	if IsInGroup() and not (self.IsGroupDodgeProcAllowed and self:IsGroupDodgeProcAllowed()) then return end
	self:OnTargetDodge()
end

function CooldownManagerUtils:OnPlayerCombatLog()
	if not self:IsForever() or type(CombatLogGetCurrentEventInfo) ~= "function" then return end
	if C_CombatLog and C_CombatLog.IsCombatLogRestricted and C_CombatLog.IsCombatLogRestricted() then return end
	local ok, _, subevent, _, sourceGUID, _, _, _, _, _, _, _, swingMissType, _, _, spellMissType, _, _, critical = pcall(CombatLogGetCurrentEventInfo)
	if not ok or IsSecret(subevent) or IsSecret(sourceGUID) then return end
	self.combatLogActive = true
	local isHeal = subevent == "SPELL_HEAL" or subevent == "SPELL_PERIODIC_HEAL"
	local missType = subevent == "SWING_MISSED" and swingMissType or (subevent == "SPELL_MISSED" or subevent == "RANGE_MISSED") and spellMissType
	if not isHeal and not missType then return end
	local playerGUID = UnitGUID("player")
	if IsSecret(playerGUID) or not playerGUID or sourceGUID ~= playerGUID then return end
	if missType then
		if not IsSecret(missType) and missType == "DODGE" then self:OnTargetDodge() end
		return
	end

	if IsSecret(critical) or critical ~= true then return end
	self:OnPlayerCombatEvent("HEAL_CRIT")
end

function CooldownManagerUtils:OnPlayerAuraUpdate(updateInfo)
	local learnedNew = false
	if not IsSecret(updateInfo) and type(updateInfo) == "table" then
		local isFullUpdate = updateInfo.isFullUpdate
		local addedAuras = updateInfo.addedAuras
		if not IsSecret(isFullUpdate) and isFullUpdate == true then
			learnedNew = LearnCurrentPlayerAuras()
			self.RecordCurrentSeenAuras()
		elseif not IsSecret(addedAuras) and type(addedAuras) == "table" then
			for _, aura in ipairs(addedAuras) do
				if LearnPlayerAura(aura) then learnedNew = true end
				self.RecordSeenAura(aura)
			end
		end
	end

	if learnedNew then self:RefreshAvailableBuffs() end
	self:ScheduleReminderUpdate()
end

function CooldownManagerUtils.SetEditModeActive(active)
	editModeActive = active
	CooldownManagerUtils:UpdateReminderBar()
	if active then RefreshSnapTargets() end
	for _, frame in pairs(CooldownManagerUtils.reminderFrames) do
		if frame.Selection then
			if active then
				frame:HighlightSystem()
			else
				frame:ClearHighlight()
				frame:SetScript("OnUpdate", nil)
				frame:StopMovingOrSizing()
			end
		end
	end

	if not active then
		StopSnapTargetScan()
		wipe(snapTargets)
		wipe(snapTargetLookup)
		HideSnapPreview()
		if reminderOptionsFrame then reminderOptionsFrame:Hide() end
	end
end

function CooldownManagerUtils:OnEditModeLayoutChanged()
	local _, changed = ResolveActiveLayoutData()
	if not changed then return end
	if reminderOptionsFrame and reminderOptionsFrame:IsShown() then reminderOptionsFrame:Hide() end
	for _, frame in pairs(self.reminderFrames) do
		frame.snapTarget = nil
		RestorePosition(frame)
		ApplyReminderSettings(frame)
	end
end

function CooldownManagerUtils:ScheduleEditModeLayoutCheck()
	C_Timer.After(0, function() CooldownManagerUtils:OnEditModeLayoutChanged() end)
end

function CooldownManagerUtils:Initialize()
	if not IsSupportedClient() then return end
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	self.EnsureTextFonts()
	self:CreateReminderBar("buff")
	self:CreateReminderBar("expiring")
	self:CreateReminderBar("active")
	self:CreateReminderBar("bars")
	if self:HasReactiveAbilities() then self:CreateReminderBar("ability") end
	self.RecordCurrentSeenAuras()
	if EventRegistry then
		EventRegistry:RegisterCallback("EditMode.Enter", function() CooldownManagerUtils.SetEditModeActive(true) end, self)
		EventRegistry:RegisterCallback("EditMode.Exit", function() CooldownManagerUtils.SetEditModeActive(false) end, self)
	end

	self:InitializeReminderSettings()
	self:InitMinimapButton()
	PruneLearnedWeaponEnchants()
	self:ScheduleAvailableBuffsRefresh()
	self:UpdateReminderBar()
	self:ScheduleCooldownManagerLayoutCheck()
	C_Timer.NewTicker(TIMING.GROUP_BUFF_REFRESH_INTERVAL, function() if IsInGroup() then CooldownManagerUtils:ScheduleGroupBuffUpdate() end end)
	self.playerFlying = self.IsPlayerFlying()
	C_Timer.NewTicker(0.25, self.CheckFlyingState)
end

if IsSupportedClient() then
	eventFrame:RegisterEvent("PLAYER_LOGIN")
	eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
	eventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")
	eventFrame:RegisterEvent("SPELLS_CHANGED")
	eventFrame:RegisterEvent("UNIT_AURA")
	if CooldownManagerUtils:IsForever() then
		eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
		local _, class = UnitClass("player")
		if class == "WARRIOR" then
			eventFrame:RegisterUnitEvent("UNIT_HEALTH", "target")
			eventFrame:RegisterUnitEvent("UNIT_MAXHEALTH", "target")
		end
	end

	eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
	eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
	eventFrame:RegisterEvent("PLAYER_DEAD")
	eventFrame:RegisterEvent("PLAYER_ALIVE")
	eventFrame:RegisterEvent("PLAYER_UNGHOST")
	eventFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
	eventFrame:RegisterEvent("COOLDOWN_VIEWER_DATA_LOADED")
	eventFrame:RegisterEvent("COOLDOWN_VIEWER_TABLE_HOTFIXED")
	eventFrame:RegisterEvent("MINIMAP_UPDATE_TRACKING")
	eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
	eventFrame:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
	if CooldownManagerUtils:IsForever() then
		pcall(eventFrame.RegisterUnitEvent, eventFrame, "UNIT_COMBAT", "player", "target")
	else
		pcall(eventFrame.RegisterUnitEvent, eventFrame, "UNIT_COMBAT", "player")
	end
	if CooldownManagerUtils:IsForever() and type(CombatLogGetCurrentEventInfo) == "function" and (not C_CombatLog or not C_CombatLog.IsCombatLogRestricted or not C_CombatLog.IsCombatLogRestricted()) then pcall(eventFrame.RegisterEvent, eventFrame, "COMBAT_LOG_EVENT_UNFILTERED") end
	eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
	pcall(eventFrame.RegisterEvent, eventFrame, "UNIT_CONNECTION")
	pcall(eventFrame.RegisterEvent, eventFrame, "WEAPON_ENCHANT_CHANGED")
	if CooldownManagerUtils.UsesAmmo() or CooldownManagerUtils.GetPlayerClass() == "WARLOCK" or CooldownManagerUtils:IsForever() then pcall(eventFrame.RegisterEvent, eventFrame, "BAG_UPDATE_DELAYED") end
	if CooldownManagerUtils:IsForever() then
		pcall(eventFrame.RegisterEvent, eventFrame, "BANKFRAME_OPENED")
		pcall(eventFrame.RegisterEvent, eventFrame, "BANKFRAME_CLOSED")
		pcall(eventFrame.RegisterEvent, eventFrame, "PLAYERBANKSLOTS_CHANGED")
	end
	pcall(eventFrame.RegisterEvent, eventFrame, "ACTIONBAR_UPDATE_USABLE")
	pcall(eventFrame.RegisterEvent, eventFrame, "SPELL_UPDATE_USABLE")
	pcall(eventFrame.RegisterEvent, eventFrame, "UPDATE_SHAPESHIFT_FORM")
	pcall(eventFrame.RegisterEvent, eventFrame, "SPELL_ACTIVATION_OVERLAY_SHOW")
	pcall(eventFrame.RegisterEvent, eventFrame, "SPELL_ACTIVATION_OVERLAY_HIDE")
	pcall(eventFrame.RegisterEvent, eventFrame, "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW")
	pcall(eventFrame.RegisterEvent, eventFrame, "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")
	pcall(eventFrame.RegisterEvent, eventFrame, "ADDON_RESTRICTION_STATE_CHANGED")
	pcall(eventFrame.RegisterEvent, eventFrame, "EDIT_MODE_LAYOUTS_UPDATED")
	if CooldownManagerUtils:IsForever() then pcall(eventFrame.RegisterEvent, eventFrame, "UPDATE_EXHAUSTION") end
	if CooldownManagerUtils:IsForever() then pcall(eventFrame.RegisterEvent, eventFrame, "PLAYER_TALENT_UPDATE") end
	if CooldownManagerUtils:IsForever() then pcall(eventFrame.RegisterEvent, eventFrame, "PLAYER_TOTEM_UPDATE") end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
	if event == "PLAYER_LOGIN" then
		CooldownManagerUtils:Initialize()
	elseif event == "UNIT_AURA" then
		local unit, updateInfo = ...
		if IsSecret(unit) then
			CooldownManagerUtils:ScheduleReminderUpdate()
		elseif unit == "player" then
			CooldownManagerUtils:OnPlayerAuraUpdate(updateInfo)
		elseif unit == "target" and CooldownManagerUtils:IsForever() then
			CooldownManagerUtils:ScheduleReminderUpdate()
		elseif IsGroupUnit(unit) then
			CooldownManagerUtils:ScheduleGroupBuffUpdate()
			if select(2, UnitClass("player")) == "WARLOCK" then CooldownManagerUtils:ScheduleReminderUpdate() end
		end
	elseif event == "PLAYER_TARGET_CHANGED" then
		CooldownManagerUtils.targetDodgeState.time = nil
		CooldownManagerUtils:ScheduleReminderUpdate()
	elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UPDATE_EXHAUSTION" or event == "PLAYER_TOTEM_UPDATE" then
		CooldownManagerUtils:ScheduleReminderUpdate()
	elseif event == "GROUP_ROSTER_UPDATE" or event == "UNIT_CONNECTION" then
		CooldownManagerUtils:ScheduleGroupBuffUpdate()
	elseif event == "MINIMAP_UPDATE_TRACKING" then
		CooldownManagerUtils.InvalidateMinimapTrackingCache()
		CooldownManagerUtils:ScheduleReminderUpdate()
	elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
		wipe(presenceCache)
		wipe(CooldownManagerUtils.reactivePresenceCache)
		wipe(CooldownManagerUtils.cooldownResetState)
		wipe(groupBuffCache)
		wipe(auraExpirationCache)
		wipe(auraChargeCache)
		wipe(CooldownManagerUtils.auraInstanceSpells)
		wipe(CooldownManagerUtils.pendingAuraCasts)
		wipe(CooldownManagerUtils.recentAuraInstances)
		CooldownManagerUtils.lastAuraInstanceSet = nil
		CooldownManagerUtils.paladinBlessingPresent = nil
		CooldownManagerUtils.paladinAuraPresent = nil
		CooldownManagerUtils.shamanShieldCastOnly = nil
		wipe(CooldownManagerUtils.ownActiveTotems)
		wipe(CooldownManagerUtils.outOfRangeTotemStart)
		paladinSealPresent, paladinSealExpiration = nil, nil
		hunterAspectPresent, hunterAspectExpiration = nil, nil
		CooldownManagerUtils.InvalidateMinimapTrackingCache()
		CooldownManagerUtils:ScheduleReminderUpdate()
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
		local _, _, spellID = ...
		CooldownManagerUtils:OnPlayerSpellCast(spellID)
	elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
		CooldownManagerUtils:OnPlayerCombatLog()
	elseif event == "UNIT_COMBAT" then
		local unit, action, _, _, schoolMask = ...
		if not IsSecret(unit) and unit == "target" then
			CooldownManagerUtils:OnTargetCombatEvent(action)
		else
			CooldownManagerUtils:OnPlayerCombatEvent(action, schoolMask)
		end
	elseif event == "WEAPON_ENCHANT_CHANGED" then
		CooldownManagerUtils:OnWeaponEnchantUpdate()
		if CooldownManagerUtils.OnEnchantInventoryChanged then CooldownManagerUtils:OnEnchantInventoryChanged() end
	elseif event == "BAG_UPDATE_DELAYED" then
		CooldownManagerUtils.InvalidateAmmoCache()
		CooldownManagerUtils.InvalidateHealthstoneCache()
		if CooldownManagerUtils.OnEnchantInventoryChanged then CooldownManagerUtils:OnEnchantInventoryChanged() end
		CooldownManagerUtils:ScheduleReminderUpdate()
	elseif event == "BANKFRAME_OPENED" then
		if CooldownManagerUtils.OnBankFrameChanged then CooldownManagerUtils:OnBankFrameChanged(true) end
	elseif event == "BANKFRAME_CLOSED" then
		if CooldownManagerUtils.OnBankFrameChanged then CooldownManagerUtils:OnBankFrameChanged(false) end
	elseif event == "PLAYERBANKSLOTS_CHANGED" then
		if CooldownManagerUtils.OnEnchantInventoryChanged then CooldownManagerUtils:OnEnchantInventoryChanged() end
	elseif event == "UNIT_INVENTORY_CHANGED" then
		local unit = ...
		if unit == "player" then
			CooldownManagerUtils.InvalidateAmmoCache()
			CooldownManagerUtils.InvalidateHealthstoneCache()
			CooldownManagerUtils:OnWeaponEnchantUpdate()
			if CooldownManagerUtils.OnEnchantInventoryChanged then CooldownManagerUtils:OnEnchantInventoryChanged() end
		end
	elseif event == "EDIT_MODE_LAYOUTS_UPDATED" then
		CooldownManagerUtils:ScheduleEditModeLayoutCheck()
	elseif event == "PLAYER_EQUIPMENT_CHANGED" then
		CooldownManagerUtils.InvalidateAmmoCache()
		CooldownManagerUtils:OnWeaponEnchantUpdate(true)
		if CooldownManagerUtils.OnEnchantInventoryChanged then CooldownManagerUtils:OnEnchantInventoryChanged() end
	elseif event == "PLAYER_ENTERING_WORLD" then
		CooldownManagerUtils.InvalidateMinimapTrackingCache()
		CooldownManagerUtils.InvalidateAmmoCache()
		CooldownManagerUtils.InvalidateHealthstoneCache()
		CooldownManagerUtils.InvalidateSpellCooldownCache()
		CooldownManagerUtils:OnWeaponEnchantUpdate(true)
		if CooldownManagerUtils.OnEnchantInventoryChanged then CooldownManagerUtils:OnEnchantInventoryChanged() end
		CooldownManagerUtils:ScheduleEditModeLayoutCheck()
		CooldownManagerUtils:ScheduleCooldownManagerLayoutCheck()
	elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
		CooldownManagerUtils:ScheduleAvailableBuffsRefresh()
		CooldownManagerUtils:ScheduleEditModeLayoutCheck()
		CooldownManagerUtils:ScheduleCooldownManagerLayoutCheck()
	elseif event == "SPELLS_CHANGED" then
		CooldownManagerUtils.InvalidateMinimapTrackingCache()
		CooldownManagerUtils:OnSpellsChanged()
	elseif event == "COOLDOWN_VIEWER_DATA_LOADED" then
		CooldownManagerUtils:ScheduleAvailableBuffsRefresh()
		CooldownManagerUtils:ScheduleCooldownManagerLayoutCheck()
	elseif event == "PLAYER_REGEN_ENABLED" then
		if CooldownManagerUtils.SetCombatVisibilityState then CooldownManagerUtils.SetCombatVisibilityState(false) end
		if CooldownManagerUtils.pendingSourceRefresh then CooldownManagerUtils:RefreshAvailableBuffs() end
		CooldownManagerUtils.InvalidateViewerSpellStates()
		CooldownManagerUtils:ScheduleReminderUpdate()
	elseif event == "ACTIONBAR_UPDATE_USABLE" or event == "SPELL_UPDATE_USABLE" then
		CooldownManagerUtils:OnUsableUpdate()
	elseif event == "UPDATE_SHAPESHIFT_FORM" then
		CooldownManagerUtils.InvalidateSpellCooldownCache()
		CooldownManagerUtils:ScheduleAbilityUpdate()
	elseif event == "SPELL_ACTIVATION_OVERLAY_SHOW" or event == "SPELL_ACTIVATION_OVERLAY_HIDE" or event == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or event == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then
		CooldownManagerUtils:ScheduleAbilityUpdate()
	elseif event == "PLAYER_REGEN_DISABLED" or event == "SPELL_UPDATE_COOLDOWN" or event == "ADDON_RESTRICTION_STATE_CHANGED" then
		if event == "PLAYER_REGEN_DISABLED" and CooldownManagerUtils.SetCombatVisibilityState then CooldownManagerUtils.SetCombatVisibilityState(true) end
		if event == "SPELL_UPDATE_COOLDOWN" then
			CooldownManagerUtils.InvalidateSpellCooldownCache()
			CooldownManagerUtils:UpdateCooldownResetFamilies()
		end
		if event == "PLAYER_REGEN_DISABLED" or event == "ADDON_RESTRICTION_STATE_CHANGED" then CooldownManagerUtils.InvalidateViewerSpellStates() end
		CooldownManagerUtils:ScheduleReminderUpdate()
	else
		CooldownManagerUtils:ScheduleAvailableBuffsRefresh()
	end
end)
