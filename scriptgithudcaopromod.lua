-- StarterPlayer > StarterPlayerScripts > CaoProMod.lua
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local lp = Players.LocalPlayer
local function getGuiRoot()
	local ok, result = pcall(function()
		if gethui then
			return gethui()
		end
		return nil
	end)
	if ok and typeof(result) == "Instance" then
		return result
	end
	local playerGui = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 10)
	if playerGui then
		return playerGui
	end
	return CoreGui
end

local guiParent = getGuiRoot()

local NORMAL_MOBS = {
	{lv = 5, name = "Bandit"},
	{lv = 5, name = "Trainee"},
	{lv = 14, name = "Monkey"},
	{lv = 20, name = "Gorilla"},
	{lv = 35, name = "Pirate"},
	{lv = 45, name = "Brute"},
	{lv = 60, name = "Desert Bandit"},
	{lv = 75, name = "Desert Officer"},
	{lv = 90, name = "Snow Bandit"},
	{lv = 100, name = "Snowman"},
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
	{lv = 650, name = "Galley Captain"}
}

local BOSSES = {
	{lv = 25, name = "The Gorilla King"},
	{lv = 55, name = "Bobby"},
	{lv = 100, name = "The Saw"},
	{lv = 110, name = "Yeti"},
	{lv = 120, name = "Mob Leader"},
	{lv = 130, name = "Vice Admiral"},
	{lv = 200, name = "Saber Expert"},
	{lv = 220, name = "Warden"},
	{lv = 230, name = "Chief Warden"},
	{lv = 240, name = "Swan"},
	{lv = 350, name = "Magma Admiral"},
	{lv = 425, name = "Fishman Lord"},
	{lv = 500, name = "Wysper"},
	{lv = 575, name = "Thunder God"},
	{lv = 675, name = "Cyborg"}
}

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

local function sortByLevel(list)
	table.sort(list, function(a, b)
		if a.lv == b.lv then
			return a.name < b.name
		end
		return a.lv < b.lv
	end)
end

sortByLevel(NORMAL_MOBS)
sortByLevel(BOSSES)

local CFG = {Speed = 190, Radius = 5.5, Height = 4.5, Spin = 3.0, FlightY = 65, WaterY = 0, BusoCooldown = 0.8}

for _, container in ipairs({guiParent, lp:FindFirstChildOfClass("PlayerGui"), CoreGui}) do
	if typeof(container) == "Instance" then
		local existing = container:FindFirstChild("CaoProMod_Gui")
		if existing then
			existing:Destroy()
		end
	end
end

local oldFloor = workspace:FindFirstChild("CaoProMod_WaterFloor")
if oldFloor then
	oldFloor:Destroy()
end

local sg = Instance.new("ScreenGui")
sg.Name = "CaoProMod_Gui"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = guiParent

local connections = {}
local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
end

