--==============================================================
--  FLY TROLL V3.0  |  Modo OTROS / YO  + prueba instantánea
--  F2 oculta la UI
--==============================================================
local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local UIS         = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
	Radio            = 12,
	Cooldown         = 3,
	FuerzaVertical   = 180,
	FuerzaHorizontal = 90,
	Ragdoll          = 3,
	Objetivo         = "OTROS", -- "OTROS" | "YO"
}

local ACTIVO     = false
local lastFling  = {}
local enVuelo    = {}

--=========================== UI ===============================
local parentGui
do
	local ok, hui = pcall(function() return gethui() end)
	parentGui = (ok and typeof(hui) == "Instance") and hui or LocalPlayer:WaitForChild("PlayerGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = "FlyTrollV3"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = parentGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(272, 452)
main.Position = UDim2.new(0, 24, 0.5, -226)
main.BackgroundColor3 = Color3.fromRGB(14, 17, 23)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(0, 220, 180)
stroke.Transparency = 0.5

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = Color3.fromRGB(19, 23, 31)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -46, 0, 24)
titulo.Position = UDim2.fromOffset(14, 8)
titulo.BackgroundTransparency = 1
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 17
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.TextColor3 = Color3.fromRGB(235, 245, 245)
titulo.Text = "FLY TROLL"
titulo.Parent = header

local badge = Instance.new("TextLabel")
badge.Size = UDim2.new(0, 130, 0, 16)
badge.Position = UDim2.fromOffset(14, 26)
badge.BackgroundTransparency = 1
badge.Font = Enum.Font.GothamMedium
badge.TextSize = 10
badge.TextXAlignment = Enum.TextXAlignment.Left
badge.TextColor3 = Color3.fromRGB(0, 220, 180)
badge.Text = "AUTO MODE  //  V3.0"
badge.Parent = header

local cerrar = Instance.new("TextButton")
cerrar.Size = UDim2.fromOffset(26, 26)
cerrar.Position = UDim2.new(1, -34, 0, 10)
cerrar.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
cerrar.BorderSizePixel = 0
cerrar.Font = Enum.Font.GothamBold
cerrar.TextSize = 14
cerrar.TextColor3 = Color3.fromRGB(230, 230, 230)
cerrar.Text = "X"
cerrar.Parent = header
Instance.new("UICorner", cerrar).CornerRadius = UDim.new(0, 6)
cerrar.MouseButton1Click:Connect(function() gui.Enabled = false end)

local sec = Instance.new("TextLabel")
sec.Size = UDim2.new(1, -28, 0, 16)
sec.Position = UDim2.fromOffset(14, 56)
sec.BackgroundTransparency = 1
sec.Font = Enum.Font.GothamBold
sec.TextSize = 10
sec.TextXAlignment = Enum.TextXAlignment.Left
sec.TextColor3 = Color3.fromRGB(120, 135, 150)
sec.Text = "DETECCIÓN"
sec.Parent = main

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -28, 0, 16)
sub.Position = UDim2.fromOffset(14, 72)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = Color3.fromRGB(80, 92, 105)
sub.Text = "Jugadores del servidor en tu radio"
sub.Parent = main

local function fila(nombre, valor, min, max, paso, onChange)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -28, 0, 40)
	f.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	f.BorderSizePixel = 0
	f.Parent = main
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -110, 1, 0)
	l.Position = UDim2.fromOffset(10, 0)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 11
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.fromRGB(190, 200, 210)
	l.Text = nombre
	l.Parent = f

	local actual = valor
	local v = Instance.new("TextLabel")
	v.Size = UDim2.fromOffset(46, 24)
	v.Position = UDim2.new(1, -76, 0.5, -12)
	v.BackgroundColor3 = Color3.fromRGB(12, 15, 20)
	v.BorderSizePixel = 0
	v.Font = Enum.Font.GothamBold
	v.TextSize = 11
	v.TextColor3 = Color3.fromRGB(0, 220, 180)
	v.Text = tostring(valor)
	v.Parent = f
	Instance.new("UICorner", v).CornerRadius = UDim.new(0, 5)

	local function step(d)
		actual = math.clamp(actual + d * paso, min, max)
		v.Text = tostring(actual)
		onChange(actual)
	end

	local m = Instance.new("TextButton")
	m.Size = UDim2.fromOffset(22, 24)
	m.Position = UDim2.new(1, -24, 0.5, -12)
	m.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
	m.BorderSizePixel = 0
	m.Font = Enum.Font.GothamBold
	m.TextSize = 13
	m.TextColor3 = Color3.fromRGB(230, 230, 230)
	m.Text = "+"
	m.Parent = f
	Instance.new("UICorner", m).CornerRadius = UDim.new(0, 5)
	m.MouseButton1Click:Connect(function() step(1) end)

	local p = Instance.new("TextButton")
	p.Size = UDim2.fromOffset(22, 24)
	p.Position = UDim2.new(1, -100, 0.5, -12)
	p.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
	p.BorderSizePixel = 0
	p.Font = Enum.Font.GothamBold
	p.TextSize = 13
	p.TextColor3 = Color3.fromRGB(230, 230, 230)
	p.Text = "−"
	p.Parent = f
	Instance.new("UICorner", p).CornerRadius = UDim.new(0, 5)
	p.MouseButton1Click:Connect(function() step(-1) end)

	return f
