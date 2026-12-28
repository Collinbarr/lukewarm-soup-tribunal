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
local scripts = window:tab("scripts")
local configs = window:tab("configs")

for _, tab in { combat, players, world } do
	tab:subtab("general")
	tab:subtab("advanced")
	tab:subtab("other")
end

-- put elements inside a tab's page, like misc.page
-- if a tab has subtabs, use the page of the subtab instead
-- the first tab is selected by default, use players:select() to switch
-- library:unload() removes everything
