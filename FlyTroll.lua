--==============================================================
--  FLY TROLL V2.0  |  Sistema automático de detección
--  Ejecutor (cliente). Tecla para cerrar la UI: F2
--==============================================================
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
	Radio            = 10,   -- studs
	Cooldown         = 3,    -- segundos, individual por jugador
	FuerzaVertical   = 180,
	FuerzaHorizontal = 90,
	Ragdoll          = 3,    -- segundos en PlatformStand
	Modo             = "velocity", -- "velocity" (física) | "cframe" (visual garantizado)
}

local ACTIVO    = false
local lastFling = {}
local enVuelo   = {}

--=========================== UI ===============================
local parentGui = (gethui and select(2, pcall(gethui))) or LocalPlayer:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "FlyTrollV2"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(268, 348)
main.Position = UDim2.new(0, 24, 0.5, -174)
main.BackgroundColor3 = Color3.fromRGB(14, 17, 23)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(0, 220, 180)
stroke.Thickness = 1
stroke.Transparency = 0.5

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = Color3.fromRGB(19, 23, 31)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -46, 0, 24)
titulo.Position = UDim2.new(0, 14, 0, 8)
titulo.BackgroundTransparency = 1
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 17
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.TextColor3 = Color3.fromRGB(235, 245, 245)
titulo.Text = "FLY TROLL"
titulo.Parent = header

local badge = Instance.new("TextLabel")
badge.Size = UDim2.new(0, 96, 0, 16)
badge.Position = UDim2.new(0, 14, 0, 26)
badge.BackgroundTransparency = 1
badge.Font = Enum.Font.GothamMedium
badge.TextSize = 10
badge.TextXAlignment = Enum.TextXAlignment.Left
badge.TextColor3 = Color3.fromRGB(0, 220, 180)
badge.Text = "AUTO MODE  //  V2.0"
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
sec.Position = UDim2.new(0, 14, 0, 56)
sec.BackgroundTransparency = 1
sec.Font = Enum.Font.GothamBold
sec.TextSize = 10
sec.TextXAlignment = Enum.TextXAlignment.Left
sec.TextColor3 = Color3.fromRGB(120, 135, 150)
sec.Text = "PLAYER DETECTION"
sec.Parent = main

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -28, 0, 16)
sub.Position = UDim2.new(0, 14, 0, 72)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = Color3.fromRGB(80, 92, 105)
sub.Text = "Todos los jugadores del servidor"
sub.Parent = main

local function fila(nombre, valor, min, max, paso, onChange)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -28, 0, 40)
	f.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	f.BorderSizePixel = 0
	f.Parent = main
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -86, 1, 0)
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

local f1 = fila("Radio de detección", CONFIG.Radio, 3, 60, 1, function(n) CONFIG.Radio = n end)
f1.Position = UDim2.new(0, 14, 0, 96)

local f2 = fila("Cooldown por jugador", CONFIG.Cooldown, 1, 15, 1, function(n) CONFIG.Cooldown = n end)
f2.Position = UDim2.new(0, 14, 0, 142)

local f3 = fila("Fuerza vertical", CONFIG.FuerzaVertical, 40, 400, 20, function(n) CONFIG.FuerzaVertical = n end)
f3.Position = UDim2.new(0, 14, 0, 188)

local f4 = fila("Fuerza horizontal", CONFIG.FuerzaHorizontal, 20, 300, 10, function(n) CONFIG.FuerzaHorizontal = n end)
f4.Position = UDim2.new(0, 14, 0, 234)

