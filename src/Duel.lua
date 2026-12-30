--!nocheck
-- Duel, côté joueur : gestes propres à l'arme, parade et esquive parfaites, posture, verrouillage de cible.
-- Rien ne se décide ici : le serveur juge les coups, cet écran les montre.
local RunService, Players, Workspace, UserInputService = game:GetService("RunService"), game:GetService("Players"), game:GetService("Workspace"), game:GetService("UserInputService")
local TweenService, Lighting, Debris = game:GetService("TweenService"), game:GetService("Lighting"), game:GetService("Debris")
local Config = require(script.Parent:WaitForChild("Config"))
local Style = require(script.Parent:WaitForChild("Style"))
local LOCK, KEEP, NEXT = 45, 60, 30 -- portée pour verrouiller, pour garder, pour passer au suivant

-- Choisit la cible la plus au centre du regard, la plus proche à égalité. list : { { Root, ... } }
local function choose(list, from, look, range)
	local best, score = nil, math.huge
	for _, root in ipairs(list) do
		local to = root.Position - from
		local far = to.Magnitude
		if far <= range and far > 0.1 then
			local side = 1 - (to.X * look.X + to.Z * look.Z) / math.max(0.1, math.sqrt(to.X * to.X + to.Z * to.Z)) -- 0 devant, 2 derrière
			local s = far + side * 30
			if s < score then best, score = root, s end
		end
	end
	return best
end

