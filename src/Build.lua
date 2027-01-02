-- Pièces de construction, partagées par l'installateur (décor) et le serveur (quartiers généraux)
local Build = {}
local M = Enum.Material

local WOOD, DARK, RED = Color3.fromRGB(120, 70, 45), Color3.fromRGB(58, 34, 28), Color3.fromRGB(150, 30, 30)
local STONE, ROOF, WHITE = Color3.fromRGB(165, 160, 152), Color3.fromRGB(38, 44, 58), Color3.fromRGB(232, 224, 208)
local GOLD = Color3.fromRGB(200, 155, 60)
Build.Colors = { Wood = WOOD, Dark = DARK, Red = RED, Stone = STONE, Roof = ROOF, White = WHITE, Gold = GOLD }

-- Couleurs choisies par le chef de secte pour ses toits et ses murs
local look = { Roof = ROOF, Wall = WHITE }

function Build.part(parent, size, cf, color, material, props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material or M.SmoothPlastic
	for k, v in pairs(props or {}) do (p :: any)[k] = v end
	p.Parent = parent
	return p
end
local part = Build.part

function Build.cylinder(parent, height, radius, cf, color, material, props)
	props = props or {}
	props.Shape = Enum.PartType.Cylinder
	return part(parent, Vector3.new(height, radius * 2, radius * 2), cf * CFrame.Angles(0, 0, math.pi / 2), color, material, props)
end
local cylinder = Build.cylinder

function Build.model(parent, name, persistent)
	local m = Instance.new("Model")
	m.Name = name
	if persistent then m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end
	m.Parent = parent
	return m
end

-- Texte flottant au-dessus d'une pièce
function Build.sign(target, text, offset, size, distance)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Panneau"
	bb.Size = UDim2.new(0, 230, 0, 40)
	bb.StudsOffset = offset
	bb.MaxDistance = distance or 70
	local l = Instance.new("TextLabel")
	l.Name = "Texte"
	l.Size = UDim2.new(1, 0, 1, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = WHITE
	l.TextStrokeTransparency = 0.1
	l.Font = Enum.Font.GothamBlack
	l.TextSize = size or 20
	l.Parent = bb
	bb.Parent = target
	return l
end

function Build.prompt(target, action, object, hold, distance)
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = action, object
	p.HoldDuration = hold or 0
	p.MaxActivationDistance = distance or 12
	p.RequiresLineOfSight = false
	-- Bulle dessinée par le jeu, et une seule à la fois à l'écran
	p.Style, p.Exclusivity = Enum.ProximityPromptStyle.Custom, Enum.ProximityPromptExclusivity.OneGlobally
	p.Parent = target
	return p
end

-- Texte peint sur une face d'une planche : il suit l'objet et ne passe jamais devant autre chose
function Build.write(target, text, face, color, image)
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = "Peinture", face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0.4, 260
	if image then -- la vraie image d'une secte (Config.EmblemImage) remplace le signe peint
		local pic = Instance.new("ImageLabel")
		pic.Name, pic.AnchorPoint, pic.Position, pic.Size = "Embleme", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0.94, 0, 0.94, 0)
		pic.BackgroundTransparency, pic.Image, pic.ScaleType = 1, image, Enum.ScaleType.Fit
		local square, mask = Instance.new("UIAspectRatioConstraint"), Instance.new("UICorner") -- toujours carré, donc un masque bien rond
		mask.CornerRadius = UDim.new(0.5, 0)
		square.Parent, mask.Parent = pic, pic
		pic.Parent, g.Parent = g, target
		return pic
	end
	local l = Instance.new("TextLabel")
	l.Name = "Texte"
	l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0.92, 0, 0.78, 0)
	l.BackgroundTransparency, l.TextScaled = 1, true
	l.Text, l.TextColor3, l.Font = text, color or WHITE, Enum.Font.GothamBlack
	l.Parent = g
	g.Parent = target
	return l
end

