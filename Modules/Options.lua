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
				unlockFrames = {
					type = "toggle",
					name = "Unlock frames",
					desc = "Show a draggable anchor for the party and raid frames.",
					order = 2,
				},
				testMode = {
					type = "toggle",
					name = "Test mode (25 players)",
					desc = "Preview a 25-player grid while you are not grouped.",
					order = 3,
				},
				maxColumns = {
					type = "range",
					name = "Max Columns",
					min = 1,
					max = 8,
					step = 1,
					order = 4,
				},
				unitsPerColumn = {
					type = "range",
					name = "Units Per Column",
					min = 1,
					max = 40,
					step = 1,
					order = 5,
				},
				horizontalSpacing = {
					type = "range",
					name = "Horizontal spacing",
					min = 0,
					max = 40,
					step = 1,
					order = 6,
				},
				verticalSpacing = {
					type = "range",
					name = "Vertical spacing",
					min = 0,
					max = 40,
					step = 1,
					order = 7,
				},
				growthDirection = {
					type = "select",
					name = "Growth direction",
					values = {
						DOWN_RIGHT = "Down then right",
						RIGHT_DOWN = "Right then down",
					},
					order = 8,
				},
				showPowerBar = {
					type = "toggle",
					name = "Show Power Bar",
					order = 9,
				},
				width = {
					type = "range",
					name = "Frame width",
					min = 70,
					max = 240,
					step = 1,
					order = 10,
				},
				height = {
					type = "range",
					name = "Frame height",
					min = 24,
					max = 80,
					step = 1,
					order = 11,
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
					order = 12,
				},
				healthColorMode = {
					type = "select",
					name = "Health bar color",
					values = {
						class = "Class color",
						["class-red"] = "Red - Orange - Class color",
						["green-red"] = "Red - Orange - Green",
					},
					order = 13,
				},
				texture = {
					type = "select",
					name = "Statusbar texture",
					dialogControl = "LSM30_Statusbar",
					values = function()
						return LibStub("LibSharedMedia-3.0"):HashTable("statusbar")
					end,
					order = 14,
				},
				font = {
					type = "select",
					name = "Font",
					dialogControl = "LSM30_Font",
					values = function()
						return LibStub("LibSharedMedia-3.0"):HashTable("font")
					end,
					order = 15,
				},
				fontSize = {
					type = "range",
					name = "Font size",
					min = 7,
					max = 18,
					step = 1,
					order = 16,
				},
				rangeSpell = {
					type = "input",
					name = "40-yard range spell",
					desc = "Enter a learned spell with a 40-yard range for range fading.",
					order = 17,
				},
				minimap = {
					type = "group",
					name = "Minimap icon",
					inline = true,
					order = 18,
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
