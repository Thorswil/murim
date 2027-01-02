--[[
	JEU MURIM - Arène de test, version 41b
	À coller dans la Command Bar de Roblox Studio, en mode ÉDITION, dans un NOUVEAU projet Baseplate.
	Relançable : supprime d'abord l'ancienne arène. Ctrl+Z annule l'installation.
]]
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local Lighting = game:GetService("Lighting")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

if game:GetService("RunService"):IsRunning() then
	error("Arrête le Play et relance ce script en mode Édition.")
end
if Workspace:FindFirstChild("PoolHall") or ReplicatedStorage:FindFirstChild("DrainConfig") then
	error("Ce projet contient Drain It All. Ouvre un nouveau projet Baseplate pour l'arène murim.")
end

ChangeHistoryService:SetWaypoint("Avant l'arène murim")

local function removeIfExists(parent, name)
	local old = parent:FindFirstChild(name)
	while old do
		old:Destroy()
		old = parent:FindFirstChild(name)
	end
end
-- Deux installations lancées coup sur coup posaient tout en double : seule la dernière va au bout
local turn = game:GetService("HttpService"):GenerateGUID(false)
ReplicatedStorage:SetAttribute("MurimInstallation", turn)
print("Arène murim : installation en cours. Ne relance rien avant le message de fin.")
-- Les anciennes montagnes gêneraient la nouvelle carte
if Workspace:FindFirstChild("MurimArena") then Workspace.Terrain:Clear() end
removeIfExists(Workspace, "MurimArena")
removeIfExists(ReplicatedStorage, "Murim")
removeIfExists(ServerScriptService, "MurimServeur")
removeIfExists(StarterPlayer.StarterPlayerScripts, "MurimClient")
for _, n in ipairs({ "MurimAtmosphere", "MurimCouleurs", "MurimLueur" }) do removeIfExists(Lighting, n) end
for _, d in ipairs(Workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then d:Destroy() end
end

StarterPlayer.EnableMouseLockOption = false -- Maj gauche sert à esquiver

local folder = Instance.new("Folder")
folder.Name = "Murim"
local config = Instance.new("ModuleScript")
config.Name = "Config"
config.Source = [==[
@@CONFIG@@]==]
config.Parent = folder
local builder = Instance.new("ModuleScript")
builder.Name = "Build"
builder.Source = [==[
@@BUILD@@]==]
builder.Parent = folder
folder.Parent = ReplicatedStorage
local Config = require(config) :: any
local Build = require(builder) :: any

local rng = Random.new(7)
local arena = Instance.new("Folder")
arena.Name = "MurimArena"
local decor = Instance.new("Model")
decor.Name = "Decor"
decor.Parent = arena
local fighters = Instance.new("Folder")
fighters.Name = "Combattants"
fighters.Parent = arena

local C = Build.Colors
local WOOD, DARK, RED, STONE, WHITE = C.Wood, C.Dark, C.Red, C.Stone, C.White
local M = Enum.Material
local function part(size, cf, color, material, props, parent) return Build.part(parent or decor, size, cf, color, material, props) end
local function cylinder(height, radius, cf, color, material, parent) return Build.cylinder(parent or decor, height, radius, cf, color, material) end
local function roof(center, width, depth, rise) Build.roof(decor, center, width, depth, rise) end

-- Sol : herbe puis cour en pierre
part(Vector3.new(1700, 0.4, 1700), CFrame.new(0, 0, 0), Color3.fromRGB(96, 122, 70), M.Grass, { Name = "Sol" }, arena)
part(Vector3.new(130, 0.6, 130), CFrame.new(0, 0.2, 0), STONE, M.Cobblestone)
part(Vector3.new(14, 0.7, 60), CFrame.new(0, 0.2, 33), Color3.fromRGB(190, 184, 172), M.Slate)

-- Estrade de combat
cylinder(1.4, 28.5, CFrame.new(0, 0.3, -20), DARK, M.Wood)
cylinder(1.5, 27, CFrame.new(0, 0.35, -20), WOOD, M.WoodPlanks)
cylinder(1.52, 6, CFrame.new(0, 0.35, -20), WHITE, M.SmoothPlastic)
cylinder(1.54, 5.2, CFrame.new(0, 0.35, -20), RED, M.SmoothPlastic)

-- Murs de la cour, avec une ouverture au sud
local function wall(cf, length)
	part(Vector3.new(length, 9, 2), cf * CFrame.new(0, 4.5, 0), WHITE, M.Plaster)
	part(Vector3.new(length, 1.5, 2.3), cf * CFrame.new(0, 0.9, 0), DARK, M.Wood)
	roof(cf * CFrame.new(0, 9, 0), length + 1, 5, 1.8)
	for x = -length / 2, length / 2, length / math.max(1, math.floor(length / 13)) do
		part(Vector3.new(1, 9, 2.6), cf * CFrame.new(x, 4.5, 0), RED, M.Wood)
	end
end
wall(CFrame.new(0, 0.4, -64), 128)
wall(CFrame.new(-64, 0.4, 0) * CFrame.Angles(0, math.pi / 2, 0), 128)
wall(CFrame.new(64, 0.4, 0) * CFrame.Angles(0, math.pi / 2, 0), 128)
wall(CFrame.new(-38, 0.4, 64), 52)
wall(CFrame.new(38, 0.4, 64), 52)

-- Portail
for _, x in ipairs({ -11, 11 }) do cylinder(17, 1.3, CFrame.new(x, 8.5, 64), RED, M.Wood) end
part(Vector3.new(28, 1.6, 2.4), CFrame.new(0, 14.5, 64), DARK, M.Wood)
roof(CFrame.new(0, 17, 64), 32, 11, 4)

-- Grand hall du dojo au nord
local hall = CFrame.new(0, 0.4, -84)
part(Vector3.new(74, 3, 28), hall * CFrame.new(0, 1.5, 0), STONE, M.Slate)
part(Vector3.new(64, 16, 20), hall * CFrame.new(0, 11, -2), WHITE, M.Plaster)
for x = -32, 32, 10.66 do cylinder(16, 1, hall * CFrame.new(x, 11, 11), RED, M.Wood) end
roof(hall * CFrame.new(0, 19, 0), 82, 36, 11)

-- L'étage cache une salle fermée. Seule entrée : une fenêtre entrouverte à l'arrière, au-dessus du toit.
local function panel(w, h, d, x, y, z, color, material, props) return part(Vector3.new(w, h, d), hall * CFrame.new(x, y, z), color, material, props) end
panel(46, 17, 0.8, 0, 33.5, 7, WHITE, M.Plaster)
for _, x in ipairs({ -23, 23 }) do panel(0.8, 17, 14, x, 33.5, 0, WHITE, M.Plaster) end
panel(8.75, 17, 0.8, -18.625, 33.5, -7, WHITE, M.Plaster)
panel(32.75, 17, 0.8, 6.625, 33.5, -7, WHITE, M.Plaster)
panel(4.5, 6.5, 0.8, -12, 28.25, -7, WHITE, M.Plaster)
panel(4.5, 4.5, 0.8, -12, 39.75, -7, WHITE, M.Plaster)
panel(46, 1, 13.2, 0, 31, 0, WOOD, M.WoodPlanks)
panel(46, 0.6, 14, 0, 41.8, 0, DARK, M.Wood)
roof(hall * CFrame.new(0, 42, 0), 58, 25, 9)
for _, z in ipairs({ -7.45, 7.45 }) do
	for x = -18, 18, 6 do
		if not (z < 0 and x == -12) then
			panel(4.4, 6, 0.2, x, 34.5, z, Color3.fromRGB(70, 60, 55), M.Wood)
			panel(0.3, 6, 0.3, x, 34.5, z, DARK, M.Wood)
			panel(4.4, 0.3, 0.3, x, 34.5, z, DARK, M.Wood)
		end
	end
end
-- Les deux volets, à peine écartés
for _, v in ipairs({ { -1, 0.35 }, { 1, 0.95 } }) do
	part(Vector3.new(2.2, 6, 0.2), hall * CFrame.new(-12 + v[1] * 2.25, 34.5, -7.5) * CFrame.Angles(0, v[1] * v[2], 0) * CFrame.new(-v[1] * 1.1, 0, 0),
		Color3.fromRGB(70, 60, 55), M.Wood, { CanCollide = false, CanQuery = false })
end

local secret = Build.model(arena, "Secret", true)
local function inside(size, x, y, z, color, material, props) return part(size, hall * CFrame.new(x, y, z), color, material, props, secret) end
inside(Vector3.new(24, 0.1, 6), 4, 31.55, 0, RED, M.Fabric)
-- L'épée, plantée sur son socle
inside(Vector3.new(4, 1.6, 3), 15, 32.3, 0, STONE, M.Slate)
local blade = inside(Vector3.new(0.42, 4.2, 0.12), 15, 35.4, 0, Color3.fromRGB(38, 36, 52), M.Metal, { Name = "Lame" })
inside(Vector3.new(0.08, 4, 0.14), 15.2, 35.4, 0, Color3.fromRGB(150, 215, 255), M.Neon, { Name = "LameFil" })
inside(Vector3.new(1.3, 0.2, 0.4), 15, 37.6, 0, C.Gold, M.Metal, { Name = "LameGarde" })
inside(Vector3.new(0.3, 1.1, 0.3), 15, 38.2, 0, DARK, M.Wood, { Name = "LameManche" })
-- L'élixir, sur une table basse
inside(Vector3.new(4, 1.4, 2.4), 4, 32.2, 4.4, DARK, M.Wood)
local flask = inside(Vector3.new(1.1, 1.1, 1.1), 4, 33.5, 4.4, Color3.fromRGB(90, 230, 190), M.Neon, { Name = "Elixir", Shape = Enum.PartType.Ball })
inside(Vector3.new(0.4, 0.7, 0.4), 4, 34.2, 4.4, C.Gold, M.Metal, { Name = "ElixirCol" })
for _, item in ipairs({ { blade, Config.Relic.Name, Color3.fromRGB(150, 215, 255) }, { flask, Config.Elixir.Name, Color3.fromRGB(90, 230, 190) } }) do
	Build.prompt(item[1], "Prendre", item[2], 1, 7).RequiresLineOfSight = true
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = item[3], 11, 0.9
	light.Parent = item[1]
end

-- Lanternes
local function lantern(pos) Build.lantern(decor, CFrame.new(pos)) end
for i = 0, 7 do
	local a = i / 8 * math.pi * 2 + math.pi / 8
	lantern(Vector3.new(math.cos(a) * 33, 0.5, -20 + math.sin(a) * 33))
end
for _, x in ipairs({ -10, 10 }) do lantern(Vector3.new(x, 0.5, 52)) end

-- Bambous derrière les murs
for _ = 1, 110 do
	local side = rng:NextInteger(1, 3)
	local x = side == 1 and rng:NextNumber(-110, -72) or side == 2 and rng:NextNumber(72, 110) or rng:NextNumber(-100, 100)
	local z = side == 3 and rng:NextNumber(76, 110) or rng:NextNumber(-70, 90)
	if not (side == 3 and math.abs(x) < 16) then
		local h = rng:NextNumber(22, 38)
		local cf = CFrame.new(x, h / 2, z) * CFrame.Angles(rng:NextNumber(-0.07, 0.07), 0, rng:NextNumber(-0.07, 0.07))
		cylinder(h, 0.45, cf, Color3.fromRGB(95, rng:NextInteger(140, 175), 70), M.SmoothPlastic).CanCollide = false
		part(Vector3.new(7, 5, 7), cf * CFrame.new(0, h * 0.42, 0), Color3.fromRGB(70, rng:NextInteger(125, 160), 60), M.Grass,
			{ Shape = Enum.PartType.Ball, CanCollide = false })
	end
end

-- Pruniers en fleurs dans la cour
for _, pos in ipairs({ Vector3.new(-48, 0.5, 48), Vector3.new(48, 0.5, 48), Vector3.new(-50, 0.5, -48), Vector3.new(50, 0.5, -48) }) do
	cylinder(11, 1, CFrame.new(pos + Vector3.new(0, 5.5, 0)) * CFrame.Angles(0, 0, 0.12), DARK, M.Wood)
	for _ = 1, 9 do
		local s = rng:NextNumber(4, 7)
		part(Vector3.new(s, s, s), CFrame.new(pos + Vector3.new(rng:NextNumber(-5, 5), rng:NextNumber(10, 15), rng:NextNumber(-5, 5))),
			Color3.fromRGB(245, rng:NextInteger(130, 175), rng:NextInteger(165, 195)), M.Grass, { Shape = Enum.PartType.Ball, CanCollide = false })
	end
end

-- Montagnes : le Mont de Fer, puis la chaîne au loin qui ferme la vallée
local terrain = Workspace.Terrain
local function mountain(x, z, height, radius)
	for k = 0, 7 do
		local f = k / 8
		terrain:FillCylinder(CFrame.new(x, height * (f + 1 / 16), z), height / 8 + 4, radius * (1 - f) + 6, f > 0.7 and M.Snow or M.Rock)
	end
end
mountain(375, -75, 190, 105)
local ledges = {}
for i = 0, 17 do
	local a = i / 18 * math.pi * 2 + rng:NextNumber(-0.06, 0.06)
	local dist = rng:NextNumber(760, 840)
	local height, radius = rng:NextNumber(200, 360), rng:NextNumber(135, 165)
	mountain(math.cos(a) * dist, math.sin(a) * dist, height, radius)
	-- Un flanc sur deux porte un haut plateau : une secte peut s'y installer, il faut grimper pour y aller
	if i % 2 == 0 then
		local top = rng:NextNumber(35, 95)
		local reach = dist - radius * (1 - top / height) - 90
		local spot = Vector3.new(math.cos(a) * reach, 0, math.sin(a) * reach)
		terrain:FillCylinder(CFrame.new(spot + Vector3.new(0, top / 2 - 4, 0)), top, 92, M.Rock)
		terrain:FillCylinder(CFrame.new(spot + Vector3.new(0, top - 4, 0)), 8, 90, M.LeafyGrass)
		table.insert(ledges, spot)
	end
end

-- Chemins
local roads = 0
for _, line in ipairs(Config.Roads) do
	for i = 2, line[2][1] < 1500 and #line - 1 or 0 do
		local a, b = Vector3.new(line[i][1], 0, line[i][2]), Vector3.new(line[i + 1][1], 0, line[i + 1][2])
		roads += 1
		part(Vector3.new(line[1], 0.3, (b - a).Magnitude + line[1] * 0.6), CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, 0.12 + roads * 0.006, 0), Color3.fromRGB(176, 152, 116), M.Ground)
	end