-- Toit à deux pans, posé sur un centre
function Build.roof(parent, center, width, depth, rise, ridge, tile)
	local slope = math.atan2(rise, depth / 2)
	local len = math.sqrt(rise * rise + depth * depth / 4) + 1.5
	for _, s in ipairs({ -1, 1 }) do
		part(parent, Vector3.new(width, 0.7, len), center * CFrame.new(0, rise / 2, s * depth / 4) * CFrame.Angles(s * slope, 0, 0), tile or look.Roof, M.Slate)
	end
	part(parent, Vector3.new(width + 1, 0.9, 1.2), center * CFrame.new(0, rise + 0.3, 0), ridge or DARK, M.Wood)
end

function Build.lantern(parent, cf)
	cylinder(parent, 6, 0.25, cf * CFrame.new(0, 3, 0), DARK, M.Wood)
	local l = part(parent, Vector3.new(1.8, 2.2, 1.8), cf * CFrame.new(0, 6.6, 0), Color3.fromRGB(214, 92, 50), M.Neon)
	part(parent, Vector3.new(2.4, 0.4, 2.4), cf * CFrame.new(0, 7.9, 0), DARK, M.Wood)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 190, 135), 16, 0.7
	light.Parent = l
end

-- Maison où l'on peut entrer. La porte est du côté -Z.
function Build.house(parent, cf, width, depth, height, accent, wallColor, tile)
	local wall = wallColor or look.Wall
	part(parent, Vector3.new(width + 3, 1, depth + 3), cf * CFrame.new(0, 0.5, 0), STONE, M.Slate)
	part(parent, Vector3.new(width, height, 0.8), cf * CFrame.new(0, 1 + height / 2, depth / 2), wall, M.Plaster)
	for _, s in ipairs({ -1, 1 }) do
		part(parent, Vector3.new(0.8, height, depth), cf * CFrame.new(s * width / 2, 1 + height / 2, 0), wall, M.Plaster)
		local side = (width - 9) / 2
		part(parent, Vector3.new(side, height, 0.8), cf * CFrame.new(s * (4.5 + side / 2), 1 + height / 2, -depth / 2), wall, M.Plaster)
		for _, z in ipairs({ -1, 1 }) do
			part(parent, Vector3.new(1.3, height, 1.3), cf * CFrame.new(s * width / 2, 1 + height / 2, z * depth / 2), accent, M.Wood)
		end
		part(parent, Vector3.new(0.9, height, 1.1), cf * CFrame.new(s * 4.5, 1 + height / 2, -depth / 2), DARK, M.Wood)
	end
	part(parent, Vector3.new(9, math.max(0.6, height - 8), 0.8), cf * CFrame.new(0, 1 + (height + 8) / 2, -depth / 2), DARK, M.Wood)
	Build.roof(parent, cf * CFrame.new(0, 1 + height, 0), width + 6, depth + 7, depth * 0.3, accent, tile)
	for _, s in ipairs({ -1, 1 }) do
		for _, e in ipairs({ -1, 1 }) do
			part(parent, Vector3.new(0.7, depth * 0.29, depth / 2 + 3.2), cf * CFrame.new(e * (width / 2 - 0.1), 1 + height + depth * 0.145, s * (depth / 4 + 1.6)) * CFrame.Angles(0, s > 0 and math.pi or 0, 0), wall, M.Plaster, { Shape = Enum.PartType.Wedge })
		end
	end
end

-- Mannequin d'entraînement
function Build.dummy(parent, cf, name, strikes)
	local m = Instance.new("Model")
	m.Name = name
	local straw = strikes and Color3.fromRGB(165, 60, 45) or Color3.fromRGB(205, 170, 105)
	local root = part(m, Vector3.new(2, 3, 1.4), cf * CFrame.new(0, 3.4, 0), straw, M.Fabric, { Name = "HumanoidRootPart" })
	part(m, Vector3.new(1.4, 1.4, 1.4), cf * CFrame.new(0, 5.7, 0), straw, M.Fabric, { Name = "Head", Shape = Enum.PartType.Ball })
	cylinder(m, 2.4, 0.35, cf * CFrame.new(0, 1, 0), DARK, M.Wood)
	part(m, Vector3.new(strikes and 8 or 5, 0.5, 0.5), cf * CFrame.new(0, 4.3, 0), DARK, M.Wood, { CanCollide = false })
	local hum = Instance.new("Humanoid")
	hum.RequiresNeck = false
	hum.BreakJointsOnDeath = false
	hum.EvaluateStateMachine = false
	hum.MaxHealth, hum.Health = 200, 200
	hum.DisplayName = name
	hum.Parent = m
	m.PrimaryPart = root
	if strikes then m:SetAttribute("Frappe", true) end
	m.Parent = parent
	return m, hum, root
