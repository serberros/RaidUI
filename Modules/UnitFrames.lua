local addonName = "RaidUI"
local RaidUI = _G[addonName]
local SpellRange = LibStub("SpellRange-1.0")
local LSM = LibStub("LibSharedMedia-3.0")

local backdrop = {
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	tile = false,
	edgeSize = 1,
	insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local function createStatusBar(parent, layer)
	local bar = CreateFrame("StatusBar", nil, parent)
	bar:SetMinMaxValues(0, 1)
	bar:SetValue(1)
	bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
	bar:SetFrameLevel(parent:GetFrameLevel() + (layer or 1))
	return bar
end

function RaidUI:ConfigureUnitFrame(frame)
	if frame.raidUIConfigured then
		return
	end
	frame.raidUIConfigured = true
	if InCombatLockdown() then
		frame.raidUIPendingSize = true
	else
		frame:SetSize(self.db.profile.width, self.db.profile.height)
	end
	frame:SetBackdrop(backdrop)
	frame:SetBackdropColor(0.06, 0.06, 0.06, 1)
	frame:SetBackdropBorderColor(0, 0, 0, 1)
	frame:RegisterForClicks("AnyUp")
	frame:RegisterEvent("UNIT_HEALTH")
	frame:RegisterEvent("UNIT_MAXHEALTH")
	frame:RegisterEvent("UNIT_POWER")
	frame:RegisterEvent("UNIT_MAXPOWER")
	frame:RegisterEvent("UNIT_HEAL_PREDICTION")
	frame:RegisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
	frame:RegisterEvent("UNIT_AURA")

	frame.health = createStatusBar(frame, 1)
	frame.health:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
	frame.health:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 5)
	frame.health:SetStatusBarColor(0.18, 0.68, 0.24, 1)
	frame.health:SetMinMaxValues(0, 1)
	frame.health:SetValue(1)

	frame.power = createStatusBar(frame, 2)
	frame.power:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
	frame.power:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
	frame.power:SetHeight(4)
	frame.power:SetStatusBarColor(0.15, 0.35, 0.9, 1)

	frame.incomingHeals = createStatusBar(frame, 3)
	frame.incomingHeals:SetPoint("TOPLEFT", frame.health, "TOPLEFT")
	frame.incomingHeals:SetPoint("BOTTOMLEFT", frame.health, "BOTTOMLEFT")
	frame.incomingHeals:SetStatusBarColor(0.2, 1, 0.2, 0.45)

	frame.absorbs = createStatusBar(frame, 4)
	frame.absorbs:SetPoint("TOPLEFT", frame.health, "TOPLEFT")
	frame.absorbs:SetPoint("BOTTOMLEFT", frame.health, "BOTTOMLEFT")
	frame.absorbs:SetStatusBarColor(0.95, 0.85, 0.25, 0.65)

	frame.textOverlay = CreateFrame("Frame", nil, frame)
	frame.textOverlay:SetAllPoints(frame)
	frame.textOverlay:SetFrameLevel(frame:GetFrameLevel() + 5)

	frame.nameText = frame.textOverlay:CreateFontString(nil, "OVERLAY")
	frame.nameText:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -3)
	frame.nameText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -3)
	frame.nameText:SetJustifyH("LEFT")
	frame.nameText:SetWordWrap(false)
	frame.nameText:SetTextColor(1, 1, 1, 1)

	frame.healthText = frame.textOverlay:CreateFontString(nil, "OVERLAY")
	frame.healthText:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 5)
	frame.healthText:SetJustifyH("RIGHT")
	frame.healthText:SetTextColor(1, 1, 1, 0.9)

	self:ApplyUnitFrameSettings(frame)
end

function RaidUI:ApplyUnitFrameSettings(frame)
	if not frame or not frame.raidUIConfigured then
		return
	end

	local profile = self.db.profile
	local font = LSM:Fetch("font", profile.font) or STANDARD_TEXT_FONT
	local texture = LSM:Fetch("statusbar", profile.texture) or "Interface\\TargetingFrame\\UI-StatusBar"
	if InCombatLockdown() then
		frame.raidUIPendingSize = true
	else
		frame:SetSize(profile.width, profile.height)
		frame.raidUIPendingSize = nil
	end
	frame.health:SetStatusBarTexture(texture)
	frame.power:SetStatusBarTexture(texture)
	frame.incomingHeals:SetStatusBarTexture(texture)
	frame.absorbs:SetStatusBarTexture(texture)
	frame.nameText:SetFont(font, profile.fontSize, "OUTLINE")
	frame.healthText:SetFont(font, profile.fontSize - 1, "OUTLINE")
	self:UpdateUnitFrame(frame)
end

