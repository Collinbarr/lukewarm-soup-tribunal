loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library

local window = library:window({
	title = "test window",
	size = Vector2.new(500, 600),
})

local combat = window:tab("combat")
local visuals = window:tab("visuals")
local miscellaneous = window:tab("miscellaneous")
local settings = window:tab("settings")

visuals:select()

-- put elements inside a tab's page, like combat.page
-- library:unload() removes everything
