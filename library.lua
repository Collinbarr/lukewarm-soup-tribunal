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
local httpservice = cloneref(game:GetService("HttpService"))
local runservice = cloneref(game:GetService("RunService"))
local tweenservice = cloneref(game:GetService("TweenService"))
local userinputservice = cloneref(game:GetService("UserInputService"))

local library = {
	connections = {},
	guis = {},
	windows = {},
	shines = {},
	open = true,
	shineenabled = true,
	togglekey = Enum.KeyCode.RightControl,
	theme = {
		outline = Color3.fromRGB(9, 9, 10),
		border = Color3.fromRGB(53, 54, 57),
		surface = Color3.fromRGB(33, 34, 36),
		sidebar = Color3.fromRGB(26, 26, 28),
		well = Color3.fromRGB(17, 17, 19), -- the sunken areas behind tabs and groupboxes
		section = Color3.fromRGB(26, 26, 28),
		accent = Color3.fromRGB(142, 148, 235), -- periwinkle
		glow = Color3.fromRGB(178, 184, 255),
		shine = Color3.fromRGB(255, 255, 255),
		text = Color3.fromRGB(220, 221, 224),
		textdim = Color3.fromRGB(140, 142, 147),
		tablight = Color3.fromRGB(42, 43, 46),
		tabdark = Color3.fromRGB(26, 27, 29),
	},
}

local assetfolder = "SpectralScripts/assets"
local fonturl =
	"https://raw.githubusercontent.com/AllskyTeam/allsky/c8b8ab092956905802d29df683b117d0340a10ec/config_repo/overlay/system_fonts/"

local repourl = "https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/assets/"
local cogid = "rbxassetid://94267267860011" -- used when the file can't be downloaded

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
local barheight = 16
local stepgap = 3 -- space between a slider's bar and its - and + buttons
local holddelay = 0.4 -- how long to hold - or + before it repeats
local repeatdelay = 0.05
local sliderheight = rowheight + barheight + 4 -- the name, the bar and a gap under it
local valuetextsize = 12
local cogsize = 12 -- the same size as the image, scaling it would blur it
local popupwidth = 150
local popuppadding = 5
local popupgap = 4
local sectionpadding = 8
local sectiontop = 10 -- space above the first row, leaves room for the section title
local shinewidth = 180
local shineglow = 12 -- how far the glow reaches above and below the accent bar
local sectionshinewidth = 100
local sectionshineglow = 6
local shinetween = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1)
local opentween = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local pagetween = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local slidetween = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local snaptween = TweenInfo.new(0) -- replaces a running tween and finishes right away
local slidedistance = 8 -- how far pages and windows move while they fade in
local filltween = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local slidertween = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local hovertween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

for _, folder in { "SpectralScripts", assetfolder } do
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

local iscogloaded, cogimage = pcall(function()
	return getcustomasset(getasset(repourl, "cogsmooth.png", "\137PNG"))
end)
if not iscogloaded then
	cogimage = cogid
end

local windoworder = -10 -- roblox's own guis start at -2, so windows stay underneath them

local function create(class, properties)
	local instance = Instance.new(class)

	for property, value in properties do
		if property ~= "Parent" then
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
		BackgroundColor3 = library.theme[color],
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(left, top),
		Size = UDim2.new(1, -left - right, 1, -top - bottom),
		Parent = parent,
	})
end

local function iswindowopen()
	for _, window in library.windows do
		if library.open and window.frame.Visible then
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

local function isinpopup(window, position)
	return window.popup ~= nil and isinside(window.popup.clip, position)
end

local function iscontrolpressed(window, position)
	if isinpopup(window, position) then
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
		framestart = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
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

local function setcolors(instance, first, second, rotation)
	instance.BackgroundColor3 = Color3.new(1, 1, 1) -- the gradient supplies the color
	return create("UIGradient", {
		Color = ColorSequence.new(first, second),
		Rotation = rotation or 0,
		Parent = instance,
	})
end

-- a sunken area, made of a light edge around a dark one with a shadow under the top
local function createwell(parent, name)
	local area = create("Frame", {
		Name = name,
		BackgroundColor3 = library.theme.border,
		BorderSizePixel = 0,
		Parent = parent,
	})
	local well = createlayer(createlayer(area, "outline", 1), "well", 1)
	local shadow = create("Frame", {
		Name = "shadow",
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 10),
		Parent = well,
	})
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new(0.2, 1),
		Parent = shadow,
	})
	return area, well
end

