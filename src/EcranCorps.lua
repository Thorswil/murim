-- Écran du joueur : poses et gestes, articulation par articulation. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
return function(S)
local player, Config, Style, PAPER, state, fx, make = S.player, S.Config, S.Style, S.PAPER, S.state, S.fx, S.make

------------------------------------------------------------------
-- Animation du corps, articulation par articulation
------------------------------------------------------------------
local posing = {} -- [Model] = technique en cours
local sitting = {} -- [Model] = 0 à 1
local holds = {} -- [Model] = garde ou escalade en cours
local relax, applyPose
do
local JOINT = {
	RS = "RightShoulder", RE = "RightElbow", RW = "RightWrist", LS = "LeftShoulder", LE = "LeftElbow", W = "Waist", N = "Neck",
	RH = "RightHip", RK = "RightKnee", LH = "LeftHip", LK = "LeftKnee", R = "Root",
}
local bodies = setmetatable({}, { __mode = "k" }) -- [Model] = articulations
local written = setmetatable({}, { __mode = "k" }) -- dernière valeur posée par nous

local function jointsOf(model)
	local found = bodies[model]
	if found and found.R and found.R.Parent then return found end
	found = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			for id, name in pairs(JOINT) do
				if d.Name == name then found[id] = d end
			end
		end
	end
	bodies[model] = found
	return found
end
function relax(model)
	for _, joint in pairs(jointsOf(model)) do
		if written[joint] == joint.Transform then joint.Transform = CFrame.identity end
		written[joint] = nil
	end
end
local LEGS = { RH = true, RK = true, LH = true, LK = true, R = true }
function applyPose(model, pose, weight, lift, upper)
	for id, joint in pairs(jointsOf(model)) do
		local v = pose[id]
		if not v or upper and LEGS[id] then continue end
		-- Une pose peut ne donner que les premiers angles : les autres valent 0
		local goal = CFrame.Angles(math.rad(v[1] or 0), math.rad(v[2] or 0), math.rad(v[3] or 0))
		if id == "R" then goal = CFrame.new(v[4] or 0, (v[5] or 0) + (lift or 0), v[6] or 0) * goal end
		-- Si aucune animation n'a bougé l'articulation depuis nous, on repart de zéro
		local from = joint.Transform
		if written[joint] == from then from = CFrame.identity end
		joint.Transform = from:Lerp(goal, weight)
		written[joint] = joint.Transform
	end
end
end
RunService.Stepped:Connect(function(_, dt)
	for model, p in pairs(posing) do
		local t = os.clock() - p.Start
		if t >= p.Built.Length or not model.Parent then
			posing[model] = nil
			relax(model)
		else
			local pose, weight = Style.Sample(p.Built, t)
			-- Frapper en courant : le buste frappe, les jambes continuent
			local root = p.Built.Swing and model:FindFirstChild("HumanoidRootPart")
			local v = root and root.AssemblyLinearVelocity
			applyPose(model, pose, weight, nil, v and v.X * v.X + v.Z * v.Z > 16)
		end
	end
	-- Garde et escalade
	for model, h in pairs(holds) do
		if not model.Parent then
			holds[model] = nil
		else
			local climb = model:GetAttribute("Grimpe")
			local goal = (climb or model:GetAttribute("Garde")) and 1 or 0
			h.k += math.clamp(goal - h.k, -dt * 7, dt * 12)
			if climb then
				local root = model:FindFirstChild("HumanoidRootPart")
				h.y = root and h.y + (root.Position - (h.last or root.Position)).Magnitude or h.y
				h.last = root and root.Position
				h.Pose = Style.Climb(math.sin(h.y * 0.9))
			elseif goal == 1 then
				h.Pose, h.last = Style.Guards[model:GetAttribute("Geste") or "Poing"] or Style.Guards.Poing, nil
			end
			if h.k <= 0 and goal == 0 then
				holds[model] = nil
				relax(model)
			elseif h.Pose and not posing[model] then
				applyPose(model, h.Pose, h.k)
			end
		end
	end
	for model, k in pairs(sitting) do
		if not model.Parent then
			sitting[model] = nil
		else
			local beaten = model:GetAttribute("Genou")
			local goal = (beaten or model:GetAttribute("Medite")) and 1 or 0
			k += math.clamp(goal - k, -dt * 4, dt * 2.5)
			sitting[model] = k
			if k > 0 then
				-- Respiration lente, le corps flotte un peu
				local breath = math.sin(os.clock() * 1.6)
				if beaten then
					-- Vaincu : un genou à terre, il reprend son souffle
					applyPose(model, Style.Kneel, k, breath * 0.04)
				else
					local pose = table.clone(Style.Meditation)
					pose.W = { breath * 2.5, 0, 0 }
					applyPose(model, pose, k, 0.25 + breath * 0.15)
				end
			elseif goal == 0 then
				sitting[model] = nil
				relax(model)
			end
		end
	end
end)

local meditation
function meditation(model)
	local old = model:FindFirstChild("AuraMeditation", true)
	if old then old:Destroy() end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not model:GetAttribute("Medite") or not root then return end
	sitting[model] = sitting[model] or 0
	local owner = Players:GetPlayerFromCharacter(model)
	local index = owner == player and state.Color or (owner and owner:GetAttribute("Couleur")) or 1
	local soul = Config.QiAttr[model:GetAttribute("Souffle") or ""] -- le Qi de la maison dont il porte l'art
	local color = soul and soul.Main or Config.Colors[index].Color
	local at = make("Attachment", { Name = "AuraMeditation", Position = Vector3.new(0, -2.4, 0) }, root)
	make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(color, soul and soul.Second or PAPER), LightEmission = 0.8,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(1.6, 2.6), Rate = 22, Speed = NumberRange.new(1.5, 3), SpreadAngle = Vector2.new(55, 55),
		Acceleration = Vector3.new(0, 1.5, 0), RotSpeed = NumberRange.new(-60, 60),
	}, at)
	make("PointLight", { Color = color, Range = 12, Brightness = 2 }, at)
	-- Cercles de Qi qui se resserrent
	task.spawn(function()
		local worn = model:GetAttribute("Souffle")
		while at.Parent and model:GetAttribute("Medite") do
			if model:GetAttribute("Souffle") ~= worn then return meditation(model) end -- il vient de changer de maison
			fx.ring(root.Position - Vector3.new(0, 2.7, 0), color, 9, 1.5, 1.8)
			if fx.breath then fx.breath(model, root) end
			task.wait(1.4)
		end
	end)
end

S.posing, S.sitting, S.holds, S.relax, S.applyPose, S.meditation = posing, sitting, holds, relax, applyPose, meditation
end
