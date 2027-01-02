-- Écran du joueur : nom des lieux, pas léger, rangement de l'arme, forge en scène, carte et sons. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
return function(S)
local player, folder, Config, actionEvent, workshop, arena, camera, INK, PAPER = S.player, S.folder, S.Config, S.actionEvent, S.workshop, S.arena, S.camera, S.INK, S.PAPER
local RED, state, flag, duel, fx, ACTIONS, make, round, stroke = S.RED, S.state, S.flag, S.duel, S.fx, S.ACTIONS, S.make, S.round, S.stroke
local label, button, gui, myRoot, tell, setPanel, beacon, beaconGui, beaconText = S.label, S.button, S.gui, S.myRoot, S.tell, S.setPanel, S.beacon, S.beaconGui, S.beaconText
local corner = S.corner
local posing, relax, applyPose, fxFolder, fxPart, near = S.posing, S.relax, S.applyPose, S.fxFolder, S.fxPart, S.near

------------------------------------------------------------------
-- Voyager : nom des lieux et pas légers
------------------------------------------------------------------
local placeName = label({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 240), Size = UDim2.new(0.8, 0, 0, 50), Text = "", TextSize = 40, Font = Enum.Font.GothamBlack,
	TextXAlignment = Enum.TextXAlignment.Center, TextStrokeColor3 = INK, TextTransparency = 1, TextStrokeTransparency = 1,
}, gui)
local placeSub = label({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 290), Size = UDim2.new(0.8, 0, 0, 24), Text = "", TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Center, TextStrokeColor3 = INK, TextTransparency = 1, TextStrokeTransparency = 1,
}, gui)
S.onSize(function(small)
	placeName.Position, placeName.TextSize = UDim2.new(0.5, 0, 0, small and 140 or 240), small and 28 or 40
	placeSub.Position, placeSub.TextSize = UDim2.new(0.5, 0, 0, small and 178 or 290), small and 14 or 17
end)
local function announce(name, sub)
	placeName.Text, placeSub.Text = name, sub
	for _, l in ipairs({ placeName, placeSub }) do
		l.TextTransparency, l.TextStrokeTransparency = 0, 0.1
		TweenService:Create(l, TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 1.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end
end
fx.announce = announce
local function whereAmI(pos)
	local hqs = arena:FindFirstChild("Sieges")
	for _, hq in ipairs(hqs and hqs:GetChildren() or {}) do
		local x, z = hq:GetAttribute("X"), hq:GetAttribute("Z")
		if x and z and Vector3.new(pos.X - x, 0, pos.Z - z).Magnitude < 75 then return hq:GetAttribute("Secte") or "Secte", "Territoire de secte" end
	end
	for _, place in ipairs(Config.Places) do
		if Vector3.new(pos.X - place.X, 0, pos.Z - place.Z).Magnitude < place.R then return place.Name, place.Sub end
	end
	return nil, nil
end
task.spawn(function()
	local last
	while true do
		task.wait(0.4)
		local root = myRoot()
		if root then
			local name, sub = whereAmI(root.Position)
			if name and name ~= last then announce(name, sub) end
			last = name or last
			if beacon.Parent then
				local d = (beacon.Position - root.Position).Magnitude
				beaconText.Text = "QG · " .. math.floor(d) .. " m"
				beaconGui.Enabled = d > 110
			end
		end
	end
end)

-- Pas léger (qinggong) : tant que la touche est tenue. Plus on a de Qi, plus on file.
do
	local lastHealth, calm, asked, jumps = 0, 0, 0, {}
	RunService.Heartbeat:Connect(function(dt)
		local root, hum = myRoot()
		if not root then return end
		if hum.Health < lastHealth then calm = 0 end
		lastHealth = hum.Health
		calm += dt
		local model = player.Character
		local on = model:GetAttribute("Leger") == true
		local wish = flag.light and calm > 1.5 and hum.MoveDirection.Magnitude > 0.1 and not flag.panel and not flag.placing and not flag.guard
		if wish ~= on and os.clock() > asked then
			asked = os.clock() + 0.25
			actionEvent:FireServer("light", wish)
		end
		local fast = wish and on
		local speedMult = state.Speed or 1 -- reçu en privé : un attribut public trahirait le royaume
		local goal = (fast and Config.LightSpeed(player:GetAttribute("Qi") or 0, player:GetAttribute("QiMax") or Config.MaxQi) or Config.WalkSpeed) * speedMult
		if fast then goal *= state.Rush or 1 end
		if os.clock() < (duel.Until or 0) then goal *= Config.SwingSpeed end -- on frappe sans s'arrêter
		if (model:GetAttribute("Ralenti") or 0) > Workspace:GetServerTimeNow() then goal *= 0.55 end
		if math.abs(hum.WalkSpeed - goal) > 0.05 then hum.WalkSpeed = goal > hum.WalkSpeed and math.min(goal, hum.WalkSpeed + dt * 45) or math.max(goal, hum.WalkSpeed - dt * 90) end
		-- Des bonds plus longs aussi
		local base = jumps[hum]
		if not base then
			jumps = { [hum] = { hum.JumpPower, hum.JumpHeight } }
			base = jumps[hum]
		end
		local boost = fast and (player:GetAttribute("Qi") or 0) > 0
		local high = state.Jump or 1 -- le royaume donne la hauteur ; la puissance en est la racine
		hum.JumpPower, hum.JumpHeight = base[1] * (boost and 1.3 or 1) * math.sqrt(high), base[2] * (boost and 1.65 or 1) * high
	end)
	-- Tout le monde voit le souffle sous les pieds, et la course bras en arrière
	local nextPuff, leaning = 0, {}
	-- La couleur de son Qi : sa maison, sinon celle qu'il a choisie
	local function qiOf(other, model)
		if other == player then return Config.QiColor(state) end
		local soul = Config.QiAttr[model:GetAttribute("Souffle") or ""]
		return soul and soul.Main or Config.Colors[other:GetAttribute("Couleur") or 1].Color
	end
	-- La traînée de la course : un ruban de Qi dans le dos, qui s'éteint avec elle
	local trails = setmetatable({}, { __mode = "k" }) -- [corps] = ruban
	local function streak(model, body, color)
		local t = trails[model]
		if not t or t.Parent ~= body then
			local a = make("Attachment", { Position = Vector3.new(0, 0.9, 0.5) }, body)
			local b = make("Attachment", { Position = Vector3.new(0, -1.1, 0.5) }, body)
			t = make("Trail", {
				Name = "TraineeQi", Attachment0 = a, Attachment1 = b, LightEmission = 0.5, Lifetime = 0.45, MinLength = 0.1, FaceCamera = true,
				Transparency = NumberSequence.new(0.45, 1), WidthScale = NumberSequence.new(1, 0.15),
			}, body)
			trails[model] = t
		end
		if t:GetAttribute("Teinte") ~= color then
			t:SetAttribute("Teinte", color)
			t.Color = ColorSequence.new(color)
		end
		if not t.Enabled then t.Enabled = true end
	end
	RunService.Stepped:Connect(function()
		local puff = os.clock() > nextPuff
		if puff then nextPuff = os.clock() + 0.28 end
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other.Character
			local body = model and model:FindFirstChild("HumanoidRootPart")
			if body and model:GetAttribute("Leger") and body.AssemblyLinearVelocity.Magnitude > 18 and near(body.Position) then
				leaning[model] = true
				if not posing[model] then applyPose(model, { W = { -16 }, N = { 14 }, RS = { -46, 0, 14 }, RE = { 14 }, LS = { -46, 0, -14 }, LE = { 14 } }, 0.85) end
				local color = qiOf(other, model)
				streak(model, body, color)
				if puff then fx.ring(body.Position - Vector3.new(0, 2.7, 0), color, 0.6, 3.6, 0.35) end
			elseif model and leaning[model] then
				leaning[model] = nil
				relax(model)
				if trails[model] then trails[model].Enabled = false end
			end
		end
	end)
	-- Ranger son arme : à la hanche ou derrière l'épaule. Dégainer : un éclair.
	local stance, moves = {}, {}
	RunService.Stepped:Connect(function()
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other.Character
			if model then
				local kind = model:GetAttribute("Range") or false
				if stance[model] ~= nil and stance[model] ~= kind then
					moves[model] = { At = os.clock(), Kind = kind or stance[model], Time = kind and 0.75 or 0.22 }
					local head = model:FindFirstChild("Head")
					if head then
						local s = make("Sound", { SoundId = "rbxasset://sounds/unsheath.wav", PlaybackSpeed = kind and 0.8 or 1.25, Volume = 0.35, RollOffMaxDistance = 60 }, head)
						s:Play()
						Debris:AddItem(s, 3)
					end
				end
				stance[model] = kind
			end
		end
		for model, move in pairs(moves) do
			local u = (os.clock() - move.At) / move.Time
			if u >= 1 or not model.Parent or posing[model] or model:GetAttribute("Forge") then
				moves[model] = nil
				if model.Parent and not posing[model] then relax(model) end
			else
				local k = math.sin(math.pi * u)
				applyPose(model, move.Kind == "Dos" and { RS = { 172, 0, -14 }, RE = { 96 }, W = { 4, 14 }, N = { -6, -10 } }
					or { RS = { 46, 0, -64 }, RE = { 62 }, LS = { 14, 0, -10 }, LE = { 58 }, W = { -4, 22 }, N = { -14, 20 } }, k)
			end
		end
		for model in pairs(stance) do if not model.Parent then stance[model] = nil end end
	end)
	-- En première personne, Roblox cache tout le corps : on garde l'arme et l'avant-bras
	RunService:BindToRenderStep("MurimArme", Enum.RenderPriority.Camera.Value + 2, function()
		local model = player.Character
		local head = model and model:FindFirstChild("Head")
		if not head or (camera.CFrame.Position - head.Position).Magnitude > 1.6 then return end
		local arm = not model:GetAttribute("Range") and model:FindFirstChild("ArmeMurim") or nil
		for _, q in ipairs(arm and arm:GetChildren() or {}) do if q:IsA("BasePart") then q.LocalTransparencyModifier = 0 end end
		for _, n in ipairs({ "RightHand", "RightLowerArm" }) do
			local q = arm and model:FindFirstChild(n)
			if q then q.LocalTransparencyModifier = 0 end
		end
	end)
@@SMITHY@@
@@WORLD@@
end
end