return { Choose = choose, Start = function(ctx, duel)
	local fx, make, player, posing = ctx.fx, ctx.make, ctx.player, ctx.posing
	local INK, WHITE, RED, GOLD = Color3.fromRGB(16, 14, 18), Color3.fromRGB(250, 246, 236), Color3.fromRGB(225, 60, 45), Color3.fromRGB(255, 205, 90)
	local function cam() return Workspace.CurrentCamera end
	local function living(root)
		local hum = root and root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
		if root and root.Parent and not hum then return root:GetAttribute("Habitant") == true end -- un habitant : un corps sans Humanoid
		return hum ~= nil and hum.Health > 0
	end

	------------------------------------------------------------------
	-- Attitude : arme en main, chacun se tient à sa façon
	------------------------------------------------------------------
	local stance, hot = {}, {} -- [Model] = poids de l'attitude ; [Model] = dernier geste de combat
	local function weaponOf(model) return model:GetAttribute("Geste") or "Poing" end
	local function rest(model) return (stance[model] or 0) > 0.6 and Style.Full(Style.Stances[weaponOf(model)]) or nil end
	function fx.swing(d)
		local model = d.Model
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if not root or not ctx.near(root.Position) then return end
		hot[model] = os.clock()
		local now, before = os.clock(), posing[model]
		local calm = rest(model)
		local from = before and before.Built.Swing and Style.Sample(before.Built, now - before.Start) or calm
		posing[model] = { Start = now, Built = Style.Swing(weaponOf(model), d.Heavy, d.N, d.Wind, d.Rest, from, calm) }
		if model == player.Character then duel.Until = now + d.Wind + d.Rest * 0.6 end
	end
	local function pose(model, dt)
		local root = model:FindFirstChild("HumanoidRootPart")
		if not root or not ctx.near(root.Position) then
			stance[model] = nil
			return
		end
		local weapon = weaponOf(model)
		if model:GetAttribute("Garde") then hot[model] = os.clock() end
		local want = not model:GetAttribute("Range") and not model:GetAttribute("Leger") and not model:GetAttribute("Grimpe") and not model:GetAttribute("Medite")
			and not model:GetAttribute("Genou") and not model:GetAttribute("Forge") and model:GetAttribute("Vol") ~= "Epee" and not model:GetAttribute("Haltere") and not model:GetAttribute("Bain") and (weapon ~= "Poing" or os.clock() - (hot[model] or -99) < 6)
		local k = stance[model]
		if not k then
			if not want then return end
			k = -1 -- on laisse d'abord finir le geste de dégainer
		end
		k = math.clamp(k + (want and dt * 4 or -dt * 6), -1, 1)
		if k <= 0 and not want then
			stance[model] = nil
			if not posing[model] and not ctx.busy(model) then ctx.relax(model) end
			return
		end
		stance[model] = k
		if k > 0 and not posing[model] and not ctx.busy(model) then
			local breath = math.sin(os.clock() * 2 + root.Position.X) * 1.6
			local base = Style.Stances[weapon] or Style.Stances.Poing
			local p = table.clone(base)
			p.W = { (base.W[1] or 0) + breath, base.W[2] }
			ctx.applyPose(model, p, k * 0.92)
		end
	end

	------------------------------------------------------------------
	-- Défenses parfaites et garde brisée
	------------------------------------------------------------------
	local slow = {} -- [Model] = fin du ralenti
	local grade = make("ColorCorrectionEffect", { Name = "DuelMurim", Enabled = false }, Lighting)
	local flashId = 0
	local function flash(saturation, contrast, tint, seconds, fov)
		flashId += 1
		local id = flashId
		grade.Enabled, grade.Saturation, grade.Contrast, grade.TintColor = true, saturation, contrast, tint
		TweenService:Create(grade, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Saturation = 0, Contrast = 0, TintColor = Color3.new(1, 1, 1) }):Play()
		task.delay(seconds + 0.05, function() if flashId == id then grade.Enabled = false end end)
		cam().FieldOfView = fov
		TweenService:Create(cam(), TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { FieldOfView = 70 }):Play()
	end
	local function sound(pos, id, speed, volume)
		local at = ctx.fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Position = pos })
		make("Sound", { SoundId = "rbxasset://sounds/" .. id, PlaybackSpeed = speed, Volume = volume, RollOffMaxDistance = 90 }, at):Play()
		Debris:AddItem(at, 2.5)
	end
	function fx.perfect(d)
		if not ctx.near(d.Pos) then return end
		local mine = player.Character ~= nil and (d.By == player.Character or d.On == player.Character)
		local good = d.By == player.Character
		if d.Kind == "Brise" then
			sound(d.Pos, "unsheath.wav", 0.45, 1)
			for i = 1, 10 do
				local a = i * 0.63
				local dir = Vector3.new(math.cos(a), 0.3 + (i % 3) * 0.35, math.sin(a))
				local shard = ctx.fxPart({ Size = Vector3.new(0.16, 0.5, 0.9), CFrame = CFrame.lookAt(d.Pos, d.Pos + dir), Color = i % 2 == 0 and RED or GOLD })
				ctx.fade(shard, 0.45, { CFrame = CFrame.lookAt(d.Pos + dir * 6, d.Pos + dir * 9) })
			end
			fx.ring(d.Pos - Vector3.new(0, 2.6, 0), RED, 1, 13, 0.4)
			if mine and fx.shake then fx.shake(1) end
			return
		end
		-- Court ralenti : les deux corps se figent presque, le temps de lire l'ouverture
		local stop = os.clock() + (d.Kind == "Parade" and 0.4 or 0.3)
		for _, model in ipairs({ d.By, d.On }) do slow[model] = stop end
		if d.Kind == "Parade" then
			fx.ring(d.Pos, GOLD, 0.6, 9, 0.35)
			sound(d.Pos, "unsheath.wav", 0.75, 0.7) -- la lame qui résonne, sous le tintement clair
		else
			-- Il n'est déjà plus là : son image reste un instant
			sound(d.Pos, "swordlunge.wav", 1.5, 0.6)
			for _, limb in ipairs(d.By and d.By:GetChildren() or {}) do
				if limb:IsA("BasePart") and limb.Name ~= "HumanoidRootPart" and limb.Transparency < 1 then
					ctx.fade(ctx.fxPart({ Size = limb.Size, CFrame = limb.CFrame, Color = Color3.fromRGB(150, 215, 255), Transparency = 0.45 }), 0.4)
				end
			end
		end
		if mine then
			flash(good and -0.65 or -0.3, good and 0.18 or 0.05, good and Color3.fromRGB(225, 238, 255) or Color3.fromRGB(255, 225, 215), 0.45, good and 58 or 64)
			if fx.shake then fx.shake(0.5) end
		end
	end

	------------------------------------------------------------------
	-- Posture : un trait fin sous les pieds, seulement quand elle est entamée
	------------------------------------------------------------------
	local bars = {}
	local function posture(model)
		local value, bar = model:GetAttribute("Posture") or 0, bars[model]
		local root = model:FindFirstChild("HumanoidRootPart")
		if value <= 0 or not root or not ctx.near(root.Position) then
			if bar then
				bar.Gui:Destroy()
				bars[model] = nil
			end
			return
		end
		if not bar then
			local gui = make("BillboardGui", { Name = "PostureMurim", Size = UDim2.new(0, 84, 0, 6), StudsOffsetWorldSpace = Vector3.new(0, -3.3, 0), AlwaysOnTop = true, MaxDistance = 70, LightInfluence = 0 }, root)
			local back = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = INK, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, gui)
			local fill = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 1), Size = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0 }, back)
			bar = { Gui = gui, Fill = fill }
			bars[model] = bar
		end
		local k = math.clamp(value / 100, 0, 1)
		bar.Fill.Size = UDim2.new(k, 0, 1, -2) -- du centre vers les bords : pleine, elle cède
		bar.Fill.BackgroundColor3 = GOLD:Lerp(RED, math.clamp((k - 0.45) * 2, 0, 1))
	end

	------------------------------------------------------------------
	-- Verrouillage de cible
	------------------------------------------------------------------
	local target
	local mark = make("BillboardGui", { Name = "CibleMurim", Size = UDim2.new(0, 22, 0, 22), AlwaysOnTop = true, LightInfluence = 0, Enabled = false }, ctx.gui)
	local diamond = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 11, 0, 11), Rotation = 45, BackgroundTransparency = 1 }, mark)
	make("UIStroke", { Color = WHITE, Thickness = 2 }, diamond)
	local function all()
		local list = {}
		local mine = ctx.myRoot()
		if not mine then return list end
		for _, m in ipairs(ctx.fighters:GetChildren()) do
			local r = m:FindFirstChild("HumanoidRootPart")
			if living(r) then table.insert(list, r) end
		end
		if ctx.ringed(mine.Position) then -- entre joueurs, seulement sur le ring
			for _, other in ipairs(Players:GetPlayers()) do
				local r = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
				if r and living(r) and ctx.ringed(r.Position) then table.insert(list, r) end
			end
		end
		return list
	end
	local function set(root)
		target = root
		mark.Adornee, mark.Enabled = root, root ~= nil
	end
	local function pick(range)
		local mine = ctx.myRoot()
		return mine and choose(all(), mine.Position, cam().CFrame.LookVector, range) or nil
	end
	function duel.Target() return target end
	-- Au doigt : exactement celui que l'on touche. Le toucher encore le relâche.
	function duel.LockOn(root)
		if target == root or not living(root) then return set(nil) end
		set(root)
	end
	function duel.Lock()
		if target then return set(nil) end
		local found = pick(LOCK)
		if found then set(found) else ctx.tell("Personne à verrouiller ici") end
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.UserInputType == Enum.UserInputType.MouseButton3 and not ctx.closed() then duel.Lock() end
	end)
	RunService:BindToRenderStep("MurimCible", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not target then return end
		local root = ctx.myRoot()
		if not root then return set(nil) end
		if not living(target) then
			set(nil)
			local after = pick(NEXT) -- le suivant, s'il y en a un tout près
			if after then set(after) end
			return
		end
		local to = target.Position - root.Position
		if to.Magnitude > KEEP then return set(nil) end
		local camera = cam()
		if ctx.closed() or camera.CameraType ~= Enum.CameraType.Custom then return end
		-- La caméra tourne doucement autour de nous jusqu'à faire face à la cible
		local focus = camera.Focus.Position
		local dist = (camera.CFrame.Position - focus).Magnitude
		local flat = Vector3.new(target.Position.X - focus.X, 0, target.Position.Z - focus.Z)
		if flat.Magnitude < 1.5 then return end
		local tilt = math.clamp(to.Y / math.max(6, flat.Magnitude), -0.7, 0.7) - (dist > 1.5 and 0.24 or 0)
		local want = (flat.Unit + Vector3.new(0, tilt, 0)).Unit
		local look = camera.CFrame.LookVector:Lerp(want, 1 - math.exp(-9 * dt))
		if look.Magnitude < 0.05 then look = want end
		look = look.Unit
		if dist > 1.5 then
			camera.CFrame = CFrame.lookAt(focus - look * dist, focus)
		else
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + look)
		end
	end)

	------------------------------------------------------------------
	-- La boucle
	------------------------------------------------------------------
	local nextLook = 0
	RunService.Stepped:Connect(function(_, dt)
		local t = os.clock()
		for model, stop in pairs(slow) do
			if t >= stop or not model.Parent then slow[model] = nil
			elseif posing[model] then posing[model].Start += dt * 0.8 end
		end
		local look = t >= nextLook
		if look then nextLook = t + 0.1 end
		local function each(model)
			pose(model, dt)
			if look then posture(model) end
		end
		for _, m in ipairs(ctx.fighters:GetChildren()) do each(m) end
		for _, other in ipairs(Players:GetPlayers()) do if other.Character then each(other.Character) end end
		if look then
			for model in pairs(bars) do if not model.Parent then bars[model] = nil end end
			for model in pairs(stance) do if not model.Parent then stance[model], hot[model] = nil, nil end end
			-- À l'arrêt, on reste tourné vers celui qu'on a verrouillé
			local _, hum = ctx.myRoot()
			if target and hum and hum.MoveDirection.Magnitude < 0.1 and not ctx.closed() then ctx.face() end
		end
	end)
end }
