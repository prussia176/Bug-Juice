local p = game:GetService("Players").LocalPlayer
local s = game:GetService("SoundService")
local bp = p:WaitForChild("Backpack")

local MODEL_ID = "rbxassetid://117073034480449"
local SOUND_ID = "rbxassetid://74302138437561"
local TEXTURE_ID = "http://www.roblox.com/asset/?id=57219520"
local ANIM_ID = "http://www.roblox.com/asset/?id=57219451"

local ok, objs = pcall(function()
	return game:GetObjects(MODEL_ID)
end)

local t
local h

if ok and objs and #objs > 0 then
	local obj = objs[1]
	if obj:IsA("Tool") then
		t = obj
		h = t:FindFirstChild("Handle") or t:FindFirstChildWhichIsA("BasePart", true)
	else
		t = Instance.new("Tool")
		t.RequiresHandle = true
		obj.Parent = t
		h = obj:IsA("BasePart") and obj or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
		if h and h.Name ~= "Handle" then
			h.Name = "Handle"
		end
	end
end

if not t then
	t = Instance.new("Tool")
	t.RequiresHandle = true
end

if not h then
	h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = Vector3.new(0.6, 1.2, 0.6)
	h.Color = Color3.fromRGB(102, 153, 0)
	h.Material = Enum.Material.Glass
	h.Parent = t
end

t.Name = "Bug Juice"
t.TextureId = TEXTURE_ID

local animObj = Instance.new("Animation")
animObj.Name = "JuiceAnim"
animObj.AnimationId = ANIM_ID
animObj.Parent = t

local on = false
local jConn
local track

local function stopAnim()
	if track then
		pcall(function() track:Stop() end)
		track = nil
	end
end

t.Unequipped:Connect(function()
	stopAnim()
	if jConn then jConn:Disconnect() jConn = nil end
end)

t.Activated:Connect(function()
	if on then return end
	local c = p.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	local head = c and c:FindFirstChild("Head")
	if not hum then return end

	on = true
	local sp = hum.WalkSpeed
	hum.WalkSpeed = 24

	local animator = hum:FindFirstChildOfClass("Animator")
	stopAnim()
	local loadOk, loaded = pcall(function()
		return animator and animator:LoadAnimation(animObj) or hum:LoadAnimation(animObj)
	end)
	if loadOk and loaded then
		track = loaded
		pcall(function() track:Play() end)
	end

	local fx = head and Instance.new("Sparkles", head)
	if fx then fx.Color = Color3.fromRGB(102, 153, 0) end

	local snd = Instance.new("Sound", s)
	snd.SoundId = SOUND_ID
	snd.Volume = 0.7
	snd:Play()

	jConn = hum.Jumping:Connect(function()
		if not on then return end
		local root = p.Character and (p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso"))
		if not root then return end
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(0, 1e5, 0)
		bv.Velocity = Vector3.new(0, 50, 0)
		bv.Parent = root
		task.delay(0.2, function() if bv.Parent then bv:Destroy() end end)
	end)

	for _, part in ipairs(t:GetDescendants()) do
		if part:IsA("BasePart") then part.Transparency = 1 end
	end

	task.wait(15)

	stopAnim()
	if jConn then jConn:Disconnect() jConn = nil end
	if fx then fx:Destroy() end
	snd:Destroy()
	if hum and hum.Parent then hum.WalkSpeed = sp end
	for _, part in ipairs(t:GetDescendants()) do
		if part:IsA("BasePart") then part.Transparency = 0 end
	end
	on = false
end)

t.Parent = bp

-- Spawn item
local currentRoomIndex = player:GetAttribute("CurrentRoom")
item:Spawn(currentRoomIndex)