end

-- Falaises jumelles : pour s'entraîner à sauter d'un mur à l'autre
local gorge = Vector3.new(195, 0, -60)
for _, x in ipairs({ -9, 9 }) do
	part(Vector3.new(5, 46, 26), CFrame.new(gorge + Vector3.new(x, 23, 0)), Color3.fromRGB(125, 118, 112), M.Rock)
	part(Vector3.new(6, 1, 27), CFrame.new(gorge + Vector3.new(x, 46.4, 0)), Color3.fromRGB(100, 128, 74), M.Grass)
end
Build.write(part(Vector3.new(7, 3, 0.6), CFrame.new(gorge + Vector3.new(0, 3, 19)), DARK, M.Slate), "Falaises jumelles", Enum.NormalId.Back, C.Gold)

-- Ce qui pousse dans la nature s'efface quand une secte s'installe dessus
local nature = Instance.new("Folder")
nature.Name = "Nature"
nature.Parent = arena
local function plant(name, pos)
	local m = Build.model(nature, name)
	m:SetAttribute("X", pos.X)
	m:SetAttribute("Z", pos.Z)
	return m
end
local hqs = Instance.new("Folder")
hqs.Name = "Sieges"
hqs.Parent = arena

-- Poteau indicateur au carrefour : chaque planche pointe vers son lieu
local post = Vector3.new(13, 0, 118)
cylinder(12, 0.4, CFrame.new(post + Vector3.new(0, 6, 0)), DARK, M.Wood)
for i = 1, 4 do
	local place = Config.Places[i]
	local y = 11.4 - i * 1.7
	local at = CFrame.lookAt(post + Vector3.new(0, y, 0), Vector3.new(place.X, y, place.Z))
	local plank = part(Vector3.new(0.3, 1.4, 8), at * CFrame.new(0, 0, -4), WOOD, M.Wood)
	for _, face in ipairs({ Enum.NormalId.Left, Enum.NormalId.Right }) do
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency = UDim2.new(1, 0, 1, 0), 1
		l.Text, l.TextColor3, l.Font, l.TextSize = place.Name, WHITE, Enum.Font.GothamBlack, 30
		l.Parent = g
		g.Parent = plank
	end
