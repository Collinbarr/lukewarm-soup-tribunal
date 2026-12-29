loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library
local players = cloneref(game:GetService("Players"))

local window = library:window({
	title = "spectral",
	accenttitle = "scripts", -- shown in the accent color
	build = "developer", -- in the top right, "developer", "free" or "premium"
	size = Vector2.new(560, 480),
	minsize = Vector2.new(360, 260), -- drag the bottom right corner to resize it
	maxsize = Vector2.new(1000, 800),
})

local combat = window:tab("combat")
local render = window:tab("render")
local environment = window:tab("environment")
local character = window:tab("character")
local utilities = window:tab("utilities")
local cosmetics = window:tab("cosmetics")

-- every window already has an extensions and a configs tab at the bottom, asking for one returns it
local configs = window:tab("configs")

-- your avatar in a panel next to the window, your script draws on it
render:subtab("general"):preview({ title = "render" })

for _, tab in { combat, environment, character } do
	local general = tab:subtab("general")
	tab:subtab("advanced")
	tab:subtab("other")

	local left = general:section("main", "left")
	local optionone = left:toggle({ name = "option one", default = true })
	local settings = optionone:settings() -- the dots next to the toggle
	settings:toggle({ name = "setting one", default = true })
	settings:toggle({ name = "setting two" })
	settings:slider({ name = "amount", min = 0, max = 1, step = 0.05, default = 0.5 })

	local optiontwo = left:toggle({ name = "option two" })
	optiontwo:hotkey({ default = tab == combat and Enum.KeyCode.T or nil }) -- a key that turns the toggle on and off
	local optionthree = left:toggle({
		name = "option three",
		default = tab == combat,
		callback = function(value)
			print("option three is", value)
		end,
	})

	-- options under a toggle that fold away while it's off, children can have their own children
	local children = optionthree:children()
	local childone = children:toggle({ name = "child one", default = true })
	childone:children():toggle({ name = "grandchild one", default = true })
	childone:children():toggle({ name = "grandchild two" })
	children:slider({ name = "child slider", min = 0, max = 100, default = 25, suffix = "%" })
	children:colorpicker({ name = "child color", default = Color3.fromRGB(157, 157, 255) })

	local right = general:section("extra", "right")
	-- the tooltip shows when the mouse rests on it, risky gives it a warning color
	right:toggle({ name = "option four", tooltip = "a short text about what this option does", risky = true })
	right:slider({ name = "slider", min = 0, max = 100, default = 50, suffix = "%" })
	right:slider({
		name = "speed",
		tooltip = "how fast you walk, 16 is normal",
		min = 16,
		max = 200,
		default = 16,
		callback = function(value)
			print("speed is", value)
		end,
	})
	right:rangeslider({
		name = "range",
		min = 0,
		max = 500,
		default = { 50, 300 },
		callback = function(low, high)
			print("range is", low, "to", high)
		end,
	})
	right:colorpicker({
		name = "color",
		default = Color3.fromRGB(142, 148, 235),
		alpha = 0.8, -- 0 is invisible, 1 is solid
		callback = function(color, alpha)
			print("color is", color, "alpha is", alpha)
		end,
	})

	local fields = general:section("fields", "right")
	fields:dropdown({
		name = "dropdown",
		items = { "head", "torso", "left arm", "right arm", "left leg", "right leg", "random" },
		default = "head",
		callback = function(value)
			print("dropdown is", value)
		end,
	})
	fields:list({
		name = "multi pick",
		items = { "head", "torso", "arms", "legs" },
		default = { "head", "torso" },
		multi = true, -- any number of items can be picked, dropdowns have it too
		callback = function(values)
			print("picked", table.concat(values, ", "))
		end,
	})
	fields:textfield({
		name = "text field",
		placeholder = "type here",
		callback = function(text)
			print("text is", text)
		end,
	})
	fields:list({
		name = "list",
		items = { "apple", "banana", "cherry", "grape", "lemon", "mango", "orange" },
		rows = 4, -- how many show before it scrolls
		callback = function(value)
			print("list is", value)
		end,
	})

	local keys = general:section("hotkeys", "left")
	keys:hotkey({
		name = "hotkey", -- press it to pick a key, right click it to pick hold, toggle or always
		default = tab == combat and Enum.KeyCode.E or nil,
		mode = "toggle",
		callback = function(isactive)
			print("hotkey is", isactive)
		end,
	})

	local function press(name)
		return function()
			print("pressed", name)
		end
	end

	-- up to 3 buttons can share a row
	local buttons = general:section("buttons", "left")
	buttons:button({ name = "button", callback = press("button") })
	buttons:button({ name = "save", callback = press("save") }, { name = "load", callback = press("load") })
	buttons:button(
		{ name = "one", callback = press("one") },
		{ name = "two", callback = press("two") },
		{ name = "three", callback = press("three") }
	)
