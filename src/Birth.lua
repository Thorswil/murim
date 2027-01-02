-- La naissance : un court film joué à l'écran du joueur, sur une scène construite loin au-dessus de la vallée.
-- Chaque origine a son décor, sa naissance, son enfance et ses gestes. Rien ici ne change la partie.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local folder = script.Parent
local Config = require(folder:WaitForChild("Config"))
local Build = require(folder:WaitForChild("Build"))

local Birth = {}
local M = Enum.Material
local C = Build.Colors
local WOOD, DARK, RED, STONE, WHITE, GOLD = C.Wood, C.Dark, C.Red, C.Stone, C.White, C.Gold
local INK, PAPER = Color3.fromRGB(14, 11, 16), Color3.fromRGB(245, 238, 226)
local SKIN = Color3.fromRGB(235, 195, 165)
local O = CFrame.new(0, 2600, 0)
local BALL = { Shape = Enum.PartType.Ball }
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function at(x, y, z, turn) return O * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0) end

-- Figurants : les mêmes corps que les habitants
local figure = require(folder:WaitForChild("Gens")).Figure

------------------------------------------------------------------
-- Le joueur, enfant puis grand : une copie de son avatar. Sinon, un personnage simple.
------------------------------------------------------------------
-- Buste et tête : un angle négatif penche vers l'avant
local POSES = {}
function POSES.Walk(t)
	local k = math.sin(t * 7)
	return { RH = { 32 * k }, RK = { -18 - 18 * k }, LH = { -32 * k }, LK = { -18 + 18 * k }, RS = { -28 * k }, LS = { 28 * k }, RE = { 15 }, LE = { 15 }, W = { -3 } }
end
function POSES.Carry(t)
	local p = POSES.Walk(t * 0.8)
	p.RS, p.LS, p.RE, p.LE, p.W = { 65 }, { 65 }, { 35 }, { 35 }, { 6 }
	return p
end
function POSES.Sweep(t)
	local k = math.sin(t * 3)
	return { RS = { 45, 0, -25 + 20 * k }, LS = { 60, 0, 20 + 20 * k }, RE = { 30 }, LE = { 30 }, W = { -14, 22 * k }, N = { -12 } }
end
function POSES.Horse(t) -- posture du cavalier, coups de poing alternés
	local k = math.sin(t * 6)
	return {
		RH = { 62, 0, 28 }, RK = { -78 }, LH = { 62, 0, -28 }, LK = { -78 }, R = { 0, 0, 0, 0, -0.75, 0 },
		RS = { 45 + 45 * k }, RE = { 55 - 50 * k }, LS = { 45 - 45 * k }, LE = { 55 + 50 * k }, W = { 0, 12 * k },
	}
end
function POSES.Swing(t)
	local k = 0.5 + 0.5 * math.sin(t * 5)
	return { RS = { 40 + 130 * k, 0, 6 }, RE = { 25 * k }, LS = { 40 + 90 * k, 0, 14 }, LE = { 50 }, W = { -18 + 28 * k }, LH = { 32 }, LK = { -30 }, RH = { -18 } }
end
function POSES.Bow(t)
	local k = math.clamp(t * 1.2, 0, 1)
	return { W = { -55 * k }, N = { -15 * k }, RS = { 75, 0, -25 }, RE = { 60 }, LS = { 75, 0, 25 }, LE = { 60 } }
end
function POSES.Kneel() return { RH = { 85 }, RK = { -88 }, LH = { 0 }, LK = { -90 }, R = { 0, 0, 0, 0, -1.15, 0 }, W = { -14 }, N = { -14 }, RS = { 40, 0, -20 }, RE = { 60 }, LS = { 40, 0, 20 }, LE = { 60 } } end
function POSES.Table(t)
	local k = math.sin(t * 4)
	return { RH = { 85 }, RK = { -88 }, LH = { 85 }, LK = { -88 }, R = { 0, 0, 0, 0, -1.2, 0 }, RS = { 62, 0, 14 * k }, RE = { 30 }, LS = { 50 }, LE = { 45 }, N = { -18, 8 * k } }
end
function POSES.Hurt(t)
	local p = POSES.Kneel()
	p.W, p.N = { -28 + 3 * math.sin(t * 5) }, { -20 }
	return p
end

