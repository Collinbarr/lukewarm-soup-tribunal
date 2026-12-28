loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library

local window = library:window({
	title = "spectral",
	size = Vector2.new(500, 600),
})

local combat = window:tab("combat")
local players = window:tab("players")
local world = window:tab("world")
local misc = window:tab("misc")
local extra = window:tab("extra")
local scripts = window:tab("scripts")
local configs = window:tab("configs")

-- put elements inside a tab's page, like combat.page
-- the first tab is selected by default, use players:select() to switch
-- library:unload() removes everything