local function drag(handle, target)
	local active, startIn, startPos = false, nil, nil
	trackConn(handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			active, startIn, startPos = true, i.Position, target.Position
			local endedConn
			endedConn = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					active = false
					if endedConn then
						endedConn:Disconnect()
					end
				end
			end)
		end
	end))
	trackConn(UserInputService.InputChanged:Connect(function(i)
		if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
end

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
frame.Size = UDim2.fromOffset(410, 348)
frame.Position = UDim2.new(0.5, -205, 0.5, -174)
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

local stateMob, stateBoss, stateIsland, stateWater, stateBuso = false, false, false, false, false
local selMob, selBoss, selIsland = NORMAL_MOBS[1], BOSSES[1], ISLANDS[1]
local targetEntity, openKind, statusText = nil, nil, "SẴN SÀNG"

local waterFloor = Instance.new("Part")
waterFloor.Name = "CaoProMod_WaterFloor"
waterFloor.Size = Vector3.new(36, 1, 36)
waterFloor.Anchored = true
waterFloor.CanCollide = false
waterFloor.Transparency = 1
waterFloor.Parent = workspace

-- Quản lý trạng thái va chạm của nhân vật để bay xuyên tường an toàn và khôi phục khi tắt.
local savedCollide = {}
local noclipApplied = false

local function setCharacterNoclip(char, enabled)
	if enabled then
		if not char then
			return
		end
		noclipApplied = true
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				if savedCollide[part] == nil then
					savedCollide[part] = part.CanCollide
				end
				if part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	elseif noclipApplied then
		noclipApplied = false
		for part, origCollide in pairs(savedCollide) do
			if typeof(part) == "Instance" and part.Parent and part:IsA("BasePart") then
				part.CanCollide = origCollide
			end
		end
		table.clear(savedCollide)
	end
end

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 26)
statusLbl.Position = UDim2.fromOffset(10, 314)
statusLbl.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
statusLbl.Text = ""
statusLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
statusLbl.TextSize = 10
statusLbl.Font = Enum.Font.Gotham
statusLbl.Parent = frame
corner(statusLbl, 6)

local function getActiveSelectionLabel()
	if stateBoss then
		return string.format("Boss Lv.%d %s", selBoss.lv, selBoss.name)
	end
	if openKind == "BOSS" then
		return string.format("Boss Lv.%d %s", selBoss.lv, selBoss.name)
	end
	return string.format("Lv.%d %s", selMob.lv, selMob.name)
end

local function syncStatus()
	statusLbl.Text = string.format("%s | %s | %s", getActiveSelectionLabel(), selIsland.name, statusText)
end
syncStatus()

local drop = Instance.new("ScrollingFrame")
drop.Size = UDim2.fromOffset(195, 130)
drop.Position = UDim2.new(0.35, 0, 0, 74)
drop.BackgroundColor3 = Color3.fromRGB(26, 32, 44)
drop.ScrollBarThickness = 4
drop.Visible = false
drop.ZIndex = 20
drop.Parent = frame
corner(drop, 8)
local listLay = Instance.new("UIListLayout")
listLay.Padding = UDim.new(0, 2)
listLay.Parent = drop

local mobBtn, bossBtn, islBtn

local function makePill(parent, getter, setter)
	local trackBtn = Instance.new("TextButton")
	trackBtn.Size = UDim2.fromOffset(40, 18)
	trackBtn.Position = UDim2.new(1, -48, 0, 6)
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

	trackConn(trackBtn.MouseButton1Click:Connect(function()
		setter(not getter())
		refresh()
		syncStatus()
	end))
	return refresh
end

local function clearDropdownItems()
	for _, c in ipairs(drop:GetChildren()) do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
end

local function populateDropdown(items, yPos, onPick)
	clearDropdownItems()
	drop.Position = UDim2.new(0.35, 0, 0, yPos)
	drop.CanvasSize = UDim2.fromOffset(0, #items * 26)
	for _, item in ipairs(items) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -6, 0, 24)
		b.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
		b.Text = item.lv and string.format("Lv.%d - %s", item.lv, item.name) or item.name
		b.TextColor3 = Color3.fromRGB(241, 245, 249)
		b.TextSize = 10
		b.ZIndex = 21
		b.Parent = drop
		corner(b, 5)
		trackConn(b.MouseButton1Click:Connect(function()
			onPick(item)
			openKind, drop.Visible = nil, false
			syncStatus()
		end))
	end
end

local function toggleDropdown(kind)
	if openKind == kind then
		openKind, drop.Visible = nil, false
		return
	end
	openKind = kind
	if kind == "MOB" then
		populateDropdown(NORMAL_MOBS, 78, function(m)
			selMob, targetEntity, mobBtn.Text = m, nil, m.name .. " ▼"
		end)
	elseif kind == "BOSS" then
		populateDropdown(BOSSES, 134, function(b)
			selBoss, targetEntity, bossBtn.Text = b, nil, b.name .. " ▼"
		end)
	else
		populateDropdown(ISLANDS, 190, function(isl)
			selIsland, islBtn.Text = isl, isl.name .. " ▼"
		end)
	end
	drop.Visible = true
end

local function makeRow(y, labelText, viDescText)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -20, 0, 50)
	r.Position = UDim2.fromOffset(10, y)
	r.BackgroundColor3 = Color3.fromRGB(28, 35, 48)
	r.BorderSizePixel = 0
	r.Parent = frame
	corner(r, 6)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.35, 0, 0, 24)
	lbl.Position = UDim2.fromOffset(8, 3)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = r

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -16, 0, 18)
	subLbl.Position = UDim2.fromOffset(8, 29)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = "Dịch: " .. viDescText
	subLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
	subLbl.TextSize = 9.5
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.Parent = r

	return r
end