end

-- Ville : une place et des maisons tout autour
local town = Config.Town
cylinder(0.8, 46, CFrame.new(town + Vector3.new(0, 0.2, 0)), STONE, M.Cobblestone)
for i = 0, 13 do
	local a = i / 14 * math.pi * 2 + math.pi / 14
	local spot = town + Vector3.new(math.cos(a) * 82, 0.2, math.sin(a) * 82)
	if math.abs(spot.X) > 22 then
		local cf = CFrame.lookAt(spot, Vector3.new(town.X, spot.Y, town.Z))
		local w, d = rng:NextNumber(17, 23), rng:NextNumber(14, 18)
		Build.house(decor, cf, w, d, rng:NextNumber(9, 11), i % 3 == 0 and RED or DARK, i % 2 == 0 and WHITE or Color3.fromRGB(214, 190, 155))
		if i % 2 == 0 then
			part(Vector3.new(w - 6, 5, d - 5), cf * CFrame.new(0, 14, 0), WHITE, M.Plaster)
			roof(cf * CFrame.new(0, 16.5, 0), w, d + 2, 5)
		end
	end
end
for i = 0, 7 do
	local a = i / 8 * math.pi * 2 + math.pi / 8
	lantern(town + Vector3.new(math.cos(a) * 43, 0.5, math.sin(a) * 43))
