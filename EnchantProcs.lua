local _, CooldownManagerUtils = ...

local ENCHANT_PROC_CATALOG = {
	{
		enchantIDs = {1900},
		enchantSpellID = 20034,
		spellID = 20007,
		auraSpellIDs = {20007}
	},
	{
		enchantIDs = {7940},
		enchantSpellID = 1231128,
		spellID = 1231124,
		auraSpellIDs = {1231124}
	},
	{
		enchantIDs = {7943},
		enchantSpellID = 1232172,
		spellID = 1232169,
		auraSpellIDs = {1232169}
	},
	{
		enchantIDs = {7941},
		enchantSpellID = 1231139,
		spellID = 1231138,
		auraSpellIDs = {1231138}
	},
	{
		enchantIDs = {7942},
		enchantSpellID = 1231164,
		spellID = 1231162,
		auraSpellIDs = {1231162}
	},
	{
		enchantIDs = {8216},
		enchantSpellID = 1248757,
		spellID = 1299796,
		auraSpellIDs = {1299796}
	},
	{
		enchantIDs = {8217},
		enchantSpellID = 1248805,
		spellID = 1248808,
		auraSpellIDs = {1248808, 1323377, 1323392, 1323400, 1323410, 1323418, 1323419}
	},
	{
		enchantIDs = {44},
		enchantSpellID = 7426,
		spellID = 7423,
		auraSpellIDs = {7423}
	},
	{
		enchantIDs = {63},
		enchantSpellID = 13538,
		spellID = 7447,
		auraSpellIDs = {7447}
	},
	{
		enchantIDs = {8220, 253},
		enchantSpellID = 1249071,
		spellID = 1249073,
		auraSpellIDs = {1249073, 7848}
	},
	{
		enchantIDs = {8712},
		enchantSpellID = 1309765,
		spellID = 1309761,
		auraSpellIDs = {1309761}
	},
	{
		itemIDs = {10626},
		itemID = 10626,
		spellID = 12686,
		auraSpellIDs = {12686}
	}
}

local ENCHANT_PROC_BY_ENCHANT_ID = {}
local ITEM_PROC_BY_ITEM_ID = {}
local ENCHANT_PROC_BY_SPELL_ID = {}

for _, definition in ipairs(ENCHANT_PROC_CATALOG) do
	if definition.enchantIDs then
		for _, enchantID in ipairs(definition.enchantIDs) do
			ENCHANT_PROC_BY_ENCHANT_ID[enchantID] = definition
		end
	end

	if definition.itemIDs then
		for _, itemID in ipairs(definition.itemIDs) do
			ITEM_PROC_BY_ITEM_ID[itemID] = definition
		end
	end

	ENCHANT_PROC_BY_SPELL_ID[definition.spellID] = definition
	for _, auraSpellID in ipairs(definition.auraSpellIDs) do
		ENCHANT_PROC_BY_SPELL_ID[auraSpellID] = definition
	end
end

local ownedStates = {}
local ownedSignature = ""
local ownedDirty = true
local bankOpen = false

local function GetContainerSlotCount(bag)
	if C_Container and type(C_Container.GetContainerNumSlots) == "function" then
		local ok, count = pcall(C_Container.GetContainerNumSlots, bag)
		if ok and type(count) == "number" then return count end
	elseif type(GetContainerNumSlots) == "function" then
		local ok, count = pcall(GetContainerNumSlots, bag)
		if ok and type(count) == "number" then return count end
	end
	return 0
end

local function GetContainerSlotLink(bag, slot)
	if C_Container and type(C_Container.GetContainerItemLink) == "function" then
		local ok, link = pcall(C_Container.GetContainerItemLink, bag, slot)
		if ok and type(link) == "string" then return link end
	elseif type(GetContainerItemLink) == "function" then
		local ok, link = pcall(GetContainerItemLink, bag, slot)
		if ok and type(link) == "string" then return link end
	end
end

local function GetItemLinkEnchantID(link)
	if type(link) ~= "string" then return end
	local enchantID = tonumber(link:match("item:%d+:(%d+)"))
	if enchantID and enchantID > 0 then return enchantID end
end

local function GetItemLinkItemID(link)
	if type(link) ~= "string" then return end
	local itemID = tonumber(link:match("item:(%d+)"))
	if itemID and itemID > 0 then return itemID end
end

local function GetBankEnchantDB()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	if type(CooldownManagerUtilsDB.bankEnchantProcs) ~= "table" then CooldownManagerUtilsDB.bankEnchantProcs = {} end
	return CooldownManagerUtilsDB.bankEnchantProcs
end

local function GetBankItemDB()
	CooldownManagerUtilsDB = CooldownManagerUtilsDB or {}
	if type(CooldownManagerUtilsDB.bankItemProcs) ~= "table" then CooldownManagerUtilsDB.bankItemProcs = {} end
	return CooldownManagerUtilsDB.bankItemProcs
end

local function RecordOwnedDefinition(states, definition, location)
	if not definition then return end
	local state = states[definition.spellID]
	if not state then
		state = {}
		states[definition.spellID] = state
	end

	state[location] = true
