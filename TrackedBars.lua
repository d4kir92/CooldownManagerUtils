local _, CooldownManagerUtils = ...
local BAR_WIDTH = 220
local BAR_HEIGHT = 26
local BAR_UPDATE_INTERVAL = 0.05
local BAR_ATLAS = "UI-HUD-CoolDownManager-Bar"
local BAR_FALLBACK_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"

local function IsReadableNumber(value)
	return not CooldownManagerUtils:IsSecret(value) and type(value) == "number"
end

local function FormatRemaining(remaining)
	if remaining >= 3600 then return format("%dh", math.floor(remaining / 3600)) end
	if remaining >= 60 then return format("%dm", math.floor(remaining / 60)) end
	if remaining >= 10 then return format("%d", math.floor(remaining)) end
	return format("%.1f", remaining)
end

local function CreateTrackedBar(frame, index)
	local bar = CreateFrame("Frame", nil, frame)
	bar:SetSize(BAR_WIDTH, BAR_HEIGHT)
	bar.Icon = bar:CreateTexture(nil, "ARTWORK")
	bar.Icon:SetSize(BAR_HEIGHT, BAR_HEIGHT)
	bar.Icon:SetPoint("LEFT")
	bar.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	bar.Status = CreateFrame("StatusBar", nil, bar)
	bar.Status:SetPoint("TOPLEFT", bar.Icon, "TOPRIGHT", 3, 0)
	bar.Status:SetPoint("BOTTOMRIGHT")
	bar.usesAtlas = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(BAR_ATLAS) ~= nil
	bar.Status:SetStatusBarTexture(bar.usesAtlas and BAR_ATLAS or BAR_FALLBACK_TEXTURE)
	bar.Status:SetMinMaxValues(0, 1)
	bar.Background = bar.Status:CreateTexture(nil, "BACKGROUND")
	bar.Background:SetAllPoints()
	bar.Background:SetColorTexture(0, 0, 0, 0.55)
	bar.Name = bar.Status:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	bar.Name:SetPoint("LEFT", 5, 0)
	bar.Name:SetJustifyH("LEFT")
	bar.Time = bar.Status:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	bar.Time:SetPoint("RIGHT", -5, 0)
	bar.Time:SetJustifyH("RIGHT")
	bar.timeBaseFont, bar.timeBaseSize, bar.timeBaseFlags = bar.Time:GetFont()
	bar.Name:SetPoint("RIGHT", bar.Time, "LEFT", -4, 0)
	bar.Count = bar:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
	bar.Count:SetPoint("BOTTOMRIGHT", bar.Icon, "BOTTOMRIGHT", -1, 1)
	bar.countBaseFont, bar.countBaseSize, bar.countBaseFlags = bar.Count:GetFont()
	bar:SetScript("OnEnter", function(self)
		if not self.spellID or self:GetParent().showTooltips == false then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetSpellByID(self.spellID)
		GameTooltip:Show()
	end)
	bar:SetScript("OnLeave", GameTooltip_Hide)
	frame.trackedBars[index] = bar
	return bar
end

local function UpdateBarTimer(bar, now)
	local expirationTime, duration = bar.expirationTime, bar.duration
	if expirationTime and duration and duration > 0 then
		local remaining = math.max(expirationTime - now, 0)
		bar.Status:SetValue(remaining / duration)
		bar.Time:SetText(bar.showTimer and FormatRemaining(remaining) or "")
	else
		bar.Status:SetValue(1)
		bar.Time:SetText("")
	end
end

local function OnTrackedBarFrameUpdate(ticker, elapsed)
	local frame = ticker:GetParent()
	frame.barElapsed = (frame.barElapsed or 0) + elapsed
	if frame.barElapsed < BAR_UPDATE_INTERVAL then return end
	frame.barElapsed = 0
	local now = GetTime()
	local expired = false
	for index = 1, frame.visibleBarCount or 0 do
		local bar = frame.trackedBars[index]
		UpdateBarTimer(bar, now)
		if bar.expirationTime and bar.expirationTime <= now and not bar.preview then expired = true end
	end
	if expired then CooldownManagerUtils:ScheduleReminderUpdate() end
end

local function GetBarTiming(entry, aura)
	if type(aura) == "table" then
		local expirationTime, duration = aura.expirationTime, aura.duration
		if IsReadableNumber(expirationTime) and IsReadableNumber(duration) then
			if expirationTime > 0 and duration > 0 then return expirationTime, duration end
			return
		end
	end

	local expirationTime, duration = CooldownManagerUtils.GetEntryExpiration(entry)
	if expirationTime and duration and expirationTime > GetTime() and duration >= expirationTime - GetTime() then return expirationTime, duration end
