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
	shineenabled = true,
	shineparts = { "accent bar", "title", "groupboxes", "overlays", "notifications" }, -- what has a shine, change it with setshineparts
	togglekey = Enum.KeyCode.RightControl,
	overlays = {},
	notifications = {}, -- the ones on the screen, oldest first
	ismenuopen = guiservice.MenuIsOpen, -- roblox's escape menu, everything hides while it's open
	unloadcallbacks = {},
	options = {}, -- every option that's saved in configs, by where it is in the ui
	theme = {
		-- the colors of the default preset are added below
		shine = Color3.fromRGB(255, 255, 255),
		checkerlight = Color3.fromRGB(112, 113, 117),
		checkerdark = Color3.fromRGB(66, 67, 70),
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
	presetnames = { "default", "light", "chudvision" },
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
	},
	-- what each game's folder is called, by place id
	games = {
		[123974602339071] = "just a baseplate",
		[72920620366355] = "operation one",
	},
}

local mainfolder = "SpectralScripts"
local assetfolder = mainfolder .. "/assets"
local themefolder = mainfolder .. "/themes"
local gamesfolder = mainfolder .. "/games"
local fonturl =
	"https://raw.githubusercontent.com/AllskyTeam/allsky/c8b8ab092956905802d29df683b117d0340a10ec/config_repo/overlay/system_fonts/"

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
local sliderheight = rowheight + barheight + 4 -- the name, the bar and a gap under it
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

local folders = { mainfolder, assetfolder, themefolder, gamesfolder }

local gamename = library.games[game.PlaceId]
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
	theme.raised = theme.surface:Lerp(white, islight and 0.6 or 0.07) -- buttons and the selected tab
	theme.rowdark = theme.section:Lerp(black, islight and 0.06 or 0.18) -- the rows of lists and dropdowns take turns
	theme.rowlight = theme.section:Lerp(white, 0.03)
	theme.rowhover = theme.section:Lerp(islight and black or white, 0.1)
	theme.rowselected = theme.section:Lerp(theme.accent, 0.2)
	theme.textshine = islight and theme.glow or white -- white text can't be seen on a light window
	theme.textoutline = isbright(theme.text) and theme.outline or theme.section -- dark text gets a light outline
end

mixcolors()

-- which theme color each property uses, so changing the theme can recolor everything
local painted = {}
local themehooks = {} -- functions that run after the theme changes

-- gives a property a color from the theme, fading to it when there's a tween info
local function paint(instance, property, color, info)
	local entries = painted[instance]
	if not entries then
		entries = {}
		painted[instance] = entries
	end

	local entry = entries[property]
	if not entry then
		entry = {}
		entries[property] = entry
	end

	if entry.tween then
		entry.tween:Cancel()
		entry.tween = nil
	end

	entry.color = color
	if info then
		entry.tween = tweenservice:Create(instance, info, { [property] = library.theme[color] })
		entry.tween:Play()
	else
		instance[property] = library.theme[color]
	end
end

local colorproperties = {
	BackgroundColor3 = true,
	Color = true,
	ImageColor3 = true,
	ScrollBarImageColor3 = true,
	TextColor3 = true,
}

-- colors can be the name of a theme color
local function create(class, properties)
	local instance = Instance.new(class)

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

-- an open popup covers whatever is behind it
local function iscovered(window, frame, position)
	local popup = getpopupat(window, position)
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
	if getpopupat(window, position) then
		return true
	end

	for _, control in window.pressables do
		if isinside(control, position) and isshown(control, window.frame) then
			return true
		end
	end

	return false
end

