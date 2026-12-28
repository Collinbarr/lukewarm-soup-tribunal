loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library

local window = library:window({
	title = "test window",
	size = Vector2.new(450, 580),
})

-- library:unload() removes everything
