loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library

local window = library:window({
	title = "spectral",
	accenttitle = "scripts", -- shown in the accent color
	size = Vector2.new(560, 480),
})

local combat = window:tab("combat")
local render = window:tab("render")
local environment = window:tab("environment")
local character = window:tab("character")
local utilities = window:tab("utilities")
local cosmetics = window:tab("cosmetics")

-- pinned to the bottom of the sidebar
local extensions = window:tab("extensions", "bottom")
local configs = window:tab("configs", "bottom")

for _, tab in { combat, render, environment, character } do
	local general = tab:subtab("general")
	tab:subtab("advanced")
	tab:subtab("other")

	local left = general:section("main", "left")
	local optionone = left:toggle({ name = "option one", default = true })
	local settings = optionone:settings() -- the cog next to the toggle
	settings:toggle({ name = "setting one", default = true })
	settings:toggle({ name = "setting two" })

	left:toggle({ name = "option two" })
	left:toggle({
		name = "option three",
		callback = function(value)
			print("option three is", value)
		end,
	})

	local right = general:section("extra", "right")
	right:toggle({ name = "option four" })
end

local interface = configs:section("interface", "left")
interface:toggle({
	name = "shine",
	default = library.shineenabled,
	callback = function(value)
		library:setshine(value)
	end,
})

-- library:unload() removes everything