end
-- Grand prunier au centre
cylinder(1.6, 8, CFrame.new(town + Vector3.new(0, 1, 0)), STONE, M.Slate)
cylinder(18, 1.7, CFrame.new(town + Vector3.new(0, 9, 0)), DARK, M.Wood)
for _ = 1, 16 do
	local s = rng:NextNumber(7, 12)
	part(Vector3.new(s, s, s), CFrame.new(town + Vector3.new(rng:NextNumber(-10, 10), rng:NextNumber(17, 25), rng:NextNumber(-10, 10))),
		Color3.fromRGB(245, rng:NextInteger(130, 175), rng:NextInteger(165, 195)), M.Grass, { Shape = Enum.PartType.Ball, CanCollide = false })
end
-- Portail de la ville
for _, x in ipairs({ -11, 11 }) do cylinder(16, 1.2, CFrame.new(x, 8, 205), RED, M.Wood) end
part(Vector3.new(27, 1.5, 2.2), CFrame.new(0, 13.5, 205), DARK, M.Wood)
roof(CFrame.new(0, 15.5, 205), 31, 10, 3.6)

-- Étal du marchand
local market = Build.model(arena, "Marche", true)
local mk = CFrame.new(Config.Market)
part(Vector3.new(22, 0.6, 14), mk * CFrame.new(0, 0.4, 0), WOOD, M.WoodPlanks, nil, market)
for _, o in ipairs({ { -10, -6 }, { 10, -6 }, { -10, 6 }, { 10, 6 } }) do cylinder(9, 0.4, mk * CFrame.new(o[1], 5, o[2]), DARK, M.Wood, market) end
for i = -5, 5 do
	part(Vector3.new(2.2, 0.4, 17), mk * CFrame.new(i * 2.2, 9.6, 0) * CFrame.Angles(-0.12, 0, 0), i % 2 == 0 and RED or WHITE, M.Fabric, nil, market)
end
local counter = part(Vector3.new(14, 2.6, 2.5), mk * CFrame.new(0, 2, -3), DARK, M.Wood, { Name = "Table" }, market)
for i = -2, 2 do
	part(Vector3.new(1.8, 1.2, 1.6), mk * CFrame.new(i * 2.6, 3.9, -3), Color3.fromRGB(rng:NextInteger(120, 220), rng:NextInteger(90, 160), 60), M.Fabric, nil, market)
end
Build.prompt(counter, "Acheter ou vendre", "Marchand", 0, 14)
Build.write(part(Vector3.new(9, 2, 0.4), mk * CFrame.new(0, 8, -8.6), DARK, M.Wood, nil, market), "Marché", Enum.NormalId.Front, C.Gold)