local function addSelectorControls(row, initialText, kind)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.37, -4, 0, 22)
	btn.Position = UDim2.new(0.35, 0, 0, 4)
	btn.BackgroundColor3 = Color3.fromRGB(35, 44, 60)
	btn.Text = initialText .. " ▼"
	btn.TextColor3 = Color3.fromRGB(241, 245, 249)
	btn.TextSize = 10
	btn.Parent = row
	corner(btn, 5)
	trackConn(btn.MouseButton1Click:Connect(function()
		toggleDropdown(kind)
	end))

	local chk = Instance.new("TextButton")
	chk.Size = UDim2.fromOffset(20, 20)
	chk.Position = UDim2.new(0.73, 2, 0, 5)
	chk.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
	chk.Text = "✓"
	chk.TextColor3 = Color3.fromRGB(18, 22, 30)
	chk.TextSize = 12
	chk.Font = Enum.Font.GothamBold
	chk.Parent = row
	corner(chk, 5)
	trackConn(chk.MouseButton1Click:Connect(function()
		openKind, drop.Visible = nil, false
	end))

	return btn
end

local mobRow = makeRow(32, "Farm Mob", "Tự động bay xuyên tường tới và đánh quái thường theo cấp độ đã chọn")
mobBtn = addSelectorControls(mobRow, selMob.name, "MOB")

local bossRow = makeRow(88, "Farm Boss", "Tự động tìm, bay xuyên tường tới và săn Boss chỉ định ở Sea 1")
bossBtn = addSelectorControls(bossRow, selBoss.name, "BOSS")

local islRow = makeRow(144, "Sea 1 Island", "Tự động bay xuyên tường thẳng đến hòn đảo đã chọn ở Sea 1")
islBtn = addSelectorControls(islRow, selIsland.name, "ISLAND")

local waterRow = makeRow(200, "Walk On Water", "Đi bộ trên mặt nước bằng sàn vô hình dưới chân")
local busoRow = makeRow(256, "Auto Buso", "Tự động bật Haki Vũ Trang khi nhân vật chưa kích hoạt")
local refreshMob, refreshBoss, refreshIsl

refreshMob = makePill(mobRow, function() return stateMob end, function(v)
	stateMob = v
	if v then
		stateBoss = false
		stateIsland = false
		refreshBoss()
		refreshIsl()
	end
	targetEntity = nil
	if not stateMob and not stateBoss and not stateIsland then
		setCharacterNoclip(lp.Character, false)
	end
	statusText = v and "ĐANG ĐÁNH QUÁI" or "ĐANG CHỜ"
end)

refreshBoss = makePill(bossRow, function() return stateBoss end, function(v)
	stateBoss = v
	if v then
		stateMob = false
		stateIsland = false
		refreshMob()
		refreshIsl()
	end
	targetEntity = nil
	if not stateMob and not stateBoss and not stateIsland then
		setCharacterNoclip(lp.Character, false)
	end
	statusText = v and "ĐANG SĂN BOSS" or "ĐANG CHỜ"
end)

refreshIsl = makePill(islRow, function() return stateIsland end, function(v)
	stateIsland = v
	if v then
		stateMob = false
		stateBoss = false
		refreshMob()
		refreshBoss()
	end
	if not stateMob and not stateBoss and not stateIsland then
		setCharacterNoclip(lp.Character, false)
	end
	statusText = v and "ĐANG BAY ĐẾN ĐẢO" or "ĐANG CHỜ"
end)

makePill(waterRow, function() return stateWater end, function(v)
	stateWater = v
	waterFloor.CanCollide = v
end)

local lastBusoTime = 0
local function isBusoActive(char)
	if not char then
		return false
	end
	if char:FindFirstChild("HasBuso") then
		return true
	end
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("BasePart") then
			for _, sub in ipairs(item:GetChildren()) do
				if sub:IsA("BasePart") or sub:IsA("MeshPart") or sub:IsA("SpecialMesh") or sub:IsA("Decal") then
					local n = sub.Name:lower()
					if n:find("buso") or n:find("haki") or n:find("armament") then
						return true
					end
				end
			end
		end
	end
	return false
end

local function triggerBusoOn(char)
	if not char or isBusoActive(char) then
		return
	end
	local commF = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
	if commF and commF:IsA("RemoteFunction") then
		pcall(function()
			commF:InvokeServer("Buso")
		end)
	end
