local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local CONFIG = {
	Name = "Bug Juice",
	TextureId = "rbxassetid://57220785",
	Grip = CFrame.new(0, -0.25, -0.15) * CFrame.Angles(math.rad(-12), math.rad(20), math.rad(8)),
	MeshId = "http://www.roblox.com/asset/?id=57219451",
	MeshTextureId = "http://www.roblox.com/asset/?id=57219520",
	MeshScale = Vector3.new(1, 1, 1.5),
	SoundId = "http://www.roblox.com/asset/?id=57222314",
	AnimId = "http://www.roblox.com/Asset?ID=57224942",
	WalkSpeed = 24,
	JumpVelocity = 20,
	Duration = 15,
	SparklesColor = Color3.fromRGB(102, 153, 0),
	CursorNormal = "rbxasset://textures\\GunCursor.png",
	CursorWait = "rbxasset://textures\\GunWaitCursor.png",
}

local function setCursor(tool, equipped)
	if not mouse then return end
	if not equipped then
		mouse.Icon = ""
		return
	end
	mouse.Icon = tool.Enabled and CONFIG.CursorNormal or CONFIG.CursorWait
end

local function buildTool()
	local tool = Instance.new("Tool")
	tool.Name = CONFIG.Name
	tool.TextureId = CONFIG.TextureId
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.Enabled = true
	tool.Grip = CONFIG.Grip

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.8, 1.6, 0.8)
	handle.CanCollide = false
	handle.Parent = tool

	local mesh = Instance.new("SpecialMesh")
	mesh.Name = "Mesh"
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = CONFIG.MeshId
	mesh.TextureId = CONFIG.MeshTextureId
	mesh.Scale = CONFIG.MeshScale
	mesh.Parent = handle

	local juiceSound = Instance.new("Sound")
	juiceSound.Name = "JuiceSound"
	juiceSound.SoundId = CONFIG.SoundId
	juiceSound.Looped = false
	juiceSound.RollOffMinDistance = 10
	juiceSound.RollOffMaxDistance = 10000
	juiceSound.Volume = 0.7
	juiceSound.Parent = handle

	local juiceAnim = Instance.new("Animation")
	juiceAnim.Name = "JuiceAnim"
	juiceAnim.AnimationId = CONFIG.AnimId
	juiceAnim.Parent = tool

	return tool, handle, juiceSound, juiceAnim
end

local function equipBugJuice()
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return end

	local oldBp = backpack:FindFirstChild(CONFIG.Name)
	if oldBp then oldBp:Destroy() end
	if player.Character then
		local oldChar = player.Character:FindFirstChild(CONFIG.Name)
		if oldChar then oldChar:Destroy() end
	end

	local tool, handle, juiceSound, juiceAnim = buildTool()

	local equipped = false
	local active = false
	local jumpConn
	local sparkles
	local animTrack
	local fallbackSound

	local function stopAnim()
		if animTrack then
			pcall(function() animTrack:Stop() end)
			animTrack = nil
		end
	end

	tool.Equipped:Connect(function()
		equipped = true
		setCursor(tool, true)
	end)

	tool.Unequipped:Connect(function()
		equipped = false
		setCursor(tool, false)
		stopAnim()
		pcall(function() juiceSound:Stop() end)
		if fallbackSound then fallbackSound:Destroy() fallbackSound = nil end
		if jumpConn then jumpConn:Disconnect() jumpConn = nil end
	end)

	tool:GetPropertyChangedSignal("Enabled"):Connect(function()
		if equipped then setCursor(tool, true) end
	end)

	tool.Activated:Connect(function()
		if not tool.Enabled or active then return end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local head = char and char:FindFirstChild("Head")
		local torso = char and (char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart"))
		if not hum then return end

		active = true
		tool.Enabled = false
		setCursor(tool, equipped)

		local soundOk = pcall(function() juiceSound:Play() end)
		if not soundOk then
			fallbackSound = Instance.new("Sound")
			fallbackSound.SoundId = CONFIG.SoundId
			fallbackSound.Volume = 0.7
			fallbackSound.Parent = SoundService
			fallbackSound:Play()
		end

		local animator = hum:FindFirstChildOfClass("Animator")
		stopAnim()
		local ok, track = pcall(function()
			return animator and animator:LoadAnimation(juiceAnim) or hum:LoadAnimation(juiceAnim)
		end)
		if ok and track then
			animTrack = track
			pcall(function() animTrack:Play() end)
		end

		if head then
			sparkles = Instance.new("Sparkles")
			sparkles.Color = CONFIG.SparklesColor
			sparkles.Parent = head
		end

		local origSpeed = hum.WalkSpeed
		hum.WalkSpeed = CONFIG.WalkSpeed

		if jumpConn then jumpConn:Disconnect() jumpConn = nil end
		jumpConn = hum.Jumping:Connect(function()
			if not active or not torso then return end
			local bv = Instance.new("BodyVelocity")
			bv.Name = "BootsBV"
			bv.MaxForce = Vector3.new(0, 10000, 0)
			bv.P = 10000
			bv.Velocity = Vector3.new(0, CONFIG.JumpVelocity, 0)
			bv.Parent = torso
			task.delay(0.5, function()
				if bv and bv.Parent then bv:Destroy() end
			end)
		end)

		task.wait(0.5)
		handle.Transparency = 1

		task.wait(CONFIG.Duration)

		active = false
		if jumpConn then jumpConn:Disconnect() jumpConn = nil end
		if sparkles then sparkles:Destroy() sparkles = nil end
		if fallbackSound then fallbackSound:Destroy() fallbackSound = nil end
		stopAnim()
		handle.Transparency = 0
		if hum and hum.Parent then hum.WalkSpeed = origSpeed end
		tool.Enabled = true
		setCursor(tool, equipped)
	end)

	tool.Parent = backpack
end

equipBugJuice()
player.CharacterAdded:Connect(function()
	task.wait(1)
	equipBugJuice()
end)
