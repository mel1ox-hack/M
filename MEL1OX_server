
-- MEL1OX COMBAT V1
-- Server-authoritative combat

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remote = Instance.new("RemoteEvent")
Remote.Name = "MEL1OX_Remote"
Remote.Parent = ReplicatedStorage

local DAMAGE = 20
local MAX_RANGE = 35
local COOLDOWN = 0.3

local lastAttack = {}

Remote.OnServerEvent:Connect(function(player, action, requestedRange)
	if action ~= "Attack" then return end

	local now = os.clock()
	if lastAttack[player] and now - lastAttack[player] < COOLDOWN then
		return
	end
	lastAttack[player] = now

	local character = player.Character
	if not character then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end

	local range = math.clamp(
		tonumber(requestedRange) or 10,
		5,
		MAX_RANGE
	)

	local nearestTarget
	local nearestDistance = range

	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= player and target.Character then
			local targetRoot =
				target.Character:FindFirstChild("HumanoidRootPart")

			local targetHumanoid =
				target.Character:FindFirstChildOfClass("Humanoid")

			if targetRoot and targetHumanoid
				and targetHumanoid.Health > 0 then

				local distance =
					(root.Position - targetRoot.Position).Magnitude

				if distance <= nearestDistance then
					nearestDistance = distance
					nearestTarget = targetHumanoid
				end
			end
		end
	end

	if nearestTarget then
		nearestTarget:TakeDamage(DAMAGE)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastAttack[player] = nil
end)