local modoBtn = Instance.new("TextButton")
modoBtn.Size = UDim2.new(1, -28, 0, 26)
modoBtn.Position = UDim2.new(0, 14, 0, 280)
modoBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
modoBtn.BorderSizePixel = 0
modoBtn.Font = Enum.Font.GothamMedium
modoBtn.TextSize = 10
modoBtn.TextColor3 = Color3.fromRGB(150, 165, 180)
modoBtn.Text = "MODO: VELOCIDAD  (cambiar)"
modoBtn.Parent = main
Instance.new("UICorner", modoBtn).CornerRadius = UDim.new(0, 6)
modoBtn.MouseButton1Click:Connect(function()
	CONFIG.Modo = (CONFIG.Modo == "velocity") and "cframe" or "velocity"
	modoBtn.Text = "MODO: " .. (CONFIG.Modo == "velocity" and "VELOCIDAD" or "CFRAME") .. "  (cambiar)"
end)

local boton = Instance.new("TextButton")
boton.Size = UDim2.new(1, -28, 0, 34)
boton.Position = UDim2.new(0, 14, 0, 312)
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
estado.Position = UDim2.new(0, 14, 0, 350)
estado.BackgroundTransparency = 1
estado.Font = Enum.Font.GothamMedium
estado.TextSize = 10
estado.TextXAlignment = Enum.TextXAlignment.Left
estado.TextColor3 = Color3.fromRGB(110, 122, 135)
estado.Text = "Estado: esperando activación"
estado.Parent = main

-- Arrastrar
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
local function miHRP()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function lanzar(player)
	if player == LocalPlayer then return end
	local char = player.Character
	local hum  = char and char:FindFirstChildOfClass("Humanoid")
	local hrp  = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not hum or hum.Health <= 0 then return end

	local ahora = os.clock()
	if enVuelo[player] then return end
	if ahora - (lastFling[player] or 0) < CONFIG.Cooldown then return end
	lastFling[player] = ahora
	enVuelo[player] = true

	local myHrp = miHRP()
	local dir = myHrp and (hrp.Position - myHrp.Position) or Vector3.new(0, 0, 1)
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 1) end
	dir = dir.Unit

	pcall(function() hrp:SetNetworkOwner(LocalPlayer) end)
	hum.PlatformStand = true

	if CONFIG.Modo == "cframe" then
		local inicio = hrp.Position
		local t0 = os.clock()
		local dur = 0.7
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
	else
		local vel = dir * CONFIG.FuerzaHorizontal + Vector3.new(0, CONFIG.FuerzaVertical, 0)
		hrp.AssemblyLinearVelocity  = vel
		hrp.AssemblyAngularVelocity = Vector3.new(
			math.random(-20, 20), math.random(-20, 20), math.random(-20, 20)
		)
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Velocity = vel
		bv.Parent = hrp
		task.delay(0.35, function() bv:Destroy() end)
	end

	task.delay(CONFIG.Ragdoll, function()
		if hum.Parent then hum.PlatformStand = false end
		enVuelo[player] = nil
	end)
end

boton.MouseButton1Click:Connect(function()
	ACTIVO = not ACTIVO
	if ACTIVO then
		boton.Text = "DESACTIVAR SISTEMA"
		boton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
		boton.TextColor3 = Color3.fromRGB(255, 240, 240)
		estado.Text = "Estado: ACTIVO — vigilando jugadores"
		estado.TextColor3 = Color3.fromRGB(0, 220, 180)
	else
		boton.Text = "ACTIVAR SISTEMA"
		boton.BackgroundColor3 = Color3.fromRGB(0, 200, 160)
		boton.TextColor3 = Color3.fromRGB(8, 12, 14)
		estado.Text = "Estado: esperando activación"
		estado.TextColor3 = Color3.fromRGB(110, 122, 135)
	end
end)

RunService.Heartbeat:Connect(function()
	if not ACTIVO then return end
	local myHrp = miHRP()
	if not myHrp then return end
	local miPos = myHrp.Position

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - miPos).Magnitude <= CONFIG.Radio then
				lanzar(plr)
			end
		end
	end
end)

UIS.InputBegan:Connect(function(i, procesado)
	if procesado then return end
	if i.KeyCode == Enum.KeyCode.F2 then
		gui.Enabled = not gui.Enabled
	end
end)

print("[FLY TROLL V2.0] Cargado. F2 oculta/muestra la UI.")
