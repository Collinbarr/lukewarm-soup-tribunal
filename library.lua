-- lukewarm soup tribunal
-- running this file sets getgenv().library

local env = getgenv()

if env.library and env.library.unload then
	env.library:unload()
end

local cloneref = cloneref or function(instance)
	return instance
end

local coregui = cloneref(game:GetService("CoreGui"))
local guiservice = cloneref(game:GetService("GuiService"))
local httpservice = cloneref(game:GetService("HttpService"))
local runservice = cloneref(game:GetService("RunService"))
local tweenservice = cloneref(game:GetService("TweenService"))
local userinputservice = cloneref(game:GetService("UserInputService"))
local workspace = cloneref(game:GetService("Workspace"))

local library = {
	connections = {},
	guis = {},
	windows = {},
	shines = {},
	open = true,
	shineenabled = false,
	shineparts = { "accent bar", "title", "groupboxes", "overlays", "notifications" }, -- what has a shine, change it with setshineparts
	togglekey = Enum.KeyCode.RightControl,
	builds = { "developer", "free", "premium" }, -- what the build in the top right can be
	build = "developer", -- change it with setbuild
	uid = "0", -- who runs the script, change it with setuid
	infolabels = {}, -- functions that show the new uid and build when they change
	overlays = {},
	notifications = {}, -- the ones on the screen, oldest first
	ismenuopen = guiservice.MenuIsOpen, -- roblox's escape menu, everything hides while it's open
	unloadcallbacks = {},
	ismobile = userinputservice.TouchEnabled and not userinputservice.KeyboardEnabled,
	locked = false, -- nothing can be moved or resized while it's locked, change it with setlocked
	grips = {}, -- the corners that resize things
	scrolls = {}, -- the pages that can scroll
	defaults = {}, -- what each option was at the start, as text
	options = {}, -- every option that's saved in configs, by where it is in the ui
	entries = {}, -- every option and button, for the search and tooltips
	riskylabels = {}, -- the names of options with risky = true, they have a color of their own
	notificationspots = { "bottom right", "bottom left", "top right", "top left" },
	notificationspot = "bottom right", -- change it with setnotificationspot
	notificationtime = 5, -- how many seconds they stay
	notificationstyles = { "bar", "side", "line", "compact", "timer", "log" },
	notificationstyle = "bar", -- change it with setnotificationstyle
	shownotifications = true,
	scriptnotifications = true, -- shows which extensions were loaded and unloaded
	theme = {
		-- the colors of the default preset are added below
		shine = Color3.fromRGB(255, 255, 255),
		checkerlight = Color3.fromRGB(112, 113, 117),
		checkerdark = Color3.fromRGB(66, 67, 70),
		risky = Color3.fromRGB(240, 150, 60),
	},
	-- the colors a theme can change, in the order the theme tab shows them, the rest are mixed from these
	themecolors = {
		{ key = "accent", name = "accent" },
		{ key = "surface", name = "window" },
		{ key = "section", name = "groupboxes" },
		{ key = "well", name = "background" },
		{ key = "control", name = "controls" },
		{ key = "border", name = "borders" },
		{ key = "outline", name = "outlines" },
		{ key = "text", name = "text" },
		{ key = "textdim", name = "dim text" },
		{ key = "pattern", name = "pattern" },
	},
	-- the themes that are always there, they can't be changed or deleted
	presetnames = {
		"default",
		"light",
		"chudvision",
		"nixware",
		"fatality",
		"neverlose",
		"onetap",
		"aimware",
		"primordial",
		"havoc",
		"evolve",
		"pandora",
		"interwebz",
		"legendware",
		"rifk7",
		"iniuria",
		"spirthack",
		"airflow",
		"interium",
		"monolith",
		"plaguecheat",
		"rawetrip",
		"memesense",
		"midnight",
		"weave",
		"osiris",
		"sensum",
	},
	presets = {
		default = {
			accent = "9d9dff",
			surface = "242424",
			section = "2d2d2d",
			well = "1f1f1f",
			control = "363636",
			border = "333333",
			outline = "141415",
			text = "ffffff",
			textdim = "989898",
			pattern = "9d9dff", -- drawn very faintly over the sunken areas
		},
		light = {
			accent = "7676ec",
			surface = "e9e9ee",
			section = "f3f3f6",
			well = "dcdce3",
			control = "ffffff",
			border = "cfcfd8",
			outline = "a6a6b4",
			text = "1b1b22",
			textdim = "5c5c69",
			pattern = "3c3cb0",
		},
		chudvision = {
			accent = "f26a1b",
			surface = "323232",
			section = "323232",
			well = "2e2e2e",
			control = "2a2a2a",
			border = "595959",
			outline = "1e1e1e",
			text = "f2f2f2",
			textdim = "c6c6c6",
			pattern = "2e2e2e", -- the same as the background, so there's no pattern
		},
		-- the ones below have the colors of real menus, taken from screenshots of them
		nixware = {
			accent = "578ef9",
			surface = "1f1e1e",
			section = "1f1e1e",
			well = "171717",
			control = "323131",
			border = "2e2e2e",
			outline = "171717",
			text = "ffffff",
			textdim = "a29f9f",
			pattern = "171717",
		},
		fatality = {
			accent = "ff0046",
			surface = "1b1444",
			section = "19123f",
			well = "0e0b2d",
			control = "140c3e",
			border = "39325d",
			outline = "07031a",
			text = "f5f5ff",
			textdim = "8481a6",
			pattern = "0e0b2d",
			bar = { "402ad8", "cf0257" }, -- the line on top fades between these
		},
		neverlose = {
			accent = "03a8f5",
			surface = "182330",
			section = "000b16",
			well = "08080d",
			control = "172430",
			border = "011b2b",
			outline = "03050d",
			text = "f2f2f2",
			textdim = "99b0bd",
			pattern = "08080d",
		},
		onetap = {
			accent = "d99d56",
			surface = "2c3037",
			section = "2c3037",
			well = "1f2125",
			control = "1f2125",
			border = "383c43",
			outline = "1f2125",
			text = "d6d9e0",
			textdim = "9a9da4",
			pattern = "1f2125",
		},
		aimware = {
			accent = "dc2814",
			surface = "1e1e1e",
			section = "151515",
			well = "232322",
			control = "2b2b2b",
			border = "2c2b2a",
			outline = "111110",
			text = "ffffff",
			textdim = "a0a0a0",
			pattern = "232322",
		},
		primordial = {
			accent = "c19aa4",
			surface = "292929",
			section = "222222",
			well = "1d1d1d",
			control = "2e2e2e",
			border = "383838",
			outline = "171717",
			text = "d2d2d2",
			textdim = "909090",
			pattern = "1d1d1d",
		},
		havoc = {
			accent = "c6a4f7",
			surface = "191919",
			section = "191919",
			well = "141414",
			control = "232323",
			border = "2b2b2b",
			outline = "0a0a0a",
			text = "c8c8c8",
			textdim = "8c8c8c",
			pattern = "141414",
		},
		evolve = {
			accent = "5a46ff",
			surface = "111111",
			section = "131313",
			well = "0b0b0b",
			control = "1e1e1e",
			border = "292929",
			outline = "050505",
			text = "ececec",
			textdim = "858585",
			pattern = "0b0b0b",
		},
		pandora = {
			accent = "8479d8",
			surface = "303644",
			section = "2f3542",
			well = "2a2d39",
			control = "353b49",
			border = "3f4657",
			outline = "1c1f28",
			text = "eceef5",
			textdim = "a0a6b8",
			pattern = "2a2d39",
			bar = { "8479d8", "7697e6" },
		},
		interwebz = {
			accent = "e0607a",
			surface = "2a1d37",
			section = "2a1d39",
			well = "1c1025",
			control = "382849",
			border = "44325a",
			outline = "120a19",
			text = "f2ecf7",
			textdim = "a294b0",
			pattern = "1c1025",
		},
		legendware = {
			accent = "6f76e0",
			surface = "1d1e45",
			section = "212149",
			well = "1a1a3c",
			control = "2a2b5a",
			border = "34366c",
			outline = "101129",
			text = "f0f0fa",
			textdim = "9a9cc4",
			pattern = "1a1a3c",
		},
		rifk7 = {
			accent = "46c846",
			surface = "212121",
			section = "1e1e1e",
			well = "161616",
			control = "292929",
			border = "393939",
			outline = "0c0c0c",
			text = "e4e4e4",
			textdim = "969696",
			pattern = "161616",
			bar = { "c832c8", "46c846" },
		},
		iniuria = {
			accent = "c8287e",
			surface = "212121",
			section = "1c1c1c",
			well = "151515",
			control = "2d2d2d",
			border = "353535",
			outline = "0e0e0e",
			text = "f2f2f2",
			textdim = "9a9a9a",
			pattern = "151515",
		},
		spirthack = {
			accent = "a478fb",
			surface = "18152a",
			section = "19162d",
			well = "110e1f",
			control = "241f3d",
			border = "2c2649",
			outline = "0a0815",
			text = "f1eefb",
			textdim = "9088ad",
			pattern = "110e1f",
		},
		airflow = {
			accent = "b3a5c9",
			surface = "171518",
			section = "1a181b",
			well = "0d0b0e",
			control = "252228",
			border = "2c2930",
			outline = "070508",
			text = "f0edf3",
			textdim = "8f8a96",
			pattern = "0d0b0e",
		},
		interium = {
			accent = "bcbcbc",
			surface = "0d0d0d",
			section = "111111",
			well = "080808",
			control = "1f1f1f",
			border = "2e2e2e",
			outline = "000000",
			text = "ffffff",
			textdim = "8f8f8f",
			pattern = "080808",
		},
		monolith = {
			accent = "b545e0",
			surface = "151515",
			section = "191919",
			well = "101010",
			control = "242424",
			border = "2d2d2d",
			outline = "080808",
			text = "f0f0f0",
			textdim = "919191",
			pattern = "101010",
		},
		plaguecheat = {
			accent = "5cc4f2",
			surface = "13181f",
			section = "161c24",
			well = "0e1218",
			control = "202935",
			border = "293543",
			outline = "07090d",
			text = "edf4f9",
			textdim = "8b9aa8",
			pattern = "0e1218",
		},
		rawetrip = {
			accent = "4a8df0",
			surface = "1d2637",
			section = "1d2539",
			well = "0f1620",
			control = "29334a",
			border = "313d57",
			outline = "0a0f17",
			text = "eef2fa",
			textdim = "929db3",
			pattern = "0f1620",
		},
		memesense = {
			accent = "ee3a4c",
			surface = "131416",
			section = "16171a",
			well = "0e0f11",
			control = "222429",
			border = "2a2c32",
			outline = "070809",
			text = "f2f2f4",
			textdim = "8d9098",
			pattern = "0e0f11",
		},
		midnight = {
			accent = "3f9bef",
			surface = "0a0d15",
			section = "0d1220",
			well = "05070c",
			control = "16203a",
			border = "1b2640",
			outline = "020308",
			text = "e9eef8",
			textdim = "7f8ba3",
			pattern = "05070c",
		},
		weave = {
			accent = "f2782e",
			surface = "131310",
			section = "171713",
			well = "0d0d0a",
			control = "24241f",
			border = "2e2d27",
			outline = "060604",
			text = "f4f1ec",
			textdim = "96928a",
			pattern = "0d0d0a",
		},
		osiris = {
			accent = "4296fa",
			surface = "111112",
			section = "151516",
			well = "0c0c0d",
			control = "253a5e",
			border = "3b3b46",
			outline = "040405",
			text = "ffffff",
			textdim = "929292",
			pattern = "0c0c0d",
		},
		sensum = {
			accent = "d81f2b",
			surface = "f0f0f0",
			section = "f8f8f8",
			well = "e6e6e6",
			control = "ffffff",
			border = "cfcfcf",
			outline = "a8a8a8",
			text = "1a1a1a",
			textdim = "5e5e5e",
			pattern = "e6e6e6",
		},
	},
	extensions = {}, -- the loaded ones by name, see runextension
	scopes = {}, -- which extension each instance belongs to, so they can have their own colors and be removed
	patterns = {}, -- the pictures behind the tabs and pages, they only show after setpattern(true)
	patternenabled = false,
	panels = {}, -- windows beside the main one, like the script editor
	bars = {}, -- the gradients on the lines on top of windows, see setbar
	-- what each game's folder is called, by place id or by game id for games with many places
	games = {
		[123974602339071] = "just a baseplate",
		[72920620366355] = "operation one",
		[7633926880] = "bloxstrike",
		[358276974] = "apocalypse rising 2",
		[10790096197] = "mainframe",
	},
}

local mainfolder = "SpectralScripts"
local assetfolder = mainfolder .. "/assets"
local themefolder = mainfolder .. "/themes"
local gamesfolder = mainfolder .. "/games"
library.imagefolder = mainfolder .. "/images" -- pictures for backgrounds, put your own in here
local repourl = "https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/assets/"

local textsize = 14
local accentheight = 2
local headerheight = 24
local edge = 8 -- space between the window border and the panel
local sidebarwidth = 132
local wellpadding = 4 -- space between a sunken area's edge and the tabs in it
local tabheight = 32
local tabgap = 2
local subtabareaheight = 36
local contentpadding = 8
local rowheight = 18
local boxsize = 11
local swatchwidth = boxsize + 3 -- color swatches are a little wider than toggles
local barheight = 16
local valuetextsize = 12
local buttonheight = 20
local buttongap = 4 -- space between buttons, and between rows of them
local maxbuttons = 3 -- how many fit in one row
local fieldheight = 20 -- dropdowns and text fields
local fieldgap = 4 -- space under a field
local letterdrop = 6 -- how far typed letters rise and deleted ones fall
local caretheight = 12
local scrollspeed = 30 -- how many pixels long text scrolls each second
local scrollwait = 1.5 -- how long it rests at the start and end
local scrollfade = 0.25
local fieldpadding = 5 -- space beside the text in a field or list
local rowslide = 10 -- how far list rows move while they fade in or out
local listrows = 4 -- how many items a list shows before it scrolls
local glidespeed = 16 -- how fast its rows follow the scrolling
local dropdownrows = 6
local patternsize = 512 -- the same size as the image
local patterntransparency = 0.91
local shadowsize = 24 -- how far the window's shadow reaches
local dotsize = 3 -- the dots that open a toggle's settings
local popupwidth = 150
local menuwidth = 96 -- right click menus
local keyheight = 16 -- the box that shows a hotkey
local popuppadding = 5
local popupgap = 4
local pickerpadding = 6 -- space around and between the parts of a color picker
local pickerbarsize = 14 -- how thick the hue and alpha bars are
local sectionpadding = 8
local childindent = 16 -- how far a toggle's children are moved to the right
local guidex = 5 -- the line that joins children starts under the middle of the toggle's box
local guidelength = 7 -- the lines that go from it to each child
local guidetransparency = 0.55
local sectiontop = 10 -- space above the first row, leaves room for the section title
local shinewidth = 180
local shineglow = 12 -- how far the glow reaches above and below the accent bar
local sectionshinewidth = 100
local sectionshineglow = 6
local shinetween = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1)
local pagetween = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local slidetween = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local snaptween = TweenInfo.new(0) -- replaces a running tween and finishes right away
local slidedistance = 8 -- how far pages move while they fade in
local filltween = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local slidertween = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local hovertween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local lettertween = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local blinktween = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0.35)

local folders = { mainfolder, assetfolder, themefolder, gamesfolder, library.imagefolder }

local gamename = library.games[game.PlaceId] or library.games[game.GameId]
local configfolder -- stays nil in games that don't have a folder
if gamename then
	local gamefolder = gamesfolder .. "/" .. gamename
	configfolder = gamefolder .. "/configs"
	for _, folder in { gamefolder, configfolder, gamefolder .. "/extensions" } do
		folders[#folders + 1] = folder
	end
end

for _, folder in folders do
	if not isfolder(folder) then
		makefolder(folder)
	end
end

-- downloads a file the first time it's needed and returns its path on disk
-- signature is what every file of that type starts with, so error pages don't get saved
local function getasset(url, name, signature)
	local path = assetfolder .. "/" .. name

	if not isfile(path) then
		local data = game:HttpGet(url .. name)
		if data:sub(1, #signature) ~= signature then
			error("could not download " .. name)
		end
		writefile(path, data)
	end

	return path
end

do
	local fonturl =
		"https://raw.githubusercontent.com/AllskyTeam/allsky/c8b8ab092956905802d29df683b117d0340a10ec/config_repo/overlay/system_fonts/"

	local function loadverdana()
		local function getface(name, weight, file)
			return {
				name = name,
				weight = weight,
				style = "normal",
				assetId = getcustomasset(getasset(fonturl, file, "\0\1\0\0")),
			}
		end

		-- roblox loads custom fonts through a json file that points at the ttf files
		-- it's rewritten every run because getcustomasset ids can change between sessions
		local path = assetfolder .. "/verdana.json"
		local faces = { getface("Regular", 400, "Verdana.ttf"), getface("Bold", 700, "Verdana_Bold.ttf") }
		writefile(path, httpservice:JSONEncode({ name = "verdana", faces = faces }))
		return getcustomasset(path)
	end

	local isfontloaded, fontfamily = pcall(loadverdana)
	if not isfontloaded then
		warn("using arimo instead of verdana: " .. tostring(fontfamily))
		fontfamily = "rbxasset://fonts/families/Arimo.json"
	end
	library.font = Font.new(fontfamily, Enum.FontWeight.Regular)
	library.boldfont = Font.new(fontfamily, Enum.FontWeight.Bold)
end

-- the uploaded copy at assetid is used when the file can't be downloaded
local function getimage(name, assetid)
	local isloaded, image = pcall(function()
		return getcustomasset(getasset(repourl, name, "\137PNG"))
	end)
	return isloaded and image or assetid
end

local patternimage = getimage("contours.png", "rbxassetid://114410853227623")
local shadowimage = getimage("shadow.png", "rbxassetid://120339600492523")

local windoworder = -10 -- roblox's own guis start at -2, so windows stay underneath them
local overlayorder = -11
local toporder = 2147483646 -- over everything, roblox's own menus too

for key, hex in library.presets.default do
	library.theme[key] = Color3.fromHex(hex)
end

-- the colors that are mixed from the ones in library.themecolors
local function mixcolors()
	local theme = library.theme
	local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

	local function isbright(color)
		return color.R * 0.3 + color.G * 0.59 + color.B * 0.11 > 0.5
	end
	local islight = isbright(theme.section)

	theme.glow = theme.accent:Lerp(white, 0.35)
	theme.riskydim = theme.risky:Lerp(theme.section, 0.35)
	theme.raised = theme.surface:Lerp(white, islight and 0.6 or 0.07) -- buttons and the selected tab
	theme.rowdark = theme.section:Lerp(black, islight and 0.06 or 0.18) -- the rows of lists and dropdowns take turns
	theme.rowlight = theme.section:Lerp(white, 0.03)
	theme.rowhover = theme.section:Lerp(islight and black or white, 0.1)
	theme.rowselected = theme.section:Lerp(theme.accent, 0.2)
	theme.textshine = islight and theme.glow or white -- white text can't be seen on a light window
	theme.textoutline = isbright(theme.text) and theme.outline or theme.section -- dark text gets a light outline

	for _, extension in library.extensions do
		local accent = extension.theme.accent
		extension.theme.glow = accent and accent:Lerp(white, 0.35)
		extension.theme.rowselected = accent and theme.section:Lerp(accent, 0.2)
	end
end

mixcolors()

-- which theme color each property uses, so changing the theme can recolor everything
local painted = {}
local fades = {} -- the last tween of each property that faded to its color
local themehooks = {} -- functions that run after the theme changes

-- gives a property a color from the theme, fading to it when there's a tween info
-- it's left alone when it already has that color, isforced is for when the color itself changed
local function paint(instance, property, color, info, isforced)
	local colors = painted[instance]
	if not colors then
		colors = {}
		painted[instance] = colors
	end

	local tweens = fades[instance]
	local tween = tweens and tweens[property]
	if colors[property] == color and not isforced and (info or not tween) then
		return
	end
	if tween then
		tween:Cancel()
		tweens[property] = nil
	end

	local extension = library.scopes[instance]
	local value = extension and extension.theme[color] or library.theme[color]
	colors[property] = color
	if not info then
		instance[property] = value
		return
	end

	if not tweens then
		tweens = {}
		fades[instance] = tweens
	end
	tween = tweenservice:Create(instance, info, { [property] = value })
	tweens[property] = tween
	tween:Play()
end

local colorproperties = {
	BackgroundColor3 = true,
	Color = true,
	Color3 = true,
	ImageColor3 = true,
	ScrollBarImageColor3 = true,
	TextColor3 = true,
}

-- colors can be the name of a theme color
local function create(class, properties)
	local instance = Instance.new(class)
	if properties.Parent then
		library.scopes[instance] = library.scopes[properties.Parent] -- what's in an extension belongs to it too
	end

	for property, value in properties do
		if colorproperties[property] and type(value) == "string" then
			paint(instance, property, value)
		elseif property ~= "Parent" then
			instance[property] = value
		end
	end

	instance.Parent = properties.Parent
	return instance
end

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	library.connections[#library.connections + 1] = connection
	return connection
end

local function disconnect(connection)
	connection:Disconnect()
	local index = table.find(library.connections, connection)
	if index then
		table.remove(library.connections, index)
	end
end

-- executors have their own fps limit that overrides the one in roblox's settings
-- this uses the one from the settings, also when it's changed later, and puts the old one back on unload
if setfpscap and getfpscap then
	pcall(function()
		local settings = cloneref(UserSettings():GetService("UserGameSettings"))
		local oldcap = getfpscap()

		local function update()
			local cap = settings.FramerateCap
			setfpscap(cap > 0 and cap or oldcap) -- it's not above 0 when no limit was picked
		end

		update()
		connect(settings:GetPropertyChangedSignal("FramerateCap"), update)
		function library.restorefps()
			setfpscap(oldcap)
		end
	end)
end

-- calls a function when the size of a label's text changes
-- roblox doesn't tell when that's because the font just loaded, so new ones are checked for a while
function library.onbounds(label, callback)
	connect(label:GetPropertyChangedSignal("TextBounds"), callback)
	task.spawn(function()
		local bounds = label.TextBounds
		for _ = 1, 40 do
			task.wait(0.25)
			if not label.Parent then
				return
			elseif label.TextBounds ~= bounds then
				bounds = label.TextBounds
				callback()
			end
		end
	end)
end

local function creategui(order)
	local gui = create("ScreenGui", {
		Name = httpservice:GenerateGUID(false),
		DisplayOrder = order,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = gethui and gethui() or coregui,
	})
	library.guis[#library.guis + 1] = gui
	return gui
end

-- fills the parent, leaving the given space on each side
local function createlayer(parent, color, left, top, right, bottom)
	top = top or left
	right = right or left
	bottom = bottom or left

	return create("Frame", {
		Name = color,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(left, top),
		Size = UDim2.new(1, -left - right, 1, -top - bottom),
		Parent = parent,
	})
end

local function iswindowopen()
	for _, window in library.windows do
		if library.open and not library.ismenuopen and window.frame.Visible then
			return true
		end
	end

	return false
end

-- a visible modal button frees the mouse in games that lock it, such as first person ones
local function setmouseunlocked(isunlocked)
	for _, window in library.windows do
		window.unlockbutton.Modal = isunlocked
		window.unlockbutton.Visible = isunlocked
	end

	if isunlocked then
		return
	end

	-- roblox only locks the mouse again when the behavior changes, so flip it and put it back
	local behavior = userinputservice.MouseBehavior
	if behavior == Enum.MouseBehavior.Default then
		return
	end

	userinputservice.MouseBehavior = Enum.MouseBehavior.Default
	task.spawn(function()
		runservice.RenderStepped:Wait()

		if userinputservice.MouseBehavior == Enum.MouseBehavior.Default then
			userinputservice.MouseBehavior = behavior
		end
	end)
end

-- while any window is open, keeps the mouse free and the normal roblox cursor showing
local function setupmouse()
	local forceshow = Enum.OverrideMouseIconBehavior.ForceShow
	local wasopen = false
	local previousbehavior

	local function restore()
		if previousbehavior then
			userinputservice.OverrideMouseIconBehavior = previousbehavior
			previousbehavior = nil
		end
	end

	connect(runservice.RenderStepped, function()
		local isopen = iswindowopen()
		if isopen ~= wasopen then
			wasopen = isopen
			setmouseunlocked(isopen)

			if not isopen then
				restore()
			end
		end

		if isopen and userinputservice.OverrideMouseIconBehavior ~= forceshow then
			previousbehavior = previousbehavior or userinputservice.OverrideMouseIconBehavior
			userinputservice.OverrideMouseIconBehavior = forceshow
		end
	end)

	library.restoremouse = restore
end

local function ispressed(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isinside(instance, position)
	local corner = instance.AbsolutePosition
	local size = instance.AbsoluteSize

	return position.X >= corner.X
		and position.Y >= corner.Y
		and position.X < corner.X + size.X
		and position.Y < corner.Y + size.Y
end

local function isshown(instance, root)
	while instance and instance ~= root do
		if not instance.Visible then
			return false
		end
		instance = instance.Parent
	end

	return true
end

-- popups can be opened from inside another one, popup.below is the one it was opened from
-- returns the topmost open popup at a position
local function getpopupat(window, position)
	local popup = window.popup
	while popup and not isinside(popup.clip, position) do
		popup = popup.below
	end
	return popup
end

-- if a panel like the script editor is over the window there
local function ispanelover(window, position)
	for _, panel in library.panels do
		if panel ~= window and panel.gui.Enabled and isinside(panel.frame, position) then
			return true
		end
	end
	return false
end

-- an open popup covers whatever is behind it, and so do panels
local function iscovered(window, frame, position)
	if ispanelover(window, position) then
		return true
	end
	local popup = getpopupat(window, position)
	local search = window.searchframe
	if not popup and search and search.Visible and isinside(search, position) then
		return not frame:IsDescendantOf(search)
	end
	return popup ~= nil and not frame:IsDescendantOf(popup.clip)
end

local function ispopupopen(popup)
	local open = popup.window.popup
	while open and open ~= popup do
		open = open.below
	end
	return open ~= nil
end

local function iscontrolpressed(window, position)
	if getpopupat(window, position) or ispanelover(window, position) then
		return true
	end

	for _, control in window.pressables do
		if isinside(control, position) and isshown(control, window.frame) then
			-- it could be scrolled out of view
			local scroll = control:FindFirstAncestorOfClass("ScrollingFrame")
			if not scroll or isinside(scroll, position) then
				return true
			end
		end
	end

	return false
end

local function makedraggable(window)
	local gui, frame = window.gui, window.frame
	local draginput, dragstart, framestart, following

	local function getpointer(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			return Vector2.new(input.Position.X, input.Position.Y)
		end

		return userinputservice:GetMouseLocation()
	end

	local function stop()
		if draginput and window.hold then
			window:hold(false)
		end
		draginput = nil
		if following then
			disconnect(following)
			following = nil
		end
	end

	-- moves once per frame with the newest pointer position, right before drawing
	local function follow()
		if library.locked or not library.open and not window.isalways then
			stop()
			return
		end

		local target = framestart + getpointer(draginput) - dragstart
		if window.setposition then
			window:setposition(target.X, target.Y)
			return
		end

		local limit = gui.AbsoluteSize - frame.AbsoluteSize
		frame.Position = UDim2.fromOffset(
			math.round(math.clamp(target.X, 0, math.max(limit.X, 0))),
			math.round(math.clamp(target.Y, 0, math.max(limit.Y, 0)))
		)
	end

	-- swiping a page that's too long scrolls it instead
	local function isswipe(input)
		if input.UserInputType ~= Enum.UserInputType.Touch then
			return false
		end
		for _, scroll in library.scrolls do
			local canvas, size = scroll.CanvasSize, scroll.AbsoluteSize
			local canscroll = canvas.Y.Offset > size.Y or canvas.X.Offset > size.X
			if canscroll and scroll:IsDescendantOf(frame) and isinside(scroll, input.Position) then
				return isshown(scroll, frame)
			end
		end
		return false
	end

	connect(frame.InputBegan, function(input)
		if draginput or library.locked or not ispressed(input) or isswipe(input) then
			return
		end

		-- pressing a tab or toggle shouldn't drag the window
		if iscontrolpressed(window, input.Position) then
			return
		end

		draginput = input
		dragstart = getpointer(input)
		framestart = frame.AbsolutePosition - gui.AbsolutePosition
		following = connect(runservice.RenderStepped, follow)
		if window.hold then
			window:hold(true)
		end
	end)

	connect(userinputservice.InputEnded, function(input)
		if draginput and (input == draginput or input.UserInputType == draginput.UserInputType) then
			stop()
		end
	end)

	connect(userinputservice.WindowFocusReleased, stop)
end

-- makes a frame slightly darker towards the bottom, brightness is how bright the bottom stays
local function addshade(frame, brightness)
	brightness = brightness or 0.75
	create("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(brightness, brightness, brightness)),
		Rotation = 90,
		Parent = frame,
	})
end

-- a sunken area, made of a light edge around a dark one with a shadow under the top
local function createwell(parent, name)
	local area = create("Frame", {
		Name = name,
		BackgroundColor3 = "border",
		BorderSizePixel = 0,
		Parent = parent,
	})
	local well = createlayer(createlayer(area, "outline", 1), "well", 1)
	local shadow = create("Frame", {
		Name = "shadow",
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 10),
		Parent = well,
	})
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new(0.65, 1),
		Parent = shadow,
	})
	return area, well
end

local function createpattern(parent)
	local pattern = create("ImageLabel", {
		Name = "pattern",
		BackgroundTransparency = 1,
		Image = patternimage,
		ImageColor3 = "pattern",
		ImageTransparency = patterntransparency,
		ScaleType = Enum.ScaleType.Tile,
		Size = UDim2.fromScale(1, 1),
		TileSize = UDim2.fromOffset(patternsize, patternsize),
		Visible = library.patternenabled,
		Parent = parent,
	})
	library.patterns[#library.patterns + 1] = pattern
	return pattern
end

-- a sunken area for tabs, with the box that slides to the selected one
local function createtabarea(owner, parent)
	local area, well = createwell(parent, "tabarea")

	createpattern(well)

	owner.tabholder = createlayer(well, "well", wellpadding)
	owner.tabholder.Name = "tabs"
	owner.tabholder.BackgroundTransparency = 1

	-- subtabs and the tabs of a horizontal window scroll sideways when they don't all fit
	if owner.ishorizontal or owner.owner then
		owner.tabscroll = create("ScrollingFrame", {
			Name = "scroll",
			Active = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			CanvasSize = UDim2.new(),
			ScrollBarImageColor3 = "accent",
			ScrollBarThickness = 2, -- shows that there are more tabs
			ScrollingDirection = Enum.ScrollingDirection.X,
			Size = UDim2.fromScale(1, 1),
			TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			Parent = owner.tabholder,
		})
		library.scrolls[#library.scrolls + 1] = owner.tabscroll
	end

	owner.indicator = createlayer(owner.tabscroll or owner.tabholder, "outline", 0)
	addshade(createlayer(createlayer(owner.indicator, "border", 1), "raised", 1), 0.9)
	return area
end

local function createlabel(parent, text, color)
	local label = create("TextLabel", {
		Name = "label",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = library.font,
		Size = UDim2.fromScale(1, 1),
		Text = text,
		TextColor3 = color,
		TextSize = textsize,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
	create("UIStroke", {
		Color = "textoutline",
		Thickness = 1,
		Transparency = 0.2,
		Parent = label,
	})
	return label
end

local function animate(instance, info, properties)
	local tween = tweenservice:Create(instance, info, properties)
	tween:Play()
	return tween
end

local function fadetext(label, color)
	if library.riskylabels[label] then
		color = color == "textdim" and "riskydim" or "risky"
	end
	paint(label, "TextColor3", color, hovertween)
end

-- what roblox says the mouse is on, it doesn't always tell when the mouse leaves, like when the ui closes under it
-- so every frame these are compared with where the mouse really is, and only what it's on is lit
local hovering = {}

function library.updatehovers()
	local mouse
	for frame, hover in hovering do
		mouse = mouse or userinputservice:GetMouseLocation() - guiservice:GetGuiInset()
		local gui = frame:FindFirstAncestorOfClass("ScreenGui")
		local isover = gui ~= nil
			and gui.Enabled
			and isinside(frame, mouse)
			and isshown(frame, gui)
			and not iscovered(hover.window, frame, mouse)
		if hover.isover ~= isover then
			hover.isover = isover
			hover.onhover(isover)
		end
		if not gui then
			hovering[frame] = nil -- it's in the storage or was destroyed
		end
	end
end
connect(runservice.RenderStepped, library.updatehovers)

-- call it before destroying something, otherwise the library keeps it in memory
function library.forget(instance)
	painted[instance], fades[instance], hovering[instance], library.scopes[instance] = nil, nil, nil, nil
end

-- plain frames are used for pressing because buttons switch the cursor to a hand
-- touching something that can scroll only presses it when the finger lifts without moving, unless it's a drag
local function listenpress(window, frame, onhover, onpress, isdrag)
	local function waitfortap(input)
		local start, connection = input.Position, nil
		connection = connect(input.Changed, function()
			local state = input.UserInputState
			if state ~= Enum.UserInputState.End and state ~= Enum.UserInputState.Cancel then
				return
			end
			disconnect(connection)
			if state == Enum.UserInputState.End and (input.Position - start).Magnitude < 10 then
				onpress(input)
			end
		end)
	end

	connect(frame.InputBegan, function(input)
		if iscovered(window, frame, input.Position) then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement then
			if not hovering[frame] then
				hovering[frame] = { window = window, onhover = onhover, isover = false }
			end
			library.updatehovers()
		elseif ispressed(input) then
			local istouch = input.UserInputType == Enum.UserInputType.Touch
			if istouch and not isdrag and frame:FindFirstAncestorOfClass("ScrollingFrame") then
				waitfortap(input)
			else
				onpress(input)
			end
		end
	end)

	connect(frame.InputEnded, function(input)
		local hover = hovering[frame]
		if input.UserInputType == Enum.UserInputType.MouseMovement and hover then
			hovering[frame] = nil
			if hover.isover then
				onhover(false)
			end
		end
	end)
end

-- makes a frame clickable, pressing it doesn't drag the window
local function makepressable(window, frame, onhover, onpress, isdrag)
	window.pressables[#window.pressables + 1] = frame
	listenpress(window, frame, onhover, onpress, isdrag)
end

-- a bell curve, so a shine is strongest in the middle and has no visible ends
local function getfalloff()
	local keypoints = {}
	for step = 0, 16 do
		local distance = (step - 8) / 8
		local brightness = math.exp(-5 * distance ^ 2) * (1 - distance ^ 2)
		keypoints[#keypoints + 1] = NumberSequenceKeypoint.new(step / 16, 1 - brightness)
	end
	return NumberSequence.new(keypoints)
end

local shinefalloff = getfalloff()

-- a shine is made when what it's on is seen or the library has nothing else to do, and stands still while that's hidden
local function updateshine(shine)
	local parent = shine.parent
	local isenabled = library.shineenabled and table.find(library.shineparts, shine.part) ~= nil
	local gui = isenabled and parent:FindFirstAncestorOfClass("ScreenGui")
	local isrunning = gui and gui.Enabled and isshown(parent, gui) or false

	if isrunning and not shine.instance then
		shine.instance, shine.tweens = shine.build(parent)
	end
	if shine.instance then
		shine.instance.Visible = isenabled
	end
	if shine.isrunning ~= isrunning then
		shine.isrunning = isrunning
		for _, tween in shine.tweens or {} do
			if isrunning then
				tween:Play()
			else
				tween:Pause()
			end
		end
	end
end

-- makes one that wasn't seen yet, so the first time a page is opened isn't slower. returns false when there are none left
function library.buildshine()
	for _, shine in library.shines do
		local isenabled = library.shineenabled and table.find(library.shineparts, shine.part) ~= nil
		if isenabled and not shine.instance then
			shine.instance, shine.tweens = shine.build(shine.parent)
			return true
		end
	end
	return false
end

function library.updateshines()
	for _, shine in library.shines do
		updateshine(shine)
	end
end

-- part is one of library.shineparts, build(parent) returns the shine and a list of its tweens
local function addshine(parent, part, build)
	local shine = { parent = parent, part = part, build = build, isrunning = false }
	library.shines[#library.shines + 1] = shine
	updateshine(shine)
	return shine
end

-- a white glint that slowly crosses an accent bar and lights up the area around it
-- the glow is made of 1px rows that get shorter and fainter further from the bar
local function createshine(bar, width, reach, part)
	return addshine(bar, part, function()
		local clip = create("Frame", {
			Name = "shine",
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.fromOffset(0, -reach),
			Size = UDim2.new(1, 0, 1, reach * 2),
			Parent = bar,
		})
		local glint = create("Frame", {
			Name = "glint",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(-width, 0),
			Size = UDim2.new(0, width, 1, 0),
			Parent = clip,
		})

		local function addlight(color, y, lightwidth, height, brightness)
			local light = create("Frame", {
				Name = color,
				BackgroundColor3 = color,
				BackgroundTransparency = 1 - brightness,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset((width - lightwidth) / 2, y),
				Size = UDim2.fromOffset(lightwidth, height),
				Parent = glint,
			})
			create("UIGradient", { Transparency = shinefalloff, Parent = light })
		end

		for distance = 1, reach do
			local strength = 1 - distance / (reach + 1)
			local lightwidth = math.floor(width * (0.4 + strength * 0.4) / 2) * 2
			local brightness = 0.6 * strength ^ 2
			addlight("glow", reach - distance, lightwidth, 1, brightness)
			addlight("glow", reach + accentheight - 1 + distance, lightwidth, 1, brightness)
		end
		addlight("glow", reach, width, accentheight, 1)
		addlight("shine", reach, width * 0.6, accentheight, 1)

		return clip, { tweenservice:Create(glint, shinetween, { Position = UDim2.fromScale(1, 0) }) }
	end)
end

-- the same shine for text, a glowing white copy on top that only shows where the light is
local function createtextshine(label, text)
	addshine(label, "title", function()
		local copy = createlabel(label, text, "textshine")
		copy.Name = "shine"
		copy.FontFace = label.FontFace

		local stroke = copy.UIStroke
		paint(stroke, "Color", "glow")
		stroke.Transparency = 0.45

		local tweens = {}
		for index, target in { copy, stroke } do
			local gradient = create("UIGradient", {
				Offset = Vector2.new(-1, 0),
				Transparency = shinefalloff,
				Parent = target,
			})
			tweens[index] = tweenservice:Create(gradient, shinetween, { Offset = Vector2.new(1, 0) })
		end
		return copy, tweens
	end)
end

local function updatepopup(popup)
	local isopen = ispopupopen(popup)
	popup.update(isopen or popup.hovered, isopen)
end

-- closes the open popups down to the one called keep, or all of them
local function closepopup(window, keep)
	while window.popup and window.popup ~= keep do
		local popup = window.popup
		window.popup = popup.below
		popup.below = nil
		updatepopup(popup)

		local tween = animate(popup.clip, slidetween, { Size = UDim2.new(popup.clip.Size.X, UDim.new()) })
		tween.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and popup.clip.Parent then
				popup.clip.Visible = false
				popup.clip.Parent = popup.window.storage
				library.updatehovers()
			end
		end)
	end
end

-- unrolls the popup from the top right of its button, or the top left when it would leave the screen
-- dropdowns unroll under their button instead, or over it when there's no room
local function layoutpopup(popup)
	local gui = popup.window.frame:FindFirstAncestorOfClass("ScreenGui")
	local limit = gui.AbsolutePosition + gui.AbsoluteSize
	local button = popup.button
	local corner = button.AbsolutePosition
	local height = popup.height

	-- settings that don't fit scroll
	if popup.scroll then
		popup.scroll.CanvasSize = UDim2.fromOffset(0, height - 2) -- without its outline
		height = math.min(height, 420, limit.Y - gui.AbsolutePosition.Y)
	end

	local width, x, y = popup.width or popupwidth, nil, nil
	if popup.isdropdown then
		width = popup.width or button.AbsoluteSize.X
		x = corner.X + button.AbsoluteSize.X - width
		y = corner.Y + button.AbsoluteSize.Y + 2
		if popup.iscentered then
			x = corner.X + math.floor((button.AbsoluteSize.X - width) / 2)
			y = corner.Y + button.AbsoluteSize.Y - 1 -- attached to it
		end
		if y + height > limit.Y then
			y = corner.Y - 2 - height
		end
	else
		x = corner.X + button.AbsoluteSize.X + popupgap
		if x + width > limit.X then
			x = corner.X - popupgap - width
		end
		-- the first option lines up with the button, unless that puts the popup below the screen
		y = math.min(corner.Y - popuppadding, limit.Y - height)
	end

	local offset = Vector2.new(x, y) - popup.window.frame.AbsolutePosition
	popup.clip.Position = UDim2.fromOffset(offset.X, offset.Y)
	popup.clip.Size = UDim2.new(UDim.new(0, width), popup.clip.Size.Y)
	animate(popup.clip, slidetween, { Size = UDim2.fromOffset(width, height) })
end

-- makes everything in a popup, that waits until it's opened because most of them never are
local function buildpopup(popup)
	if popup.clip then
		return
	end

	popup.clip = create("Frame", {
		Name = "popup",
		Active = true,
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(popupwidth, 0),
		Visible = false,
		ZIndex = 20,
	})
	library.scopes[popup.clip] = library.scopes[popup.button]
	popup.clip.Parent = popup.window.storage
	createlayer(createlayer(popup.clip, "border", 1), "section", 1)
	popup.content = create("Frame", {
		Name = "content",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, popup.height),
		Parent = popup.clip,
	})
	if popup.build then
		popup.build(popup)
	end
end

local function resizepopup(popup, height)
	popup.height = height
	if popup.content then
		popup.content.Size = UDim2.new(1, 0, 0, height)
	end
	if ispopupopen(popup) then
		layoutpopup(popup)
	end
end

local function openpopup(popup)
	buildpopup(popup)

	-- the ones it's inside of stay open
	local below = popup.window.popup
	while below and not popup.button:IsDescendantOf(below.clip) do
		below = below.below
	end
	closepopup(popup.window, below)

	popup.below = below
	popup.window.popup = popup
	popup.clip.ZIndex = below and below.clip.ZIndex + 1 or 20
	popup.clip.Parent = popup.window.frame
	popup.clip.Visible = true
	updatepopup(popup)
	layoutpopup(popup)
end

-- makes a popup, build(popup) fills popup.content when it's opened for the first time
-- update(islit, isopen) runs when the button is hovered and when the popup opens or closes
local function createemptypopup(window, button, height, update, build)
	return {
		window = window,
		button = button,
		height = height,
		hovered = false,
		update = update,
		build = build,
	}
end

local function togglepopup(popup)
	if ispopupopen(popup) then
		closepopup(popup.window, popup.below)
	else
		openpopup(popup)
	end
end

-- closes a frame later, so the press doesn't also reach what's behind the popup
local function closepopupsoon(popup)
	task.delay(0, function()
		if ispopupopen(popup) then
			closepopup(popup.window, popup.below)
		end
	end)
end

-- a popup that opens and closes when its button is pressed
local function createpopup(window, button, height, update, build)
	local popup = createemptypopup(window, button, height, update, build)

	makepressable(window, button, function(ishovered)
		popup.hovered = ishovered
		updatepopup(popup)
	end, function()
		togglepopup(popup)
	end)

	return popup
end

-- remembers what new options start with, before a config or a person changes them
local newoptions = {}
function library.readdefaults()
	for flag, option in newoptions do
		local isread, saved = pcall(option.getsaved, option)
		library.defaults[flag] = isread and saved ~= nil and httpservice:JSONEncode(saved) or nil
	end
	table.clear(newoptions)
end

-- makes configs save something of your own, option has getsaved(self), which returns its value, and setsaved(self, value)
function library:addoption(flag, option)
	library.options[flag] = option
	if not next(newoptions) then
		task.defer(library.readdefaults) -- most options get their value after this
	end
	newoptions[flag] = option
end

-- remembers an option so configs can save it, unless it or its section has save = false
local function addoption(section, options, option)
	if options.save == false or section.save == false then
		return
	end

	local flag, count = section.path .. "/" .. options.name, 1
	while library.options[flag] do
		count = count + 1
		flag = section.path .. "/" .. options.name .. " " .. count
	end
	library:addoption(flag, option)

	local extension = library.scopes[section.body]
	if extension then
		extension.flags[flag] = true
	end
end

-- getsaved returns what a config stores for an option, setsaved puts it back
local toggleclass = {}
toggleclass.__index = toggleclass

function toggleclass:getsaved()
	return self.value
end

function toggleclass:setsaved(saved)
	self:set(saved == true)
end

local function updatetoggle(toggle)
	local islit = toggle.value or toggle.hovered
	paint(toggle.boxborder, "BackgroundColor3", islit and "accent" or "border", hovertween)
	fadetext(toggle.label, islit and "text" or "textdim")
end

-- the box fills up from the bottom and drains back down
local function filltoggle(toggle)
	local height = toggle.value and boxsize - 2 or 0
	animate(toggle.fill, filltween, { Size = UDim2.fromOffset(boxsize - 2, height) })
end

local function change(instance, property, value, info)
	if info then
		return animate(instance, info, { [property] = value })
	end
	instance[property] = value
	return nil
end

-- puts a section's rows under each other and makes everything around them fit
-- with a tween info it's animated, all with the same one so nothing drifts apart
local function layoutsection(section, info)
	local height, lastbranch = 0, 0
	for _, row in section.rows do
		if not row.ishidden then
			change(row.frame, "Position", UDim2.fromOffset(section.left, section.top + height), info)
			if row.branch then
				lastbranch = section.top + height + row.branch
			end
			height = height + row.height
		end
	end
	section.height = height

	local parent = section.parent -- the toggle that these are the children of
	if parent then
		local isopen = section.always or parent.value
		section.row.height = isopen and height or 0
		section.frame.Visible = section.frame.Visible or isopen

		-- the line stops at the last child, so that one gets a corner instead of a fork
		change(section.guide, "Size", UDim2.fromOffset(1, lastbranch + 1), info)
		local size = UDim2.new(1, -parent.section.left - parent.section.right, 0, section.row.height)
		local tween = change(section.frame, "Size", size, info)
		if tween then
			tween.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed then
					section.frame.Visible = section.row.height > 0
				end
			end)
		else
			section.frame.Visible = isopen
		end
		layoutsection(parent.section, info)
	elseif not section.isfilled then
		change(section.frame, "Size", UDim2.new(1, 0, 0, section.top + height + section.bottom), info)
	end

	if section.popup then
		section.popup.height = section.top + height + section.bottom
		if ispopupopen(section.popup) then
			layoutpopup(section.popup)
		end
	end
end

-- the row ends before the dots and hotkey, so pressing those doesn't press the toggle
local function layouttoggle(toggle)
	local row, right = toggle.row, 0
	if toggle.hassettings then
		right = rowheight
	end

	local holder = toggle.keyholder
	if holder then
		local width = holder.Size.X.Offset
		holder.Position = UDim2.new(1, -right - width, 0, 0)
		right = right + width
	end

	-- swatches keep the order they were added in
	local swatches = toggle.swatches or {}
	for index = #swatches, 1, -1 do
		swatches[index].Position = UDim2.new(1, -right - swatchwidth, 0, 0)
		right = right + swatchwidth + 4
	end
	row.Size = UDim2.new(1, -right, 0, rowheight)
end

function toggleclass:set(value)
	local ischanged = value ~= self.value
	self.value = value

	if ischanged then
		updatetoggle(self)
		filltoggle(self)
		if self.linkedhotkey then
			self.linkedhotkey:sync(value)
		end
		if self.childsection and not self.childsection.always then
			closepopup(self.section.window, self.section.popup) -- what it belongs to is about to move
			layoutsection(self.childsection, slidetween)
		end
	end

	if self.callback then
		task.spawn(self.callback, value)
	end
end

local drag

local function stopdrag()
	local stopped = drag
	if stopped then
		drag = nil
		for _, scroll in library.scrolls do
			scroll.ScrollingEnabled = true
		end
		stopped.stop()
	end
end

-- calls move with the pointer's position every frame until it's released, then calls stop
local function startdrag(input, move, stop)
	stopdrag()
	drag = { input = input, move = move, stop = stop }
	for _, scroll in library.scrolls do
		scroll.ScrollingEnabled = false -- a finger would scroll the page too
	end
end

connect(runservice.RenderStepped, function()
	if not drag then
		return
	end

	if not library.open then
		stopdrag()
		return
	end

	if drag.input.UserInputType == Enum.UserInputType.Touch then
		drag.move(drag.input.Position)
	else
		-- the mouse location counts from the top of the screen, positions of frames from below the topbar
		drag.move(userinputservice:GetMouseLocation() - guiservice:GetGuiInset())
	end
end)

connect(userinputservice.InputEnded, function(input)
	if drag and (input == drag.input or input.UserInputType == drag.input.UserInputType) then
		stopdrag()
	end
end)

connect(userinputservice.WindowFocusReleased, stopdrag)

-- how far a position is across a frame, from 0 to 1 on each axis
local function getfraction(frame, position)
	local offset = Vector2.new(position.X, position.Y) - frame.AbsolutePosition
	return math.clamp(offset.X / frame.AbsoluteSize.X, 0, 1), math.clamp(offset.Y / frame.AbsoluteSize.Y, 0, 1)
end

local sliderclass = {}
sliderclass.__index = sliderclass

function sliderclass:getsaved()
	return self.value
end

function sliderclass:setsaved(saved)
	self:set(tonumber(saved) or self.value)
end

local function updateslider(slider, info)
	local fullness = (slider.value - slider.min) / (slider.max - slider.min)
	slider.valuelabel.Text = slider.value .. slider.suffix

	animate(slider.fill, info, { Size = UDim2.fromScale(fullness, 1) })
end

-- the closest value the slider can have
function sliderclass:round(value)
	local steps = math.round((value - self.min) / self.step)
	value = math.clamp(self.min + steps * self.step, self.min, self.max)
	return tonumber(string.format("%.4f", value)) -- hides rounding errors like 0.30000000000000004
end

function sliderclass:set(value)
	value = self:round(value)

	if value == self.value then
		return
	end

	self.value = value
	updateslider(self, slidertween)

	if self.callback then
		task.spawn(self.callback, value)
	end
end

local function updatesliderhover(slider)
	local islit = slider.hovered or slider.dragged
	paint(slider.barborder, "BackgroundColor3", islit and "accent" or "border", hovertween)
	fadetext(slider.label, islit and "text" or "textdim")
end

local pickerclass = {}
pickerclass.__index = pickerclass

function pickerclass:getsaved()
	return { color = self.color:ToHex(), alpha = self.alpha }
end

function pickerclass:setsaved(saved)
	self:set(Color3.fromHex(saved.color), tonumber(saved.alpha))
end

local function updatepicker(picker)
	local hue, saturation, brightness = picker.hue, picker.saturation, picker.brightness

	picker.swatch.BackgroundColor3 = picker.color
	picker.swatch.BackgroundTransparency = 1 - picker.alpha
	if picker.alpha < 1 and not picker.haschecker then
		picker.haschecker = true
		picker.addchecker()
	end
	if not picker.square then
		return -- it wasn't opened yet
	end
	picker.square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)

	picker.squaremarker.Position = UDim2.fromScale(saturation, 1 - brightness)
	picker.huemarker.Position = UDim2.fromScale(0.5, hue)
	if picker.alphafill then
		picker.alphafill.BackgroundColor3 = picker.color
		picker.alphamarker.Position = UDim2.fromScale(picker.alpha, 0.5)
	end
end

-- hue is kept apart from the color, because grays and black don't have one
local function setpicker(picker, hue, saturation, brightness, alpha)
	local color = Color3.fromHSV(hue, saturation, brightness)
	local ischanged = color ~= picker.color or alpha ~= picker.alpha

	picker.hue, picker.saturation, picker.brightness = hue, saturation, brightness
	picker.color, picker.alpha = color, alpha
	updatepicker(picker)

	if ischanged and picker.callback then
		task.spawn(picker.callback, color, alpha)
	end
end

-- alpha goes from 0, invisible, to 1, solid
function pickerclass:set(color, alpha)
	local hue, saturation, brightness = color:ToHSV()
	if saturation == 0 then
		hue = self.hue
	end

	setpicker(self, hue, saturation, brightness, math.clamp(alpha or self.alpha, 0, 1))
end

-- lists and dropdowns, one of their items can be selected, or any number of them with multi
-- value is the selected item, or a list of them with multi
local choiceclass = {}
choiceclass.__index = choiceclass

-- in a table, because json leaves out nil when nothing is selected
function choiceclass:getsaved()
	return { value = self.value }
end

-- items that don't exist anymore are left out
function choiceclass:setsaved(saved)
	local value = saved.value
	if self.multi then
		local values = {}
		for _, item in type(value) == "table" and value or {} do
			if table.find(self.items, item) then
				values[#values + 1] = item
			end
		end
		self:set(values)
	elseif value == nil or table.find(self.items, value) then
		self:set(value)
	end
end

local function isselected(choice, item)
	if choice.multi then
		return table.find(choice.value, item) ~= nil
	end
	return item == choice.value
end

local function updaterow(choice, row, info)
	local islit = isselected(choice, row.item)
	local color = row.index % 2 == 0 and "rowlight" or "rowdark"
	if islit then
		color = "rowselected"
	elseif row.hovered then
		color = "rowhover"
	end

	paint(row.frame, "BackgroundColor3", color, info)
	paint(row.label, "TextColor3", islit and "accent" or row.hovered and "text" or "textdim", info)
	if row.islit ~= islit then
		row.islit = islit
		-- grows from the middle of the row
		animate(row.mark, info and slidetween or snaptween, { Size = UDim2.new(0, 1, islit and 1 or 0, 0) })
	end
end

local function updaterows(choice)
	for _, row in choice.rows do
		updaterow(choice, row, hovertween)
	end
end

local function faderow(row, isvisible, info)
	animate(row.frame, info, { BackgroundTransparency = isvisible and 0 or 1 })
	animate(row.mark, info, { BackgroundTransparency = isvisible and 0 or 1 })
	animate(row.label, info, { TextTransparency = isvisible and 0 or 1 })
	animate(row.label.UIStroke, info, { Transparency = isvisible and 0.2 or 1 })
end

-- fades a row out to the right, it's used again for the next new item
local function removerow(choice, row)
	row.isleaving = true
	row.frame.ZIndex = 0 -- the rows that take its place slide over it
	faderow(row, false, slidetween)

	local tween = animate(row.frame, slidetween, {
		Position = UDim2.fromOffset(rowslide, row.frame.Position.Y.Offset),
	})
	tween.Completed:Once(function()
		row.frame.Visible = false
		choice.spares[#choice.spares + 1] = row
	end)
end

-- gets a row ready to fade in from the left
local function addrow(choice, item, index)
	local row = table.remove(choice.spares) or choice.createrow()
	row.item, row.index = item, index
	row.isleaving, row.hovered = false, false

	row.label.Text = tostring(item)
	row.frame.Position = UDim2.fromOffset(-rowslide, (index - 1) * rowheight)
	row.frame.ZIndex = 1
	row.frame.Visible = true
	-- set right away, because the fade in that follows would replace a tween
	row.frame.BackgroundTransparency, row.mark.BackgroundTransparency = 1, 1
	row.label.TextTransparency, row.label.UIStroke.Transparency = 1, 1
	updaterow(choice, row)
	return row
end

-- puts the values in the same order as the items
local function sortvalues(choice, values)
	for _, value in values do
		if not table.find(choice.items, value) then
			error(tostring(value) .. " isn't one of the items", 3)
		end
	end

	local sorted = {}
	for _, item in choice.items do
		if table.find(values, item) then
			sorted[#sorted + 1] = item
		end
	end
	return sorted
end

local function issame(first, second)
	if #first ~= #second then
		return false
	end
	for index, value in first do
		if value ~= second[index] then
			return false
		end
	end
	return true
end

-- selects an item, or nothing when value is nil, with multi it's a list of items
function choiceclass:set(value)
	if self.multi then
		value = sortvalues(self, value or {})
		if issame(value, self.value) then
			return
		end
	else
		if value ~= nil and not table.find(self.items, value) then
			error(tostring(value) .. " isn't one of the items", 2)
		end
		if value == self.value then
			return
		end
	end

	self.value = value
	updaterows(self)
	if self.onselect then
		self.onselect()
	end
	if self.callback then
		-- a copy, so changing it doesn't change what's selected
		task.spawn(self.callback, self.multi and table.clone(value) or value)
	end
end

-- what pressing an item does
local function pickitem(choice, item)
	if not choice.multi then
		choice:set(item)
		return
	end

	local values = table.clone(choice.value)
	local index = table.find(values, item)
	if index then
		table.remove(values, index)
	else
		values[#values + 1] = item
	end
	choice:set(values)
end

-- makes the rows match the items, rows for items that were already there are kept
local function layoutrows(choice, info)
	local oldrows = {}
	for _, row in choice.rows do
		oldrows[row.item] = oldrows[row.item] or {}
		table.insert(oldrows[row.item], row)
	end

	choice.rows = {}
	for index, item in choice.items do
		local row = oldrows[item] and table.remove(oldrows[item], 1)
		if row then
			row.index = index
			updaterow(choice, row, hovertween)
		else
			row = addrow(choice, item, index)
			faderow(row, true, info)
		end
		choice.rows[index] = row
		animate(row.frame, info, { Position = UDim2.fromOffset(0, (index - 1) * rowheight) })
	end

	for _, rows in oldrows do
		for _, row in rows do
			removerow(choice, row)
		end
	end
	animate(choice.scroll, info, { CanvasSize = UDim2.fromOffset(0, #choice.items * rowheight) })
end

-- replaces the items, the selected one stays selected if it's still there
function choiceclass:setitems(items)
	self.items = table.clone(items)
	if self.scroll then -- a dropdown doesn't have rows until it's opened
		layoutrows(self, slidetween)
	end
	if self.onresize then
		self.onresize()
	end

	if self.multi then
		local values = {}
		for _, value in self.value do
			if table.find(self.items, value) then
				values[#values + 1] = value
			end
		end
		self:set(values)
	elseif self.value ~= nil and not table.find(self.items, self.value) then
		self:set(nil)
	end
end

local fieldclass = {}
fieldclass.__index = fieldclass

function fieldclass:getsaved()
	return self.value
end

function fieldclass:setsaved(saved)
	self:set(saved)
end

function fieldclass:set(text)
	text = tostring(text)
	self.box.Text = text
	if text == self.value then
		return
	end

	self.value = text
	if self.callback then
		task.spawn(self.callback, text)
	end
end

local sectionclass = {}
sectionclass.__index = sectionclass
sectionclass.left = sectionpadding -- space beside the rows
sectionclass.right = sectionpadding

-- adds an empty row to the bottom of a section and makes the section taller
-- branch is how far down a guide line meets it when it's a child, the middle of the first line by default
local function createrow(section, name, height, branch)
	local extension = library.scopes[section.body]
	if extension and extension.isunloaded then
		error("this extension was unloaded", 3)
	end

	branch = branch or rowheight / 2
	local frame = create("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -section.left - section.right, 0, height),
		Parent = section.body,
	})
	if section.parent then
		create("Frame", {
			Name = "guide",
			BackgroundColor3 = "textdim",
			BackgroundTransparency = guidetransparency,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(guidex + 1 - childindent, branch),
			Size = UDim2.fromOffset(guidelength, 1),
			Parent = frame,
		})
	end

	section.rows[#section.rows + 1] = { frame = frame, height = height, branch = branch }
	if section.parent and not section.always and not section.parent.value then
		-- it's folded away, so nothing around it moves
		frame.Position = UDim2.fromOffset(section.left, section.top + section.height)
		section.guide.Size = UDim2.fromOffset(1, section.top + section.height + branch + 1)
		section.height = section.height + height
	else
		layoutsection(section)
	end
	return frame
end

function sectionclass:toggle(options)
	local holder = createrow(self, options.name, rowheight)
	local row = create("Frame", {
		Name = "row",
		Active = true,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = holder,
	})

	local box = create("Frame", {
		Name = "box",
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, (rowheight - boxsize) / 2),
		Size = UDim2.fromOffset(boxsize, boxsize),
		Parent = row,
	})
	local boxborder = createlayer(box, "border", 1)
	addshade(createlayer(boxborder, "control", 1))
	local fill = create("Frame", {
		Name = "fill",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = "accent",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, boxsize - 1),
		Size = UDim2.fromOffset(boxsize - 2, 0),
		Parent = box,
	})
	addshade(fill)

	local label = createlabel(row, options.name, "textdim")
	label.Position = UDim2.fromOffset(boxsize + 6, -1)
	label.Size = UDim2.new(1, -boxsize - 10, 1, 0)
	label.TextTruncate = Enum.TextTruncate.SplitWord

	local toggle = setmetatable({
		name = options.name,
		value = options.default == true,
		hovered = false,
		callback = options.callback,
		section = self,
		holder = holder, -- also holds the dots and hotkey
		row = row,
		boxborder = boxborder,
		fill = fill,
		label = label,
	}, toggleclass)

	makepressable(self.window, row, function(ishovered)
		toggle.hovered = ishovered
		updatetoggle(toggle)
	end, function()
		toggle:set(not toggle.value)
	end)

	updatetoggle(toggle)
	if toggle.value then
		filltoggle(toggle)
	end
	addoption(self, options, toggle)
	return toggle
end

do
	local sliderheight = rowheight + barheight + 4 -- the name, the bar and a gap under it

	-- the name, the bar and the value in the middle, both kinds of sliders have these
	local function createslider(section, options, class)
		local min, max = options.min or 0, options.max or 100
		if min >= max then
			error("slider max must be bigger than min", 4)
		end

		local row = createrow(section, options.name, sliderheight)

		local label = createlabel(row, options.name, "textdim")
		label.Position = UDim2.fromOffset(0, -1)
		label.Size = UDim2.new(1, 0, 0, rowheight)

		local bar = create("Frame", {
			Name = "bar",
			Active = true,
			BackgroundColor3 = "outline",
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, rowheight),
			Size = UDim2.new(1, 0, 0, barheight),
			Parent = row,
		})
		local barborder = createlayer(bar, "border", 1)
		local track = createlayer(barborder, "control", 1)
		local fill = create("Frame", {
			Name = "fill",
			BackgroundColor3 = "accent",
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0, 1),
			Parent = track,
		})
		addshade(track)
		addshade(fill)

		local valuelabel = createlabel(track, "", "text")
		valuelabel.Name = "value"
		valuelabel.FontFace = library.boldfont
		valuelabel.TextSize = valuetextsize
		valuelabel.TextXAlignment = Enum.TextXAlignment.Center
		valuelabel.ZIndex = 2

		local slider = setmetatable({
			min = min,
			max = max,
			step = options.step or 1,
			suffix = options.suffix or "",
			hovered = false,
			label = label,
			barborder = barborder,
			track = track,
			fill = fill,
			valuelabel = valuelabel,
		}, class)

		makepressable(section.window, bar, function(ishovered)
			slider.hovered = ishovered
			updatesliderhover(slider)
		end, function(input)
			slider.dragged = true
			updatesliderhover(slider)
			if slider.grab then
				slider:grab(min + (max - min) * getfraction(track, input.Position))
			end

			startdrag(input, function(position)
				slider:drag(min + (max - min) * getfraction(track, position))
			end, function()
				slider.dragged = false
				updatesliderhover(slider)
			end)
		end, true)
		return slider
	end

	sliderclass.drag = sliderclass.set

	-- adds a thick bar with its value in the middle
	-- options are name, min, max, default, step, suffix and callback
	function sectionclass:slider(options)
		local slider = createslider(self, options, sliderclass)
		slider:set(options.default or slider.min)
		slider.callback = options.callback -- added last so the default doesn't call it
		addoption(self, options, slider)
		return slider
	end

	local rangeclass = { round = sliderclass.round }
	rangeclass.__index = rangeclass

	function rangeclass:getsaved()
		return self.value
	end

	function rangeclass:setsaved(saved)
		self:set(tonumber(saved[1]), tonumber(saved[2]))
	end

	-- leaving one out keeps it how it is, and the lowest one always comes first
	function rangeclass:set(low, high)
		low, high = self:round(low or self.low), self:round(high or self.high)
		if low > high then
			low, high = high, low
		end
		if low == self.low and high == self.high and self.value then
			return
		end

		self.low, self.high = low, high
		self.value = { low, high }
		self.valuelabel.Text = low .. self.suffix .. " - " .. high .. self.suffix

		local space = self.max - self.min
		animate(self.fill, slidertween, {
			Position = UDim2.fromScale((low - self.min) / space, 0),
			Size = UDim2.fromScale((high - low) / space, 1),
		})
		if self.callback then
			task.spawn(self.callback, low, high)
		end
	end

	-- the closest end is the one that moves, it can be dragged past the other
	function rangeclass:grab(value)
		self.anchor = math.abs(value - self.low) < math.abs(value - self.high) and self.high or self.low
	end

	function rangeclass:drag(value)
		self:set(self.anchor, value)
	end

	-- a slider with two ends, options are name, min, max, default, step, suffix and callback
	-- default is a table like { 20, 80 } and the callback gets both numbers
	function sectionclass:rangeslider(options)
		local slider = createslider(self, options, rangeclass)
		local default = options.default or {}
		slider.low, slider.high = slider.min, slider.max
		slider:set(default[1], default[2])
		slider.callback = options.callback -- added last so the default doesn't call it
		addoption(self, options, slider)
		return slider
	end
end

-- scrolls text that's too long to its end, then fades back to the start and repeats
-- mover holds the text, getoverflow returns how many pixels don't fit and fade(isshown, info) fades the text
-- returns a function that starts over, or stops when called with false
local function createmarquee(mover, getoverflow, fade)
	local thread, tween = nil, nil
	local isfaded = false

	local function slide(x, info)
		tween = animate(mover, info, { Position = UDim2.new(UDim.new(0, x), mover.Position.Y) })
	end

	local function run()
		task.wait(scrollwait)
		while mover:IsDescendantOf(game) do
			local overflow = getoverflow()
			if overflow <= 0 then
				break
			end

			local duration = overflow / scrollspeed
			slide(-overflow, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
			task.wait(duration + scrollwait)

			isfaded = true
			local info = TweenInfo.new(scrollfade)
			fade(false, info)
			task.wait(scrollfade)
			slide(0, snaptween)
			fade(true, info)
			task.wait(scrollfade)
			isfaded = false
			task.wait(scrollwait)
		end
		thread = nil
	end

	return function(isrunning)
		if thread then
			task.cancel(thread)
			thread = nil
		end
		if tween then
			tween:Cancel()
			tween = nil
		end
		if isfaded then
			isfaded = false
			fade(true, snaptween)
		end
		if isrunning then
			thread = task.spawn(run)
		end
	end
end

-- a label that scrolls when its text is too long, returns the label and a function that changes the text
local function createscrolllabel(parent, position, size)
	local clip = create("Frame", {
		Name = "clip",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = position,
		Size = size,
		Parent = parent,
	})
	local label = createlabel(clip, "", "text")
	label.Name = "value"
	local stroke = label.UIStroke -- unloading takes it off the label while it can still be scrolling

	local setscrolling = createmarquee(label, function()
		return label.TextBounds.X - clip.AbsoluteSize.X
	end, function(isshown, info)
		animate(label, info, { TextTransparency = isshown and 0 or 1 })
		animate(stroke, info, { Transparency = isshown and 0.2 or 1 })
	end)

	return label,
		function(text)
			if text == label.Text then
				return
			end
			setscrolling(false)
			label.Position = UDim2.fromOffset(0, -1)
			label.Text = text
			setscrolling(true)
		end
end

-- a name with an empty box under it
local function createfieldframe(section, name, height)
	local row = createrow(section, name, rowheight + height + fieldgap)
	local label = createlabel(row, name, "textdim")
	label.Position = UDim2.fromOffset(0, -1)
	label.Size = UDim2.new(1, 0, 0, rowheight)

	local frame = create("Frame", {
		Name = "field",
		Active = true,
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, rowheight),
		Size = UDim2.new(1, 0, 0, height),
		Parent = row,
	})
	return frame, label
end

-- a name with a bordered box under it
local function createfield(section, name, height)
	local frame, label = createfieldframe(section, name, height)
	local border = createlayer(frame, "border", 1)
	local surface = createlayer(border, "control", 1)

	local function light(islit)
		paint(border, "BackgroundColor3", islit and "accent" or "border", hovertween)
		fadetext(label, islit and "text" or "textdim")
	end

	return frame, surface, light
end

-- shows the items of a choice in parent, as rows that scroll
function choiceclass:show(parent)
	local choice = self
	local scroll = create("ScrollingFrame", {
		Name = "items",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollBarImageColor3 = "accent",
		ScrollBarThickness = 1,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.fromScale(1, 1),
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		Parent = parent,
	})

	-- the rows glide to where it's scrolled to and always stop with a whole one at the top
	-- they move against the scrolling to do that, and the edges fade while a row is only partly inside
	local rowholder = create("Frame", {
		Name = "rows",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = scroll,
	})
	local fades = {}
	for index, place in { 0, 1 } do
		fades[index] = create("Frame", {
			Name = "fade",
			AnchorPoint = Vector2.new(0, place),
			BackgroundColor3 = "rowdark",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -1, 0, rowheight), -- the scroll bar stays visible
			ZIndex = 2,
			Parent = parent,
		})
		create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(place, 1 - place),
			Parent = fades[index],
		})
	end

	local shown, gliding = 0, nil -- how far the rows are scrolled, and the connection that moves them
	local function placerows(goal)
		rowholder.Position = UDim2.fromOffset(0, scroll.CanvasPosition.Y - math.round(shown))
		local transparency = 1 - math.min(math.abs(goal - shown) / (rowheight / 2), 1)
		for _, fade in fades do
			fade.BackgroundTransparency = transparency
		end
	end
	local function getgoal()
		return math.round(scroll.CanvasPosition.Y / rowheight) * rowheight
	end
	local function glide(passed)
		local goal = getgoal()
		shown = goal + (shown - goal) * math.exp(-glidespeed * passed)
		if math.abs(goal - shown) < 0.5 then
			shown = goal
			disconnect(gliding)
			gliding = nil
		end
		placerows(goal)
	end
	local function follow()
		local goal = getgoal()
		if goal ~= shown and not gliding then
			gliding = connect(runservice.RenderStepped, glide)
		end
		placerows(goal)
	end
	local function fitrows()
		local height = math.max(math.floor(parent.AbsoluteSize.Y / rowheight), 1) * rowheight
		scroll.Size = UDim2.new(1, 0, 0, height)
		fades[2].Position = UDim2.fromOffset(0, height)
		follow()
	end
	connect(scroll:GetPropertyChangedSignal("CanvasPosition"), follow)
	connect(parent:GetPropertyChangedSignal("AbsoluteSize"), fitrows)
	fitrows()

	function choice.createrow()
		local frame = create("Frame", {
			Name = "item",
			Active = true,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, rowheight),
			Parent = rowholder,
		})
		local label = createlabel(frame, "", "textdim")
		label.Position = UDim2.fromOffset(fieldpadding + 2, -1)
		label.Size = UDim2.new(1, -fieldpadding * 2 - 2, 1, 0)
		label.TextTruncate = Enum.TextTruncate.AtEnd

		-- an accent line on the left of the selected item
		local mark = create("Frame", {
			Name = "mark",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = "accent",
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(1, 0),
			Parent = frame,
		})

		local row = { frame = frame, label = label, mark = mark, islit = false }
		listenpress(choice.window, frame, function(ishovered)
			row.hovered = ishovered
			if not row.isleaving then
				updaterow(choice, row, hovertween)
			end
		end, function()
			if row.isleaving then
				return
			end
			pickitem(choice, row.item)
			if choice.onpick then
				choice.onpick()
			end
		end)
		return row
	end

	choice.scroll = scroll
	layoutrows(choice, snaptween)
end

-- the items of a list or dropdown, onpick runs when one is pressed
local function createchoice(window, multi, onpick)
	return setmetatable({
		window = window,
		items = {},
		rows = {}, -- in the same order as the items
		spares = {}, -- hidden rows that can be used again
		multi = multi == true,
		value = multi and {} or nil,
		onpick = onpick,
	}, choiceclass)
end

-- the space for a list in a popup, inside of its outline
local function createholder(popup)
	return create("Frame", {
		Name = "holder",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		Parent = popup.content,
	})
end

-- a list of choices that opens under a row when it's right clicked
-- canopen can return false to keep it closed, returns the popup and the list
local function createmenu(window, row, items, update, canopen)
	local popup, choice
	popup = createemptypopup(window, row, #items * rowheight + 4, update, function()
		choice:show(createholder(popup))
	end)
	popup.isdropdown = true
	popup.width = menuwidth

	choice = createchoice(window, false, function()
		closepopupsoon(popup)
	end)
	choice:setitems(items)

	connect(row.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton2 or iscovered(window, row, input.Position) then
			return
		end
		if not canopen or canopen() then
			togglepopup(popup)
		end
	end)
	return popup, choice
end

-- puts the rows under each other again, for scripts that hide or add rows themselves
function sectionclass:layout()
	layoutsection(self)
end

-- makes the section as tall as the page, with the field that was added last taking up what's left
function sectionclass:fillpage(frame)
	local row = frame.Parent
	self.isfilled = true
	self.frame.Size = UDim2.fromScale(1, 1)
	row.Size = UDim2.new(1, -self.left - self.right, 1, -row.Position.Y.Offset - self.bottom)
	frame.Size = UDim2.new(1, 0, 1, -rowheight - fieldgap)
end

-- a scrolling box of items, options are name, items, default, rows, multi and callback
function sectionclass:list(options)
	local rows = options.rows or listrows
	local frame, surface = createfield(self, options.name, rows * rowheight + 4)
	self.window.pressables[#self.window.pressables + 1] = frame

	if options.fill then
		self:fillpage(frame)
	end

	paint(surface, "BackgroundColor3", "rowdark")
	local list = createchoice(self.window, options.multi)
	list.items = table.clone(options.items or {})
	list:show(surface)
	list:set(options.default)
	list.callback = options.callback -- added last so the default doesn't call it
	addoption(self, options, list)
	return list
end

-- a box that unrolls a list of items, options are name, items, default, multi and callback
function sectionclass:dropdown(options)
	local window = self.window
	local frame, surface, light = createfield(self, options.name, fieldheight)
	addshade(surface)

	local valuelabel, setvalue =
		createscrolllabel(surface, UDim2.fromOffset(fieldpadding, 0), UDim2.new(1, -fieldpadding * 2 - 12, 1, 0))

	-- a plus that turns into a minus while the dropdown is open
	local function createline(width, height)
		return create("Frame", {
			Name = "line",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = "textdim",
			BorderSizePixel = 0,
			Position = UDim2.new(1, -9.5, 0, 8.5),
			Size = UDim2.fromOffset(width, height),
			Parent = surface,
		})
	end
	local minus, plus = createline(7, 1), createline(1, 7)

	local popup, dropdown
	popup = createpopup(window, frame, 0, function(islit, isopen)
		light(islit)
		local color = isopen and "accent" or islit and "text" or "textdim"
		paint(minus, "BackgroundColor3", color, hovertween)
		paint(plus, "BackgroundColor3", color, hovertween)
		if popup.isminus ~= isopen then
			popup.isminus = isopen
			animate(plus, slidetween, { Size = UDim2.fromOffset(1, isopen and 0 or 7) })
		end
	end, function()
		dropdown:show(createholder(popup))
	end)
	popup.isdropdown, popup.isminus = true, false

	dropdown = createchoice(window, options.multi, function()
		if options.multi then
			return -- stays open to pick more
		end

		closepopupsoon(popup)
	end)

	function dropdown.onselect()
		local values = dropdown.value
		if not dropdown.multi then
			values = { dropdown.value }
		end

		local names = {}
		for index, value in values do
			names[index] = tostring(value)
		end
		setvalue(#names > 0 and table.concat(names, ", ") or "none")
		paint(valuelabel, "TextColor3", #names > 0 and "text" or "textdim")
	end
	function dropdown.onresize()
		resizepopup(popup, math.clamp(#dropdown.items, 1, dropdownrows) * rowheight + 4)
	end

	dropdown:setitems(options.items or {})
	dropdown:set(options.default)
	dropdown.onselect()
	dropdown.callback = options.callback -- added last so the default doesn't call it
	addoption(self, options, dropdown)
	return dropdown
end

local labelclass = {}
labelclass.__index = labelclass

-- adds a line of text, label:set(text) changes it
function sectionclass:label(options)
	local text = type(options) == "table" and options.name or tostring(options)
	local row = createrow(self, "label", rowheight)
	local textarea = create("Frame", { -- gets smaller when there are swatches next to it
		Name = "text",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = row,
	})
	local label, settext = createscrolllabel(textarea, UDim2.new(), UDim2.fromScale(1, 1))
	paint(label, "TextColor3", "textdim")
	settext(text)
	return setmetatable({ name = text, settext = settext, section = self, holder = row, row = textarea }, labelclass)
end

function labelclass:set(text)
	self.settext(text)
end

-- pressing cover types in the text box, and holding and dragging selects a part of the text
-- pressing twice selects a word and three times the line, on phones a word is selected by holding it
-- getindex returns which letter is at a position, onhover is the same as for makepressable
function sectionclass:makeselectable(cover, box, getindex, onhover)
	local holdtime, repeattime = 0.4, 0.35
	local presses, lasttime, lastplace = 0, 0, Vector2.zero

	-- the first letter of the part around a position that doesn't have any of the stops, and the one after it
	local function getpart(index, stops)
		local text = box.Text
		local first, last = index, index
		while first > 1 and not string.find(string.sub(text, first - 1, first - 1), stops) do
			first = first - 1
		end
		while last <= #text and not string.find(string.sub(text, last, last), stops) do
			last = last + 1
		end
		return first, last
	end

	local function start(input, count)
		-- waits until the press is over, because pressing outside a text box ends typing
		task.defer(function()
			box:CaptureFocus()
			local first = getindex(input.Position)
			local last = first
			if count == 2 then
				first, last = getpart(first, "[^%w_\128-\255]")
			elseif count == 3 then
				first, last = getpart(first, "\n")
			end

			local oldfrom, oldto
			local function select(position)
				local index = getindex(position)
				local from, to = first, math.max(last, index)
				if index < first then
					from, to = last, index
				end
				if from ~= oldfrom or to ~= oldto then
					oldfrom, oldto = from, to
					box.CursorPosition = to
					box.SelectionStart = from ~= to and from or -1
				end
			end
			select(input.Position)
			if input.UserInputState ~= Enum.UserInputState.End then
				startdrag(input, select, function() end)
			end
		end)
	end

	makepressable(self.window, cover, onhover, function(input)
		local place = Vector2.new(input.Position.X, input.Position.Y)
		local isagain = os.clock() - lasttime < repeattime and (place - lastplace).Magnitude < 6
		presses = isagain and presses % 3 + 1 or 1
		lasttime, lastplace = os.clock(), place

		if input.UserInputType ~= Enum.UserInputType.Touch then
			start(input, presses)
			return
		end

		-- a finger can also be scrolling
		local count = presses
		task.spawn(function()
			local began = os.clock()
			while os.clock() - began < holdtime do
				task.wait()
				if (Vector2.new(input.Position.X, input.Position.Y) - place).Magnitude > 10 then
					return
				elseif input.UserInputState == Enum.UserInputState.End then
					start(input, count)
					return
				end
			end
			start(input, 2)
		end)
	end, true)
end

-- draws a text box's text letter by letter, so typed letters rise in, deleted ones fall out
-- and the caret glides, returns a function that fades the caret in or out
-- and one that finds the letter at a position on the screen
local function createtyping(parent, box, placeholder)
	local clip = create("Frame", {
		Name = "typing",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(fieldpadding, 0),
		Size = UDim2.new(1, -fieldpadding * 2, 1, 0),
		Parent = parent,
	})
	-- the real text box only takes the input, it's below the visible part
	box.Position = UDim2.fromScale(0, 2)
	box.Parent = clip

	local hint = createlabel(clip, placeholder, "textdim")
	hint.Name = "placeholder"
	hint.Position = UDim2.fromOffset(0, -1)
	hint.TextTruncate = Enum.TextTruncate.AtEnd

	-- everything that moves when the text is too long to fit
	local line = create("Frame", {
		Name = "line",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = clip,
	})
	local selection = create("Frame", {
		Name = "selection",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = "accent",
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(0, caretheight + 2),
		Parent = line,
	})
	local caret = create("Frame", {
		Name = "caret",
		BackgroundColor3 = "accent",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0.5, -caretheight / 2),
		Size = UDim2.fromOffset(1, caretheight),
		ZIndex = 3,
		Parent = line,
	})

	local function createletter(name, text)
		return create("TextLabel", {
			Name = name,
			BackgroundTransparency = 1,
			FontFace = library.font,
			Size = UDim2.fromScale(1, 1),
			Text = text,
			TextColor3 = "text",
			TextSize = textsize,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 2,
			Parent = line,
		})
	end

	-- the bar at the end is there because spaces at the end of a text aren't measured
	local ruler = createletter("ruler", "|")
	local function measure(text)
		ruler.Text = "|"
		local barwidth = ruler.TextBounds.X
		ruler.Text = text .. "|"
		return ruler.TextBounds.X - barwidth
	end

	local letters = {} -- text, label, x and first, the position of its first byte
	local shown, width, scroll = "", 0, 0
	local isfocused = false

	local setscrolling = createmarquee(line, function()
		return width - clip.AbsoluteSize.X
	end, function(isshown, info)
		for _, letter in letters do
			animate(letter.label, info, { TextTransparency = isshown and 0 or 1 })
		end
	end)

	local function getx(position)
		for _, letter in letters do
			if letter.first >= position then
				return letter.x
			end
		end
		return width
	end

	local function updatecaret()
		local position = box.CursorPosition
		local x = position > 0 and getx(position) or width
		local start = box.SelectionStart
		local startx = isfocused and start > 0 and position > 0 and getx(start) or x

		animate(caret, lettertween, { Position = UDim2.new(0, x, 0.5, -caretheight / 2) })
		selection.Position = UDim2.new(0, math.min(x, startx), 0.5, 0)
		selection.Size = UDim2.fromOffset(math.abs(x - startx), caretheight + 2)

		-- solid while typing, it only blinks after a moment
		if isfocused then
			caret.BackgroundTransparency = 0
			animate(caret, blinktween, { BackgroundTransparency = 1 })
		end

		-- keeps the caret in view, and shows the start again when typing ends
		local space = clip.AbsoluteSize.X - 1
		scroll = isfocused and math.clamp(scroll, math.max(x - space, 0), x) or 0
		scroll = math.min(scroll, math.max(width - space, 0))
		setscrolling(false)
		animate(line, lettertween, { Position = UDim2.fromOffset(-scroll, 0) })
		setscrolling(not isfocused)
	end

	local function updatetext()
		local text = box.Text
		if text == shown then
			return
		end
		shown = text

		local new = {}
		for first, last in utf8.graphemes(text) do
			new[#new + 1] = { text = string.sub(text, first, last), first = first }
		end

		-- letters before and after the change keep their labels
		local before, after = 0, 0
		local limit = math.min(#letters, #new)
		while before < limit and letters[before + 1].text == new[before + 1].text do
			before = before + 1
		end
		while after < limit - before and letters[#letters - after].text == new[#new - after].text do
			after = after + 1
		end

		for index = before + 1, #letters - after do
			local label = letters[index].label
			local tween = animate(label, lettertween, {
				Position = UDim2.fromOffset(letters[index].x, letterdrop - 1),
				TextTransparency = 1,
			})
			tween.Completed:Once(function()
				library.forget(label)
				label:Destroy()
			end)
		end

		for index, letter in new do
			local old = nil
			if index <= before then
				old = letters[index]
			elseif index > #new - after then
				old = letters[#letters - (#new - index)]
			end

			letter.x = index <= before and old.x or measure(string.sub(text, 1, letter.first - 1))
			letter.label = old and old.label
			if not old then
				letter.label = createletter("letter", letter.text)
				letter.label.Position = UDim2.fromOffset(letter.x, letterdrop - 1)
			end
			if index > before then
				animate(letter.label, lettertween, {
					Position = UDim2.fromOffset(letter.x, -1),
					TextTransparency = 0,
				})
			end
		end

		letters = new
		width = measure(text)
		animate(hint, lettertween, {
			Position = UDim2.fromOffset(text == "" and 0 or letterdrop, -1),
			TextTransparency = text == "" and 0 or 1,
		})
		animate(hint.UIStroke, lettertween, { Transparency = text == "" and 0.2 or 1 })
		updatecaret()
	end

	connect(box:GetPropertyChangedSignal("Text"), updatetext)
	connect(box:GetPropertyChangedSignal("CursorPosition"), updatecaret)
	connect(box:GetPropertyChangedSignal("SelectionStart"), updatecaret)

	return function(focused)
		isfocused = focused
		updatecaret()
		if not focused then
			animate(caret, hovertween, { BackgroundTransparency = 1 })
		end
	end, function(position)
		local x = position.X - line.AbsolutePosition.X
		for index, letter in letters do
			local after = letters[index + 1]
			if x < (letter.x + (after and after.x or width)) / 2 then
				return letter.first
			end
		end
		return #shown + 1
	end
end

-- a box to type in, options are name, default, placeholder and callback
-- the callback runs when typing ends, with enter or by clicking somewhere else
function sectionclass:textfield(options)
	local frame, surface, light = createfield(self, options.name, fieldheight)
	addshade(surface)

	local box = create("TextBox", {
		Name = "text",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = library.font,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = textsize,
		TextTransparency = 1,
	})
	local focuscaret, getindex = createtyping(surface, box, options.placeholder or "")

	-- covers the text box, which would change the cursor
	local cover = create("Frame", {
		Name = "cover",
		Active = true,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Parent = frame,
	})

	local field = setmetatable({ box = box, value = "" }, fieldclass)
	local ishovered, isfocused = false, false

	local function update()
		light(ishovered or isfocused)
	end

	self:makeselectable(cover, box, getindex, function(hovered)
		ishovered = hovered
		update()
	end)
	connect(box.Focused, function()
		isfocused = true
		update()
		focuscaret(true)
	end)
	connect(box.FocusLost, function()
		isfocused = false
		update()
		focuscaret(false)
		field:set(box.Text)
	end)

	field:set(options.default or "")
	field.callback = options.callback -- added last so the default doesn't call it
	addoption(self, options, field)
	return field
end

local hotkeymodes = { "hold", "toggle", "always" }
local hotkeys = {}
local listening -- the hotkey that's waiting for a key
local hotkeyhooks = {} -- functions that run when a hotkey changes

local hotkeyclass = {}
hotkeyclass.__index = hotkeyclass

local shortwords = { left = "l", right = "r", control = "ctrl", page = "pg" }

local function getkeyname(key)
	if not key then
		return "none"
	end

	local button = string.match(key.Name, "^MouseButton(%d)$")
	if button then
		return "mouse " .. button
	end
	-- letters, numbers and symbols have the character as their value
	if key.Value > 32 and key.Value < 127 then
		return string.char(key.Value)
	end
	local name = string.lower((string.gsub(key.Name, "(%l)(%u)", "%1 %2")))
	return (string.gsub(name, "%a+", shortwords))
end

-- the box fills with the accent color while the hotkey is active, like a toggle
local function updatehotkey(hotkey)
	local islistening = listening == hotkey
	local isopen = ispopupopen(hotkey.menu)
	local islit = hotkey.hovered or islistening or isopen

	hotkey.keylabel.Text = islistening and "..." or getkeyname(hotkey.key)
	paint(hotkey.border, "BackgroundColor3", (islit or hotkey.active) and "accent" or "border", hovertween)
	paint(hotkey.surface, "BackgroundColor3", hotkey.active and "accent" or "control", filltween)
	fadetext(hotkey.keylabel, (islit or hotkey.active) and "text" or "textdim")
	if hotkey.label then
		fadetext(hotkey.label, (islit or hotkey.active) and "text" or "textdim")
	end

	-- the dots pulse while it waits for a key
	if islistening and not hotkey.pulse then
		hotkey.pulse = animate(hotkey.keylabel, blinktween, { TextTransparency = 0.7 })
	elseif hotkey.pulse and not islistening then
		hotkey.pulse:Cancel()
		hotkey.pulse = nil
		hotkey.keylabel.TextTransparency = 0
	end

	for _, hook in hotkeyhooks do
		hook()
	end
end

local function setactive(hotkey, isactive)
	if isactive == hotkey.active then
		return
	end

	-- a toggle's hotkey presses the toggle, which calls sync
	if hotkey.toggle then
		hotkey.toggle:set(isactive)
		return
	end

	hotkey.active = isactive
	updatehotkey(hotkey)
	if hotkey.callback then
		task.spawn(hotkey.callback, isactive)
	end
end

function hotkeyclass:sync(isactive)
	self.active = isactive
	updatehotkey(self)
end

local function stoplistening()
	local hotkey = listening
	if hotkey then
		listening = nil
		updatehotkey(hotkey)
	end
end

-- key is a keycode, a mouse button or nil for none, mode is "hold", "toggle" or "always"
-- leaving one out keeps it how it is, use false to remove the key
function hotkeyclass:set(key, mode)
	if mode and not table.find(hotkeymodes, mode) then
		error('hotkey mode must be "hold", "toggle" or "always"', 2)
	end

	if self.keyonly then
		if key then
			self.key = key
			updatehotkey(self)
			if self.callback then
				task.spawn(self.callback, key)
			end
		end
		return
	end

	local isnewmode = mode ~= nil and mode ~= self.mode
	if key ~= nil then
		self.key = key or nil
	end
	if mode then
		self.mode = mode
		self.menuchoice:set(mode)
	end

	-- picking another key keeps it on, removing the key or changing the mode doesn't
	if self.mode == "always" then
		setactive(self, true)
	elseif isnewmode or (key == false and not self.toggle) then
		setactive(self, false)
	end
	updatehotkey(self)
end

function hotkeyclass:getsaved()
	return { key = self.key and self.key.Name, mode = self.mode }
end

function hotkeyclass:setsaved(saved)
	local key = false
	if saved.key then
		local list = string.find(saved.key, "^MouseButton") and Enum.UserInputType or Enum.KeyCode
		key = list[saved.key]
	end
	if self.toggle and table.find(hotkeymodes, saved.mode) then
		self.mode = saved.mode -- the toggle saves if it's on itself, so the new mode shouldn't change that
	end
	self:set(key, saved.mode)
end

-- the key or mouse button an input is from, the left button can't be a hotkey because it presses everything
local function getkey(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		return input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or nil
	end
	if
		input.UserInputType == Enum.UserInputType.MouseButton2
		or input.UserInputType == Enum.UserInputType.MouseButton3
	then
		return input.UserInputType
	end
	return nil
end

local function bindkey(hotkey, key)
	-- a frame later, so the same press doesn't also use the hotkey or hide the ui
	task.delay(0, function()
		if listening ~= hotkey then
			return
		end
		listening = nil

		if hotkey.keyonly then
			local iskey = key and key.EnumType == Enum.KeyCode
			if iskey and key ~= Enum.KeyCode.Backspace and key ~= Enum.KeyCode.Escape then
				hotkey:set(key)
			end
		elseif key == Enum.KeyCode.Backspace then
			hotkey:set(false)
		elseif key and key ~= Enum.KeyCode.Escape and key ~= library.togglekey then
			hotkey:set(key)
		end
		updatehotkey(hotkey)
	end)
end

connect(userinputservice.InputBegan, function(input, isused)
	local key = getkey(input)
	if listening then
		if key or ispressed(input) then
			bindkey(listening, key)
		end
		return
	end

	-- clicks on guis don't count, and neither does typing
	local ismouse = input.UserInputType ~= Enum.UserInputType.Keyboard
	local issearch = library.issearchkey and library.issearchkey(input)
	if not key or issearch or library.ismenuopen or (ismouse and isused) or userinputservice:GetFocusedTextBox() then
		return
	end

	for _, hotkey in hotkeys do
		if hotkey.key == key and hotkey.mode ~= "always" then
			setactive(hotkey, hotkey.mode == "hold" or not hotkey.active)
		end
	end
end)

connect(userinputservice.InputEnded, function(input)
	local key = getkey(input)
	for _, hotkey in hotkeys do
		if key and hotkey.key == key and hotkey.mode == "hold" then
			setactive(hotkey, false)
		end
	end
end)

-- the release isn't seen while another program is in front
connect(userinputservice.WindowFocusReleased, function()
	for _, hotkey in hotkeys do
		if hotkey.mode == "hold" then
			setactive(hotkey, false)
		end
	end
end)

-- adds the box with the key to the right of area, pressing area picks a key and right clicking it a mode
-- options are default, mode and callback, link has the label or toggle that goes with it
local function createhotkey(section, area, options, link)
	local window = section.window
	local box = create("Frame", {
		Name = "key",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		Position = UDim2.new(1, 0, 0, (rowheight - keyheight) / 2),
		Size = UDim2.fromOffset(keyheight, keyheight),
		Parent = area,
	})
	local border = createlayer(box, "border", 1)
	local surface = createlayer(border, "control", 1)
	addshade(surface)

	local keylabel = createlabel(surface, "", "textdim")
	keylabel.Name = "value"
	keylabel.Position = UDim2.fromOffset(0, -1)
	keylabel.TextSize = valuetextsize
	keylabel.TextXAlignment = Enum.TextXAlignment.Center

	local toggle = link.toggle

	-- the box is as wide as the name of the key needs
	local boxwidth
	local function resize()
		local width = math.max(math.ceil(keylabel.TextBounds.X) + 12, keyheight + 4)
		if width == boxwidth then
			return
		end
		boxwidth = width
		animate(box, slidertween, { Size = UDim2.fromOffset(width, keyheight) })
		if toggle then
			area.Size = UDim2.fromOffset(width, rowheight)
			layouttoggle(toggle)
		end
	end
	library.onbounds(keylabel, resize)

	local hotkey = setmetatable({
		window = window,
		name = options.name,
		mode = options.mode or "toggle",
		active = toggle ~= nil and toggle.value,
		hovered = false,
		toggle = toggle,
		keyonly = options.keyonly == true,
		label = link.label,
		border = border,
		surface = surface,
		keylabel = keylabel,
		resize = resize,
	}, hotkeyclass)

	hotkey.menu, hotkey.menuchoice = createmenu(window, area, hotkeymodes, function()
		updatehotkey(hotkey)
	end, function()
		return listening == nil and not hotkey.keyonly -- the right button is being picked as the key
	end)

	makepressable(window, area, function(ishovered)
		hotkey.hovered = ishovered
		updatehotkey(hotkey)
	end, function()
		closepopup(window)
		-- a frame later, so this press isn't taken as the key
		task.delay(0, function()
			if listening ~= hotkey and library.open then
				stoplistening()
				listening = hotkey
				updatehotkey(hotkey)
			end
		end)
	end)

	if not hotkey.keyonly then
		hotkeys[#hotkeys + 1] = hotkey
	end
	hotkey:set(options.default, hotkey.mode)
	resize()

	-- added last so the default doesn't call it
	hotkey.callback = options.callback
	function hotkey.menuchoice.callback(mode)
		if mode ~= hotkey.mode then
			hotkey:set(nil, mode)
		end
	end
	return hotkey
end

-- roblox doesn't tell when text gets wider because its font finished loading, so this checks for a while
task.spawn(function()
	for _ = 1, 40 do
		task.wait(0.5)
		for _, hotkey in hotkeys do
			hotkey.resize()
		end
	end
end)

-- a key that turns something on and off, press it to pick a key and right click it to pick a mode
-- options are name, default, mode and callback, which gets if the hotkey is active
-- with keyonly = true it only picks a key, and the callback gets that key when it changes
function sectionclass:hotkey(options)
	if self.ispopup then
		error("a hotkey can't be inside a settings popup", 2)
	end

	local row = createrow(self, options.name, rowheight)
	row.Active = true
	local label = createlabel(row, options.name, "textdim")
	label.Position = UDim2.fromOffset(0, -1)

	local hotkey = createhotkey(self, row, options, { label = label })
	addoption(self, options, hotkey)
	return hotkey
end

-- adds a key to the right of the toggle that turns it on and off, options are default and mode
function toggleclass:hotkey(options)
	local section = self.section
	if section.ispopup then
		error("a toggle in a settings popup can't have a hotkey", 2)
	end
	if self.linkedhotkey then
		error("this toggle already has a hotkey", 2)
	end

	self.keyholder = create("Frame", {
		Name = "hotkey",
		Active = true,
		BackgroundTransparency = 1,
		Parent = self.holder,
	})

	options = options or {}
	local keyoptions = { name = self.name, default = options.default, mode = options.mode }
	local hotkey = createhotkey(section, self.keyholder, keyoptions, { toggle = self })
	self.linkedhotkey = hotkey
	hotkey:sync(self.value)
	addoption(section, { name = self.name .. "/hotkey", save = options.save }, hotkey)
	return hotkey
end

do
	-- a checkerboard that shows through see-through colors
	local function createchecker(parent, width, height, cellsize)
		paint(parent, "BackgroundColor3", "checkerlight")

		for y = 0, height - 1, cellsize do
			for x = (y / cellsize) % 2 * cellsize, width - 1, cellsize * 2 do
				create("Frame", {
					Name = "cell",
					BackgroundColor3 = "checkerdark",
					BorderSizePixel = 0,
					Position = UDim2.fromOffset(x, y),
					Size = UDim2.fromOffset(math.min(cellsize, width - x), math.min(cellsize, height - y)),
					Parent = parent,
				})
			end
		end
	end

	-- a bordered part of a color picker that calls move(x, y) from 0 to 1 while it's dragged
	local function createpickerarea(picker, name, x, y, width, height, move)
		local frame = create("Frame", {
			Name = name,
			Active = true,
			BackgroundColor3 = "outline",
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, height),
			Parent = picker.popup.content,
		})
		local area = createlayer(createlayer(frame, "border", 1), "shine", 1) -- gets its own color later

		local function ignore() end -- nothing lights up on hover, and nothing happens on release
		makepressable(picker.window, frame, ignore, function(input)
			startdrag(input, function(position)
				move(getfraction(area, position))
			end, ignore)
		end, true)

		return area
	end

	-- a frame that covers all of its parent and fades out in one direction
	local function createfade(parent, color, rotation, from, to)
		local fade = create("Frame", {
			Name = "fade",
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Parent = parent,
		})
		create("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new(from, to),
			Parent = fade,
		})
		return fade
	end

	-- a white mark with a dark outline
	local function createmarker(parent, size)
		local marker = create("Frame", {
			Name = "marker",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = "outline",
			BorderSizePixel = 0,
			Size = size,
			ZIndex = 2,
			Parent = parent,
		})
		createlayer(marker, "shine", 1)
		return marker
	end

	local copiedcolor -- shared by every color picker, so a color can be pasted into another one

	-- adds a swatch to the right of area that opens a color picker, the label lights up with it
	local function createpicker(section, area, options, label)
		-- looks like a filled toggle, with a checkerboard under the color
		local box = create("Frame", {
			Name = "swatch",
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = "outline",
			BorderSizePixel = 0,
			Position = UDim2.new(1, 0, 0, (rowheight - boxsize) / 2),
			Size = UDim2.fromOffset(swatchwidth, boxsize),
			Parent = area,
		})
		local checker = createlayer(box, "checkerlight", 1)
		local swatch = createlayer(checker, "shine", 0) -- shows the picked color
		swatch.ZIndex = 2
		addshade(swatch)

		-- a square for saturation and brightness, hue on its right and alpha below both
		local width = popupwidth - pickerpadding * 2
		local squaresize = width - pickerpadding - pickerbarsize
		local alphatop = pickerpadding * 2 + squaresize

		local picker = setmetatable({
			window = section.window,
			hue = 0,
			alpha = 1,
			swatch = swatch,
			addchecker = function()
				createchecker(checker, swatchwidth - 2, boxsize - 2, 3)
			end,
		}, pickerclass)
		local hasalpha = options.alpha ~= false
		local height = hasalpha and alphatop + pickerbarsize + pickerpadding or alphatop
		local menu, menuchoice
		local function update()
			if not label then
				return
			end
			local islit = picker.popup.hovered or ispopupopen(picker.popup) or menu and ispopupopen(menu)
			fadetext(label, islit and "text" or "textdim")
		end
		picker.popup = createpopup(section.window, area, height, update, function()
			picker.square = createpickerarea(
				picker,
				"square",
				pickerpadding,
				pickerpadding,
				squaresize,
				squaresize,
				function(x, y)
					setpicker(picker, picker.hue, x, 1 - y, picker.alpha)
				end
			)
			createfade(picker.square, Color3.new(1, 1, 1), 0, 0, 1)
			createfade(picker.square, Color3.new(0, 0, 0), 90, 1, 0)
			picker.squaremarker = createmarker(picker.square, UDim2.fromOffset(6, 6))

			local huearea = createpickerarea(
				picker,
				"hue",
				pickerpadding * 2 + squaresize,
				pickerpadding,
				pickerbarsize,
				squaresize,
				function(_, y)
					setpicker(picker, y, picker.saturation, picker.brightness, picker.alpha)
				end
			)
			local hues = {}
			for step = 0, 6 do
				hues[step + 1] = ColorSequenceKeypoint.new(step / 6, Color3.fromHSV(step / 6, 1, 1))
			end
			huearea.BackgroundColor3 = Color3.new(1, 1, 1)
			create("UIGradient", { Color = ColorSequence.new(hues), Rotation = 90, Parent = huearea })
			picker.huemarker = createmarker(huearea, UDim2.new(1, 2, 0, 4))

			if hasalpha then
				local alphaarea = createpickerarea(
					picker,
					"alpha",
					pickerpadding,
					alphatop,
					width,
					pickerbarsize,
					function(x)
						setpicker(picker, picker.hue, picker.saturation, picker.brightness, x)
					end
				)
				createchecker(alphaarea, width - 4, pickerbarsize - 4, 5)
				picker.alphafill = createfade(alphaarea, Color3.new(1, 1, 1), 0, 1, 0)
				picker.alphamarker = createmarker(alphaarea, UDim2.new(0, 4, 1, 2))
			end
			updatepicker(picker)
		end)

		menu, menuchoice = createmenu(section.window, area, { "copy color", "paste color" }, update)
		function menuchoice.callback(item)
			if item == "copy color" then
				copiedcolor = { color = picker.color, alpha = picker.alpha }
				if setclipboard then
					setclipboard("#" .. picker.color:ToHex())
				end
			elseif item == "paste color" and copiedcolor then
				picker:set(copiedcolor.color, hasalpha and copiedcolor.alpha or 1)
			end
			menuchoice:set(nil) -- so the same one can be picked again
		end

		picker:set(options.default or Color3.new(1, 1, 1), hasalpha and options.alpha or 1)
		picker.callback = options.callback -- added last so the default doesn't call it
		addoption(section, options, picker)
		return picker
	end

	-- adds a color swatch that opens a color picker, right clicking it can copy and paste the color
	-- options are name, default, alpha and callback, which gets the color and alpha
	-- alpha = false leaves out the alpha bar
	function sectionclass:colorpicker(options)
		local row = createrow(self, options.name, rowheight)
		row.Active = true

		local label = createlabel(row, options.name, "textdim")
		label.Position = UDim2.fromOffset(0, -1)
		label.Size = UDim2.new(1, -swatchwidth - 6, 1, 0)
		return createpicker(self, row, options, label)
	end

	-- adds a color swatch to the right of the toggle, in the same row, and it can have more than one
	-- labels can have them too
	-- the options are the same as for a section's color picker, the name is only used in configs
	function toggleclass:colorpicker(options)
		local section = self.section
		local area = create("Frame", {
			Name = "color",
			Active = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(swatchwidth, rowheight),
			Parent = self.holder,
		})
		self.swatches = self.swatches or {}
		self.swatches[#self.swatches + 1] = area
		layouttoggle(self)

		local pickeroptions = table.clone(options or {})
		pickeroptions.name = self.name .. "/" .. (pickeroptions.name or "color")
		return createpicker(section, area, pickeroptions)
	end
	labelclass.colorpicker = toggleclass.colorpicker
end

local buttonclass = {}
buttonclass.__index = buttonclass

-- changes the text on the button
function buttonclass:set(text)
	self.name = text
	self.label.Text = text
end

function buttonclass:press()
	paint(self.surface, "BackgroundColor3", "accent")
	paint(self.surface, "BackgroundColor3", "raised", filltween)

	if self.callback then
		task.spawn(self.callback)
	end
end

local function createbutton(window, row, options, index, count)
	local frame = create("Frame", {
		Name = options.name,
		Active = true,
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		-- every button is as wide as the others, with a gap between them
		Position = UDim2.new((index - 1) / count, (index - 1) * buttongap / count, 0, buttongap / 2),
		Size = UDim2.new(1 / count, -(count - 1) * buttongap / count, 0, buttonheight),
		Parent = row,
	})
	local border = createlayer(frame, "border", 1)
	local surface = createlayer(border, "raised", 1)
	addshade(surface)

	local label = createlabel(surface, options.name, "textdim")
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.SplitWord
	label.Position = UDim2.fromOffset(0, -1)

	local button = setmetatable({
		name = options.name,
		frame = frame,
		surface = surface,
		label = label,
		callback = options.callback,
	}, buttonclass)
	makepressable(window, frame, function(ishovered)
		paint(border, "BackgroundColor3", ishovered and "accent" or "border", hovertween)
		fadetext(label, ishovered and "text" or "textdim")
	end, function()
		button:press()
	end)
	return button
end

-- adds a row of 1 to 3 buttons, give it one table with a name and callback for each button
-- returns all of them: local save, load = section:button({ name = "save" }, { name = "load" })
function sectionclass:button(...)
	local buttons = { ... }
	if #buttons == 0 or #buttons > maxbuttons then
		error("a row holds 1 to " .. maxbuttons .. " buttons", 3)
	end

	for _, options in buttons do
		if type(options) ~= "table" or type(options.name) ~= "string" then
			error('section:button needs a table with a name for each button, like { name = "button" }', 3)
		end
	end

	local row = createrow(self, "buttons", buttonheight + buttongap, (buttonheight + buttongap) / 2)
	for index, options in buttons do
		buttons[index] = createbutton(self.window, row, options, index, #buttons)
		buttons[index].sectionrow, buttons[index].rowsection = self.rows[#self.rows], self
	end
	return table.unpack(buttons)
end

-- a box for writing lua, in a function of its own because luau only allows 200 locals in one
(function()
	local codefont = Font.new("rbxasset://fonts/families/RobotoMono.json")
	local codesize = 13
	local padding = 5
	local maxcolored = 20000 -- longer scripts stay in one color, so typing doesn't lag
	local escapes = { ["<"] = "&lt;", [">"] = "&gt;", ["&"] = "&amp;" }
	local words =
		"and break continue do else elseif end false for function if in local nil not or repeat return then true until while"
	local keywords = {}
	for word in string.gmatch(words, "%a+") do
		keywords[word] = true
	end

	-- where the string that starts at a position ends
	local function getstringend(source, start)
		local quote = string.sub(source, start, start)
		local position = start + 1
		while true do
			local found = string.find(source, "[\\\n" .. quote .. "]", position)
			if not found then
				return #source
			end
			local letter = string.sub(source, found, found)
			if letter == quote then
				return found
			elseif letter == "\n" then
				return found - 1
			end
			position = found + 2 -- skips what's after a backslash
		end
	end

	-- the kind of the word, string, number or comment at a position, and where it ends
	local function getpart(source, position)
		local _, opened, level = string.find(source, "^%-%-%[(=*)%[", position)
		local kind = "comment"
		if not opened then
			_, opened, level = string.find(source, "^%[(=*)%[", position)
			kind = "string"
		end
		if opened then
			local _, closed = string.find(source, "]" .. level .. "]", opened + 1, true)
			return kind, closed or #source
		end

		local _, last = string.find(source, "^%-%-[^\n]*", position)
		if last then
			return "comment", last
		end
		if string.find(source, "^[\"'`]", position) then
			return "string", getstringend(source, position)
		end
		_, last = string.find(source, "^[%a_][%w_]*", position)
		if last then
			return keywords[string.sub(source, position, last)] and "keyword" or "plain", last
		end
		_, last = string.find(source, "^%d[%w_%.]*", position)
		if last then
			return "number", last
		end
		_, last = string.find(source, "^[^%w_\"'`%-%[]+", position)
		return "plain", last or position
	end

	-- the script as rich text
	local function colorize(source, accent)
		local theme = library.theme
		local hexes = {
			keyword = accent:ToHex(),
			string = Color3.fromRGB(140, 190, 110):Lerp(theme.text, 0.15):ToHex(),
			number = Color3.fromRGB(225, 155, 90):Lerp(theme.text, 0.15):ToHex(),
			comment = theme.textdim:Lerp(theme.well, 0.25):ToHex(),
		}

		local parts, position = {}, 1
		while position <= #source do
			local kind, last = getpart(source, position)
			local text = string.gsub(string.sub(source, position, last), "[<>&]", escapes)
			local hex = hexes[kind]
			parts[#parts + 1] = hex and '<font color="#' .. hex .. '">' .. text .. "</font>" or text
			position = last + 1
		end
		return table.concat(parts)
	end

	-- every letter has to be as wide as the others, and tabs aren't
	local function clean(text)
		text = string.gsub(text, "\r", "")
		text = string.gsub(text, "\t", "    ")
		return text
	end

	local codeclass = {}
	codeclass.__index = codeclass

	function codeclass:getsaved()
		return self.value
	end

	function codeclass:setsaved(saved)
		self:set(tostring(saved))
	end

	function codeclass:set(text)
		self.value = clean(text)
		self.box.Text = self.value
		if self.callback then
			task.spawn(self.callback, self.value)
		end
	end

	-- what's in the box right now, value is only new after typing ends
	function codeclass:get()
		return clean(self.box.Text)
	end

	-- selects all of the text, so it can be copied or replaced
	function codeclass:selectall()
		self.box:CaptureFocus()
		self.box.CursorPosition = #self.box.Text + 1
		self.box.SelectionStart = #self.box.Text > 0 and 1 or -1
	end

	-- lights up a line, like one with a mistake, or none without a number
	function codeclass:markline(line)
		self.line = line
		self.refresh()
		if line then
			local scroll = self.scroll
			local y = math.max((line - 3) * self.lineheight, 0)
			scroll.CanvasPosition =
				Vector2.new(0, math.min(y, math.max(scroll.CanvasSize.Y.Offset - scroll.AbsoluteSize.Y, 0)))
		end
	end

	-- a box for writing lua with line numbers and colors
	-- options are name, default, placeholder, height, fill, numbers and callback, numbers = false hides the line numbers
	-- the callback runs when typing ends, fill makes it as tall as the page
	function sectionclass:code(options)
		local frame, surface, light = createfield(self, options.name, options.height or 160)
		paint(surface, "BackgroundColor3", "well")
		self.window.pressables[#self.window.pressables + 1] = frame
		if options.fill then
			self:fillpage(frame)
		end

		local gutter = create("Frame", {
			Name = "lines",
			BackgroundColor3 = "rowdark",
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = surface,
		})
		local scroll = create("ScrollingFrame", {
			Name = "scroll",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			CanvasSize = UDim2.new(),
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ScrollBarImageColor3 = "accent",
			ScrollBarThickness = 2,
			TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			Parent = surface,
		})
		library.scrolls[#library.scrolls + 1] = scroll

		local function createtext(class, parent)
			local text = create(class, {
				Name = "code",
				BackgroundTransparency = 1,
				FontFace = codefont,
				Text = "",
				TextColor3 = "text",
				TextSize = codesize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Parent = parent,
			})
			return text
		end

		-- the text box only takes the input, a label with colors is over it
		local box = createtext("TextBox", scroll)
		box.ClearTextOnFocus = false
		box.MultiLine = true
		box.Position = UDim2.fromOffset(padding, padding)
		box.TextTransparency = 1
		local shown = createtext("TextLabel", scroll)
		shown.Position = box.Position
		shown.RichText = true
		shown.ZIndex = 2
		local numbers = createtext("TextLabel", gutter)
		numbers.TextXAlignment = Enum.TextXAlignment.Right
		paint(numbers, "TextColor3", "textdim")
		local ruler = createtext("TextLabel", surface)
		ruler.Text = string.rep("a", 100) .. string.rep("\na", 9)
		ruler.TextTransparency = 1

		local hint = createtext("TextLabel", scroll)
		hint.Position = box.Position
		hint.Size = UDim2.new(1, -padding, 1, -padding)
		hint.Text = options.placeholder or ""
		paint(hint, "TextColor3", "textdim")

		local caret = create("Frame", {
			Name = "caret",
			BackgroundColor3 = "accent",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = scroll,
		})
		-- covers the text box, so pressing works the same way as in text fields
		local cover = create("Frame", {
			Name = "cover",
			Active = true,
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = scroll,
		})
		local mark = create("Frame", {
			Name = "mark",
			BackgroundColor3 = Color3.fromRGB(220, 50, 60),
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 0,
			Parent = scroll,
		})

		local code = setmetatable({ box = box, scroll = scroll, value = "", lineheight = codesize }, codeclass)
		local letterwidth = codesize * 0.6
		local ishovered, isfocused = false, false

		-- the line and column of a position in the text, both start at 0
		local function getplace(position)
			local before = string.sub(box.Text, 1, position - 1)
			local _, line = string.gsub(before, "\n", "")
			local last = string.match(before, "[^\n]*$")
			return line, utf8.len(last) or #last
		end

		-- a frame behind every selected line, only for the ones that can be seen
		local highlights = {}
		local function updateselection()
			local position, start = box.CursorPosition, box.SelectionStart
			local count = 0
			if isfocused and position > 0 and start > 0 and position ~= start then
				local first, firstcolumn = getplace(math.min(position, start))
				local last, lastcolumn = getplace(math.max(position, start))
				local top = math.floor(scroll.CanvasPosition.Y / code.lineheight) - 1
				local bottom = top + math.ceil(scroll.AbsoluteSize.Y / code.lineheight) + 2
				local lines = string.split(box.Text, "\n")
				for line = math.max(first, top), math.min(last, bottom) do
					local left = line == first and firstcolumn or 0
					local text = lines[line + 1]
					local right = line == last and lastcolumn or (utf8.len(text) or #text) + 1 -- shows the line break too
					count = count + 1
					local highlight = highlights[count]
					if not highlight then
						highlight = create("Frame", {
							Name = "selection",
							BackgroundColor3 = "accent",
							BackgroundTransparency = 0.65,
							BorderSizePixel = 0,
							Parent = scroll,
						})
						highlights[count] = highlight
					end
					highlight.Position =
						UDim2.fromOffset(math.round(padding + left * letterwidth), padding + line * code.lineheight)
					highlight.Size = UDim2.fromOffset(math.round((right - left) * letterwidth), code.lineheight)
				end
			end
			for index, highlight in highlights do
				highlight.Visible = index <= count
			end
		end

		local function updatecaret()
			updateselection()
			local position = box.CursorPosition
			if not isfocused or position < 1 then
				caret.BackgroundTransparency = 1
				return
			end

			local line, column = getplace(position)
			local x = padding + column * letterwidth
			local y = padding + line * code.lineheight
			caret.Position = UDim2.fromOffset(math.round(x), y)
			caret.Size = UDim2.fromOffset(1, code.lineheight)
			caret.BackgroundTransparency = 0 -- solid while typing, it only blinks after a moment
			animate(caret, blinktween, { BackgroundTransparency = 1 })

			-- keeps the caret in view
			local view, corner = scroll.AbsoluteSize, scroll.CanvasPosition
			local goal = Vector2.new(
				math.clamp(corner.X, math.max(x + 20 - view.X, 0), math.max(x - padding, 0)),
				math.clamp(corner.Y, math.max(y + code.lineheight + padding - view.Y, 0), math.max(y - padding, 0))
			)
			if goal ~= corner then
				scroll.CanvasPosition = goal
			end
		end

		function code.refresh()
			local text = box.Text
			local list, longest = {}, 0
			for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
				list[#list + 1] = tostring(#list + 1)
				longest = math.max(longest, #line)
			end

			local extension = library.scopes[frame]
			local accent = extension and extension.theme.accent or library.theme.accent
			shown.RichText = #text <= maxcolored
			shown.Text = shown.RichText and colorize(text, accent) or text
			numbers.Text = table.concat(list, "\n")

			local gutterwidth = math.ceil(math.max(#tostring(#list), 2) * letterwidth) + padding * 2
			if options.numbers == false then
				gutterwidth = 0
			end
			hint.Visible = text == ""
			gutter.Size = UDim2.new(0, gutterwidth, 1, 0)
			scroll.Position = UDim2.fromOffset(gutterwidth, 0)
			scroll.Size = UDim2.new(1, -gutterwidth, 1, 0)

			local width = math.ceil(longest * letterwidth) + padding * 2 + 20
			local height = #list * code.lineheight + padding * 2
			scroll.CanvasSize = UDim2.fromOffset(width, height)
			-- at least as big as what's visible, so pressing beside the text works too
			local size = Vector2.new(width, height):Max(scroll.AbsoluteSize)
			box.Size = UDim2.fromOffset(size.X - padding, size.Y - padding)
			shown.Size = box.Size
			cover.Size = UDim2.fromOffset(size.X, size.Y)
			numbers.Size = UDim2.new(1, -padding, 0, height)

			mark.Visible = code.line ~= nil
			mark.Position = UDim2.fromOffset(0, padding + ((code.line or 1) - 1) * code.lineheight)
			mark.Size = UDim2.fromOffset(size.X, code.lineheight)
			updatecaret()
		end

		local function measure()
			local bounds = ruler.TextBounds
			if bounds.X > 0 then
				letterwidth, code.lineheight = bounds.X / 100, bounds.Y / 10
			end
			code.refresh()
		end

		local function follow()
			numbers.Position = UDim2.fromOffset(0, padding - scroll.CanvasPosition.Y)
			updateselection()
		end

		library.onbounds(ruler, measure)
		connect(scroll:GetPropertyChangedSignal("AbsoluteSize"), function()
			code.refresh()
		end)
		connect(scroll:GetPropertyChangedSignal("CanvasPosition"), follow)
		connect(box:GetPropertyChangedSignal("CursorPosition"), updatecaret)
		connect(box:GetPropertyChangedSignal("SelectionStart"), updateselection)
		connect(box:GetPropertyChangedSignal("Text"), function()
			local text = box.Text
			if string.find(text, "[\t\r]") then
				local position = box.CursorPosition
				local before = clean(string.sub(text, 1, math.max(position - 1, 0)))
				box.Text = clean(text)
				if position > 0 then
					box.CursorPosition = #before + 1
				end
				return -- it runs again for the new text
			end
			code.line = nil
			code.refresh()
		end)
		connect(box.Focused, function()
			isfocused = true
			light(true)
			updatecaret()
		end)
		connect(box.FocusLost, function()
			isfocused = false
			updateselection()
			light(ishovered)
			animate(caret, hovertween, { BackgroundTransparency = 1 })
			if box.Text ~= code.value then
				code:set(box.Text)
			end
		end)

		-- the letter at a position on the screen, past the edges it scrolls a line at a time
		local laststep = 0
		local function getindex(position)
			local corner, view = scroll.AbsolutePosition, scroll.AbsoluteSize
			local x = math.clamp(position.X, corner.X, corner.X + view.X - 1)
			local y = math.clamp(position.Y, corner.Y + 1, corner.Y + view.Y - 2)
			if (x ~= position.X or y ~= position.Y) and os.clock() - laststep > 0.04 then
				laststep = os.clock()
				x = x + math.sign(position.X - x) * letterwidth * 3
				y = y + math.sign(position.Y - y) * code.lineheight
			end

			local lines = string.split(box.Text, "\n")
			local place = Vector2.new(x, y) - shown.AbsolutePosition
			local row = math.clamp(math.floor(place.Y / code.lineheight) + 1, 1, #lines)
			local index = 1
			for before = 1, row - 1 do
				index = index + #lines[before] + 1
			end
			local text = lines[row]
			local column = math.clamp(math.round(place.X / letterwidth), 0, utf8.len(text) or #text)
			return index + (utf8.len(text) and utf8.offset(text, column + 1) - 1 or column)
		end
		self:makeselectable(cover, box, getindex, function(hovered)
			ishovered = hovered
			light(ishovered or isfocused)
		end)

		local function recolor()
			code.refresh()
		end
		themehooks[#themehooks + 1] = recolor
		local extension = library.scopes[frame]
		if extension then
			table.insert(extension.unloadcallbacks, function()
				table.remove(themehooks, table.find(themehooks, recolor))
			end)
		end

		follow()
		measure()
		code:set(options.default or "")
		code.callback = options.callback -- added last so the default doesn't call it
		addoption(self, options, code)
		return code
	end
end)()

-- pictures, graphs and curves
do
	local imagefolder = assetfolder .. "/images"
	local imagetypes = { [".png"] = "\137PNG", [".jpg"] = "\255\216\255" } -- what each kind of file starts with
	local scaletypes = { fit = Enum.ScaleType.Fit, crop = Enum.ScaleType.Crop, stretch = Enum.ScaleType.Stretch }

	-- downloads a picture the first time, after that it's loaded from the disk
	local function download(url)
		local hash = 5381
		for index = 1, #url do
			hash = (hash * 33 + string.byte(url, index)) % 2 ^ 32
		end
		local path = string.format("%s/%08x%d", imagefolder, hash, #url)

		for extension in imagetypes do
			if isfile(path .. extension) then
				return path .. extension
			end
		end

		local data = game:HttpGet(url)
		for extension, signature in imagetypes do
			if string.sub(data, 1, #signature) == signature then
				if not isfolder(imagefolder) then
					makefolder(imagefolder)
				end
				writefile(path .. extension, data)
				return path .. extension
			end
		end
		error("only png and jpg links work")
	end

	local function getending(data)
		for ending, signature in imagetypes do
			if string.sub(data, 1, #signature) == signature then
				return ending
			end
		end
		return nil
	end

	-- the file of an asset, roblox only gives some of them away, for the rest it's a thumbnail
	local function downloadasset(id)
		local isread, data = pcall(game.HttpGet, game, "https://assetdelivery.roblox.com/v1/asset/?id=" .. id)
		if isread and getending(data) then
			return data
		end
		-- a decal is a small file with the id of its picture
		local picture = isread and string.match(data, "<url>[^<]-(%d+)</url>")
		if picture and picture ~= id then
			return downloadasset(picture)
		end

		for _ = 1, 5 do
			local list = httpservice:JSONDecode(
				game:HttpGet("https://thumbnails.roblox.com/v1/assets?size=700x700&format=Png&assetIds=" .. id)
			)
			local thumbnail = list.data and list.data[1]
			if not thumbnail or thumbnail.state == "Blocked" or thumbnail.state == "Error" then
				break
			elseif thumbnail.state == "Completed" then
				return game:HttpGet(thumbnail.imageUrl)
			end
			task.wait(1) -- it's still being made
		end
		error("roblox has no picture with that id", 0)
	end

	-- the names of the pictures in the images folder
	function library:getimages()
		local names = {}
		for _, path in listfiles(library.imagefolder) do
			local name = string.match(path, "[^/\\]+$")
			local ending = string.lower(string.match(name, "%.%w+$") or "")
			if imagetypes[ending] or ending == ".jpeg" then
				names[#names + 1] = name
			end
		end
		table.sort(names)
		return names
	end

	-- downloads an asset id or a link to the images folder, only the first time
	-- returns the name of the file, or false and a reason
	function library:addimage(source)
		source = string.match(tostring(source), "^%s*(.-)%s*$")
		local id = string.match(source, "^%d+$") or string.match(source, "^rbx%a*://%D*(%d+)")
		if not id and not string.find(source, "^https?://") then
			if not string.find(source, "^[%w%-%.]+%.%a+/") then
				return false, source == "" and "paste an asset id or a link first" or "that isn't an asset id or a link"
			end
			source = "https://" .. source
		end

		local name = id
		if not id then
			-- links from different sites can end the same way, names on catbox are always different
			local file = string.match(string.gsub(source, "[?#].*$", ""), "([^/]+)$") or "image"
			name = string.sub(string.gsub(string.gsub(file, "%.%w+$", ""), "[^%w_%-]", ""), 1, 32)
			if not string.find(source, "^https?://files%.catbox%.moe/") then
				local hash = 5381
				for index = 1, #source do
					hash = (hash * 33 + string.byte(source, index)) % 2 ^ 32
				end
				name = name .. string.format("-%04x", hash % 2 ^ 16)
			end
		end
		for ending in imagetypes do
			if isfile(library.imagefolder .. "/" .. name .. ending) then
				return name .. ending
			end
		end

		local isloaded, data = pcall(id and downloadasset or function(url)
			return game:HttpGet(url)
		end, id or source)
		if not isloaded then
			return false, id and tostring(data) or "could not open that link"
		end
		local ending = getending(data)
		if not ending then
			return false, "only png and jpg pictures work"
		end
		writefile(library.imagefolder .. "/" .. name .. ending, data)
		return name .. ending
	end

	-- turns an asset id, link or path in the workspace folder into something an image label can show
	-- the name of a picture in the images folder works too
	local function getcontent(source)
		source = tostring(source)
		if tonumber(source) then
			return "rbxassetid://" .. source
		elseif string.find(source, "^https?://") then
			return getcustomasset(download(source))
		elseif string.find(source, "^rbx%a*://") then
			return source
		elseif isfile(library.imagefolder .. "/" .. source) then
			return getcustomasset(library.imagefolder .. "/" .. source)
		elseif not isfile(source) then
			error("there is no file called " .. source)
		end
		return getcustomasset(source)
	end

	local imageclass = {}
	imageclass.__index = imageclass

	-- shows another picture, or nothing without a source
	function imageclass:set(source)
		if source == "" then
			source = nil
		end
		self.value = source
		self.picture.Image = ""
		self.status.Text = source and "loading" or "no image"

		local request = {}
		self.request = request
		if not source then
			return
		end

		task.spawn(function()
			local isloaded, content = pcall(getcontent, source)
			if self.request ~= request then
				return -- another picture was picked while this one was downloading
			end

			self.status.Text = isloaded and "" or "could not load image"
			if isloaded then
				self.picture.Image = content
			else
				warn("could not load image: " .. tostring(content))
			end
		end)
	end

	-- a picture in a box, options are name, image, height and fit
	-- image is an asset id, a link to a png or jpg, or a path in the workspace folder
	function sectionclass:image(options)
		local frame = createfieldframe(self, options.name, options.height or 100)
		local well = createlayer(createlayer(frame, "border", 1), "well", 1)

		local status = createlabel(well, "", "textdim")
		status.Name = "status"
		status.TextXAlignment = Enum.TextXAlignment.Center

		local image = setmetatable({
			status = status,
			picture = create("ImageLabel", {
				Name = "picture",
				BackgroundTransparency = 1,
				ScaleType = scaletypes[options.fit or "fit"],
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
				Parent = well,
			}),
		}, imageclass)
		image:set(options.image)
		return image
	end

	-- how steep a smooth line is at each point, it never goes past the points it connects
	local function getslopes(points)
		local count = #points
		local slopes = table.create(count, 0)
		local lastwidth, laststeepness

		for index = 1, count - 1 do
			local point, after = points[index], points[index + 1]
			local width = after.x - point.x
			local steepness = (after.y - point.y) / width
			if index == 1 then
				slopes[index] = steepness
			elseif laststeepness * steepness > 0 then
				local before, behind = 2 * width + lastwidth, width + 2 * lastwidth
				slopes[index] = (before + behind) / (before / laststeepness + behind / steepness)
			end
			if index + 1 == count then
				slopes[count] = steepness
			end
			lastwidth, laststeepness = width, steepness
		end
		return slopes
	end

	-- draws a bezier curve through points that go from 0 to 1 on both axes
	local function drawline(line, points)
		local slopes = getslopes(points)
		local controls = table.create(#points)
		for index, point in points do
			local before = index > 1 and (point.x - points[index - 1].x) / 3 or 0
			local after = index < #points and (points[index + 1].x - point.x) / 3 or 0
			controls[index] = Path2DControlPoint.new(
				UDim2.fromScale(point.x, 1 - point.y),
				UDim2.fromScale(-before, slopes[index] * before),
				UDim2.fromScale(after, -slopes[index] * after)
			)
		end
		line:SetControlPoints(controls)
		return slopes
	end

	local graphclass = {}
	graphclass.__index = graphclass

	local function formatvalue(graph, value)
		local text = string.format("%." .. graph.decimals .. "f", value)
		return tonumber(text) == 0 and string.gsub(text, "-", "") or text -- hides the minus of -0.0
	end

	local function drawgraph(graph)
		local values = graph.values
		local count = #values
		if count == 0 then
			graph.line:SetControlPoints({})
			graph.valuelabel.Text, graph.toplabel.Text, graph.bottomlabel.Text = "", "", ""
			return
		end

		local low = graph.min or math.min(table.unpack(values))
		local high = graph.max or math.max(table.unpack(values))
		graph.valuelabel.Text = formatvalue(graph, values[count]) .. graph.suffix
		graph.toplabel.Text = formatvalue(graph, high)
		graph.bottomlabel.Text = formatvalue(graph, low)

		-- the newest value is at the right edge, a flat line goes through the middle
		local points = table.create(count)
		for index, value in values do
			local x = (graph.points - count + index - 1) / (graph.points - 1)
			local y = high > low and math.clamp((value - low) / (high - low), 0, 1) or 0.5
			points[index] = { x = x, y = y }
		end
		drawline(graph.line, points)
	end

	-- adds a value on the right, the oldest one leaves on the left when it's full
	function graphclass:add(value)
		local values = self.values
		values[#values + 1] = value
		if #values > self.points then
			table.remove(values, 1)
		end
		drawgraph(self)
	end

	-- replaces every value, only the newest ones are kept when there are too many
	function graphclass:set(values)
		self.values = table.move(values, math.max(#values - self.points + 1, 1), #values, 1, {})
		drawgraph(self)
	end

	-- a smooth line graph, options are name, values, points, min, max, height, suffix and decimals
	-- without a min or max it fits itself to the values it shows
	function sectionclass:graph(options)
		local values = options.values or {}
		local frame, label = createfieldframe(self, options.name, options.height or 70)
		local well = createlayer(createlayer(frame, "border", 1), "well", 1)

		for step = 1, 3 do
			create("Frame", {
				Name = "grid",
				BackgroundColor3 = "border",
				BackgroundTransparency = 0.4,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, step / 4),
				Size = UDim2.new(1, 0, 0, 1),
				Parent = well,
			})
		end

		local plot = createlayer(well, "well", 0, 4)
		plot.Name = "plot"
		plot.BackgroundTransparency = 1

		local function addrange(name, alignment)
			local range = createlabel(well, "", "textdim")
			range.Name = name
			range.Position = UDim2.fromOffset(4, 2)
			range.Size = UDim2.new(1, -8, 1, -4)
			range.TextSize = valuetextsize
			range.TextYAlignment = alignment
			range.ZIndex = 2
			return range
		end

		local valuelabel = createlabel(label, "", "text")
		valuelabel.Name = "value"
		valuelabel.TextXAlignment = Enum.TextXAlignment.Right

		local graph = setmetatable({
			points = math.clamp(options.points or math.max(#values, 60), 2, 250), -- roblox draws up to 250
			min = options.min,
			max = options.max,
			suffix = options.suffix or "",
			decimals = options.decimals or 0,
			valuelabel = valuelabel,
			toplabel = addrange("top", Enum.TextYAlignment.Top),
			bottomlabel = addrange("bottom", Enum.TextYAlignment.Bottom),
			line = create("Path2D", { Name = "line", Color3 = "accent", Thickness = 1.5, Parent = plot }),
		}, graphclass)
		graph:set(values)
		return graph
	end

	local curveclass = {}
	curveclass.__index = curveclass

	local handlesize = 7
	local handlereach = 10 -- how close a press has to be to grab a point
	local handlegap = 0.02 -- points can't get closer to each other than this
	local maxhandles = 20

	-- what a point is worth, points themselves go from 0 to 1 on both axes
	local function getvalues(curve, point)
		return curve.minx + point.x * (curve.maxx - curve.minx), curve.min + point.y * (curve.max - curve.min)
	end

	-- the point that's being dragged or hovered is lit up and has its values next to the name
	local function updatecurve(curve)
		local held = curve.dragged or curve.hovered
		for index, handle in curve.handles do
			local point = curve.points[index]
			handle.frame.Visible = point ~= nil
			if point then
				handle.frame.Position = UDim2.fromScale(point.x, 1 - point.y)
				paint(handle.fill, "BackgroundColor3", point == held and "text" or "accent")
			end
		end

		local islit = curve.dragged ~= nil or curve.ishovered
		paint(curve.border, "BackgroundColor3", islit and "accent" or "border", hovertween)
		fadetext(curve.label, islit and "text" or "textdim")
		if held then
			local x, y = getvalues(curve, held)
			curve.valuelabel.Text = formatvalue(curve, x) .. ", " .. formatvalue(curve, y)
		else
			curve.valuelabel.Text = ""
		end
	end

	local function changecurve(curve)
		while #curve.handles < #curve.points do
			local frame = create("Frame", {
				Name = "point",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = "outline",
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(handlesize, handlesize),
				ZIndex = 3,
				Parent = curve.plot,
			})
			curve.handles[#curve.handles + 1] = { frame = frame, fill = createlayer(frame, "accent", 1) }
		end

		curve.slopes = drawline(curve.line, curve.points)
		updatecurve(curve)
		if curve.callback then
			task.spawn(curve.callback, curve)
		end
	end

	local function findpoint(curve, position)
		local corner, size = curve.plot.AbsolutePosition, curve.plot.AbsoluteSize
		local nearest, reach = nil, handlereach
		for _, point in curve.points do
			local x = corner.X + point.x * size.X - position.X
			local y = corner.Y + (1 - point.y) * size.Y - position.Y
			local distance = math.sqrt(x * x + y * y)
			if distance < reach then
				nearest, reach = point, distance
			end
		end
		return nearest
	end

	-- adds a point between the others, returns nothing when it doesn't fit
	local function addpoint(curve, x, y)
		local points = curve.points
		if #points >= maxhandles then
			return nil
		end
		for index = 2, #points do
			if x < points[index].x then
				if x - points[index - 1].x < handlegap or points[index].x - x < handlegap then
					return nil
				end
				local point = { x = x, y = y }
				table.insert(points, index, point)
				return point
			end
		end
		return nil
	end

	-- the first and last point stay at the sides, the others stay between their neighbors
	local function movepoint(curve, point, x, y)
		local points = curve.points
		local index = table.find(points, point)
		if not index then
			return -- the points were replaced while this one was dragged
		end

		if index == 1 or index == #points then
			x = point.x
		else
			local left, right = points[index - 1].x + handlegap, points[index + 1].x - handlegap
			x = math.max(math.min(x, right), left)
		end
		if x ~= point.x or y ~= point.y then
			point.x, point.y = x, y
			changecurve(curve)
		end
	end

	-- the height of the curve at x
	function curveclass:get(x)
		local points, slopes = self.points, self.slopes
		x = math.clamp((x - self.minx) / (self.maxx - self.minx), 0, 1)

		local index = 1
		while index < #points - 1 and x > points[index + 1].x do
			index = index + 1
		end

		local from, to = points[index], points[index + 1]
		local width = to.x - from.x
		local t = (x - from.x) / width
		local rest = 1 - t
		local y = rest * rest * (1 + 2 * t) * from.y
			+ t * t * (3 - 2 * t) * to.y
			+ t * rest * width * (rest * slopes[index] - t * slopes[index + 1])
		return self.min + math.clamp(y, 0, 1) * (self.max - self.min)
	end

	-- replaces the points, each one is a table with an x and a y: { { 0, 0 }, { 0.5, 1 }, { 1, 0 } }
	function curveclass:set(list)
		local points = {}
		for _, item in list do
			local x = (item[1] - self.minx) / (self.maxx - self.minx)
			local y = (item[2] - self.min) / (self.max - self.min)
			points[#points + 1] = { x = math.clamp(x, 0, 1), y = math.clamp(y, 0, 1) }
		end
		if #points < 2 or #points > maxhandles then
			error("a curve needs 2 to " .. maxhandles .. " points", 2)
		end

		table.sort(points, function(a, b)
			return a.x < b.x
		end)
		points[1].x, points[#points].x = 0, 1
		for index = 2, #points do
			if points[index].x - points[index - 1].x < handlegap / 2 then
				error("two points of a curve are too close to each other", 2)
			end
		end

		self.points = points
		self.hovered = nil
		changecurve(self)
	end

	-- the points in the same form that set takes
	function curveclass:getpoints()
		local list = {}
		for index, point in self.points do
			list[index] = { getvalues(self, point) }
		end
		return list
	end

	curveclass.getsaved = curveclass.getpoints

	function curveclass:setsaved(saved)
		pcall(self.set, self, saved) -- a config that was edited by hand can have anything in it
	end

	-- a smooth curve with points to drag, options are name, points, minx, maxx, min, max, height, decimals and callback
	-- pressing an empty spot adds a point and right clicking one removes it
	function sectionclass:curve(options)
		local frame, label = createfieldframe(self, options.name, options.height or 110)
		local border = createlayer(frame, "border", 1)
		local plot = createlayer(createlayer(border, "well", 1), "well", 6)
		plot.Name = "plot"
		plot.BackgroundTransparency = 1

		for step = 0, 4 do
			for _, isrow in { true, false } do
				create("Frame", {
					Name = "grid",
					BackgroundColor3 = "border",
					BackgroundTransparency = 0.4,
					BorderSizePixel = 0,
					Position = isrow and UDim2.fromScale(0, step / 4) or UDim2.fromScale(step / 4, 0),
					Size = isrow and UDim2.new(1, 0, 0, 1) or UDim2.new(0, 1, 1, 0),
					Parent = plot,
				})
			end
		end

		local valuelabel = createlabel(label, "", "text")
		valuelabel.Name = "value"
		valuelabel.TextXAlignment = Enum.TextXAlignment.Right

		local curve = setmetatable({
			minx = options.minx or 0,
			maxx = options.maxx or 1,
			min = options.min or 0,
			max = options.max or 1,
			decimals = options.decimals or 2,
			ishovered = false,
			handles = {},
			label = label,
			valuelabel = valuelabel,
			border = border,
			plot = plot,
			line = create("Path2D", { Name = "line", Color3 = "accent", Thickness = 2, ZIndex = 2, Parent = plot }),
		}, curveclass)
		if curve.minx >= curve.maxx or curve.min >= curve.max then
			error("a curve's max must be bigger than its min", 2)
		end

		local function hover(position)
			local point = findpoint(curve, position)
			if point ~= curve.hovered then
				curve.hovered = point
				updatecurve(curve)
			end
		end

		makepressable(self.window, frame, function(ishovered)
			curve.ishovered = ishovered
			if not ishovered then
				curve.hovered = nil
			end
			updatecurve(curve)
		end, function(input)
			local point = findpoint(curve, input.Position)
			local grip = Vector2.zero -- keeps a point from jumping to the pointer when it's grabbed at its edge
			if point then
				local size = plot.AbsoluteSize
				grip = plot.AbsolutePosition
					+ Vector2.new(point.x * size.X, (1 - point.y) * size.Y)
					- Vector2.new(input.Position.X, input.Position.Y)
			else
				local x, y = getfraction(plot, input.Position)
				point = addpoint(curve, x, 1 - y)
				if not point then
					return
				end
				changecurve(curve)
			end

			curve.dragged = point
			updatecurve(curve)
			startdrag(input, function(position)
				local x, y = getfraction(plot, Vector2.new(position.X, position.Y) + grip)
				movepoint(curve, point, x, 1 - y)
			end, function()
				curve.dragged = nil
				updatecurve(curve)
			end)
		end, true)

		connect(frame.InputChanged, function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement and not curve.dragged then
				hover(input.Position)
			end
		end)
		connect(frame.InputBegan, function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton2 or curve.dragged then
				return
			end
			if iscovered(self.window, frame, input.Position) then
				return
			end

			local index = table.find(curve.points, findpoint(curve, input.Position))
			if index and index > 1 and index < #curve.points then
				table.remove(curve.points, index)
				curve.hovered = nil
				changecurve(curve)
			end
		end)

		curve:set(options.points or { { curve.minx, curve.min }, { curve.maxx, curve.max } })
		curve.callback = options.callback -- added last so the default doesn't call it
		addoption(self, options, curve)
		return curve
	end
end

local windowclass = {}
windowclass.__index = windowclass

-- shaders, functions that pick the color of every pixel of a small picture that's stretched over a part of the ui
do
	local assetservice = cloneref(game:GetService("AssetService"))
	local running = {}
	local noise, sin, sqrt, abs, exp = math.noise, math.sin, math.sqrt, math.abs, math.exp

	-- x and y go right and down, y from 0 to 1 and x as far as the picture is wide compared to that
	-- they return how much of the accent color shows, from 0 to 1, or a red, green and blue from 0 to 1
	library.shaders = {
		aurora = function(x, y, time)
			local light = 0
			for band = 1, 3 do
				local middle = 0.25 * band + noise(x * 1.3 + band * 7, time * 0.12, band) * 0.45
				local distance = (y - middle) * (y > middle and 9 or 4) -- sharp below, long rays above
				light = light + exp(-distance * distance) * (0.55 + noise(x * 5, time * 0.3, band * 3) * 0.6)
			end
			return light * 0.8
		end,
		smoke = function(x, y, time)
			local bendx = noise(x * 1.8, y * 1.8, time * 0.15)
			local bendy = noise(x * 1.8 + 9, y * 1.8, time * 0.15)
			local thickness = noise((x + bendx) * 2.2, (y + bendy) * 2.2 + time * 0.08, 4)
			return (thickness + 0.35) * 1.1
		end,
		plasma = function(x, y, time)
			local wave = sin(x * 5 + time * 0.7) + sin(y * 6 - time * 0.5) + sin((x + y) * 4 + time * 0.4)
			local dx, dy = x - 0.5 + sin(time * 0.3) * 0.4, y - 0.5
			wave = wave + sin(sqrt(dx * dx + dy * dy) * 9 - time)
			return (wave + 4) / 8
		end,
		ripples = function(x, y, time)
			local light = 0
			for drop = 1, 3 do
				local dx = x - 0.5 - sin(time * 0.11 + drop * 2.1) * 0.5
				local dy = y - 0.5 - sin(time * 0.13 + drop * 4.3) * 0.4
				local distance = sqrt(dx * dx + dy * dy)
				light = light + sin(distance * 26 - time * 2.2) * exp(-distance * 2.5)
			end
			return abs(light) * 0.7
		end,
	}
	library.shadernames = { "aurora", "smoke", "plasma", "ripples" } -- the built in ones

	local function getbyte(value)
		return math.floor(math.clamp(value, 0, 1) * 255 + 0.5)
	end

	local function pack(red, green, blue)
		return bit32.bor(getbyte(red), getbyte(green) * 0x100, getbyte(blue) * 0x10000, 0xff000000)
	end

	-- the colors between the background and the accent are mixed once instead of for every pixel
	local function mixpalette(shader)
		local from = library.theme.well
		local extension = library.scopes[shader.labels[1]]
		local to = from:Lerp(extension and extension.theme.accent or library.theme.accent, shader.strength)
		for step = 0, 255 do
			local color = from:Lerp(to, step / 255)
			shader.palette[step] = pack(color.R, color.G, color.B)
		end
	end

	-- roblox doesn't draw these pictures in gethui's container unless they're also used in coregui
	-- so each one gets a label in a gui that's turned off
	local keeper
	local function keepdrawn(image)
		if not keeper then
			keeper = create("ScreenGui", {
				Name = httpservice:GenerateGUID(false),
				Enabled = false,
				ResetOnSpawn = false,
				Parent = coregui,
			})
			library.guis[#library.guis + 1] = keeper
		end
		return create("ImageLabel", { ImageContent = Content.fromObject(image), Parent = keeper })
	end
	library.keepdrawn = keepdrawn

	local function stop(shader)
		local index = table.find(running, shader)
		if index then
			table.remove(running, index)
		end
		if shader.image then
			for _, label in shader.labels do
				label.ImageContent = Content.none
			end
			shader.kept:Destroy()
			shader.image:Destroy()
			shader.image = nil
		end
	end

	local function start(shader)
		local size = shader.labels[1].AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			return -- it isn't placed yet
		end

		shader.width = math.clamp(shader.detail, 8, 256)
		shader.height = math.clamp(math.round(shader.width * size.Y / size.X), 8, 256)
		shader.size = Vector2.new(shader.width, shader.height)
		shader.image = assetservice:CreateEditableImage({ Size = shader.size })
		shader.kept = keepdrawn(shader.image)
		shader.pixels = buffer.create(shader.width * shader.height * 4)
		shader.row = 0
		shader.isready = false
	end

	-- draws rows until the time is up, a finished picture is shown and the next one starts
	local function drawrows(shader, deadline)
		local pixels, palette, draw = shader.pixels, shader.palette, shader.draw
		local width, height, strength = shader.width, shader.height, shader.strength
		local well = library.theme.well
		if shader.row == 0 then
			shader.time = os.clock() - shader.began
		end

		local time = shader.time
		repeat
			local row = shader.row
			local y = (row + 0.5) / height
			for column = 0, width - 1 do
				local red, green, blue = draw((column + 0.5) / height, y, time)
				local color
				if green then
					color = pack(
						well.R + (red - well.R) * strength,
						well.G + (green - well.G) * strength,
						well.B + (blue - well.B) * strength
					)
				else
					color = palette[red <= 0 and 0 or red >= 1 and 255 or math.floor(red * 255)]
				end
				buffer.writeu32(pixels, (row * width + column) * 4, color)
			end
			shader.row = row + 1
		until shader.row == height or os.clock() >= deadline

		if shader.row == height then
			shader.row = 0
			shader.image:WritePixelsBuffer(Vector2.zero, shader.size, pixels)
			if not shader.isready then
				shader.isready = true
				for _, label in shader.labels do
					label.ImageContent = Content.fromObject(shader.image)
				end
			end
		end
	end

	local function step(shader, deadline)
		if not shader.image then
			start(shader)
		end
		if shader.image then
			drawrows(shader, deadline)
		end
	end

	-- together they use up to 15% of each frame, and nothing while they can't be seen
	connect(runservice.RenderStepped, function(delta)
		if #running == 0 or not library.open or library.ismenuopen then
			return
		end

		local budget = math.min(delta, 1 / 60) * 0.15 / #running
		for index = #running, 1, -1 do
			local shader = running[index]
			if isshown(shader.labels[1], shader.window.gui) then
				local isdrawn, reason = pcall(step, shader, os.clock() + budget)
				if not isdrawn then
					warn("a shader stopped: " .. tostring(reason))
					stop(shader)
					if shader.onfail then
						shader.onfail()
					end
				end
			end
		end
	end)

	themehooks[#themehooks + 1] = function()
		for _, shader in running do
			mixpalette(shader)
		end
	end

	library.unloadcallbacks[1] = function()
		while #running > 0 do
			stop(running[#running])
		end
	end

	local shaderclass = {}
	shaderclass.__index = shaderclass

	-- shows a shader by its name in library.shaders or a function, "none" or nothing turns it off
	function shaderclass:set(draw)
		if type(draw) == "string" and draw ~= "none" then
			draw = library.shaders[draw] or error("there is no shader called " .. draw, 2)
		end
		stop(self)
		self.draw = draw ~= "none" and draw or nil
		if self.draw then
			self.began = os.clock() - 20 -- the first moments of some look empty
			mixpalette(self)
			running[#running + 1] = self
		end
	end

	-- how strong the colors are, from 0 to 1
	function shaderclass:setstrength(strength)
		self.strength = math.clamp(strength, 0, 1)
		mixpalette(self)
	end

	-- shows the shader in another frame too
	function shaderclass:addlabel(parent)
		local label = create("ImageLabel", {
			Name = "shader",
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0, -- under everything else in there
			Parent = parent,
		})
		if self.image and self.isready then
			label.ImageContent = Content.fromObject(self.image)
		end
		self.labels[#self.labels + 1] = label
	end

	local function createshader(window, parents, options)
		local shader = setmetatable({
			window = window,
			labels = {},
			palette = {},
			detail = options.detail or 56, -- how many pixels wide the picture is
			strength = options.strength or 1,
		}, shaderclass)
		for _, parent in parents do
			shader:addlabel(parent)
		end
		return shader
	end

	-- a box with a shader in it, options are name, shader, height, strength and detail
	function sectionclass:shader(options)
		local frame = createfieldframe(self, options.name, options.height or 80)
		local well = createlayer(createlayer(frame, "border", 1), "well", 1)
		local shader = createshader(self.window, { well }, options)
		shader:set(options.shader or "aurora")

		local extension = library.scopes[frame]
		if extension then
			table.insert(extension.unloadcallbacks, function()
				shader:set("none")
			end)
		end
		return shader
	end

	-- the pattern hides while there's a shader
	local function updatepatterns(window)
		local isvisible = library.patternenabled and window.shader.draw == nil
		for _, well in window.shader.wells do
			well.pattern.Visible = isvisible
		end
		window.coverpattern.Visible = isvisible
	end

	local scaletypes = { fit = Enum.ScaleType.Fit, crop = Enum.ScaleType.Crop, stretch = Enum.ScaleType.Stretch }
	local blursize = 384 -- pictures are at most this big before they're blurred
	local blurreach = 0.07 -- how far the strongest blur reaches, as a part of the picture

	-- makes a picture smaller by averaging its pixels, 4 floats each with the colors multiplied by the alpha
	-- the blurring functions pause to keep the game smooth, and return nothing when pause says to stop
	local function shrink(source, width, height, limit, israw, pause)
		local scale = math.min(limit / math.max(width, height), 1)
		local newwidth, newheight = math.max(math.round(width * scale), 1), math.max(math.round(height * scale), 1)
		local result = buffer.create(newwidth * newheight * 16)
		for y = 0, newheight - 1 do
			local top = math.floor(y * height / newheight)
			local bottom = math.max(math.floor((y + 1) * height / newheight), top + 1) - 1
			for x = 0, newwidth - 1 do
				local left = math.floor(x * width / newwidth)
				local right = math.max(math.floor((x + 1) * width / newwidth), left + 1) - 1
				local red, green, blue, alpha = 0, 0, 0, 0
				for row = top, bottom do
					for column = left, right do
						local place = row * width + column
						if israw then
							local pixel = buffer.readu32(source, place * 4)
							local solid = bit32.rshift(pixel, 24) / 255
							red = red + bit32.band(pixel, 255) * solid
							green = green + bit32.band(bit32.rshift(pixel, 8), 255) * solid
							blue = blue + bit32.band(bit32.rshift(pixel, 16), 255) * solid
							alpha = alpha + solid
						else
							red = red + buffer.readf32(source, place * 16)
							green = green + buffer.readf32(source, place * 16 + 4)
							blue = blue + buffer.readf32(source, place * 16 + 8)
							alpha = alpha + buffer.readf32(source, place * 16 + 12)
						end
					end
				end
				local count, place = (bottom - top + 1) * (right - left + 1), (y * newwidth + x) * 16
				buffer.writef32(result, place, red / count)
				buffer.writef32(result, place + 4, green / count)
				buffer.writef32(result, place + 8, blue / count)
				buffer.writef32(result, place + 12, alpha / count)
			end
			if pause() then
				return nil
			end
		end
		return result, newwidth, newheight
	end

	-- averages every pixel with the ones beside it on its line, a line is a row or a column
	local function blurlines(source, result, lines, linestep, length, step, radius, pause)
		local whole = math.floor(radius)
		local part, total = radius - whole, radius * 2 + 1
		local reach = whole + 1
		local values = table.create(length + reach * 2, 0) -- one line, with its ends repeated on both sides
		for line = 0, lines - 1 do
			for channel = 0, 12, 4 do
				local start = line * linestep + channel
				for index = 1, length do
					values[reach + index] = buffer.readf32(source, start + (index - 1) * step)
				end
				local first, last = values[reach + 1], values[reach + length]
				for index = 1, reach do
					values[index], values[reach + length + index] = first, last
				end

				local sum = 0
				for index = 2, reach * 2 do
					sum = sum + values[index]
				end
				for index = 1, length do
					local before, after = values[index], values[index + reach * 2]
					buffer.writef32(result, start + (index - 1) * step, (sum + part * (before + after)) / total)
					sum = sum + after - values[index + 1]
				end
			end
			if pause() then
				return false
			end
		end
		return true
	end

	-- returns a blurred copy of a picture as an EditableImage, amount goes from 0 to 1
	-- cache keeps the small version, so changing the amount is quick
	local function blurpicture(asset, amount, cache, isstopped)
		local began = os.clock()
		local function pause()
			if os.clock() - began > 0.004 then
				task.wait()
				began = os.clock()
			end
			return isstopped()
		end

		if cache.asset ~= asset then
			local original = assetservice:CreateEditableImageAsync(Content.fromUri(asset))
			local size = original.Size
			local raw = original:ReadPixelsBuffer(Vector2.zero, size)
			original:Destroy()
			local pixels, width, height = shrink(raw, size.X, size.Y, blursize, true, pause)
			if not pixels then
				return nil
			end
			cache.asset, cache.pixels, cache.width, cache.height = asset, pixels, width, height
		end

		-- strong blurs have no details left, so they're made from a smaller picture
		local reach = amount * blurreach
		local limit = math.clamp(2 / reach, 48, blursize)
		local pixels, width, height = shrink(cache.pixels, cache.width, cache.height, limit, false, pause)
		if not pixels then
			return nil
		end
		local radius = reach * math.max(width, height)
		local other = buffer.create(buffer.len(pixels))
		for _ = 1, 3 do -- three times looks like a smooth gaussian blur
			local isdone = blurlines(pixels, other, height, width * 16, width, 16, radius, pause)
				and blurlines(other, pixels, width, 16, height, width * 16, radius, pause)
			if not isdone then
				return nil
			end
		end

		local size = Vector2.new(width, height)
		local output = buffer.create(width * height * 4)
		for place = 0, width * height - 1 do
			local solid = buffer.readf32(pixels, place * 16 + 12)
			for channel = 0, 2 do
				local color = solid > 0.0001 and buffer.readf32(pixels, place * 16 + channel * 4) / solid or 0
				buffer.writeu8(output, place * 4 + channel, math.clamp(math.round(color), 0, 255))
			end
			buffer.writeu8(output, place * 4 + 3, math.clamp(math.round(solid * 255), 0, 255))
		end
		local image = assetservice:CreateEditableImage({ Size = size })
		image:WritePixelsBuffer(Vector2.zero, size, output)
		return image
	end

	local backgroundclass = {}
	backgroundclass.__index = backgroundclass

	-- the layers of a window cover each other, so each one gets a piece of the picture
	-- every piece is as big as the area the picture is in and cut off around its layer, so together they look like one
	function backgroundclass:add(layer, part, root)
		local clip = create("Frame", {
			Name = "background",
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0, -- under everything else in there
			Parent = layer,
		})
		local piece = {
			layer = layer,
			part = part,
			root = root,
			clip = clip,
			picture = create("ImageLabel", {
				Name = "picture",
				BackgroundTransparency = 1,
				Parent = clip,
			}),
		}
		self.pieces[#self.pieces + 1] = piece

		local function change()
			self:layoutsoon()
		end
		layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(change)
		layer:GetPropertyChangedSignal("AbsolutePosition"):Connect(change)
		layer.Destroying:Once(function()
			table.remove(self.pieces, table.find(self.pieces, piece))
		end)
		self:updatepiece(piece)
		self:layoutsoon()
		return piece
	end

	-- once for everything that moved at the same time
	function backgroundclass:layoutsoon()
		if self.iswaiting then
			return
		end
		self.iswaiting = true
		task.defer(function()
			self.iswaiting = false
			self:layout()
		end)
	end

	-- the picture is as big as all the places it's picked for together
	function backgroundclass:layout()
		local areas = {}
		for _, piece in self.pieces do
			-- groupboxes scroll, so they use the page they're on
			local isarea = self.parts[piece.part] or piece.part == "pages" and self.parts.groupboxes
			if isarea and piece.part ~= "groupboxes" then
				local first = piece.layer.AbsolutePosition
				local last = first + piece.layer.AbsoluteSize
				local area = areas[piece.root]
				if area then
					area.first, area.last = area.first:Min(first), area.last:Max(last)
				else
					areas[piece.root] = { first = first, last = last }
				end
			end
		end

		for _, piece in self.pieces do
			local area = areas[piece.root]
			if area and self.parts[piece.part] then
				local corner, size = area.first - piece.layer.AbsolutePosition, area.last - area.first
				if piece.corner ~= corner or piece.size ~= size then
					piece.corner, piece.size = corner, size
					piece.picture.Position = UDim2.fromOffset(corner.X, corner.Y)
					piece.picture.Size = UDim2.fromOffset(size.X, size.Y)
				end
			end
		end
	end

	function backgroundclass:updatepiece(piece)
		piece.clip.Visible = self.content ~= nil and self.parts[piece.part] == true
		piece.picture.ImageContent = self.content or Content.none
		piece.picture.ScaleType = scaletypes[self.fit]
		piece.picture.ImageTransparency = piece == self.cover and 1 or 1 - self.opacity
	end

	function backgroundclass:update()
		for _, piece in self.pieces do
			self:updatepiece(piece)
		end
		self:layout()
	end

	windowclass.imageparts = { "window", "tabs", "subtabs", "pages", "groupboxes", "preview" }
	windowclass.defaultparts = { "window", "tabs", "subtabs", "pages", "preview" }

	-- calls a function with everything in a window a picture can be behind, which part it is and what it's in
	function windowclass:eachlayer(callback)
		for _, layer in self.layers do
			callback(layer, "window", self.frame)
		end
		callback(self.tabholder.Parent, "tabs", self.frame)
		for _, tab in self.tabs do
			if tab.subtabarea then
				callback(tab.tabholder.Parent, "subtabs", self.frame)
			end
		end
		callback(self.pageholder.Parent, "pages", self.frame)
		for body in self.sectionbodies do
			callback(body, "groupboxes", self.frame)
		end
		if self.previewpanel then
			callback(self.previewpanel.well, "preview", self.previewpanel.frame)
		end
	end

	-- puts a picture behind the window, or takes it away without a source
	-- source is a name from the images folder, an asset id or a link, links are downloaded first
	-- options are opacity and blur from 0 to 1, fit, which is "crop", "stretch" or "fit", and parts, a list with any
	-- of window.imageparts. ones that are left out stay how they were. returns false and a reason when it can't
	function windowclass:setimage(source, options)
		options = options or {}
		local background = self.background
		if not background then
			if not source then
				return true
			end
			background = setmetatable({
				pieces = {},
				parts = {},
				opacity = 0.25,
				blur = 0,
				fit = "crop",
				cache = {},
			}, backgroundclass)
			self.background = background
			for _, part in self.defaultparts do
				background.parts[part] = true
			end
			self:eachlayer(function(layer, part, root)
				background:add(layer, part, root)
			end)
			if self.cover then
				background.cover = background:add(self.cover, "pages", self.frame) -- only shows while a page fades in
			end
			library.unloadcallbacks[#library.unloadcallbacks + 1] = function()
				background.request = nil
				if background.blurred then
					background.kept:Destroy()
					background.blurred:Destroy()
				end
			end
		end

		background.opacity = math.clamp(options.opacity or background.opacity, 0, 1)
		background.blur = math.clamp(options.blur or background.blur, 0, 1)
		background.fit = scaletypes[options.fit] and options.fit or background.fit
		if options.parts then
			table.clear(background.parts)
			for _, part in options.parts do
				background.parts[part] = true
			end
		end
		background:update()

		local request = {}
		background.request = request
		local function isstopped()
			return background.request ~= request
		end

		local asset, reason
		if source then
			local name = source
			if not isfile(library.imagefolder .. "/" .. source) then
				name, reason = library:addimage(source)
			end
			if isstopped() then
				return false, "it was changed again"
			end
			if name then
				local isloaded, result = pcall(getcustomasset, library.imagefolder .. "/" .. name)
				asset, reason = isloaded and result or nil, not isloaded and "could not open " .. name or nil
			end
		end

		local look = asset and asset .. " " .. background.blur
		if look ~= background.look then
			local blurred
			if asset and background.blur > 0 then
				local isblurred, result = pcall(blurpicture, asset, background.blur, background.cache, isstopped)
				if isstopped() then
					if isblurred and result then
						result:Destroy()
					end
					return false, "it was changed again"
				end
				blurred = isblurred and result or nil
				reason = not isblurred and "could not blur it: " .. tostring(result) or nil
			end
			local old, oldkept = background.blurred, background.kept
			background.look, background.blurred = look, blurred
			background.kept = blurred and keepdrawn(blurred) or nil
			background.content = blurred and Content.fromObject(blurred) or asset and Content.fromUri(asset) or nil
			background:update()
			if old then
				oldkept:Destroy()
				old:Destroy()
			end
		end
		if self.gutter then -- the line numbers of the editor
			self.gutter.BackgroundTransparency = asset and background.parts.code and 0.5 or 0
		end
		return reason == nil, reason
	end

	-- puts the window's shader and picture behind a tab bar or preview that's made after they were picked
	function windowclass:addshaderwell(well)
		if self.background then
			local panel = self.previewpanel
			local ispreview = panel ~= nil and well == panel.well
			self.background:add(well, ispreview and "preview" or "subtabs", ispreview and panel.frame or self.frame)
		end
		if self.shader then
			self.shader:addwell(well)
			updatepatterns(self)
		end
	end

	function shaderclass:addwell(well)
		self.wells[#self.wells + 1] = well
		self:addlabel(well)
	end

	-- shows or hides the pattern behind the tabs, pages and preview, it's off by default
	function library:setpattern(isenabled)
		library.patternenabled = isenabled == true
		for _, pattern in library.patterns do
			pattern.Visible = library.patternenabled
		end
		for _, window in library.windows do
			if window.shader then
				updatepatterns(window)
			end
		end
	end

	-- what's behind the tabs, pages and preview: "none", "pattern" or the name of a shader
	function windowclass:setbackground(style)
		library:setpattern(style == "pattern")
		if self.shader or library.shaders[style] then
			self:setshader(library.shaders[style] and style or "none")
		end
	end

	-- puts a shader behind the tabs, pages and preview, "none" turns it off
	function windowclass:setshader(draw, strength)
		local shader = self.shader
		if not shader then
			local page = self.pageholder.Parent
			shader = createshader(self, { page, self.cover }, { strength = 0.35 })
			shader.wells = { page }
			shader.coverlabel = shader.labels[2]
			shader.coverlabel.ImageTransparency = 1 -- only shows while a page fades in
			shader.onfail = function()
				shader.draw = nil
				updatepatterns(self)
			end
			self.shader = shader

			shader:addwell(self.tabholder.Parent)
			if self.previewpanel then
				shader:addwell(self.previewpanel.well)
			end
			for _, tab in self.tabs do
				if tab.subtabarea then
					shader:addwell(tab.tabholder.Parent)
				end
			end
		end

		if strength then
			shader:setstrength(strength)
		end
		shader:set(draw)
		updatepatterns(self)
	end
end

-- a titled box that holds options
do
	-- hides an option without changing its value, the ones under it move up
	local function setvisible(option, isvisible)
		local row, section = option.sectionrow, option.rowsection
		if row.ishidden == not isvisible then
			return
		end
		row.ishidden = not isvisible
		row.frame.Visible = isvisible

		local children = option.childsection
		if children then
			children.row.ishidden = row.ishidden
			children.frame.Visible = isvisible and children.row.height > 0
		end
		layoutsection(section, slidetween)
	end

	buttonclass.setvisible = setvisible -- hides the other buttons in the row too

	-- calls another function when the value changes, the callback from the options stays
	local function onchange(option, callback)
		local first = option.callback
		if not first then
			option.callback = callback
			return
		end
		option.callback = function(...)
			task.spawn(first, ...)
			callback(...)
		end
	end
	pickerclass.onchange = onchange

	local kinds =
		{ "toggle", "slider", "rangeslider", "dropdown", "list", "textfield", "hotkey", "colorpicker", "curve", "code" }
	local plainkinds = { "label", "image", "graph", "shader" } -- these don't have a callback

	-- tooltips, they show when the mouse rests on an option that has one or a name that was cut off
	local tipdelay, tipwidth = 0.4, 230
	local hovered, tip, tiplabel

	local function hidetip()
		hovered = nil
		if tip then
			tip.Visible = false
		end
	end
	library.hidetooltip = hidetip

	local function clean(text)
		return (string.gsub(text, "[<>&]", { ["<"] = "&lt;", [">"] = "&gt;", ["&"] = "&amp;" }))
	end

	-- if the name is too long for its place
	local function iscut(entry)
		return entry.label ~= nil and not entry.label.TextFits
	end

	local function showtip(entry)
		if not tip or not tip.Parent then
			tip = create("Frame", {
				Name = "tooltip",
				BackgroundColor3 = "outline",
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Visible = false,
				Parent = creategui(windoworder + 2),
			})
			createlayer(createlayer(tip, "border", 1), "section", 1)
			tiplabel = createlabel(tip, "", "text")
			tiplabel.Position = UDim2.fromOffset(8, 5)
			tiplabel.RichText = true
			tiplabel.Size = UDim2.fromOffset(tipwidth, 400) -- tall enough to measure all of the text
			tiplabel.TextWrapped = true
			tiplabel.TextYAlignment = Enum.TextYAlignment.Top
			tiplabel.ZIndex = 2
		end

		local lines = {}
		if iscut(entry) then
			lines[1] = clean(entry.name)
		end
		if entry.isrisky then
			local color = library.theme.risky:ToHex()
			lines[#lines + 1] = '<font color="#' .. color .. '">risky, this can get you banned</font>'
		end
		lines[#lines + 1] = entry.tooltip and clean(entry.tooltip)
		tiplabel.Text = table.concat(lines, "\n")

		local width, height = math.ceil(tiplabel.TextBounds.X) + 16, math.ceil(tiplabel.TextBounds.Y) + 12
		local mouse, screen = userinputservice:GetMouseLocation(), tip.Parent.AbsoluteSize
		local x, y = math.min(mouse.X + 14, screen.X - width - 4), mouse.Y + 18
		if y + height > screen.Y - 4 then
			y = mouse.Y - height - 8
		end
		tip.Position = UDim2.fromOffset(math.round(x), math.round(y))
		tip.Size = UDim2.fromOffset(width, 0)
		tip.Visible = true
		animate(tip, slidetween, { Size = UDim2.fromOffset(width, height) })
	end

	-- the option with a tooltip at a position, place is the page, popup or window that's looked through
	local function findentry(window, place, position)
		for _, entry in place and place.tips or {} do
			local frame = entry.frame
			if isinside(frame, position) and isshown(frame, window.frame) then
				-- it could be scrolled out of view
				local scroll = frame:FindFirstAncestorOfClass("ScrollingFrame")
				local isvisible = not scroll or isinside(scroll, position)
				if isvisible and (entry.tooltip or entry.isrisky or iscut(entry)) then
					return entry
				end
			end
		end
		return nil
	end

	local function findtip(position)
		if not library.open or library.ismenuopen or library.ismobile then
			return nil
		end
		for _, list in { library.panels, library.windows } do
			for _, window in list do
				local popup = getpopupat(window, position)
				local search = window.searchframe
				local issearched = search and search.Visible and isinside(search, position)
				if not window.gui.Enabled or ispanelover(window, position) or not popup and issearched then
					continue
				end

				local tab = window.selected
				local entry = findentry(window, popup or window, position)
				while tab and not popup and not entry do
					entry = findentry(window, tab, position)
					tab = tab.selected -- its subtab
				end
				if entry then
					return entry
				end
			end
		end
		return nil
	end

	connect(userinputservice.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			hidetip()
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			local entry = findtip(input.Position)
			if entry == hovered then
				return
			end
			hidetip()
			hovered = entry
			if entry then
				task.delay(tipdelay, function()
					if hovered == entry and library.open and not (tip and tip.Visible) then
						showtip(entry)
					end
				end)
			end
		end
	end)
	connect(userinputservice.InputBegan, function(input)
		if tip and tip.Visible and ispressed(input) then
			tip.Visible = false -- stays away until another one is hovered
		end
	end)

	-- remembers an option for the search, and gives it its tooltip and risky color
	local function addentry(section, option, options, frame, label)
		local entry = {
			option = option,
			name = options.name,
			section = section,
			frame = frame,
			tooltip = options.tooltip,
			isrisky = options.risky == true,
			label = label and label.TextTruncate ~= Enum.TextTruncate.None and label or nil,
		}
		library.entries[#library.entries + 1] = entry
		if entry.tooltip or entry.isrisky or entry.label then
			-- kept by where it is, so only what's open is looked through when the mouse moves
			local root = section
			while root.parent do
				root = root.parent.section
			end
			local place = root.popup or root.tab or root.window
			place.tips = place.tips or {}
			table.insert(place.tips, entry)
		end
		if entry.isrisky and label then
			library.riskylabels[label] = true
			label.Destroying:Once(function()
				library.riskylabels[label] = nil
			end)
			fadetext(label, painted[label].TextColor3)
		end
	end

	local addbuttons = sectionclass.button
	function sectionclass:button(...)
		local buttons = { addbuttons(self, ...) }
		for index, options in { ... } do
			local button = buttons[index]
			addentry(self, button, options, button.frame, button.label)
		end
		return table.unpack(buttons)
	end

	for _, list in { kinds, plainkinds } do
		for _, kind in list do
			local add = sectionclass[kind]
			sectionclass[kind] = function(section, options)
				local istext = kind == "label" and type(options) == "string"
				if not istext and (type(options) ~= "table" or type(options.name) ~= "string") then
					error("section:" .. kind .. ' needs a table with a name, like { name = "' .. kind .. '" }', 2)
				end

				local option = add(section, options)
				option.name = option.name or options.name
				option.sectionrow, option.rowsection = section.rows[#section.rows], section
				option.setvisible = setvisible
				if list == kinds then
					option.onchange = onchange
					local frame = option.sectionrow.frame
					addentry(section, option, options, frame, option.label or frame:FindFirstChild("label", true))
				end
				return option
			end
		end
	end
end

local function createsection(window, parent, name, path)
	local frame = create("Frame", {
		Name = name,
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, sectiontop + sectionpadding),
		Parent = parent,
	})
	local body = createlayer(createlayer(frame, "border", 1), "section", 1)
	addshade(body, 0.92)

	local bar = create("Frame", {
		Name = "accent",
		BackgroundColor3 = "accent",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, accentheight),
		ZIndex = 2,
		Parent = frame,
	})

	createshine(bar, sectionshinewidth, sectionshineglow, "groupboxes")

	-- only as tall as the line, so it cuts a gap in it while the text overflows above and below
	local title = createlabel(frame, name, "text")
	title.AutomaticSize = Enum.AutomaticSize.X
	title.FontFace = library.boldfont
	paint(title, "BackgroundColor3", "section")
	title.BackgroundTransparency = 0
	title.Visible = name ~= "" -- without a name it's a plain box
	bar.Visible = title.Visible
	title.Position = UDim2.fromOffset(6, 1)
	title.Size = UDim2.fromOffset(0, accentheight)
	title.ZIndex = 3
	create("UIPadding", {
		PaddingTop = UDim.new(0, -1), -- moves the text up 1px without moving the gap
		PaddingBottom = UDim.new(0, 1),
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
		Parent = title,
	})

	local bodies = window.sectionbodies -- the editor doesn't have this
	if bodies then
		bodies[body] = true
		body.Destroying:Once(function()
			bodies[body] = nil
		end)
		if window.background then
			window.background:add(body, "groupboxes", window.frame)
		end
	end

	return setmetatable({
		window = window,
		frame = frame,
		body = body,
		path = path,
		top = name ~= "" and sectiontop or sectionpadding,
		bottom = sectionpadding,
		height = 0,
		rows = {},
	}, sectionclass)
end

-- returns a section for options that belong to the toggle, they're under it with lines that branch to each one
-- they fold away while the toggle is off, unless options has always = true
function toggleclass:children(options)
	if self.childsection then
		return self.childsection
	end

	local section = self.section
	local frame = create("Frame", {
		Name = self.name .. " children",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.new(1, -section.left - section.right, 0, 0),
		Visible = false,
		Parent = section.body,
	})
	local row = { frame = frame, height = 0 }
	for index, other in section.rows do
		if other.frame == self.holder then
			table.insert(section.rows, index + 1, row)
			break
		end
	end

	self.childsection = setmetatable({
		window = section.window,
		parent = self,
		always = options ~= nil and options.always == true,
		row = row,
		frame = frame,
		body = frame,
		guide = create("Frame", {
			Name = "guide",
			BackgroundColor3 = "textdim",
			BackgroundTransparency = guidetransparency,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(guidex, 0),
			Parent = frame,
		}),
		path = section.path .. "/" .. self.name,
		save = section.save,
		left = childindent,
		right = 0,
		top = 0,
		bottom = 0,
		height = 0,
		rows = {},
	}, sectionclass)
	return self.childsection
end

-- adds three dots to the right of the toggle, they open a popup that takes options like a section does
-- options can have a width, settings inside of settings work too
function toggleclass:settings(options)
	if self.popup then
		return self.popup.section
	end

	local window = self.section.window
	self.hassettings = true
	layouttoggle(self)
	local button = create("Frame", {
		Name = "settings",
		Active = true,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, 2 - rowheight, 0, 0),
		Size = UDim2.fromOffset(rowheight, rowheight),
		Parent = self.holder,
	})

	-- three dots that end where the other controls do
	local dots = {}
	for index = 1, 3 do
		dots[index] = create("Frame", {
			Name = "dot",
			BackgroundColor3 = "textdim",
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(3 + (index - 1) * (dotsize + 2), (rowheight - dotsize - 1) / 2),
			Size = UDim2.fromOffset(dotsize, dotsize),
			Parent = button,
		})
		create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = dots[index] })
	end

	local popup = createpopup(window, button, popuppadding * 2, function(islit, isopen)
		for _, dot in dots do
			paint(dot, "BackgroundColor3", isopen and "accent" or islit and "text" or "textdim", hovertween)
		end
	end)
	self.popup = popup
	popup.width = options and options.width
	buildpopup(popup) -- its options have to be there for configs
	popup.scroll = create("ScrollingFrame", {
		Name = "scroll",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollBarImageColor3 = "accent",
		ScrollBarThickness = 1,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		Parent = popup.clip,
	})
	popup.content.Parent = popup.scroll
	connect(popup.scroll:GetPropertyChangedSignal("CanvasPosition"), function()
		if ispopupopen(popup) then
			closepopup(window, popup) -- what was opened from it would stay behind
		end
	end)

	-- holds options like a section, without the box and title
	popup.section = setmetatable({
		window = window,
		frame = popup.content,
		body = popup.content,
		path = self.section.path .. "/" .. self.name,
		save = self.section.save,
		top = popuppadding,
		bottom = popuppadding,
		height = 0,
		rows = {},
		popup = popup,
		owner = self, -- the toggle it belongs to
		ispopup = true,
	}, sectionclass)

	return popup.section
end
labelclass.settings = toggleclass.settings

local tabclass = {}
tabclass.__index = tabclass

local function updatetablabel(tab)
	if tab.style and tab.style.draw then
		fadetext(tab.label, "shine") -- its effect colors it, see drawstyle
	else
		fadetext(tab.label, tab.owner.selected == tab and "accent" or tab.hovered and "text" or "textdim")
	end
end

-- hidden pages wait inside the window, so opening them only has to show them
-- everything in the window is placed again each time it moves, so they wait in the storage until it's still
function library.placepage(tab)
	local isinside = tab.owner.selected == tab or not tab.window.ismoving
	local parent = isinside and tab.pageparent or tab.window.storage
	if tab.page.Parent == parent then
		return false
	end
	tab.page.Parent = parent
	return true
end

local function updatetab(tab)
	local isselected = tab.owner.selected == tab

	tab.page.Visible = isselected
	if isselected then
		library.placepage(tab)
	end
	tab.window.isplaced = false
	if tab.subtabarea then
		tab.subtabarea.Visible = isselected
	end

	updatetablabel(tab)
end

-- moves the box behind the selected tab, sliding it there unless it should snap
local function moveindicator(owner, shouldsnap)
	local button = owner.selected.button
	local goal = { Position = button.Position, Size = button.Size }

	if owner.indicatortween then
		owner.indicatortween:Cancel()
		owner.indicatortween = nil
	end

	if shouldsnap then
		owner.indicator.Position = goal.Position
		owner.indicator.Size = goal.Size
	else
		owner.indicatortween = animate(owner.indicator, slidetween, goal)
	end

	-- scrolls to the selected tab, with a bit of the ones beside it
	local scroll = owner.tabscroll
	if scroll then
		local view, peek = scroll.AbsoluteSize.X, 24
		local left, right = button.Position.X.Offset, button.Position.X.Offset + button.Size.X.Offset
		local x = math.min(math.max(scroll.CanvasPosition.X, right + peek - view), left - peek)
		x = math.clamp(x, 0, math.max(scroll.CanvasSize.X.Offset - view, 0))
		animate(scroll, shouldsnap and snaptween or slidetween, { CanvasPosition = Vector2.new(x, 0) })
	end
end

-- the tabs of a horizontal window are as wide as their names and share the space that's left
local function layoutstrip(window)
	local sorted, total = {}, -tabgap
	for _, isbottom in { false, true } do
		for _, tab in window.tabs do
			if tab.isbottom == isbottom then
				sorted[#sorted + 1] = tab
				total = total + math.ceil(tab.label.TextBounds.X) + 20 + tabgap
			end
		end
	end

	local extra = math.max(math.floor((window.tabscroll.AbsoluteSize.X - total) / #sorted), 0)
	local x = 0
	for _, tab in sorted do
		local width = math.ceil(tab.label.TextBounds.X) + 20 + extra
		tab.button.Position = UDim2.fromOffset(x, 0)
		tab.button.Size = UDim2.new(0, width, 1, 0)
		x = x + width + tabgap
	end
	window.tabscroll.CanvasSize = UDim2.fromOffset(x - tabgap, 0)
end

-- main tabs stack down from the top of the sidebar or up from the bottom
-- subtabs share the width of their area evenly, until they'd get too narrow
local function layouttabs(owner)
	local mintabwidth = 96
	local count = #owner.tabs
	local width = owner.tabholder.AbsoluteSize.X - (count - 1) * tabgap
	-- tabs in the sidebar get flatter when they don't all fit
	local space = owner.tabholder.AbsoluteSize.Y - (count - 1) * tabgap
	local height = space > 0 and math.clamp(math.floor(space / count), 14, tabheight) or tabheight
	local step = height + tabgap
	local topcount, bottomcount, bottomindex = 0, 0, 0

	for _, tab in owner.tabs do
		if tab.isbottom then
			bottomcount = bottomcount + 1
		end
	end
	if owner.ishorizontal then
		layoutstrip(owner)
	elseif owner.tabscroll then
		width = math.max(width, count * mintabwidth)
		owner.tabscroll.CanvasSize = UDim2.fromOffset(width + (count - 1) * tabgap, 0)
	end

	for index, tab in owner.tabs do
		if owner.ishorizontal then
			break
		elseif owner == tab.window then
			if tab.isbottom then
				tab.button.Position = UDim2.new(0, 0, 1, tabgap - (bottomcount - bottomindex) * step)
				bottomindex = bottomindex + 1
			else
				tab.button.Position = UDim2.fromOffset(0, topcount * step)
				topcount = topcount + 1
			end
			tab.button.Size = UDim2.new(1, 0, 0, height)
		else
			local left = math.floor(width * (index - 1) / count)
			local right = math.floor(width * index / count)
			tab.button.Position = UDim2.fromOffset(left + (index - 1) * tabgap, 0)
			tab.button.Size = UDim2.new(0, right - left, 1, 0)
		end
	end

	moveindicator(owner, true)

	if not owner.isfollowing then
		owner.isfollowing = true
		connect(owner.tabholder:GetPropertyChangedSignal("AbsoluteSize"), function()
			layouttabs(owner)
		end)
	end
end

-- the page area fills the window, or leaves room above it when the selected tab has subtabs
local function layoutpagearea(window, shouldsnap)
	local top = window.selected.subtabarea and subtabareaheight + contentpadding or 0
	animate(window.pagearea, shouldsnap and snaptween or slidetween, {
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 1, -top),
	})
end

-- fades the page in from the background color while it slides up into place
local function revealpage(tab)
	local window = tab.window
	if tab.owner ~= window and window.selected ~= tab.owner then
		return
	end

	window.cover.BackgroundTransparency = 0
	animate(window.cover, pagetween, { BackgroundTransparency = 1 })
	window.coverpattern.ImageTransparency = patterntransparency
	animate(window.coverpattern, pagetween, { ImageTransparency = 1 })
	if window.shader then
		window.shader.coverlabel.ImageTransparency = 0
		animate(window.shader.coverlabel, pagetween, { ImageTransparency = 1 })
	end

	local background = window.background
	if background then
		background.cover.picture.ImageTransparency = 1 - background.opacity
		animate(background.cover.picture, pagetween, { ImageTransparency = 1 })
	end

	tab.page.Position = UDim2.fromOffset(0, slidedistance)
	animate(tab.page, pagetween, { Position = UDim2.fromOffset(0, 0) })
end

-- a tab's name is in the middle, and scrolls when it's too long
local function createtablabel(button, name)
	local clip = create("Frame", {
		Name = "clip",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(5, 0),
		Size = UDim2.new(1, -10, 1, 0),
		Parent = button,
	})
	local label = createlabel(clip, name, "textdim")
	label.FontFace = library.boldfont
	local stroke = label.UIStroke
	local width, space

	local setscrolling = createmarquee(label, function()
		return width - space
	end, function(isvisible, info)
		animate(label, info, { TextTransparency = isvisible and 0 or 1 })
		animate(stroke, info, { Transparency = isvisible and 0.2 or 1 })
	end)

	local function layout()
		local newwidth, newspace = math.ceil(label.TextBounds.X), clip.AbsoluteSize.X
		if newwidth == width and newspace == space then
			return
		end
		width, space = newwidth, newspace
		setscrolling(false)
		label.Position = UDim2.fromOffset(math.max(math.floor((space - width) / 2), 0), 0)
		label.Size = UDim2.new(0, width, 1, 0)
		setscrolling(space > 0 and width > space)
	end
	library.onbounds(label, layout)
	connect(clip:GetPropertyChangedSignal("AbsoluteSize"), layout)
	layout()
	return label
end

-- owner is the window for main tabs and the parent tab for subtabs, only extensions have a theme
local function createtab(owner, name, window, pageparent, isbottom, theme)
	local button = create("Frame", {
		Name = name,
		Active = true,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = owner.tabscroll or owner.tabholder,
	})

	local tab = setmetatable({
		owner = owner,
		window = window,
		name = name,
		tabs = {},
		hovered = false,
		isbottom = isbottom,
		button = button,
		page = create("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Parent = window.storage,
		}),
		pageparent = pageparent,
		theme = theme,
	}, tabclass)
	if theme then
		library.scopes[button], library.scopes[tab.page] = tab, tab
	end

	if owner.ishorizontal then
		tab.label = createlabel(button, name, "textdim")
		tab.label.FontFace = library.boldfont
		tab.label.TextXAlignment = Enum.TextXAlignment.Center
	else
		tab.label = createtablabel(button, name)
	end
	owner.tabs[#owner.tabs + 1] = tab

	makepressable(window, button, function(ishovered)
		tab.hovered = ishovered
		updatetablabel(tab)
	end, function()
		tab:select()
	end)

	if #owner.tabs == 1 then
		tab:select()
	else
		updatetab(tab)
	end

	if owner.ishorizontal then
		library.onbounds(tab.label, function()
			layouttabs(owner)
		end)
	end
	layouttabs(owner)
	return tab
end

function tabclass:select()
	local previous = self.owner.selected
	self.owner.selected = self

	if previous and previous ~= self then
		closepopup(self.window)
		updatetab(previous)
		moveindicator(self.owner)
		revealpage(self)

		if self.owner == self.window then
			layoutpagearea(self.window)
		end
	end
	updatetab(self)
	if previous ~= self then
		library.updatehovers()
		library.updateshines()
	end
end

-- adds a subtab to this tab, the built in tabs return the one they already have with that name
function tabclass:subtab(name)
	if self.isbuiltin then
		for _, tab in self.tabs do
			if tab.name == name and not tab.style then
				return tab
			end
		end
	end
	if self.owner ~= self.window then
		error("a subtab can't have its own subtabs", 2)
	end

	if not self.subtabarea then
		self.subtabarea = createtabarea(self, self.window.content)
		self.subtabarea.Size = UDim2.new(1, 0, 0, subtabareaheight)
		self.subtabarea.Visible = self.window.selected == self
		self.window:addshaderwell(self.tabholder.Parent)
		layoutpagearea(self.window, true)
	end

	return createtab(self, name, self.window, self.page)
end

do
	local columntop = 6 -- space for the title of the first section
	local sectiongap = contentpadding + 6
	local stackwidth = 300 -- the right column goes under the left one on pages narrower than this

	-- each column scrolls by itself when it's taller than the page
	-- on narrow pages they're under each other, and the whole page scrolls instead
	local function layoutcolumns(tab)
		local size, columns = tab.scroll.AbsoluteSize, tab.columns
		local isstacked = tab.iswide or size.X < stackwidth -- wide pages only use the left one
		local top, pageheight = columntop, size.Y - contentpadding - columntop

		for _, side in { "left", "right" } do
			local column, scroll = columns[side], tab.columnscrolls[side]
			local height = column.list.AbsoluteContentSize.Y
			column.Parent = isstacked and tab.scroll or scroll
			column.Position = UDim2.fromOffset(0, isstacked and top or columntop)
			column.Size = UDim2.new(1, -contentpadding, 0, pageheight)
			scroll.Visible = not isstacked
			scroll.CanvasSize = UDim2.fromOffset(0, isstacked and 0 or columntop + height + contentpadding)
			top = top + (height > 0 and height + sectiongap or 0)
		end
		tab.scroll.CanvasSize = UDim2.fromOffset(0, isstacked and top - sectiongap + contentpadding or 0)
	end

	-- the scroll bar of a column only shows while the mouse is over it, or all the time on phones
	-- while the mouse is held down nothing changes, so a bar that's being dragged stays
	local shownbars = {} -- the window of each scroll that has its bar visible

	-- only for scrolls on the page that's open
	local function isbarshown(window, scroll, position)
		return scroll.Visible
			and isinside(scroll, position)
			and isshown(scroll, window.frame)
			and not ispanelover(window, position)
	end

	function library.hidebars(position)
		for scroll, window in shownbars do
			if not position or not isbarshown(window, scroll, position) then
				shownbars[scroll] = nil
				animate(scroll, hovertween, { ScrollBarImageTransparency = 1 })
			end
		end
	end

	local function updatebars(position)
		if not library.open or library.ismobile then
			return -- the mouse moves all the time in a game, this would cost frames there
		end
		if userinputservice:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			return
		end

		library.hidebars(position)
		for _, window in library.windows do
			local tab = window.selected
			while tab do
				for _, scroll in tab.barscrolls or {} do
					if not shownbars[scroll] and isbarshown(window, scroll, position) then
						shownbars[scroll] = window
						animate(scroll, hovertween, { ScrollBarImageTransparency = 0 })
					end
				end
				tab = tab.selected -- its subtab
			end
		end
	end
	for _, signal in { userinputservice.InputChanged, userinputservice.InputEnded } do
		connect(signal, function(input)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.MouseMovement or kind == Enum.UserInputType.MouseButton1 then
				updatebars(input.Position)
			end
		end)
	end

	local function createscroll(tab, name, parent, layout)
		local scroll = create("ScrollingFrame", {
			Name = name,
			Active = false, -- the window can be dragged from here
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			CanvasSize = UDim2.new(),
			ScrollBarImageColor3 = "accent",
			ScrollBarImageTransparency = library.ismobile and 0 or 1,
			ScrollBarThickness = 2,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			Parent = parent,
		})
		library.scrolls[#library.scrolls + 1] = scroll
		tab.barscrolls = tab.barscrolls or {}
		table.insert(tab.barscrolls, scroll)
		scroll.Destroying:Once(function()
			shownbars[scroll] = nil
		end)
		connect(scroll:GetPropertyChangedSignal("AbsoluteSize"), layout)
		connect(scroll:GetPropertyChangedSignal("CanvasPosition"), function()
			closepopup(tab.window) -- what it belongs to is moving away
		end)
		return scroll
	end

	local function createcolumns(tab)
		local isready = false
		local function layout()
			if isready then
				layoutcolumns(tab)
			end
		end

		-- reaches to the edge of the sunken area, so the scroll bar is beside the sections
		tab.scroll = createscroll(tab, "scroll", tab.page, layout)
		tab.scroll.Size = UDim2.new(1, contentpadding, 1, contentpadding)

		tab.columns, tab.columnscrolls = {}, {}
		for index, side in { "left", "right" } do
			local scroll = createscroll(tab, side .. "scroll", tab.scroll, layout)
			scroll.Position = UDim2.fromScale((index - 1) / 2, 0)
			scroll.Size = UDim2.fromScale(0.5, 1)

			local column = create("Frame", {
				Name = side,
				BackgroundTransparency = 1,
				Parent = scroll,
			})
			local list = create("UIListLayout", {
				Name = "list",
				Padding = UDim.new(0, sectiongap),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = column,
			})
			tab.columns[side], tab.columnscrolls[side] = column, scroll
			connect(list:GetPropertyChangedSignal("AbsoluteContentSize"), layout)
		end
		isready = true
		layout()
	end

	-- adds a titled box to a tab or subtab, side is "left" or "right"
	function tabclass:section(name, side)
		side = side or "left"
		if side ~= "left" and side ~= "right" then
			error('section side must be "left" or "right"', 2)
		end
		if self.isunloaded then
			error("this extension was unloaded", 2)
		end
		if not self.columns then
			createcolumns(self)
		end

		self.sectionnames = self.sectionnames or {}
		self.sectionnames[name] = true
		local default = self.defaults and self.defaults[name]
		if default then -- the script's own one replaces it
			self.defaults[name] = nil
			default.frame:Destroy()
			for flag in table.clone(library.options) do
				if string.sub(flag, 1, #default.path + 1) == default.path .. "/" then
					library.options[flag] = nil
				end
			end
		end
		local path = self.name .. "/" .. name
		if self.owner ~= self.window then
			path = self.owner.name .. "/" .. path
		end
		local section = createsection(self.window, self.columns[side], name, path)
		section.tab = self
		if self.style then
			self.style:addline(section.frame.accent)
		end
		return section
	end
end

-- the extensions and configs tabs are always there, asking for one of those returns it
function windowclass:tab(name, side)
	local builtin = self.builtin[name]
	if builtin then
		return builtin
	end

	side = side or "top"
	if side ~= "top" and side ~= "bottom" then
		error('tab side must be "top" or "bottom"', 2)
	end

	local tab = createtab(self, name, self, self.pageholder, side == "bottom")
	if not self.hasowntab then -- the built in ones were there first, but this one should be open
		self.hasowntab = true
		tab:select()
		moveindicator(self, true)
		layoutpagearea(self, true)
	end
	return tab
end

-- shows the colors from library.barcolors on a bar, without them the accent color under it is there
local function updatebar(gradient)
	local colors, points = library.barcolors, {}
	gradient.Parent.Visible = colors ~= nil
	if colors then
		for index, color in colors do
			points[index] = ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color)
		end
		gradient.Color = ColorSequence.new(points)
	end
end

-- makes the line on top of everything fade between 2 or more colors, or use the accent color without them
function library:setbar(colors)
	library.barcolors = colors and #colors > 1 and colors or nil
	for gradient in library.bars do
		updatebar(gradient)
	end
end

-- the frame of a window, overlay or notification, with an accent bar on top and a shadow around it
local function createpanelframe(gui, position, size)
	local frame = create("Frame", {
		Name = "window",
		Active = true, -- keeps clicks from reaching the game
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(position.X, position.Y),
		Size = UDim2.fromOffset(size.X, size.Y),
		Parent = gui,
	})

	-- a soft shadow around the window, the layers after it cover its middle
	create("ImageLabel", {
		Name = "shadow",
		BackgroundTransparency = 1,
		Image = shadowimage,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.4,
		Position = UDim2.fromOffset(-shadowsize, -shadowsize),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.new(1, shadowsize * 2, 1, shadowsize * 2),
		SliceCenter = Rect.new(46, 46, 50, 50),
		ZIndex = 0,
		Parent = frame,
	})

	local surface = createlayer(createlayer(frame, "border", 1), "surface", 1)
	local bar = create("Frame", {
		Name = "accent",
		BackgroundColor3 = "accent",
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, accentheight),
		Parent = surface,
	})

	local gradient = create("UIGradient", {
		Parent = create("Frame", {
			Name = "gradient",
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0, -- under the shine
			Parent = bar,
		}),
	})
	library.bars[gradient] = true
	gradient.Destroying:Once(function()
		library.bars[gradient] = nil
	end)
	updatebar(gradient)
	return frame, surface, bar
end

-- a panel with a gui of its own and a shine on its accent bar
-- it starts hidden, updatevisibility shows it
local function createpanel(order, position, size, glintwidth, glow, shinepart)
	local gui = creategui(order)
	gui.Enabled = false

	local frame, surface, bar = createpanelframe(gui, position, size)
	createshine(bar, glintwidth, glow, shinepart)
	return gui, frame, surface
end

-- puts text with its second half in the accent color on a label, and keeps it up to date with the theme
local function setaccenttext(label, firsthalf, secondhalf)
	label.RichText = true
	local function update()
		local accent = library.theme.accent:ToHex()
		label.Text = string.format('%s<font color="#%s">%s</font>', firsthalf, accent, secondhalf)
	end
	update()
	themehooks[#themehooks + 1] = update
end

-- changes the build in the menu and the watermark, it's one of library.builds
-- returns false for anything else, and then it stays how it was
function library:setbuild(build)
	build = string.lower(tostring(build))
	if not table.find(library.builds, build) then
		return false
	end
	library.build = build
	for _, update in library.infolabels do
		update()
	end
	return true
end

-- changes the uid in the watermark, anything that isn't a whole number makes it 0
-- it's text because long ones, like the ids of discord, don't fit in a number
function library:setuid(uid)
	local text = type(uid) == "number" and string.format("%d", uid) or tostring(uid)
	library.uid = string.match(text, "^%d+$") or "0"
	for _, update in library.infolabels do
		update()
	end
end

-- shows "build : developer" or "uid : 0" on a label and keeps it up to date, names are the ones it has
function library.addinfolabel(label, names)
	label.RichText = true
	local function update()
		local accent, texts = library.theme.accent:ToHex(), {}
		for index, name in names do
			texts[index] = string.format('%s : <font color="#%s">%s</font>', name, accent, library[name])
		end
		label.Text = table.concat(texts, " / ")
	end
	update()
	themehooks[#themehooks + 1] = update
	library.infolabels[#library.infolabels + 1] = update
end

-- shows or hides everything that should be
local function updatevisibility()
	library.hidetooltip()
	for _, window in library.windows do
		window.gui.Enabled = library.open and not library.ismenuopen
	end
	for _, panel in library.panels do
		panel.gui.Enabled = panel.isopen and library.open and not library.ismenuopen
	end

	for _, overlay in library.overlays do
		overlay.gui.Enabled = overlay.enabled and not overlay.isempty and not library.ismenuopen
		-- clicks go through to the game while the ui is closed
		overlay.frame.Active = library.open or overlay.isalways == true
	end
	if library.mobile then
		library.mobile.refresh()
	end

	if library.notificationgui then
		library.notificationgui.Enabled = library.shownotifications and not library.ismenuopen
	end
	for _, notification in library.notifications do
		notification.frame.Active = library.open
	end

	if not library.open or library.ismenuopen then
		library.hidebars()
	end
	library.updatehovers()
	library.updateshines()
end

local function setmenuopen(isopen)
	library.ismenuopen = isopen
	stoplistening()
	for _, window in library.windows do
		closepopup(window)
	end
	updatevisibility()
end

connect(guiservice.MenuOpened, function()
	setmenuopen(true)
end)
connect(guiservice.MenuClosed, function()
	setmenuopen(false)
end)

do
	local watermarkheight = 26
	local watermarkgap = 15 -- space between the parts, with a slash in the middle
	local listwidth = 180
	local listheader = 26 -- the height of the hotkey overlay when nothing is active
	local springspeed = 22
	local fadespeed = 34

	-- a value that moves smoothly to its goal at any frame rate, and keeps its speed when the goal changes
	local function createspring(value, speed)
		return { value = value, goal = value, velocity = 0, speed = speed or springspeed }
	end

	local function snapspring(spring, value)
		spring.value, spring.goal, spring.velocity = value, value, 0
	end

	-- returns if it's still moving
	local function stepspring(spring, delta)
		local offset = spring.value - spring.goal
		if offset == 0 and spring.velocity == 0 then
			return false
		end

		local push = (spring.velocity + spring.speed * offset) * delta
		local decay = math.exp(-spring.speed * delta)
		spring.velocity = (spring.velocity - spring.speed * push) * decay
		spring.value = spring.goal + (offset + push) * decay

		if math.abs(spring.value - spring.goal) < 0.005 and math.abs(spring.velocity) < 0.1 then
			snapspring(spring, spring.goal)
			return false
		end
		return true
	end

	local function setlabelalpha(label, alpha)
		label.TextTransparency = 1 - alpha
		label.UIStroke.Transparency = 1 - alpha * 0.8
	end

	local overlayclass = {}
	overlayclass.__index = overlayclass

	function overlayclass:setvisible(isvisible)
		self.enabled = isvisible
		updatevisibility()
	end

	-- 100 is solid and 0 is invisible
	function overlayclass:setopacity(percent)
		self.opacity = math.clamp(percent, 0, 100)
		self.group.GroupTransparency = 1 - self.opacity / 100
		-- fading everything as one costs a little, so it's only used when it's needed
		self.frame.Parent = self.opacity < 100 and self.group or self.holder
	end

	-- chooses what the overlay shows, parts is a list with any of overlay.allparts
	function overlayclass:setparts(parts)
		self.parts = table.clone(parts)
		self.update()
	end

	-- moves the overlay, keeping it on the screen
	function overlayclass:setposition(x, y)
		local viewport = workspace.CurrentCamera.ViewportSize
		local limit = viewport - self.size
		x = math.round(math.clamp(x, 0, math.max(limit.X, 0)))
		y = math.round(math.clamp(y, 0, math.max(limit.Y, 0)))

		self.position = Vector2.new(x, y)
		self.viewport = viewport
		-- what stays in place when the width changes: 0 is the left edge, 0.5 the middle and 1 the right edge
		local offset = x + self.size.X / 2 - viewport.X / 2
		self.anchor = math.abs(offset) <= 2 and 0.5 or offset > 0 and 1 or 0
		self:place()
	end

	function overlayclass:place()
		local position = UDim2.fromOffset(self.position.X - shadowsize, self.position.Y - shadowsize)
		self.holder.Position = position
		self.group.Position = position
	end

	-- overlays grow away from the side of the screen they're on, or both ways in the middle
	function overlayclass:resize()
		local size = Vector2.new(math.round(self.width.value), math.round(self.height.value))
		if size == self.size then
			return
		end

		if self.anchor == 0.5 then
			self.position = Vector2.new(math.floor((self.viewport.X - size.X) / 2), self.position.Y)
		elseif self.anchor == 1 then
			self.position = self.position + Vector2.new(self.size.X - size.X, 0)
		end
		self.size = size
		self.frame.Size = UDim2.fromOffset(size.X, size.Y)

		-- the group is redrawn from scratch when its size changes, so it only grows, in big steps
		local old = self.group.Size
		self.group.Size = UDim2.fromOffset(
			math.max(old.X.Offset, math.ceil((size.X + shadowsize * 2) / 64) * 64),
			math.max(old.Y.Offset, math.ceil((size.Y + shadowsize * 2) / 64) * 64)
		)
		self:place()
	end

	-- draws the springs' values, delta is the time since the last frame
	function overlayclass:step(delta)
		local ismoving = false
		for _, spring in self.springs do
			ismoving = stepspring(spring, delta) or ismoving
		end
		self.ismoving = ismoving
		self.draw()
		self:resize()
	end

	function overlayclass:addspring(value, speed)
		local spring = createspring(value, speed)
		self.springs[#self.springs + 1] = spring
		return spring
	end

	function overlayclass:setgoal(spring, goal)
		if self.shouldsnap then
			snapspring(spring, goal)
			self.ismoving = true
		elseif spring.goal ~= goal then
			spring.goal = goal
			self.ismoving = true
		end
	end

	-- a toggle for it with its options behind the dots, the ui settings have one unless a script puts it somewhere else
	function overlayclass:addtoggle(section, name)
		self.hastoggle = true
		local toggle = section:toggle({
			name = name or self.name,
			default = self.enabled,
			callback = function(value)
				self:setvisible(value)
			end,
		})
		if self.addcolors then
			self.addcolors(toggle)
		end

		local settings = toggle:settings()
		settings:dropdown({
			name = "shows",
			items = self.allparts,
			default = self.parts,
			multi = true,
			callback = function(parts)
				self:setparts(parts)
			end,
		})
		if self.addoptions then
			self.addoptions(settings)
		end
		settings:slider({
			name = "opacity",
			min = 10,
			max = 100,
			default = self.opacity,
			suffix = "%",
			callback = function(value)
				self:setopacity(value)
			end,
		})
		return toggle
	end

	-- saves the side it's on too, so it fits with any width or screen
	function overlayclass:getsaved()
		local right = self.viewport.X - self.position.X - self.size.X
		return {
			x = self.position.X,
			y = self.position.Y,
			under = self.ismiddle and self.position.Y - math.floor(self.viewport.Y / 2) or nil,
			right = self.anchor == 1 and right or nil,
			middle = self.anchor == 0.5 or nil,
		}
	end

	function overlayclass:setsaved(saved)
		local x, right = tonumber(saved.x) or 0, tonumber(saved.right)
		local space = workspace.CurrentCamera.ViewportSize.X - self.size.X
		if saved.middle then
			x = space / 2
		elseif right then
			x = space - right
		end
		local under = self.ismiddle and tonumber(saved.under)
		local middle = math.floor(workspace.CurrentCamera.ViewportSize.Y / 2)
		self:setposition(x, under and middle + under or tonumber(saved.y) or 0)
	end

	-- a small panel that stays on the screen when the ui is closed, it can be dragged while the ui is open
	-- a bare one has no box around it, only what's put in it is seen
	local function createoverlay(name, position, width, height, parts, isbare)
		local size = Vector2.new(width, height)
		local gui, frame, surface
		if isbare then
			gui = creategui(overlayorder)
			gui.Enabled = false
			frame = create("Frame", {
				Name = "window",
				Active = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(width, height),
				Parent = gui,
			})
			surface = frame
		else
			gui, frame, surface =
				createpanel(overlayorder, Vector2.zero, size, sectionshinewidth, sectionshineglow, "overlays")
		end

		local function createholder(class)
			return create(class, {
				Name = "holder",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(width + shadowsize * 2, height + shadowsize * 2),
				Parent = gui,
			})
		end

		local content = createlayer(surface, "surface", 0, isbare and 0 or accentheight, 0, 0)
		content.BackgroundTransparency = 1
		content.ClipsDescendants = not isbare

		local overlay = setmetatable({
			name = name,
			gui = gui,
			holder = createholder("Frame"),
			group = createholder("CanvasGroup"),
			frame = frame,
			content = content,
			size = size,
			springs = {},
			parts = table.clone(parts),
			allparts = parts,
			pressables = {}, -- none, all of it can be dragged
			enabled = true,
			shouldsnap = true, -- until everything has loaded
		}, overlayclass)
		overlay.width = overlay:addspring(width)
		overlay.height = overlay:addspring(height)
		library.overlays[#library.overlays + 1] = overlay
		library.options["overlays/" .. name] = overlay -- configs save where it is

		frame.Position = UDim2.fromOffset(shadowsize, shadowsize)
		overlay:setopacity(100)
		overlay:setposition(position.X, position.Y)
		makedraggable(overlay)
		task.delay(0.5, function()
			overlay.shouldsnap = false
		end)
		return overlay
	end

	-- an empty overlay for a script's own list or stats, put instances in panel.content
	-- options are name, position, width and height, panel:setsize(width, height) slides it to another size
	function library:panel(options)
		local width, height = options.width or 200, options.height or 100
		local panel = createoverlay(options.name, options.position or Vector2.new(10, 200), width, height, {})
		panel.ispanel = true -- the script has its own options for it
		function panel.update() end
		function panel.draw() end

		function panel:setsize(newwidth, newheight)
			self:setgoal(self.width, newwidth)
			self:setgoal(self.height, newheight)
		end
		return panel
	end

	connect(runservice.RenderStepped, function(delta)
		for _, overlay in library.overlays do
			if overlay.ismoving then
				overlay:step(delta)
			end
		end
	end)

	-- stays at the same distance from the closest side when the game window is resized
	connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
		for _, overlay in library.overlays do
			local change = workspace.CurrentCamera.ViewportSize - overlay.viewport
			local y = overlay.position.Y + (overlay.ismiddle and change.Y / 2 or 0)
			overlay:setposition(overlay.position.X + change.X * overlay.anchor, y)
		end
	end)

	local function getping()
		local stats = cloneref(game:GetService("Stats"))
		local isfound, ping = pcall(function()
			return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		return isfound and ping or 0
	end

	-- shows the title, uid, build, fps, ping and time at the top of the screen
	-- it's off until its toggle is on like the other overlays, options.enabled starts it on
	-- options are title, accenttitle and build, see overlayclass for what it can do
	function library:watermark(options)
		options = options or {}
		local viewport = workspace.CurrentCamera.ViewportSize
		local position = Vector2.new((viewport.X - 200) / 2, 10)
		local allparts = { "title", "uid", "build", "fps", "ping", "time" }
		local overlay = createoverlay("watermark", position, 200, watermarkheight, allparts)
		overlay.enabled = options.enabled == true
		if viewport.X < 700 then
			overlay.parts = { "title", "fps" } -- all of it doesn't fit on a phone
		end
		local parts, partsbyname = {}, {}

		function overlay.update()
			local x, count = edge, 0
			for _, part in parts do
				local isvisible = table.find(overlay.parts, part.name) ~= nil
				if isvisible then
					if part.alpha.value == 0 then
						snapspring(part.x, x) -- fades in where it belongs
					end
					overlay:setgoal(part.x, x)
					x = x + part.width + watermarkgap
				end
				overlay:setgoal(part.alpha, isvisible and 1 or 0)
				overlay:setgoal(part.slashalpha, isvisible and count > 0 and 1 or 0)
				count = count + (isvisible and 1 or 0)
			end

			if count > 0 then
				overlay:setgoal(overlay.width, x - watermarkgap + edge + 4) -- 4 for the borders
			end
			if overlay.isempty ~= (count == 0) then
				overlay.isempty = count == 0
				updatevisibility()
			end
		end

		function overlay.draw()
			for _, part in parts do
				part.frame.Visible = part.alpha.value > 0.01
				part.frame.Position = UDim2.fromOffset(math.round(part.x.value), -1)
				setlabelalpha(part.slash, part.slashalpha.value)
				setlabelalpha(part.label, part.alpha.value)
			end
		end

		for _, name in allparts do
			local frame = create("Frame", {
				Name = name,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 400, 1, 0),
				Parent = overlay.content,
			})
			local slash = createlabel(frame, "/", "textdim")
			slash.Name = "slash"
			slash.Position = UDim2.fromOffset(-watermarkgap, -1)
			slash.Size = UDim2.new(0, watermarkgap, 1, 0)
			slash.TextXAlignment = Enum.TextXAlignment.Center

			local part = {
				name = name,
				frame = frame,
				label = createlabel(frame, "", "textdim"),
				slash = slash,
				width = 0,
				extratime = 0,
				x = overlay:addspring(edge),
				alpha = overlay:addspring(0, fadespeed),
				slashalpha = overlay:addspring(0, fadespeed),
			}
			parts[#parts + 1] = part
			partsbyname[name] = part

			library.onbounds(part.label, function()
				local width = math.ceil(part.label.TextBounds.X)
				if width > part.width then
					part.width = width
					overlay.update()
				end
			end)
		end

		local title = partsbyname.title.label
		title.FontFace = library.boldfont
		paint(title, "TextColor3", "text")
		setaccenttext(title, options.title or "spectral", options.accenttitle or "scripts")
		library:setbuild(options.build)
		library.addinfolabel(partsbyname.uid.label, { "uid" })
		library.addinfolabel(partsbyname.build.label, { "build" })

		local function settext(name, text)
			local part = partsbyname[name]
			part.label.Text = text

			-- shrinks only after it's been shorter for a while, so 99 and 100 taking turns doesn't move anything
			local width = math.ceil(part.label.TextBounds.X)
			part.extratime = width < part.width and part.extratime + 1 or 0
			if width > part.width or part.extratime > 6 then
				part.width, part.extratime = width, 0
				overlay.update()
			end
		end

		local function updatetexts(fps)
			-- these stay the same, but they get wider when the font finishes loading
			for _, name in { "title", "uid", "build" } do
				settext(name, partsbyname[name].label.Text)
			end
			settext("fps", string.format("%d fps", fps))
			settext("ping", string.format("%d ms", getping()))
			settext("time", string.lower((string.gsub(os.date("%I:%M %p"), "^0", ""))))
		end

		local frames, started = 0, os.clock()
		connect(runservice.RenderStepped, function()
			frames = frames + 1
			local passed = os.clock() - started
			if passed >= 0.5 then
				updatetexts(math.round(frames / passed))
				frames, started = 0, os.clock()
			end
		end)

		updatetexts(0)
		overlay.update()
		overlay:step(0)
		updatevisibility()
		return overlay
	end

	-- a small box with buttons to hide the ui and to lock it in place, for phones and tablets
	-- windows add it by themselves there, calling this shows it on a computer too
	function library:mobilebuttons()
		if library.mobile then
			return library.mobile
		end

		local gripwidth, buttonwidth, height = 16, 74, 42
		local viewport = workspace.CurrentCamera.ViewportSize
		local width = gripwidth + (buttonwidth + buttongap) * 2 + 8
		local position = Vector2.new(viewport.X - width - 10, 10)
		local overlay = createoverlay("mobile buttons", position, width, height, { "hide", "lock" })
		overlay.isalways = true -- also there and draggable while the ui is closed
		overlay.gui.DisplayOrder = windoworder + 1 -- the window can't cover it

		-- dots on the left to drag it by
		for row = -1, 1 do
			for column = 0, 1 do
				create("Frame", {
					Name = "dot",
					BackgroundColor3 = "textdim",
					BorderSizePixel = 0,
					Position = UDim2.new(0, 5 + column * 5, 0.5, row * 6 - 1),
					Size = UDim2.fromOffset(2, 2),
					Parent = overlay.content,
				})
			end
		end

		local buttons = {
			hide = createbutton(overlay, overlay.content, {
				name = "hide ui",
				callback = function()
					library:toggle()
				end,
			}, 1, 2),
			lock = createbutton(overlay, overlay.content, {
				name = "lock ui",
				callback = function()
					library:setlocked(not library.locked)
				end,
			}, 2, 2),
		}

		function overlay.refresh()
			buttons.hide:set(library.open and "hide ui" or "show ui")
			buttons.lock:set(library.locked and "unlock ui" or "lock ui")
		end
		function overlay.draw() end
		function overlay.update()
			local x = gripwidth
			for _, name in overlay.allparts do
				local frame = buttons[name].frame
				frame.Visible = table.find(overlay.parts, name) ~= nil
				frame.Position = UDim2.new(0, x, 0, 5)
				frame.Size = UDim2.new(0, buttonwidth, 1, -10)
				x = x + (frame.Visible and buttonwidth + buttongap or 0)
			end
			overlay.isempty = #overlay.parts == 0
			overlay:setgoal(overlay.width, x + 6)
			updatevisibility()
		end

		library.mobile = overlay
		overlay.update()
		return overlay
	end

	-- a list of the hotkeys that are active right now, "inactive" is a part that shows the others too
	function library:hotkeylist(options)
		local viewport = workspace.CurrentCamera.ViewportSize
		local position = Vector2.new(10, math.floor(viewport.Y * 0.4))
		local overlay = createoverlay("hotkeys", position, listwidth, listheader, { "key", "mode", "inactive" })
		overlay.enabled = options ~= nil and options.enabled == true
		overlay.parts = { "key", "mode" }

		local title = createlabel(overlay.content, "hotkeys", "text")
		title.FontFace = library.boldfont
		title.Position = UDim2.fromOffset(0, -1)
		title.Size = UDim2.new(1, 0, 0, listheader - accentheight - 4)
		title.TextXAlignment = Enum.TextXAlignment.Center

		local rows = {} -- by hotkey, made the first time it's shown

		local function createhotkeyrow(hotkey)
			local frame = create("Frame", {
				Name = hotkey.name,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -edge * 2, 0, rowheight),
				Visible = false,
				Parent = overlay.content,
			})
			local value = createlabel(frame, "", "accent")
			value.TextXAlignment = Enum.TextXAlignment.Right
			local row = {
				frame = frame,
				name = createlabel(frame, hotkey.name, "text"),
				value = value,
				islit = true,
				y = overlay:addspring(0),
				alpha = overlay:addspring(0, fadespeed),
			}
			rows[hotkey] = row

			for _, label in { row.name, value } do
				library.onbounds(label, function()
					overlay.update()
				end)
			end
			return row
		end

		function overlay.update()
			local hasinactive = table.find(overlay.parts, "inactive")
			local haskey, hasmode = table.find(overlay.parts, "key"), table.find(overlay.parts, "mode")
			local count, width = 0, listwidth

			for _, hotkey in hotkeys do
				local row = rows[hotkey]
				local isvisible = (hotkey.active or hasinactive) and (hotkey.key ~= nil or hotkey.mode == "always")

				if isvisible then
					row = row or createhotkeyrow(hotkey)
					local y = listheader - accentheight - 4 + count * rowheight
					count = count + 1

					if row.alpha.value == 0 then
						snapspring(row.y, y) -- fades in where it belongs
					end
					overlay:setgoal(row.y, y)

					local texts = {}
					if haskey and hotkey.key then
						texts[1] = getkeyname(hotkey.key)
					end
					if hasmode then
						texts[#texts + 1] = hotkey.mode
					end
					row.value.Text = table.concat(texts, " ~ ")

					if row.islit ~= hotkey.active then
						row.islit = hotkey.active
						fadetext(row.name, row.islit and "text" or "textdim")
						fadetext(row.value, row.islit and "accent" or "textdim")
					end
					local textwidth = row.name.TextBounds.X + row.value.TextBounds.X
					width = math.max(width, math.ceil(textwidth) + edge * 2 + 20)
				end
				if row then
					overlay:setgoal(row.alpha, isvisible and 1 or 0)
				end
			end

			overlay:setgoal(overlay.width, width)
			overlay:setgoal(overlay.height, listheader + (count > 0 and count * rowheight + 4 or 0))
		end

		function overlay.draw()
			for _, row in rows do
				row.frame.Visible = row.alpha.value > 0.01
				row.frame.Position = UDim2.fromOffset(edge, math.round(row.y.value))
				setlabelalpha(row.name, row.alpha.value)
				setlabelalpha(row.value, row.alpha.value)
			end
		end

		hotkeyhooks[#hotkeyhooks + 1] = overlay.update
		overlay.update()
		updatevisibility()
		return overlay
	end

	local pixeltextsize = 8 -- a pixel of minecraftia is one on the screen then, it's blurry at others

	local function loadpixelfont()
		local path = assetfolder .. "/minecraftia.json"
		local face = {
			name = "Regular",
			weight = 400,
			style = "normal",
			assetId = getcustomasset(getasset(repourl, "minecraftia.ttf", "\0\1\0\0")),
		}
		writefile(path, httpservice:JSONEncode({ name = "minecraftia", faces = { face } }))
		return Font.new(getcustomasset(path))
	end

	-- the script's name under the crosshair in a color of its own, with light running through it
	-- letters hop when the light gets to them and it leaves sparks behind. the hotkeys that are active are listed under it
	-- options are title, accenttitle, color and light, which is the color of the light
	function library:indicator(options)
		options = options or {}
		local isloaded, pixelfont = pcall(loadpixelfont)
		if not isloaded then
			warn("using verdana instead of minecraftia: " .. tostring(pixelfont))
			pixelfont = library.boldfont
		end

		local viewport = workspace.CurrentCamera.ViewportSize
		local text = (options.title or "spectral") .. (options.accenttitle or "scripts")
		local white, margin, lineheight = Color3.new(1, 1, 1), 24, 11 -- the margin is where the sparks are
		local position = Vector2.new((viewport.X - 200) / 2, math.floor(viewport.Y / 2) + 14)
		local overlay = createoverlay("indicator", position, 200, 40, { "sparks", "status" }, true)
		overlay.enabled = options.enabled == true
		overlay.parts = { "sparks", "status" } -- the name, and a line under it when a script sets one
		overlay.ismiddle = true -- it stays at the same distance from the crosshair
		overlay.gui.DisplayOrder = toporder
		overlay.animation, overlay.speed = "flow", 100
		overlay.color, overlay.light = options.color or Color3.fromRGB(157, 157, 255), options.light or white

		local clock, age = 0, 0 -- age is how long it has been on the screen
		local width, height = 0, 9 -- of the name

		local function createtext(name, letters)
			local label = create("TextLabel", {
				Name = name,
				BackgroundTransparency = 1,
				FontFace = pixelfont,
				Text = letters,
				TextColor3 = white,
				TextSize = pixeltextsize,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = overlay.content,
			})
			local stroke = create("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Miter,
				Parent = label,
			})
			return label, stroke
		end

		local letters = {}
		for index = 1, #text do
			local label, stroke = createtext("letter", text:sub(index, index))
			letters[index] = { label = label, stroke = stroke, x = 0, middle = 0 }
		end

		-- where the light is from 0 to 1, it runs through the name and then waits a moment
		local periods = { flow = 1.9, wave = 1.6, pulse = 2.4, none = 1 }
		local function gethead(moment)
			return overlay.animation == "flow" and moment / 1.25 * 1.7 - 0.25 or nil
		end

		-- how white a place in the name is, and how high its letter hops
		local function getlight(place, moment)
			local animation = overlay.animation
			if animation == "flow" then
				local ahead = place - gethead(moment)
				return math.exp(-(ahead / (ahead > 0 and 0.05 or 0.2)) ^ 2), math.exp(-(ahead / 0.075) ^ 2)
			elseif animation == "wave" then
				local light = (0.5 + 0.5 * math.cos((place - moment / periods.wave) * math.pi * 2)) ^ 3
				return light, light
			end
			return animation == "pulse" and 0.4 - 0.4 * math.cos(moment / periods.pulse * math.pi * 2) or 0, 0
		end

		-- every moment is only mixed once until a color changes
		local moments = {}
		local function getmoment()
			local index = math.floor(clock % periods[overlay.animation] * 60)
			local moment = moments[index]
			if not moment then
				local time = index / 60
				moment = { colors = {}, hops = {}, head = gethead(time) }
				for letter, item in letters do
					local light, hop = getlight(item.middle, time)
					moment.colors[letter] = overlay.color:Lerp(overlay.light, light)
					moment.hops[letter] = math.round(hop * 2)
				end
				moments[index] = moment
			end
			return moment
		end
		local function forget()
			table.clear(moments)
		end

		function overlay:setcolors(color, light)
			self.color, self.light = color or self.color, light or self.light
			forget()
		end

		-- sparks fly off the light and go from its color to the name's while they fade
		local sparks, sparkwait = {}, 0
		for index = 1, 26 do
			sparks[index] = {
				frame = create("Frame", {
					Name = "spark",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.fromOffset(1, 1),
					ZIndex = 2,
					Parent = overlay.content,
				}),
				age = 1,
				life = 1,
			}
		end
		local function stepsparks(delta, head)
			local isthrown = head ~= nil and head > 0 and head < 1
			sparkwait = table.find(overlay.parts, "sparks") and sparkwait + delta * (isthrown and 32 or 7) or 0

			for _, spark in sparks do
				if spark.age >= 1 and sparkwait >= 1 then
					sparkwait = sparkwait - 1
					spark.age, spark.life = 0, 0.45 + math.random() * 0.55
					spark.x = margin + width * (isthrown and head or math.random())
					spark.y = margin / 2 + height * (0.2 + math.random() * 0.4)
					spark.speedx = isthrown and math.random(-34, 12) or math.random(-6, 6)
					spark.speedy = isthrown and -math.random(16, 52) or -math.random(8, 20)
				end
				if spark.age < 1 then
					spark.age = math.min(spark.age + delta / spark.life, 1)
					local slow = 1 - spark.age * 0.6 -- they lose speed on the way
					spark.x = spark.x + spark.speedx * slow * delta
					spark.y = spark.y + spark.speedy * slow * delta
					spark.frame.Position = UDim2.fromOffset(math.round(spark.x), math.round(spark.y))
					spark.frame.BackgroundColor3 = overlay.light:Lerp(overlay.color, spark.age)
					spark.frame.BackgroundTransparency = spark.age * spark.age
				end
			end
		end

		-- the letters drop in one after the other when it's shown, in the light's color first
		local function stepletters(moment)
			for index, letter in letters do
				local share = math.clamp((age - index * 0.04) / 0.3, 0, 1)
				local rest = (1 - share) ^ 3
				local color, y = moment.colors[index], margin / 2 - moment.hops[index] - math.round(rest * 8)
				if share < 1 then
					color = color:Lerp(overlay.light, 1 - share)
				end
				if letter.y ~= y or letter.shownx ~= letter.x then
					letter.y, letter.shownx = y, letter.x
					letter.label.Position = UDim2.fromOffset(letter.x, y)
				end
				if letter.color ~= color then
					letter.color = color
					letter.label.TextColor3 = color
				end
				if letter.share ~= share then
					letter.share = share
					letter.label.TextTransparency = 1 - share
					letter.stroke.Transparency = 1 - share * 0.85
				end
			end
		end

		-- lines under the name, a script says what they read with overlay:setstatus
		local status, statusrows = {}, {}
		local function createrow(name)
			local label = createtext("status", "")
			label.Size = UDim2.new(1, 0, 0, lineheight)
			label.TextXAlignment = Enum.TextXAlignment.Center
			statusrows[name] = { label = label, x = overlay:addspring(0), y = overlay:addspring(0), alpha = overlay:addspring(0, fadespeed) }
			return statusrows[name]
		end

		-- a text, or a list of { name, text } for more lines. a line with the same name stays the same one, so it slides
		-- when others come and go. nothing takes them away again
		function overlay:setstatus(lines)
			if type(lines) ~= "table" then
				lines = lines ~= nil and lines ~= "" and { { name = "status", text = lines } } or {}
			end
			local ischanged = #lines ~= #status
			for index, line in lines do
				local before = status[index]
				ischanged = ischanged or before.name ~= line.name or before.text ~= line.text
			end
			if not ischanged then
				return
			end
			status = lines
			for _, line in lines do
				(statusrows[line.name] or createrow(line.name)).label.Text = line.text
			end
			self.update()
		end

		-- where a line comes from and goes back to, away from its place
		local lineways = { up = { 0, 6 }, down = { 0, -8 }, left = { -36, 0 }, right = { 36, 0 }, sides = { 36, 0 }, fade = { 0, 0 } }
		overlay.lines = "up"
		local function getaway(index)
			local way = lineways[overlay.lines]
			return overlay.lines == "sides" and index % 2 == 0 and -way[1] or way[1], way[2]
		end

		function overlay.update()
			width = 0
			for _, letter in letters do
				letter.label.Size = UDim2.fromOffset(height, height)
				letter.x = margin + width
				letter.bounds = letter.label.TextBounds.X
				width = width + letter.bounds
			end
			for _, letter in letters do
				letter.middle = (letter.x - margin + letter.bounds / 2) / math.max(width, 1)
			end
			forget()

			overlay:setgoal(overlay.width, width + margin * 2)
			local under = margin / 2 + height + 3

			local count, isshown = 0, {}
			for _, line in table.find(overlay.parts, "status") and status or {} do
				local row, y = statusrows[line.name], under + count * lineheight
				if row.alpha.value == 0 then
					row.index = count
					local awayx, awayy = getaway(count)
					snapspring(row.x, awayx)
					snapspring(row.y, y + awayy)
				end
				row.isshown = true
				overlay:setgoal(row.x, 0)
				overlay:setgoal(row.y, y)
				isshown[line.name] = true
				count = count + 1
			end
			for name, row in statusrows do
				overlay:setgoal(row.alpha, isshown[name] and 1 or 0)
				if row.isshown and not isshown[name] then
					row.isshown = false
					local awayx, awayy = getaway(row.index)
					overlay:setgoal(row.x, awayx)
					overlay:setgoal(row.y, row.y.goal + awayy)
				end
			end
			overlay:setgoal(overlay.height, under + count * lineheight + 6)
		end

		-- the lines start in the name's color and turn white
		function overlay.draw()
			for _, row in statusrows do
				local alpha = row.alpha.value
				row.label.Visible = alpha > 0.01
				row.label.Position = UDim2.fromOffset(math.round(row.x.value), math.round(row.y.value))
				row.label.TextColor3 = overlay.color:Lerp(white, math.clamp(alpha, 0, 1) ^ 3)
				setlabelalpha(row.label, alpha)
			end
		end

		function overlay.addcolors(toggle)
			for _, key in { "color", "light" } do
				toggle:colorpicker({
					name = key,
					default = overlay[key],
					alpha = false,
					callback = function(value)
						overlay[key] = value
						forget()
					end,
				})
			end
		end

		function overlay.addoptions(settings)
			settings:dropdown({
				name = "animation",
				items = { "flow", "wave", "pulse", "none" },
				default = overlay.animation,
				callback = function(animation)
					overlay.animation = animation or overlay.animation
					clock = 0
					forget()
				end,
			})
			settings:slider({
				name = "speed",
				min = 10,
				max = 300,
				step = 10,
				default = overlay.speed,
				suffix = "%",
				callback = function(speed)
					overlay.speed = speed
				end,
			})
			settings:dropdown({
				name = "lines slide",
				items = { "up", "down", "left", "right", "sides", "fade" },
				default = overlay.lines,
				tooltip = "how the lines under the name come and go",
				callback = function(way)
					overlay.lines = way or overlay.lines
				end,
			})
		end

		local waited = 0
		connect(runservice.RenderStepped, function(delta)
			if not overlay.gui.Enabled then
				age = 0
				return
			end
			waited = waited + delta
			if waited < 1 / 61 then
				return
			end
			delta, waited = math.min(waited, 0.1), 0
			age = age + delta
			clock = clock + delta * overlay.speed / 100

			local moment = getmoment()
			stepletters(moment)
			stepsparks(delta, moment.head)
		end)

		for _, letter in letters do
			library.onbounds(letter.label, overlay.update)
		end
		overlay.update()
		overlay:step(0)
		overlay:setposition((viewport.X - overlay.size.X) / 2, position.Y)
		updatevisibility()
		return overlay
	end

	local radarheight = 2500 -- how far above you the map is seen from, the sky's haze hides it from further away
	local terrainpixels = 128 -- the size of the terrain picture

	-- the map from above with you in the middle, up is always north and only your arrow turns
	-- it's made from copies of the parts around you, so it looks the same as the real map
	-- options are size in pixels, range in studs from the middle to the side, getself and getplayers
	function library:radar(options)
		options = options or {}
		local players = cloneref(game:GetService("Players"))
		local assetservice = cloneref(game:GetService("AssetService"))
		local localplayer = players.LocalPlayer
		local size, range = 200, 150
		local overlay = createoverlay("radar", Vector2.new(10, 70), size, size, { "map", "players" })
		overlay.enabled = options.enabled == true
		overlay.content.Active = false

		local map = create("Frame", {
			Name = "map",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Parent = overlay.content,
		})
		local camera = create("Camera", {})
		map.ZIndex = 2
		-- terrain is under the parts, and over the ones it covers
		local terrainlayers = {}
		for index, zindex in { 1, 3 } do
			local label = create("ImageLabel", {
				Name = "terrain",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = zindex,
				Parent = overlay.content,
			})
			terrainlayers[index] = { label = label, pixels = buffer.create(terrainpixels * terrainpixels * 4) }
		end
		local view = create("ViewportFrame", {
			Name = "view",
			Ambient = Color3.fromRGB(150, 150, 150),
			BackgroundTransparency = 1,
			CurrentCamera = camera,
			LightColor = Color3.fromRGB(140, 140, 140),
			LightDirection = Vector3.new(-0.4, -1, -0.3),
			Size = UDim2.fromScale(1, 1),
			Parent = map,
		})
		camera.Parent = view

		local images = {}
		local function createimage(imagesize, label)
			local iscreated, image = pcall(function()
				return assetservice:CreateEditableImage({ Size = imagesize })
			end)
			if iscreated and image then
				images[#images + 1] = image
				library.keepdrawn(image)
				label.ImageContent = Content.fromObject(image)
				return image
			end
			return nil
		end

		-- you, the only thing that turns
		local arrow = create("ImageLabel", {
			Name = "arrow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = getimage("arrow.png", ""),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 6,
			Parent = overlay.content,
		})
		create("ImageLabel", {
			Name = "fill",
			BackgroundTransparency = 1,
			Image = getimage("arrowfill.png", ""),
			ImageColor3 = "accent",
			Size = UDim2.fromScale(1, 1),
			ZIndex = 7,
			Parent = arrow,
		})

		-- stays at the top because the map never turns
		local north = create("TextLabel", {
			Name = "north",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = library.boldfont,
			Position = UDim2.new(0.5, 0, 0, 4),
			Size = UDim2.fromOffset(16, 16),
			Text = "N",
			TextColor3 = "text",
			TextSize = textsize,
			ZIndex = 5,
			Parent = overlay.content,
		})
		create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.3, Parent = north })

		-- the map is twice as big as the radar and only moves, it's drawn again when you get close to its side
		local center = nil -- where the middle of the map is
		local records, bypart = {}, {} -- every part in the game, and its copy if it's close enough
		local cursor, isloaded = 1, false
		local terrain = {} -- row is the one that's being drawn, center is where the finished picture belongs

		local function getscale()
			return size / 2 / range -- pixels per stud
		end

		local function addpart(part)
			if part:IsA("BasePart") and not part:IsA("Terrain") and not bypart[part] then
				local record = { part = part }
				records[#records + 1] = record
				bypart[part] = record
			end
		end

		local function dropcopy(record)
			if record.copy then
				record.copy:Destroy()
				record.copy = nil
			end
		end

		-- swept away the next time it's looked at
		local function removepart(part)
			local record = bypart[part]
			if record then
				bypart[part] = nil
				record.isgone = true
				dropcopy(record)
			end
		end

		-- characters and what's in your hands move all the time, they aren't part of the map
		local function ismap(part)
			local parent = part.Parent
			while parent and parent ~= game do
				if parent:IsA("Camera") or parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") then
					return false
				end
				parent = parent.Parent
			end
			return true
		end

		-- only what you can see of it, without scripts, sounds or tags the game could react to
		local function copypart(part)
			local iscopied, copy = pcall(part.Clone, part)
			if not iscopied or not copy then
				return nil
			end
			for _, child in copy:GetDescendants() do
				if not (child:IsA("DataModelMesh") or child:IsA("Decal") or child:IsA("SurfaceAppearance")) then
					child:Destroy()
				end
			end
			for _, tag in copy:GetTags() do
				copy:RemoveTag(tag)
			end
			copy.Anchored = true
			copy.Parent = view
			return copy
		end

		-- keeps the copy of one part up to date, returns false when it's not needed anymore
		local function checkpart(record)
			local part = record.part
			if record.isgone then
				return false
			end
			local cframe, partsize, transparency = part.CFrame, part.Size, part.Transparency
			local length = partsize.Magnitude
			local offset = cframe.Position - center
			-- half a map further than what's drawn, so it's ready before you get there
			local isneeded = math.max(math.abs(offset.X), math.abs(offset.Z)) - length / 2 < range * 3
				and length * getscale() > 1
				and (transparency < 1 or part:FindFirstChildWhichIsA("Decal") ~= nil)
			if not isneeded then
				dropcopy(record)
				return true
			end

			local copy, color = record.copy, part.Color
			if not copy then
				if record.isbroken then
					return true
				elseif not ismap(part) then
					bypart[part] = nil
					return false
				end
				record.copy = copypart(part)
				record.isbroken = record.copy == nil
			elseif record.cframe ~= cframe or record.size ~= partsize then
				copy.Size = partsize
				copy.CFrame = cframe
			end
			copy = record.copy
			if copy and (record.color ~= color or record.transparency ~= transparency) then
				copy.Color = color
				copy.Transparency = transparency
			end
			record.cframe, record.size, record.color, record.transparency = cframe, partsize, color, transparency
			return true
		end

		-- goes through a few parts each frame, so it never makes the game slower
		local function sweep(seconds)
			local started, count = os.clock(), 0
			while count < #records and os.clock() - started < seconds do
				if cursor > #records then
					cursor, isloaded = 1, true
				end
				if checkpart(records[cursor]) then
					cursor = cursor + 1
				else
					records[cursor] = records[#records]
					records[#records] = nil
				end
				count = count + 1
			end
			if cursor > #records then
				cursor, isloaded = 1, true
			end
		end

		-- viewports can't show terrain, so it's drawn as pictures with rays from above
		local down = Vector3.new(0, -radarheight * 2, 0)
		local groundparams, partparams = RaycastParams.new(), RaycastParams.new()
		groundparams.FilterType = Enum.RaycastFilterType.Include
		groundparams.FilterDescendantsInstances = { workspace.Terrain }
		groundparams.IgnoreWater = false
		partparams.FilterDescendantsInstances = { workspace.Terrain }

		-- if the highest part you can see there is under the terrain
		local function iscovering(origin, ground)
			for _ = 1, 6 do
				local result = workspace:Raycast(origin, down, partparams)
				if not result or result.Position.Y > ground.Y and result.Instance.Transparency < 1 then
					return false
				elseif result.Instance.Transparency < 1 then
					return true
				end
				origin = result.Position - Vector3.new(0, 0.05, 0) -- goes on through invisible ones
			end
			return false
		end

		local function drawterrain(seconds)
			local ground, started = workspace.Terrain, os.clock()
			local step = terrain.range * 4 / terrainpixels
			local under, over = terrainlayers[1].pixels, terrainlayers[2].pixels
			while terrain.row < terrainpixels and os.clock() - started < seconds do
				for column = 0, terrainpixels - 1 do
					local x = (column + 0.5 - terrainpixels / 2) * step
					local z = (terrain.row + 0.5 - terrainpixels / 2) * step
					local origin = terrain.nextcenter + Vector3.new(x, radarheight, z)
					local result = workspace:Raycast(origin, down, groundparams)
					local index = (terrain.row * terrainpixels + column) * 4
					local pixel = 0
					if result then
						local iswater = result.Material == Enum.Material.Water
						local color = iswater and ground.WaterColor or ground:GetMaterialColor(result.Material)
						local light = 0.55 + 0.45 * math.max(result.Normal:Dot(Vector3.new(0.36, 0.89, 0.27)), 0)
						color = Color3.new(color.R * light, color.G * light, color.B * light)
						pixel = 0xff000000 + bit32.byteswap(tonumber(color:ToHex(), 16) * 256)
					end
					buffer.writeu32(under, index, pixel)
					buffer.writeu32(over, index, result and iscovering(origin, result.Position) and pixel or 0)
				end
				terrain.row = terrain.row + 1
			end

			if terrain.row >= terrainpixels then
				terrain.row = nil
				terrain.center, terrain.drawnrange = terrain.nextcenter, terrain.range
				local imagesize = Vector2.one * terrainpixels
				for _, layer in terrainlayers do
					layer.image = layer.image or createimage(imagesize, layer.label)
					if layer.image then
						layer.image:WritePixelsBuffer(Vector2.zero, imagesize, layer.pixels)
					end
				end
			end
		end

		local function recenter(position)
			center = position
			camera.FieldOfView = math.deg(math.atan(range * 2 / radarheight)) * 2
			camera.CFrame = CFrame.fromMatrix(
				center + Vector3.new(0, radarheight, 0),
				Vector3.xAxis,
				-Vector3.zAxis, -- north is up
				Vector3.yAxis
			)
			terrain.hascells = terrain.hascells or workspace.Terrain:CountCells() > 0
			if terrain.hascells then
				terrain.nextcenter, terrain.range, terrain.row = center, range, 0
			end
		end

		local function getself()
			if options.getself then
				return options.getself()
			end
			local character = localplayer.Character
			local root = character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
			return root and root.CFrame
		end

		local function getplayers()
			if options.getplayers then
				return options.getplayers()
			end
			local list = {}
			for _, player in players:GetPlayers() do
				local character = player ~= localplayer and player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = root and character:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health > 0 then
					local isteammate = player.Team ~= nil and player.Team == localplayer.Team
					list[#list + 1] = { position = root.Position, isteammate = isteammate }
				end
			end
			return list
		end

		local dots = {}
		local function updatedots(position)
			local count = 0
			if table.find(overlay.parts, "players") then
				for _, player in getplayers() do
					local offset = player.position - position
					if math.max(math.abs(offset.X), math.abs(offset.Z)) < range then
						count = count + 1
						local dot = dots[count]
						if not dot then
							dot = create("Frame", {
								Name = "player",
								AnchorPoint = Vector2.new(0.5, 0.5),
								BorderSizePixel = 0,
								Size = UDim2.fromOffset(6, 6),
								ZIndex = 4,
								Parent = overlay.content,
							})
							create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = dot })
							create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.3, Parent = dot })
							dots[count] = dot
						end
						dot.BackgroundColor3 = player.color or library.theme[player.isteammate and "accent" or "risky"]
						local x, y = math.round(offset.X * getscale()), math.round(offset.Z * getscale())
						dot.Position = UDim2.new(0.5, x, 0.5, y)
						dot.Visible = true
					end
				end
			end
			for index = count + 1, #dots do
				dots[index].Visible = false
			end
		end

		-- puts something that's centered on a place in the game where it belongs on the radar
		local function place(object, middle, position)
			local offset = (middle - position) * getscale()
			object.Position = UDim2.new(0.5, math.round(offset.X), 0.5, math.round(offset.Z))
		end

		local function update()
			if not overlay.gui.Enabled then
				return
			end
			local cframe = getself() or workspace.CurrentCamera.CFrame
			local position, look = cframe.Position, cframe.LookVector
			if math.abs(look.X) + math.abs(look.Z) > 0.01 then
				arrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
			end

			local isshown = table.find(overlay.parts, "map") ~= nil
			map.Visible = isshown
			for _, layer in terrainlayers do
				layer.label.Visible = isshown and terrain.center ~= nil
			end
			if isshown then
				local offset = center and position - center
				if
					not offset
					or math.max(math.abs(offset.X), math.abs(offset.Z)) > range * 0.8
					or math.abs(offset.Y) > 50
				then
					recenter(position)
				end
				sweep(isloaded and 0.0001 or 0.004)
				if terrain.row then
					drawterrain(0.001)
				end
				place(map, center, position)
				if terrain.center then
					local pixels = math.round(terrain.drawnrange * 4 * getscale())
					for _, layer in terrainlayers do
						place(layer.label, terrain.center, position)
						layer.label.Size = UDim2.fromOffset(pixels, pixels)
					end
				end
			end
			updatedots(position)
		end

		-- how many studs it shows from the middle to the side
		function overlay:setrange(studs)
			range = math.clamp(studs, 25, 600)
			self.range = range
			center = nil
		end

		-- how many pixels wide and high it is
		function overlay:setsize(pixels)
			size = math.clamp(math.round(pixels), 100, 500)
			snapspring(self.width, size + 4) -- 4 for the borders
			snapspring(self.height, size + 4 + accentheight)
			self:resize()
			self:setposition(self.position.X, self.position.Y)
			map.Size = UDim2.fromOffset(size * 2, size * 2)
			center = nil
		end

		function overlay.update() end
		function overlay.draw() end

		-- its own options in the ui settings
		function overlay.addoptions(settings)
			settings:slider({
				name = "size",
				min = 100,
				max = 500,
				step = 10,
				default = size,
				suffix = "px",
				callback = function(value)
					overlay:setsize(value)
				end,
			})
			settings:slider({
				name = "range",
				min = 25,
				max = 600,
				step = 5,
				default = range,
				suffix = " studs",
				tooltip = "how far it shows from you to its side",
				callback = function(value)
					overlay:setrange(value)
				end,
			})
		end

		for _, instance in workspace:GetDescendants() do
			addpart(instance)
		end
		connect(workspace.DescendantAdded, function(instance)
			addpart(instance)
			if instance:IsA("Humanoid") and instance.Parent then -- its parts can come before it
				for _, part in instance.Parent:GetDescendants() do
					removepart(part)
				end
			end
		end)
		connect(workspace.DescendantRemoving, removepart)
		connect(runservice.RenderStepped, update)
		library:onunload(function()
			for _, image in images do
				image:Destroy()
			end
		end)

		overlay:setrange(options.range or range)
		overlay:setsize(options.size or size)
		updatevisibility()
		return overlay
	end

	local notificationwidth = 260
	local notificationmargin = 16 -- space to the corner of the screen
	local notificationgap = 8
	local maxnotifications = 6 -- the oldest one leaves when there are more
	local maxrowwidth = 420 -- the compact and log styles are as wide as their text until here
	local lineheight, rowgap = 20, 8 -- of those two styles
	local timerdelay = 0.1 -- how often the timer style shows a new time
	local notifications = library.notifications

	local notificationclass = {}
	notificationclass.__index = notificationclass

	-- the newest is in the corner and the older ones move away from it
	local function layoutnotifications()
		local y = notificationmargin
		for index = #notifications, 1, -1 do
			local notification = notifications[index]
			if not notification.isclosing then
				notification.y.goal = y
				y = y + notification.height + (notification.gap or notificationgap)
			end
		end
	end

	-- the title and the text under it, the styles with a box around them start with this
	local function addtexts(notification, surface, options, x, y)
		local title = createlabel(surface, options.title or "spectral", "text")
		title.FontFace = library.boldfont
		title.Position = UDim2.fromOffset(x, y)
		title.Size = UDim2.new(1, -x - edge, 0, headerheight)
		title.TextTruncate = Enum.TextTruncate.AtEnd
		notification.title = title

		if options.text then
			local label = createlabel(surface, options.text, "textdim")
			label.Position = UDim2.fromOffset(x, y + headerheight)
			label.Size = UDim2.new(1, -x - edge, 0, 400) -- tall enough to measure all of the text
			label.TextWrapped = true
			label.TextYAlignment = Enum.TextYAlignment.Top
			notification.label = label
		end
	end

	-- the title and the text next to each other, for the styles that are as wide as their text
	local function addrow(notification, surface, options, x)
		local title = createlabel(surface, options.title or "spectral", "accent")
		title.FontFace = library.boldfont
		title.Position = UDim2.fromOffset(x, 0)
		title.Size = UDim2.fromOffset(maxrowwidth, lineheight)
		notification.title = title

		if options.text then
			local label = createlabel(surface, options.text, "text")
			label.TextWrapped = true
			label.TextYAlignment = Enum.TextYAlignment.Top
			notification.label = label
		end
	end

	local function measurebox(notification, extra)
		local height = headerheight + extra + 4 -- 4 for the borders
		if notification.label then
			height = height + math.ceil(notification.label.TextBounds.Y) + edge
		end
		return notificationwidth, height
	end

	local function measurerow(notification, x)
		local title, label = notification.title, notification.label
		local width, height = x + math.ceil(title.TextBounds.X), lineheight
		if label then
			local left = width + rowgap
			local top = (lineheight - textsize) / 2
			label.Position = UDim2.fromOffset(left, top)
			label.Size = UDim2.fromOffset(math.max(maxrowwidth - left, 100), 400)
			width = left + math.ceil(label.TextBounds.X)
			height = math.max(height, math.ceil(label.TextBounds.Y) + top * 2)
		end
		return width, height
	end

	local function createbox()
		return createpanelframe(library.notificationgui, Vector2.zero, Vector2.new(notificationwidth, 0))
	end

	local bottombar = UDim2.new(0, 0, 1, -accentheight)

	-- how they can look, each one makes the frame and returns a function that measures it
	-- notification.bar gets smaller as time runs out, from its size to notification.barend
	local styles = {
		bar = function(notification, options)
			local frame, surface, bar = createbox()
			notification.frame, notification.bar = frame, bar
			notification.barend = UDim2.fromOffset(0, accentheight)
			addtexts(notification, surface, options, edge, accentheight)
			return function()
				return measurebox(notification, accentheight)
			end
		end,

		side = function(notification, options)
			local frame, surface, bar = createbox()
			bar.Size = UDim2.new(0, accentheight, 1, 0)
			local gradient = bar:FindFirstChildWhichIsA("UIGradient", true)
			if gradient then
				gradient.Rotation = 90
			end
			notification.frame, notification.bar, notification.isupright = frame, bar, true
			notification.barend = UDim2.fromOffset(accentheight, 0)
			addtexts(notification, surface, options, accentheight + edge, 0)
			return function()
				return measurebox(notification, 0)
			end
		end,

		line = function(notification, options)
			local frame, surface, bar = createbox()
			bar.Position = bottombar
			notification.frame, notification.bar = frame, bar
			notification.barend = UDim2.fromOffset(0, accentheight)
			addtexts(notification, surface, options, edge, 0)
			paint(notification.title, "TextColor3", "accent")
			return function()
				return measurebox(notification, accentheight)
			end
		end,

		compact = function(notification, options)
			local frame, surface, bar = createbox()
			bar.Position = bottombar
			notification.frame, notification.bar = frame, bar
			notification.barend = UDim2.fromOffset(0, accentheight)
			addrow(notification, surface, options, edge)
			return function()
				local width, height = measurerow(notification, edge)
				return width + edge + 4, height + accentheight + 4 -- 4 for the borders
			end
		end,

		timer = function(notification, options)
			local frame, surface, bar = createbox()
			notification.frame, notification.bar = frame, bar
			addtexts(notification, surface, options, edge, accentheight)
			local timer = createlabel(surface, "", "textdim")
			timer.Position = UDim2.fromOffset(edge, accentheight)
			timer.Size = UDim2.new(1, -edge * 2, 0, headerheight)
			timer.TextXAlignment = Enum.TextXAlignment.Right
			notification.timer, notification.title.Size = timer, UDim2.new(1, -edge * 2 - 40, 0, headerheight)
			return function()
				return measurebox(notification, accentheight)
			end
		end,

		-- only text, straight on the screen
		log = function(notification, options)
			notification.frame = create("Frame", {
				BackgroundTransparency = 1,
				Parent = library.notificationgui,
			})
			notification.gap = 2
			addrow(notification, notification.frame, options, 0)
			return function()
				return measurerow(notification, 0)
			end
		end,
	}

	-- fits the size to the text, which also changes when the font finishes loading
	local function resizenotification(notification)
		local width, height = notification.measure()
		if width ~= notification.width or height ~= notification.height then
			notification.width, notification.height = width, height
			notification.frame.Size = UDim2.fromOffset(width, height)
			layoutnotifications()
		end
	end

	local function placenotification(notification)
		local spot = library.notificationspot
		local isleft, istop = string.find(spot, "left") ~= nil, string.find(spot, "top") ~= nil
		local x, y = notificationmargin - math.round(notification.x.value), math.round(notification.y.value)
		if istop then
			y = y + guiservice:GetGuiInset().Y -- below roblox's buttons
		end
		notification.frame.AnchorPoint = Vector2.new(isleft and 0 or 1, istop and 0 or 1)
		notification.frame.Position =
			UDim2.new(isleft and 0 or 1, isleft and x or -x, istop and 0 or 1, istop and y or -y)
	end

	-- the corner they show in, one of library.notificationspots
	function library:setnotificationspot(spot)
		if not table.find(library.notificationspots, spot) then
			error("there is no notification spot called " .. tostring(spot), 2)
		end
		library.notificationspot = spot
		for _, notification in notifications do
			placenotification(notification)
		end
	end

	-- how the next ones look, one of library.notificationstyles
	function library:setnotificationstyle(style)
		if not styles[style] then
			error("there is no notification style called " .. tostring(style), 2)
		end
		library.notificationstyle = style
	end

	-- slides it out, the ones above it move down
	function notificationclass:close()
		if not self.isclosing then
			self.isclosing = true
			self.x.goal = self.width + shadowsize + notificationmargin -- its shadow leaves the screen too
			layoutnotifications()
		end
	end

	-- changes the text, the height follows
	function notificationclass:set(text)
		if self.label and self.frame.Parent then
			self.label.Text = text
			resizenotification(self)
		end
	end

	local function removenotification(index)
		local notification = table.remove(notifications, index)
		local shineindex = notification.shine and table.find(library.shines, notification.shine)
		if shineindex then
			table.remove(library.shines, shineindex)
		end

		library.forget(notification.frame)
		for _, instance in notification.frame:GetDescendants() do
			library.forget(instance) -- otherwise every notification ever shown stays in memory
		end
		notification.frame:Destroy()
	end

	connect(runservice.RenderStepped, function(delta)
		if #notifications == 0 then
			return
		end

		local now = os.clock()
		for index = #notifications, 1, -1 do
			local notification = notifications[index]
			if now >= notification.closesat then
				notification:close()
			end
			if notification.timer and now >= notification.nexttime and notification.closesat < math.huge then
				notification.nexttime = now + timerdelay
				notification.timer.Text = string.format("%.1fs", math.max(notification.closesat - now, 0))
			end

			local ismovingx = stepspring(notification.x, delta)
			local ismovingy = stepspring(notification.y, delta)
			if ismovingx or ismovingy then
				placenotification(notification)
			elseif notification.isclosing then
				removenotification(index)
			end
		end
	end)

	-- shows or hides every message, they still count down while they're hidden
	function library:setnotifications(isshown)
		library.shownotifications = isshown
		updatevisibility()
	end

	-- shows a message in a corner, also while the ui is closed
	-- options are title, text, duration in seconds and style, click it while the ui is open to close it early
	function library:notify(options)
		local style = styles[options.style or library.notificationstyle]
		if not style then
			error("there is no notification style called " .. tostring(options.style), 2)
		end
		if not library.notificationgui then
			library.notificationgui = creategui(windoworder + 1)
		end

		local duration = options.duration or library.notificationtime
		local notification = setmetatable({
			width = 0,
			height = 0,
			closesat = os.clock() + duration,
			nexttime = 0,
			y = createspring(notificationmargin),
		}, notificationclass)
		notification.measure = style(notification, options)
		local frame, bar = notification.frame, notification.bar
		frame.Name = "notification"

		for _, label in { notification.title, notification.label } do
			label:GetPropertyChangedSignal("TextBounds"):Connect(function()
				resizenotification(notification)
			end)
		end

		-- the shine stays on what's left of the bar
		if bar and not notification.isupright then
			notification.shine = createshine(bar, sectionshinewidth, sectionshineglow, "notifications")
		end
		if notification.barend and duration < math.huge then
			animate(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = notification.barend })
		end

		frame.InputBegan:Connect(function(input)
			if library.open and ispressed(input) then
				notification:close()
			end
		end)

		notifications[#notifications + 1] = notification
		resizenotification(notification)
		notification.x = createspring(math.max(notification.width, notificationwidth) + shadowsize)
		notification.x.goal = 0
		placenotification(notification)

		local count = 0
		for index = #notifications, 1, -1 do
			if not notifications[index].isclosing then
				count = count + 1
				if count > maxnotifications then
					notifications[index]:close()
				end
			end
		end

		updatevisibility()
		return notification
	end
end

local makeresizable
do
	local screenmargin = 8 -- space that's left around a window that fills a small screen
	local mobiletop = 56 -- the mobile buttons are above this

	-- adds a corner to drag to something with a frame, a gui and a setsize
	function makeresizable(target)
		local touchsize = library.ismobile and 26 or 14 -- fingers need more room
		local grip = create("Frame", {
			Name = "grip",
			Active = true,
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(touchsize, touchsize),
			Visible = not library.locked,
			ZIndex = 15,
			Parent = target.frame,
		})
		library.grips[#library.grips + 1] = grip

		local dots = {}
		for index, spot in { Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1) } do
			dots[index] = create("Frame", {
				Name = "dot",
				BackgroundColor3 = "textdim",
				BorderSizePixel = 0,
				Position = UDim2.new(1, -5 - spot.X * 3, 1, -5 - spot.Y * 3),
				Size = UDim2.fromOffset(2, 2),
				Parent = grip,
			})
		end

		local ishovered, isdragged = false, false
		local function update()
			for _, dot in dots do
				paint(dot, "BackgroundColor3", (ishovered or isdragged) and "accent" or "textdim", hovertween)
			end
		end

		makepressable(target, grip, function(hovered)
			ishovered = hovered
			update()
		end, function(input)
			closepopup(target.window or target)
			isdragged = true
			update()
			if target.hold then
				target:hold(true)
			end

			local from, start = target.frame.AbsoluteSize, nil
			local limit = target.gui.AbsolutePosition + target.gui.AbsoluteSize - target.frame.AbsolutePosition
			startdrag(input, function(position)
				start = start or position
				local width, height = from.X + position.X - start.X, from.Y + position.Y - start.Y
				target:setsize(math.min(width, limit.X), math.min(height, limit.Y))
			end, function()
				isdragged = false
				update()
				if target.hold then
					target:hold(false)
				end
			end)
		end, true)
	end

	-- how big the window should be. on phones and tablets it's a part of the screen instead of a size in pixels,
	-- each orientation has its own part after it's resized
	function windowclass:getgoal(screen)
		if not library.ismobile then
			return self.size
		end

		local islandscape = screen.X >= screen.Y
		local share = self.shares[islandscape and "landscape" or "portrait"]
		local goal
		if share then
			goal = screen * share
		elseif islandscape then -- wide, with room for a preview beside it
			goal = Vector2.new(screen.X * 0.66, math.min(screen.Y * 0.82, screen.X * 0.46))
		else -- all of the width, with room for a preview under it
			goal = Vector2.new(screen.X, math.min(screen.Y * 0.45, screen.X))
		end
		return Vector2.new(
			math.round(math.clamp(goal.X, self.minsize.X, self.maxsize.X)),
			math.round(math.clamp(goal.Y, self.minsize.Y, self.maxsize.Y))
		)
	end

	-- makes the window as big as it should be, or as big as the screen allows
	function windowclass:fit()
		local screen = self.gui.AbsoluteSize
		if screen.X < 1 then
			return
		end

		local frame, old = self.frame, self.frame.Size
		local goal = self:getgoal(screen)
		local width = math.min(goal.X, screen.X - screenmargin * 2)
		local height = math.min(goal.Y, screen.Y - screenmargin * 2)

		-- turning the phone puts it back in its place
		local islandscape = screen.X >= screen.Y
		if library.ismobile and self.islandscape ~= islandscape then
			self.islandscape = islandscape
			local top = math.min(mobiletop, screen.Y - height - screenmargin)
			if islandscape then
				top = math.max(top, math.floor((screen.Y - height) / 2))
			end
			frame.Position = UDim2.fromOffset(screenmargin, top)
		end
		frame.Size = UDim2.fromOffset(width, height)
		frame.Position = UDim2.fromOffset(
			math.clamp(frame.Position.X.Offset, 0, math.max(screen.X - width, 0)),
			math.clamp(frame.Position.Y.Offset, 0, math.max(screen.Y - height, 0))
		)
		-- the pages that are hidden stay as big as the open one
		self.storage.Size = self.storage.Size + frame.Size - old
	end

	-- resizes the window, it stays between its minsize and maxsize
	function windowclass:setsize(width, height)
		local size = Vector2.new(
			math.round(math.clamp(width, self.minsize.X, self.maxsize.X)),
			math.round(math.clamp(height, self.minsize.Y, self.maxsize.Y))
		)
		local screen = self.gui.AbsoluteSize
		if not library.ismobile then
			self.size = size
		elseif screen.X > 0 then
			self.shares[screen.X >= screen.Y and "landscape" or "portrait"] = size / screen
		end
		self:fit()
	end

	-- the size on a computer and the ones on a phone are saved separately, so a config works on both
	function windowclass:getsaved()
		local saved = { width = self.size.X, height = self.size.Y }
		for name, share in self.shares do
			saved[name] = { share.X, share.Y }
		end
		return saved
	end

	function windowclass:setsaved(saved)
		local width, height = tonumber(saved.width) or self.size.X, tonumber(saved.height) or self.size.Y
		self.size = Vector2.new(width, height):Max(self.minsize):Min(self.maxsize)
		for _, name in { "landscape", "portrait" } do
			local share = saved[name]
			if type(share) == "table" and tonumber(share[1]) and tonumber(share[2]) then
				self.shares[name] = Vector2.new(tonumber(share[1]), tonumber(share[2]))
			end
		end
		self:fit()
	end

	-- moves one page a frame, so it's never felt. subtabs go out before the tab they're in, and in after it
	function windowclass:placepages()
		for _, tab in self.tabs do
			if not self.ismoving and library.placepage(tab) then
				return
			end
			for _, subtab in tab.tabs do
				if library.placepage(subtab) then
					return
				end
			end
			if library.placepage(tab) then
				return
			end
		end
		self.isplaced = true
	end

	-- pressing the window puts them all away at once, before it starts to move
	function windowclass:hold(isheld)
		self.isheld, self.movedat = isheld, os.clock()
		if isheld then
			self.ismoving, self.isplaced = true, false
			while not self.isplaced do
				self:placepages()
			end
		end
	end

	function windowclass:step()
		local position, size = self.frame.AbsolutePosition, self.frame.AbsoluteSize
		if position ~= self.lastposition or size ~= self.lastsize then
			self.lastposition, self.lastsize, self.movedat = position, size, os.clock()
			self.isplaced = self.isplaced and self.ismoving
			self.ismoving = true
		elseif self.ismoving and not self.isheld and os.clock() - self.movedat > 0.3 then
			self.ismoving, self.isplaced = false, false
		end
		if not self.isplaced then
			self:placepages()
		elseif library.open and not self.ismoving and not self.isready then
			self.isready = not library.buildshine()
		end
	end

	-- locks everything in place, or lets it be moved and resized again
	function library:setlocked(islocked)
		library.locked = islocked == true
		for _, grip in library.grips do
			grip.Visible = not library.locked
		end
		updatevisibility()
	end
end

-- the search, it finds options on every page and shows where they are
-- it's hidden until control and f are pressed, phones have a button for it
do
	local boxheight, boxwidth = 24, 320
	local maxresults = 8
	library.searchbuttonwidth = 56

	-- where an option is: its tab, the settings popups it's in, what to light up and the row on the page
	local function locate(entry)
		local section, popups = entry.section, {}
		local target, row = entry.frame, entry.frame
		while not section.tab do
			local toggle = section.parent or section.owner
			if not toggle then
				return nil -- the editor's buttons aren't on a page
			end
			if section.popup then
				table.insert(popups, 1, section.popup)
				row = toggle.holder
			elseif not (section.always or toggle.value) then
				-- it's folded away, so its toggle is shown instead
				table.clear(popups)
				target, row = toggle.holder, toggle.holder
			end
			section = toggle.section
		end
		return section.tab, popups, target, row
	end

	-- opens the page of an option, scrolls to it and lights it up
	local function reveal(entry)
		local tab, popups, target, row = locate(entry)
		if not tab then
			return
		end
		if tab.owner ~= tab.window then
			tab.owner:select()
		end
		tab:select()
		task.wait(0.05) -- the page has to be placed first

		local scroll = row:FindFirstAncestorOfClass("ScrollingFrame")
		if scroll then
			local y = row.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y
			local limit = math.max(scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y, 0)
			local goal = math.clamp(y - scroll.AbsoluteWindowSize.Y / 2, 0, limit)
			scroll.CanvasPosition = Vector2.new(0, math.round(goal))
			task.wait(0.05) -- scrolling closes popups
		end
		for _, popup in popups do
			if popup.button.Parent and not ispopupopen(popup) then
				openpopup(popup)
			end
			task.wait(0.05)
		end
		if not target.Parent then
			return
		end

		local light = create("Frame", {
			Name = "light",
			BackgroundColor3 = "accent",
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(-4, 0),
			Size = UDim2.new(1, 8, 1, 0),
			ZIndex = 10,
			Parent = target,
		})
		local tween = animate(light, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		})
		tween.Completed:Once(function()
			library.forget(light)
			light:Destroy()
		end)
	end

	-- the options that have every word in their name or place, the best ones first
	local function find(window, text)
		local words, results = {}, {}
		for word in string.gmatch(string.lower(text), "%S+") do
			words[#words + 1] = word
		end
		for index = #library.entries, 1, -1 do
			if not library.entries[index].frame.Parent then
				table.remove(library.entries, index) -- its extension was unloaded
			end
		end

		for index, entry in library.entries do
			local name = string.lower(entry.name)
			local place = string.lower(entry.section.path .. "/" .. entry.name .. "/" .. (entry.tooltip or ""))
			local score = 0
			for _, word in words do
				local start = string.find(name, word, 1, true)
				if start then
					score = score + (start == 1 and 3 or 2)
				elseif not string.find(place, word, 1, true) then
					score = -math.huge
				end
			end
			if score >= 0 and entry.section.window == window and not entry.option.sectionrow.ishidden then
				local tab = locate(entry)
				if tab then
					results[#results + 1] = { entry = entry, tab = tab, score = score, index = index }
				end
			end
		end
		table.sort(results, function(first, second)
			if first.score ~= second.score then
				return first.score > second.score
			end
			return first.index < second.index
		end)
		return results
	end

	-- control and f, it doesn't use hotkeys that are on f
	function library.issearchkey(input)
		return input.KeyCode == Enum.KeyCode.F
			and library.open
			and library.windows[1] ~= nil
			and library.windows[1].opensearch ~= nil
			and (
				userinputservice:IsKeyDown(Enum.KeyCode.LeftControl)
				or userinputservice:IsKeyDown(Enum.KeyCode.RightControl)
			)
	end

	function windowclass:addsearch(surface, header)
		local window = self
		local frame = create("Frame", {
			Name = "search",
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = "outline",
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 0.2, 0),
			Visible = false,
			ZIndex = 19, -- over the page and under popups
			Parent = self.frame,
		})
		local border = createlayer(frame, "border", 1)
		local control = createlayer(border, "control", 1)
		addshade(control)
		local box = create("TextBox", {
			Name = "text",
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			FontFace = library.font,
			Size = UDim2.fromScale(1, 1),
			Text = "",
			TextSize = textsize,
			TextTransparency = 1,
		})
		local focuscaret, getindex = createtyping(control, box, "search every option")
		local cover = create("Frame", {
			Name = "cover",
			Active = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 5,
			Parent = frame,
		})
		self.searchbox, self.searchframe = box, frame

		local ishovered, isfocused = false, false
		local function light()
			paint(border, "BackgroundColor3", (ishovered or isfocused) and "accent" or "border", hovertween)
		end

		local popup = createemptypopup(self, frame, 0, function() end)
		popup.isdropdown = true
		popup.iscentered = true
		local function layout()
			local width = math.min(boxwidth, self.frame.AbsoluteSize.X - 40)
			frame.Size = UDim2.fromOffset(width, boxheight)
			popup.width = width
			if ispopupopen(popup) then
				layoutpopup(popup)
			end
		end
		connect(self.frame:GetPropertyChangedSignal("AbsoluteSize"), layout)
		layout()

		buildpopup(popup)
		local holder = createholder(popup)
		local rows, results, selected = {}, {}, 1

		local function updaterows()
			for index, row in rows do
				local isselected = index == selected and #results > 0
				paint(row.frame, "BackgroundColor3", isselected and "rowselected" or "section", hovertween)
				local result = results[index]
				if result then
					library.riskylabels[row.name] = result.entry.isrisky or nil
				end
				fadetext(row.name, isselected and "accent" or "text")
			end
		end

		function self.closesearch()
			if frame.Visible then
				frame.Visible = false
				box.Text = ""
				box:ReleaseFocus()
				if ispopupopen(popup) then
					closepopup(self, popup.below)
				end
			end
		end
		function self.opensearch()
			closepopup(self)
			frame.Visible = true
			box:CaptureFocus()
		end

		local function pick(index)
			local result = results[index]
			if result then
				self.closesearch()
				task.spawn(reveal, result.entry)
			end
		end

		for index = 1, maxresults do
			local rowframe = create("Frame", {
				Name = "result",
				Active = true,
				BackgroundColor3 = "section",
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, (index - 1) * rowheight),
				Size = UDim2.new(1, 0, 0, rowheight),
				Parent = holder,
			})
			local name = createlabel(rowframe, "", "text")
			name.Position = UDim2.fromOffset(fieldpadding, -1)
			name.Size = UDim2.new(0.42, -fieldpadding, 1, 0)
			name.TextTruncate = Enum.TextTruncate.AtEnd
			local place = createlabel(rowframe, "", "textdim")
			place.Position = UDim2.new(0.42, 4, 0, -1)
			place.Size = UDim2.new(0.58, -4 - fieldpadding, 1, 0)
			place.TextTruncate = Enum.TextTruncate.AtEnd
			place.TextXAlignment = Enum.TextXAlignment.Right
			rows[index] = { frame = rowframe, name = name, place = place }

			listenpress(self, rowframe, function(isover)
				if isover and results[index] then
					selected = index
					updaterows()
				end
			end, function()
				pick(index)
			end)
		end

		local function update()
			if not string.find(box.Text, "%S") then
				if ispopupopen(popup) then
					closepopup(self, popup.below)
				end
				return
			end

			results, selected = find(self, box.Text), 1
			for index, row in rows do
				local result = results[index]
				row.frame.Visible = result ~= nil or (index == 1 and #results == 0)
				if result then
					local tab = result.tab
					row.name.Text = result.entry.name
					row.place.Text = tab.owner == self and tab.name or tab.owner.name .. " > " .. tab.name
				elseif index == 1 then
					row.name.Text, row.place.Text = "nothing found", ""
				end
			end
			updaterows()

			resizepopup(popup, math.clamp(#results, 1, maxresults) * rowheight + 4)
			if not ispopupopen(popup) then
				openpopup(popup)
			end
		end

		sectionclass.makeselectable({ window = self }, cover, box, getindex, function(isover)
			ishovered = isover
			light()
		end)
		connect(box.Focused, function()
			isfocused = true
			light()
			focuscaret(true)
			update()
		end)
		connect(box.FocusLost, function(isenter, input)
			isfocused = false
			light()
			focuscaret(false)
			if isenter then
				pick(selected)
			elseif input and input.KeyCode == Enum.KeyCode.Escape then
				self.closesearch()
			end
		end)
		connect(box:GetPropertyChangedSignal("Text"), function()
			if isfocused then
				update()
			end
		end)

		connect(userinputservice.InputBegan, function(input)
			local issearch = window == library.windows[1] and library.issearchkey(input)
			if issearch and frame.Visible then
				task.wait() -- so the f isn't left in it
				self.closesearch()
			elseif issearch then
				if not listening and not userinputservice:GetFocusedTextBox() then
					task.wait() -- so the f isn't typed in it
					self.opensearch()
				end
			elseif box:IsFocused() then
				local count = math.min(#results, maxresults)
				local step = input.KeyCode == Enum.KeyCode.Down and 1 or input.KeyCode == Enum.KeyCode.Up and -1
				if step and count > 0 then
					selected = (selected - 1 + step) % count + 1
					updaterows()
				end
			end

			-- pressing anywhere else closes it
			if frame.Visible and ispressed(input) and not isinside(frame, input.Position) then
				if not (ispopupopen(popup) and isinside(popup.clip, input.Position)) then
					self.closesearch()
				end
			end
		end)

		-- there's no keyboard to open it with on a phone
		if library.ismobile then
			local button = createlabel(surface, "search", "textdim")
			button.Active = true
			button.AnchorPoint = Vector2.new(1, 0)
			button.Position = UDim2.new(1, -edge, 0, accentheight)
			button.Size = UDim2.fromOffset(library.searchbuttonwidth, header)
			button.TextXAlignment = Enum.TextXAlignment.Center
			makepressable(self, button, function(isover)
				fadetext(button, isover and "text" or "textdim")
			end, function()
				task.delay(0, self.opensearch) -- this press would close it again
			end)
		end
	end
end

-- options are title, accenttitle, build, minsize, maxsize, resizable, horizontal, mobile, search and welcome
-- search = false leaves the search out, welcome is the text of the first message or false for none
-- a horizontal window has its tabs beside the title instead of in a sidebar, phones and tablets use that
function library:window(options)
	options = options or {}

	local ishorizontal = options.horizontal
	if ishorizontal == nil then
		ishorizontal = library.ismobile
	end
	local header = ishorizontal and 40 or headerheight

	local minsize = options.minsize or Vector2.new(360, 260)
	local maxsize = options.maxsize or Vector2.new(1000, 800)
	-- every script starts at the same size
	local size = Vector2.new(588, 506):Max(minsize):Min(maxsize)
	local viewport = workspace.CurrentCamera.ViewportSize

	local position = Vector2.new(
		math.max(math.floor((viewport.X - size.X) / 2), 0),
		math.max(math.floor((viewport.Y - size.Y) / 2), 0)
	)
	local gui, frame, surface = createpanel(windoworder, position, size, shinewidth, shineglow, "accent bar")

	local unlockbutton = create("TextButton", {
		Name = "unlockmouse",
		BackgroundTransparency = 1,
		Modal = library.open,
		Size = UDim2.fromOffset(0, 0),
		Text = "",
		Parent = frame,
	})

	-- the second half of the title uses the accent color
	local firsthalf = options.title or "spectral"
	local secondhalf = options.accenttitle or "scripts"
	local title = createlabel(surface, "", "text")
	title.Name = "title"
	title.AutomaticSize = Enum.AutomaticSize.X
	title.FontFace = library.boldfont
	title.Position = UDim2.fromOffset(edge, accentheight)
	title.RichText = true
	title.Size = UDim2.fromOffset(0, header)
	createtextshine(title, firsthalf .. secondhalf)

	-- the build on the right, it's cut off when a small window has no space for it beside the title
	local info = createlabel(surface, "", "textdim")
	info.Name = "info"
	info.TextTruncate = Enum.TextTruncate.AtEnd
	info.TextXAlignment = Enum.TextXAlignment.Right
	info.Visible = not ishorizontal -- the tabs are there
	local function placeinfo()
		local left = edge * 2 + math.ceil(title.TextBounds.X)
		info.Position = UDim2.fromOffset(left, accentheight)
		info.Size = UDim2.new(1, -left - edge, 0, headerheight)
	end
	library.onbounds(title, placeinfo)

	setaccenttext(title, firsthalf, secondhalf)
	placeinfo()
	library:setbuild(options.build)
	library.addinfolabel(info, { "build" })

	local panel = createlayer(surface, "border", edge, accentheight + header, edge, edge)
	local background = createlayer(createlayer(panel, "outline", 1), "surface", 1)

	local contentborder = createlayer(background, "border", ishorizontal and 0 or sidebarwidth + 1, 0, 0, 0)
	local contentarea = createlayer(contentborder, "surface", ishorizontal and 0 or 1, 0, 0, 0)
	local content = create("Frame", {
		Name = "content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(contentpadding, contentpadding),
		Size = UDim2.new(1, -contentpadding * 2, 1, -contentpadding * 2),
		Parent = contentarea,
	})

	-- groupboxes sit in this one, it's above the subtabs so it can slide over them
	local pagearea, pagewell = createwell(content, "pagearea")
	pagearea.Size = UDim2.fromScale(1, 1)
	pagearea.ZIndex = 2

	createpattern(pagewell)

	local pageholder = createlayer(pagewell, "well", contentpadding)
	pageholder.Name = "pages"
	pageholder.BackgroundTransparency = 1

	-- fades out over a page when it's opened, see revealpage
	local cover = createlayer(pagewell, "well", 0)
	cover.BackgroundTransparency = 1
	cover.ZIndex = 10
	local coverpattern = createpattern(cover) -- keeps the pattern visible while the cover fades
	coverpattern.ImageTransparency = 1

	-- popups that aren't shown wait in here, and pages while the window moves, see library.placepage
	-- it's off the screen, because roblox still draws what's put in something hidden for one more frame
	local storage = create("Frame", {
		Name = "storage",
		Position = UDim2.fromScale(-2, 0),
		Size = UDim2.fromOffset(pageholder.AbsoluteSize.X, pageholder.AbsoluteSize.Y),
		Visible = false,
		Parent = creategui(windoworder),
	})

	local window = setmetatable({
		gui = gui,
		frame = frame,
		size = size, -- how big it should be, it's smaller while it doesn't fit on the screen
		minsize = minsize,
		maxsize = maxsize,
		shares = {}, -- how much of a phone's screen it fills, see getgoal
		ishorizontal = ishorizontal,
		storage = storage,
		title = title,
		tabs = {},
		builtin = {},
		pressables = {},
		content = content,
		pagearea = pagearea,
		pageholder = pageholder,
		layers = { surface, background, contentarea },
		sectionbodies = {},
		cover = cover,
		coverpattern = coverpattern,
		unlockbutton = unlockbutton,
	}, windowclass)
	library.windows[#library.windows + 1] = window

	if options.search ~= false then
		window:addsearch(surface, header)
	end
	local tabarea = createtabarea(window, ishorizontal and surface or background)
	if ishorizontal then
		local function layout()
			local left = edge + math.ceil(title.TextBounds.X) + edge
			tabarea.Position = UDim2.fromOffset(left, accentheight + 2)
			local search = window.searchbox and library.ismobile and library.searchbuttonwidth + edge or 0
			tabarea.Size = UDim2.new(1, -left - edge - search, 0, header - 4)
		end
		library.onbounds(title, layout)
		layout()
	else
		tabarea.Position = UDim2.fromOffset(contentpadding, contentpadding)
		tabarea.Size = UDim2.new(0, sidebarwidth - contentpadding * 2, 1, -contentpadding * 2)
	end

	makedraggable(window)
	if options.resizable ~= false then
		makeresizable(window)
		local count = #library.windows
		library.options[count == 1 and "overlays/window" or "overlays/window " .. count] = window
	end

	window:fit()
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		window:fit()
	end)
	connect(runservice.RenderStepped, function()
		window:step()
	end)
	if library.ismobile and options.mobile ~= false then
		library:mobilebuttons()
	end

	-- pressing anywhere else closes the open popup, its button handles its own presses
	connect(userinputservice.InputBegan, function(input)
		local isclick = ispressed(input) or input.UserInputType == Enum.UserInputType.MouseButton2
		if not window.popup or not isclick then
			return
		end

		-- the popup that was pressed stays open, and the one opened from it when its button was pressed
		local keep, popup = getpopupat(window, input.Position), window.popup
		while popup and popup ~= keep and popup.below ~= keep do
			popup = popup.below
		end
		if popup and popup ~= keep and isinside(popup.button, input.Position) then
			keep = popup
		end
		closepopup(window, keep)
	end)

	updatevisibility()

	if not library.restoremouse then
		setupmouse()

		connect(userinputservice.InputBegan, function(input)
			local isbusy = listening or userinputservice:GetFocusedTextBox()
			if input.KeyCode == library.togglekey and not isbusy then
				library:toggle()
			end
		end)
	end

	if not library.extensiontab then
		window:addbuiltin()
	end

	-- a message the very first time, after the script and its config had time to change the key
	local welcomefile = mainfolder .. "/welcomed.txt"
	if options.welcome ~= false and #library.windows == 1 and not isfile(welcomefile) then
		task.delay(1, function()
			if library.windows[1] ~= window then
				return -- it was unloaded already
			end
			local key = string.lower((string.gsub(library.togglekey.Name, "(%l)(%u)", "%1 %2")))
			local text = "press " .. key .. " to show or hide the menu. control + f searches every option. "
			if library.ismobile then
				text = "the hide button shows or hides the menu, and search finds every option. "
			end
			library:notify({
				title = "welcome to " .. firsthalf .. secondhalf,
				text = options.welcome or text .. "save your settings in the configs tab.",
				duration = 15,
			})
			pcall(writefile, welcomefile, "delete this file to see the welcome message again")
		end)
	end
	return window
end

-- shows or hides every window, or flips between the two when called without a value
function library:toggle(open)
	if open == nil then
		open = not library.open
	end

	if open == library.open then
		return
	end

	library.open = open
	stoplistening()

	for _, window in library.windows do
		if window.closesearch then
			window.closesearch()
		end
		closepopup(window)
	end
	updatevisibility()
end

-- turns the moving shine on or off everywhere
function library:setshine(isenabled)
	library.shineenabled = isenabled
	library.updateshines()
end

-- chooses what has a shine, parts is a list with any of "accent bar", "title", "groupboxes", "overlays" and "notifications"
function library:setshineparts(parts)
	library.shineparts = table.clone(parts)
	library.updateshines()
end

-- changes theme colors everywhere right away, colors is a table like { accent = Color3.new(1, 0, 0) }
-- the keys are the ones in library.themecolors
function library:settheme(colors)
	local theme = library.theme
	local old = table.clone(theme)

	for _, color in library.themecolors do
		theme[color.key] = colors[color.key] or theme[color.key]
	end
	mixcolors()

	for instance, colors in painted do
		for property, color in colors do
			if theme[color] ~= old[color] then
				paint(instance, property, color, nil, true)
			end
		end
	end

	for _, hook in themehooks do
		hook()
	end
end

do
	local function getthemecolors()
		local colors = {}
		for _, color in library.themecolors do
			colors[color.key] = library.theme[color.key]
		end
		return colors
	end

	-- the functions below return false and a reason when something goes wrong
	-- a name becomes a file name, so it can only have characters that are safe in one
	local function getpath(folder, name, ending)
		name = string.lower(string.match(name or "", "^%s*(.-)%s*$"))
		if name == "" then
			return nil, "type a name first"
		end
		if #name > 40 or string.find(name, "[^%w _%-]") then
			return nil, "use only letters, numbers, spaces, - and _"
		end
		return folder .. "/" .. name .. (ending or ".json"), name
	end

	local function savefile(folder, name, data)
		local path, reason = getpath(folder, name)
		if not path then
			return false, reason
		end

		local issaved = pcall(function()
			writefile(path, httpservice:JSONEncode(data))
		end)
		return issaved, issaved and "saved " .. reason or "could not save " .. reason
	end

	local function loadfile(folder, name)
		local path, reason = getpath(folder, name)
		if not path then
			return nil, reason
		end
		if not isfile(path) then
			return nil, reason .. " doesn't exist"
		end

		local isread, data = pcall(function()
			return httpservice:JSONDecode(readfile(path))
		end)
		if not isread or type(data) ~= "table" then
			return nil, reason .. " is broken"
		end
		return data, "loaded " .. reason
	end

	local function deletefile(folder, name, ending)
		local path, reason = getpath(folder, name, ending)
		if not path then
			return false, reason
		end
		if not isfile(path) then
			return false, reason .. " doesn't exist"
		end

		local isdeleted = pcall(delfile, path)
		return isdeleted, isdeleted and "deleted " .. reason or "could not delete " .. reason
	end

	local function getnames(folder, ending)
		local names = {}
		for _, path in listfiles(folder) do
			names[#names + 1] = string.match(path, "([^/\\]+)%." .. (ending or "json") .. "$")
		end
		table.sort(names)
		return names
	end

	local function getpreset(name)
		local _, presetname = getpath(themefolder, name)
		return library.presets[presetname]
	end

	local noconfigs = "this game has no config folder"

	-- the theme as text, the way it's saved
	local function getthemevalues()
		local values = {}
		for key, color in getthemecolors() do
			values[key] = color:ToHex()
		end
		if library.barcolors then
			values.bar = {}
			for index, color in library.barcolors do
				values.bar[index] = color:ToHex()
			end
		end
		return values
	end

	local function applytheme(values)
		local colors = {}
		for _, color in library.themecolors do
			local isread, value = pcall(Color3.fromHex, values[color.key])
			colors[color.key] = isread and value or nil
		end

		local bar = {}
		for _, hex in type(values.bar) == "table" and values.bar or {} do
			local isread, value = pcall(Color3.fromHex, hex)
			bar[#bar + 1] = isread and value or nil
		end
		library:setbar(bar)
		library:settheme(colors)
	end

	-- every option's value and the theme
	local function getconfigvalues()
		local values = {}
		-- extensions that aren't loaded right now keep the values they had
		for flag, value in library.configvalues or {} do
			if string.find(flag, "^extensions/") then
				values[flag] = value
			end
		end
		for flag, option in library.options do
			values[flag] = option:getsaved()
		end
		values.theme = getthemevalues()
		return values
	end

	local moves = {}

	-- options that were moved to another place in the menu keep what older configs saved for them
	-- the names are how their flags start, like library:movedoptions("cosmetics/general/", "utilities/general/")
	function library:movedoptions(from, to)
		moves[#moves + 1] = { from = from, to = to }
	end

	local function addmoved(values)
		if #moves == 0 then
			return values
		end
		values = table.clone(values)
		for flag, value in table.clone(values) do
			for _, move in moves do
				if string.sub(flag, 1, #move.from) == move.from then
					local new = move.to .. string.sub(flag, #move.from + 1)
					if values[new] == nil then
						values[new] = value
					end
				end
			end
		end
		return values
	end

	-- gives options their values, canload can leave some out, returns how many got one
	local function setvalues(values, canload)
		library.readdefaults()
		values = addmoved(values)
		local count = 0
		library.isloading = true -- callbacks can check it
		for flag, option in table.clone(library.options) do
			if values[flag] ~= nil and (not canload or canload(flag)) then
				local isset, reason = pcall(option.setsaved, option, values[flag])
				if isset then
					count = count + 1
				else
					warn("could not load " .. flag .. ": " .. tostring(reason))
				end
			end
		end
		library.isloading = false
		return count
	end

	local function applyconfig(values)
		if type(values.theme) == "table" then
			applytheme(values.theme)
		end
		library.configvalues = values -- extensions that are loaded later get theirs from it
		return setvalues(values)
	end

	-- codes are for sharing: the invite, an empty line and then everything packed into letters and numbers
	library.invite = "discord.gg/spectralscripts"
	local zstd, packlevel, longestcode = nil, 22, 8000000
	local isfound, encoder = pcall(function()
		zstd = Enum.CompressionAlgorithm.Zstd
		return cloneref(game:GetService("EncodingService"))
	end)
	encoder = isfound and encoder or nil

	local function createcode(kind, values)
		values.type = kind
		local text = httpservice:JSONEncode(values)
		local ispacked, code = pcall(function()
			local packed = encoder:CompressBuffer(buffer.fromstring(text), zstd, packlevel)
			return buffer.tostring(encoder:Base64Encode(packed))
		end)
		return library.invite .. "\n\n" .. (ispacked and code or text)
	end

	-- the text in a code, or nil when it's damaged
	local function unpackcode(code)
		local _, last = string.find(code, library.invite, 1, true)
		local packed = string.gsub(string.sub(code, (last or 0) + 1), "%s", "") -- chats can break it up in lines
		if packed == "" or string.find(packed, "[^%w+/=]") then
			return nil
		end
		local isread, text = pcall(function()
			local data = encoder:Base64Decode(buffer.fromstring(packed))
			if encoder:GetDecompressedBufferSize(data, zstd) > longestcode then
				return nil
			end
			return buffer.tostring(encoder:DecompressBuffer(data, zstd))
		end)
		return isread and text or nil
	end

	local function readcode(kind, code)
		if not string.find(code, "%S") then
			return nil, "paste a code first"
		end
		-- older codes are the text itself
		local isold = string.find(code, "{", 1, true) ~= nil
		local text = isold and string.match(code, "{.*}") or not isold and unpackcode(code)
		if not text then
			local isours = isold or string.find(code, library.invite, 1, true) or string.find(code, "KLUv/", 1, true)
			return nil, isours and "a part of the code is missing" or "that isn't a " .. kind .. " code"
		end
		local isread, values = pcall(httpservice.JSONDecode, httpservice, text)
		if not isread or type(values) ~= "table" then
			return nil, "a part of the code is missing"
		end
		if values.type ~= kind then
			return nil, "that isn't a " .. kind .. " code"
		end
		return values
	end

	-- options that are at their default are left out of a code, importing it puts those back to it
	-- extensions aren't, someone else can have other ones
	local function getdefault(flag)
		return not string.find(flag, "^extensions/") and library.defaults[flag] or nil
	end

	local function getchangedvalues()
		library.readdefaults()
		local values = getconfigvalues()
		for flag, option in library.options do
			local default = getdefault(flag)
			if default and httpservice:JSONEncode(option:getsaved()) == default then
				values[flag] = nil
			end
		end
		values.changesof = game.GameId
		return values
	end

	local function adddefaults(values)
		library.readdefaults()
		if values.changesof ~= game.GameId then
			return -- an older code has everything, and one from another game says nothing about these
		end
		for flag in library.options do
			local default = getdefault(flag)
			if values[flag] == nil and default then
				values[flag] = httpservice:JSONDecode(default)
			end
		end
	end

	-- returns everything that would be in a config or theme as text to share
	function library:exportconfig()
		return createcode("config", getchangedvalues())
	end

	function library:exporttheme()
		return createcode("theme", getthemevalues())
	end

	-- loads a code from the functions above, returns false and a reason when it can't
	function library:importconfig(code)
		local values, reason = readcode("config", code)
		if not values then
			return false, reason
		end
		adddefaults(values)
		return true, "loaded " .. applyconfig(values) .. " options"
	end

	function library:importtheme(code)
		local values, reason = readcode("theme", code)
		if not values then
			return false, reason
		end
		applytheme(values)
		return true, "loaded the theme"
	end

	-- saves every option's value and the theme to the folder of the game you're in
	function library:saveconfig(name)
		if not configfolder then
			return false, noconfigs
		end
		return savefile(configfolder, name, getconfigvalues())
	end

	-- options that aren't in the config stay how they are
	function library:loadconfig(name)
		if not configfolder then
			return false, noconfigs
		end

		local values, message = loadfile(configfolder, name)
		if not values then
			return false, message
		end

		applyconfig(values)
		return true, message
	end

	function library:deleteconfig(name)
		if not configfolder then
			return false, noconfigs
		end
		return deletefile(configfolder, name)
	end

	function library:getconfigs()
		return configfolder and getnames(configfolder) or {}
	end

	function library:savetheme(name)
		if getpreset(name) then
			return false, "presets can't be changed"
		end

		return savefile(themefolder, name, getthemevalues())
	end

	function library:loadtheme(name)
		local values, message = getpreset(name), "loaded preset"
		if not values then
			values, message = loadfile(themefolder, name)
		end
		if not values then
			return false, message
		end

		applytheme(values)
		return true, message
	end

	function library:deletetheme(name)
		if getpreset(name) then
			return false, "presets can't be deleted"
		end
		return deletefile(themefolder, name)
	end

	function library:getthemes()
		local names = table.clone(library.presetnames)
		for _, name in getnames(themefolder) do
			if not library.presets[name] then
				names[#names + 1] = name
			end
		end
		return names
	end

	-- a list of saved files with a name field and buttons
	-- actions has get, save, load and delete, which work like the functions above
	local function createfilemenu(listsection, managesection, name, actions)
		managesection.save = false
		listsection.save = false

		local field, status
		local list = listsection:list({
			name = "saved " .. name .. "s",
			items = actions.get(),
			rows = actions.rows,
			fill = actions.fill,
			callback = function(value)
				if value then
					field:set(value)
					if actions.pick then
						actions.pick(value)
					end
				end
			end,
		})
		field = managesection:textfield({ name = "name", placeholder = name .. " name" })

		local todelete -- the name that's deleted when delete is pressed again

		local function refresh()
			list:setitems(actions.get())
		end

		local function run(action)
			return function()
				todelete = nil
				-- the box is newer than field.value while someone's still typing
				local _, message = action(field.box.Text)
				status:set(message)
				refresh()
			end
		end

		managesection:button(
			{ name = "save", callback = run(actions.save) },
			{ name = actions.run and "run" or "load", callback = run(actions.run or actions.load) }
		)
		if actions.edit then
			managesection:button(
				{ name = "edit", callback = run(actions.edit) },
				{ name = "unload", callback = run(actions.unload) }
			)
		end
		managesection:button({
			name = "delete",
			callback = function()
				local text = field.box.Text
				if text ~= "" and todelete ~= text then
					todelete = text
					status:set("press delete again to delete " .. text)
					return
				end
				run(actions.delete)()
			end,
		}, {
			name = "refresh",
			callback = function()
				todelete = nil
				refresh()
				status:set("refreshed")
			end,
		})
		status = managesection:label(actions.hint)
		return field, status, refresh
	end

	-- a box to paste a code in, with a button to copy one and a button to use the pasted one
	-- copy returns the code to share, paste gets the box's text and returns if it worked and what to say
	function sectionclass:codemenu(options)
		self.save = false
		local box, status
		local hint = options.hint or "paste one to " .. (options.pastename or "import") .. " it"

		local function say(text)
			status:set(text or hint)
		end

		self:button({
			name = options.copyname or "copy",
			callback = function()
				local text, reason = options.copy()
				if not text then
					say(reason or "there is nothing to copy")
				elseif setclipboard then
					setclipboard(text)
					say("copied, send it to anyone")
				else
					box:set(text)
					box:selectall()
					say("press ctrl and c to copy it")
				end
			end,
		}, {
			name = options.pastename or "import",
			callback = function()
				-- the clipboard fills the box when it's empty, so copying and pasting is one press
				local text = box:get()
				if not string.find(text, "%S") and getclipboard then
					local isread, clip = pcall(getclipboard)
					if isread and type(clip) == "string" and string.find(clip, "%S") then
						text = clip
						box:set(clip)
					end
				end
				local isdone, message = options.paste(text)
				if isdone then
					box:set("")
				end
				if message then
					say(message) -- paste can say nothing and tell us itself when it takes a while
				end
			end,
		})
		box = self:code({
			name = options.name or "code",
			placeholder = options.placeholder or "paste a code",
			height = options.height or 54,
			numbers = false,
		})
		status = self:label(hint)
		return box, say
	end

	-- fills a tab or subtab with everything for saving and loading configs
	function tabclass:configmenu()
		if self.ismenu then
			return
		end
		self.ismenu = true

		createfilemenu(self:section("configs", "left"), self:section("manage", "right"), "config", {
			fill = true,
			hint = gamename or noconfigs,
			get = function()
				return library:getconfigs()
			end,
			save = function(name)
				return library:saveconfig(name)
			end,
			load = function(name)
				return library:loadconfig(name)
			end,
			delete = function(name)
				return library:deleteconfig(name)
			end,
		})
		self:section("share", "right"):codemenu({
			placeholder = "paste a config code",
			copy = function()
				return library:exportconfig()
			end,
			paste = function(code)
				return library:importconfig(code)
			end,
		})
	end

	-- fills a tab or subtab with a picker for every theme color, and saving and loading themes
	function tabclass:thememenu()
		if self.ismenu then
			return
		end
		self.ismenu = true

		local colors = self:section("colors", "left")
		colors.save = false

		local pickers = {}
		for _, color in library.themecolors do
			pickers[color.key] = colors:colorpicker({
				name = color.name,
				default = library.theme[color.key],
				alpha = false,
				callback = function(value)
					library:settheme({ [color.key] = value })
				end,
			})
		end

		self:section("share", "left"):codemenu({
			placeholder = "paste a theme code",
			copy = function()
				return library:exporttheme()
			end,
			paste = function(code)
				return library:importtheme(code)
			end,
		})

		-- shows the new colors after a theme is loaded, the one being picked already matches
		themehooks[#themehooks + 1] = function()
			for key, picker in pickers do
				if picker.color:ToHex() ~= library.theme[key]:ToHex() then
					picker:set(library.theme[key])
				end
			end
		end

		createfilemenu(self:section("themes", "right"), self:section("manage", "right"), "theme", {
			rows = 5,
			hint = "saved for every game",
			get = function()
				return library:getthemes()
			end,
			save = function(name)
				return library:savetheme(name)
			end,
			load = function(name)
				return library:loadtheme(name)
			end,
			delete = function(name)
				return library:deletetheme(name)
			end,
		})
	end

	-- everything that's shown over the game, each one is a toggle with its options behind the dots
	-- a script that has a section for one of them keeps its own options
	local function addoverlays(section, names)
		for _, overlay in library.overlays do
			local name = overlay.name == "hotkeys" and "hotkey list" or overlay.name
			if not (overlay.ispanel or overlay.hastoggle or overlay == library.mobile or names[name]) then
				overlay:addtoggle(section, name)
			end
		end

		local settings = section
			:toggle({
				name = "notifications",
				default = library.shownotifications,
				callback = function(value)
					library:setnotifications(value)
				end,
			})
			:settings()
		settings:dropdown({
			name = "corner",
			items = library.notificationspots,
			default = library.notificationspot,
			callback = function(spot)
				library:setnotificationspot(spot)
				if not library.isloading then
					library:notify({ title = "notifications", text = "they show here now", duration = 3 })
				end
			end,
		})
		settings:dropdown({
			name = "style",
			items = library.notificationstyles,
			default = library.notificationstyle,
			callback = function(style)
				if not style then
					return
				end
				library:setnotificationstyle(style)
				if not library.isloading then
					library:notify({ title = "notifications", text = "they look like this now", duration = 3 })
				end
			end,
		})
		settings:slider({
			name = "time",
			min = 1,
			max = 15,
			default = library.notificationtime,
			suffix = "s",
			callback = function(seconds)
				library.notificationtime = seconds
			end,
		})
		settings:toggle({
			name = "script notifications",
			default = library.scriptnotifications,
			tooltip = "shows which extensions were loaded or unloaded, and the ones that are running",
			callback = function(value)
				library.scriptnotifications = value
			end,
		})

		section:toggle({
			name = "mobile buttons",
			default = library.ismobile,
			callback = function(value)
				library:mobilebuttons():setvisible(value)
			end,
		})
	end

	-- fills the ui settings subtab with what a script didn't add itself
	local function addsettings(window, tab)
		local names, defaults = table.clone(tab.sectionnames or {}), {}
		local function add(name, side)
			defaults[name] = tab:section(name, side or "left")
			return defaults[name]
		end

		-- a list of the images folder with how it looks, for the window or the editor
		local pickers = {}
		local function getitems()
			return { "none", table.unpack(library:getimages()) }
		end
		local function addpicture(section, target)
			local picture, parts, opacity, blur, fit
			local function update()
				local name = picture.value ~= "none" and picture.value or nil
				local isset, reason = target:setimage(name, {
					opacity = opacity.value / 100,
					blur = blur.value / 100,
					fit = fit.value,
					parts = parts.value,
				})
				if not isset and reason ~= "it was changed again" then
					library:notify({ title = "background", text = reason })
				end
			end
			picture = section:dropdown({ name = "picture", items = getitems(), default = "none", callback = update })
			parts = section:dropdown({
				name = "picture shows on",
				items = target.imageparts,
				default = target.defaultparts,
				multi = true,
				callback = update,
			})
			opacity = section:slider({
				name = "opacity",
				min = 5,
				max = 100,
				default = 25,
				suffix = "%",
				callback = update,
			})
			blur = section:slider({
				name = "blur",
				min = 0,
				max = 100,
				default = 0,
				suffix = "%",
				callback = update,
			})
			fit = section:dropdown({
				name = "fit",
				items = { "crop", "stretch", "fit" },
				default = "crop",
				callback = update,
			})
			pickers[#pickers + 1] = picture
		end

		if not names.menu then
			local menu = add("menu")
			if not library.ismobile then
				menu:hotkey({
					name = "menu key",
					keyonly = true,
					default = library.togglekey,
					tooltip = "shows or hides the menu, press the box and then a key",
					callback = function(key)
						if library.isloading and key ~= library.togglekey then
							local name = getkeyname(key)
							library:notify({ title = "menu key", text = "this config changed it to " .. name })
						end
						library.togglekey = key
					end,
				})
			end
			menu:toggle({
				name = "shine",
				default = library.shineenabled,
				callback = function(value)
					library:setshine(value)
				end,
			})
				:settings()
				:dropdown({
					name = "shows on",
					items = { "accent bar", "title", "groupboxes", "overlays", "notifications" },
					default = library.shineparts,
					multi = true,
					callback = function(parts)
						library:setshineparts(parts)
					end,
				})
		end
		if not names.overlays then
			addoverlays(add("overlays", "right"), names)
		end
		if not names.background then
			local styles = { "none", "pattern" }
			table.move(library.shadernames, 1, #library.shadernames, 3, styles)
			local background = add("background")
			background:dropdown({
				name = "style",
				items = styles,
				default = library.patternenabled and "pattern" or "none",
				callback = function(style)
					window:setbackground(style or "none")
				end,
			})
			addpicture(background, window)
		end
		if not names["editor background"] and library.editor then
			addpicture(add("editor background", "right"), library.editor)
		end
		if not names.images then
			local images = add("images", "right")
			local field = images:textfield({ name = "add a picture", placeholder = "asset id or link", save = false })
			local status
			local function refresh()
				local items = getitems()
				for _, picker in pickers do
					picker:setitems(items)
				end
			end
			images:button({
				name = "add",
				callback = function()
					status:set("downloading")
					local name, reason = library:addimage(field.box.Text)
					if name then
						field:set("")
						refresh()
					end
					status:set(name and "added " .. name or reason)
				end,
			}, {
				name = "refresh",
				callback = function()
					refresh()
					status:set("found " .. #library:getimages() .. " pictures")
				end,
			})
			status = images:label("png or jpg, like a catbox link")
		end
		tab.defaults = defaults
	end

	-- the extensions and configs tabs, every script has them at the bottom of its first window
	function windowclass:addbuiltin()
		for _, name in { "extensions", "configs" } do
			local tab = createtab(self, name, self, self.pageholder, true)
			tab.isbuiltin = true
			self.builtin[name] = tab
		end
		self.builtin.extensions:extensionmenu()

		local configs = self.builtin.configs
		configs:subtab("configs"):configmenu()
		configs:subtab("theme"):thememenu()
		local settings = configs:subtab("ui settings")

		-- after the script made its own options
		task.defer(function()
			if library.windows[1] == nil then
				return -- it was unloaded already
			end
			local old = table.clone(library.options)
			addsettings(self, settings)
			setvalues(library.configvalues or {}, function(flag)
				return old[flag] == nil
			end)
		end)
	end

	-- extensions, lua files that fill a subtab of their own
	(function()
		local extensionfolder = configfolder and string.gsub(configfolder, "configs$", "extensions") or nil
		local noextensions = "this game has no extensions folder"
		local stylekeys = { "title", "effect", "color", "color2", "autoload" }
		local effectsteps = 12 -- how many colors an effect is made of
		local defaulttitle = "example" -- what extensions without a title are called
		local announcedelay = 0.3
		local maxnames = 6 -- how many scripts each row of the notification names
		local newscript = [[
-- title = "example"

-- groupboxes go on the left or right
local main = extension:section("main", "left")
local other = extension:section("other", "right")

local toggle = main:toggle({
    name = "toggle",
    default = false,
    callback = function(value)
        print("toggle", value)
    end,
})

local slider = main:slider({
    name = "slider",
    min = 0,
    max = 100,
    default = 50,
    callback = function(value)
        print("slider", value)
    end,
})

local dropdown = other:dropdown({
    name = "dropdown",
    items = { "one", "two", "three" },
    default = "one",
    callback = function(value)
        print("dropdown", value)
    end,
})

-- .value is what an option is set to right now
other:button({
    name = "show values",
    callback = function()
        library:notify({
            title = "example",
            text = `{toggle.value}, {slider.value}, {dropdown.value}`,
        })
    end,
})
]]

		-- they get a place in the text from 0 to 1, the time and the extension's two colors, and return a color
		library.effects = {
			gradient = function(x, _, first, second)
				return first:Lerp(second, x)
			end,
			wave = function(x, time, first, second)
				return first:Lerp(second, 0.5 + math.sin((x - time * 0.4) * math.pi * 2) * 0.5)
			end,
			rainbow = function(x, time)
				return Color3.fromHSV((x * 0.6 - time * 0.2) % 1, 0.6, 1)
			end,
			pulse = function(_, time, first, second)
				return first:Lerp(second, 0.5 + math.sin(time * 2.5) * 0.5)
			end,
			shine = function(x, time, first, second)
				local distance = x - (time * 0.6 % 2 - 0.5)
				return first:Lerp(second, math.exp(-40 * distance * distance))
			end,
		}
		library.effectnames = { "none", "gradient", "wave", "rainbow", "pulse", "shine" }

		-- a style is an effect with its colors, and everything that shows it
		local styles = {}
		local styleclass = {}
		styleclass.__index = styleclass

		local function createstyle(window)
			local style = setmetatable({ window = window, targets = {}, parts = {} }, styleclass)
			styles[#styles + 1] = style
			return style
		end

		-- getlight returns how bright it is, from 0 for dim text to 1
		function styleclass:add(instance, getlight)
			self.targets[#self.targets + 1] = {
				instance = instance,
				getlight = getlight,
				light = getlight(),
				gradient = create("UIGradient", { Enabled = self.draw ~= nil, Parent = instance }),
			}
		end

		-- the line on top of a section, it needs a white one over it because the accent color would tint it
		function styleclass:addline(bar)
			local line = create("Frame", {
				Name = "effect",
				BackgroundColor3 = "shine",
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Visible = self.draw ~= nil,
				ZIndex = 0, -- under the shine
				Parent = bar,
			})
			self.parts[#self.parts + 1] = line
			self:add(line, function()
				return 1
			end)
		end

		-- draw is a name in library.effects, a function like the ones in there or "none"
		function styleclass:set(draw)
			if type(draw) == "string" and draw ~= "none" then
				draw = library.effects[draw] or error("there is no effect called " .. draw, 3)
			end
			self.draw = draw ~= "none" and draw or nil
			for _, target in self.targets do
				target.gradient.Enabled = self.draw ~= nil
			end
			for _, part in self.parts do
				part.Visible = self.draw ~= nil
			end
		end

		local function drawstyle(style, delta)
			local time, dim = os.clock(), library.theme.textdim
			local first = style.first or library.theme.accent
			local second = style.second or first:Lerp(Color3.new(1, 1, 1), 0.6)
			local colors = table.create(effectsteps + 1)
			for step = 0, effectsteps do
				colors[step + 1] = style.draw(step / effectsteps, time, first, second)
			end

			for _, target in style.targets do
				target.light = target.light + (target.getlight() - target.light) * math.min(delta * 14, 1)
				local points = table.create(effectsteps + 1)
				for index, color in colors do
					points[index] = ColorSequenceKeypoint.new((index - 1) / effectsteps, dim:Lerp(color, target.light))
				end
				target.gradient.Color = ColorSequence.new(points)
			end
		end

		connect(runservice.RenderStepped, function(delta)
			if not library.open or library.ismenuopen then
				return
			end
			for _, style in styles do
				if style.draw and isshown(style.targets[1].instance, style.window.gui) then
					local isdrawn, reason = pcall(drawstyle, style, delta)
					if not isdrawn then
						warn("an effect stopped: " .. tostring(reason))
						style:set("none")
						if style.onfail then
							style.onfail()
						end
					end
				end
			end
		end)

		-- an extension is its subtab, with these added
		local extensionclass = setmetatable({}, { __index = tabclass })
		extensionclass.__index = extensionclass

		-- the text on the subtab
		function extensionclass:settitle(title)
			self.title = title
			self.label.Text = title
		end

		-- the effect on the subtab and the lines of its sections
		function extensionclass:seteffect(effect)
			self.style:set(effect)
			updatetab(self)
		end

		-- first replaces the accent color for everything in the extension, second is only for effects
		-- leaving one out goes back to the theme's
		function extensionclass:setcolors(first, second)
			self.theme.accent = first
			self.style.first, self.style.second = first, second
			mixcolors()
			for instance, colors in painted do
				if library.scopes[instance] == self then
					for property, color in colors do
						if color == "accent" or color == "glow" or color == "rowselected" then
							paint(instance, property, color, nil, true)
						end
					end
				end
			end
		end

		-- like signal:Connect(callback), and disconnects when the extension is unloaded
		function extensionclass:connect(signal, callback)
			local connection = signal:Connect(callback)
			if self.isunloaded then
				connection:Disconnect()
			else
				self.connections[#self.connections + 1] = connection
			end
			return connection
		end

		-- calls a function when the extension is unloaded
		function extensionclass:onunload(callback)
			self.unloadcallbacks[#self.unloadcallbacks + 1] = callback
		end

		-- ends everything it's doing
		local function stop(extension)
			extension.isunloaded = true
			for _, callback in extension.unloadcallbacks do
				task.spawn(callback)
			end
			for _, connection in extension.connections do
				connection:Disconnect()
			end
			for thread in extension.threads do
				if thread ~= coroutine.running() then
					pcall(task.cancel, thread) -- the ones that are done can't be cancelled
				end
			end
		end

		-- takes the extension's things out of a list, get returns the instance something in it belongs to
		local function removefrom(extension, list, get)
			for index = #list, 1, -1 do
				if library.scopes[get(list[index])] == extension then
					table.remove(list, index)
				end
			end
		end

		-- shows which scripts were loaded or unloaded and the ones that are running
		-- everything that happens at about the same time is in one message, like the ones that load by themselves
		local changes, iswaiting = {}, false
		local function announce(name, change)
			changes[name] = change
			if iswaiting then
				return
			end
			iswaiting = true
			task.delay(announcedelay, function()
				local lists, running = { loaded = {}, unloaded = {} }, {}
				for changed, kind in changes do
					table.insert(lists[kind], changed)
				end
				table.clear(changes)
				iswaiting = false
				if not library.scriptnotifications or library.windows[1] == nil then
					return -- it's turned off or the library was unloaded
				end

				for loaded in library.extensions do
					running[#running + 1] = loaded
				end
				local rows = {}
				local function addlist(label, names)
					table.sort(names)
					local count = #names
					if count > maxnames then
						names = table.move(names, 1, maxnames, 1, {})
						names[maxnames + 1] = "and " .. count - maxnames .. " more"
					end
					rows[#rows + 1] = label .. ": " .. table.concat(names, ", ")
				end
				for _, kind in { "loaded", "unloaded" } do
					if #lists[kind] > 0 then
						addlist(kind, lists[kind])
					end
				end
				if #running == 0 then
					rows[#rows + 1] = "none are running"
				elseif #running > #lists.loaded then
					addlist(#running .. " running", running)
				end
				library:notify({ title = "scripts", text = table.concat(rows, "\n") })
			end)
		end

		-- removes the extension and its subtab
		function extensionclass:unload()
			if self.isunloaded then
				return
			end
			if self.isrunning then
				announce(self.name, "unloaded")
			end
			local window, owner = self.window, self.owner

			stop(self)
			stopdrag()
			stoplistening()
			closepopup(window)
			if owner.selected == self then
				owner.tabs[1]:select()
			end
			table.remove(owner.tabs, table.find(owner.tabs, self))
			table.remove(styles, table.find(styles, self.style))
			if library.extensions[self.name] == self then
				library.extensions[self.name] = nil
			end

			for flag in self.flags do
				library.options[flag] = nil
			end
			local function getself(instance)
				return instance
			end
			removefrom(self, window.pressables, getself)
			removefrom(self, library.scrolls, getself)
			removefrom(self, library.shines, function(shine)
				return shine.parent
			end)
			removefrom(self, hotkeys, function(hotkey)
				return hotkey.border
			end)

			local panel = window.previewpanel
			if panel then
				for _, preview in panel.previews do
					if preview.page == self.page and preview.field then
						preview.field:Destroy()
					end
				end
				if panel.shown and panel.shown.page == self.page then
					panel.shown = nil
				end
				removefrom(self, panel.previews, function(preview)
					return preview.page
				end)
			end

			local instances = {}
			for instance, extension in library.scopes do
				if extension == self then
					instances[#instances + 1] = instance
				end
			end
			for _, instance in instances do
				library.forget(instance)
				instance:Destroy()
			end
			for index = #library.connections, 1, -1 do
				if not library.connections[index].Connected then
					table.remove(library.connections, index)
				end
			end

			for _, hook in hotkeyhooks do
				hook()
			end
			layouttabs(owner)
		end

		library.unloadcallbacks[#library.unloadcallbacks + 1] = function()
			for _, extension in library.extensions do
				stop(extension)
			end
		end

		-- the lines like '-- title = "example"' at the start of a script, the other ones there and the rest of it
		-- the older "-- @title example" works too
		local function splitstyle(source)
			local values, others, rest = {}, {}, source
			while true do
				local line, after = string.match(rest, "^([^\n]*)\n?(.*)$")
				local key, value = string.match(line, "^%-%-%s*(%w+)%s*=%s*(.-)%s*$")
				if key then
					local text = string.gsub(string.gsub(value, '^"', ""), '"$', "")
					if text == value and not table.find(stylekeys, key) then
						key = nil -- a normal comment
					end
					value = text
				else
					key, value = string.match(line, "^%-%-%s*@(%w+)%s*(.-)%s*$")
				end
				if not key then
					return values, others, rest
				end

				if table.find(stylekeys, key) then
					values[key] = value ~= "" and value or nil
				else
					others[#others + 1] = line
				end
				rest = after
			end
		end

		-- the title, effect, color, color2 and autoload a script has written at its start, all of them are text
		function library:getstyle(source)
			local values = splitstyle(source)
			return values
		end

		-- returns the script with some of them changed, an empty text removes one
		function library:setstyle(source, changes)
			local values, others, rest = splitstyle(source)
			for key, value in changes do
				values[key] = value
			end

			local lines = {}
			for _, key in stylekeys do
				if values[key] and values[key] ~= "" then
					local value = key == "autoload" and values[key] or '"' .. values[key] .. '"'
					lines[#lines + 1] = "-- " .. key .. " = " .. value
				end
			end
			table.move(others, 1, #others, #lines + 1, lines)
			if #lines == 0 then
				return rest
			end
			local gap = string.sub(rest, 1, 1) == "\n" and "\n" or "\n\n"
			return table.concat(lines, "\n") .. gap .. rest
		end

		local function readcolor(hex)
			local isread, color = pcall(Color3.fromHex, hex)
			return hex and isread and color or nil
		end

		local function applystyle(extension, values)
			extension:settitle(values.title or defaulttitle)
			extension:setcolors(readcolor(values.color), readcolor(values.color2))
			extension:seteffect(library.effects[values.effect] and values.effect or "none")
		end

		-- what scripts see: their own globals, and a task library that remembers the threads to stop them later
		local function createenv(extension, original)
			local function follow(thread)
				if extension.isunloaded and thread ~= coroutine.running() then
					pcall(task.cancel, thread)
				end
				extension.threads[thread] = true
				return thread
			end
			local tasks = {}
			for _, name in { "spawn", "defer", "delay" } do
				tasks[name] = function(...)
					return follow(task[name](...))
				end
			end

			return setmetatable({
				extension = extension,
				library = library,
				window = extension.window,
				task = setmetatable(tasks, { __index = task }),
			}, { __index = original })
		end

		-- puts the values of the last loaded config in the options that were just made
		local function loadvalues(extension)
			setvalues(library.configvalues or {}, function(flag)
				return extension.flags[flag]
			end)
		end

		-- the functions below return false and a reason when something goes wrong
		-- runs a script in a subtab of its own, one that's already loaded with this name is replaced
		function library:runextension(name, source)
			local path, reason = getpath("", name, ".lua")
			if not path then
				return false, reason
			end
			name = reason

			local owner = library.extensiontab
			if not owner then
				return false, "there is no tab for extensions"
			end
			local run, mistake = loadstring(source, "=" .. name)
			if not run then
				return false, mistake
			end

			local old = library.extensions[name]
			local index, wasselected = nil, false
			if old then
				index, wasselected = table.find(owner.tabs, old), owner.selected == old
				old:unload()
			end

			local extension = createtab(owner, name, owner.window, owner.page, false, {})
			extension.flags, extension.connections, extension.unloadcallbacks = {}, {}, {}
			extension.threads = setmetatable({}, { __mode = "k" })
			extension.style = createstyle(owner.window)
			extension.style.onfail = function()
				updatetab(extension)
			end
			extension.style:add(extension.label, function()
				return owner.selected == extension and 1 or extension.hovered and 0.85 or 0.5
			end)
			setmetatable(extension, extensionclass)
			library.extensions[name] = extension
			applystyle(extension, library:getstyle(source))
			if index then
				table.insert(owner.tabs, index, table.remove(owner.tabs))
				layouttabs(owner)
			end

			setfenv(run, createenv(extension, getfenv(run)))
			local isstarting, problem = true, nil
			local thread = task.spawn(function()
				local isdone, message = pcall(run, extension)
				if isdone then
					return
				end
				problem = tostring(message)
				if not isstarting then
					library:notify({ title = name, text = problem, duration = 10 })
				end
			end)
			isstarting = false
			extension.threads[thread] = true

			if problem then
				extension:unload()
				return false, problem
			end
			if not extension.isunloaded then
				extension.isrunning = true
				announce(name, "loaded")
				loadvalues(extension)
				if wasselected then
					extension:select()
				end
			end
			return true, "loaded " .. name
		end

		function library:unloadextension(name)
			local _, realname = getpath("", name, ".lua")
			local extension = library.extensions[realname]
			if not extension then
				return false, realname .. " isn't loaded"
			end
			extension:unload()
			return true, "unloaded " .. realname
		end

		-- returns the text of a saved script
		function library:readextension(name)
			if not extensionfolder then
				return false, noextensions
			end
			local path, reason = getpath(extensionfolder, name, ".lua")
			if not path then
				return false, reason
			end
			if not isfile(path) then
				return false, reason .. " doesn't exist"
			end
			local isread, source = pcall(readfile, path)
			if not isread then
				return false, "could not read " .. reason
			end
			return source, "opened " .. reason
		end

		function library:loadextension(name)
			local source, reason = library:readextension(name)
			if not source then
				return false, reason
			end
			return library:runextension(name, source)
		end

		function library:saveextension(name, source)
			if not extensionfolder then
				return false, noextensions
			end
			local path, reason = getpath(extensionfolder, name, ".lua")
			if not path then
				return false, reason
			end
			local issaved = pcall(writefile, path, source)
			return issaved, issaved and "saved " .. reason or "could not save " .. reason
		end

		function library:deleteextension(name)
			if not extensionfolder then
				return false, noextensions
			end
			local isdeleted, message = deletefile(extensionfolder, name, ".lua")
			if isdeleted then
				library:unloadextension(name)
			end
			return isdeleted, message
		end

		-- the names of the saved ones, library.extensions has the loaded ones
		function library:getextensions()
			return extensionfolder and getnames(extensionfolder, "lua") or {}
		end

		local editorclass = {
			setimage = windowclass.setimage,
			imageparts = { "window", "buttons", "code" },
			defaultparts = { "window", "buttons", "code" },
		}
		editorclass.__index = editorclass

		function editorclass:eachlayer(callback)
			for index, part in self.imageparts do
				callback(self.layers[index], part, self.frame)
			end
		end

		local mineditor, maxeditor = Vector2.new(260, 200), Vector2.new(1200, 900)

		function editorclass:place(x, y)
			local limit = self.gui.AbsoluteSize - self.frame.AbsoluteSize
			self.frame.Position = UDim2.fromOffset(
				math.round(math.clamp(x, 0, math.max(limit.X, 0))),
				math.round(math.clamp(y, 0, math.max(limit.Y, 0)))
			)
		end

		function editorclass:setsize(width, height)
			local screen = self.gui.AbsoluteSize
			self.frame.Size = UDim2.fromOffset(
				math.round(math.min(math.clamp(width, mineditor.X, maxeditor.X), screen.X)),
				math.round(math.min(math.clamp(height, mineditor.Y, maxeditor.Y), screen.Y))
			)
		end

		-- the first time it opens beside the window, or over it when there's no room
		function editorclass:setopen(isopen)
			self.isopen = isopen
			if isopen and not self.isplaced then
				self.isplaced = true
				local window, screen = self.window.frame, self.gui.AbsoluteSize
				local corner = window.AbsolutePosition - self.window.gui.AbsolutePosition
				local size = Vector2.new(480, 420):Min(screen - Vector2.new(16, 16))
				self:setsize(size.X, size.Y)
				local x = corner.X + window.AbsoluteSize.X + 8
				if x + size.X > screen.X then
					x = corner.X - size.X - 8
				end
				self:place(x >= 0 and x or screen.X - size.X - 8, corner.Y)
			end
			updatevisibility()
		end

		function editorclass:getsaved()
			if not self.isplaced then
				return nil
			end
			local position, size = self.frame.Position, self.frame.Size
			return {
				x = position.X.Offset,
				y = position.Y.Offset,
				width = size.X.Offset,
				height = size.Y.Offset,
				mobile = library.ismobile,
			}
		end

		function editorclass:setsaved(saved)
			-- a place from a computer doesn't fit on a phone
			if (saved.mobile == true) == library.ismobile then
				self.isplaced = true
				self:setsize(tonumber(saved.width) or 480, tonumber(saved.height) or 420)
				self:place(tonumber(saved.x) or 0, tonumber(saved.y) or 0)
			end
		end

		-- a window of its own with a groupbox that fills it, drag its edge to move it and its corner to resize it
		local function createeditor(window)
			local gui, frame, surface = createpanel(
				windoworder + 1,
				Vector2.zero,
				Vector2.new(480, 420),
				sectionshinewidth,
				sectionshineglow,
				"accent bar"
			)
			local editor = setmetatable({
				window = window,
				gui = gui,
				frame = frame,
				storage = window.storage,
				pressables = {},
				isopen = false,
			}, editorclass)

			local title = createlabel(surface, "editor", "text")
			title.FontFace = library.boldfont
			title.Position = UDim2.fromOffset(edge, accentheight)
			title.Size = UDim2.new(1, -edge * 2, 0, headerheight)

			local close = createlabel(surface, "close", "textdim")
			close.Active = true
			close.AnchorPoint = Vector2.new(1, 0)
			close.Position = UDim2.new(1, -edge, 0, accentheight)
			close.Size = UDim2.fromOffset(40, headerheight)
			close.TextXAlignment = Enum.TextXAlignment.Right
			makepressable(editor, close, function(ishovered)
				fadetext(close, ishovered and "text" or "textdim")
			end, function()
				editor:setopen(false)
			end)

			local holder = create("Frame", {
				Name = "holder",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(edge, accentheight + headerheight),
				Size = UDim2.new(1, -edge * 2, 1, -accentheight - headerheight - edge),
				Parent = surface,
			})
			editor.section = createsection(editor, holder, "", "extensions/editor")
			editor.section.save = false
			editor.layers = { surface, editor.section.body }

			makedraggable(editor)
			makeresizable(editor)
			connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
				local size, position = frame.Size, frame.Position
				editor:setsize(size.X.Offset, size.Y.Offset)
				editor:place(position.X.Offset, position.Y.Offset)
			end)
			library.panels[#library.panels + 1] = editor
			library.options["overlays/editor"] = editor -- configs save where it is
			return editor
		end

		-- makes this the tab extensions are in, with a subtab to manage them and a window to write them
		-- the ones that load by themselves are loaded right away
		function tabclass:extensionmenu()
			if library.extensiontab == self then
				return
			elseif library.extensiontab then
				error("there's already a tab for extensions", 2)
			end
			library.extensiontab = self

			local menu, editor = self:subtab("loading/saving"), createeditor(self.window)
			library.editor = editor

			local code, field, status, refresh, editorstatus
			local opened = "" -- the name of the script in the editor
			local savedcode = "" -- what it was when it was opened or saved, to know if there are changes
			local confirmed -- the button that drops the changes when it's pressed again
			local isreading = false -- the script changes the style controls instead of the other way around

			local function setstatus(message)
				status:set(message)
				editorstatus:set(message)
			end

			-- a mistake like "name:12: something" lights up line 12
			local function report(message)
				local line = string.match(message, "^[%w _%-]+:(%d+):")
				code:markline(tonumber(line))
				return message
			end

			-- false when there are changes that would be lost, pressing the same button again drops them
			local function candrop(button)
				if code:get() == savedcode or confirmed == button then
					confirmed = nil
					return true
				end
				confirmed = button
				return false
			end

			local look = menu:section("look", "right")
			look.save = false
			local preview = look:label(defaulttitle)
			local previewlabel = preview.row.clip.value
			previewlabel.FontFace = library.boldfont
			local style = createstyle(self.window)

			-- changes the lines at the start of the script, and the extension right away when it's loaded
			local controls = {}
			local function showstyle(values)
				local effect = library.effects[values.effect] and values.effect or "none"
				style.first, style.second = readcolor(values.color), readcolor(values.color2)
				style:set(effect)
				paint(previewlabel, "TextColor3", style.draw and "shine" or "accent")
				if effect == "none" and style.first then
					previewlabel.TextColor3 = style.first
				end
				preview:set(values.title or defaulttitle)
			end
			local function change(key)
				return function(value)
					if isreading then
						return
					end
					if typeof(value) == "Color3" then
						value = value:ToHex()
					end
					isreading = true
					code:set(library:setstyle(code:get(), { [key] = value }))
					isreading = false

					local values = library:getstyle(code.value)
					showstyle(values)
					local extension = library.extensions[opened]
					if extension and key ~= "autoload" then
						applystyle(extension, values)
					end
				end
			end

			-- shows what's written in the script
			local function readstyle()
				if isreading then
					return
				end
				isreading = true
				local values = library:getstyle(code.value)
				local first = readcolor(values.color) or library.theme.accent
				controls.title:set(values.title or "")
				controls.effect:set(table.find(library.effectnames, values.effect) and values.effect or "none")
				controls.color:set(first)
				controls.color2:set(readcolor(values.color2) or first:Lerp(Color3.new(1, 1, 1), 0.6))
				controls.autoload:set(values.autoload == "true")
				showstyle(values)
				isreading = false
			end

			controls.title = look:textfield({ name = "title", placeholder = defaulttitle, callback = change("title") })
			controls.effect = look:dropdown({
				name = "effect",
				items = library.effectnames,
				default = "none",
				callback = function(effect)
					change("effect")(effect ~= "none" and effect or "")
				end,
			})
			controls.color = look:colorpicker({
				name = "color",
				default = library.theme.accent,
				alpha = false,
				callback = change("color"),
			})
			controls.color2 = look:colorpicker({
				name = "second color",
				default = library.theme.glow,
				alpha = false,
				callback = change("color2"),
			})
			controls.autoload = look:toggle({
				name = "load by itself",
				callback = function(value)
					change("autoload")(value and "true" or "")
				end,
			})
			look:label("press save to keep it")

			local function open(name)
				local source, message = library:readextension(name)
				if source then
					opened = string.lower(name)
					code:set(source)
					savedcode = code.value
				end
				return source, message
			end

			local function save(name)
				local source = code:get()
				-- the name of another script was typed or picked, saving would replace that one
				local _, realname = getpath("", name, ".lua")
				local button = "save " .. realname
				if realname ~= opened and confirmed ~= button and table.find(library:getextensions(), realname) then
					confirmed = button
					return false, "press save again to replace " .. realname
				end
				local issaved, message = library:saveextension(name, source)
				if issaved then
					opened = string.lower(string.match(name, "^%s*(.-)%s*$"))
					savedcode, confirmed = source, nil
				end
				return issaved, message
			end

			-- runs what's in the editor, also when it isn't saved
			local function runcode(name)
				local isloaded, message = library:runextension(name, code:get())
				if isloaded then
					local _, realname = getpath("", name, ".lua")
					opened = realname
					code:markline()
				else
					report(message)
				end
				return isloaded, message
			end

			field, status, refresh =
				createfilemenu(menu:section("extensions", "left"), menu:section("manage", "left"), "extension", {
					rows = 6,
					hint = extensionfolder and gamename or noextensions,
					get = function()
						return library:getextensions()
					end,
					pick = function(name)
						if name == opened then
							setstatus(name .. " is in the editor")
						elseif candrop("pick " .. name) then
							local _, message = open(name)
							setstatus(message)
						else
							setstatus("press edit to drop the changes in the editor")
						end
					end,
					save = function(name)
						local issaved, message = save(name)
						editorstatus:set(message)
						return issaved, message
					end,
					run = function(name)
						local _, realname = getpath("", name, ".lua")
						if name == "" or realname == opened then
							local isloaded, message = runcode(name ~= "" and name or "untitled")
							editorstatus:set(message)
							return isloaded, message
						end
						return library:loadextension(name)
					end,
					edit = function(name)
						local _, realname = getpath("", name, ".lua")
						if name ~= "" and realname ~= opened then
							local source, message = open(name)
							if not source then
								return source, message
							end
						end
						confirmed = nil
						editor:setopen(true)
						editorstatus:set("editing " .. opened)
						return true, opened ~= "" and "opened " .. opened or "write it in the editor"
					end,
					unload = function(name)
						return library:unloadextension(name)
					end,
					delete = function(name)
						return library:deleteextension(name)
					end,
				})

			local script = editor.section
			script:button({
				name = "run",
				callback = function()
					local name = opened ~= "" and opened or field.box.Text
					local _, message = runcode(name ~= "" and name or "untitled")
					setstatus(message)
				end,
			}, {
				name = "save",
				callback = function()
					local _, message = save(field.box.Text) -- the name is typed in the main window
					setstatus(message)
					refresh()
				end,
			}, {
				name = "new",
				callback = function()
					if not candrop("new") then
						setstatus("press new again to drop the changes")
						return
					end
					opened = ""
					field:set("")
					code:set(newscript)
					savedcode = code.value
					setstatus("save it to give it a name")
				end,
			})
			script:button({
				name = "select all",
				callback = function()
					code:selectall()
				end,
			}, {
				name = "copy all",
				callback = function()
					if setclipboard then
						setclipboard(code:get())
						setstatus("copied the script")
					else
						code:selectall()
						setstatus("press ctrl and c to copy it")
					end
				end,
			})
			editorstatus = script:label("run tries it without saving")
			code = script:code({ name = "lua", default = newscript, fill = true, callback = readstyle })
			local codearea = code.box.Parent.Parent
			editor.layers[3], editor.gutter = codearea, codearea.lines
			savedcode = code.value

			style:add(previewlabel, function()
				return 1
			end)
			readstyle()
			themehooks[#themehooks + 1] = function()
				readstyle()
			end

			-- after the script made its own tabs and options, so extensions can use them
			task.defer(function()
				if library.extensiontab ~= self then
					return
				end
				for _, name in library:getextensions() do
					local source = library:readextension(name)
					if source and library:getstyle(source).autoload == "true" then
						local isloaded, message = library:runextension(name, source)
						if not isloaded then
							library:notify({ title = "could not load " .. name, text = message, duration = 10 })
						end
					end
				end
			end)
		end
	end)()
end

-- the avatar preview, in a function of its own because luau only allows 200 locals in one
(function()
	local panelwidth = 250
	local minpanel, maxpanel = Vector2.new(170, 220), Vector2.new(500, 800)
	local panelgap = 8 -- space between the window and the panel
	local connectiongaps = { gap = panelgap, attached = -1 } -- attached panels share the line between them
	local snapdistance = 14 -- how close the panel has to be dragged to stick to the window again
	local fieldofview = 26
	local modelshare = 0.66 -- how much of the height the model fills until setview is called
	local hatsize = 4 -- bigger accessories don't count for how big the model is
	local settleddistance = 20 -- a limb farther than this from the root hasn't settled yet
	local idleanimation = "rbxassetid://507766388"
	local black, white = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
	local players = cloneref(game:GetService("Players"))

	-- your own avatar, or a plain one when it can't be downloaded
	local function loadmodel()
		local isloaded, description =
			pcall(players.GetHumanoidDescriptionFromUserId, players, players.LocalPlayer.UserId)
		if not isloaded then
			description = Instance.new("HumanoidDescription")
		end
		local model = players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)

		for _, instance in model:GetDescendants() do
			if instance:IsA("LuaSourceContainer") then
				instance:Destroy()
			end
		end
		model.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		model.HumanoidRootPart.Anchored = true
		model:PivotTo(CFrame.new())
		return model
	end

	-- a copy without any textures, so it can be one flat color
	-- also returns which part of the model each part of the copy follows
	local function createflatcopy(model)
		-- numbered to find them again, a clone can have its parts in another order
		local originals = model:GetDescendants()
		for index, instance in originals do
			if instance:IsA("BasePart") then
				instance:SetAttribute("index", index)
			end
		end

		local copy, followers = model:Clone(), {}
		for _, instance in copy:GetDescendants() do
			if instance:IsA("BasePart") then
				followers[#followers + 1] = { original = originals[instance:GetAttribute("index")], copy = instance }
			end
		end

		for _, instance in copy:GetDescendants() do
			if instance:IsA("BasePart") then
				instance.Anchored = true
				instance.Color = white
				instance.Material = Enum.Material.SmoothPlastic
				if instance:IsA("MeshPart") then
					instance.TextureID = ""
				end
			elseif instance:IsA("SpecialMesh") then
				instance.TextureId = ""
				instance.VertexColor = Vector3.new(1, 1, 1)
			elseif
				instance:IsA("Decal")
				or instance:IsA("SurfaceAppearance")
				or instance:IsA("Clothing")
				or instance:IsA("ShirtGraphic")
				or instance:IsA("BodyColors")
				or instance:IsA("JointInstance")
				or instance:IsA("Humanoid")
			then
				instance:Destroy()
			end
		end
		return copy, followers
	end

	-- what one tab shows in the panel
	local previewclass = {}
	previewclass.__index = previewclass

	local function createviewport(preview, zindex)
		return create("ViewportFrame", {
			BackgroundTransparency = 1,
			CurrentCamera = preview.camera,
			Size = UDim2.fromScale(1, 1),
			ZIndex = zindex,
			Parent = preview.field,
		})
	end

	-- draws a model in one flat color over your avatar, change it with ImageColor3 and ImageTransparency
	-- without a model it's a copy of your avatar that moves along with it
	function previewclass:addshape(model, zindex)
		local viewport = createviewport(self, zindex or 2)
		viewport.Ambient, viewport.LightColor = white, black
		if not model then
			local copy, followers = createflatcopy(self.body)
			model = copy
			self.shapes[#self.shapes + 1] = { viewport = viewport, followers = followers }
		end
		model.Parent = viewport
		return viewport
	end

	-- how far the camera is from the model and how much it's moved, in studs
	function previewclass:setview(away, x, y)
		self.away, self.x, self.y = away, x, y
		self.camera.CFrame = CFrame.new(self.middle) * CFrame.Angles(0, self.angle, 0) * CFrame.new(x, y, away)
	end

	-- how big the model is and where the camera points, in studs
	-- the limbs stay where your character is until the joints settle, a frame or two after the model
	-- is in the viewport, so it's measured again until they've caught up
	function previewclass:measure()
		local root = self.body:FindFirstChild("HumanoidRootPart")
		local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
		local issettled = true
		for _, part in self.body:GetDescendants() do
			local isbody = part:IsA("BasePart") and part.Name ~= "HumanoidRootPart"
			if isbody and (part.Name ~= "Handle" or part.Size.Magnitude < hatsize) then
				if root and (part.Position - root.Position).Magnitude > settleddistance then
					issettled = false
				end
				local half = part.Size / 2
				low, high = low:Min(part.Position - half), high:Max(part.Position + half)
			end
		end
		if low.X == math.huge then -- nothing to measure yet
			return
		end

		self.ismeasured = issettled
		self.middle = (low + high) / 2
		self:setview((high.Y - low.Y) / modelshare / 2 / math.tan(math.rad(fieldofview / 2)) + 1, self.x, self.y)
	end

	function previewclass:build(model)
		self.field = create("Frame", {
			Name = self.title,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			ZIndex = 2,
			Parent = self.panel.well,
		})
		self.camera = create("Camera", { FieldOfView = fieldofview, Parent = self.field })
		self.view = createviewport(self, 1)
		self.view.Ambient = Color3.fromRGB(165, 165, 170)
		self.view.LightColor = Color3.fromRGB(170, 170, 170)
		self.layer = create("Frame", {
			Name = "layer",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 4,
			Parent = self.field,
		})

		model.Parent = create("WorldModel", { Parent = self.view }) -- animations only play in one of these
		self.body = model
		self.away, self.x, self.y = 0, 0, 0
		self:measure()

		local animator = model.Humanoid:FindFirstChildOfClass("Animator")
			or create("Animator", { Parent = model.Humanoid })
		local track = animator:LoadAnimation(create("Animation", { AnimationId = idleanimation }))
		track.Looped = true
		track:Play()
	end

	function previewclass:step(delta)
		-- the idle animation is slow, so 60 times a second is enough unless it's being turned
		self.waited = self.waited + delta
		if self.waited < 1 / 61 and self.angle == self.drawnangle then
			return
		end

		local waited = self.waited
		self.waited, self.drawnangle = 0, self.angle
		self.draws = self.draws + 1
		if not self.ismeasured then
			self:measure()
		end
		self:setview(self.away, self.x, self.y)
		if self.draw then
			self.draw(self, waited)
		end

		for index = #self.shapes, 1, -1 do
			local shape = self.shapes[index]
			if shape.viewport.Parent then
				for _, follower in shape.followers do
					follower.copy.CFrame = follower.original.CFrame
				end
			else
				table.remove(self.shapes, index)
			end
		end
	end

	-- shows or hides the panel for this tab
	function previewclass:setvisible(isvisible)
		self.isvisible = isvisible
	end

	-- how the panel is connected to the window: "gap" or "attached"
	function previewclass:setconnection(connection)
		assert(connectiongaps[connection], "connection has to be gap or attached")
		self.connection = connection
		self.panel.gap = connectiongaps[connection]
	end

	local panelclass = {}

	-- smaller on small screens, so it fits beside the window
	function panelclass:getwidth()
		if not library.ismobile then
			return panelwidth
		end
		local screen = self.gui.AbsoluteSize
		if screen.Y > screen.X then -- it's under the window there
			return math.min(self.window.frame.Size.X.Offset, maxpanel.X)
		end
		return math.floor(math.clamp(screen.X * 0.34 - panelgap * 3, minpanel.X, panelwidth))
	end

	-- next to the window, on the left when there's no room on the right and under it on a narrow screen
	-- returns the position, how tall it should be there and which side of the window that is
	function panelclass:getdock()
		local frame, screen = self.window.frame, self.gui.AbsoluteSize
		local corner = frame.AbsolutePosition - self.window.gui.AbsolutePosition
		local size, width = frame.AbsoluteSize, self.frame.Size.X.Offset

		local gap = self.gap
		local right, left = corner.X + size.X + gap, corner.X - gap - width
		if right + width <= screen.X then
			return Vector2.new(right, corner.Y), size.Y, "right"
		elseif left >= 0 then
			return Vector2.new(left, corner.Y), size.Y, "left"
		end

		local under = corner.Y + size.Y + gap
		if under + minpanel.Y <= screen.Y then
			return Vector2.new(corner.X, under), math.min(size.Y, screen.Y - under), "under"
		end
		return Vector2.new(right, corner.Y), size.Y, "right" -- kept on the screen by place
	end

	-- resizes the panel, until then it's as tall as the window
	function panelclass:setsize(width, height)
		local screen = self.gui.AbsoluteSize
		self.isresized = true
		self.frame.Size = UDim2.fromOffset(
			math.round(math.min(math.clamp(width, minpanel.X, maxpanel.X), screen.X)),
			math.round(math.min(math.clamp(height, minpanel.Y, maxpanel.Y), screen.Y))
		)
	end

	function panelclass:place(position)
		local limit = self.gui.AbsoluteSize - self.frame.AbsoluteSize
		self.frame.Position = UDim2.fromOffset(
			math.round(math.clamp(position.X, 0, math.max(limit.X, 0))),
			math.round(math.clamp(position.Y, 0, math.max(limit.Y, 0)))
		)
	end

	-- covers the lines between the window and a panel that's attached to it, so they become one shape
	function panelclass:createseam()
		local seam = {}
		for index, color in { "outline", "border", "surface", "accent" } do
			seam[color] = create("Frame", {
				Name = "seam",
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = index + 1,
				Parent = self.window.frame,
			})
		end
		seam.gradient = create("UIGradient", { Parent = seam.accent })

		-- the window's shadow would be on top of a panel that's attached to it, so it's cut off on that side
		-- rest is the part of that side the panel doesn't reach
		local shadow = self.window.frame.shadow
		for name, image in { clip = shadow, rest = shadow:Clone() } do
			seam[name] = create("Frame", {
				Name = "shadowclip",
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 0,
				Parent = self.window.frame,
			})
			image.Parent = seam[name]
		end
		return seam
	end

	-- side is where the panel is, without one nothing is connected
	function panelclass:connect(side)
		local gap, size, own = self.gap, self.window.frame.Size, self.frame.Size
		if gap == panelgap then
			side = nil
		end
		local isunder = side == "under"
		local length = isunder and math.min(size.X.Offset, own.X.Offset) or math.min(size.Y.Offset, own.Y.Offset)
		local colors = library.barcolors
		local key = `{side} {length} {size.X.Offset} {size.Y.Offset}`
		if self.connected == key and self.seamcolors == colors then
			return
		end
		self.connected, self.seamcolors = key, colors
		if not side and not self.seam then
			return
		end
		self.seam = self.seam or self:createseam()

		local seam = self.seam
		-- inset is how far it is from the sides of the seam, reach how far it goes over the window and the panel
		local function place(part, inset, reach, thickness)
			local from = side == "left" and -gap - reach or (isunder and size.Y.Offset or size.X.Offset) - reach
			local across, along = gap + reach * 2, thickness or length - inset * 2
			part.Visible = side ~= nil
			part.Position = isunder and UDim2.fromOffset(inset, from) or UDim2.fromOffset(from, inset)
			part.Size = isunder and UDim2.fromOffset(along, across) or UDim2.fromOffset(across, along)
		end
		place(seam.outline, 0, 1)
		place(seam.border, 1, 2)
		place(seam.surface, 2, 2)
		place(seam.accent, 2, 2, accentheight)
		seam.accent.Visible = side ~= nil and not isunder
		-- goes from the color one bar ends with to the one the other starts with
		seam.accent.BackgroundTransparency = 0
		if colors then
			seam.gradient.Color = ColorSequence.new(colors[#colors], colors[1])
			-- white isn't from the theme, so the theme leaves it alone until it's painted again
			local colorsused = painted[seam.accent]
			if colorsused then
				colorsused.BackgroundColor3 = nil
			end
			seam.accent.BackgroundColor3 = Color3.new(1, 1, 1)
		else
			seam.gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
			paint(seam.accent, "BackgroundColor3", "accent")
		end

		local left = side == "left" and 0 or shadowsize
		local right = side == "right" and 0 or shadowsize
		local bottom = isunder and 0 or shadowsize
		local wide, tall = size.X.Offset, size.Y.Offset
		local function placeshadow(clip, x, y, width, height)
			clip.Position, clip.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height)
			clip.shadow.Position = UDim2.fromOffset(-shadowsize - x, -shadowsize - y)
			clip.shadow.Size = UDim2.fromOffset(wide + shadowsize * 2, tall + shadowsize * 2)
		end
		placeshadow(seam.clip, -left, -shadowsize, wide + left + right, tall + shadowsize + bottom)
		seam.rest.Visible = side ~= nil
		if isunder then
			placeshadow(seam.rest, length, tall, math.max(wide - length, 0) + shadowsize, shadowsize)
		else
			local x = side == "left" and -shadowsize or wide
			placeshadow(seam.rest, x, length, shadowsize, math.max(tall - length, 0) + shadowsize)
		end
	end

	-- called while it's dragged, it moves along with the window until it's pulled away from it
	function panelclass:setposition(x, y)
		local position = Vector2.new(x, y)
		local dock = self:getdock()
		self.isdocked = (position - dock).Magnitude <= snapdistance
		self:place(self.isdocked and dock or position)
	end

	function panelclass:getsaved()
		local position, size = self.frame.Position, self.frame.Size
		return {
			docked = self.isdocked,
			x = position.X.Offset,
			y = position.Y.Offset,
			width = self.isresized and size.X.Offset or nil,
			height = self.isresized and size.Y.Offset or nil,
			mobile = library.ismobile,
		}
	end

	function panelclass:setsaved(saved)
		-- a size from a computer is too big for a phone
		local issamekind = (saved.mobile == true) == library.ismobile
		if issamekind and tonumber(saved.width) and tonumber(saved.height) then
			self:setsize(tonumber(saved.width), tonumber(saved.height))
		end
		self.isdocked = saved.docked == true
		if not self.isdocked then
			self:place(Vector2.new(tonumber(saved.x) or 0, tonumber(saved.y) or 0))
		end
	end

	function panelclass:load()
		self.isloading = true
		local isloaded, reason = pcall(function()
			self.model = loadmodel()
		end)
		self.status.Text = isloaded and "" or "could not load the model"
		if not isloaded then
			warn("could not load the preview: " .. tostring(reason))
		end
	end

	-- a preview that was never open is drawn a few times while the panel is hidden, so opening it is quick
	function panelclass:getnew()
		if not library.open or not self.window.isplaced or self.window.ismoving then
			return nil
		end
		for _, preview in self.previews do
			if preview.isvisible and preview.draws < 12 then
				return preview
			end
		end
		return nil
	end

	-- runs every frame, shows the preview of the page that's open
	function panelclass:step(delta)
		local shown
		if library.open and not library.ismenuopen then
			for _, preview in self.previews do
				if preview.isvisible and isshown(preview.page, self.window.frame) then
					shown = preview
				end
			end
		end

		if self.gui.Enabled ~= (shown ~= nil) then
			self.gui.Enabled = shown ~= nil
			library.updatehovers()
			library.updateshines()
		end
		local isopen = shown ~= nil
		if not isopen then
			self:connect(nil)
		end
		shown = shown or self:getnew()
		if not shown then
			return
		end

		if self.isdocked then
			self.gap = connectiongaps[shown.connection]
			local position, height, side = self:getdock()
			local width, size = self:getwidth(), self.frame.Size
			if not self.isresized and (width ~= size.X.Offset or height ~= size.Y.Offset) then
				self.frame.Size = UDim2.fromOffset(width, height)
				position, height, side = self:getdock()
			end
			self:place(position)
			if isopen then
				-- the edge of the screen can keep it away from the window
				local place = self.frame.Position
				local isbeside = math.abs(place.X.Offset - position.X) < 1 and math.abs(place.Y.Offset - position.Y) < 1
				self:connect(isbeside and side or nil)
			end
		else
			self:connect(nil)
		end
		if not self.isloading then
			task.spawn(self.load, self)
		end
		if self.model and not shown.body then
			shown:build(self.model:Clone())
		end
		-- all of them stay in the panel, so switching only shows another one
		if self.shown ~= shown then
			self.shown = shown
			self.subtitle.Text = shown.title
		end
		for _, preview in self.previews do
			if preview.field then
				preview.field.Visible = preview == shown
			end
		end
		if shown.body then
			shown:step(delta)
		end
	end

	local function createpreviewpanel(window)
		local size = Vector2.new(panelwidth, window.frame.Size.Y.Offset)
		local gui, frame, surface =
			createpanel(overlayorder, Vector2.zero, size, sectionshinewidth, sectionshineglow, "accent bar")

		local title = createlabel(surface, "preview", "text")
		title.FontFace = library.boldfont
		title.Position = UDim2.fromOffset(edge, accentheight)
		title.Size = UDim2.new(1, -edge * 2, 0, headerheight)

		-- the page that's being shown, on the right
		local subtitle = createlabel(surface, "", "textdim")
		subtitle.Position = title.Position
		subtitle.Size = title.Size
		subtitle.TextXAlignment = Enum.TextXAlignment.Right

		local area, well = createwell(surface, "preview")
		area.Active = true
		area.Position = UDim2.fromOffset(edge, accentheight + headerheight)
		area.Size = UDim2.new(1, -edge * 2, 1, -accentheight - headerheight - edge)
		createpattern(well)

		local status = createlabel(well, "loading the model", "textdim")
		status.TextXAlignment = Enum.TextXAlignment.Center
		status.ZIndex = 5

		local panel = setmetatable({
			window = window,
			gui = gui,
			frame = frame,
			well = well,
			subtitle = subtitle,
			status = status,
			isdocked = true,
			gap = panelgap,
			previews = {},
			pressables = {},
		}, {
			__index = function(_, key)
				-- the window's popups can reach over the panel, and cover what's behind them there too
				if key == "popup" then
					return window.popup
				end
				return panelclass[key]
			end,
		})

		-- dragging the model turns it, dragging the edge moves the panel
		makepressable(panel, area, function() end, function(input)
			local preview = panel.shown
			if not preview then
				return
			end
			local start, angle = nil, preview.angle
			startdrag(input, function(position)
				start = start or position.X
				preview.angle = angle - (position.X - start) / 70
			end, function() end)
		end)
		makedraggable(panel)
		makeresizable(panel)
		connect(runservice.RenderStepped, function(delta)
			panel:step(delta)
		end)

		window.previewpanel = panel
		window:addshaderwell(well)
		library.options["overlays/preview"] = panel -- configs save where it is
		return panel
	end

	-- shows your avatar in a panel next to the window while this tab or subtab is open
	-- options are title and draw, which gets the preview and the time since the last call, to draw things on it
	-- the preview has the body, camera, view, layer (a frame over the model), middle and away
	function tabclass:preview(options)
		options = options or {}
		local panel = self.window.previewpanel or createpreviewpanel(self.window)
		local preview = setmetatable({
			panel = panel,
			page = self.page,
			title = options.title or self.name,
			draw = options.draw,
			isvisible = true,
			connection = "gap",
			angle = math.rad(200), -- turned a little to the side
			waited = 0,
			draws = 0,
			shapes = {},
		}, previewclass)
		panel.previews[#panel.previews + 1] = preview
		return preview
	end
end)()

-- the option at a path like "combat/general/main/option one", the same paths configs use
function library:getoption(path)
	return library.options[path]
end

-- calls a function when the library is unloaded
function library:onunload(callback)
	self.unloadcallbacks[#self.unloadcallbacks + 1] = callback
end

function library:unload()
	for _, callback in library.unloadcallbacks do
		task.spawn(callback)
	end
	table.clear(library.unloadcallbacks)
	library.hidetooltip() -- one that's still waiting would stay on the screen

	for _, connection in library.connections do
		connection:Disconnect()
	end

	if library.restoremouse then
		if iswindowopen() then
			setmouseunlocked(false)
		end

		library.restoremouse()
		library.restoremouse = nil
	end

	if library.restorefps then
		library.restorefps()
		library.restorefps = nil
	end

	for _, gui in library.guis do
		gui:Destroy()
	end

	table.clear(library.connections)
	table.clear(library.guis)
	table.clear(library.windows)
	table.clear(library.overlays)
	table.clear(library.notifications)
	library.notificationgui = nil
	library.mobile = nil
	table.clear(library.bars)
	table.clear(library.patterns)
	table.clear(library.panels)
	table.clear(library.grips)
	table.clear(library.scrolls)
	table.clear(library.shines)
	table.clear(library.options)
	table.clear(library.defaults)
	table.clear(library.entries)
	table.clear(library.infolabels)
	table.clear(library.riskylabels)
	table.clear(library.extensions)
	table.clear(library.scopes)
	library.extensiontab = nil
	library.editor = nil
	table.clear(hotkeys)
	table.clear(painted)
	table.clear(fades)
	table.clear(hovering)
	table.clear(themehooks)
	table.clear(hotkeyhooks)

	if env.library == library then
		env.library = nil
	end
end

env.library = library
return library