-- Atelier du charpentier
local joiner = Build.model(arena, "Charpentier", true)
local jc = CFrame.lookAt(Config.Carpenter, Config.Town + Vector3.new(0, 0, 0))
part(Vector3.new(18, 0.6, 14), jc * CFrame.new(0, 0.5, 0), WOOD, M.WoodPlanks, nil, joiner)
for _, o in ipairs({ { -8, -6 }, { 8, -6 }, { -8, 6 }, { 8, 6 } }) do cylinder(9, 0.45, jc * CFrame.new(o[1], 5, o[2]), DARK, M.Wood, joiner) end
Build.roof(joiner, jc * CFrame.new(0, 9.6, 0), 21, 17, 4)
local bench = part(Vector3.new(9, 2.4, 2.6), jc * CFrame.new(0, 2, -3), WOOD, M.WoodPlanks, { Name = "Table" }, joiner)
for i = 0, 5 do cylinder(11, 0.55, jc * CFrame.new(-4 + i % 3 * 1.2, 1.4 + math.floor(i / 3) * 1.1, 5) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(150, 105, 65), M.Wood, joiner) end
part(Vector3.new(3, 0.2, 0.8), jc * CFrame.new(-2, 3.3, -3), Color3.fromRGB(190, 195, 200), M.Metal, nil, joiner)
Build.prompt(bench, "Parler", "Maître charpentier", 0, 14)
Build.write(part(Vector3.new(9, 1.8, 0.4), jc * CFrame.new(0, 8.6, -8.6), DARK, M.Wood, nil, joiner), "Charpentier", Enum.NormalId.Front, C.Gold)

-- Forêt de bambous
local grove = Config.Places[3]
for _ = 1, 230 do
	local a, r = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber(0.07, 1)) * 145
	local x, z = grove.X + math.cos(a) * r, grove.Z + math.sin(a) * r
	-- Laisse libres le camp et le chemin
	if Vector3.new(x + 350, 0, z - 10).Magnitude > 32 and not (x > -330 and math.abs(z - 60 * (x + 335) / 195 - 10) < 10) then
		local h = rng:NextNumber(26, 44)
		local cf = CFrame.new(x, h / 2, z) * CFrame.Angles(rng:NextNumber(-0.06, 0.06), 0, rng:NextNumber(-0.06, 0.06))
		local m = plant("Bambou", Vector3.new(x, 0, z))
		cylinder(h, 0.5, cf, Color3.fromRGB(95, rng:NextInteger(140, 175), 70), M.SmoothPlastic, m)
		part(Vector3.new(9, 6, 9), cf * CFrame.new(0, h * 0.43, 0), Color3.fromRGB(70, rng:NextInteger(125, 160), 60), M.Grass,
			{ Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = false }, m)
	end
end

-- Pins et rochers dans les prairies, loin des lieux et des chemins
local function isFree(pos)
	for _, place in ipairs(Config.Places) do
		if (pos - Vector3.new(place.X, 0, place.Z)).Magnitude < place.R + 12 then return false end
	end
	for _, spot in ipairs(ledges) do
		if (pos - spot).Magnitude < 100 then return false end
	end
	if (pos.X > 1000 and Config.PathDistance(pos.X - Config.Plains.X, pos.Z) or Config.RoadDistance(pos.X, pos.Z)) < 13 then return false end
	return true
end
for i = 1, 260 do
	local pos = Vector3.new(rng:NextNumber(-600, 600), 0, rng:NextNumber(-600, 600))
	if pos.Magnitude < 600 and isFree(pos) then
		local m = plant("Nature", pos)
		if i % 5 == 0 then
			local s = rng:NextNumber(4, 10)
			part(Vector3.new(s * 1.3, s, s), CFrame.new(pos + Vector3.new(0, s * 0.25, 0)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 3), 0), STONE, M.Rock, nil, m)
		else
			local h = rng:NextNumber(18, 32)
			cylinder(h, 0.9, CFrame.new(pos + Vector3.new(0, h / 2, 0)), DARK, M.Wood, m)
			for k = 0, 2 do
				local w = h * (0.5 - k * 0.12)
				part(Vector3.new(w, h * 0.17, w), CFrame.new(pos + Vector3.new(rng:NextNumber(-1.5, 1.5), h * (0.58 + k * 0.19), rng:NextNumber(-1.5, 1.5))),
					Color3.fromRGB(55, rng:NextInteger(95, 120), 65), M.Grass, { Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = k == 0 }, m)
			end
		end
	end
end

-- Ressources à récolter
local nodes = Instance.new("Folder")
nodes.Name = "Recoltes"
nodes.Parent = arena
for i = 1, 22 do
	local a, r = i / 22 * math.pi * 2, rng:NextNumber(45, 135)
	Build.node(nodes, "Bois", CFrame.new(grove.X + math.cos(a) * r, 0.2, grove.Z + math.sin(a) * r), rng, "Bambou mûr")
end
for i = 1, 26 do
	local a, r = i / 26 * math.pi * 2, rng:NextNumber(125, 140)
	local iron = i % 5 < 2
	Build.node(nodes, iron and "Fer" or "Pierre", CFrame.new(375 + math.cos(a) * r, 0.2, -75 + math.sin(a) * r), rng, iron and "Filon de fer" or "Pierre")
end

-- Camps de bandits
for _, camp in ipairs(Config.Camps) do
	local center = CFrame.new(camp.X, (camp.Y or 0) + 0.2, camp.Z)
	cylinder(0.3, 26, center, Color3.fromRGB(130, 108, 82), M.Ground)
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + 0.8
		Build.roof(decor, center * CFrame.new(math.cos(a) * 21, 0, math.sin(a) * 21) * CFrame.Angles(0, -a, 0), 11, 10, 7, nil, camp.Kind == "Culte" and Color3.fromRGB(110, 20, 28) or nil)
	end
	for i = 0, 5 do
		cylinder(3.4, 0.35, center * CFrame.Angles(0, i, 0) * CFrame.new(0, 0.7, 0) * CFrame.Angles(1.3, 0, 0), DARK, M.Wood)
	end
	local ember = part(Vector3.new(1.5, 0.6, 1.5), center * CFrame.new(0, 0.6, 0), Color3.fromRGB(255, 120, 40), M.Neon, { CanCollide = false })
	local flame = Instance.new("Fire")
	flame.Size, flame.Heat = 7, 9
	flame.Parent = ember
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness = Color3.fromRGB(255, 160, 95), 20, 0.9
	glow.Parent = ember
	part(Vector3.new(4, 3, 3), center * CFrame.new(9, 1.5, 6), WOOD, M.WoodPlanks)
	part(Vector3.new(3, 3, 3), center * CFrame.new(-8, 1.5, 9) * CFrame.Angles(0, 0.6, 0), WOOD, M.WoodPlanks)
