-- Define spawner
local spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Item%20Spawner/V1/Source.lua"))()

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local player = Players.LocalPlayer
local mouse = player:GetMouse()

local CONFIG = {
	AssetId = 57230852,
	BoostWalkSpeed = 24,
	JumpImpulse = 55,
	Duration = 15,
	SparkleColor = Color3.fromRGB(102, 153, 0),
	CursorNormal = "rbxasset://textures\\GunCursor.png",
	CursorWait = "rbxasset://textures\\GunWaitCursor.png",
}

local active = false
local jumpConn

local function playSound(soundId, volume)
	local s = Instance.new("Sound")
	s.SoundId = soundId
	s.Volume = volume
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
end

local function applyJumpBoost(root)
	local bv = Instance.new("BodyVelocity")
	bv.Name = "BugJuiceBV"
	bv.MaxForce = Vector3.new(0, 1e5, 0)
	bv.P = 10000
	bv.Velocity = Vector3.new(0, CONFIG.JumpImpulse, 0)
	bv.Parent = root
	task.delay(0.25, function()
		if bv and bv.Parent then
			bv:Destroy()
		end
	end)
end

-- Create item
local tool = LoadCustomInstance("https://github.com/RegularVynixu/Utilities/blob/main/Doors/Item%20Spawner/Assets/Template%20Item.rbxm?raw=true")
tool.TextureId = LoadCustomAsset("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Item%20Spawner/Assets/Template_Item.png")

local item = spawner.Create({
	Item = {
		Name = "Bug Juice",
		Asset = tool,
		DestroyOnPickup = true,
		PickupOnTouch = true
	},
	Prompt = {
		Range = 7,
		Duration = 0,
		LineOfSight = false
	},
	Locations = {
		Dresser = { Enabled = true, Offset = CFrame.new() },
		Drawer = { Enabled = true, Offset = CFrame.new() },
		Table = { Enabled = true, Offset = CFrame.new() },
		Chest = { Enabled = true, Offset = CFrame.new() },
		Bed = { Enabled = true, Offset = CFrame.new() },
		Floor = { Enabled = true, Offset = CFrame.new() },
		Fireplace = { Enabled = true, Offset = CFrame.new() },
		Doorframe = { Enabled = true, Offset = CFrame.new() },
		Wall = { Enabled = true, Offset = CFrame.new() }
	}
})

-- Callbacks
item:SetCallback("OnEquipped", function()
	if mouse then
		mouse.Icon = active and CONFIG.CursorWait or CONFIG.CursorNormal
	end
end)

item:SetCallback("OnUnequipped", function()
	if mouse then
		mouse.Icon = ""
	end
end)

item:SetCallback("OnActivated", function()
	if active then return end
	local char = player.Character
	if not char then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
	local head = char:FindFirstChild("Head")
	if not hum or not root then return end

	active = true
	local origSpeed = hum.WalkSpeed
	hum.WalkSpeed = CONFIG.BoostWalkSpeed

	local sparkles
	if head then
		sparkles = Instance.new("Sparkles")
		sparkles.Color = CONFIG.SparkleColor
		sparkles.Parent = head
	end

	local handle = tool and tool:FindFirstChild("Handle")
	local juiceSound = handle and handle:FindFirstChild("JuiceSound")
	if juiceSound and juiceSound:IsA("Sound") then
		juiceSound:Play()
	else
		playSound("rbxassetid://" .. tostring(CONFIG.AssetId), 0.5)
	end

	if handle and handle:IsA("BasePart") then
		handle.Transparency = 1
	end

	if jumpConn then jumpConn:Disconnect() jumpConn = nil end
	jumpConn = hum.Jumping:Connect(function()
		if not active then return end
		local c = player.Character
		local r = c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso"))
		if r then
			applyJumpBoost(r)
		end
	end)

	if mouse then mouse.Icon = CONFIG.CursorWait end
	task.wait(CONFIG.Duration)

	active = false
	if jumpConn then jumpConn:Disconnect() jumpConn = nil end
	if sparkles then sparkles:Destroy() end
	if handle and handle:IsA("BasePart") then handle.Transparency = 0 end
	if hum and hum.Parent then hum.WalkSpeed = origSpeed end
	if mouse then mouse.Icon = CONFIG.CursorNormal end
end)

-- Spawn item
local currentRoomIndex = player:GetAttribute("CurrentRoom")
item:Spawn(currentRoomIndex)
