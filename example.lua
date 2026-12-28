loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library

local window = library:window({
	title = "spectral",
	accenttitle = "scripts", -- shown in the accent color
	size = Vector2.new(500, 600),
})

local combat = window:tab("combat")
local players = window:tab("players")
local world = window:tab("world")
local misc = window:tab("misc")
local scripts = window:tab("scripts")
local configs = window:tab("configs")

for _, tab in { combat, players, world } do
	local general = tab:subtab("general")
	tab:subtab("advanced")
	tab:subtab("other")

	local left = general:section("main", "left")
	left:toggle({ name = "option one", default = true })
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

-- library:unload() removes everything