end

local function RecordOwned(states, enchantID, location)
	RecordOwnedDefinition(states, enchantID and ENCHANT_PROC_BY_ENCHANT_ID[enchantID], location)
end

local function RecordOwnedItem(states, itemID, location)
	local definition = itemID and ITEM_PROC_BY_ITEM_ID[itemID]
	if not definition then return end
	RecordOwnedDefinition(states, definition, location)
	if definition.itemID and C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
		local ok, name
		if type(C_Item.GetItemNameByID) == "function" then ok, name = pcall(C_Item.GetItemNameByID, definition.itemID) end
		if not ok or type(name) ~= "string" or name == "" then pcall(C_Item.RequestLoadItemDataByID, definition.itemID) end
	end
end

local function ScanContainer(bag, callback)
	local numSlots = GetContainerSlotCount(bag)
	if numSlots <= 0 then return end
	for slot = 1, numSlots do
		local link = GetContainerSlotLink(bag, slot)
		local enchantID = GetItemLinkEnchantID(link)
		if enchantID and ENCHANT_PROC_BY_ENCHANT_ID[enchantID] then callback("enchant", enchantID) end
		local itemID = GetItemLinkItemID(link)
		if itemID and ITEM_PROC_BY_ITEM_ID[itemID] then callback("item", itemID) end
	end
end

local function ScanBankContainers()
	local bankEnchantDB = GetBankEnchantDB()
	local bankItemDB = GetBankItemDB()
	wipe(bankEnchantDB)
	wipe(bankItemDB)
	local scanned = {}
	local function ScanBankBag(bag)
		if type(bag) ~= "number" or scanned[bag] then return end
		scanned[bag] = true
		ScanContainer(bag, function(kind, id)
			if kind == "item" then
				bankItemDB[id] = true
			else
				bankEnchantDB[id] = true
			end
		end)
	end

	local mainBank = Enum and Enum.BagIndex and Enum.BagIndex.Bank or BANK_CONTAINER or -1
	ScanBankBag(mainBank)
	local bagSlots = NUM_BAG_SLOTS or 4
	local bankBagSlots = NUM_BANKBAGSLOTS or 7
	for bag = bagSlots + 1, bagSlots + bankBagSlots do
		ScanBankBag(bag)
	end

	if Enum and Enum.BagIndex then
		for tabIndex = 1, 6 do
			ScanBankBag(Enum.BagIndex["CharacterBankTab_" .. tabIndex])
		end
	end
end

local function BuildOwnedSignature(states)
	local parts = {}
	for _, definition in ipairs(ENCHANT_PROC_CATALOG) do
		local state = states[definition.spellID]
		if state then
			local mask = (state.equipped and 1 or 0) + (state.bags and 2 or 0) + (state.bank and 4 or 0)
			table.insert(parts, definition.spellID .. ":" .. mask)
		end
	end
	return table.concat(parts, ",")
end

local function RefreshOwnedStates()
	ownedDirty = false
	wipe(ownedStates)
	if not CooldownManagerUtils:IsForever() then
		local changed = ownedSignature ~= ""
		ownedSignature = ""
		return changed
	end

	if bankOpen then ScanBankContainers() end
	if type(GetInventoryItemLink) == "function" then
		local firstSlot = INVSLOT_FIRST_EQUIPPED or 1
		local lastSlot = INVSLOT_LAST_EQUIPPED or 19
		for slot = firstSlot, lastSlot do
			local ok, link = pcall(GetInventoryItemLink, "player", slot)
			if ok then
				RecordOwned(ownedStates, GetItemLinkEnchantID(link), "equipped")
				RecordOwnedItem(ownedStates, GetItemLinkItemID(link), "equipped")
			end
		end
	end

	if type(GetWeaponEnchantInfo) == "function" then
		local ok, hasMain, _, _, mainID, hasOff, _, _, offID, hasRanged, _, _, rangedID = pcall(GetWeaponEnchantInfo)
		if ok then
			if hasMain and type(mainID) == "number" then RecordOwned(ownedStates, mainID, "equipped") end
			if hasOff and type(offID) == "number" then RecordOwned(ownedStates, offID, "equipped") end
			if hasRanged and type(rangedID) == "number" then RecordOwned(ownedStates, rangedID, "equipped") end
		end
	end

	local maxBag = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
	for bag = 0, maxBag do
		ScanContainer(bag, function(kind, id)
			if kind == "item" then
				RecordOwnedItem(ownedStates, id, "bags")
			else
				RecordOwned(ownedStates, id, "bags")
			end
		end)
	end

	for enchantID in pairs(GetBankEnchantDB()) do
		RecordOwned(ownedStates, enchantID, "bank")
	end

	for itemID in pairs(GetBankItemDB()) do
		RecordOwnedItem(ownedStates, itemID, "bank")
	end

	local signature = BuildOwnedSignature(ownedStates)
	local changed = signature ~= ownedSignature
	ownedSignature = signature
	return changed
end

function CooldownManagerUtils.GetEnchantProcCatalog()
	return ENCHANT_PROC_CATALOG
