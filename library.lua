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
local userinputservice = cloneref(game:GetService("UserInputService"))

local library = {
	connections = {},
	guis = {},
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
	{ "highlight", 6 },
	{ "outline", 7 },
	{ "background", 8 },
}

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

-- plain input events on a frame: buttons and drag detectors would change the mouse cursor
local function makedraggable(gui, frame)
	local draginput, dragstart, framestart

	connect(frame.InputBegan, function(input)
		local ismouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local istouch = input.UserInputType == Enum.UserInputType.Touch

		if draginput or not (ismouse or istouch) then
			return
		end

		draginput = input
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
			draginput = nil
		end
	end)

	connect(userinputservice.WindowFocusReleased, function()
		draginput = nil
	end)
end

function library:window(options)
	options = options or {}

	local size = options.size or Vector2.new(500, 430)
	local viewport = workspace.CurrentCamera.ViewportSize

	local gui = create("ScreenGui", {
		Name = httpservice:GenerateGUID(false),
		DisplayOrder = 1000,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = gethui and gethui() or coregui,
	})
	library.guis[#library.guis + 1] = gui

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

	makedraggable(gui, frame)

	return {
		gui = gui,
		frame = frame,
		content = content,
	}
end

function library:unload()
	for _, connection in library.connections do
		connection:Disconnect()
	end

	for _, gui in library.guis do
		gui:Destroy()
	end

	table.clear(library.connections)
	table.clear(library.guis)

	if env.library == library then
		env.library = nil
	end
end

env.library = library
return library
