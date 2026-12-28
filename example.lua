loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local library = getgenv().library

local window = library:window({
	title = "spectral",
	accenttitle = "scripts", -- shown in the accent color
	build = "developer", -- in the top right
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
	right:toggle({ name = "option four" })
	right:slider({ name = "slider", min = 0, max = 100, default = 50, suffix = "%" })
	right:slider({
		name = "speed",
		min = 16,
		max = 200,
		default = 16,
		callback = function(value)
			print("speed is", value)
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

-- these fill the subtab with everything for saving and loading
configs:subtab("configs"):configmenu()
configs:subtab("theme"):thememenu()
local uisettings = configs:subtab("ui settings")

local shine = uisettings:section("shine", "left")
shine:toggle({
	name = "shine",
	default = library.shineenabled,
	callback = function(value)
		library:setshine(value)
	end,
})
shine:dropdown({
	name = "shows on",
	items = { "accent bar", "title", "groupboxes", "overlays", "notifications" },
	default = library.shineparts,
	multi = true, -- any number of items can be picked
	callback = function(parts)
		library:setshineparts(parts)
	end,
})

-- these stay on the screen when the ui is closed, drag them while it's open
local watermark = library:watermark({ title = "spectral", accenttitle = "scripts", build = "developer" })
local hotkeylist = library:hotkeylist()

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
end

addsettings("watermark", watermark)
addsettings("hotkey list", hotkeylist)

-- library:unload() removes everything