end

-- Ressource à récolter
function Build.node(parent, kind, cf, rng, label, pile)
	local m = Instance.new("Model")
	m.Name = kind
	m:SetAttribute("Type", kind)
	m:SetAttribute("X", cf.Position.X)
	m:SetAttribute("Z", cf.Position.Z)
	local target
	if kind == "Bois" and pile then -- bûches empilées, ou branches tombées
		for i, at in ipairs({ { -1.1, 0.5 }, { 0, 0.5 }, { 1.1, 0.5 }, { -0.55, 1.4 }, { 0.55, 1.4 } }) do
			local long = rng:NextNumber(4.6, 5.6)
			local log = part(m, Vector3.new(long, 1, 1), cf * CFrame.new(at[1], at[2], rng:NextNumber(-0.3, 0.3)) * CFrame.Angles(0, math.pi / 2, 0), i % 2 == 0 and Color3.fromRGB(112, 78, 50) or Color3.fromRGB(94, 64, 42), M.Wood, { Shape = Enum.PartType.Cylinder })
			if i == 2 then target = log end
		end
	elseif kind == "Bois" then
		for i = 1, 4 do
			local h = rng:NextNumber(9, 14)
			local at = cf * CFrame.new(math.cos(i * 1.6) * 1.1, h / 2, math.sin(i * 1.6) * 1.1)
			local stalk = cylinder(m, h, 0.42, at, Color3.fromRGB(215, 190, 80), M.SmoothPlastic)
			target = target or stalk
		end
	else
		local iron = kind == "Fer"
		for i = 1, 3 do
			local s = rng:NextNumber(3, 5)
			local at = cf * CFrame.new(math.cos(i * 2.1) * 1.8, s * 0.3, math.sin(i * 2.1) * 1.8) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 3), 0)
			local rock = part(m, Vector3.new(s, s, s), at, iron and Color3.fromRGB(75, 68, 72) or Color3.fromRGB(175, 172, 165), M.Slate)
			target = target or rock
			if iron then
				part(m, Vector3.new(s * 0.35, s * 0.35, s * 0.35), at * CFrame.new(0, s * 0.45, 0), Color3.fromRGB(230, 130, 60), M.Neon)
			end
		end
	end
	target.Name = "Cible"
	Build.prompt(target, pile and "Ramasser" or "Récolter", label, 0.6, 11)
	m.Parent = parent
	return m
end

-- Plateau de secte, posé là où le chef l'a décidé. cf : centre du dessus. L'avant est du côté -Z.
local function terrace(m, cf, depth, ground, HALF)
	part(m, Vector3.new(HALF * 2, depth, HALF * 2), cf * CFrame.new(0, -depth / 2 - 0.5, 0), Color3.fromRGB(125, 118, 112), M.Rock)
	part(m, Vector3.new(HALF * 2, 0.5, HALF * 2), cf * CFrame.new(0, -0.25, 0), Color3.fromRGB(100, 128, 74), M.Grass)
	part(m, Vector3.new(16, 0.3, HALF * 0.7), cf * CFrame.new(0, 0, -HALF * 0.65), STONE, M.Cobblestone)
	-- Escalier jusqu'au sol, s'il n'est pas trop loin
	local steps = {}
	for k = 1, 40 do
		local at = cf * CFrame.new(0, -k, -HALF - 2 * k + 1)
		local y = ground(at.Position.X, at.Position.Z)
		if not y then break end
		if at.Position.Y <= y + 0.2 then
			for i, step in ipairs(steps) do
				part(m, Vector3.new(16, step.H, 2), step.At * CFrame.new(0, -step.H / 2, 0), i % 2 == 0 and STONE or Color3.fromRGB(150, 145, 138), M.Slate)
			end
			break
		end
		table.insert(steps, { At = at, H = at.Position.Y - y + 1.5 })
	end
	for _, x in ipairs({ -10, 10 }) do Build.lantern(m, cf * CFrame.new(x, 0, -HALF + 2)) end
