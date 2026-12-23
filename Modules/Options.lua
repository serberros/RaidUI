local addonName = "RaidUI"
local RaidUI = _G[addonName]

local function getOption(info)
	return RaidUI.db.profile[info[#info]]
end

local function setOption(info, value)
	RaidUI.db.profile[info[#info]] = value
	RaidUI:Refresh()
end

local options = {
	type = "group",
	name = addonName,
	childGroups = "tab",
	args = {
		settings = {
			type = "group",
			name = "Settings",
			order = 1,
			get = getOption,
			set = setOption,
			args = {
				enabled = {
					type = "toggle",
					name = "Enable unit frames",
					order = 1,
					set = function(_, value)
						RaidUI.db.profile.enabled = value
						RaidUI:UpdateHeaders()
					end,
				},
				showPowerBar = {
					type = "toggle",
					name = "Show Power Bar",
					order = 2,
				},
				width = {
					type = "range",
					name = "Frame width",
					min = 70,
					max = 240,
					step = 1,
					order = 3,
				},
				height = {
					type = "range",
					name = "Frame height",
					min = 24,
					max = 80,
					step = 1,
					order = 4,
				},
				spacing = {
					type = "range",
					name = "Frame spacing",
					min = 0,
					max = 20,
					step = 1,
					order = 5,
				},
				growth = {
					type = "select",
					name = "Vertical growth",
					values = { DOWN = "Down", UP = "Up" },
					order = 6,
				},
				healthFormat = {
					type = "select",
					name = "Health text",
					values = {
						percent = "Percent",
						missing = "Missing",
						current = "Current",
						hidden = "Hidden",
					},
					order = 7,
				},
				healthColorMode = {
					type = "select",
					name = "Health bar color",
					values = {
						class = "Class color",
						["class-red"] = "Red - Orange - Class color",
						["green-red"] = "Red - Orange - Green",
					},
					order = 8,
				},
				texture = {
					type = "select",
					name = "Statusbar texture",
					dialogControl = "LSM30_Statusbar",
					values = function()
						return LibStub("LibSharedMedia-3.0"):HashTable("statusbar")
					end,
					order = 9,
				},
				font = {
					type = "select",
					name = "Font",
					dialogControl = "LSM30_Font",
					values = function()
						return LibStub("LibSharedMedia-3.0"):HashTable("font")
					end,
					order = 10,
				},
				fontSize = {
					type = "range",
					name = "Font size",
					min = 7,
					max = 18,
					step = 1,
					order = 11,
				},
				rangeSpell = {
					type = "input",
					name = "40-yard range spell",
					desc = "Enter a learned spell with a 40-yard range for range fading.",
					order = 12,
				},
				minimap = {
					type = "group",
					name = "Minimap icon",
					inline = true,
					order = 13,
					args = {
						hide = {
							type = "toggle",
							name = "Hide minimap icon",
							get = function()
								return RaidUI.db.profile.minimap.hide
							end,
							set = function(_, value)
								RaidUI.db.profile.minimap.hide = value
								local icon = LibStub("LibDBIcon-1.0")
								if value then
									icon:Hide(addonName)
								else
									icon:Show(addonName)
								end
							end,
						},
					},
				},
			},
		},
	},
}

function RaidUI:CreateOptions()
	if self.optionsRegistered then
		return
	end
	self.optionsRegistered = true

	local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)
	LibStub("LibDualSpec-1.0"):EnhanceOptions(profiles, self.db)
	profiles.order = 2
	options.args.profiles = profiles

	LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName, options)
	local dialog = LibStub("AceConfigDialog-3.0")
	dialog:AddToBlizOptions(addonName, addonName)
end