end

-- Atelier
local shop = Instance.new("Model")
shop.Name = "Atelier"
shop.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
shop.Parent = arena
part(Vector3.new(18, 0.6, 14), CFrame.new(36, 0.7, 30), WOOD, M.WoodPlanks, nil, shop)
for _, o in ipairs({ { -8, -6 }, { 8, -6 }, { -8, 6 }, { 8, 6 } }) do
	cylinder(10, 0.5, CFrame.new(36 + o[1], 6, 30 + o[2]), RED, M.Wood, shop)
end
Build.roof(shop, CFrame.new(36, 11, 30), 22, 18, 5)
local desk = part(Vector3.new(8, 0.5, 3.5), CFrame.new(36, 3.4, 30), DARK, M.Wood, { Name = "Table" }, shop)
for _, x in ipairs({ -3.5, 3.5 }) do part(Vector3.new(0.5, 2.4, 3), CFrame.new(36 + x, 2.1, 30), DARK, M.Wood, nil, shop) end
part(Vector3.new(4, 0.1, 2.4), CFrame.new(36, 3.7, 30), WHITE, M.SmoothPlastic, nil, shop)
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Créer une technique"
prompt.ObjectText = "Atelier"
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = desk
prompt.Style, prompt.Exclusivity = Enum.ProximityPromptStyle.Custom, Enum.ProximityPromptExclusivity.OneGlobally
local function board(parent, size, cf, text)
	local plank = part(size, cf, DARK, M.Wood, nil, parent)
	for _, side in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do Build.write(plank, text, side, C.Gold) end
end
board(shop, Vector3.new(12, 2, 0.5), CFrame.new(36, 10.4, 21.4), "Atelier de techniques")

-- La Porte du murim : un grand anneau de pierre contre le mur est. Son voile s'allume à l'écran du joueur.
local gate = Build.model(arena, "PorteMurim", true)
local gc = CFrame.new(Config.Gate) * CFrame.Angles(0, math.pi / 2, 0)
part(Vector3.new(20, 1, 9), gc * CFrame.new(0, 0.5, 0), STONE, M.Slate, nil, gate)
part(Vector3.new(14, 0.5, 13), gc * CFrame.new(0, 0.25, 0), STONE, M.Slate, nil, gate)
for i = 0, 19 do
	local turn = gc * CFrame.new(0, 8, 0) * CFrame.Angles(0, 0, i / 20 * math.pi * 2)
	part(Vector3.new(2.7, 1.8, 2.6), turn * CFrame.new(0, 7.6, 0), i % 5 == 0 and RED or Color3.fromRGB(95, 92, 100), M.Slate, nil, gate)
end
cylinder(0.3, 6.8, gc * CFrame.new(0, 8, 0) * CFrame.Angles(math.pi / 2, 0, 0), Color3.fromRGB(30, 26, 40), M.SmoothPlastic, gate).Name = "Voile"
local veil = part(Vector3.new(1, 1, 1), gc * CFrame.new(0, 4, 0), DARK, M.SmoothPlastic, { Name = "Table", Transparency = 1, CanCollide = false, CanQuery = false }, gate)
Build.prompt(veil, "Franchir", "Porte du murim", 1, 13)
board(gate, Vector3.new(13, 2.6, 0.6), gc * CFrame.new(0, 18, 0), "Porte du murim")

-- Autel des sectes, devant le grand hall
local altar = Instance.new("Model")
altar.Name = "Autel"
altar.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
altar.Parent = arena
part(Vector3.new(12, 1, 7), CFrame.new(-36, 0.9, 30), STONE, M.Slate, nil, altar)
local stone = part(Vector3.new(6, 3, 2.6), CFrame.new(-36, 2.9, 30), DARK, M.Slate, { Name = "Table" }, altar)
cylinder(1.4, 0.9, CFrame.new(-36, 5.1, 30), Color3.fromRGB(200, 155, 60), M.Metal, altar)
local fire = Instance.new("Fire")
fire.Size, fire.Heat = 3, 5
fire.Parent = part(Vector3.new(0.5, 0.2, 0.5), CFrame.new(-36, 5.8, 30), DARK, M.Slate, { Transparency = 1 }, altar)
local altarPrompt = Instance.new("ProximityPrompt")
altarPrompt.ActionText = "Fonder ou gérer ta secte"
altarPrompt.ObjectText = "Autel des sectes"
altarPrompt.MaxActivationDistance = 12
altarPrompt.RequiresLineOfSight = false
altarPrompt.Parent = stone
altarPrompt.Style, altarPrompt.Exclusivity = Enum.ProximityPromptStyle.Custom, Enum.ProximityPromptExclusivity.OneGlobally
for _, x in ipairs({ -41, -31 }) do cylinder(8, 0.35, CFrame.new(x, 4.6, 33), RED, M.Wood, altar) end
board(altar, Vector3.new(11, 2, 0.5), CFrame.new(-36, 8.4, 33), "Autel des sectes")