function RaidUI:UpdateUnitFrame(frame)
	if not frame.raidUIConfigured then
		return
	end
	local unit = frame.unit or frame:GetAttribute("unit")
	if not unit or not UnitExists(unit) then
		frame.nameText:SetText("")
		frame.healthText:SetText("")
		frame.health:SetValue(0)
		frame.power:SetValue(0)
		frame.incomingHeals:SetValue(0)
		frame.absorbs:SetValue(0)
		return
	end

	local health = UnitHealth(unit) or 0
	local maxHealth = UnitHealthMax(unit) or 1
	if maxHealth < 1 then
		maxHealth = 1
	end
	frame.health:SetMinMaxValues(0, maxHealth)
	frame.health:SetValue(health)

	local power = UnitPower(unit) or 0
	local maxPower = UnitPowerMax(unit) or 1
	if maxPower < 1 then
		maxPower = 1
	end
	frame.power:SetMinMaxValues(0, maxPower)
	frame.power:SetValue(power)

	local incoming = UnitGetIncomingHeals(unit) or 0
	local missingHealth = math.max(0, maxHealth - health)
	local innerWidth = math.max(1, frame.health:GetWidth())
	local effectiveIncoming = math.min(incoming, missingHealth)
	local incomingWidth = effectiveIncoming / maxHealth * innerWidth
	frame.incomingHeals:ClearAllPoints()
	frame.incomingHeals:SetPoint("TOPLEFT", frame.health:GetStatusBarTexture(), "TOPRIGHT", 0, 0)
	frame.incomingHeals:SetPoint("BOTTOMLEFT", frame.health:GetStatusBarTexture(), "BOTTOMRIGHT", 0, 0)
	frame.incomingHeals:SetWidth(incomingWidth)
	frame.incomingHeals:SetMinMaxValues(0, 1)
	frame.incomingHeals:SetValue(incomingWidth > 0 and 1 or 0)
	local absorbs = UnitGetTotalAbsorbs(unit) or 0
	local absorbWidth = math.min(absorbs, math.max(0, missingHealth - effectiveIncoming)) / maxHealth * innerWidth
	frame.absorbs:ClearAllPoints()
	frame.absorbs:SetPoint("TOPLEFT", frame.incomingHeals, "TOPRIGHT", 0, 0)
	frame.absorbs:SetPoint("BOTTOMLEFT", frame.incomingHeals, "BOTTOMRIGHT", 0, 0)
	frame.absorbs:SetWidth(absorbWidth)
	frame.absorbs:SetMinMaxValues(0, 1)
	frame.absorbs:SetValue(absorbWidth > 0 and 1 or 0)

	local name = UnitName(unit) or ""
	frame.nameText:SetText(name)
	frame.healthText:SetText(health > 0 and math.floor(health / maxHealth * 100 + 0.5) .. "%" or "")
end

function RaidUI:UpdateUnitRange(frame, elapsed)
	frame.rangeElapsed = (frame.rangeElapsed or 0) + elapsed
	if frame.rangeElapsed < 0.2 then
		return
	end
	frame.rangeElapsed = 0

	local unit = frame.unit or frame:GetAttribute("unit")
	if not unit or not UnitExists(unit) then
		frame:SetAlpha(1)
		return
	end
	local range = SpellRange.IsSpellInRange(self.db.profile.rangeSpell, unit)
	if range == 0 then
		frame:SetAlpha(0.45)
	else
		frame:SetAlpha(1)
	end
end

function RaidUI:UpdateAllUnitFrames()
	if not self.partyHeader then
		return
	end
	local headers = { self.partyHeader, self.raidHeader }
	for headerIndex = 1, #headers do
		local header = headers[headerIndex]
		local children = { header:GetChildren() }
		for childIndex = 1, #children do
			local child = children[childIndex]
			if child.raidUIPendingSize and not InCombatLockdown() then
				child:SetSize(self.db.profile.width, self.db.profile.height)
				child.raidUIPendingSize = nil
			end
			self:ApplyUnitFrameSettings(child)
		end
	end
end

function RaidUI:UpdateHeaders()
	if InCombatLockdown() then
		self.pendingHeaderUpdate = true
		return
	end

	local profile = self.db.profile
	local growthY = profile.growth == "UP" and "UP" or "DOWN"
	local yOffset = growthY == "UP" and profile.spacing or -profile.spacing
	local headers = { self.partyHeader, self.raidHeader }
	for index = 1, #headers do
		local header = headers[index]
		header:SetAttribute("point", "TOP")
		header:SetAttribute("xOffset", 0)
		header:SetAttribute("yOffset", yOffset)
		header:SetAttribute("columnAnchorPoint", "LEFT")
		header:SetAttribute("columnSpacing", profile.spacing)
		header:SetAttribute("unitsPerColumn", 5)
		header:SetAttribute("maxColumns", index == 1 and 1 or 8)
		header:SetAttribute("groupBy", "GROUP")
		header:SetAttribute("groupingOrder", "1,2,3,4,5,6,7,8")
		header:SetAttribute("sortMethod", "INDEX")
		header:SetAttribute("groupFilter", "1,2,3,4,5,6,7,8")
		header:SetAttribute("showParty", index == 1 and true or false)
		header:SetAttribute("showRaid", index == 2 and true or false)
		header:SetAttribute("showPlayer", true)
		header:SetAttribute("showSolo", index == 1 and true or false)
		header:SetAttribute("showPartyPets", false)
		header:SetAttribute("showRaidPets", false)
		header:SetAttribute("template", "RaidUIUnitButtonTemplate")
		if profile.enabled then
			header:Show()
		else
			header:Hide()
		end
	end
	self:UpdateAllUnitFrames()
end

function RaidUI:CreateUnitFrames()
	if self.partyHeader then
		return
	end
	if InCombatLockdown() then
		self.pendingHeaderCreation = true
		return
	end

	self.partyHeader = CreateFrame("Frame", "RaidUIPartyHeader", UIParent, "SecureGroupHeaderTemplate")
	self.partyHeader:SetPoint("CENTER", UIParent, "CENTER", -220, 0)
	self.raidHeader = CreateFrame("Frame", "RaidUIRaidHeader", UIParent, "SecureGroupHeaderTemplate")
	self.raidHeader:SetPoint("CENTER", UIParent, "CENTER", -220, 0)
	self:UpdateHeaders()
end