end

local builders = {}
function builders.Dojo(m, cf, level, accent)
	local w, d = 26 + level * 4, 18 + level * 2
	Build.house(m, cf, w, d, 11, accent)
	if level >= 2 then
		part(m, Vector3.new(w - 12, 6, d - 8), cf * CFrame.new(0, 15.5, 0), look.Wall, M.Plaster)
		Build.roof(m, cf * CFrame.new(0, 18.5, 0), w - 5, d, 6, accent)
	end
	if level >= 3 then
		part(m, Vector3.new(w - 20, 5, d - 13), cf * CFrame.new(0, 25, 0), look.Wall, M.Plaster)
		Build.roof(m, cf * CFrame.new(0, 27.5, 0), w - 13, d - 5, 5, GOLD)
	end
end
function builders.Biblio(m, cf, level, accent)
	local w, d = 15 + level * 3, 13 + level * 2
	Build.house(m, cf, w, d, 10, accent)
	for i = 1, level + 1 do
		local x = (i - (level + 2) / 2) * 5
		part(m, Vector3.new(4, 6, 1.2), cf * CFrame.new(x, 4, d / 2 - 1.4), DARK, M.Wood)
		for shelf = 0, 2 do
			part(m, Vector3.new(3.6, 1.1, 0.5), cf * CFrame.new(x, 2.3 + shelf * 1.8, d / 2 - 2.1), shelf % 2 == 0 and accent or GOLD, M.Fabric)
		end
	end
	if level >= 3 then
		part(m, Vector3.new(w - 9, 5, d - 9), cf * CFrame.new(0, 14, 0), look.Wall, M.Plaster)
		Build.roof(m, cf * CFrame.new(0, 16.5, 0), w - 3, d - 2, 4, GOLD)
	end
end
function builders.Meditation(m, cf, level, accent)
	local r = 8 + level * 1.5
	cylinder(m, 1, r + 1.5, cf * CFrame.new(0, 0.5, 0), STONE, M.Slate)
	cylinder(m, 0.2, r * 0.5, cf * CFrame.new(0, 1.1, 0), accent, M.Neon, { Transparency = 0.35, CanCollide = false })
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2 + math.pi / 6
		cylinder(m, 9, 0.55, cf * CFrame.new(math.cos(a) * r, 5.5, math.sin(a) * r), accent, M.Wood)
	end
	for k = 0, level do
		cylinder(m, 1, (r + 3) * (1 - k * 0.24), cf * CFrame.new(0, 10.5 + k * 1.2, 0), k == level and level == 3 and GOLD or look.Roof, M.Slate)
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = accent, 12 + level * 3, 0.5 + level * 0.25
	light.Parent = part(m, Vector3.new(0.5, 0.5, 0.5), cf * CFrame.new(0, 7, 0), accent, M.Neon, { CanCollide = false })
end

local function flag(m, at, sect, Config)
	local cloth = part(m, Vector3.new(5, 9, 0.3), at, Config.Colors[sect.Color].Color, M.Fabric)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local g = Instance.new("SurfaceGui")
		g.Face = face
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 30
		local box = Instance.new("Frame")
		box.BackgroundTransparency = 1
		box.Position, box.Size = UDim2.new(0.1, 0, 0.2, 0), UDim2.new(0.8, 0, 0.5, 0)
		box.Parent = g
		Config.DrawEmblem(box, sect)
		g.Parent = cloth
	end
end

------------------------------------------------------------------
-- Décorations
------------------------------------------------------------------
local BALL = Enum.PartType.Ball
function builders.Lanterne(m, cf) Build.lantern(m, cf) end
function builders.Muret(m, cf, _, accent)
	part(m, Vector3.new(14, 6, 1.2), cf * CFrame.new(0, 3, 0), look.Wall, M.Plaster)
	part(m, Vector3.new(14, 1.2, 1.6), cf * CFrame.new(0, 0.6, 0), STONE, M.Slate)
	for _, x in ipairs({ -6.6, 6.6 }) do part(m, Vector3.new(0.8, 6.2, 1.8), cf * CFrame.new(x, 3.1, 0), accent, M.Wood) end
	Build.roof(m, cf * CFrame.new(0, 6, 0), 14, 2.6, 1)
