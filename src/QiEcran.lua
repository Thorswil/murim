--!nocheck
-- Écran du joueur : la matière du Qi de chaque maison et l'ambiance des domaines.
-- Tout est créé ici, chez le joueur, seulement près de lui, et borné : le serveur n'envoie que « qui, où, quelle maison ».
local TweenService, RunService, Workspace, Players = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("Workspace"), game:GetService("Players")
local CollectionService, Debris, UserInputService = game:GetService("CollectionService"), game:GetService("Debris"), game:GetService("UserInputService")
local Config = require(script.Parent:WaitForChild("Config"))
local Vfx = require(script.Parent:WaitForChild("VfxSectes"))
local Q = {}

-- Le chaudron : une pilule moins chère, si l'on tient le feu
function Q.Panels(ctx)
	local ui = ctx.panel("alchimie", "Chaudron d'alchimie")
	ui.note(24, function() return "Quatre coups de soufflet : trois justes, une pilule. Quatre justes, deux." end)
	for _, id in ipairs(Config.PillOrder) do
		local pill = Config.Pills[id]
		local cost = {}
		for k, n in pairs(pill.Cost) do cost[k] = math.max(1, math.ceil(n * Config.Brew.Price)) end
		ctx.big(ui, function()
			local town = ctx.state().Town
			return pill.Name .. "   (" .. Config.CostText(cost) .. ")   ·   " .. (town and town.Pills[id] or 0) .. " / " .. Config.MaxPills .. "\n" .. pill.Text
		end, pill.Color:Lerp(Color3.new(0, 0, 0), 0.35), function() ctx.ask(ui, "brew", id) end)
	end
end

