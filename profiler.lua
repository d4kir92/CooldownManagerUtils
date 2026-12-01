local _, CooldownManagerUtils = ...
if CooldownManagerUtils.LoadMark then CooldownManagerUtils.LoadMark("code start") end
CooldownManagerUtils:SetupProfiler({
	title = "CooldownManagerUtils",
	prefix = "CMU",
	command = "/cmuprofile",
	db = function()
		CooldownManagerUtilsGlobalDB = CooldownManagerUtilsGlobalDB or {}

		return CooldownManagerUtilsGlobalDB
	end,
	stateFlags = function(flags)
		if CooldownViewerSettings ~= nil and CooldownViewerSettings:IsShown() then tinsert(flags, 1, "CDM") end
		if EditModeManagerFrame ~= nil and EditModeManagerFrame:IsShown() then tinsert(flags, "EditMode") end
		if IsInGroup ~= nil and IsInGroup() then tinsert(flags, IsInRaid() and "raid" or "group") end
	end,
	settingsLines = function(lines)
		local options = CooldownManagerUtilsDB and CooldownManagerUtilsDB.options
		local keys = {}
		for key, value in pairs(type(options) == "table" and options or {}) do
			local kind = type(value)
			if type(key) == "string" and (kind == "boolean" or kind == "number" or kind == "string") then tinsert(keys, key) end
		end

		table.sort(keys)
		local line = {}
		for _, key in ipairs(keys) do
			tinsert(line, key .. "=" .. tostring(options[key]))
			if #line == 6 then
				tinsert(lines, "  " .. table.concat(line, ", "))
				line = {}
			end
		end

		if #line > 0 then tinsert(lines, "  " .. table.concat(line, ", ")) end
		local profile = CooldownManagerUtils.activeCooldownManagerProfile
		local selected = 0
		for _ in pairs(type(profile) == "table" and type(profile.selected) == "table" and profile.selected or {}) do
			selected = selected + 1
		end

		tinsert(lines, format("  profile=%s/%s, selected reminders=%d, available entries=%d", tostring(CooldownManagerUtils.activeCooldownManagerSpecKey), tostring(CooldownManagerUtils.activeCooldownManagerLayoutKey), selected, #(CooldownManagerUtils.availableBuffs or {})))
	end,
	skipTables = {"LANGUAGES", "retailProcCategories"},
})

CooldownManagerUtils:AddSlash("cmuprofile", function(args) CooldownManagerUtils:ProfilerCommand(args) end)