-- Bannières, dessinées à l'écran de chaque joueur
local banners = Instance.new("Folder")
banners.Name = "Bannieres"
banners.Parent = arena
for _, x in ipairs({ -22, 22 }) do
	local b = part(Vector3.new(7, 13, 0.3), CFrame.new(x, 11, -62.4) * CFrame.Angles(0, math.pi, 0), RED, M.Fabric, { Name = "Banniere" }, banners)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 40
	g.Parent = b
end

-- Mannequins
local function dummy(pos, name, strikes) Build.dummy(fighters, CFrame.new(pos), name, strikes) end
for i = 0, 3 do dummy(Vector3.new(-52, 0.5, 4 + i * 8), "Mannequin", false) end
dummy(Vector3.new(-18, 0.5, 40), "Mannequin frappeur", true)

@@CITY@@
@@DOMAINS@@
@@SIEGE@@
@@WILDS@@
@@TERRAIN@@
-- Point d'apparition
local spawnPad = Instance.new("SpawnLocation")
spawnPad.Name = "MurimSpawn"
spawnPad.Anchored = true
spawnPad.Size = Vector3.new(12, 0.4, 8)
spawnPad.CFrame = CFrame.new(0, 0.6, 46)
spawnPad.Color, spawnPad.Material = RED, M.Fabric
spawnPad.TopSurface = Enum.SurfaceType.Smooth
spawnPad.Duration = 0
spawnPad.Parent = arena

if ReplicatedStorage:GetAttribute("MurimInstallation") ~= turn then
	arena:Destroy()
	error("Une installation plus récente a pris le relais : celle-ci s'arrête, rien n'est posé en double.")
end
-- Plus aucune attente d'ici à la fin : tout se pose d'un bloc, après un dernier ménage
removeIfExists(Workspace, "MurimArena")
removeIfExists(ServerScriptService, "MurimServeur")
removeIfExists(StarterPlayer.StarterPlayerScripts, "MurimClient")
arena.Parent = Workspace

-- Lumière de fin de journée
Lighting.ClockTime = 17.2
Lighting.Brightness = 2.2
Lighting.Ambient = Color3.fromRGB(62, 58, 66)
Lighting.ExposureCompensation = 0
Lighting.OutdoorAmbient = Color3.fromRGB(120, 105, 125)
Lighting.GlobalShadows = true
-- Le modèle Baseplate a déjà sa lueur et sa brume : deux effets à la fois éblouissent. On les met de côté, sans les effacer.
do
	local storage = game:GetService("ServerStorage")
	for _, d in ipairs(Lighting:GetChildren()) do
		if d:IsA("BloomEffect") or d:IsA("Atmosphere") or d:IsA("ColorCorrectionEffect") then
			local shelf = storage:FindFirstChild("AnciensEffets") or Instance.new("Folder")
			shelf.Name, shelf.Parent = "AnciensEffets", storage
			d.Parent = shelf
		end
	end
end
local atmosphere = Instance.new("Atmosphere")
atmosphere.Name = "MurimAtmosphere"
atmosphere.Density, atmosphere.Haze, atmosphere.Glare = 0.32, 1.6, 0.3
atmosphere.Color, atmosphere.Decay = Color3.fromRGB(240, 205, 185), Color3.fromRGB(150, 95, 110)
atmosphere.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "MurimCouleurs"
cc.Saturation, cc.Contrast = 0.06, 0.08
cc.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Name = "MurimLueur"
bloom.Intensity, bloom.Size, bloom.Threshold = 0.15, 14, 2.4
bloom.Parent = Lighting

-- Scripts du jeu
for _, n in ipairs({ "Action", "State", "Fx" }) do
	local r = Instance.new("RemoteEvent")
	r.Name = n
	r.Parent = folder
end
local workshop = Instance.new("RemoteFunction")
workshop.Name = "Workshop"
workshop.Parent = folder
local style = Instance.new("ModuleScript")
style.Name = "Style"
style.Source = [==[
@@STYLE@@]==]
style.Parent = folder

local dream = Instance.new("ModuleScript")
dream.Name = "Naissance"
dream.Source = [==[
@@BIRTH@@]==]
dream.Parent = folder

local people = Instance.new("ModuleScript")
people.Name = "Gens"
people.Source = [==[
@@PEOPLE@@]==]
people.Parent = folder

local spots = Instance.new("ModuleScript")
spots.Name = "Lieux"
spots.Source = [==[
@@LIEUX@@]==]
spots.Parent = folder

local folk = Instance.new("ModuleScript")
folk.Name = "Habitants"
folk.Source = [==[
@@FOLK@@]==]
folk.Parent = folder