end

fila("Radio de detección", CONFIG.Radio, 3, 60, 1, function(n) CONFIG.Radio = n end)
	.Position = UDim2.fromOffset(14, 96)
fila("Cooldown", CONFIG.Cooldown, 1, 15, 1, function(n) CONFIG.Cooldown = n end)
	.Position = UDim2.fromOffset(14, 142)
fila("Fuerza vertical", CONFIG.FuerzaVertical, 40, 400, 20, function(n) CONFIG.FuerzaVertical = n end)
	.Position = UDim2.fromOffset(14, 188)
fila("Fuerza horizontal", CONFIG.FuerzaHorizontal, 20, 300, 10, function(n) CONFIG.FuerzaHorizontal = n end)
	.Position = UDim2.fromOffset(14, 234)

local objBtn = Instance.new("TextButton")
objBtn.Size = UDim2.new(1, -28, 0, 28)
objBtn.Position = UDim2.fromOffset(14, 280)
objBtn.BackgroundColor3 = Color3.fromRGB(30, 52, 48)
objBtn.BorderSizePixel = 0
objBtn.Font = Enum.Font.GothamBold
objBtn.TextSize = 11
objBtn.TextColor3 = Color3.fromRGB(0, 230, 190)
objBtn.Text = "OBJETIVO: LOS OTROS JUGADORES"
objBtn.Parent = main
Instance.new("UICorner", objBtn).CornerRadius = UDim.new(0, 6)
objBtn.MouseButton1Click:Connect(function()
	CONFIG.Objetivo = (CONFIG.Objetivo == "OTROS") and "YO" or "OTROS"
	if CONFIG.Objetivo == "OTROS" then
		objBtn.Text = "OBJETIVO: LOS OTROS JUGADORES"
		objBtn.BackgroundColor3 = Color3.fromRGB(30, 52, 48)
		objBtn.TextColor3 = Color3.fromRGB(0, 230, 190)
	else
		objBtn.Text = "OBJETIVO: YO (salgo volando)"
		objBtn.BackgroundColor3 = Color3.fromRGB(52, 44, 30)
		objBtn.TextColor3 = Color3.fromRGB(240, 200, 90)
	end
end)

local probar = Instance.new("TextButton")
probar.Size = UDim2.new(1, -28, 0, 28)
probar.Position = UDim2.fromOffset(14, 314)
probar.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
probar.BorderSizePixel = 0
probar.Font = Enum.Font.GothamMedium
probar.TextSize = 10
probar.TextColor3 = Color3.fromRGB(170, 185, 200)
probar.Text = "PROBAR AHORA (ignora radio)"
probar.Parent = main
Instance.new("UICorner", probar).CornerRadius = UDim.new(0, 6)

local boton = Instance.new("TextButton")
boton.Size = UDim2.new(1, -28, 0, 34)
boton.Position = UDim2.fromOffset(14, 350)
boton.BackgroundColor3 = Color3.fromRGB(0, 200, 160)
boton.BorderSizePixel = 0
boton.Font = Enum.Font.GothamBold
boton.TextSize = 12
boton.TextColor3 = Color3.fromRGB(8, 12, 14)
boton.Text = "ACTIVAR SISTEMA"
boton.Parent = main
Instance.new("UICorner", boton).CornerRadius = UDim.new(0, 7)

local estado = Instance.new("TextLabel")
estado.Size = UDim2.new(1, -28, 0, 18)
estado.Position = UDim2.fromOffset(14, 388)
estado.BackgroundTransparency = 1
estado.Font = Enum.Font.GothamMedium
estado.TextSize = 10
estado.TextXAlignment = Enum.TextXAlignment.Left
estado.TextColor3 = Color3.fromRGB(110, 122, 135)
estado.Text = "Estado: esperando activación"
estado.Parent = main

local debug = Instance.new("TextLabel")
debug.Size = UDim2.new(1, -28, 0, 42)
debug.Position = UDim2.fromOffset(14, 406)
debug.BackgroundTransparency = 1
debug.Font = Enum.Font.Code
debug.TextSize = 10
debug.TextXAlignment = Enum.TextXAlignment.Left
debug.TextYAlignment = Enum.TextYAlignment.Top
debug.TextColor3 = Color3.fromRGB(90, 190, 160)
debug.Text = "jugadores: -\nmas cercano: -\nultimo: -"
debug.Parent = main

do
	local arrastrando, offset = false, nil
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			arrastrando = true
			offset = i.Position - main.AbsolutePosition
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if arrastrando and i.UserInputType == Enum.UserInputType.MouseMovement then
			main.Position = UDim2.fromOffset(i.Position.X - offset.X, i.Position.Y - offset.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then arrastrando = false end
	end)
end

--========================= LÓGICA =============================
local function hrpDe(player)
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end

local ultimo = "-"