end
function builders.Banniere(m, cf, _, _, sect, Config)
	cylinder(m, 13, 0.25, cf * CFrame.new(-2.7, 6.5, 0), DARK, M.Wood)
	part(m, Vector3.new(5.6, 0.3, 0.3), cf * CFrame.new(0, 12.6, 0), DARK, M.Wood)
	flag(m, cf * CFrame.new(0, 8, 0), sect, Config)
end
function builders.Statue(m, cf)
	part(m, Vector3.new(4, 2, 5), cf * CFrame.new(0, 1, 0), STONE, M.Slate)
	local g = Color3.fromRGB(190, 186, 178)
	part(m, Vector3.new(2.4, 2.6, 3.4), cf * CFrame.new(0, 3.4, 0.3) * CFrame.Angles(0.35, 0, 0), g, M.Marble)
	part(m, Vector3.new(2.7, 2.7, 2.7), cf * CFrame.new(0, 5.3, -1), g, M.Marble, { Shape = BALL })
	for _, x in ipairs({ -0.8, 0.8 }) do
		part(m, Vector3.new(0.8, 2.4, 0.8), cf * CFrame.new(x, 3, -1.5), g, M.Marble)
		part(m, Vector3.new(0.7, 0.7, 0.4), cf * CFrame.new(x, 6.5, -0.9), g, M.Marble)
	end
end
function builders.Encens(m, cf)
	cylinder(m, 1, 1.9, cf * CFrame.new(0, 0.5, 0), STONE, M.Slate)
	cylinder(m, 2, 1.4, cf * CFrame.new(0, 2.2, 0), GOLD, M.Metal)
	local top = part(m, Vector3.new(0.4, 0.4, 0.4), cf * CFrame.new(0, 3.3, 0), Color3.fromRGB(255, 120, 50), M.Neon)
	local smoke = Instance.new("Smoke")
	smoke.Opacity, smoke.RiseVelocity, smoke.Size = 0.12, 3, 1
	smoke.Parent = top
end
function builders.Prunier(m, cf)
	cylinder(m, 9, 0.8, cf * CFrame.new(0, 4.5, 0) * CFrame.Angles(0, 0, 0.1), DARK, M.Wood, nil)
	for i = 0, 6 do
		local s = 4.2 + i % 3
		part(m, Vector3.new(s, s, s), cf * CFrame.new(math.cos(i * 2.4) * 3, 9 + i % 4, math.sin(i * 2.4) * 3), Color3.fromRGB(245, 135 + i * 6, 170 + i * 4), M.Grass, { Shape = BALL, CanCollide = false })
	end
end
function builders.Pin(m, cf)
	cylinder(m, 17, 0.7, cf * CFrame.new(0, 8.5, 0), DARK, M.Wood)
	for k = 0, 2 do
		local w = 9 - k * 2
		part(m, Vector3.new(w, 3, w), cf * CFrame.new(k - 1, 10 + k * 3.2, 1 - k), Color3.fromRGB(55, 105 + k * 8, 65), M.Grass, { Shape = BALL, CanCollide = false })
	end
end
function builders.Rocher(m, cf)
	part(m, Vector3.new(5, 5, 4), cf * CFrame.new(-0.5, 1.6, 0) * CFrame.Angles(0.3, 0.4, 0.2), STONE, M.Rock)
	part(m, Vector3.new(3, 3, 3), cf * CFrame.new(2, 0.9, 1) * CFrame.Angles(0.2, 1, 0.5), STONE, M.Rock)