-- a sunken area for tabs, with the box that slides to the selected one
local function createtabarea(owner, parent)
	local theme = library.theme
	local area, well = createwell(parent, "tabarea")

	owner.tabholder = createlayer(well, "well", wellpadding)
	owner.tabholder.Name = "tabs"
	owner.tabholder.BackgroundTransparency = 1

	owner.indicator = createlayer(owner.tabholder, "outline", 0)
	setcolors(createlayer(createlayer(owner.indicator, "border", 1), "tabdark", 1), theme.tablight, theme.tabdark, 270)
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
		TextColor3 = library.theme[color],
		TextSize = textsize,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
	create("UIStroke", {
		Color = library.theme.outline,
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
	animate(label, hovertween, { TextColor3 = library.theme[color] })
end

-- makes a frame clickable, plain frames are used because buttons switch the cursor to a hand
local function makepressable(window, frame, onhover, onpress)
	window.pressables[#window.pressables + 1] = frame

	connect(frame.InputBegan, function(input)
		-- an open popup covers whatever is behind it
		if isinpopup(window, input.Position) and not frame:IsDescendantOf(window.popup.clip) then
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

-- remembers a shine so library:setshine can show or hide it
local function addshine(instance)
	instance.Visible = library.shineenabled
	library.shines[#library.shines + 1] = instance
end

-- a white glint that slowly crosses an accent bar and lights up the area around it
-- the glow is made of 1px rows that get shorter and fainter further from the bar
local function createshine(bar, width, reach)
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
			BackgroundColor3 = library.theme[color],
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

	animate(glint, shinetween, { Position = UDim2.fromScale(1, 0) })
	addshine(clip)
end

-- the same shine for text, a glowing white copy on top that only shows where the light is
local function createtextshine(label, text)
	local copy = createlabel(label, text, "shine")
	copy.Name = "shine"
	copy.FontFace = label.FontFace

	local stroke = copy:FindFirstChildOfClass("UIStroke")
	stroke.Color = library.theme.glow
	stroke.Transparency = 0.45

	for _, target in { copy, stroke } do
		local gradient = create("UIGradient", {
			Offset = Vector2.new(-1, 0),
			Transparency = shinefalloff,
			Parent = target,
		})
		animate(gradient, shinetween, { Offset = Vector2.new(1, 0) })
	end

	addshine(copy)
end

local function updatecog(popup)
	local isopen = popup.window.popup == popup
	popup.icon.ImageColor3 = library.theme[isopen and "accent" or popup.hovered and "text" or "textdim"]
end

local function closepopup(window)
	local popup = window.popup
	if not popup then
		return
	end

	window.popup = nil
	updatecog(popup)

	local tween = animate(popup.clip, slidetween, { Size = UDim2.fromOffset(popupwidth, 0) })
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			popup.clip.Visible = false
		end
	end)
end

-- unrolls the popup from the top right of its cog, or the top left when it would leave the screen
local function layoutpopup(popup)
	local screen = popup.window.frame:FindFirstAncestorOfClass("ScreenGui").AbsoluteSize
	local corner = popup.button.AbsolutePosition
	local height = popup.section.frame.Size.Y.Offset

	local x = corner.X + rowheight + popupgap
	if x + popupwidth > screen.X then
		x = corner.X - popupgap - popupwidth
	end

	-- the first option lines up with the toggle
	local offset = Vector2.new(x, corner.Y - popuppadding) - popup.window.frame.AbsolutePosition
	popup.clip.Position = UDim2.fromOffset(offset.X, offset.Y)
	animate(popup.clip, slidetween, { Size = UDim2.fromOffset(popupwidth, height) })
end

local function openpopup(popup)
	closepopup(popup.window)
	popup.window.popup = popup
	popup.clip.Visible = true
	updatecog(popup)
	layoutpopup(popup)
end

local toggleclass = {}
toggleclass.__index = toggleclass

local function updatetoggle(toggle)
	local islit = toggle.value or toggle.hovered
	animate(toggle.boxborder, hovertween, {
		BackgroundColor3 = library.theme[islit and "accent" or "border"],
	})
	fadetext(toggle.label, islit and "text" or "textdim")
end

-- the box fills up from the bottom and drains back down
local function filltoggle(toggle)
	local height = toggle.value and boxsize - 2 or 0
	animate(toggle.fill, filltween, { Size = UDim2.fromOffset(boxsize - 2, height) })
end

function toggleclass:set(value)
	local ischanged = value ~= self.value
	self.value = value

	if ischanged then
		updatetoggle(self)
		filltoggle(self)
	end

	if self.callback then
		task.spawn(self.callback, value)
	end
end

local sliderclass = {}
sliderclass.__index = sliderclass

local draggedslider, sliderinput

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
	local islit = slider.hovered or draggedslider == slider
	animate(slider.barborder, hovertween, {
		BackgroundColor3 = library.theme[islit and "accent" or "border"],
	})
	fadetext(slider.label, islit and "text" or "textdim")
end

local function stopslider()
	local slider = draggedslider
	if slider then
		draggedslider, sliderinput = nil, nil
		updatesliderhover(slider)
	end
end

-- follows the pointer once per frame, also when it leaves the bar
connect(runservice.RenderStepped, function()
	if not draggedslider then
		return
	end

	if not library.open then
		stopslider()
		return
	end

	local x = userinputservice:GetMouseLocation().X
	if sliderinput.UserInputType == Enum.UserInputType.Touch then
		x = sliderinput.Position.X
	end

	local slider, track = draggedslider, draggedslider.track
	local fullness = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
	slider:set(slider.min + (slider.max - slider.min) * fullness)
end)

connect(userinputservice.InputEnded, function(input)
	if draggedslider and (input == sliderinput or input.UserInputType == sliderinput.UserInputType) then
		stopslider()
	end
end)

connect(userinputservice.WindowFocusReleased, stopslider)

local heldstep

local function stopstep()
	heldstep = nil
end

connect(userinputservice.InputEnded, function(input)
	if ispressed(input) then
		stopstep()
	end
end)

connect(userinputservice.WindowFocusReleased, stopstep)

-- changes a slider by one step, and keeps going while the button is held
local function stepslider(slider, button, direction)
	local hold = {}
	heldstep = hold
	slider:set(slider.value + slider.step * direction)

	task.wait(holddelay)
	while heldstep == hold and library.open and button:IsDescendantOf(game) do
		slider:set(slider.value + slider.step * direction)
		task.wait(repeatdelay)
	end
end

-- adds the - or + button at one end of a slider's bar, direction is -1 or 1
local function createstepbutton(window, slider, row, direction)
	local side = direction == 1 and 1 or 0
	local button = create("Frame", {
		Name = direction == 1 and "plus" or "minus",
		Active = true,
		AnchorPoint = Vector2.new(side, 0),
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Position = UDim2.new(side, 0, 0, rowheight),
		Size = UDim2.fromOffset(barheight, barheight),
		Parent = row,
	})
	local border = createlayer(button, "border", 1)
	createlayer(border, "surface", 1)

	-- drawn with frames, so the lines are always sharp and centered
	local lines = {}
	local function addline(width, height)
		lines[#lines + 1] = create("Frame", {
			Name = "line",
			BackgroundColor3 = library.theme.textdim,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset((barheight - width) / 2, (barheight - height) / 2),
			Size = UDim2.fromOffset(width, height),
			ZIndex = 2,
			Parent = button,
		})
	end

	addline(8, 2)
	if direction == 1 then
		addline(2, 8)
	end

	makepressable(window, button, function(ishovered)
		animate(border, hovertween, {
			BackgroundColor3 = library.theme[ishovered and "accent" or "border"],
		})
		for _, line in lines do
			animate(line, hovertween, {
				BackgroundColor3 = library.theme[ishovered and "text" or "textdim"],
			})
		end
	end, function()
		stepslider(slider, button, direction)
	end)
end

local sectionclass = {}
sectionclass.__index = sectionclass

-- adds an empty row to the bottom of a section and makes the section taller
local function createrow(section, name, height)
	local row = create("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(sectionpadding, section.top + section.height),
		Size = UDim2.new(1, -sectionpadding * 2, 0, height),
		Parent = section.body,
	})
	section.height = section.height + height
	section.frame.Size = UDim2.new(1, 0, 0, section.top + section.height + section.bottom)

	local popup = section.window.popup
	if popup and popup.section == section then
		layoutpopup(popup)
	end

	return row
end

-- adds an on/off box, options are name, default and callback
function sectionclass:toggle(options)
	local row = createrow(self, options.name, rowheight)
	row.Active = true

	local box = create("Frame", {
		Name = "box",
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, (rowheight - boxsize) / 2),
		Size = UDim2.fromOffset(boxsize, boxsize),
		Parent = row,
	})
	local boxborder = createlayer(box, "border", 1)
	createlayer(boxborder, "surface", 1)
	local fill = create("Frame", {
		Name = "fill",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = library.theme.accent,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, boxsize - 1),
		Size = UDim2.fromOffset(boxsize - 2, 0),
		Parent = box,
	})

	local label = createlabel(row, options.name, "textdim")
	label.Position = UDim2.fromOffset(boxsize + 6, -1)
	label.Size = UDim2.new(1, -boxsize - 6, 1, 0)

	local toggle = setmetatable({
		value = options.default == true,
		hovered = false,
		callback = options.callback,
		section = self,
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
	return toggle
end

-- adds a thick bar with its value in the middle and - and + buttons at the ends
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
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(barheight + stepgap, rowheight),
		Size = UDim2.new(1, -(barheight + stepgap) * 2, 0, barheight),
		Parent = row,
	})
	local barborder = createlayer(bar, "border", 1)
	local track = createlayer(barborder, "surface", 1)
	local fill = create("Frame", {
		Name = "fill",
		BackgroundColor3 = library.theme.accent,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	})
	create("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.75, 0.75, 0.75)),
		Rotation = 90,
		Parent = fill,
	})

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
		draggedslider, sliderinput = slider, input
		updatesliderhover(slider)
	end)

	createstepbutton(self.window, slider, row, -1)
	createstepbutton(self.window, slider, row, 1)

	slider:set(options.default or min)
	slider.callback = options.callback -- added last so the default doesn't call it
	return slider
