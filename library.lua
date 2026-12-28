-- lukewarm soup tribunal
-- running this file sets getgenv().library

local env = getgenv()

if env.library and env.library.unload then
	env.library:unload()
end

local cloneref = cloneref or function(instance)
	return instance
end

local contentprovider = cloneref(game:GetService("ContentProvider"))
local coregui = cloneref(game:GetService("CoreGui"))
local httpservice = cloneref(game:GetService("HttpService"))
local runservice = cloneref(game:GetService("RunService"))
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
		accent = Color3.fromRGB(103, 77, 149),
		text = Color3.fromRGB(224, 224, 224),
	},
}

local titlefont = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold)
local titlesize = 14
local titleheight = 21 -- space between the window border and the inner panel
local edge = 6 -- space between the window border and the inner panel on the other sides
local accentheight = 2
local contentpadding = 12

local windoworder = -10 -- roblox's own guis start at -2, so windows stay underneath them
local cursorimage = "rbxassetid://98950909490162" -- 64x64 with the tip in the center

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

-- while any window is open, swaps in the triangle as the native mouse icon
-- the engine draws it, so it never trails behind the mouse like a gui image does
local function createcursor()
	local forceshow = Enum.OverrideMouseIconBehavior.ForceShow
	local isloaded = false
	local isactive = false
	local wasopen = false
	local previousicon, previousbehavior

	local function hide()
		if not isactive then
			return
		end

		isactive = false
		userinputservice.MouseIcon = previousicon
		userinputservice.OverrideMouseIconBehavior = previousbehavior
	end

	connect(runservice.RenderStepped, function()
		local isopen = iswindowopen()
		if isopen ~= wasopen then
			wasopen = isopen
			setmouseunlocked(isopen)
		end

		if not isloaded or not isopen then
			hide()
			return
		end

		if not isactive then
			isactive = true
			previousicon = userinputservice.MouseIcon
			previousbehavior = userinputservice.OverrideMouseIconBehavior
		end

		-- the game can change these at any time, so put them back when it does
		if userinputservice.MouseIcon ~= cursorimage then
			userinputservice.MouseIcon = cursorimage
		end
		if userinputservice.OverrideMouseIconBehavior ~= forceshow then
			userinputservice.OverrideMouseIconBehavior = forceshow
		end
	end)

	library.hidecursor = hide

	task.spawn(function()
		pcall(contentprovider.PreloadAsync, contentprovider, { cursorimage })
		isloaded = true
	end)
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
		local ismouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local istouch = input.UserInputType == Enum.UserInputType.Touch

		if draginput or not (ismouse or istouch) then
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

function library:window(options)
	options = options or {}

	local size = options.size or Vector2.new(450, 580)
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
		FontFace = titlefont,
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

	local window = {
		gui = gui,
		frame = frame,
		title = title,
		content = content,
		unlockbutton = unlockbutton,
	}
	library.windows[#library.windows + 1] = window

	makedraggable(window)

	gui.Enabled = library.open

	if not library.hidecursor then
		createcursor()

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

	if library.hidecursor then
		if iswindowopen() then
			setmouseunlocked(false)
		end

		library.hidecursor()
		library.hidecursor = nil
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