-- La cultivation et les factions : données partagées, puis l'écran du joueur
for _, m in ipairs({
	{ "Cultivation", [==[
@@CULTIVATION@@]==] },
	{ "Factions", [==[
@@FACTIONS@@]==] },
	{ "Espions", [==[
@@ESPIONS@@]==] },
	{ "OmbresEcran", [==[
@@OMBRESECRAN@@]==] },
	{ "VoieEcran", [==[
@@VOIEECRAN@@]==] },
	{ "LigneeEcran", [==[
@@LIGNEEECRAN@@]==] },
	{ "CircuitEcran", [==[
@@CIRCUITECRAN@@]==] },
	{ "VfxSectes", [==[
@@VFXSECTES@@]==] },
	{ "VfxEcran", [==[
@@VFXECRAN@@]==] },
	{ "QiEcran", [==[
@@QIECRAN@@]==] },
	{ "SecretsEcran", [==[
@@SECRETSECRAN@@]==] },
	{ "JournalEcran", [==[
@@JOURNALECRAN@@]==] },
	{ "Qualite", [==[
@@QUALITE@@]==] },
	{ "ConfortEcran", [==[
@@CONFORTECRAN@@]==] },
	{ "EveilEcran", [==[
@@EVEILECRAN@@]==] },
	{ "Duel", [==[
@@DUEL@@]==] },
}) do
	local s = Instance.new("ModuleScript")
	s.Name, s.Source, s.Parent = m[1], m[2], folder
end

local server = Instance.new("Script")
server.Name = "MurimServeur"
server.Source = [==[
@@SERVER@@]==]
-- Ces modules restent sous le script du serveur : aucun joueur ne peut les lire
for _, m in ipairs({
	{ "Loi", [==[
@@LAW@@]==] },
	{ "Defis", [==[
@@SECTS@@]==] },
	{ "Metiers", [==[
@@TRADES@@]==] },
	{ "Tenue", [==[
@@TENUE@@]==] },
	{ "Chantiers", [==[
@@CHANTIERS@@]==] },
	{ "Services", [==[
@@SERVICES@@]==] },
	{ "Essais", [==[
@@ESSAIS@@]==] },
	{ "Adversaires", [==[
@@ADVERSAIRES@@]==] },
	{ "Voie", [==[
@@VOIE@@]==] },
	{ "Fiefs", [==[
@@FIEFS@@]==] },
	{ "Portes", [==[
@@PORTES@@]==] },
	{ "Ombres", [==[
@@OMBRES@@]==] },
	{ "Escouade", [==[
@@ESCOUADE@@]==] },
	{ "Formations", [==[
@@FORMATIONS@@]==] },
	{ "Maitres", [==[
@@MAITRES@@]==] },
	{ "Meridiens", [==[
@@MERIDIENS@@]==] },
	{ "Savoir", [==[
@@SAVOIR@@]==] },
	{ "Manuscrits", [==[
@@MANUSCRITS@@]==] },
	{ "Confort", [==[
@@CONFORT@@]==] },
	{ "Journal", [==[
@@JOURNAL@@]==] },
	{ "Eveil", [==[
@@EVEIL@@]==] },
	{ "Lignee", [==[
@@LIGNEE@@]==] },
	{ "Combat", [==[
@@COMBAT@@]==] },
	{ "Quartiers", [==[
@@QUARTIERS@@]==] },
}) do
	local s = Instance.new("ModuleScript")
	s.Name, s.Source, s.Parent = m[1], m[2], server
end
server.Parent = ServerScriptService

local client = Instance.new("LocalScript")
client.Name = "MurimClient"
client.Source = [==[
@@CLIENT@@]==]
for _, m in ipairs({
	{ "Outils", [==[
@@ECRANOUTILS@@]==] },
	{ "Affichage", [==[
@@ECRANAFFICHAGE@@]==] },
	{ "Commandes", [==[
@@ECRANCOMMANDES@@]==] },
	{ "Tactile", [==[
@@ECRANTACTILE@@]==] },
	{ "Gestes", [==[
@@ECRANGESTES@@]==] },
	{ "Menus", [==[
@@ECRANMENUS@@]==] },
	{ "Atelier", [==[
@@ECRANATELIER@@]==] },
	{ "MenuSecte", [==[
@@ECRANMENUSECTE@@]==] },
	{ "Ville", [==[
@@ECRANVILLE@@]==] },
	{ "Panneaux", [==[
@@ECRANPANNEAUX@@]==] },
	{ "Tableau", [==[
@@ECRANTABLEAU@@]==] },
	{ "Corps", [==[
@@ECRANCORPS@@]==] },
	{ "Effets", [==[
@@ECRANEFFETS@@]==] },
	{ "Reseau", [==[
@@ECRANRESEAU@@]==] },
	{ "Voyage", [==[
@@ECRANVOYAGE@@]==] },
	{ "Escalade", [==[
@@ECRANESCALADE@@]==] },
	{ "Placement", [==[
@@ECRANPLACEMENT@@]==] },
	{ "Bulles", [==[
@@ECRANBULLES@@]==] },
	{ "Photo", [==[
@@ECRANPHOTO@@]==] },
}) do
	local s = Instance.new("ModuleScript")
	s.Name, s.Source, s.Parent = m[1], m[2], client
end
client.Parent = StarterPlayer.StarterPlayerScripts
ReplicatedStorage:SetAttribute("MurimInstallation", nil)
local function copies(parent, name)
	local n = 0
	for _, o in ipairs(parent:GetChildren()) do if o.Name == name then n += 1 end end
	return n
end
local count = { copies(Workspace, "MurimArena"), copies(ServerScriptService, "MurimServeur"), copies(StarterPlayer.StarterPlayerScripts, "MurimClient") }
if count[1] == 1 and count[2] == 1 and count[3] == 1 then print("Contrôle : 1 arène, 1 serveur, 1 écran.") else warn("Contrôle : copies en trop (" .. table.concat(count, ", ") .. "). Recolle l'installateur une seule fois.") end

ChangeHistoryService:SetWaypoint("Installation de l'arène murim v41b")
print("Arène murim v41b installée ! Appuie sur Play.")