end
function builders.Bassin(m, cf)
	part(m, Vector3.new(18, 0.3, 13), cf * CFrame.new(0, 0.25, 0), Color3.fromRGB(70, 140, 170), M.Glass, { Transparency = 0.25, Reflectance = 0.15 })
	part(m, Vector3.new(18, 0.1, 13), cf * CFrame.new(0, 0.06, 0), Color3.fromRGB(40, 70, 80), M.Slate)
	for _, s in ipairs({ -1, 1 }) do
		part(m, Vector3.new(20, 1, 1), cf * CFrame.new(0, 0.5, s * 7), STONE, M.Slate)
		part(m, Vector3.new(1, 1, 13), cf * CFrame.new(s * 9.5, 0.5, 0), STONE, M.Slate)
	end
	for i = 0, 4 do
		cylinder(m, 0.12, 1.1, cf * CFrame.new(math.cos(i * 2.2) * 6, 0.5, math.sin(i * 2.2) * 4), Color3.fromRGB(70, 140, 80), M.Grass, { CanCollide = false })
		part(m, Vector3.new(0.9, 0.7, 0.9), cf * CFrame.new(math.cos(i * 2.2) * 6, 0.8, math.sin(i * 2.2) * 4), Color3.fromRGB(245, 170, 200), M.SmoothPlastic, { Shape = BALL, CanCollide = false })
	end
end
function builders.Pont(m, cf, _, accent)
	for i = -4, 4 do
		local z, y = i * 2.1, 2.4 - i * i * 0.14
		part(m, Vector3.new(6, 0.5, 2.4), cf * CFrame.new(0, y, z) * CFrame.Angles(i * 0.13, 0, 0), WOOD, M.WoodPlanks)
		for _, x in ipairs({ -2.8, 2.8 }) do
			part(m, Vector3.new(0.4, 2, 0.4), cf * CFrame.new(x, y + 1.2, z), accent, M.Wood)
			part(m, Vector3.new(0.4, 0.4, 2.4), cf * CFrame.new(x, y + 2.2, z) * CFrame.Angles(i * 0.13, 0, 0), accent, M.Wood)
		end
	end
end
function builders.Allee(m, cf) part(m, Vector3.new(10, 0.24, 10), cf * CFrame.new(0, 0.1, 0), STONE, M.Cobblestone) end
function builders.Banc(m, cf)
	part(m, Vector3.new(6, 0.5, 2), cf * CFrame.new(0, 1.8, 0), WOOD, M.WoodPlanks)
	for _, x in ipairs({ -2.3, 2.3 }) do part(m, Vector3.new(0.7, 1.6, 1.8), cf * CFrame.new(x, 0.8, 0), STONE, M.Slate) end
end

-- Terrain nu : plateau, escalier, portail et bannières. cf : centre du dessus.
function Build.land(parent, name, cf, sect, Config, depth, ground, half, colors)
	look = colors
	local m = Build.model(parent, name)
	terrace(m, cf, depth, ground, half)
	local accent = Config.Colors[sect.Color].Color
	for _, x in ipairs({ -9, 9 }) do
		cylinder(m, 14, 0.9, cf * CFrame.new(x, 7, -half + 5), accent, M.Wood)
		flag(m, cf * CFrame.new(x * 2.6, 6.5, -half + 1), sect, Config)
	end
	-- Limites du terrain : liseré et bornes aux couleurs de la secte, un drapeau à chaque coin
	for side = 0, 3 do
		local edge = cf * CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(0, 0, -half + 0.5)
		local strips = side == 0 and { -1, 1 } or { 0 } -- l'entrée reste ouverte
		for _, k in ipairs(strips) do
			local length = k == 0 and half * 2 or half - 11
			part(m, Vector3.new(length, 0.6, 1), edge * CFrame.new(k * (11 + length / 2), 0.2, 0), accent, M.SmoothPlastic)
		end
		local n = math.floor(half / 9)
		for i = -n + 1, n - 1 do
			local x = i * half / n
			if side ~= 0 or math.abs(x) > 14 then
				part(m, Vector3.new(1.3, 3, 1.3), edge * CFrame.new(x, 1.5, 0), STONE, M.Slate)
				part(m, Vector3.new(1.5, 0.5, 1.5), edge * CFrame.new(x, 3.2, 0), accent, M.Neon)
			end
		end
		local corner = edge * CFrame.new(-half + 0.5, 0, 0)
		cylinder(m, 14, 0.4, corner * CFrame.new(0, 7, 0), DARK, M.Wood)
		part(m, Vector3.new(1.4, 1.4, 1.4), corner * CFrame.new(0, 14.4, 0), accent, M.Neon, { Shape = Enum.PartType.Ball })
		flag(m, corner * CFrame.new(2.9, 9, 0), sect, Config)
	end
	part(m, Vector3.new(23, 1.4, 1.8), cf * CFrame.new(0, 13, -half + 5), DARK, M.Wood)
	Build.roof(m, cf * CFrame.new(0, 14, -half + 5), 26, 7, 2.6, accent)
	local plate = part(m, Vector3.new(15, 2.4, 0.5), cf * CFrame.new(0, 13, -half + 3.8), DARK, M.Wood)
	Build.write(plate, sect.Name, Enum.NormalId.Front, GOLD)
	look = { Roof = ROOF, Wall = WHITE }
	return m
