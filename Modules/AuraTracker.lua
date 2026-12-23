local RaidUI = _G["RaidUI"]
local customGlow
local wipeTable = wipe

local maxDebuffIcons = 3
local maxBuffIcons = 4
local auraBackdrop = {
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	tile = false,
	edgeSize = 1,
	insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local trackedBuffSpells = {
	[17] = true,     -- Power Word: Shield
	[139] = true,    -- Renew
	[774] = true,    -- Rejuvenation
	[974] = true,    -- Earth Shield
	[33763] = true,  -- Lifebloom
	[53563] = true,  -- Beacon of Light
	[61295] = true,  -- Riptide
	[102351] = true, -- Cenarion Ward
	[115151] = true, -- Renewing Mist
	[124682] = true, -- Enveloping Mist
}

local dispelRulesByClass = {
	DRUID = {
		{ spellID = 2782, types = { Curse = true, Poison = true } },
		{ spellID = 88423, types = { Magic = true }, specialization = 105 },
	},
	MAGE = {
		{ spellID = 475, types = { Curse = true } },
	},
	MONK = {
		{ spellID = 115450, types = { Disease = true, Poison = true } },
		{ spellID = 115450, types = { Magic = true }, specialization = 270 },
	},
	PALADIN = {
		{ spellID = 4987, types = { Disease = true, Poison = true } },
		{ spellID = 4987, types = { Magic = true }, specialization = 65 },
	},
	PRIEST = {
		{ spellID = 527, types = { Magic = true, Disease = true } },
		{ spellID = 528, types = { Disease = true } },
	},
	SHAMAN = {
		{ spellID = 77130, types = { Curse = true } },
		{ spellID = 77130, types = { Magic = true }, specialization = 264 },
	},
	WARLOCK = {
		{ spellID = 19505, types = { Magic = true } },
	},
}

local pixelAnchors = {
	{ "TOPLEFT", 1, -1 },
	{ "TOP", 0, -1 },
	{ "TOPRIGHT", -1, -1 },
	{ "RIGHT", -1, 0 },
	{ "BOTTOMRIGHT", -1, 1 },
	{ "BOTTOM", 0, 1 },
	{ "BOTTOMLEFT", 1, 1 },
	{ "LEFT", 1, 0 },
}

local function getCustomGlow()
	if not customGlow then
		customGlow = LibStub("LibCustomGlow-1.0", true)
	end
	return customGlow
end

local function createAuraIcon(parent, size, point, relativePoint, x, y)
	local icon = CreateFrame("Frame", nil, parent)
	icon:SetSize(size, size)
	icon:SetPoint(point, parent, relativePoint, x, y)
	icon:SetBackdrop(auraBackdrop)
	icon:SetBackdropColor(0, 0, 0, 0.9)
	icon:SetBackdropBorderColor(0, 0, 0, 1)

	icon.texture = icon:CreateTexture(nil, "ARTWORK")
	icon.texture:SetPoint("TOPLEFT", icon, "TOPLEFT", 1, -1)
	icon.texture:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
	icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	icon.texture:Show()

	icon.cooldown = CreateFrame("Cooldown", nil, icon, "CooldownFrameTemplate")
	icon.cooldown:SetAllPoints(icon)
	icon.cooldown:Hide()

	icon.count = icon:CreateFontString(nil, "OVERLAY")
	icon.count:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
	icon.count:SetFont(STANDARD_TEXT_FONT, math.max(7, size - 3), "OUTLINE")
	icon.count:SetJustifyH("RIGHT")
	icon:Hide()
	return icon
end

local function hideAuraIcon(icon)
	icon.cooldown:Hide()
	icon.count:Hide()
	icon:Hide()
end

local function showAuraIcon(icon, texture, count, duration, expirationTime, color)
	icon.texture:SetTexture(texture)
	if color then
		icon:SetBackdropBorderColor(color.r, color.g, color.b, 1)
	else
		icon:SetBackdropBorderColor(0, 0, 0, 1)
	end

	if count and count > 1 then
		icon.count:SetText(tostring(count))
		icon.count:Show()
	else
		icon.count:SetText("")
		icon.count:Hide()
	end

	if duration and duration > 0 and expirationTime and expirationTime > 0 then
		CooldownFrame_SetTimer(icon.cooldown, expirationTime - duration, duration, 1)
		icon.cooldown:Show()
	else
		icon.cooldown:Hide()
	end
	icon:Show()
end

local function updateFallbackGlow(glow, elapsed)
	glow.elapsed = glow.elapsed + elapsed
	if glow.elapsed < 0.05 then
		return
	end
	local elapsedTime = glow.elapsed
	glow.elapsed = 0
	glow.phase = (glow.phase + elapsedTime * 1.5) % 1
	for index = 1, #glow.pixels do
		local progress = (glow.phase + (index - 1) / #glow.pixels) % 1
		glow.pixels[index]:SetAlpha(1 - math.abs(progress * 2 - 1))
	end
end

local function createFallbackGlow(frame)
	if frame.raidUIAuraFallbackGlow then
		return frame.raidUIAuraFallbackGlow
	end

	local glow = CreateFrame("Frame", nil, frame)
	frame.raidUIAuraFallbackGlow = glow
	glow:SetAllPoints(frame)
	glow:SetFrameLevel(frame:GetFrameLevel() + 10)
	glow.pixels = {}
	for index = 1, #pixelAnchors do
		local anchor = pixelAnchors[index]
		local pixel = glow:CreateTexture(nil, "OVERLAY")
		pixel:SetTexture("Interface\\Buttons\\WHITE8X8")
		pixel:SetSize(4, 4)
		pixel:SetPoint(anchor[1], glow, anchor[1], anchor[2], anchor[3])
		pixel:Show()
		glow.pixels[index] = pixel
	end
	glow.elapsed = 0
	glow.phase = 0
	glow:SetScript("OnUpdate", updateFallbackGlow)
	glow:Hide()
	return glow
end

local function stopDispelGlow(frame)
	if not frame.raidUIDispelGlowType then
		return
	end

	local glowLibrary = getCustomGlow()
	if frame.raidUIUsingCustomGlow and glowLibrary and glowLibrary.PixelGlow_Stop then
		glowLibrary.PixelGlow_Stop(frame, "RaidUIAura")
	end
	if frame.raidUIAuraFallbackGlow then
		frame.raidUIAuraFallbackGlow:Hide()
	end
	frame.raidUIDispelGlowType = nil
	frame.raidUIUsingCustomGlow = nil
end

local function updateDispelGlow(frame, debuffType)
	if frame.raidUIDispelGlowType == debuffType then
		return
	end
	stopDispelGlow(frame)
	if not debuffType then
		return
	end

	local color = DebuffTypeColor[debuffType]
	if not color then
		return
	end
	frame.raidUIDispelGlowType = debuffType

	local glowLibrary = getCustomGlow()
	if glowLibrary and glowLibrary.PixelGlow_Start and glowLibrary.PixelGlow_Stop then
		local glowColor = frame.raidUIGlowColor
		if not glowColor then
			glowColor = {}
			frame.raidUIGlowColor = glowColor
		end
		glowColor[1], glowColor[2], glowColor[3], glowColor[4] = color.r, color.g, color.b, 1
		glowLibrary.PixelGlow_Start(frame, glowColor, 8, 0.25, 4, 2, 0, 0, true, "RaidUIAura")
		frame.raidUIUsingCustomGlow = true
	else
		local glow = createFallbackGlow(frame)
		for index = 1, #glow.pixels do
			glow.pixels[index]:SetVertexColor(color.r, color.g, color.b, 1)
		end
		glow:Show()
	end
end

function RaidUI:InitializeAuraTracker()
	self.dispellableDebuffs = {}
	self:RegisterEvent("PLAYER_ENTERING_WORLD", "RefreshDispelAbilities")
	self:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED", "RefreshDispelAbilities")
	self:RegisterEvent("SPELLS_CHANGED", "RefreshDispelAbilities")
	self:RefreshDispelAbilities()
end

function RaidUI:RefreshDispelAbilities()
	local abilities = self.dispellableDebuffs
	wipeTable(abilities)

	local _, class = UnitClass("player")
	local classRules = dispelRulesByClass[class]
	if not classRules then
		return
	end

	local specialization
	local specializationIndex = GetSpecialization and GetSpecialization()
	if specializationIndex and GetSpecializationInfo then
		specialization = GetSpecializationInfo(specializationIndex)
	end

	for index = 1, #classRules do
		local rule = classRules[index]
		if (not rule.specialization or rule.specialization == specialization)
			and IsSpellKnown and IsSpellKnown(rule.spellID)
		then
			for debuffType in pairs(rule.types) do
				abilities[debuffType] = true
			end
		end
	end

	if self.UpdateAllUnitFrames then
		self:UpdateAllUnitFrames()
	end
end

function RaidUI:CreateAuraIndicators(frame)
	frame.raidUIDebuffIcons = {}
	frame.raidUIBuffIcons = {}
	for index = 1, maxDebuffIcons do
		frame.raidUIDebuffIcons[index] = createAuraIcon(
			frame,
			14,
			"TOPRIGHT",
			"TOPRIGHT",
			-3 - (index - 1) * 16,
			-3
		)
	end

	local buffAnchors = {
		{ "TOPLEFT", "TOPLEFT", 3, -3 },
		{ "TOPRIGHT", "TOPRIGHT", -3, -3 },
		{ "BOTTOMLEFT", "BOTTOMLEFT", 3, 3 },
		{ "BOTTOMRIGHT", "BOTTOMRIGHT", -3, 3 },
	}
	for index = 1, maxBuffIcons do
		local anchor = buffAnchors[index]
		frame.raidUIBuffIcons[index] = createAuraIcon(
			frame,
			11,
			anchor[1],
			anchor[2],
			anchor[3],
			anchor[4]
		)
	end
end

function RaidUI:UpdateAuras(frame)
	if not frame.raidUIDebuffIcons then
		return
	end

	local unit = frame.unit or frame:GetAttribute("unit")
	if frame.raidUIPreview or not unit or not UnitExists(unit) then
		for index = 1, maxDebuffIcons do
			hideAuraIcon(frame.raidUIDebuffIcons[index])
		end
		for index = 1, maxBuffIcons do
			hideAuraIcon(frame.raidUIBuffIcons[index])
		end
		updateDispelGlow(frame, nil)
		return
	end

	local shownDebuffs = 0
	local dispelType
	for index = 1, 40 do
		local name, _, texture, count, debuffType, duration, expirationTime = UnitDebuff(unit, index)
		if not name then
			break
		end

		local color = debuffType and DebuffTypeColor[debuffType]
		if color and self.dispellableDebuffs[debuffType] and not dispelType then
			dispelType = debuffType
		end
		if shownDebuffs < maxDebuffIcons and texture then
			shownDebuffs = shownDebuffs + 1
			showAuraIcon(
				frame.raidUIDebuffIcons[shownDebuffs],
				texture,
				count,
				duration,
				expirationTime,
				color
			)
		end
	end
	for index = shownDebuffs + 1, maxDebuffIcons do
		hideAuraIcon(frame.raidUIDebuffIcons[index])
	end
	updateDispelGlow(frame, dispelType)

	local shownBuffs = 0
	for index = 1, 40 do
		local name, _, texture, count, _, duration, expirationTime, caster, _, _, spellID =
			UnitBuff(unit, index, "PLAYER")
		if not name then
			break
		end
		if caster == "player" and trackedBuffSpells[spellID] and shownBuffs < maxBuffIcons then
			shownBuffs = shownBuffs + 1
			showAuraIcon(
				frame.raidUIBuffIcons[shownBuffs],
				texture,
				count,
				duration,
				expirationTime
			)
		end
	end
	for index = shownBuffs + 1, maxBuffIcons do
		hideAuraIcon(frame.raidUIBuffIcons[index])
	end
end