end

function CooldownManagerUtils.GetEnchantProcBySpellID(spellID)
	if not CooldownManagerUtils:IsForever() or type(spellID) ~= "number" then return end
	return ENCHANT_PROC_BY_SPELL_ID[spellID]
end

function CooldownManagerUtils:HasOwnedEnchantProcs()
	if not self:IsForever() then return false end
	if ownedDirty then RefreshOwnedStates() end
	return next(ownedStates) ~= nil
end

function CooldownManagerUtils:IsEnchantProcOwned(definitionOrSpellID)
	if not self:IsForever() then return false end
	local definition = type(definitionOrSpellID) == "table" and definitionOrSpellID or ENCHANT_PROC_BY_SPELL_ID[definitionOrSpellID]
	if not definition then return false end
	if ownedDirty then RefreshOwnedStates() end
	return ownedStates[definition.spellID] ~= nil
end

function CooldownManagerUtils:GetEnchantProcLocationText(definitionOrSpellID)
	if not self:IsForever() then return end
	local definition = type(definitionOrSpellID) == "table" and definitionOrSpellID or ENCHANT_PROC_BY_SPELL_ID[definitionOrSpellID]
	if not definition then return end
	if ownedDirty then RefreshOwnedStates() end
	local state = ownedStates[definition.spellID]
	if not state then return end
	local locations = {}
	if state.equipped then table.insert(locations, self:Trans("LID_ENCHANTPROC_LOC_EQUIPPED")) end
	if state.bags then table.insert(locations, self:Trans("LID_ENCHANTPROC_LOC_BAGS")) end
	if state.bank then table.insert(locations, self:Trans("LID_ENCHANTPROC_LOC_BANK")) end
	return table.concat(locations, ", ")
end

function CooldownManagerUtils:GetEnchantProcSourceName(definition)
	if type(definition) ~= "table" then return end
	if definition.itemID then
		if C_Item and type(C_Item.GetItemNameByID) == "function" then
			local ok, name = pcall(C_Item.GetItemNameByID, definition.itemID)
			if ok and type(name) == "string" and name ~= "" then return name end
		end
		if type(GetItemInfo) == "function" then
			local ok, name = pcall(GetItemInfo, definition.itemID)
			if ok and type(name) == "string" and name ~= "" then return name end
		end
		if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then pcall(C_Item.RequestLoadItemDataByID, definition.itemID) end
		return
	end
	if not definition.enchantSpellID then return end
	if C_Spell and type(C_Spell.GetSpellName) == "function" then
		local ok, name = pcall(C_Spell.GetSpellName, definition.enchantSpellID)
		if ok and type(name) == "string" and name ~= "" then return name end
	elseif type(GetSpellInfo) == "function" then
		local ok, name = pcall(GetSpellInfo, definition.enchantSpellID)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
end

function CooldownManagerUtils:GetOwnedEnchantProcEntries()
	if not self:IsForever() then return {} end
	if ownedDirty then RefreshOwnedStates() end
	local entries = {}
	for _, definition in ipairs(ENCHANT_PROC_CATALOG) do
		if ownedStates[definition.spellID] then
			local spell = self.CreateActiveBuffSpell(definition.spellID)
			if spell then
				spell.enchantProc = definition
				spell.candidates = {}
				for _, auraSpellID in ipairs(definition.auraSpellIDs) do
					table.insert(spell.candidates, auraSpellID)
				end
				table.insert(entries, spell)
			end
		end
	end

	table.sort(entries, function(left, right) return left.name < right.name end)
	return entries
end

function CooldownManagerUtils.AddOwnedEnchantProcEntries(availableBuffs, availableBuffsBySpellID)
	if not CooldownManagerUtils:IsForever() then return end
	for _, spell in ipairs(CooldownManagerUtils:GetOwnedEnchantProcEntries()) do
		if not availableBuffsBySpellID[spell.spellID] then
			local entry = {
				spellID = spell.spellID,
				name = spell.name,
				iconID = spell.iconID,
				defaultCategory = spell.enchantProc and spell.enchantProc.itemID and "itemProc" or "enchantProc",
				reactiveAbility = true,
				enchantProc = spell.enchantProc,
				isLearned = true,
				candidates = spell.candidates
			}
			availableBuffsBySpellID[entry.spellID] = entry
			table.insert(availableBuffs, entry)
		end
	end
end

function CooldownManagerUtils:OnEnchantInventoryChanged()
	ownedDirty = true
	if not self:IsForever() then return end
	if RefreshOwnedStates() then
		local abilityFrame = self.reminderFrames and self.reminderFrames.ability
		if abilityFrame then abilityFrame.auraContainerFilterDirty = true end
		self:OnActiveBuffsChanged()
		if self.ScheduleAvailableBuffsRefresh then self:ScheduleAvailableBuffsRefresh() end
	end
end

function CooldownManagerUtils:OnBankFrameChanged(isOpen)
	if isOpen ~= nil then bankOpen = isOpen == true end
	self:OnEnchantInventoryChanged()
end