local function makedraggable(window)
	local gui, frame = window.gui, window.frame
	local draginput, dragstart, framestart

	local function getpointer(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			return Vector2.new(input.Position.X, input.Position.Y)
		end

		return userinputservice:GetMouseLocation()
	end

	local function stop()
		draginput = nil
	end

	connect(frame.InputBegan, function(input)
		if draginput or not ispressed(input) then
			return
		end

		-- pressing a tab or toggle shouldn't drag the window
		if iscontrolpressed(window, input.Position) then
			return
		end

		draginput = input
		dragstart = getpointer(input)
		framestart = frame.AbsolutePosition - gui.AbsolutePosition
	end)

	-- moves once per frame with the newest pointer position, right before drawing
	connect(runservice.RenderStepped, function()
		if not draginput then
			return
		end

		if not library.open then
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
	return create("ImageLabel", {
		Name = "pattern",
		BackgroundTransparency = 1,
		Image = patternimage,
		ImageColor3 = "pattern",
		ImageTransparency = patterntransparency,
		ScaleType = Enum.ScaleType.Tile,
		Size = UDim2.fromScale(1, 1),
		TileSize = UDim2.fromOffset(patternsize, patternsize),
		Parent = parent,
	})
end

-- a sunken area for tabs, with the box that slides to the selected one
local function createtabarea(owner, parent)
	local area, well = createwell(parent, "tabarea")

	createpattern(well)

	owner.tabholder = createlayer(well, "well", wellpadding)
	owner.tabholder.Name = "tabs"
	owner.tabholder.BackgroundTransparency = 1

	owner.indicator = createlayer(owner.tabholder, "outline", 0)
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
	paint(label, "TextColor3", color, hovertween)
end

-- plain frames are used for pressing because buttons switch the cursor to a hand
local function listenpress(window, frame, onhover, onpress)
	connect(frame.InputBegan, function(input)
		if iscovered(window, frame, input.Position) then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement then
			onhover(true)
		elseif ispressed(input) then
			onpress(input)
		end
	end)

	connect(frame.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			onhover(false)
		end
	end)
end

-- makes a frame clickable, pressing it doesn't drag the window
local function makepressable(window, frame, onhover, onpress)
	window.pressables[#window.pressables + 1] = frame
	listenpress(window, frame, onhover, onpress)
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

local function updateshine(shine)
	shine.instance.Visible = library.shineenabled and table.find(library.shineparts, shine.part) ~= nil
end

-- remembers a shine so it can be shown or hidden later, part is one of library.shineparts
local function addshine(instance, part)
	local shine = { instance = instance, part = part }
	library.shines[#library.shines + 1] = shine
	updateshine(shine)
end

-- a white glint that slowly crosses an accent bar and lights up the area around it
-- the glow is made of 1px rows that get shorter and fainter further from the bar
local function createshine(bar, width, reach, part)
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

	addshine(clip, part)
	return clip, animate(glint, shinetween, { Position = UDim2.fromScale(1, 0) })
end

-- the same shine for text, a glowing white copy on top that only shows where the light is
local function createtextshine(label, text)
	local copy = createlabel(label, text, "textshine")
	copy.Name = "shine"
	copy.FontFace = label.FontFace

	local stroke = copy:FindFirstChildOfClass("UIStroke")
	paint(stroke, "Color", "glow")
	stroke.Transparency = 0.45

	for _, target in { copy, stroke } do
		local gradient = create("UIGradient", {
			Offset = Vector2.new(-1, 0),
			Transparency = shinefalloff,
			Parent = target,
		})
		animate(gradient, shinetween, { Offset = Vector2.new(1, 0) })
	end

	addshine(copy, "title")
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
			if state == Enum.PlaybackState.Completed then
				popup.clip.Visible = false
				popup.clip.Parent = popup.window.storage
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
	local height = popup.content.Size.Y.Offset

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

local function openpopup(popup)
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

-- makes an empty popup, its height follows popup.content
-- update(islit, isopen) runs when the button is hovered and when the popup opens or closes
local function createemptypopup(window, button, height, update)
	local clip = create("Frame", {
		Name = "popup",
		Active = true,
		BackgroundColor3 = "outline",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(popupwidth, 0),
		Visible = false,
		ZIndex = 20,
		Parent = window.storage,
	})
	createlayer(createlayer(clip, "border", 1), "section", 1)

	local popup = {
		window = window,
		button = button,
		clip = clip,
		content = create("Frame", {
			Name = "content",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, height),
			Parent = clip,
		}),
		hovered = false,
		update = update,
	}
	return popup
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
local function createpopup(window, button, height, update)
	local popup = createemptypopup(window, button, height, update)

	makepressable(window, button, function(ishovered)
		popup.hovered = ishovered
		updatepopup(popup)
	end, function()
		togglepopup(popup)
	end)

	return popup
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
	library.options[flag] = option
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

	if section.popup and ispopupopen(section.popup) then
		layoutpopup(section.popup)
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
		stopped.stop()
	end
end

-- calls move with the pointer's position every frame until it's released, then calls stop
local function startdrag(input, move, stop)
	stopdrag()
	drag = { input = input, move = move, stop = stop }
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

function sliderclass:set(value)
	local steps = math.round((value - self.min) / self.step)
	value = math.clamp(self.min + steps * self.step, self.min, self.max)
	value = tonumber(string.format("%.4f", value)) -- hides rounding errors like 0.30000000000000004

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
	-- grows from the middle of the row
	animate(row.mark, info and slidetween or snaptween, { Size = UDim2.new(0, 1, islit and 1 or 0, 0) })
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
	if self.onchange then
		self.onchange()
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

-- replaces the items, the selected one stays selected if it's still there
function choiceclass:setitems(items)
	self.items = table.clone(items)

	-- the first items are just there, later changes are animated
	local info = self.isready and slidetween or snaptween
	self.isready = true

	local oldrows = {}
	for _, row in self.rows do
		oldrows[row.item] = oldrows[row.item] or {}
		table.insert(oldrows[row.item], row)
	end

	self.rows = {}
	for index, item in self.items do
		local row = oldrows[item] and table.remove(oldrows[item], 1)
		if row then
			row.index = index
			updaterow(self, row, hovertween)
		else
			row = addrow(self, item, index)
			faderow(row, true, info)
		end
		self.rows[index] = row
		animate(row.frame, info, { Position = UDim2.fromOffset(0, (index - 1) * rowheight) })
	end

	for _, rows in oldrows do
		for _, row in rows do
			removerow(self, row)
		end
	end

	animate(self.scroll, info, { CanvasSize = UDim2.fromOffset(0, #items * rowheight) })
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
	layoutsection(section)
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
	label.TextTruncate = Enum.TextTruncate.AtEnd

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

-- adds a thick bar with its value in the middle
-- options are name, min, max, default, step, suffix and callback
function sectionclass:slider(options)
	local min, max = options.min or 0, options.max or 100
	if min >= max then
		error("slider max must be bigger than min", 2)
	end

	local row = createrow(self, options.name, sliderheight)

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
	}, sliderclass)

	makepressable(self.window, bar, function(ishovered)
		slider.hovered = ishovered
		updatesliderhover(slider)
	end, function(input)
		slider.dragged = true
		updatesliderhover(slider)

		startdrag(input, function(position)
			slider:set(min + (max - min) * getfraction(track, position))
		end, function()
			slider.dragged = false
			updatesliderhover(slider)
		end)
	end)

	slider:set(options.default or min)
	slider.callback = options.callback -- added last so the default doesn't call it
	addoption(self, options, slider)
	return slider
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

-- the scrolling rows of a list or dropdown, onpick runs when one is pressed
local function createchoice(window, parent, multi, onpick)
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

	local choice = setmetatable({
		items = {},
		rows = {}, -- in the same order as the items
		spares = {}, -- hidden rows that can be used again
		scroll = scroll,
		multi = multi == true,
		value = multi and {} or nil,
	}, choiceclass)

	function choice.createrow()
		local frame = create("Frame", {
			Name = "item",
			Active = true,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, rowheight),
			Parent = scroll,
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

		local row = { frame = frame, label = label, mark = mark }
		listenpress(window, frame, function(ishovered)
			row.hovered = ishovered
			if not row.isleaving then
				updaterow(choice, row, hovertween)
			end
		end, function()
			if row.isleaving then
				return
			end
			pickitem(choice, row.item)
			if onpick then
				onpick()
			end
		end)
		return row
	end

	return choice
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
	local popup = createemptypopup(window, row, #items * rowheight + 4, update)
	popup.isdropdown = true
	popup.width = menuwidth

	local choice = createchoice(window, createholder(popup), false, function()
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

-- a scrolling box of items, options are name, items, default, rows, multi and callback
function sectionclass:list(options)
	local rows = options.rows or listrows
	local frame, surface = createfield(self, options.name, rows * rowheight + 4)
	self.window.pressables[#self.window.pressables + 1] = frame

	-- makes the section as tall as the page, with the list taking up what's left
	if options.fill then
		local row = frame.Parent
		self.isfilled = true
		self.frame.Size = UDim2.fromScale(1, 1)
		row.Size = UDim2.new(1, -sectionpadding * 2, 1, -row.Position.Y.Offset - self.bottom)
		frame.Size = UDim2.new(1, 0, 1, -rowheight - fieldgap)
	end

	paint(surface, "BackgroundColor3", "rowdark")
	local list = createchoice(self.window, surface, options.multi)
	list:setitems(options.items or {})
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

	local popup = createpopup(window, frame, 0, function(islit, isopen)
		light(islit)
		local color = isopen and "accent" or islit and "text" or "textdim"
		paint(minus, "BackgroundColor3", color, hovertween)
		paint(plus, "BackgroundColor3", color, hovertween)
		animate(plus, slidetween, { Size = UDim2.fromOffset(1, isopen and 0 or 7) })
	end)
	popup.isdropdown = true

	local dropdown = createchoice(window, createholder(popup), options.multi, function()
		if options.multi then
			return -- stays open to pick more
		end

		closepopupsoon(popup)
	end)

	function dropdown.onchange()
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
		local rows = math.clamp(#dropdown.items, 1, dropdownrows)
		popup.content.Size = UDim2.new(1, 0, 0, rows * rowheight + 4)
		if ispopupopen(popup) then
			layoutpopup(popup)
		end
	end

	dropdown:setitems(options.items or {})
	dropdown:set(options.default)
	dropdown.onchange()
	dropdown.callback = options.callback -- added last so the default doesn't call it
	addoption(self, options, dropdown)
	return dropdown
end

local labelclass = {}
labelclass.__index = labelclass

-- adds a line of text, label:set(text) changes it
function sectionclass:label(text)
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

-- draws a text box's text letter by letter, so typed letters rise in, deleted ones fall out
-- and the caret glides, returns a function that fades the caret in or out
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
				painted[label] = nil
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
	local focuscaret = createtyping(surface, box, options.placeholder or "")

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

	makepressable(self.window, cover, function(hovered)
		ishovered = hovered
		update()
	end, function()
		-- waits until the press is over, because pressing outside a text box ends typing
		task.defer(box.CaptureFocus, box)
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

		if key == Enum.KeyCode.Backspace then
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
	if not key or library.ismenuopen or (ismouse and isused) or userinputservice:GetFocusedTextBox() then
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
	connect(keylabel:GetPropertyChangedSignal("TextBounds"), resize)

	local hotkey = setmetatable({
		window = window,
		name = options.name,
		mode = options.mode or "toggle",
		active = toggle ~= nil and toggle.value,
		hovered = false,
		toggle = toggle,
		label = link.label,
		border = border,
		surface = surface,
		keylabel = keylabel,
		resize = resize,
	}, hotkeyclass)

	hotkey.menu, hotkey.menuchoice = createmenu(window, area, hotkeymodes, function()
		updatehotkey(hotkey)
	end, function()
		return listening == nil -- the right button is being picked as the key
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

	hotkeys[#hotkeys + 1] = hotkey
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
		end)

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
		createchecker(checker, swatchwidth - 2, boxsize - 2, 3)
		local swatch = createlayer(checker, "shine", 0) -- shows the picked color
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
		picker.popup = createpopup(section.window, area, height, update)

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
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Position = UDim2.fromOffset(0, -1)

	makepressable(window, frame, function(ishovered)
		paint(border, "BackgroundColor3", ishovered and "accent" or "border", hovertween)
		fadetext(label, ishovered and "text" or "textdim")
	end, function()
		paint(surface, "BackgroundColor3", "accent")
		paint(surface, "BackgroundColor3", "raised", filltween)

		if options.callback then
			task.spawn(options.callback)
		end
	end)
end

-- adds a row of 1 to 3 buttons, give it one table with a name and callback for each button
function sectionclass:button(...)
	local buttons = { ... }
	if #buttons == 0 or #buttons > maxbuttons then
		error("a row holds 1 to " .. maxbuttons .. " buttons", 2)
	end

	local row = createrow(self, "buttons", buttonheight + buttongap, (buttonheight + buttongap) / 2)
	for index, options in buttons do
		createbutton(self.window, row, options, index, #buttons)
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

	for _, kind in { "toggle", "slider", "dropdown", "list", "textfield", "hotkey", "colorpicker", "label" } do
		local add = sectionclass[kind]
		sectionclass[kind] = function(section, options)
			local option = add(section, options)
			option.sectionrow, option.rowsection = section.rows[#section.rows], section
			option.setvisible = setvisible
			return option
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

	return setmetatable({
		window = window,
		frame = frame,
		body = body,
		path = path,
		top = sectiontop,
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
			Position = UDim2.fromOffset(3 + (index - 1) * (dotsize + 2), (rowheight - dotsize + 1) / 2),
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
		ispopup = true,
	}, sectionclass)

	return popup.section
end

local tabclass = {}
tabclass.__index = tabclass

local function updatetab(tab)
	local isselected = tab.owner.selected == tab

	tab.page.Visible = isselected
	tab.page.Parent = isselected and tab.pageparent or tab.window.storage
	if tab.subtabarea then
		tab.subtabarea.Visible = isselected
	end

	fadetext(tab.label, isselected and "accent" or tab.hovered and "text" or "textdim")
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
end

-- main tabs stack down from the top of the sidebar or up from the bottom
-- subtabs share the width of their area evenly
local function layouttabs(owner)
	local count = #owner.tabs
	local width = owner.tabholder.AbsoluteSize.X - (count - 1) * tabgap
	local step = tabheight + tabgap
	local topcount, bottomcount, bottomindex = 0, 0, 0

	for _, tab in owner.tabs do
		if tab.isbottom then
			bottomcount = bottomcount + 1
		end
	end

	for index, tab in owner.tabs do
		if owner == tab.window then
			if tab.isbottom then
				tab.button.Position = UDim2.new(0, 0, 1, tabgap - (bottomcount - bottomindex) * step)
				bottomindex = bottomindex + 1
			else
				tab.button.Position = UDim2.fromOffset(0, topcount * step)
				topcount = topcount + 1
			end
			tab.button.Size = UDim2.new(1, 0, 0, tabheight)
		else
			local left = math.floor(width * (index - 1) / count)
			local right = math.floor(width * index / count)
			tab.button.Position = UDim2.fromOffset(left + (index - 1) * tabgap, 0)
			tab.button.Size = UDim2.new(0, right - left, 1, 0)
		end
	end

	moveindicator(owner, true)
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

	tab.page.Position = UDim2.fromOffset(0, slidedistance)
	animate(tab.page, pagetween, { Position = UDim2.fromOffset(0, 0) })
end

-- owner is the window for main tabs and the parent tab for subtabs
local function createtab(owner, name, window, pageparent, isbottom)
	local button = create("Frame", {
		Name = name,
		Active = true,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = owner.tabholder,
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
	}, tabclass)

	tab.label = createlabel(button, name, "textdim")
	tab.label.FontFace = library.boldfont
	tab.label.TextXAlignment = Enum.TextXAlignment.Center
	owner.tabs[#owner.tabs + 1] = tab

	makepressable(window, button, function(ishovered)
		tab.hovered = ishovered
		updatetab(tab)
	end, function()
		tab:select()
	end)

	if #owner.tabs == 1 then
		tab:select()
	else
		updatetab(tab)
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
end

-- adds a subtab to this tab
function tabclass:subtab(name)
	if self.owner ~= self.window then
		error("a subtab can't have its own subtabs", 2)
	end

	if not self.subtabarea then
		self.subtabarea = createtabarea(self, self.window.content)
		self.subtabarea.Size = UDim2.new(1, 0, 0, subtabareaheight)
		self.subtabarea.Visible = self.window.selected == self
		layoutpagearea(self.window, true)
	end

	return createtab(self, name, self.window, self.page)
end

-- adds a titled box to a tab or subtab, side is "left" or "right"
function tabclass:section(name, side)
	side = side or "left"

	if not self.columns then
		self.columns = {}
		for index, columnside in { "left", "right" } do
			local column = create("Frame", {
				Name = columnside,
				BackgroundTransparency = 1,
				Position = UDim2.new((index - 1) / 2, (index - 1) * contentpadding / 2, 0, 6),
				Size = UDim2.new(0.5, -contentpadding / 2, 1, -6),
				Parent = self.page,
			})
			create("UIListLayout", {
				Padding = UDim.new(0, contentpadding + 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = column,
			})
			self.columns[columnside] = column
		end
	end

	if not self.columns[side] then
		error('section side must be "left" or "right"', 2)
	end

	local path = self.name .. "/" .. name
	if self.owner ~= self.window then
		path = self.owner.name .. "/" .. path
	end
	return createsection(self.window, self.columns[side], name, path)
end

local windowclass = {}
windowclass.__index = windowclass

-- fades and slides the window in or out
-- it only sits in the canvas group while fading, because text in one can look softer
function windowclass:tab(name, side)
	side = side or "top"
	if side ~= "top" and side ~= "bottom" then
		error('tab side must be "top" or "bottom"', 2)
	end

	return createtab(self, name, self, self.pageholder, side == "bottom")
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

-- shows or hides everything that should be
local function updatevisibility()
	for _, window in library.windows do
		window.gui.Enabled = library.open and not library.ismenuopen
	end

	for _, overlay in library.overlays do
		overlay.gui.Enabled = overlay.enabled and not overlay.isempty and not library.ismenuopen
		overlay.frame.Active = library.open -- clicks go through to the game while the ui is closed
	end

	if library.notificationgui then
		library.notificationgui.Enabled = not library.ismenuopen
	end
	for _, notification in library.notifications do
		notification.frame.Active = library.open
	end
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
	local watermarkgap = 13 -- space between the parts, with a line in the middle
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

	-- saves the side it's on too, so it fits with any width or screen
	function overlayclass:getsaved()
		local right = self.viewport.X - self.position.X - self.size.X
		return {
			x = self.position.X,
			y = self.position.Y,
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
		self:setposition(x, tonumber(saved.y) or 0)
	end

	-- a small panel that stays on the screen when the ui is closed, it can be dragged while the ui is open
	local function createoverlay(name, position, width, height, parts)
		local size = Vector2.new(width, height)
		local gui, frame, surface =
			createpanel(overlayorder, Vector2.zero, size, sectionshinewidth, sectionshineglow, "overlays")

		local function createholder(class)
			return create(class, {
				Name = "holder",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(width + shadowsize * 2, height + shadowsize * 2),
				Parent = gui,
			})
		end

		local content = createlayer(surface, "surface", 0, accentheight, 0, 0)
		content.BackgroundTransparency = 1
		content.ClipsDescendants = true

		local overlay = setmetatable({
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
			local change = workspace.CurrentCamera.ViewportSize.X - overlay.viewport.X
			overlay:setposition(overlay.position.X + change * overlay.anchor, overlay.position.Y)
		end
	end)

	local function getping()
		local stats = cloneref(game:GetService("Stats"))
		local isfound, ping = pcall(function()
			return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		return isfound and ping or 0
	end

	-- shows the title, build, fps, ping and time at the top of the screen
	-- options are title, accenttitle and build, see overlayclass for what it can do
	function library:watermark(options)
		options = options or {}
		local viewport = workspace.CurrentCamera.ViewportSize
		local position = Vector2.new((viewport.X - 200) / 2, 10)
		local allparts = { "title", "build", "fps", "ping", "time" }
		local overlay = createoverlay("watermark", position, 200, watermarkheight, allparts)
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
				overlay:setgoal(part.linealpha, isvisible and count > 0 and 1 or 0)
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
				part.line.BackgroundTransparency = 1 - part.linealpha.value * 0.45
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
			local part = {
				name = name,
				frame = frame,
				label = createlabel(frame, "", "textdim"),
				line = create("Frame", {
					Name = "line",
					BackgroundColor3 = "textdim",
					BorderSizePixel = 0,
					Position = UDim2.new(0, -7, 0.5, -5),
					Size = UDim2.fromOffset(1, 12),
					Parent = frame,
				}),
				width = 0,
				extratime = 0,
				x = overlay:addspring(edge),
				alpha = overlay:addspring(0, fadespeed),
				linealpha = overlay:addspring(0, fadespeed),
			}
			parts[#parts + 1] = part
			partsbyname[name] = part

			connect(part.label:GetPropertyChangedSignal("TextBounds"), function()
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
		setaccenttext(partsbyname.build.label, "build ~ ", options.build or "developer")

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
			for _, name in { "title", "build" } do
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

	-- a list of the hotkeys that are active right now, "inactive" is a part that shows the others too
	function library:hotkeylist()
		local viewport = workspace.CurrentCamera.ViewportSize
		local position = Vector2.new(10, math.floor(viewport.Y * 0.4))
		local overlay = createoverlay("hotkeys", position, listwidth, listheader, { "key", "mode", "inactive" })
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
				connect(label:GetPropertyChangedSignal("TextBounds"), function()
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

	local notificationwidth = 260
	local notificationmargin = 16 -- space to the corner of the screen
	local notificationgap = 8
	local notificationtime = 5
	local maxnotifications = 6 -- the oldest one leaves when there are more
	local hiddenx = notificationwidth + shadowsize -- far enough to the right that its shadow is off the screen too
	local notifications = library.notifications

	local notificationclass = {}
	notificationclass.__index = notificationclass

	-- the newest is in the corner and the older ones are stacked on top of it
	local function layoutnotifications()
		local y = notificationmargin
		for index = #notifications, 1, -1 do
			local notification = notifications[index]
			if not notification.isclosing then
				notification.y.goal = y
				y = y + notification.height + notificationgap
			end
		end
	end

	-- fits the height to the text, which also changes when the font finishes loading
	local function resizenotification(notification)
		local height = accentheight + headerheight + 4 -- 4 for the borders
		if notification.label then
			height = height + math.ceil(notification.label.TextBounds.Y) + edge
		end
		if height ~= notification.height then
			notification.height = height
			notification.frame.Size = UDim2.fromOffset(notificationwidth, height)
			layoutnotifications()
		end
	end

	local function placenotification(notification)
		notification.frame.Position =
			UDim2.new(1, math.round(notification.x.value) - notificationmargin, 1, -math.round(notification.y.value))
	end

	-- slides it out, the ones above it move down
	function notificationclass:close()
		if not self.isclosing then
			self.isclosing = true
			self.x.goal = hiddenx + notificationmargin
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
		notification.shinetween:Cancel()
		for shineindex, shine in library.shines do
			if shine.instance == notification.shine then
				table.remove(library.shines, shineindex)
				break
			end
		end

		painted[notification.frame] = nil
		for _, instance in notification.frame:GetDescendants() do
			painted[instance] = nil -- otherwise every notification ever shown stays in memory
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

			local ismovingx = stepspring(notification.x, delta)
			local ismovingy = stepspring(notification.y, delta)
			if ismovingx or ismovingy then
				placenotification(notification)
			elseif notification.isclosing then
				removenotification(index)
			end
		end
	end)

	-- shows a message in the bottom right corner, also while the ui is closed
	-- options are title, text and duration in seconds, click it while the ui is open to close it early
	function library:notify(options)
		if not library.notificationgui then
			library.notificationgui = creategui(windoworder + 1)
		end

		local duration = options.duration or notificationtime
		local frame, surface, bar = createpanelframe(
			library.notificationgui,
			Vector2.zero,
			Vector2.new(notificationwidth, 0)
		)
		frame.Name = "notification"
		frame.AnchorPoint = Vector2.one

		local title = createlabel(surface, options.title or "spectral", "text")
		title.FontFace = library.boldfont
		title.Position = UDim2.fromOffset(edge, accentheight)
		title.Size = UDim2.new(1, -edge * 2, 0, headerheight)
		title.TextTruncate = Enum.TextTruncate.AtEnd

		local notification = setmetatable({
			frame = frame,
			height = 0,
			closesat = os.clock() + duration,
			x = createspring(hiddenx),
			y = createspring(notificationmargin),
		}, notificationclass)

		if options.text then
			local label = createlabel(surface, options.text, "textdim")
			label.Position = UDim2.fromOffset(edge, accentheight + headerheight)
			label.Size = UDim2.new(1, -edge * 2, 0, 400) -- tall enough to measure all of the text
			label.TextWrapped = true
			label.TextYAlignment = Enum.TextYAlignment.Top
			notification.label = label
			label:GetPropertyChangedSignal("TextBounds"):Connect(function()
				resizenotification(notification)
			end)
		end

		-- the bar on top shrinks back to the left as time runs out, the shine stays on what's left of it
		notification.shine, notification.shinetween =
			createshine(bar, sectionshinewidth, sectionshineglow, "notifications")
		if duration < math.huge then
			animate(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(0, accentheight) })
		end

		frame.InputBegan:Connect(function(input)
			if library.open and ispressed(input) then
				notification:close()
			end
		end)

		notification.x.goal = 0
		notifications[#notifications + 1] = notification
		resizenotification(notification)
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

function library:window(options)
	options = options or {}

	local size = options.size or Vector2.new(560, 480)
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
	title.Size = UDim2.fromOffset(0, headerheight)
	createtextshine(title, firsthalf .. secondhalf)

	local build = createlabel(surface, "", "textdim")
	build.Name = "build"
	build.Position = UDim2.fromOffset(edge, accentheight)
	build.RichText = true
	build.Size = UDim2.new(1, -edge * 2, 0, headerheight)
	build.TextXAlignment = Enum.TextXAlignment.Right

	setaccenttext(title, firsthalf, secondhalf)
	setaccenttext(build, "build ~ ", options.build or "developer")

	local panel = createlayer(surface, "border", edge, accentheight + headerheight, edge, edge)
	local background = createlayer(createlayer(panel, "outline", 1), "surface", 1)

	local contentborder = createlayer(background, "border", sidebarwidth + 1, 0, 0, 0)
	local contentarea = createlayer(contentborder, "surface", 1, 0, 0, 0)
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

	-- pages and popups that aren't shown wait in here. everything inside the window is placed again
	-- each time it moves, even hidden things, so keeping them out of it makes dragging smooth
	local storage = create("Frame", {
		Name = "storage",
		Size = UDim2.fromOffset(pageholder.AbsoluteSize.X, pageholder.AbsoluteSize.Y),
		Visible = false,
		Parent = creategui(windoworder),
	})

	local window = setmetatable({
		gui = gui,
		frame = frame,
		storage = storage,
		title = title,
		tabs = {},
		pressables = {},
		content = content,
		pagearea = pagearea,
		pageholder = pageholder,
		cover = cover,
		coverpattern = coverpattern,
		unlockbutton = unlockbutton,
	}, windowclass)
	library.windows[#library.windows + 1] = window

	local tabarea = createtabarea(window, background)
	tabarea.Position = UDim2.fromOffset(contentpadding, contentpadding)
	tabarea.Size = UDim2.new(0, sidebarwidth - contentpadding * 2, 1, -contentpadding * 2)

	makedraggable(window)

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
		closepopup(window)
	end
	updatevisibility()
end

-- turns the moving shine on or off everywhere
function library:setshine(isenabled)
	library.shineenabled = isenabled

	for _, shine in library.shines do
		updateshine(shine)
	end
end

-- chooses what has a shine, parts is a list with any of "accent bar", "title", "groupboxes", "overlays" and "notifications"
function library:setshineparts(parts)
	library.shineparts = table.clone(parts)

	for _, shine in library.shines do
		updateshine(shine)
	end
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

	for instance, entries in painted do
		for property, entry in entries do
			if theme[entry.color] ~= old[entry.color] then
				paint(instance, property, entry.color)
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
	local function getpath(folder, name)
		name = string.lower(string.match(name or "", "^%s*(.-)%s*$"))
		if name == "" then
			return nil, "type a name first"
		end
		if #name > 40 or string.find(name, "[^%w _%-]") then
			return nil, "use only letters, numbers, spaces, - and _"
		end
		return folder .. "/" .. name .. ".json", name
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

	local function deletefile(folder, name)
		local path, reason = getpath(folder, name)
		if not path then
			return false, reason
		end
		if not isfile(path) then
			return false, reason .. " doesn't exist"
		end

		local isdeleted = pcall(delfile, path)
		return isdeleted, isdeleted and "deleted " .. reason or "could not delete " .. reason
	end

	local function getnames(folder)
		local names = {}
		for _, path in listfiles(folder) do
			names[#names + 1] = string.match(path, "([^/\\]+)%.json$")
		end
		table.sort(names)
		return names
	end

	local function getpreset(name)
		local _, presetname = getpath(themefolder, name)
		return library.presets[presetname]
	end

	local noconfigs = "this game has no config folder"

	-- saves every option's value to the folder of the game you're in
	function library:saveconfig(name)
		if not configfolder then
			return false, noconfigs
		end

		local values = {}
		for flag, option in library.options do
			values[flag] = option:getsaved()
		end
		return savefile(configfolder, name, values)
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

		library.isloading = true -- callbacks can check it
		for flag, option in library.options do
			if values[flag] ~= nil then
				local isset, reason = pcall(option.setsaved, option, values[flag])
				if not isset then
					warn("could not load " .. flag .. ": " .. tostring(reason))
				end
			end
		end
		library.isloading = false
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

		local values = {}
		for key, color in getthemecolors() do
			values[key] = color:ToHex()
		end
		return savefile(themefolder, name, values)
	end

	function library:loadtheme(name)
		local values, message = getpreset(name), "loaded preset"
		if not values then
			values, message = loadfile(themefolder, name)
		end
		if not values then
			return false, message
		end

		local colors = {}
		for _, color in library.themecolors do
			local isread, value = pcall(Color3.fromHex, values[color.key])
			colors[color.key] = isread and value or nil
		end
		library:settheme(colors)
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
			{ name = "load", callback = run(actions.load) }
		)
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
	end

	-- fills a tab or subtab with everything for saving and loading configs
	function tabclass:configmenu()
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
	end

	-- fills a tab or subtab with a picker for every theme color, and saving and loading themes
	function tabclass:thememenu()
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
end

-- the esp preview, in a function of its own because luau only allows 200 locals in one
(function()
	local panelwidth = 250
	local panelgap = 8 -- space between the window and the panel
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
			ZIndex = 2,
			Parent = self.panel.window.storage,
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

	local panelclass = {}

	-- next to the window, on the left when there's no room on the right
	function panelclass:getdock()
		local frame = self.window.frame
		local corner = frame.AbsolutePosition - self.window.gui.AbsolutePosition
		local x = corner.X + frame.AbsoluteSize.X + panelgap
		if x + panelwidth > self.gui.AbsoluteSize.X then
			x = corner.X - panelgap - panelwidth
		end
		return Vector2.new(x, corner.Y)
	end

	function panelclass:place(position)
		local limit = self.gui.AbsoluteSize - self.frame.AbsoluteSize
		self.frame.Position = UDim2.fromOffset(
			math.round(math.clamp(position.X, 0, math.max(limit.X, 0))),
			math.round(math.clamp(position.Y, 0, math.max(limit.Y, 0)))
		)
	end

	-- called while it's dragged, it moves along with the window until it's pulled away from it
	function panelclass:setposition(x, y)
		local position = Vector2.new(x, y)
		self.isdocked = (position - self:getdock()).Magnitude <= snapdistance
		self:place(self.isdocked and self:getdock() or position)
	end

	function panelclass:getsaved()
		local position = self.frame.Position
		return { docked = self.isdocked, x = position.X.Offset, y = position.Y.Offset }
	end

	function panelclass:setsaved(saved)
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

		self.gui.Enabled = shown ~= nil
		if not shown then
			return
		end

		if self.isdocked then
			self:place(self:getdock())
		end
		if not self.isloading then
			task.spawn(self.load, self)
		end
		if self.model and not shown.body then
			shown:build(self.model:Clone())
		end
		if self.shown ~= shown or shown.field and shown.field.Parent ~= self.well then
			if self.shown and self.shown.field then
				self.shown.field.Parent = self.window.storage
			end
			self.shown = shown
			self.subtitle.Text = shown.title
			if shown.field then
				shown.field.Parent = self.well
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
		connect(runservice.RenderStepped, function(delta)
			panel:step(delta)
		end)

		window.previewpanel = panel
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
			angle = math.rad(200), -- turned a little to the side
			waited = 0,
			shapes = {},
		}, previewclass)
		panel.previews[#panel.previews + 1] = preview
		return preview
	end
end)()

-- calls a function when the library is unloaded
function library:onunload(callback)
	self.unloadcallbacks[#self.unloadcallbacks + 1] = callback
end

function library:unload()
	for _, callback in library.unloadcallbacks do
		task.spawn(callback)
	end
	table.clear(library.unloadcallbacks)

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
	table.clear(library.shines)
	table.clear(library.options)
	table.clear(hotkeys)
	table.clear(painted)
	table.clear(themehooks)
	table.clear(hotkeyhooks)

	if env.library == library then
		env.library = nil
	end
end

env.library = library
return library