end

-- a titled box that holds options
local function createsection(window, parent, name)
	local frame = create("Frame", {
		Name = name,
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, sectiontop + sectionpadding),
		Parent = parent,
	})
	local body = createlayer(createlayer(frame, "border", 1), "section", 1)

	local bar = create("Frame", {
		Name = "accent",
		BackgroundColor3 = library.theme.accent,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, accentheight),
		ZIndex = 2,
		Parent = frame,
	})

	createshine(bar, sectionshinewidth, sectionshineglow)

	-- only as tall as the line, so it cuts a gap in it while the text overflows above and below
	local title = createlabel(frame, name, "text")
	title.AutomaticSize = Enum.AutomaticSize.X
	title.FontFace = library.boldfont
	title.BackgroundColor3 = library.theme.section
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
		top = sectiontop,
		bottom = sectionpadding,
		height = 0,
	}, sectionclass)
end

-- adds a cog to the right of the toggle, it opens a popup that takes options like a section does
function toggleclass:settings()
	if self.popup then
		return self.popup.section
	end

	local window, row = self.section.window, self.row
	if self.section.ispopup then
		error("a toggle in a settings popup can't have its own settings", 2)
	end

	-- the row ends before the cog, so pressing the cog doesn't press the toggle
	row.Size = row.Size - UDim2.fromOffset(rowheight, 0)
	local button = create("Frame", {
		Name = "settings",
		Active = true,
		BackgroundTransparency = 1,
		Position = row.Position + UDim2.new(1, 2 - sectionpadding * 2 - rowheight, 0, 0),
		Size = UDim2.fromOffset(rowheight, rowheight),
		Parent = self.section.body,
	})
	local icon = create("ImageLabel", {
		Name = "cog",
		BackgroundTransparency = 1,
		Image = cogimage,
		ImageColor3 = library.theme.textdim,
		Position = UDim2.fromOffset((rowheight - cogsize) / 2, (rowheight - cogsize) / 2),
		Size = UDim2.fromOffset(cogsize, cogsize),
		Parent = button,
	})
	local clip = create("Frame", {
		Name = "popup",
		Active = true,
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(popupwidth, 0),
		Visible = false,
		ZIndex = 20,
		Parent = window.frame,
	})

	createlayer(createlayer(clip, "border", 1), "section", 1)

	-- holds options like a section, without the box and title
	local options = create("Frame", {
		Name = "options",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, popuppadding * 2),
		Parent = clip,
	})
	local section = setmetatable({
		window = window,
		frame = options,
		body = options,
		top = popuppadding,
		bottom = popuppadding,
		height = 0,
		ispopup = true,
	}, sectionclass)

	local popup = {
		window = window,
		section = section,
		button = button,
		icon = icon,
		clip = clip,
		hovered = false,
	}
	self.popup = popup

	makepressable(window, button, function(ishovered)
		popup.hovered = ishovered
		updatecog(popup)
	end, function()
		if window.popup == popup then
			closepopup(window)
		else
			openpopup(popup)
		end
	end)

	return section