end

-- graphs and images
local graphs = utilities:section("graphs", "left")
local fpsgraph = graphs:graph({ name = "fps", min = 0, points = 60 }) -- fits itself to the values without a min or max

-- drag the points, press an empty spot to add one and right click one to remove it
local wavegraph
local function drawwave(curve)
	local wave = {}
	for step = 1, 100 do
		local x = step / 100
		wave[step] = math.sin(x * math.pi * 12) * curve:get(x) -- how high the curve is at x
	end
	wavegraph:set(wave)
end
local curve = graphs:curve({
	name = "curve",
	points = { { 0, 0.1 }, { 0.3, 0.9 }, { 0.65, 0.35 }, { 1, 0.7 } },
	callback = drawwave, -- runs while a point is dragged
})

-- the curve decides how tall this wave is
wavegraph = graphs:graph({ name = "wave", points = 100, min = -1, max = 1, decimals = 1 })
drawwave(curve)

local isrunning = true
library:onunload(function()
	isrunning = false
end)
task.spawn(function()
	while isrunning do
		local frames, start = 0, os.clock()
		repeat
			task.wait()
			frames = frames + 1
		until os.clock() - start >= 0.25
		if isrunning then
			fpsgraph:add(frames / (os.clock() - start)) -- moves the graph to the left
		end
	end
end)

local images = utilities:section("images", "right")
local avatar = "rbxthumb://type=AvatarHeadShot&id=" .. players.LocalPlayer.UserId .. "&w=150&h=150"
local picture = images:image({ name = "image", image = avatar, height = 120 })
images:textfield({
	name = "source",
	placeholder = "asset id, link or file",
	callback = function(source)
		picture:set(source)
	end,
})
images:button({
	name = "avatar",
	callback = function()
		picture:set(avatar)
	end,
}, {
	name = "link",
	callback = function()
		-- links have to go straight to a png or jpg
		picture:set("https://raw.githubusercontent.com/github/explore/main/topics/lua/lua.png")
	end,
})

-- shaders, small pictures that a function draws pixel by pixel
local shaders = cosmetics:section("shaders", "left")
local preview = shaders:shader({ name = "preview", shader = "aurora", height = 100 })
shaders:dropdown({
	name = "shader",
	items = library.shadernames,
	default = "aurora",
	callback = function(name)
		preview:set(name)
	end,
})

-- your own gets a position and the time, and returns a red, green and blue or how much accent color shows
cosmetics:section("your own", "right"):shader({
	name = "rainbow",
	height = 100,
	strength = 0.8,
	shader = function(x, y, time)
		local wave = x * 3 + math.sin(y * 5 + time) * 0.6 + time * 0.8
		return 0.5 + math.sin(wave) * 0.5, 0.5 + math.sin(wave + 2.1) * 0.5, 0.5 + math.sin(wave + 4.2) * 0.5
	end,
})

-- the shine, background and mobile button options are already in here, a section with the same name replaces one
local uisettings = configs:subtab("ui settings")

-- these stay on the screen when the ui is closed, drag them while it's open
local watermark = library:watermark({ title = "spectral", accenttitle = "scripts" })
local hotkeylist = library:hotkeylist()
-- the real map from above, up is always north and only your arrow turns
local radar = library:radar({ size = 200, range = 150 })

-- messages in the bottom right corner, new ones push the others up
local notifycount = 0
uisettings:section("notifications", "left"):button({
	name = "show one",
	callback = function()
		notifycount = notifycount + 1
		library:notify({
			title = "notification " .. notifycount,
			text = "this one goes away by itself, or when you click it",
			duration = 5,
		})
	end,
})

local function addsettings(name, overlay)
	local section = uisettings:section(name, "right")
	section:toggle({
		name = "enabled",
		default = true,
		callback = function(value)
			overlay:setvisible(value)
		end,
	})
	section:dropdown({
		name = "shows",
		items = overlay.allparts,
		default = overlay.parts,
		multi = true,
		callback = function(parts)
			overlay:setparts(parts)
		end,
	})
	section:slider({
		name = "opacity",
		min = 10,
		max = 100,
		default = 100,
		suffix = "%",
		callback = function(value)
			overlay:setopacity(value)
		end,
	})
	return section
end

addsettings("watermark", watermark)
addsettings("hotkey list", hotkeylist)

local radarsection = addsettings("radar", radar)
radarsection:slider({
	name = "size",
	min = 100,
	max = 500,
	step = 10,
	default = 200,
	suffix = "px",
	callback = function(value)
		radar:setsize(value)
	end,
})
radarsection:slider({
	name = "range",
	tooltip = "how far it shows from you to its side",
	min = 25,
	max = 600,
	step = 25,
	default = 150,
	suffix = " studs",
	callback = function(value)
		radar:setrange(value)
	end,
})

-- library:unload() removes everything
