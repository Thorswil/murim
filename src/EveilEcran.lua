--!nocheck
-- Écran du joueur : marcher dans l'air, voler sur son épée, emblèmes des grandes maisons, techniques secrètes, gestes d'entraînement.
-- Le serveur accorde (attribut « Vol ») et compte le Qi ; ici on bouge son propre corps et on montre celui des autres.
local RunService, Players, Workspace, UserInputService = game:GetService("RunService"), game:GetService("Players"), game:GetService("Workspace"), game:GetService("UserInputService")
local TweenService, Debris, CollectionService = game:GetService("TweenService"), game:GetService("Debris"), game:GetService("CollectionService")
local Config = require(script.Parent:WaitForChild("Config"))
local C = require(script.Parent:WaitForChild("Cultivation"))
local E = {}
function E.Log(what, text) if RunService:IsStudio() then print("[Murim] " .. what .. " : " .. text) end end

------------------------------------------------------------------
-- Les techniques secrètes : ce qu'on connaît, ce qu'elles coûtent
------------------------------------------------------------------
function E.Panels(ctx)
	local ui = ctx.panel("arcanes", "Techniques secrètes")
	local function S() return ctx.state() end
	local function known(id) return S().Arcanes and S().Arcanes[id] end
	ui.note(24, function() return ctx.keyed("Choisis-en une, puis lance-la avec [Interdit].") end)
	for _, id in ipairs(Config.ArcaneOrder) do
		local a, where = Config.Arcanes[id], nil
		for _, h in ipairs(Config.Havens) do if h.Arcane == id then where = h.Name end end
		local price = a.Qi .. " Qi" .. (a.Life and ", " .. math.floor(a.Life * 100) .. " % de ta vie" or a.Left and ", et presque toute ta vie" or "") .. (a.Injury and ", déviation +" .. a.Injury or "")
		ctx.big(ui, function()
			if not known(id) then return "???   ·   " .. Config.ArcaneTiers[a.Tier] .. "\nUne stèle : " .. where end
			local left = (S().ArcaneAt and S().ArcaneAt[id] or 0) - os.time()
			return (S().Arcane == id and "●  " or "") .. a.Name .. "   ·   " .. price .. (left > 0 and "   ·   " .. left .. " s" or "") .. "\n" .. a.Text
		end, a.Tier == 1 and ctx.OFF or ctx.RED, function() if known(id) then ctx.ask(ui, "arcane", id) end end)
	end
	function ctx.ACTIONS.Arcanes() if ui.Frame.Visible then ctx.setPanel(nil) elseif ctx.free() then ctx.setPanel("arcanes") end end
	function ctx.ACTIONS.Interdit() if ctx.free() then ctx.send("interdit") end end
	-- Un menu resté ouvert ne doit pas avaler la touche : on le ferme et on part
	local function air(kind)
		if not ctx.free() then ctx.setPanel(nil) end
		if not ctx.free() then
			E.Log(kind, "refusé : pose d'un meuble ou d'un bâtiment en cours")
			return ctx.fx.tell("Termine d'abord ce que tu poses")
		end
		E.Log(kind, "demandé au serveur")
		ctx.send("voler", kind)
	end
	function ctx.ACTIONS.Vide() air("Vide") end
	function ctx.ACTIONS.Vol() air("Epee") end
	-- Journal de la Sortie : les touches du vol, même quand Roblox les garde pour lui
	UserInputService.InputBegan:Connect(function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		for _, id in ipairs({ "Vide", "Vol" }) do
			local keys = S().Keys
			if input.KeyCode.Name == (keys and keys[id] or Config.KeyActions[id][2]) then
				E.Log(Config.KeyActions[id][1], "touche " .. input.KeyCode.Name .. (UserInputService:GetFocusedTextBox() and " ignorée : tu écris dans une zone de texte" or processed and " ignorée : prise par l'interface de Roblox" or " reçue"))
			end
		end
	end)
end

-- Vitesse du vol : on va où l'on regarde. move : direction demandée au clavier (à plat), look : le regard, up : Espace
function E.Course(move, look, up, speed)
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0, 0, -1)
	local ahead = move.X * flat.X + move.Z * flat.Z
	local v = Vector3.new(move.X * speed, 0, move.Z * speed)
	-- Le regard d'un joueur plonge toujours un peu : on n'en tient compte qu'au-delà
	local tilt = look.Y > 0.05 and look.Y or look.Y < -0.4 and look.Y + 0.4 or 0
	return v + Vector3.new(0, (up and 0.6 or 0) * speed + ahead * tilt * speed * 1.3, 0)