end

local tabclass = {}
tabclass.__index = tabclass

local function updatetab(tab)
	local isselected = tab.owner.selected == tab

	tab.page.Visible = isselected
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
			Parent = pageparent,
		}),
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

	return createsection(self.window, self.columns[side], name)
end

local windowclass = {}
windowclass.__index = windowclass

-- fades and slides the window in or out
-- it only sits in the canvas group while fading, because text in one can look softer
function windowclass:animateopen(isopen)
	local gui, frame, group = self.gui, self.frame, self.group

	gui.Enabled = true
	frame.Parent = group

	local tween = tweenservice:Create(group, opentween, {
		GroupTransparency = isopen and 0 or 1,
		Position = UDim2.fromOffset(0, isopen and 0 or slidedistance),
	})
	tween.Completed:Once(function(state)
		if state ~= Enum.PlaybackState.Completed then
			return -- another open or close took over
		end

		if isopen then
			frame.Parent = gui
		else
			gui.Enabled = false
		end
	end)
	tween:Play()
end

-- adds a tab to the sidebar, side is "top" or "bottom"
function windowclass:tab(name, side)
	side = side or "top"
	if side ~= "top" and side ~= "bottom" then
		error('tab side must be "top" or "bottom"', 2)
	end

	return createtab(self, name, self, self.pageholder, side == "bottom")
