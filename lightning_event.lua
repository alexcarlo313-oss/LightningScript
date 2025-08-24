--// Lightning Event v1.0 by ChatGPT

-- Remote setup
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local LightningEvent = Instance.new("RemoteEvent", ReplicatedStorage)
LightningEvent.Name = "LightningStrikeEvent"

local TokenGacha = Instance.new("RemoteEvent", ReplicatedStorage)
TokenGacha.Name = "TokenGacha"

-- Leaderstats
Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player

	local tokens = Instance.new("IntValue")
	tokens.Name = "SummerTokens"
	tokens.Value = 0
	tokens.Parent = stats
end)

-- Efek Petir
local function spawnLightningEffect(position)
	local bolt = Instance.new("Part")
	bolt.Size = Vector3.new(0.2, 10, 0.2)
	bolt.Anchored = true
	bolt.CanCollide = false
	bolt.BrickColor = BrickColor.new("Institutional white")
	bolt.Material = Enum.Material.Neon
	bolt.CFrame = CFrame.new(position) * CFrame.new(0, 5, 0)
	bolt.Parent = workspace

	local zap = Instance.new("Sound", bolt)
	zap.SoundId = "rbxassetid://138186576"
	zap:Play()

	Debris:AddItem(bolt, 0.3)
end

-- Gacha Rewards
local rewardPool = {
	{name = "Fruit", chance = 0.1},
	{name = "Sword", chance = 0.25},
	{name = "Boost", chance = 0.65},
}

local function chooseReward()
	local rand = math.random()
	local cumulative = 0
	for _, reward in ipairs(rewardPool) do
		cumulative += reward.chance
		if rand <= cumulative then
			return reward.name
		end
	end
	return "Nothing"
end

-- Gacha
TokenGacha.OnServerEvent:Connect(function(player)
	local stats = player:FindFirstChild("leaderstats")
	if not stats then return end

	local tokens = stats:FindFirstChild("SummerTokens")
	if not tokens or tokens.Value < 50 then return end

	tokens.Value -= 50
	local reward = chooseReward()
	print(player.Name .. " got:", reward)
end)

-- Event Logic
local EVENT_DURATION = 600
local EVENT_INTERVAL = 3600
local TOKEN_PER_NPC = 25

local function triggerLightning()
	print("⚡ Lightning event started!")
	LightningEvent:FireAllClients(true)

	local targets = CollectionService:GetTagged("ThunderNPC")
	for _, npc in ipairs(targets) do
		if npc:FindFirstChild("HumanoidRootPart") then
			spawnLightningEffect(npc.HumanoidRootPart.Position)
		end
	end

	local connection
	connection = workspace.DescendantRemoving:Connect(function(desc)
		if desc:IsA("Model") and CollectionService:HasTag(desc, "ThunderNPC") then
			local humanoid = desc:FindFirstChild("Humanoid")
			if humanoid and humanoid.Health <= 0 then
				local creator = desc:FindFirstChild("creator")
				if creator and creator.Value then
					local player = creator.Value
					local stats = player:FindFirstChild("leaderstats")
					if stats and stats:FindFirstChild("SummerTokens") then
						stats.SummerTokens.Value += TOKEN_PER_NPC
					end
				end
			end
		end
	end)

	wait(EVENT_DURATION)
	connection:Disconnect()
	LightningEvent:FireAllClients(false)
	print("⚡ Lightning event ended!")
end

-- Scheduler
task.spawn(function()
	while true do
		triggerLightning()
		wait(EVENT_INTERVAL - EVENT_DURATION)
	end
end)