end
-- Le bord du monde, pour qui n'a plus les pieds sur terre
function E.Bound(pos, v)
	local B, P = Config.Bounds, Config.Plains
	local x, y, z = v.X, v.Y, v.Z
	if pos.X < math.max(1030, P.X + B.X0 + 60) and x < 0 or pos.X > P.X + B.X1 - 40 and x > 0 then x = 0 end
	if pos.Z < B.Z0 + 60 and z < 0 or pos.Z > B.Z1 - 40 and z > 0 then z = 0 end
	if y > 0 and pos.Y > math.max(0, Config.Ground(pos.X, pos.Z)) + Config.Air.Roof then y = 0 end
	return Vector3.new(x, y, z)
end

function E.Effects(ctx)
	local fx, make, near, fxPart, fade, folder, player = ctx.fx, ctx.make, ctx.near, ctx.fxPart, ctx.fade, ctx.fxFolder, ctx.player
	local rng = Random.new()
	local V3 = Vector3.new
	local function serverNow() return Workspace:GetServerTimeNow() end

	------------------------------------------------------------------
	-- Mon corps dans l'air
	------------------------------------------------------------------
	local mode, since, floor, level, drive, turn, anchor, rising
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	local function below(root, reach)
		local list = { ctx.fighters, floor }
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
		params.FilterDescendantsInstances = list
		return Workspace:Raycast(root.Position, V3(0, -reach, 0), params)
	end
	local pad -- la marche invisible posée sur l'eau
	local function sole(root, hum) return hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight + root.Size.Y / 2 or 3 end
	local function finish()
		if not mode then return end
		local was = mode
		mode = nil
		for _, item in ipairs({ floor or false, drive or false, turn or false, anchor or false }) do if item then item:Destroy() end end
		floor, drive, turn, anchor = nil, nil, nil, nil
		local _, hum = ctx.myRoot()
		if hum and was == "Epee" then
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	end
	local function begin(kind)
		finish()
		local root, hum = ctx.myRoot()
		if not root then return end
		mode, since, rising = kind, os.clock(), true
		if kind == "Vide" then
			level = root.Position.Y - sole(root, hum)
			floor = make("Part", { Name = "PasDuVide", Anchored = true, CanCollide = true, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(7, 1, 7), CFrame = CFrame.new(root.Position.X, level - 0.5, root.Position.Z) }, Workspace)
			if hum.FloorMaterial ~= Enum.Material.Air then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		else
			hum.PlatformStand = true
			anchor = make("Attachment", {}, root)
			drive = make("LinearVelocity", { Attachment0 = anchor, MaxForce = 1e6, VectorVelocity = V3(0, 14, 0) }, root)
			turn = make("AlignOrientation", { Mode = Enum.OrientationAlignmentMode.OneAttachment, Attachment0 = anchor, MaxTorque = 1e6, Responsiveness = 18, CFrame = root.CFrame.Rotation }, root)
		end
	end
	-- Marcher sur l'eau : au pas léger, dès le royaume « Pic ». On s'arrête, ou le Qi manque : on coule
	local function surf(model, root, hum)
		local W, cult = Config.Air.Eau, ctx.state().Cult
		local able = root and not mode and model:GetAttribute("Leger") and cult and cult.Realm >= W.Realm and not cult.StealthActive and hum.Health > 0
			and (player:GetAttribute("Qi") or 0) >= (pad and 1 or W.Start)
		local hit = able and below(root, 9)
		local foot = root and root.Position.Y - sole(root, hum)
		if hit and hit.Material == Enum.Material.Water and (pad or foot > hit.Position.Y - 1.2) then
			-- Matière « verre » : les pas y font le bruit de l'eau
			pad = pad or make("Part", { Name = "PasSurEau", Anchored = true, CanCollide = true, CanQuery = false, CanTouch = false, Transparency = 1, Material = Enum.Material.Glass, Size = V3(8, 1, 8) }, Workspace)
			pad.CFrame = CFrame.new(root.Position.X, hit.Position.Y - 0.4, root.Position.Z)
		elseif pad then
			pad:Destroy()
			pad = nil
		end
	end
	RunService.PreSimulation:Connect(function(dt)
		local model = player.Character
		local want = model and model:GetAttribute("Vol") or nil
		if want ~= mode then if want then begin(want) else finish() end end
		local root, hum = ctx.myRoot()
		surf(model, root, hum)
		if not mode then return end
		if not root then return finish() end
		local age, look = os.clock() - since, Workspace.CurrentCamera.CFrame.LookVector
		local up = not ctx.closed() and (UserInputService:IsKeyDown(Enum.KeyCode.Space) or ctx.rising and ctx.rising())
		if mode == "Vide" then
			-- Une marche invisible suit les pieds : on marche, on saute pour monter d'un cran, on baisse les yeux pour descendre
			local foot = root.Position.Y - sole(root, hum)
			local move = hum.MoveDirection
			local roof = math.max(0, Config.Ground(root.Position.X, root.Position.Z)) + Config.Air.Roof
			if foot > level + 0.4 then
				if root.AssemblyLinearVelocity.Y <= 1 and foot < roof then level = foot end
			elseif move.Magnitude > 0.1 then
				if look.Y < -0.6 then level -= hum.WalkSpeed * 0.7 * dt elseif look.Y > 0.2 and foot < roof then level += hum.WalkSpeed * look.Y * 0.8 * dt end
			end
			local hit = below(root, 9)
			local ground = hit and hit.Position.Y or nil
			if ground and level < ground then level = ground end
			-- Revenu sur la terre ferme : le pas s'arrête de lui-même
			if ground and hit.Material ~= Enum.Material.Water and age > 1.6 and foot - ground < 0.35 and root.AssemblyLinearVelocity.Y < 1 then
				since = os.clock()
				return ctx.send("voler", false)
			end
			floor.CFrame = CFrame.new(root.Position.X, level - 0.52, root.Position.Z)
		else
			local A, cult = Config.Air.Epee, ctx.state().Cult
			local speed = A.Speed * (1 + A.Step * math.max(0, (cult and cult.SwordMastery or 1) - A.Sword)) * (ctx.state().Speed or 1)
			local v = age < 0.35 and V3(0, 14, 0) or E.Bound(root.Position, E.Course(ctx.closed() and V3(0, 0, 0) or hum.MoveDirection, look, up, speed))
			drive.VectorVelocity = drive.VectorVelocity:Lerp(v + V3(0, math.sin(os.clock() * 2) * 0.6, 0), math.min(1, dt * 5))
			local flat = V3(drive.VectorVelocity.X, 0, drive.VectorVelocity.Z)
			if flat.Magnitude > 3 then turn.CFrame = CFrame.lookAt(V3(0, 0, 0), flat) end
			local hit = age > 1.2 and drive.VectorVelocity.Y < -3 and below(root, 4.4)
			if hit and hit.Material == Enum.Material.Water then -- la lame frôle l'eau, elle n'y entre pas
				drive.VectorVelocity = V3(drive.VectorVelocity.X, 1, drive.VectorVelocity.Z)
			elseif hit then
				since = os.clock()
				ctx.send("voler", false)
			end
		end
	end)

	------------------------------------------------------------------
	-- Ce que tout le monde voit : l'épée sous les pieds, les ondes, les gestes
	------------------------------------------------------------------
	local RIDE = { W = { -8, 26 }, N = { 4, -24 }, RS = { -28, 0, 26 }, RE = { 18 }, LS = { -20, 0, -30 }, LE = { 24 }, RH = { 18, 0, 6 }, RK = { -26 }, LH = { -12, 0, -6 }, LK = { -14 } }
	local SOAK = { RS = { 20, 0, 40 }, RE = { 30 }, LS = { 20, 0, -40 }, LE = { 30 }, W = { 6 }, N = { 14 }, RH = { 92, 0, 10 }, RK = { -40 }, LH = { 92, 0, -10 }, LK = { -40 }, R = { 0, 0, 0, 0, -1.6, 0 } }
	-- Le lever de pierre : accroupi, puis bras tendus, au rythme des souffles
	local function press(t)
		local u = 0
		for _, beat in ipairs(Config.Lift.Beats) do
			local d = t - beat
			if d > -0.55 and d < 0.6 then u = math.max(u, d < 0 and 1 + d / 0.55 or 1 - math.max(0, d - 0.2) / 0.4) end
		end
		u = u * u * (3 - 2 * u)
		return { RS = { 60 + 112 * u, 0, 4 }, LS = { 60 + 112 * u, 0, -4 }, RE = { 96 * (1 - u) }, LE = { 96 * (1 - u) }, W = { -14 * (1 - u) }, N = { 8 - 18 * u },
			RH = { 52 * (1 - u), 0, 8 }, LH = { 52 * (1 - u), 0, -8 }, RK = { -84 * (1 - u) }, LK = { -84 * (1 - u) }, R = { 0, 0, 0, 0, -0.75 * (1 - u), 0 } }
	end

	local rides, posed, signs = {}, {}, {}
	local function soul(model)
		local q = Config.QiModel(model)
		return q and q.Main or Color3.fromRGB(150, 210, 240), q and q.Second or Color3.fromRGB(240, 250, 255)
	end
	local function sword(model)
		local main, second = soul(model)
		local m = { Parts = {} }
		local function add(size, offset, color, material, clear)
			table.insert(m.Parts, { fxPart({ Name = "EpeeVolante", Size = size, Color = color, Material = material, Transparency = clear or 0 }), offset })
		end
		add(V3(1, 0.16, 6.4), CFrame.new(0, 0, -1), Color3.fromRGB(206, 214, 224), Enum.Material.Metal)
		add(V3(1.3, 0.1, 6.8), CFrame.new(0, -0.08, -1), main, Enum.Material.Neon, 0.45)
		add(V3(0.7, 0.14, 0.7), CFrame.new(0, 0, -4.2) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(206, 214, 224), Enum.Material.Metal)
		add(V3(2.2, 0.34, 0.4), CFrame.new(0, 0, 2.3), Color3.fromRGB(196, 156, 74), Enum.Material.Metal)
		add(V3(0.36, 0.36, 1.7), CFrame.new(0, 0, 3.3), Color3.fromRGB(70, 44, 36), Enum.Material.Wood)
		local host = m.Parts[1][1]
		local a, b = make("Attachment", { Position = V3(-0.5, 0, 3) }, host), make("Attachment", { Position = V3(0.5, 0, 3) }, host)
		make("Trail", { Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(second, main), LightEmission = 0.8, Lifetime = 0.7, Transparency = NumberSequence.new(0.35, 1), FaceCamera = true }, host)
		return m
	end
	local function unride(model)
		for _, q in ipairs(rides[model].Parts) do q[1]:Destroy() end
		rides[model] = nil
	end
	-- L'emblème derrière celui qui médite : à peine là, il respire avec lui
	local function banner(model, id)
		local root = model:FindFirstChild("HumanoidRootPart")
		local image = Config.EmblemImage(id)
		if not root or not image then return nil end
		local plate = fxPart({ Name = "EmblemeMeditation", Size = V3(8, 8, 0.05), Transparency = 1 })
		local faces = {}
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local g = make("SurfaceGui", { Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, MaxDistance = 130 }, plate)
			local face2 = make("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = image, ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit }, g)
			make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, face2)
			table.insert(faces, face2)
		end
		return { Id = id, Plate = plate, Faces = faces, Born = os.clock() }
	end
	local function unsign(model)
		signs[model].Plate:Destroy()
		signs[model] = nil
	end
	-- Un palier de maître : l'emblème monte, grandit, et se dissout
	function fx.embleme(d)
		local root = d.Model and d.Model:FindFirstChild("HumanoidRootPart")
		local image = Config.EmblemImage(d.Id)
		if not root or not image or not near(root.Position) then return end
		local main = Config.QiAttr[d.Id] and Config.QiAttr[d.Id].Main or Color3.fromRGB(240, 210, 140)
		local host = fxPart({ Name = "EmblemePalier", Size = V3(1, 1, 1), Transparency = 1, CFrame = CFrame.new(root.Position + V3(0, 3, 0)) })
		local bb = make("BillboardGui", { Size = UDim2.new(3, 0, 3, 0), LightInfluence = 0, MaxDistance = 320, Adornee = host }, host)
		local pic = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = image, ImageTransparency = 0.6, Rotation = -14, ScaleType = Enum.ScaleType.Fit }, bb)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, pic)
		TweenService:Create(bb, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(13, 0, 13, 0) }):Play()
		TweenService:Create(pic, TweenInfo.new(0.7), { ImageTransparency = 0.1, Rotation = 0 }):Play()
		TweenService:Create(host, TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = CFrame.new(root.Position + V3(0, 11, 0)) }):Play()
		task.delay(2, function() if pic.Parent then TweenService:Create(pic, TweenInfo.new(1.2), { ImageTransparency = 1 }):Play() end end)
		for i = 0, 2 do task.delay(i * 0.35, function() if root.Parent then fx.ring(root.Position - V3(0, 2.6, 0), main, 3, 20 + i * 8, 0.9) end end) end
		Debris:AddItem(host, 3.4)
	end

	local spray, before = 0, {}
	local steps = setmetatable({}, { __mode = "k" })
	RunService.Stepped:Connect(function(_, dt)
		local seen, held, marked = {}, {}, {}
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other.Character
			local root = model and model:FindFirstChild("HumanoidRootPart")
			if not root or not near(root.Position) then continue end
			local air, pose = model:GetAttribute("Vol"), nil
			if air == "Epee" then
				seen[model] = true
				rides[model] = rides[model] or sword(model)
				local base = root.CFrame * CFrame.new(0, -3.05, 0)
				for _, q in ipairs(rides[model].Parts) do q[1].CFrame = base * q[2] end
				pose = RIDE
			elseif air == "Vide" and os.clock() > (posed[model] and posed[model].Next or 0) then
				posed[model] = { Next = os.clock() + 0.34 }
				if root.AssemblyLinearVelocity.Magnitude > 3 then fx.ring(root.Position - V3(0, 2.9, 0), (soul(model)), 0.8, 5, 0.6) end
			end
			-- Des ronds dans l'eau sous qui la traverse
			if model:GetAttribute("Leger") and not air and os.clock() > (steps[model] or 0) and root.AssemblyLinearVelocity.Magnitude > 8 then
				steps[model] = os.clock() + 0.28
				local hit = below(root, 5)
				if hit and hit.Material == Enum.Material.Water and root.Position.Y > hit.Position.Y + 1.5 then fx.ring(hit.Position + V3(0, 0.15, 0), Color3.fromRGB(225, 240, 245), 0.6, 6, 0.7) end
			end
			local stone = model:GetAttribute("Haltere")
			if stone then pose = press(serverNow() - stone) elseif model:GetAttribute("Bain") then pose = SOAK end
			if pose and not ctx.posing[model] then
				held[model] = true
				ctx.applyPose(model, pose, 0.9)
			end
			local id = model:GetAttribute("Embleme")
			if id then
				if signs[model] and signs[model].Id ~= id then unsign(model) end
				signs[model] = signs[model] or banner(model, id)
				local s = signs[model]
				if s then
					marked[model] = true
					s.Plate.CFrame = root.CFrame * CFrame.new(0, 2.6, 3.4)
					local clear = 1 - math.min(1, (os.clock() - s.Born) / 1.5) * (0.42 + 0.08 * math.sin(os.clock() * 1.6))
					for _, f in ipairs(s.Faces) do f.ImageTransparency = clear end
				end
			end
		end
		for model in pairs(rides) do if not seen[model] then unride(model) end end
		for model in pairs(signs) do if not marked[model] then unsign(model) end end
		for model in pairs(before) do if not held[model] and model.Parent then ctx.relax(model) end end
		before = held
		-- Les chutes : l'écume tombe, la brume monte
		spray += dt
		if spray > 0.12 then
			spray = 0
			for _, fall in ipairs(CollectionService:GetTagged("Cascade")) do
				if near(fall.Position) then
					local top = fall.CFrame * CFrame.new(rng:NextNumber(-6.5, 6.5), fall.Size.Y / 2 - rng:NextNumber(0, 8), -0.8)
					local drop = fxPart({ Name = "Ecume", Size = V3(rng:NextNumber(0.5, 1.3), rng:NextNumber(4, 8), 0.3), CFrame = top, Color = Color3.fromRGB(240, 248, 252), Material = Enum.Material.SmoothPlastic, Transparency = 0.45 })
					TweenService:Create(drop, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = top * CFrame.new(0, 6 - fall.Size.Y, 0), Transparency = 0.8 }):Play()
					Debris:AddItem(drop, 1.12)
				end
			end
		end
	end)
end
return E
