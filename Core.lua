local addonName = "RaidUI"
local RaidUI = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceEvent-3.0", "AceConsole-3.0")
_G[addonName] = RaidUI

local defaults = {
	profile = {
		enabled = true,
		width = 120,
		height = 38,
		spacing = 4,
		growth = "DOWN",
		texture = "Blizzard",
		font = "Friz Quadrata TT",
		fontSize = 10,
		healthFormat = "percent",
		healthColorMode = "class",
		showPowerBar = true,
		rangeSpell = "Rejuvenation",
		minimap = {
			hide = false,
		},
	},
}

function RaidUI:OnInitialize()
	self.db = LibStub("AceDB-3.0"):New("RaidUIDB", defaults, true)
	LibStub("LibDualSpec-1.0"):EnhanceDatabase(self.db, addonName)
	self:CreateOptions()

	local broker = LibStub("LibDataBroker-1.1"):NewDataObject(addonName, {
		type = "launcher",
		text = addonName,
		icon = "Interface\\Icons\\Spell_Holy_PowerWordShield",
		OnClick = function()
			LibStub("AceConfigDialog-3.0"):Open(addonName)
		end,
		OnTooltipShow = function(tooltip)
			tooltip:AddLine(addonName)
			tooltip:AddLine("Click to open options.", 1, 1, 1)
		end,
	})
	LibStub("LibDBIcon-1.0"):Register(addonName, broker, self.db.profile.minimap)
	self.minimapButton = broker

	self:RegisterChatCommand("rui", "ChatCommand")
	self.db.RegisterCallback(self, "OnProfileChanged", "Refresh")
	self.db.RegisterCallback(self, "OnProfileCopied", "Refresh")
	self.db.RegisterCallback(self, "OnProfileReset", "Refresh")
	self:RegisterEvent("PLAYER_REGEN_ENABLED", "OnCombatEnded")
end

function RaidUI:OnEnable()
	self:CreateUnitFrames()
	self:Refresh()
end

function RaidUI:ChatCommand()
	LibStub("AceConfigDialog-3.0"):Open(addonName)
end

function RaidUI:Refresh()
	if not self.db then
		return
	end

	if self.partyHeader then
		self:UpdateHeaders()
	end
	if self.UpdateAllUnitFrames then
		self:UpdateAllUnitFrames()
	end
	if self.minimapButton then
		LibStub("LibDBIcon-1.0"):Refresh(addonName, self.db.profile.minimap)
	end
end

function RaidUI:OnCombatEnded()
	if self.pendingHeaderCreation then
		self.pendingHeaderCreation = nil
		self:CreateUnitFrames()
	end
	if self.pendingHeaderUpdate then
		self.pendingHeaderUpdate = nil
		self:UpdateHeaders()
	end
	if self.partyHeader then
		self:UpdateAllUnitFrames()
	end
end