local function hero(parent, ctx, scale)
	local character = Players.LocalPlayer.Character
	local copy
	if character then
		local ok = pcall(function()
			local before = character.Archivable
			character.Archivable = true
			copy = character:Clone()
			character.Archivable = before
			for _, d in ipairs(copy:GetDescendants()) do
				if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Highlight") or d:IsA("BillboardGui") or d.Name == "ArmeMurim" or d.Name == "AuraMeditation" then d:Destroy() end
			end
			copy.Name = "Songe"
			local hum = copy:FindFirstChildOfClass("Humanoid")
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			hum.EvaluateStateMachine = false
			copy.HumanoidRootPart.Anchored = true
			for _, d in ipairs(copy:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch = false, false, false end end
			copy:ScaleTo(copy:GetScale() * scale)
			copy.Parent = parent
		end)
		if not ok then
			if copy then copy:Destroy() end
			copy = nil
		end
	end
	if not copy then
		local f = figure(parent, O, { Robe = rgb(120, 125, 135) }, scale * 0.95)
		return { Set = function(where, pose, t) f.Set(where, pose == "Bow" and 0.8 or 0) end }
	end
	local root = copy.HumanoidRootPart
	local hip = copy:FindFirstChildOfClass("Humanoid").HipHeight + root.Size.Y / 2
	if hip < 1.5 * scale then hip = 3 * scale end
	return {
		Model = copy,
		Set = function(where, pose, t)
			copy:PivotTo(where * CFrame.new(0, hip, 0) * root.CFrame:ToObjectSpace(copy:GetPivot()))
			local goal = POSES[pose](t)
			if goal.R then goal.R = { 0, 0, 0, 0, goal.R[5] * scale, 0 } end
			-- Les articulations que la pose ne cite pas reviennent au repos
			for _, id in ipairs({ "RS", "RE", "LS", "LE", "W", "N", "RH", "RK", "LH", "LK", "R" }) do goal[id] = goal[id] or { 0 } end
			ctx.applyPose(copy, goal, 1)
		end,
	}
end
-- Un bâton ou une épée dans la main du joueur
local function hold(h, size, color, material)
	local hand = h.Model and (h.Model:FindFirstChild("RightHand") or h.Model:FindFirstChild("Right Arm"))
	if not hand then return end
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material = size, color, material
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
	p.CFrame = hand.CFrame * CFrame.new(0, 0, -size.Z * 0.35)
	p.Parent = h.Model
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = hand, p, p
end

------------------------------------------------------------------
-- Décors
------------------------------------------------------------------
local function ground(set, color, material)
	Build.part(set, Vector3.new(500, 2, 500), at(0, -1, 0), color, material)
	-- Collines au loin
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		local size = 70 + (i * 37) % 60
		Build.part(set, Vector3.new(size * 1.6, size, size * 1.6), at(math.cos(a) * 210, -6, math.sin(a) * 210), rgb(70, 88, 92), M.SmoothPlastic, BALL)
	end
end
local function pine(set, x, z, h)
	Build.cylinder(set, h, 0.7, at(x, h / 2, z), DARK, M.Wood)
	for k = 0, 2 do Build.part(set, Vector3.new(9 - k * 2, 3.4, 9 - k * 2), at(x + k % 2, h * 0.55 + k * h * 0.2, z), rgb(48, 86, 62), M.Grass, BALL) end
end
local function crate(set, x, z, y) Build.part(set, Vector3.new(3, 3, 3), at(x, (y or 0) + 1.5, z, x * 13), WOOD, M.WoodPlanks) end
local function flagpole(set, x, z, color)
	Build.cylinder(set, 15, 0.3, at(x, 7.5, z), DARK, M.Wood)
	Build.part(set, Vector3.new(3.6, 9, 0.2), at(x + 2, 9.5, z), color, M.Fabric)
end

local STAGE = {}
function STAGE.Orphelin(set) -- un vieux temple sous la pluie
	ground(set, rgb(74, 84, 70), M.Ground)
	Build.house(set, at(0, 0, 18), 30, 16, 11, rgb(95, 45, 38), rgb(150, 142, 130))
	Build.part(set, Vector3.new(12, 0.4, 40), at(0, 0.1, -12), STONE, M.Cobblestone)
	for i = 0, 2 do Build.part(set, Vector3.new(12, 0.5 * (3 - i), 1.5), at(0, 0.25 * (3 - i), 8 - i * 1.5), STONE, M.Slate) end
	for _, x in ipairs({ -9, 9 }) do Build.lantern(set, at(x, 0, 2)) end
	for i = 0, 6 do pine(set, (i % 2 == 0 and -1 or 1) * (24 + i * 2), -14 + i * 7, 20 + i) end
	Build.part(set, Vector3.new(3, 1.6, 3), at(-14, 0.8, -4), rgb(110, 108, 104), M.Rock, BALL)
	Build.cylinder(set, 3, 0.9, at(13, 1.5, -6), WOOD, M.Wood) -- billot
end
function STAGE.Marchand(set) -- la cour d'une maison de commerce
	ground(set, rgb(168, 150, 118), M.Sand)
	Build.house(set, at(0, 0, 18), 34, 18, 12, RED, WHITE)
	Build.house(set, at(-34, 0, 4, 60), 20, 14, 10, DARK, rgb(214, 190, 155))
	Build.house(set, at(34, 0, 4, -60), 20, 14, 10, DARK, rgb(214, 190, 155))
	for _, p in ipairs({ { -14, 3 }, { -17, 3 }, { -15.5, 3, 3 }, { -15, 0 }, { 15, 4 }, { 18, 2 }, { 16, 4, 3 } }) do crate(set, p[1], p[2], p[3]) end
	for _, x in ipairs({ -8, 8 }) do Build.lantern(set, at(x, 0, 4)) end
	-- Table et pièces d'or
	Build.part(set, Vector3.new(7, 0.4, 3), at(0, 2.2, -4), WOOD, M.WoodPlanks)
	for _, x in ipairs({ -3, 3 }) do Build.part(set, Vector3.new(0.4, 2, 2.6), at(x, 1, -4), DARK, M.Wood) end
	for i = 0, 8 do Build.cylinder(set, 0.15 + i % 3 * 0.2, 0.28, at(-2.6 + i * 0.65, 2.5, -4 + (i % 2) * 0.7), rgb(255, 205, 80), M.Metal) end
	-- Chariot
	Build.part(set, Vector3.new(5, 0.5, 9), at(20, 2.4, -10), WOOD, M.WoodPlanks)
	for _, p in ipairs({ { 17, -13 }, { 23, -13 }, { 17, -7 }, { 23, -7 } }) do
		Build.part(set, Vector3.new(0.5, 4, 4), at(p[1], 2, p[2]), DARK, M.Wood, { Shape = Enum.PartType.Cylinder })
	end
	crate(set, 20, -11, 2.6)
end
function STAGE.Disciple(set) -- la cour d'une petite secte, à l'aube
	ground(set, rgb(98, 118, 74), M.Grass)
	Build.part(set, Vector3.new(54, 0.4, 44), at(0, 0.1, -4), STONE, M.Cobblestone)
	Build.house(set, at(0, 0, 24), 32, 16, 11, rgb(50, 90, 110), WHITE)
	for _, x in ipairs({ -22, 22 }) do flagpole(set, x, 12, rgb(60, 120, 145)) end
	for _, x in ipairs({ -12, 12 }) do Build.lantern(set, at(x, 0, 10)) end
	for i = 0, 5 do pine(set, (i % 2 == 0 and -1 or 1) * (34 + i), -20 + i * 8, 22) end
	for i = -1, 1 do -- râtelier d'armes
		Build.part(set, Vector3.new(0.2, 6, 0.2), at(-18 + i, 3, 6), WOOD, M.Wood)
	end
	Build.part(set, Vector3.new(4, 0.3, 0.3), at(-18, 4, 6.2), DARK, M.Wood)
end
function STAGE.Famille(set, color) -- la salle des ancêtres
	ground(set, rgb(90, 92, 88), M.Slate)
	Build.part(set, Vector3.new(50, 0.4, 60), at(0, 0.1, 0), rgb(92, 52, 40), M.WoodPlanks)
	Build.part(set, Vector3.new(9, 0.1, 54), at(0, 0.36, 0), color, M.Fabric)
	Build.part(set, Vector3.new(50, 20, 1), at(0, 10, 28), rgb(70, 42, 36), M.Wood)
	for _, x in ipairs({ -17, 17 }) do
		for z = -22, 22, 11 do Build.cylinder(set, 20, 1.1, at(x, 10, z), RED, M.Wood) end
		for z = -16, 16, 16 do Build.part(set, Vector3.new(0.2, 11, 5), at(x * 1.35, 12, z), color, M.Fabric) end
	end
	-- Autel : tablettes et bougies
	for row = 0, 2 do
		Build.part(set, Vector3.new(18 - row * 3, 1.6, 2), at(0, 0.8 + row * 1.6, 22 + row * 1.8), DARK, M.Wood)
		for i = -3 + row, 3 - row do
			Build.part(set, Vector3.new(1, 2.2, 0.3), at(i * 2.2, 2.7 + row * 1.6, 22 + row * 1.8), GOLD, M.Metal)
		end
	end
	for _, x in ipairs({ -11, 11 }) do Build.lantern(set, at(x, 0, 19)) end
	for _, x in ipairs({ -11, 11 }) do Build.lantern(set, at(x, 0, -6)) end
end
function STAGE.Route(set) -- le départ
	ground(set, rgb(104, 128, 78), M.Grass)
	Build.part(set, Vector3.new(11, 0.3, 300), at(0, 0.1, 0), rgb(170, 140, 100), M.Ground)
	for i = 0, 15 do pine(set, (i % 2 == 0 and -1 or 1) * (15 + (i * 7) % 16), -70 + i * 11, 17 + i % 5 * 2) end
	-- La grande ville au bout de la route
	Build.part(set, Vector3.new(130, 20, 5), at(0, 10, 126), rgb(150, 142, 134), M.Brick)
	Build.part(set, Vector3.new(15, 14, 5.6), at(0, 7, 126), rgb(40, 28, 26), M.Wood)
	for _, x in ipairs({ -40, 0, 40 }) do
		Build.part(set, Vector3.new(26, 9, 9), at(x, 24, 127), WHITE, M.Plaster)
		Build.roof(set, at(x, 28, 127), 33, 17, 8, RED)
	end
	for i = -4, 4 do Build.roof(set, at(i * 15, 20 + i % 3 * 4, 150), 14, 12, 5) end
end

------------------------------------------------------------------
-- Les plans du film
------------------------------------------------------------------
-- Un plan : Time, Title, Text, Clock (heure), Cam = { départ, arrivée, regard }, Make(set, x) renvoie Step(t, k)
-- La façade des décors regarde vers -Z : la caméra est donc du côté des Z négatifs.
local BACK = 180 -- tourné vers le décor
local function walk(h, from, to, turn, pose, time)
	return function(t, k) h.Set(O * CFrame.new(from:Lerp(to, k)) * CFrame.Angles(0, math.rad(turn), 0), pose, t) end
end
local function still(h, x, z, turn, pose) return function(t) h.Set(at(x, 0.3, z, turn), pose, t) end end

local function both(...)
	local list = { ... }
	return function(t, k) for _, f in ipairs(list) do f(t, k) end end
end
local function sway(f, amount) return function(t) f.Set(f.Home, (amount or 0.05) * math.sin(t * 2)) end end

local SHOTS = {}
function SHOTS.Orphelin(x)
	return {
		{
			Time = 7, Clock = 0.5, Rain = true, Title = "Une nuit de pluie", Text = "On te dépose devant le temple de Shaolin. Un moine ouvre.",
			Cam = { Vector3.new(-13, 5, -20), Vector3.new(-5, 3.2, -7), Vector3.new(0, 2, 3) },
			Make = function(set)
				Build.part(set, Vector3.new(2.6, 1.1, 1.8), at(0, 0.9, 0), rgb(165, 125, 75), M.WoodPlanks)
				Build.part(set, Vector3.new(1.7, 0.9, 1.1), at(0, 1.6, 0), PAPER, M.Fabric, BALL)
				local head = Build.part(set, Vector3.new(0.7, 0.7, 0.7), at(0.55, 1.9, -0.1), SKIN, M.SmoothPlastic, BALL)
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness, light.Parent = x.Glow, 13, 2.5, head
				local mother = figure(set, at(-3, 0, -4), { Robe = rgb(70, 72, 90), Hair = rgb(30, 26, 32) })
				local monk = figure(set, at(0, 1.4, 12), { Robe = rgb(190, 120, 55), Belt = rgb(110, 60, 35), Hair = false, Beard = rgb(200, 200, 200) })
				return function(t, k)
					-- Elle s'éloigne, puis le moine sort
					mother.Set(at(-3 - k * 10, 0, -4 - k * 22, 25), 0.12)
					local m = math.clamp((k - 0.35) / 0.45, 0, 1)
					monk.Set(at(0, 1.4 * (1 - m) + 0.3 * m, 12 - 9.4 * m), k > 0.8 and math.min(0.7, (k - 0.8) * 4) or 0)
				end
			end,
		},
		{
			Time = 2.8, Clock = 9, Title = "6 ans", Text = "Tu balaies la cour pour un bol de riz.", Scale = 0.5, Prop = "Balai",
			Cam = { Vector3.new(-7, 4, -14), Vector3.new(-4, 3, -10), Vector3.new(1, 2, -2) },
			Make = function(_, h) return still(h, 1, -2, 20, "Sweep") end,
		},
		{
			Time = 2.8, Clock = 17.5, Title = "10 ans", Text = "Tu portes le bois jusqu'au temple, matin et soir.", Scale = 0.68,
			Cam = { Vector3.new(12, 5, -16), Vector3.new(9, 4, -8), Vector3.new(0, 2.5, -3) },
			Make = function(set, h)
				local logs = {}
				for i = -1, 1 do logs[i + 2] = Build.cylinder(set, 3.4, 0.28, O, WOOD, M.Wood) end
				local go = walk(h, Vector3.new(0, 0.3, -20), Vector3.new(0, 0.3, 2), BACK, "Carry")
				return function(t, k)
					go(t, k)
					for i, log in ipairs(logs) do log.CFrame = at((0), 2.9 + (i == 2 and 0.5 or 0), -20 + 22 * k + 1.5 + (i - 2) * 0.5) end
				end
			end,
		},
		{
			Time = 3, Clock = 21.5, Title = "15 ans", Text = "La nuit, tu répètes en secret les gestes des moines.", Scale = 0.88,
			Cam = { Vector3.new(-9, 2.5, -12), Vector3.new(-5, 3, -11), Vector3.new(0, 3, -3) },
			Make = function(_, h) return still(h, 0, -3, 0, "Horse") end,
		},
	}
end
function SHOTS.Marchand(x)
	return {
		{
			Time = 7, Clock = 17.6, Title = "Un soir de bonnes affaires", Text = "Ton père pose sa balance. Pour une fois, il ne compte plus.",
			Cam = { Vector3.new(12, 7, -20), Vector3.new(4.5, 5, -9), Vector3.new(-0.5, 3.6, 4) },
			Make = function(set)
				local mother = figure(set, at(-1.4, 0.3, 4), { Robe = rgb(190, 70, 80), Belt = GOLD, Bundle = x.Glow, Cloth = rgb(255, 225, 150) })
				local father = figure(set, at(10, 0, 0, 70), { Robe = rgb(95, 60, 120), Belt = GOLD, Beard = rgb(40, 32, 30) }, 1.08)
				local clerk = figure(set, at(-9, 0, 1, -40), { Robe = rgb(120, 125, 110), Hat = true })
				return function(t, k)
					mother.Set(mother.Home, 0.06 * math.sin(t * 1.6) + 0.05)
					local m = math.clamp(k / 0.55, 0, 1)
					father.Set(at(10 - 8.2 * m, 0.3 * m, 0 + 3.2 * m, 70 + 10 * m), k > 0.6 and math.min(0.35, (k - 0.6) * 2) or 0)
					clerk.Set(clerk.Home, k > 0.5 and 0.5 or 0)
				end
			end,
		},
		{
			Time = 2.8, Clock = 11, Title = "6 ans", Text = "Tu comptes l'or avant de savoir lire.", Scale = 0.5,
			Cam = { Vector3.new(6, 5, -13), Vector3.new(3, 4, -10), Vector3.new(0, 2.2, -3) },
			Make = function(set, h)
				Build.cylinder(set, 1.7, 0.8, at(0, 1.05, -1.6), DARK, M.Wood) -- tabouret haut
				return function(t) h.Set(at(0, 1.3, -1.6), "Table", t) end
			end,
		},
		{
			Time = 2.8, Clock = 15, Title = "10 ans", Text = "Tu suis la caravane d'une région à l'autre.", Scale = 0.68, Stage = "Route",
			Cam = { Vector3.new(-14, 6, 6), Vector3.new(-11, 5, 16), Vector3.new(0, 2.5, 4) },
			Make = function(set, h)
				local cart = {}
				for _, d in ipairs({ { Vector3.new(5, 0.5, 9), 0, 2.4, 0 }, { Vector3.new(4, 3, 7), 0, 4.1, 0 } }) do
					table.insert(cart, { Build.part(set, d[1], O, WOOD, M.WoodPlanks), d[2], d[3], d[4] })
				end
				for _, d in ipairs({ { -2.8, -3 }, { 2.8, -3 }, { -2.8, 3 }, { 2.8, 3 } }) do
					table.insert(cart, { Build.part(set, Vector3.new(0.5, 4, 4), O, DARK, M.Wood, { Shape = Enum.PartType.Cylinder }), d[1], 2, d[2] })
				end
				local guard = figure(set, O, { Robe = rgb(80, 85, 95), Hat = true, Sword = true })
				local go = walk(h, Vector3.new(-3.8, 0.3, -6), Vector3.new(-3.8, 0.3, 8), BACK, "Walk")
				return function(t, k)
					go(t, k)
					local z = 2 + 14 * k
					for _, c in ipairs(cart) do c[1].CFrame = at(c[2] + 1.5, c[3] + 0.05 * math.sin(t * 9), z + c[4]) end
					guard.Set(at(1.5, 0.3 + 0.12 * math.abs(math.sin(t * 6)), z + 9, BACK), 0.05)
				end
			end,
		},
		{
			Time = 3, Clock = 18.3, Title = "15 ans", Text = "Des bandits prennent tout. Ton garde t'apprend à tenir une lame.", Scale = 0.88, Prop = "Epee",
			Cam = { Vector3.new(-10, 3, -15), Vector3.new(-6, 3, -13), Vector3.new(1.5, 3, -7) },
			Make = function(set, h)
				local guard = figure(set, at(5, 0, -7, 90), { Robe = rgb(80, 85, 95), Hat = true, Sword = true }, 1.05)
				return both(still(h, 0, -7, -90, "Swing"), function(t) guard.Set(at(5 + 0.3 * math.sin(t * 5), 0, -7, 90), 0.1 + 0.1 * math.sin(t * 5)) end)
			end,
		},
	}
end
function SHOTS.Disciple(x)
	local robe = { Robe = rgb(215, 222, 226), Belt = rgb(60, 120, 145) }
	return {
		{
			Time = 7, Clock = 6.4, Title = "À l'aube", Text = "Toute la secte se lève. Le vieux maître annonce ton nom.",
			Cam = { Vector3.new(0, 16, -34), Vector3.new(0, 6.5, -13), Vector3.new(0, 4, 8) },
			Make = function(set)
				local master = figure(set, at(0, 0.3, 8), { Robe = rgb(60, 120, 145), Belt = GOLD, Hair = rgb(225, 225, 225), Beard = rgb(230, 230, 230), Bundle = x.Glow }, 1.1)
				local steps = { function(t, k) master.Set(at(0, 0.3 + 0.5 * math.sin(math.clamp(k * 1.4, 0, 1) * math.pi / 2), 8), -0.12) end }
				for i = 0, 7 do
					local side = i % 2 == 0 and -1 or 1
					local f = figure(set, at(side * (6 + i % 4 * 0.5), 0.3, -6 + math.floor(i / 2) * 3.6, side * 90), robe)
					table.insert(steps, function(_, k) f.Set(f.Home, math.clamp((k - 0.45 - i * 0.03) * 5, 0, 0.8)) end)
				end
				return both(table.unpack(steps))
			end,
		},
		{
			Time = 2.8, Clock = 8, Title = "6 ans", Text = "Tu salues avant chaque leçon. Tout le monde te connaît.", Scale = 0.5,
			Cam = { Vector3.new(-9, 3, -9), Vector3.new(-6, 2.6, -7), Vector3.new(0, 2, -1) },
			Make = function(set, h)
				local master = figure(set, at(0, 0.3, 3.5), { Robe = rgb(60, 120, 145), Belt = GOLD, Hair = rgb(225, 225, 225), Beard = rgb(230, 230, 230) }, 1.05)
				return both(still(h, 0, -1.5, BACK, "Bow"), sway(master))
			end,
		},
		{
			Time = 2.8, Clock = 12, Title = "10 ans", Text = "Posture du cavalier, jusqu'à ce que les jambes tremblent.", Scale = 0.68,
			Cam = { Vector3.new(10, 3, -17), Vector3.new(5, 3, -15), Vector3.new(0, 2.4, -4) },
			Make = function(set, h)
				local steps = { still(h, 0, -5, 0, "Horse") }
				for _, px in ipairs({ -10, -5, 5, 10 }) do table.insert(steps, sway(figure(set, at(px, 0, -3), robe, 0.72), 0.12)) end
				return both(table.unpack(steps))
			end,
		},
		{
			Time = 3, Clock = 17, Title = "15 ans", Text = "Tu bats ton aîné. Le maître dit que la secte est devenue trop petite pour toi.", Scale = 0.88, Prop = "Baton",
			Cam = { Vector3.new(-12, 4, -14), Vector3.new(-7, 3, -13), Vector3.new(1.5, 3, -4) },
			Make = function(set, h)
				local rival = figure(set, at(4.5, 0.3, -4, 90), robe, 1)
				return both(still(h, 0, -4, -90, "Swing"), function(t, k) rival.Set(at(4.5 + 4 * k, 0.3, -4, 90), -0.5 * math.clamp(k * 2 - 0.6, 0, 1)) end)
			end,
		},
	}
end
function SHOTS.Famille(x)
	local family = Config.Families[x.Birth.Family or 1] or Config.Families[1]
	local robe = { Robe = family.Color, Belt = GOLD }
	return {
		{
			Time = 7, Clock = 14, Title = "La famille " .. family.Name, Text = "Devant les ancêtres, le patriarche te présente. Déjà, on compare ton Qi à celui des autres héritiers.",
			Cam = { Vector3.new(-9, 9, -30), Vector3.new(-2, 5.5, -7), Vector3.new(0, 4.5, 12) },
			Make = function(set)
				local chief = figure(set, at(0, 0.4, 14), { Robe = family.Color, Belt = GOLD, Hair = rgb(120, 118, 122), Beard = rgb(120, 118, 122), Bundle = x.Glow, Cloth = GOLD }, 1.2)
				local steps = { function(t, k) chief.Set(at(0, 0.4 + 0.4 * math.min(1, k * 1.6), 14), -0.1) end }
				for i = 0, 9 do
					local side = i % 2 == 0 and -1 or 1
					local f = figure(set, at(side * 8, 0.3, -12 + math.floor(i / 2) * 5, side * 90), robe)
					table.insert(steps, function(_, k) f.Set(f.Home * CFrame.new(0, -1.1 * math.clamp((k - 0.4) * 5, 0, 1), 0), math.clamp((k - 0.4) * 5, 0, 0.9)) end)
				end
				return both(table.unpack(steps))
			end,
		},
		{
			Time = 2.8, Clock = 9, Title = "6 ans", Text = "À genoux devant les ancêtres. On ne t'a pas demandé ton avis.", Scale = 0.5,
			Cam = { Vector3.new(5, 3, -2), Vector3.new(3, 2.4, 1), Vector3.new(0, 2.2, 10) },
			Make = function(_, h) return still(h, 0, 8, BACK, "Kneel") end,
		},
		{
			Time = 2.8, Clock = 13, Title = "10 ans", Text = "On te transmet " .. family.Art .. ". Une erreur, et on recommence tout.", Scale = 0.68, Prop = "Epee",
			Cam = { Vector3.new(-8, 3, -13), Vector3.new(-5, 3, -11), Vector3.new(0, 2.4, -2) },
			Make = function(set, h)
				local teacher = figure(set, at(4.5, 0.3, 1, 30), { Robe = family.Color, Belt = GOLD, Beard = rgb(60, 55, 60) }, 1.05)
				return both(still(h, 0, -2, 0, "Swing"), sway(teacher))
			end,
		},
		{
			Time = 3, Clock = 18, Title = "15 ans", Text = "Un héritier " .. family.Rival .. " t'humilie devant tous. Tu jures de revenir plus fort.", Scale = 0.88,
			Cam = { Vector3.new(-9, 2.5, -9), Vector3.new(-5, 2.2, -8), Vector3.new(1.5, 2.6, 0) },
			Make = function(set, h)
				local color = Color3.fromRGB(180, 60, 45)
				for _, f in ipairs(Config.Families) do if f.Name == family.Rival then color = f.Color end end
				local rival = figure(set, at(5, 0.3, 0, 90), { Robe = color, Belt = GOLD, Sword = true }, 1.08)
				return both(still(h, 0, 0, -90, "Hurt"), sway(rival, 0.08))
			end,
		},
	}
end

------------------------------------------------------------------
-- Projection
------------------------------------------------------------------
local playing = false
-- ctx : gui (affichage du jeu), applyPose, busy(actif). done() est appelé une seule fois, à la fin.
function Birth.Play(ctx, birth, done)
	if playing then return end
	playing = true
	local origin, talent = Config.Origins[birth.Origin], Config.Talents[birth.Talent]
	local family = Config.Families[birth.Family or 0]
	local camera = Workspace.CurrentCamera
	local clock = Lighting.ClockTime
	local skipped = false
	ctx.busy(true)
	ctx.gui.Enabled = false

	local screen = Instance.new("ScreenGui")
	screen.Name, screen.IgnoreGuiInset, screen.DisplayOrder, screen.ResetOnSpawn = "MurimNaissance", true, 60, false
	local function box(class, props)
		local o = Instance.new(class)
		for k, v in pairs(props) do (o :: any)[k] = v end
		o.Parent = screen
		return o
	end
	local function line(y, h, size, font, color)
		return box("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, y, 0), Size = UDim2.new(0.86, 0, 0, h), BackgroundTransparency = 1, Text = "", TextSize = size,
			Font = font, TextColor3 = color or PAPER, TextStrokeColor3 = INK, TextStrokeTransparency = 0.2, TextWrapped = true, ZIndex = 5,
		})
	end
	for _, y in ipairs({ 0, 0.88 }) do box("Frame", { Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0.12, 0), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 2 }) end
	local veil = box("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 4 })
	local title = line(0.13, 46, 38, Enum.Font.GothamBlack)
	local text = line(0.79, 52, 20, Enum.Font.GothamMedium)
	local skip = box("TextButton", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -16), Size = UDim2.new(0, 130, 0, 36), Text = "Passer (X)", Font = Enum.Font.GothamBold, TextSize = 15,
		TextColor3 = PAPER, BackgroundColor3 = Color3.fromRGB(60, 52, 58), BorderSizePixel = 0, ZIndex = 6,
	})
	skip.Activated:Connect(function() skipped = true end)
	local keys = UserInputService.InputBegan:Connect(function(input) if input.KeyCode == Enum.KeyCode.X then skipped = true end end)
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local world = Build.model(Workspace, "SongeNaissance")
	local rain = {}
	local step, from, to, look, started, length
	RunService:BindToRenderStep("MurimNaissance", Enum.RenderPriority.Camera.Value + 5, function()
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
		if not from then return end
		local k = math.clamp((os.clock() - started) / length, 0, 1)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 55
		camera.CFrame = CFrame.lookAt((O * CFrame.new(from:Lerp(to, k * k * (3 - 2 * k)))).Position, (O * CFrame.new(look)).Position)
		for i, drop in ipairs(rain) do
			local y = 26 - (os.clock() * 55 + i * 7.3) % 27
			drop.CFrame = at((i * 13.7) % 50 - 25, y, (i * 7.9) % 44 - 26)
		end
	end)
	local posing = RunService.Stepped:Connect(function()
		if not step then return end
		local t = os.clock() - started
		local ok, why = pcall(step, t, math.clamp(t / length, 0, 1))
		if not ok then
			warn("[Murim] Naissance :", why)
			step = nil
		end
	end)
	local function fade(goal, seconds) TweenService:Create(veil, TweenInfo.new(seconds), { BackgroundTransparency = goal }):Play() end
	local function pause(seconds)
		local limit = os.clock() + seconds
		while os.clock() < limit and not skipped do task.wait() end
	end

	local x = { Birth = birth, Glow = talent.Color }
	local set, stage, actors
	local function shoot(shot)
		step = nil
		local wanted = shot.Stage or birth.Origin
		if stage ~= wanted then
			if set then set:Destroy() end
			set, stage = Build.model(world, "Decor"), wanted
			STAGE[wanted](set, family and family.Color or RED)
		end
		if actors then actors:Destroy() end
		actors = Build.model(world, "Acteurs")
		for _, drop in ipairs(rain) do drop:Destroy() end
		rain = {}
		if shot.Rain then
			for i = 1, 110 do rain[i] = Build.part(actors, Vector3.new(0.05, 1.8, 0.05), O, rgb(170, 190, 215), M.SmoothPlastic, { CanCollide = false, CastShadow = false, Transparency = 0.45 }) end
		end
		local h
		if shot.Scale then
			h = hero(actors, ctx, shot.Scale)
			if shot.Prop == "Epee" then
				hold(h, Vector3.new(0.12, 0.35, 3.4) * shot.Scale, rgb(215, 225, 235), M.Metal)
			elseif shot.Prop then
				hold(h, Vector3.new(0.22, 0.22, 5) * shot.Scale, WOOD, M.Wood)
			end
		end
		local made = shot.Make(actors, h)
		Lighting.ClockTime = shot.Clock
		title.Text, text.Text = shot.Title, shot.Text
		from, to, look, length, started = shot.Cam[1], shot.Cam[2], shot.Cam[3], shot.Time, os.clock()
		step = made
		fade(1, 0.35)
		pause(shot.Time - 0.3)
		fade(0, 0.3)
		pause(0.32)
	end

	local ok, why = pcall(function()
		title.Text, text.Text = "", "La porte t'avale. La vallée, le maître, tes combats… tout cela n'était qu'une vie passée."
		pause(3)
		for _, shot in ipairs(SHOTS[birth.Origin](x)) do
			if skipped then break end
			shoot(shot)
		end
		if not skipped then
			shoot({
				Time = 5, Clock = 16.8, Stage = "Route", Title = "16 ans", Scale = 1,
				Text = "Tu connais les bases : te voilà artiste martial. Mortel, encore. La ville est au bout de la route.",
				Cam = { Vector3.new(7, 3.5, -34), Vector3.new(3, 6, -40), Vector3.new(0, 7, 20) },
				Make = function(_, h) return walk(h, Vector3.new(0, 0.3, -26), Vector3.new(0, 0.3, -8), BACK, "Walk") end,
			})
		end
	end)
	if not ok then warn("[Murim] Naissance interrompue :", why) end

	-- Le destin, lisible même si l'on a passé le film
	step = nil
	skipped = false
	skip.Text = "Continuer (X)"
	veil.BackgroundTransparency = 0
	title.Position, text.Position, text.Size = UDim2.new(0.5, 0, 0.3, 0), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0.86, 0, 0, 80)
	title.Text = Config.OriginText(birth)
	text.Text = origin.Perk .. (family and "\nRivaux : la famille " .. family.Rival .. "." or "")
	local gift = line(0.41, 34, 26, Enum.Font.GothamBold, talent.Color)
	gift.Text = "Talent : " .. talent.Name .. (talent.Gain > 1 and "   ·   progression +" .. math.floor((talent.Gain - 1) * 100 + 0.5) .. " %" or "")
	local body = ctx.body ~= "Ordinaire" and Config.Constitutions[ctx.body or ""]
	if body then line(0.6, 70, 22, Enum.Font.GothamBold, body.Color).Text = body.Name .. ", constitution " .. body.Tier .. "\n" .. body.Text end
	done()
	pause(5)

	RunService:UnbindFromRenderStep("MurimNaissance")
	posing:Disconnect()
	keys:Disconnect()
	world:Destroy()
	Lighting.ClockTime = clock
	camera.FieldOfView = 70
	camera.CameraType = Enum.CameraType.Custom
	local character = Players.LocalPlayer.Character
	camera.CameraSubject = character and character:FindFirstChildOfClass("Humanoid") or camera.CameraSubject
	ctx.gui.Enabled = true
	ctx.busy(false)
	title.Text, text.Text, gift.Text = "", "", ""
	skip.Visible = false
	fade(1, 0.8)
	task.delay(1, function() screen:Destroy() end)
	playing = false
end

Birth.Shots, Birth.Stage, Birth.Poses, Birth.Hero = SHOTS, STAGE, POSES, hero -- pour les essais
Birth.Figure = figure -- les habitants utilisent les mêmes personnages
return Birth