end

makePill(busoRow, function() return stateBuso end, function(v)
	stateBuso = v
	lastBusoTime = 0
	if v and lp.Character then
		triggerBusoOn(lp.Character)
		lastBusoTime = os.clock()
	end
end)

trackConn(lp.CharacterAdded:Connect(function()
	noclipApplied = false
	table.clear(savedCollide)
end))

local function findEntity(name)
	local folder = workspace:FindFirstChild("Enemies")
	local roots = folder and {folder, workspace} or {workspace}
	for _, r in ipairs(roots) do
		for _, m in ipairs(r:GetDescendants()) do
			if m:IsA("Model") and m.Name == name then
				local h = m:FindFirstChildOfClass("Humanoid")
				local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if h and hrp and h.Health > 0 then
					return m, h, hrp
				end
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
trackConn(RunService.Heartbeat:Connect(function(rawDt)
	local dt = math.min(rawDt, 0.05)
	pcall(function()
		local char = lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 then
			setCharacterNoclip(nil, false)
			return
		end

		if stateWater then
			waterFloor.CanCollide = true
			waterFloor.Position = Vector3.new(root.Position.X, CFG.WaterY - 0.5, root.Position.Z)
		else
			waterFloor.CanCollide = false
		end

		if stateBuso then
			local now = os.clock()
			if now - lastBusoTime >= CFG.BusoCooldown then
				lastBusoTime = now
				if not isBusoActive(char) then
					triggerBusoOn(char)
				end
			end
		end

		local farmingTarget = (stateMob and selMob.name) or (stateBoss and selBoss.name) or nil
		if not farmingTarget and not stateIsland then
			setCharacterNoclip(char, false)
			return
		end

		setCharacterNoclip(char, true)
		root.AssemblyLinearVelocity = Vector3.zero
		local step = CFG.Speed * dt

		if stateIsland then
			local dist = stepFlat(root, selIsland.pos, step)
			statusText = dist > 6 and string.format("KHOẢNG CÁCH:%.0f", dist) or "ĐÃ TỚI ĐẢO"
			syncStatus()
			return
		end

		if targetEntity then
			local th = targetEntity:FindFirstChildOfClass("Humanoid")
			local tr = targetEntity:FindFirstChild("HumanoidRootPart") or targetEntity.PrimaryPart
			if targetEntity.Name ~= farmingTarget or not targetEntity.Parent or not th or not tr or th.Health <= 0 then
				targetEntity = nil
			end
		end

		scanT += dt
		if not targetEntity and scanT >= 0.25 then
			scanT = 0
			targetEntity = findEntity(farmingTarget)
			statusText = targetEntity and "ĐÃ KHÓA MỤC TIÊU" or "KHÔNG THẤY QUÁI"
		end

		if targetEntity then
			local th = targetEntity:FindFirstChildOfClass("Humanoid")
			local tr = targetEntity:FindFirstChild("HumanoidRootPart") or targetEntity.PrimaryPart
			if th and th.Health > 0 and tr then
				local xz = Vector3.new(tr.Position.X - root.Position.X, 0, tr.Position.Z - root.Position.Z)
				if xz.Magnitude > CFG.Radius + 8 then
					stepFlat(root, tr.Position, step)
					statusText = "ĐANG BAY"
				else
					angle += CFG.Spin * dt
					local want = tr.Position + Vector3.new(math.cos(angle) * CFG.Radius, CFG.Height, math.sin(angle) * CFG.Radius)
					local delta = want - root.Position
					local pos = (delta.Magnitude > step and delta.Magnitude > 0.01) and (root.Position + delta.Unit * step) or want
					root.CFrame = CFrame.lookAt(pos, tr.Position)
					statusText = string.format("MÁU:%d", math.floor(th.Health))
				end
			end
		end
		syncStatus()
	end)
end))

local openMenu = true
trackConn(toggleCircle.MouseButton1Click:Connect(function()
	openMenu = not openMenu
	frame.Visible = openMenu
	if not openMenu then
		openKind, drop.Visible = nil, false
	end
end))

drag(toggleCircle, toggleCircle)
drag(title, frame)

trackConn(sg.Destroying:Connect(function()
	setCharacterNoclip(nil, false)
	for _, conn in ipairs(connections) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	if waterFloor and waterFloor.Parent then
		waterFloor:Dest
