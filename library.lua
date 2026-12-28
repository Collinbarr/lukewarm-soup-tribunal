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
	open = true,
	togglekey = Enum.KeyCode.RightControl,
	theme = {
		outline = Color3.fromRGB(13, 13, 17),
		border = Color3.fromRGB(37, 36, 41),
		surface = Color3.fromRGB(30, 30, 34),
		background = Color3.fromRGB(15, 14, 19),
		accent = Color3.fromRGB(142, 148, 235), -- periwinkle
		text = Color3.fromRGB(224, 224, 224),
		textdim = Color3.fromRGB(135, 135, 138),
		tablight = Color3.fromRGB(29, 28, 33),
		tabdark = Color3.fromRGB(19, 18, 21),
	},
}

local boldfont = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold)
local titlesize = 14
local titleheight = 21 -- space between the window border and the inner panel
local edge = 6 -- space between the window border and the inner panel on the other sides
local accentheight = 2
local contentpadding = 12
local tabbarheight = 44
local tabtextsize = 16
local hovertween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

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
		if window.gui.Enabled and window.frame.Visible then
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

		-- pressing a tab should switch tabs, not drag the window
		if window.tabbar.Visible and isinside(window.tabbar, input.Position) then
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

		if not gui.Enabled then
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

local windowclass = {}
windowclass.__index = windowclass

-- splits the bar evenly in whole pixels, with a 1px line showing between tabs
local function layouttabs(window)
	local count = #window.tabs
	local width = window.tabholder.AbsoluteSize.X - (count - 1)

	for index, tab in window.tabs do
		local left = math.floor(width * (index - 1) / count)
		local right = math.floor(width * index / count)

		tab.button.Position = UDim2.fromOffset(left + index - 1, 0)
		tab.button.Size = UDim2.new(0, right - left, 1, 0)
	end
end

local function updatetab(tab)
	local isselected = tab.window.selected == tab
	local color = (isselected or tab.hovered) and library.theme.text or library.theme.textdim

	tab.page.Visible = isselected
	tab.gradient.Rotation = isselected and 270 or 90
	tweenservice:Create(tab.label, hovertween, { TextColor3 = color }):Play()
end

-- adds a tab to the bar, put its elements inside the returned tab.page
function windowclass:tab(name)
	-- plain frames instead of buttons, because buttons switch the cursor to a hand
	local button = create("Frame", {
		Name = name,
		Active = true,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = self.tabholder,
	})

	local tab = {
		window = self,
		name = name,
		button = button,
		hovered = false,
		gradient = create("UIGradient", {
			Color = ColorSequence.new(library.theme.tablight, library.theme.tabdark),
			Rotation = 90,
			Parent = button,
		}),
		label = create("TextLabel", {
			Name = "label",
			BackgroundTransparency = 1,
			FontFace = boldfont,
			Size = UDim2.fromScale(1, 1),
			Text = name,
			TextColor3 = library.theme.textdim,
			TextSize = tabtextsize,
			TextStrokeColor3 = library.theme.outline,
			TextStrokeTransparency = 0.5,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = button,
		}),
		page = create("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Parent = self.content,
		}),
	}
	self.tabs[#self.tabs + 1] = tab

	function tab:select()
		local previous = self.window.selected
		self.window.selected = self

		if previous and previous ~= self then
			updatetab(previous)
		end
		updatetab(self)
	end

	connect(button.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			tab.hovered = true
			updatetab(tab)
		elseif ispressed(input) then
			tab:select()
		end
	end)

	connect(button.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			tab.hovered = false
			updatetab(tab)
		end
	end)

	if #self.tabs == 1 then
		-- make room for the bar above the content
		local top = contentpadding * 2 + accentheight + tabbarheight
		self.tabbar.Visible = true
		self.contentoutline.Position = UDim2.fromOffset(contentpadding, top)
		self.contentoutline.Size = UDim2.new(1, -contentpadding * 2, 1, -top - contentpadding)
		tab:select()
	end

	layouttabs(self)
	return tab
end

function library:window(options)
	options = options or {}

	local size = options.size or Vector2.new(500, 600)
	local viewport = workspace.CurrentCamera.ViewportSize

	local gui = creategui(windoworder)

	local frame = create("Frame", {
		Name = "window",
		Active = true, -- keeps clicks from reaching the game
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(
			math.max(math.floor((viewport.X - size.X) / 2), 0),
			math.max(math.floor((viewport.Y - size.Y) / 2), 0)
		),
		Size = UDim2.fromOffset(size.X, size.Y),
		Parent = gui,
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

	local title = create("TextLabel", {
		Name = "title",
		BackgroundTransparency = 1,
		FontFace = boldfont,
		Position = UDim2.fromOffset(edge + 2, 0),
		Size = UDim2.new(1, -(edge + 2) * 2, 0, titleheight),
		Text = options.title or "window",
		TextColor3 = library.theme.text,
		TextSize = titlesize,
		TextStrokeColor3 = library.theme.outline,
		TextStrokeTransparency = 0.5,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = surface,
	})

	local panelborder = createlayer(surface, "border", edge, titleheight, edge, edge)
	local background = createlayer(createlayer(panelborder, "outline", 1), "background", 1)

	create("Frame", {
		Name = "accent",
		BackgroundColor3 = library.theme.accent,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, accentheight),
		Parent = background,
	})

	local contentoutline = createlayer(
		background,
		"outline",
		contentpadding,
		contentpadding + accentheight,
		contentpadding,
		contentpadding
	)
	local content = createlayer(createlayer(contentoutline, "border", 1), "surface", 1)
	content.Name = "content"

	local tabbar = create("Frame", {
		Name = "tabbar",
		BackgroundColor3 = library.theme.outline,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(contentpadding, contentpadding + accentheight),
		Size = UDim2.new(1, -contentpadding * 2, 0, tabbarheight),
		Visible = false,
		Parent = background,
	})
	local tabborder = createlayer(tabbar, "border", 1)
	local tabholder = create("Frame", {
		Name = "tabs",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		Parent = tabborder,
	})

	local window = setmetatable({
		gui = gui,
		tabs = {},
		tabbar = tabbar,
		tabholder = tabholder,
		contentoutline = contentoutline,
		frame = frame,
		title = title,
		content = content,
		unlockbutton = unlockbutton,
	}, windowclass)
	library.windows[#library.windows + 1] = window

	makedraggable(window)

	gui.Enabled = library.open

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

	library.open = open

	for _, window in library.windows do
		window.gui.Enabled = open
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

	if env.library == library then
		env.library = nil
	end
end

env.library = library
return library