function Q.Effects(ctx)
	local fx, make, near, fxPart, fade, arc, folder, player = ctx.fx, ctx.make, ctx.near, ctx.fxPart, ctx.fade, ctx.arc, ctx.fxFolder, ctx.player
	local Q = require(script.Parent:WaitForChild("Qualite")) -- Q.Low : qualité légère. Les débits continus sont réduits là-bas, les gerbes ici
	local rng = Random.new()
	local function attr(id) return id and Config.QiAttr[id] or nil end
	local function soulOf(model) return model and Config.QiModel(model) end
	local function plain(id) return not Vfx.Get(id) and attr(id) or nil end -- les maisons de VfxSectes ont leurs propres effets de combat (VfxEcran)

	------------------------------------------------------------------
	-- La matière du Qi. at : où, r : taille, n : force (1 petit coup, 2 technique)
	------------------------------------------------------------------
	local SPARK, SMOKE, FIRE = "rbxasset://textures/particles/sparkles_main.dds", "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"
	local function curve(...)
		local list, args = {}, { ... }
		for i = 1, #args, 2 do list[#list + 1] = NumberSequenceKeypoint.new(args[i], args[i + 1]) end
		return NumberSequence.new(list)
	end
	local function puff(at, r, count, texture, a, b, size, life, up, glow, speed)
		local host = fxPart({ Size = Vector3.new(math.max(1, r), 0.4, math.max(1, r)), CFrame = at, Transparency = 1 })
		local emitter = make("ParticleEmitter", {
			Texture = texture, Color = ColorSequence.new(a, b), LightEmission = glow, Rate = 0, Lifetime = NumberRange.new(life * 0.6, life),
			Size = curve(0, size * 0.4, 0.4, size, 1, size * 1.3), Transparency = curve(0, 0.35, 0.6, 0.6, 1, 1),
			Speed = NumberRange.new(speed * 0.4, speed), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, up, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-70, 70),
		}, host)
		emitter:Emit(Q.Low and math.ceil(count / 4) or count)
		Debris:AddItem(host, life + 0.2)
	end
	-- Petits éclats qui partent, tournent et retombent
	local function chips(at, r, count, size, a, b, seconds, lift, material)
		if Q.Low then count = math.ceil(count / 4) end
		for i = 1, count do
			local dir = at * CFrame.Angles(0, i / count * math.pi * 2 + rng:NextNumber(0, 0.8), 0)
			local start = dir * CFrame.new(0, rng:NextNumber(-0.6, 1.2), -0.6) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
			local p = fxPart({ Size = size, CFrame = start, Color = i % 2 == 0 and a or b, Material = material or Enum.Material.Neon, Transparency = 0.05 })
			fade(p, seconds * rng:NextNumber(0.8, 1.3), { CFrame = dir * CFrame.new(rng:NextNumber(-1, 1), lift * rng:NextNumber(0.4, 1.4), -r * rng:NextNumber(0.6, 1)) * CFrame.Angles(rng:NextNumber(0, 9), rng:NextNumber(0, 9), 3) })
		end
	end
	local function floor(at) return CFrame.new(at.Position - Vector3.new(0, 2.7, 0)) end
	local matter = {}
	function matter.Petale(at, r, n, q) chips(at, r, 7 * n, Vector3.new(0.55, 0.06, 0.4), q.Main, q.Second, 0.75, 1.6, Enum.Material.SmoothPlastic) end
	function matter.Lumiere(at, r, n, q)
		puff(at, r * 0.5, 9 * n, SPARK, q.Second, q.Main, 0.7, 0.7, 3, 1, 5)
		if n > 1 then fx.ring(floor(at).Position, q.Main, 2, r * 2.2, 0.5) end
	end
	function matter.Ruban(at, r, n, q)
		for i = 1, n do arc(at * CFrame.new(0, i * 0.8 - 1.2, r * 0.4), r * 0.75, 200, i % 2 == 0 and q.Main or q.Second, 0.28, 0.4 + i * 0.08, i % 2 == 0 and 0.35 or -0.35) end
	end
	function matter.Vapeur(at, r, n, q) puff(at, r * 0.7, 8 * n, SMOKE, q.Main, q.Second, 2.2 + n, 1.2, 1, 0.35, 3) end
	function matter.Fumee(at, r, n, q) puff(at, r * 0.6, 9 * n, SMOKE, q.Second, q.Main, 2.4 + n, 0.9, 2, 0, 4) end
	function matter.Flamme(at, r, n, q)
		puff(at, r * 0.5, 9 * n, FIRE, q.Main, q.Second, 1.6 + n * 0.5, 0.6, 7, 0.7, 4)
		if n > 1 then puff(at, r * 0.6, 7, SMOKE, q.Second, q.Second, 3, 1.1, 3, 0, 3) end
	end
	function matter.Vent(at, r, n, q)
		puff(at, r * 0.6, 5 * n, SMOKE, q.Second, q.Main, 2, 0.5, 0, 0.2, 14)
		for i = 1, n do arc(at * CFrame.new(0, i - 1.6, r * 0.3), r * (0.5 + i * 0.15), 150, q.Second, 0.2, 0.3, rng:NextNumber(-0.5, 0.5)) end
	end
	function matter.Eclair(at, r, n, q)
		for _ = 1, 2 * n do
			local from = (at * CFrame.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1.5), 0)).Position
			local turn = at * CFrame.Angles(0, rng:NextNumber(-0.9, 0.9), 0)
			for k = 1, 3 do
				local to = (turn * CFrame.new(rng:NextNumber(-1.2, 1.2), rng:NextNumber(-1.4, 1.4), -r * k / 3)).Position
				fade(fxPart({ Size = Vector3.new(0.14, 0.14, (to - from).Magnitude), CFrame = CFrame.lookAt((from + to) / 2, to), Color = k % 2 == 0 and q.Second or q.Main }), 0.14 + k * 0.05)
				from = to
			end
		end
	end
	function matter.Roche(at, r, n, q)
		local ground = floor(at)
		local _, yaw = at:ToOrientation()
		ground *= CFrame.Angles(0, yaw, 0)
		if n > 1 then -- la terre se fend devant lui
			for i = -1, 1 do
				local line = ground * CFrame.Angles(0, i * 0.5, 0)
				for k = 1, 3 do
					local p = fxPart({ Size = Vector3.new(0.9 - k * 0.2, 0.08, r / 3), CFrame = line * CFrame.new(math.sin(k * 2 + i) * 0.7, 0.05, -r * (k - 0.5) / 3) * CFrame.Angles(0, math.sin(k * 3 + i) * 0.5, 0), Color = k == 1 and q.Main or Color3.fromRGB(38, 30, 26), Material = k == 1 and Enum.Material.Neon or Enum.Material.Slate })
					fade(p, 1.4)
				end
			end
		end
		chips(ground * CFrame.new(0, 0.8, 0), r * 0.7, 5 * n, Vector3.new(0.7, 0.6, 0.6), q.Second, Color3.fromRGB(96, 84, 74), 0.6, 2.2, Enum.Material.Slate)
		puff(ground, r * 0.5, 4 * n, SMOKE, q.Second, q.Second, 2.2, 0.8, 1, 0, 5)
	end
	function matter.Givre(at, r, n, q)
		chips(at, r, 6 * n, Vector3.new(0.22, 0.22, 1), q.Main, q.Second, 0.6, 1, Enum.Material.Glass)
		puff(at, r * 0.5, 6 * n, SPARK, q.Second, q.Main, 0.5, 1, -3, 0.9, 3)
	end
	local function spill(q, at, r, n)
		if not q or not near(at.Position) or #folder:GetChildren() > (Q.Low and 140 or 300) then return end
		matter[q.Kind](at, r, n, q)
	end
	-- Les cercles du taiji sous les pieds : pour les Qi en ruban
	local function taiji(q, pos, size, seconds)
		for s = -1, 1, 2 do
			local at = CFrame.new(pos + Vector3.new(0, 0.05, 0))
			local dot = fxPart({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, size * 0.45, size * 0.45), Color = s < 0 and Color3.fromRGB(28, 32, 44) or q.Second, Transparency = 0.45, CFrame = at * CFrame.new(s * size * 0.24, 0, 0) * CFrame.Angles(0, 0, math.pi / 2) })
			fade(dot, seconds, { CFrame = at * CFrame.Angles(0, 2.6, 0) * CFrame.new(s * size * 0.24, 0, 0) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		fx.ring(pos, q.Main, size, size * 1.1, seconds)
	end
	-- Autour de quelqu'un qui médite
	function fx.breath(model, root)
		local q = soulOf(model)
		if not q or model:GetAttribute("Sobre") or not near(root.Position) then return end
		if q.Kind == "Ruban" then taiji(q, root.Position - Vector3.new(0, 2.7, 0), 9, 1.8) end
		spill(q, CFrame.new(root.Position - Vector3.new(0, 1, 0)), 5, 1)
	end

	------------------------------------------------------------------
	-- Les effets de combat habillés de cette matière
	------------------------------------------------------------------
	local function after(name, run)
		local old = fx[name]
		fx[name] = function(d)
			old(d)
			run(d)
		end
	end
	after("slash", function(d)
		local q = d.Model and d.Model:GetAttribute("Lame") and plain(d.Model:GetAttribute("Souffle"))
		if q then spill(q, d.CF * CFrame.new(0, 0, -d.Range * 0.5), d.Range * 0.5, 1) end
	end)
	after("impact", function(d)
		if d.Color or d.By and d.By:GetAttribute("Lame") then spill(d.By and plain(d.By:GetAttribute("Souffle")), CFrame.new(d.Pos), 4, 1) end
	end)
	after("cast", function(d)
		local q, root = plain(d.Qi), d.Model and d.Model:FindFirstChild("HumanoidRootPart")
		if not q or not root or not near(root.Position) then return end
		if q.Kind == "Ruban" then taiji(q, root.Position - Vector3.new(0, 2.7, 0), 10, d.Time + 0.3) end
		spill(q, root.CFrame, 5, 1)
	end)
	after("tech", function(d) spill(plain(d.Qi), d.CF, d.Range * 0.8, d.Full and 3 or 2) end)
	-- Le cercle à quitter avant que ça tombe
	function fx.zone(d)
		local q = attr(d.Qi)
		if not q or not near(d.Pos) then return end
		local at = CFrame.new(d.Pos - Vector3.new(0, 2.65, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		local edge = fxPart({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.06, d.R * 2, d.R * 2), CFrame = at, Color = q.Main, Transparency = 0.82 })
		local fill = fxPart({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 1, 1), CFrame = at, Color = q.Main, Transparency = 0.6 })
		TweenService:Create(fill, TweenInfo.new(d.Time, Enum.EasingStyle.Linear), { Size = Vector3.new(0.1, d.R * 2, d.R * 2) }):Play()
		Debris:AddItem(edge, d.Time)
		Debris:AddItem(fill, d.Time)
	end
	function fx.intention(d)
		local q = attr(d.Qi)
		if not q or not near(d.Pos) then return end
		fx.ring(d.Pos - Vector3.new(0, 2.6, 0), Color3.fromRGB(20, 12, 18), 3, d.R * 2, 0.8)
		fx.ring(d.Pos - Vector3.new(0, 2.5, 0), q.Main, 1, d.R * 1.7, 0.6)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - d.Pos).Magnitude < d.R + 2 then fx.shake(0.8) end
	end
	-- Une lame de Qi : un croissant qui file à la vitesse que le serveur a calculée
	function fx.lame(d)
		local q = attr(d.Qi)
		if not q or not near(d.CF.Position) then return end
		local life = d.Reach / d.Speed
		for i = -3, 3 do
			local bend = CFrame.new(i / 3 * d.Half, 0, math.abs(i) ^ 1.6 * 0.22) * CFrame.Angles(0, -i * 0.2, 0)
			local p = fxPart({ Size = Vector3.new(d.Half / 3 + 0.25, 0.18, 1.5 - math.abs(i) * 0.3), CFrame = d.CF * bend, Color = i % 2 == 0 and q.Main or q.Second, Transparency = 0.1 })
			TweenService:Create(p, TweenInfo.new(life, Enum.EasingStyle.Linear), { CFrame = d.CF * CFrame.new(0, 0, -d.Reach) * bend }):Play()
			Debris:AddItem(p, life)
		end
		for k = 1, 3 do task.delay(life * k / 4, function() spill(q, d.CF * CFrame.new(0, 0, -d.Reach * k / 4), 3, 1) end) end
	end

	------------------------------------------------------------------
	-- L'arme qui luit : Aura (1) en traînée, Ganggi (2) en lame de lumière
	------------------------------------------------------------------
	local blades = {} -- [modèle] = { Key, Items }
	local function clear(model)
		for _, item in ipairs(blades[model].Items) do item:Destroy() end
		blades[model] = nil
	end
	-- La main et le bout de ce qu'elle tient, vu de la main
	function ctx.grip(model)
		local hand = model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
		if not hand then return nil end
		local weapon = model:FindFirstChild("ArmeMurim")
		local tip, far = nil, 0.7
		for _, part in ipairs(weapon and weapon:GetChildren() or {}) do
			if part:IsA("BasePart") then
				local d = (part.Position - hand.Position).Magnitude
				if d > far then tip, far = part, d end
			end
		end
		return hand, tip and hand.CFrame:PointToObjectSpace(tip.Position) or Vector3.new(0, -0.6, 0), tip ~= nil
	end
	local function kindle(model, level, soul)
		local q = Config.QiModel(model)
		local hand, edge, tip = ctx.grip(model)
		if not hand then return end
		local shape = Vfx.Get(soul, model:GetAttribute("Haut"))
		local thin = shape and shape.formeTrainee.epaisseur or 1
		local a = make("Attachment", { Position = edge * (tip and 1 - 0.7 * math.min(1, thin) or -0.5) }, hand)
		local b = make("Attachment", { Position = edge * 1.05 }, hand)
		local items = { a, b, make("Trail", {
			Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(q.Main, q.Second), LightEmission = 0.7, Lifetime = level == 2 and 0.32 or 0.2, MinLength = 0.05,
			Transparency = curve(0, level == 2 and 0.15 or 0.45, 1, 1), WidthScale = curve(0, 1, 1, 0.3), FaceCamera = false,
		}, hand) }
		if level == 2 then
			-- Le Ganggi : le Qi se fait lame par-dessus le fer
			table.insert(items, make("Beam", { Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(q.Second, q.Main), LightEmission = 1, FaceCamera = true, Width0 = 0.7, Width1 = 0.15, Transparency = curve(0, 0.35, 1, 0.1), Segments = 1 }, hand))
			table.insert(items, make("ParticleEmitter", {
				Texture = (q.Kind == "Flamme" or q.Kind == "Fumee" or q.Kind == "Vapeur") and SMOKE or SPARK, Color = ColorSequence.new(q.Main, q.Second), LightEmission = q.Kind == "Fumee" and 0 or 0.6,
				Rate = 12, Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(0.5, 2), SpreadAngle = Vector2.new(180, 180), Size = curve(0, 0.35, 1, 0), Transparency = curve(0, 0.3, 1, 1),
			}, b))
		end
		return items
	end
	local fighters = Workspace:WaitForChild("MurimArena"):FindFirstChild("Combattants") or Workspace:FindFirstChild("Combattants", true)
	local function tend()
		local eye = Workspace.CurrentCamera.CFrame.Position
		local list, seen = {}, {}
		for _, other in ipairs(Players:GetPlayers()) do if other.Character then table.insert(list, other.Character) end end
		for _, model in ipairs(fighters and fighters:GetChildren() or {}) do table.insert(list, model) end
		for _, model in ipairs(list) do
			local level, soul = model:GetAttribute("Lame"), model:GetAttribute("Souffle")
			local root = model:FindFirstChild("HumanoidRootPart")
			if level and attr(soul) and root and (root.Position - eye).Magnitude < 110 and not model:GetAttribute("Tortue") and not model:GetAttribute("Sobre") then
				seen[model] = true
				local old, weapon = blades[model], model:FindFirstChild("ArmeMurim")
				if not old or old.Level ~= level or old.High ~= model:GetAttribute("Haut") or old.Soul ~= soul or old.Weapon ~= weapon then
					if old then clear(model) end
					local items = kindle(model, level, soul)
					if items then blades[model] = { Level = level, High = model:GetAttribute("Haut"), Soul = soul, Weapon = weapon, Items = items } end
				end
			end
		end
		for model in pairs(blades) do if not seen[model] then clear(model) end end
	end

	------------------------------------------------------------------
	-- L'air d'un domaine : ce qui tombe, la brume, l'encens, les drapeaux
	------------------------------------------------------------------
	local AIR = {
		Petales = { Size = Vector3.new(0.42, 0.05, 0.3), Color = { Color3.fromRGB(255, 190, 212), Color3.fromRGB(255, 232, 240) }, Fall = 2.4, Drift = 3.2 },
		Neige = { Size = Vector3.new(0.2, 0.2, 0.2), Color = { Color3.fromRGB(246, 250, 255), Color3.fromRGB(226, 238, 250) }, Fall = 3.4, Drift = 2 },
		Feuilles = { Size = Vector3.new(0.5, 0.05, 0.28), Color = { Color3.fromRGB(126, 158, 84), Color3.fromRGB(176, 156, 82) }, Fall = 2.6, Drift = 3.6 },
		Cendres = { Size = Vector3.new(0.16, 0.05, 0.16), Color = { Color3.fromRGB(70, 62, 64), Color3.fromRGB(190, 60, 44) }, Fall = 1.2, Drift = 2.4 },
	}
	local COUNT, REACH = 40, 42
	local homes = {}
	for _, d in ipairs(Config.Domains) do
		if attr(d.Id) and attr(d.Id).Air then table.insert(homes, { Air = AIR[attr(d.Id).Air], At = Config.DomainPoint(d, 0, 0, 0) }) end
	end
	local flakes, air, covered = {}, nil, false
	local parts, frames = {}, {}
	for i = 1, COUNT do
		parts[i] = fxPart({ Name = "Petale", Size = Vector3.new(0.4, 0.05, 0.3), Material = Enum.Material.SmoothPlastic, CFrame = CFrame.new(0, -500, 0) })
		frames[i] = CFrame.new(0, -500, 0)
	end
	local mist = fxPart({ Name = "Brume", Size = Vector3.new(110, 1, 110), Transparency = 1, CFrame = CFrame.new(0, -500, 0) })
	local haze = make("ParticleEmitter", {
		Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(236, 238, 244)), LightEmission = 0.1, LightInfluence = 1, Rate = 4, Lifetime = NumberRange.new(8, 12), Enabled = false,
		Size = curve(0, 12, 1, 20), Transparency = curve(0, 1, 0.3, 0.93, 0.7, 0.93, 1, 1), Speed = NumberRange.new(0.3, 1), RotSpeed = NumberRange.new(-6, 6), Rotation = NumberRange.new(0, 360),
	}, mist)
	local function fresh(f, eye, high)
		f.X, f.Z = eye.X + rng:NextNumber(-REACH, REACH), eye.Z + rng:NextNumber(-REACH, REACH)
		f.Y = eye.Y + (high and rng:NextNumber(12, 24) or rng:NextNumber(-8, 24))
		f.Phase, f.Spin = rng:NextNumber(0, 6), rng:NextNumber(0.6, 2)
	end
	local function weather()
		local eye = Workspace.CurrentCamera.CFrame.Position
		local found
		for _, h in ipairs(homes) do
			local dx, dz = eye.X - h.At.X, eye.Z - h.At.Z
			if dx * dx + dz * dz < 340 * 340 then found = h.Air end
		end
		if found ~= air then
			air = found
			haze.Enabled = air ~= nil
			for i = 1, COUNT do
				flakes[i] = flakes[i] or {}
				if air then
					parts[i].Size, parts[i].Color = air.Size, air.Color[i % 2 + 1]
					fresh(flakes[i], eye, false)
				else
					frames[i] = CFrame.new(0, -500, 0)
				end
			end
			if not air then Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
		end
		if not air then return end
		-- Sous un toit, rien ne tombe
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { folder, player.Character }
		covered = Workspace:Raycast(eye, Vector3.new(0, 45, 0), params) ~= nil
		haze.Enabled = not covered
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		mist.CFrame = CFrame.new((root and root.Position or eye) + Vector3.new(0, 1, 0))
	end

	-- Les grands feux respirent : leur lumière monte et retombe, jamais deux fois pareil
	local glows = {}
	local function embers(t)
		for i, l in ipairs(glows) do l.Brightness = (l:GetAttribute("Force") or 1) * (1 + 0.16 * math.sin(t * 2.1 + i) + 0.2 * math.noise(t * 3.4, i * 7.3)) end
	end
	local function hearths()
		local eye = Workspace.CurrentCamera.CFrame.Position
		table.clear(glows)
		for _, l in ipairs(CollectionService:GetTagged("Braise")) do
			local bed = l.Parent
			if #glows < 8 and bed and (bed.Position - eye).Magnitude < 260 then table.insert(glows, l) end
		end
	end
	-- Encens et drapeaux : les objets marqués par le décor, les plus proches seulement
	local smokes, cloths = {}, {}
	local function gather()
		local eye = Workspace.CurrentCamera.CFrame.Position
		for part, emitter in pairs(smokes) do
			if not part.Parent or (part.Position - eye).Magnitude > 150 then
				emitter:Destroy()
				smokes[part] = nil
			end
		end
		local n = 0
		for _ in pairs(smokes) do n += 1 end
		for _, part in ipairs(CollectionService:GetTagged("Encens")) do
			if n < 10 and not smokes[part] and (part.Position - eye).Magnitude < 130 then
				n += 1
				smokes[part] = make("ParticleEmitter", {
					Name = "FumeeEncens", Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(226, 224, 222)), LightEmission = 0.1, Rate = 4, Lifetime = NumberRange.new(3, 5),
					Size = curve(0, 0.3, 1, 3), Transparency = curve(0, 0.65, 0.5, 0.85, 1, 1), Speed = NumberRange.new(1.5, 2.5), SpreadAngle = Vector2.new(8, 8), Acceleration = Vector3.new(0.5, 0.3, 0.2), RotSpeed = NumberRange.new(-20, 20),
				}, part)
			end
		end
		local list = {}
		for _, part in ipairs(CollectionService:GetTagged("Vent")) do
			local d = (part.Position - eye).Magnitude
			if d < 130 then table.insert(list, { Part = part, D = d }) end
		end
		table.sort(list, function(x, y) return x.D < y.D end)
		local keep = {}
		for i = 1, math.min(#list, Q.Low and 8 or 18) do
			local part = list[i].Part
			keep[part] = cloths[part] or part.CFrame
		end
		for part, rest in pairs(cloths) do if not keep[part] and part.Parent then part.CFrame = rest end end
		cloths = keep
	end

	local turn = 0
	RunService.Heartbeat:Connect(function(dt)
		turn += dt
		if turn > 0.5 then
			turn = 0
			tend()
			weather()
			gather()
			hearths()
		end
		local t = os.clock()
		embers(t)
		for part, rest in pairs(cloths) do
			local h = part.Size.Y / 2
			local gust = 0.05 + 0.03 * math.sin(t * 0.6)
			part.CFrame = rest * CFrame.new(0, h, 0) * CFrame.Angles(math.sin(t * 1.9 + rest.X) * gust, 0, math.sin(t * 1.3 + rest.Z) * gust * 0.5) * CFrame.new(0, -h, 0)
		end
		if not air then return end
		local eye = Workspace.CurrentCamera.CFrame.Position
		for i, f in ipairs(flakes) do
			f.Y -= air.Fall * dt
			f.X += (air.Drift + math.sin(t * 1.3 + f.Phase) * 1.6) * dt
			f.Z += math.cos(t * 0.9 + f.Phase) * 1.8 * dt
			if f.Y < eye.Y - 14 or math.abs(f.X - eye.X) > REACH or math.abs(f.Z - eye.Z) > REACH then fresh(f, eye, true) end
			frames[i] = (covered or Q.Low and i > 16) and CFrame.new(0, -500, 0) or CFrame.new(f.X, f.Y, f.Z) * CFrame.Angles(t * f.Spin + f.Phase, f.Phase, t * f.Spin * 0.7)
		end
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end
return Q