local function lanzar(player)
	if not player then return end
	local hrp, hum = hrpDe(player)
	if not hrp or not hum or hum.Health <= 0 then return end

	local esYo = (player == LocalPlayer)
	local ahora = os.clock()
	if enVuelo[player] then return end
	if ahora - (lastFling[player] or 0) < CONFIG.Cooldown then return end
	lastFling[player] = ahora
	enVuelo[player] = true

	local myHrp = hrpDe(LocalPlayer)
	local ref = esYo and myHrp or myHrp

	local dir
	if esYo then
		-- salir despedido lejos del jugador más cercano
		local cercano, distMin = nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local h = hrpDe(plr)
				if h then
					local d = (h.Position - hrp.Position).Magnitude
					if d < distMin then cercano, distMin = h, d end
				end
			end
		end
		dir = cercano and (hrp.Position - cercano.Position) or Vector3.new(0, 0, 1)
	else
		dir = myHrp and (hrp.Position - myHrp.Position) or Vector3.new(0, 0, 1)
	end
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 1) end
	dir = dir.Unit

	hum.PlatformStand = true
	ultimo = esYo and "YO" or player.Name
	print(("[FLY TROLL] lanzado: %s"):format(ultimo))

	if esYo then
		-- velocidad real: tu cliente controla tu personaje
		hrp.AssemblyLinearVelocity = dir * CONFIG.FuerzaHorizontal + Vector3.new(0, CONFIG.FuerzaVertical, 0)
		hrp.AssemblyAngularVelocity = Vector3.new(math.random(-25, 25), math.random(-25, 25), math.random(-25, 25))
	else
		-- CFrame: su personaje lo simula su cliente
		pcall(function() hrp:SetNetworkOwner(LocalPlayer) end)
		local inicio = hrp.Position
		local t0 = os.clock()
		local dur = 0.8
		local conn
		conn = RunService.Heartbeat:Connect(function()
			local t = os.clock() - t0
			if not hrp.Parent or t >= dur then
				conn:Disconnect()
				return
			end
			local p = inicio
				+ dir * CONFIG.FuerzaHorizontal * 0.9 * t
				+ Vector3.new(0, CONFIG.FuerzaVertical * 0.9 * t - 0.5 * 196 * t * t, 0)
			hrp.CFrame = CFrame.new(p)
		end)
	end

	task.delay(CONFIG.Ragdoll, function()
		if hum.Parent then hum.PlatformStand = false end
		enVuelo[player] = nil
	end)
end

local function masCercano()
	local myHrp = hrpDe(LocalPlayer)
	if not myHrp then return nil, math.huge end
	local mejor, mejorD = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local h = hrpDe(plr)
			if h then
				local d = (h.Position - myHrp.Position).Magnitude
				if d < mejorD then mejor, mejorD = plr, d end
			end
		end
	end
	return mejor, mejorD
end

probar.MouseButton1Click:Connect(function()
	if CONFIG.Objetivo == "YO" then
		lanzar(LocalPlayer)
	else
		local p = masCercano()
		if p then lanzar(p) else estado.Text = "Estado: no hay otros jugadores" end
	end
end)

boton.MouseButton1Click:Connect(function()
	ACTIVO = not ACTIVO
	if ACTIVO then
		boton.Text = "DESACTIVAR SISTEMA"
		boton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
		boton.TextColor3 = Color3.fromRGB(255, 240, 240)
		estado.Text = "Estado: ACTIVO — vigilando"
		estado.TextColor3 = Color3.fromRGB(0, 220, 180)
	else
		boton.Text = "ACTIVAR SISTEMA"
		boton.BackgroundColor3 = Color3.fromRGB(0, 200, 160)
		boton.TextColor3 = Color3.fromRGB(8, 12, 14)
		estado.Text = "Estado: esperando activación"
		estado.TextColor3 = Color3.fromRGB(110, 122, 135)
	end
end)

task.spawn(function()
	while gui.Parent do
		task.wait(0.08)
		local myHrp = hrpDe(LocalPlayer)
		if not myHrp then
			debug.Text = "sin personaje"
			continue
		end

		local total, cercanos, distMin = 0, 0, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local h = hrpDe(plr)
				if h then
					total += 1
					local d = (h.Position - myHrp.Position).Magnitude
					if d < distMin then distMin = d end
					if d <= CONFIG.Radio then
						cercanos += 1
						if ACTIVO and CONFIG.Objetivo == "OTROS" then lanzar(plr) end
					end
				end
			end
		end

		if ACTIVO and CONFIG.Objetivo == "YO" and distMin <= CONFIG.Radio then
			lanzar(LocalPlayer)
		end

		debug.Text = ("jugadores: %d | en radio: %d\nmas cercano: %s\nultimo: %s"):format(
			total, cercanos,
			distMin == math.huge and "-" or ("%.1f studs"):format(distMin),
			ultimo
		)
	end
end)

UIS.InputBegan:Connect(function(i, procesado)
	if procesado then return end
	if i.KeyCode == Enum.KeyCode.F2 then gui.Enabled = not gui.Enabled end
end)

print("[FLY TROLL V3.0] listo. Botón PROBAR AHORA para verificar.")
