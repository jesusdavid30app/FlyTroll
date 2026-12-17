local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Event = ReplicatedStorage:WaitForChild("FlyTrollEvent")

local radius, cooldown = 10, 3
local active = false
local built = false
local ui = {}

local function make(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end

local function label(parent, props)
	props.BackgroundTransparency = 1
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return make("TextLabel", props, parent)
end

local function refreshToggle()
	if not ui.toggle then return end
	if active then
		ui.toggle.Text = "SISTEMA ACTIVO · ON"
		ui.toggle.BackgroundColor3 = Color3.fromRGB(40, 170, 90)
		ui.status.Text = "Estado: vigilando (radio " .. radius .. " studs)"
	else
		ui.toggle.Text = "ACTIVAR SISTEMA · OFF"
		ui.toggle.BackgroundColor3 = Color3.fromRGB(200, 40, 70)
		ui.status.Text = "Estado: esperando activación"
	end
end

local function buildUI()
	if built then return end
	built = true

	local screen = make("ScreenGui", { Name = "FlyTrollUI", ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
	local main = make("Frame", {
		Size = UDim2.fromOffset(260, 270), Position = UDim2.fromOffset(20, 120),
		BackgroundColor3 = Color3.fromRGB(20, 20, 28), BorderSizePixel = 0,
	}, screen)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, main)

	-- Barra de título (arrastrable)
	local title = make("Frame", {
		Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(120, 30, 200), BorderSizePixel = 0,
	}, main)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, title)
	label(title, {
		Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(10, 0),
		Text = "🚀 FLY TROLL · AUTO MODE", TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 14,
	})
	local minBtn = make("TextButton", {
		Size = UDim2.fromOffset(30, 24), Position = UDim2.new(1, -36, 0, 5),
		BackgroundColor3 = Color3.fromRGB(80, 20, 140), Text = "–", TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 16,
	}, title)
	make("UICorner", {}, minBtn)

	local body = make("Frame", {
		Size = UDim2.new(1, 0, 1, -34), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1,
	}, main)

	label(body, {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 8),
		Text = "PLAYER DETECTION", TextColor3 = Color3.fromRGB(150, 150, 175),
		Font = Enum.Font.GothamMedium, TextSize = 11,
	})
	label(body, {
		Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(10, 24),
		Text = "TODOS LOS JUGADORES", TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBlack, TextSize = 16,
	})
	label(body, {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 48),
		Text = "Detección automática de objetivos cercanos", TextColor3 = Color3.fromRGB(150, 150, 175),
		Font = Enum.Font.Gotham, TextSize = 11,
	})

	label(body, {
		Size = UDim2.fromOffset(140, 20), Position = UDim2.fromOffset(10, 78),
		Text = "Radio de detección", TextColor3 = Color3.fromRGB(200, 200, 220),
		Font = Enum.Font.Gotham, TextSize = 13,
	})
	ui.radius = label(body, {
		Size = UDim2.fromOffset(90, 20), Position = UDim2.fromOffset(160, 78),
		Text = radius .. " studs", TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right,
	})
	label(body, {
		Size = UDim2.fromOffset(140, 20), Position = UDim2.fromOffset(10, 102),
		Text = "Cooldown individual", TextColor3 = Color3.fromRGB(200, 200, 220),
		Font = Enum.Font.Gotham, TextSize = 13,
	})
	ui.cooldown = label(body, {
		Size = UDim2.fromOffset(90, 20), Position = UDim2.fromOffset(160, 102),
		Text = cooldown .. " segundos", TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right,
	})

	ui.toggle = make("TextButton", {
		Size = UDim2.new(1, -20, 0, 44), Position = UDim2.fromOffset(10, 136),
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextSize = 15,
	}, body)
	make("UICorner", {}, ui.toggle)
	ui.toggle.MouseButton1Click:Connect(function()
		-- Pedimos el cambio; la interfaz se actualiza cuando el servidor lo confirma
		Event:FireServer("SetEnabled", not active)
	end)

	ui.status = label(body, {
		Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 188),
		TextColor3 = Color3.fromRGB(120, 230, 150), Font = Enum.Font.Gotham, TextSize = 12,
		TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
	})
	refreshToggle()

	-- Minimizar
	local minimized = false
	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		body.Visible = not minimized
		main.Size = minimized and UDim2.fromOffset(260, 34) or UDim2.fromOffset(260, 270)
		minBtn.Text = minimized and "+" or "–"
	end)

	-- Arrastrar
	local dragging, dragStart, startPos
	title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

Event.OnClientEvent:Connect(function(action, a, b, c)
	if action == "Auth" then
		if a then
			radius, cooldown = b, c
			buildUI()
		end
	elseif action == "State" then
		active = a
		refreshToggle()
	elseif action == "Result" then
		if ui.status and active then ui.status.Text = a end
	end
end)

Event:FireServer("RequestAuth")
