-- StarterPlayer > StarterPlayerScripts > CaoProMod.lua
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local lp = Players.LocalPlayer
local guiParent = lp:WaitForChild("PlayerGui")

local MOBS = {
	{lv = 0, name = "Bandit"},
	{lv = 10, name = "Trainee"},
	{lv = 10, name = "Pirate"},
	{lv = 14, name = "Monkey"},
	{lv = 15, name = "Brute"},
	{lv = 20, name = "Gorilla"},
	{lv = 30, name = "Pirate Brute"},
	{lv = 60, name = "Desert Bandit"},
	{lv = 75, name = "Desert Officer"},
	{lv = 90, name = "Snow Bandit"},
	{lv = 105, name = "Snowman"},
	{lv = 120, name = "Chief Petty Officer"},
	{lv = 150, name = "Sky Bandit"},
	{lv = 175, name = "Dark Master"},
	{lv = 190, name = "Prisoner"},
	{lv = 210, name = "Dangerous Prisoner"},
	{lv = 250, name = "Toga Warrior"},
	{lv = 275, name = "Gladiator"},
	{lv = 300, name = "Military Soldier"},
	{lv = 325, name = "Military Spy"},
	{lv = 375, name = "Fishman Warrior"},
	{lv = 400, name = "Fishman Commando"},
	{lv = 450, name = "God's Guard"},
	{lv = 475, name = "Shanda"},
	{lv = 525, name = "Royal Squad"},
	{lv = 550, name = "Royal Soldier"},
	{lv = 625, name = "Galley Pirate"},
	{lv = 650, name = "Galley Captain"},
	{lv = 675, name = "Cyborg"}
}
table.sort(MOBS, function(a, b) return a.lv == b.lv and a.name < b.name or a.lv < b.lv end)

local ISLANDS = {
	{name = "Starter Island", pos = Vector3.new(1059, 16, 1546)},
	{name = "Jungle", pos = Vector3.new(-1249, 12, 341)},
	{name = "Pirate Village", pos = Vector3.new(-1122, 5, 3855)},
	{name = "Desert", pos = Vector3.new(945, 7, 4373)},
	{name = "Frozen Village", pos = Vector3.new(1348, 87, -1325)},
	{name = "Marine Fortress", pos = Vector3.new(-4505, 21, 4260)},
	{name = "Skylands", pos = Vector3.new(-4607, 873, -1667)},
	{name = "Prison", pos = Vector3.new(4854, 6, 736)},
	{name = "Colosseum", pos = Vector3.new(-1428, 7, -3014)},
	{name = "Magma Village", pos = Vector3.new(-5231, 9, 8467)},
	{name = "Underwater City", pos = Vector3.new(61164, 18, 1567)},
	{name = "Fountain City", pos = Vector3.new(5127, 60, 4105)}
}

local CFG = {Speed = 250, Radius = 5.5, Height = 4.5, Spin = 3.0, FlightY = 65, WaterY = 0}
local old = guiParent:FindFirstChild("CaoProMod_Gui")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "CaoProMod_Gui"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = guiParent

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
end

local function drag(handle, target)
	local active, startIn, startPos = false, nil, nil
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			active, startIn, startPos = true, i.Position, target.Position
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then active = false end end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- Đặt nút tròn 🌐 giống vị trí và kiểu dáng trong ảnh gửi
local toggleCircle = Instance.new("TextButton")
toggleCircle.Name = "CaoProMod_GlobeButton"
toggleCircle.Size = UDim2.fromOffset(40, 40)
toggleCircle.Position = UDim2.fromOffset(72, 72)
toggleCircle.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
toggleCircle.BackgroundTransparency = 0.2
toggleCircle.Text = "🌐"
toggleCircle.TextSize = 20
toggleCircle.Font = Enum.Font.GothamBold
toggleCircle.TextColor3 = Color3.fromRGB(226, 232, 240)
toggleCircle.Parent = sg
corner(toggleCircle, 999)

