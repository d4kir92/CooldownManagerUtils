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
	skipTables = {"LANGUAGES", "retailProcCategories"},
})

CooldownManagerUtils:AddSlash("cmuprofile", function(args) CooldownManagerUtils:ProfilerCommand(args) end)