end

-- Une pièce de la secte. progress : avancement du chantier de 0 à 1, ou nil. Renvoie aussi le panneau du chantier.
function Build.piece(parent, cf, piece, sect, Config, colors, progress)
	look = colors
	local info = Config.Pieces[piece.Kind]
	local accent = Config.Colors[sect.Color].Color
	local m = Build.model(parent, "Piece_" .. piece.Uid)
	if piece.Level > 0 then builders[piece.Kind](m, cf, piece.Level, accent, sect, Config) end
	local board
	if piece.Job then
		if piece.Level == 0 then
			part(m, Vector3.new(info.W - 4, 0.4, info.D - 4), cf * CFrame.new(0, 0.2, 0), Color3.fromRGB(150, 135, 110), M.Ground)
			-- Le bâtiment monte de bas en haut
			if progress and progress > 0 then
				local ghost = Build.model(nil, "Chantier")
				builders[piece.Kind](ghost, cf, piece.Job.Target, accent, sect, Config)
				local parts = {}
				for _, p in ipairs(ghost:GetDescendants()) do if p:IsA("BasePart") then table.insert(parts, p) end end
				table.sort(parts, function(a, b) return a.Position.Y < b.Position.Y end)
				for i, p in ipairs(parts) do
					if i > #parts * progress then p:Destroy() end
				end
				ghost.Parent = m
			end
		end
		local w, d = info.W / 2 - 0.5, info.D / 2 - 0.5
		local tall = progress and 13 or 3
		for _, x in ipairs({ -w, w }) do
			for _, z in ipairs({ -d, d }) do part(m, Vector3.new(0.5, tall, 0.5), cf * CFrame.new(x, tall / 2, z), WOOD, M.Wood) end
			if progress then
				for _, y in ipairs({ 5, 10 }) do part(m, Vector3.new(0.35, 0.35, d * 2), cf * CFrame.new(x, y, 0), WOOD, M.Wood) end
				part(m, Vector3.new(2.4, 0.3, d * 2), cf * CFrame.new(x - (x > 0 and 1 or -1), 7, 0), WOOD, M.WoodPlanks, { CanCollide = false })
			end
		end
		if progress then
			for i = 0, 3 do cylinder(m, 7, 0.4, cf * CFrame.new(w - 5, 0.5 + math.floor(i / 3) * 0.7, -d - 0.2 + i % 3 * 0.8) * CFrame.Angles(0, 0, math.pi / 2), WOOD, M.Wood, { CanCollide = false }) end
		end
		board = part(m, Vector3.new(3.4, 2.4, 0.3), cf * CFrame.new(0, 3, -d), WOOD, M.WoodPlanks, { Name = "Panneau", CanCollide = false })
		part(m, Vector3.new(0.4, 2, 0.4), cf * CFrame.new(0, 1, -d), DARK, M.Wood, { CanCollide = false })
		Build.sign(board, "", Vector3.new(0, 3.4, 0), 16, 60)
		Build.prompt(board, "Travailler", info.Name, 0.7, 12)
	end
	look = { Roof = ROOF, Wall = WHITE }
	return m, board
end

return Build