local circleStroke = Instance.new("UIStroke")
circleStroke.Color = Color3.fromRGB(71, 85, 105)
circleStroke.Thickness = 1
circleStroke.Parent = toggleCircle

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(400, 200)
frame.Position = UDim2.new(0.5, -200, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
frame.BorderSizePixel = 0
frame.Parent = sg
corner(frame, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.fromOffset(10, 2)
title.BackgroundTransparency = 1
title.Text = "🌐 CAO PRO MOD"
title.TextColor3 = Color3.fromRGB(241, 245, 249)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local stateMob, stateIsland, stateWater = false, false, false
local selMob, selIsland = MOBS[1], ISLANDS[1]
local targetMob, openKind, statusText = nil, nil, "READY"

local waterFloor = Instance.new("Part")
waterFloor.Name = "CaoProMod_WaterFloor"
waterFloor.Size = Vector3.new(36, 1, 36)
waterFloor.Anchored = true
waterFloor.CanCollide = false
waterFloor.Transparency = 1
waterFloor.Parent = workspace

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 24)
statusLbl.Position = UDim2.fromOffset(10, 168)
statusLbl.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
statusLbl.Text = "Lv.0 Bandit | Starter Island | READY"
statusLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
statusLbl.TextSize = 10
statusLbl.Font = Enum.Font.Gotham
statusLbl.Parent = frame
corner(statusLbl, 6)

local function syncStatus()
	statusLbl.Text = string.format("Lv.%d %s | %s | %s", selMob.lv, selMob.name, selIsland.name, statusText)
end

local drop = Instance.new("ScrollingFrame")
drop.Size = UDim2.fromOffset(190, 125)
drop.Position = UDim2.new(0.36, 0, 0, 64)
drop.BackgroundColor3 = Color3.fromRGB(26, 32, 44)
drop.ScrollBarThickness = 4
drop.Visible = false
drop.ZIndex = 20
drop.Parent = frame
corner(drop, 8)
local listLay = Instance.new("UIListLayout")
listLay.Padding = UDim.new(0, 2)
listLay.Parent = drop

local mobBtn, islBtn

local function makePill(parent, getter, setter)
	local trackBtn = Instance.new("TextButton")
	trackBtn.Size = UDim2.fromOffset(40, 18)
	trackBtn.Position = UDim2.new(1, -48, 0.5, -9)
	trackBtn.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
	trackBtn.Text = ""
	trackBtn.Parent = parent
	corner(trackBtn, 999)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = trackBtn
	corner(knob, 999)

	local function refresh()
		local on = getter()
		TweenService:Create(knob, TweenInfo.new(0.14), {Position = on and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)}):Play()
		TweenService:Create(trackBtn, TweenInfo.new(0.14), {BackgroundColor3 = on and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(71, 85, 105)}):Play()
	end

	trackBtn.MouseButton1Click:Connect(function()
		setter(not getter())
		refresh()
		syncStatus()
	end)
	return refresh
end