end

function library:window(options)
	options = options or {}

	local theme = library.theme
	local size = options.size or Vector2.new(560, 480)
	local viewport = workspace.CurrentCamera.ViewportSize

	local gui = creategui(windoworder)
	gui.Enabled = false

	local group = create("CanvasGroup", {
		Name = "fade",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Position = UDim2.fromOffset(0, slidedistance),
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})

	local frame = create("Frame", {
		Name = "window",
		Active = true, -- keeps clicks from reaching the game
		BackgroundColor3 = theme.outline,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(
			math.max(math.floor((viewport.X - size.X) / 2), 0),
			math.max(math.floor((viewport.Y - size.Y) / 2), 0)
		),
		Size = UDim2.fromOffset(size.X, size.Y),
		Parent = group,
	})

	local unlockbutton = create("TextButton", {
		Name = "unlockmouse",
		BackgroundTransparency = 1,
		Modal = library.open,
		Size = UDim2.fromOffset(0, 0),
		Text = "",
		Parent = frame,
	})

	local surface = createlayer(createlayer(frame, "border", 1), "surface", 1)

	local bar = create("Frame", {
		Name = "accent",
		BackgroundColor3 = theme.accent,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, accentheight),
		Parent = surface,
	})
	createshine(bar, shinewidth, shineglow)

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
	title.Text = string.format('%s<font color="#%s">%s</font>', firsthalf, theme.accent:ToHex(), secondhalf)
	createtextshine(title, firsthalf .. secondhalf)

	local panel = createlayer(surface, "border", edge, accentheight + headerheight, edge, edge)
	local background = createlayer(createlayer(panel, "outline", 1), "sidebar", 1)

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

	local pageholder = createlayer(pagewell, "well", contentpadding)
	pageholder.Name = "pages"
	pageholder.BackgroundTransparency = 1

	-- fades out over a page when it's opened, see revealpage
	local cover = createlayer(pagewell, "well", 0)
	cover.BackgroundTransparency = 1
	cover.ZIndex = 10

	local window = setmetatable({
		gui = gui,
		group = group,
		frame = frame,
		title = title,
		tabs = {},
		pressables = {},
		content = content,
		pagearea = pagearea,
		pageholder = pageholder,
		cover = cover,
		unlockbutton = unlockbutton,
	}, windowclass)
	library.windows[#library.windows + 1] = window

	local tabarea = createtabarea(window, background)
	tabarea.Position = UDim2.fromOffset(contentpadding, contentpadding)
	tabarea.Size = UDim2.new(0, sidebarwidth - contentpadding * 2, 1, -contentpadding * 2)

	makedraggable(window)

	-- pressing anywhere else closes the open popup, its cog handles its own presses
	connect(userinputservice.InputBegan, function(input)
		local popup = window.popup
		if popup and ispressed(input) and not isinpopup(window, input.Position) then
			if not isinside(popup.button, input.Position) then
				closepopup(window)
			end
		end
	end)

	if library.open then
		window:animateopen(true)
	end

	if not library.restoremouse then
		setupmouse()

		connect(userinputservice.InputBegan, function(input)
			if input.KeyCode == library.togglekey and not userinputservice:GetFocusedTextBox() then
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

	for _, window in library.windows do
		closepopup(window)
		window:animateopen(open)
	end
end

-- turns the moving shine on or off everywhere
function library:setshine(isenabled)
	library.shineenabled = isenabled

	for _, shine in library.shines do
		shine.Visible = isenabled
	end
end

function library:unload()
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

	for _, gui in library.guis do
		gui:Destroy()
	end

	table.clear(library.connections)
	table.clear(library.guis)
	table.clear(library.windows)
	table.clear(library.shines)

	if env.library == library then
		env.library = nil
	end
end

env.library = library
return library