end

function CooldownManagerUtils.UpdateTrackedBarFrame(frame, visibilityAllowed)
	frame.trackedBars = frame.trackedBars or {}
	if not frame.trackedBarTicker then
		frame.trackedBarTicker = CreateFrame("Frame", nil, frame)
		frame.trackedBarTicker:SetScript("OnUpdate", OnTrackedBarFrameUpdate)
	end

	local editMode = CooldownManagerUtils.IsEditModeActive()
	local geometry = CooldownManagerUtils.GetReminderBarGeometry(frame)
	local scale = geometry.scale
	local spacing = math.max(geometry.padding, 0)
	local growUp = geometry.forward == false
	local count = 0
	local cooldownTextScale = CooldownManagerUtils.GetCooldownTextScale and CooldownManagerUtils:GetCooldownTextScale() or 1
	local countTextScale = CooldownManagerUtils.GetCountTextScale and CooldownManagerUtils:GetCountTextScale() or 1
	for _, entry in ipairs(CooldownManagerUtils:GetTrackedBarEntries()) do
		local entryAllowed, entryAlpha = true, 1
		if not editMode and CooldownManagerUtils.EvaluateEntryVisibility then
			entryAllowed, entryAlpha = CooldownManagerUtils.EvaluateEntryVisibility(entry, true)
		end
		local present, aura
		if editMode or entryAllowed then
			present, aura = CooldownManagerUtils.GetEntryAuraState(entry)
		end
		if editMode or (entryAllowed and present == true) then
			count = count + 1
			local bar = frame.trackedBars[count] or CreateTrackedBar(frame, count)
			bar:SetAlpha(editMode and 1 or entryAlpha)
			if bar.appliedCooldownScale ~= cooldownTextScale and bar.timeBaseFont and bar.timeBaseSize then
				bar.Time:SetFont(bar.timeBaseFont, math.max(6, math.floor(bar.timeBaseSize * cooldownTextScale + 0.5)), bar.timeBaseFlags)
				bar.appliedCooldownScale = cooldownTextScale
			end
			if bar.appliedCountScale ~= countTextScale and bar.countBaseFont and bar.countBaseSize then
				bar.Count:SetFont(bar.countBaseFont, math.max(6, math.floor(bar.countBaseSize * countTextScale + 0.5)), bar.countBaseFlags)
				bar.appliedCountScale = countTextScale
			end
			bar:SetScale(scale)
			bar:ClearAllPoints()
			local offset = (count - 1) * (BAR_HEIGHT * scale + spacing) / scale
			if growUp then
				bar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, offset)
			else
				bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -offset)
			end
			bar.spellID = entry.spellID
			bar.preview = present ~= true
			bar.showTimer = frame.showTimer ~= false
			bar.Icon:SetTexture(entry.iconID)
			bar.Icon:SetDesaturated(bar.preview)
			bar.Name:SetText(entry.name)
			bar.expirationTime, bar.duration = GetBarTiming(entry, present == true and aura or nil)
			if entry.harmful then
				bar.Status:SetStatusBarColor(0.85, 0.2, 0.2)
			elseif bar.usesAtlas then
				bar.Status:SetStatusBarColor(1, 1, 1)
			else
				bar.Status:SetStatusBarColor(1, 0.5, 0.25)
			end
			local stacks = type(aura) == "table" and aura.applications
			local showStacks = present == true and IsReadableNumber(stacks) and stacks > 1
			bar.Count:SetText(showStacks and stacks or "")
			bar:EnableMouse(frame.showTooltips ~= false and not editMode)
			UpdateBarTimer(bar, GetTime())
			bar:Show()
		end
	end

	for index = count + 1, #frame.trackedBars do
		frame.trackedBars[index]:Hide()
	end

	frame.visibleBarCount = count
	CooldownManagerUtils.FinishReminderBar(frame, 0, geometry, visibilityAllowed)
	local height = count > 0 and count * BAR_HEIGHT * scale + (count - 1) * spacing or BAR_HEIGHT * scale
	frame:SetSize(BAR_WIDTH * scale, height)
	if frame.Label then frame.Label:SetShown(editMode and count == 0) end
	frame:SetShown(editMode or (count > 0 and visibilityAllowed))
end