local function toggleDropdown(kind)
	if openKind == kind then openKind, drop.Visible = nil, false return end
	openKind = kind
	for _, c in ipairs(drop:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	if kind == "MOB" then
		drop.Position = UDim2.new(0.36, 0, 0, 64)
		drop.CanvasSize = UDim2.fromOffset(0, #MOBS * 26)
		for _, m in ipairs(MOBS) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -6, 0, 24)
			b.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
			b.Text = string.format("Lv.%d - %s", m.lv, m.name)
			b.TextColor3 = Color3.fromRGB(241, 245, 249)
			b.TextSize = 10
			b.ZIndex = 21
			b.Parent = drop
			corner(b, 5)
			b.MouseButton1Click:Connect(function()
				selMob, targetMob, mobBtn.Text = m, nil, m.name .. " ▼"
				openKind, drop.Visible = nil, false
				syncStatus()
			end)
		end
	else
		drop.Position = UDim2.new(0.36, 0, 0, 98)
		drop.CanvasSize = UDim2.fromOffset(0, #ISLANDS * 26)
		for _, isl in ipairs(ISLANDS) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -6, 0, 24)
			b.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
			b.Text = isl.name
			b.TextColor3 = Color3.fromRGB(241, 245, 249)
			b.TextSize = 10
			b.ZIndex = 21
			b.Parent = drop
			corner(b, 5)
			b.MouseButton1Click:Connect(function()
				selIsland, islBtn.Text = isl, isl.name .. " ▼"
				openKind, drop.Visible = nil, false
				syncStatus()
			end)
		end
	end
	drop.Visible = true
end

local function makeRow(y, labelText)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -20, 0, 30)
	r.Position = UDim2.fromOffset(10, y)
	r.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
	r.BorderSizePixel = 0
	r.Parent = frame
	corner(r, 6)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.35, 0, 1, 0)
	lbl.Position = UDim2.fromOffset(8, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = r
	return r
end

local mobRow = makeRow(32, "Farm Mob")
mobBtn = Instance.new("TextButton")
mobBtn.Size = UDim2.new(0.37, -4, 0, 22)
mobBtn.Position = UDim2.new(0.35, 0, 0.5, -11)
mobBtn.BackgroundColor3 = Color3.fromRGB(35, 44, 60)
mobBtn.Text = selMob.name .. " ▼"
mobBtn.TextColor3 = Color3.fromRGB(241, 245, 249)
mobBtn.TextSize = 10
mobBtn.Parent = mobRow
corner(mobBtn, 5)
mobBtn.MouseButton1Click:Connect(function() toggleDropdown("MOB") end)

local mobCheck = Instance.new("TextButton")
mobCheck.Size = UDim2.fromOffset(20, 20)
mobCheck.Position = UDim2.new(0.73, 2, 0.5, -10)
mobCheck.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
mobCheck.Text = "✓"
mobCheck.TextColor3 = Color3.fromRGB(18, 22, 30)
mobCheck.TextSize = 12
mobCheck.Font = Enum.Font.GothamBold
mobCheck.Parent = mobRow
corner(mobCheck, 5)
mobCheck.MouseButton1Click:Connect(function() openKind, drop.Visible = nil, false end)

local islRow = makeRow(66, "Sea 1 Island")
islBtn = Instance.new("TextButton")
islBtn.Size = UDim2.new(0.37, -4, 0, 22)
islBtn.Position = UDim2.new(0.35, 0, 0.5, -11)
islBtn.BackgroundColor3 = Color3.fromRGB(35, 44, 60)
islBtn.Text = selIsland.name .. " ▼"
islBtn.TextColor3 = Color3.fromRGB(241, 245, 249)
islBtn.TextSize = 10
islBtn.Parent = islRow
corner(islBtn, 5)
islBtn.MouseButton1Click:Connect(function() toggleDropdown("ISLAND") end)

local islCheck = Instance.new("TextButton")
islCheck.Size = UDim2.fromOffset(20, 20)
islCheck.Position = UDim2.new(0.73, 2, 0.5, -10)
islCheck.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
islCheck.Text = "✓"
islCheck.TextColor3 = Color3.fromRGB(18, 22, 30)
islCheck.TextSize = 12
islCheck.Font = Enum.Font.GothamBold
islCheck.Parent = islRow
corner(islCheck, 5)
islCheck.MouseButton1Click:Connect(function() openKind, drop.Visible = nil, false end)

local waterRow = makeRow(100, "Walk On Water")
local refreshMob, refreshIsl

refreshMob = makePill(mobRow, function() return stateMob end, function(v)
	stateMob = v
	if v then stateIsland = false refreshIsl() end
	targetMob = nil
	statusText = v and "MOB_ON" or "IDLE"
end)

refreshIsl = makePill(islRow, function() return stateIsland end, function(v)
	stateIsland = v
	if v then stateMob = false refreshMob() end
	statusText = v and "ISLAND_ON" or "IDLE"
end)

makePill(waterRow, function() return stateWater end, function(v)
	stateWater = v
	waterFloor.CanCollide = v
end)

local function findMob(name)
	local folder = workspace:FindFirstChild("Enemies")
	local roots = folder and {folder, workspace} or {workspace}
	for _, r in ipairs(roots) do
		for _, m in ipairs(r:GetDescendants()) do
			if m:IsA("Model") and m.Name == name then
				local h = m:FindFirstChildOfClass("Humanoid")
				local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if h and hrp and h.Health > 0 then return m, h, hrp end
			end
		end
	end
end

local function stepFlat(root, goalXZ, step)
	local a = Vector3.new(root.Position.X, CFG.FlightY, root.Position.Z)
	local b = Vector3.new(goalXZ.X, CFG.FlightY, goalXZ.Z)
	local d = b - a
	local nextP = (d.Magnitude > step and d.Magnitude > 0.01) and (a + d.Unit * step) or b
	root.CFrame = CFrame.lookAt(nextP, b)
	return d.Magnitude
end

local angle, scanT = 0, 0
RunService.Heartbeat:Connect(function(rawDt)
	local dt = math.min(rawDt, 0.05)
	pcall(function()
		local char = lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 then return end

		if stateWater then
			waterFloor.CanCollide = true
			waterFloor.Position = Vector3.new(root.Position.X, CFG.WaterY - 0.5, root.Position.Z)
		else
			waterFloor.CanCollide = false
		end

		if not stateMob and not stateIsland then return end
		root.AssemblyLinearVelocity = Vector3.zero
		local step = CFG.Speed * dt

		if stateIsland then
			local dist = stepFlat(root, selIsland.pos, step)
			statusText = dist > 6 and string.format("DIST:%.0f", dist) or "ARRIVED"
			syncStatus()
			return
		end

		if targetMob then
			local th = targetMob:FindFirstChildOfClass("Humanoid")
			local tr = targetMob:FindFirstChild("HumanoidRootPart") or targetMob.PrimaryPart
			if not targetMob.Parent or not th or not tr or th.Health <= 0 then targetMob = nil end
		end

		scanT += dt
		if not targetMob and scanT >= 0.25 then
			scanT = 0
			targetMob = findMob(selMob.name)
			statusText = targetMob and "LOCKED" or "NO_MOB"
		end

		if targetMob then
			local th = targetMob:FindFirstChildOfClass("Humanoid")
			local tr = targetMob:FindFirstChild("HumanoidRootPart") or targetMob.PrimaryPart
			if th and th.Health > 0 and tr then
				local xz = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
				if xz.Magnitude > CFG.Radius + 8 then
					stepFlat(root, tr.Position, step)
					statusText = "FLYING"
				else
					angle += CFG.Spin * dt
					local want = tr.Position + Vector3.new(math.cos(angle) * CFG.Radius, CFG.Height, math.sin(angle) * CFG.Radius)
					local delta = want - root.Position
					local pos = (delta.Magnitude > step and delta.Magnitude > 0.01) and (root.Position + delta.Unit * step) or want
					root.CFrame = CFrame.lookAt(pos, tr.Position)
					statusText = string.format("HP:%d", math.floor(th.Health))
				end
			end
		end
		syncStatus()
	end)
end)

local openMenu = true
toggleCircle.MouseButton1Click:Connect(function()
	openMenu = not openMenu
	frame.Visible = openMenu
	if not openMenu then openKind, drop.Visible = nil, false end
end)

drag(toggleCircle, toggleCircle)
drag(title, frame)
sg.Destroying:Connect(function() waterFloor:Destroy() end)
