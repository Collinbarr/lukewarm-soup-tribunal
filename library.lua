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
local userinputservice = cloneref(game:GetService("UserInputService"))

local library = {
	connections = {},
	guis = {},
	windows = {},
	theme = {
		outline = Color3.fromRGB(10, 10, 10),
		highlight = Color3.fromRGB(60, 60, 60),
		border = Color3.fromRGB(40, 40, 40),
		background = Color3.fromRGB(20, 20, 20),
	},
}

-- window frame from the outside in: { theme color, distance from the window edge }
local layers = {
	{ "highlight", 1 },
	{ "border", 2 },
	{ "highlight", 3 },
	{ "outline", 4 },
	{ "background", 5 },
}

local windoworder = -10 -- roblox's own guis start at -2, so windows stay underneath them
local cursororder = 2147483647
local cursorimage = "rbxassetid://118819318936088"
local cursorsize = 20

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

local function iswindowhovered(window, mouse)
	local position = window.frame.AbsolutePosition - window.gui.AbsolutePosition
	local size = window.frame.AbsoluteSize

	return window.gui.Enabled
		and window.frame.Visible
		and mouse.X >= position.X
		and mouse.Y >= position.Y
		and mouse.X < position.X + size.X
		and mouse.Y < position.Y + size.Y
end

-- hides the roblox cursor over windows and draws the triangle in its place
local function createcursor()
	local forcehide = Enum.OverrideMouseIconBehavior.ForceHide
	local previousbehavior

	local label = create("ImageLabel", {
		Name = "cursor",
		BackgroundTransparency = 1,
		Image = cursorimage,
		Size = UDim2.fromOffset(cursorsize, cursorsize),
		Visible = false,
		Parent = creategui(cursororder),
	})

	local function hide()
		label.Visible = false

		if previousbehavior then
			userinputservice.OverrideMouseIconBehavior = previousbehavior
			previousbehavior = nil
		end
	end

	connect(runservice.RenderStepped, function()
		local mouse = userinputservice:GetMouseLocation()
		local isactive = false

		if userinputservice.MouseEnabled and not guiservice.MenuIsOpen then
			for _, window in library.windows do
				if window.dragging or iswindowhovered(window, mouse) then
					isactive = true
					break
				end
			end
		end

		if not isactive then
			if label.Visible then
				hide()
			end
			return
		end

		label.Position = UDim2.fromOffset(mouse.X, mouse.Y)
		label.Visible = true

		-- keep the normal cursor until the image has loaded
		local behavior = userinputservice.OverrideMouseIconBehavior
		if label.IsLoaded and behavior ~= forcehide then
			previousbehavior = behavior
			userinputservice.OverrideMouseIconBehavior = forcehide
		end
	end)

	library.hidecursor = hide
end

local function makedraggable(window)
	local gui, frame = window.gui, window.frame
	local draginput, dragstart, framestart

	local function stop()
		draginput = nil
		window.dragging = false
	end

	connect(frame.InputBegan, function(input)
		local ismouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local istouch = input.UserInputType == Enum.UserInputType.Touch

		if draginput or not (ismouse or istouch) then
			return
		end

		draginput = input
		window.dragging = true
		dragstart = input.Position
		framestart = frame.AbsolutePosition - gui.AbsolutePosition
	end)

	connect(userinputservice.InputChanged, function(input)
		if not draginput then
			return
		end

		local ismouse = draginput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement

		if not ismouse and input ~= draginput then
			return
		end

		local delta = input.Position - dragstart
		local limit = gui.AbsoluteSize - frame.AbsoluteSize

		frame.Position = UDim2.fromOffset(
			math.round(math.clamp(framestart.X + delta.X, 0, math.max(limit.X, 0))),
			math.round(math.clamp(framestart.Y + delta.Y, 0, math.max(limit.Y, 0)))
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

	local size = options.size or Vector2.new(500, 430)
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

	local content
	for index, layer in layers do
		local color, inset = layer[1], layer[2]

		content = create("Frame", {
			Name = color,
			BackgroundColor3 = library.theme[color],
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(inset, inset),
			Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
			ZIndex = index,
			Parent = frame,
		})
	end
	content.Name = "content"

	local window = {
		gui = gui,
		frame = frame,
		content = content,
		dragging = false,
	}
	library.windows[#library.windows + 1] = window

	makedraggable(window)

	if not library.hidecursor then
		createcursor()
	end

	return window
end

function library:unload()
	for _, connection in library.connections do
		connection:Disconnect()
	end

	if library.hidecursor then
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
