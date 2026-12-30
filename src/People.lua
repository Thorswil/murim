-- Les gens du murim : corps articulé, visage dessiné, coiffures, tenues et objets de métier.
-- Tout est fabriqué à partir de pièces simples. Même numéro = même personne, sur tous les écrans.
local People = {}
local M = Enum.Material
local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local INK, STEEL, GOLD = rgb(22, 18, 24), rgb(205, 212, 222), rgb(205, 160, 65)
local DARKWOOD = rgb(58, 34, 28)
local WOOD, STRAW = rgb(110, 68, 44), rgb(205, 172, 108)
local V, CF = Vector3.new, CFrame.new
local function rot(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end

------------------------------------------------------------------
-- Choix d'une apparence
------------------------------------------------------------------
local SKINS = { rgb(244, 210, 180), rgb(232, 190, 155), rgb(215, 168, 130), rgb(190, 140, 104), rgb(250, 222, 198) }
-- Tissu principal, second tissu, liseré
local SETS = {
	{ rgb(74, 96, 128), rgb(222, 222, 214), rgb(38, 46, 66) }, { rgb(142, 58, 52), rgb(236, 220, 196), rgb(70, 26, 28) }, { rgb(86, 116, 84), rgb(214, 206, 176), rgb(44, 62, 46) },
	{ rgb(120, 92, 140), rgb(226, 214, 232), rgb(66, 46, 84) }, { rgb(176, 138, 84), rgb(96, 70, 52), rgb(70, 48, 36) }, { rgb(52, 56, 66), rgb(150, 156, 166), rgb(142, 44, 44) },
	{ rgb(206, 196, 176), rgb(118, 100, 82), rgb(84, 66, 54) }, { rgb(58, 122, 128), rgb(226, 232, 226), rgb(30, 70, 78) }, { rgb(196, 118, 128), rgb(248, 226, 222), rgb(140, 60, 78) },
	{ rgb(98, 82, 72), rgb(172, 152, 126), rgb(58, 44, 38) }, { rgb(212, 170, 82), rgb(150, 62, 48), rgb(96, 60, 34) }, { rgb(152, 178, 190), rgb(70, 88, 112), rgb(240, 238, 230) },
	{ rgb(110, 38, 58), rgb(208, 176, 120), rgb(52, 20, 32) }, { rgb(128, 140, 96), rgb(86, 78, 60), rgb(210, 200, 160) },
}
local BLACK, BROWN, GREY, WHITE = rgb(26, 22, 28), rgb(58, 38, 30), rgb(138, 136, 142), rgb(232, 232, 236)

-- Ce qu'impose le métier ; le reste est tiré au sort
local JOBS = {
	["Vieux balayeur"] = { Sex = "M", Age = 2, Tall = 0.94, Outfit = "Ample", Set = 5, Hair = "Chauve", Beard = "Longue" },
	["Vieil ermite"] = { Sex = "M", Age = 2, Outfit = "Ample", Set = 12, Hair = "Chignon", Beard = "Longue" },
	["Vieux gardien"] = { Sex = "M", Age = 2, Wide = 1.08, Outfit = "Gilet", Set = 14, Hair = "Queue", Beard = "Pleine", Scar = true },
	["Vieux joueur de go"] = { Sex = "M", Age = 2, Outfit = "Noble", Set = 11, Hair = "Chignon", Beard = "Bouc" },
	Aubergiste = { Sex = "M", Age = 1, Wide = 1.24, Outfit = "Tablier", Set = 2, Beard = "Moustache", Hat = "Bonnet", Prop = "Plateau" },
	Forgeron = { Sex = "M", Age = 1, Wide = 1.26, Tall = 1.07, Outfit = "Torse", Set = 10, Hair = "Chauve", Beard = "Pleine", Hat = "Bandeau", Prop = "Marteau", Skin = 4 },
	Palefrenier = { Sex = "M", Age = 0, Outfit = "Gilet", Set = 5, Hair = "Court", Prop = "Fourche" },
	Charpentier = { Sex = "M", Age = 1, Outfit = "Gilet", Set = 14, Hat = "Bandeau", Beard = "Bouc", Prop = "Planche" },
	["Médecin"] = { Sex = "M", Age = 2, Outfit = "Ample", Set = 12, Beard = "Longue", Hair = "Chignon", Prop = "Hotte" },
	Marchand = { Sex = "M", Age = 1, Wide = 1.18, Outfit = "Noble", Set = 13, Hat = "Lettre", Beard = "Moustache", Prop = "Boulier" },
	["Envoyé de l'Alliance"] = { Sex = "M", Age = 1, Outfit = "Noble", Set = 1, Hair = "Queue", Prop = "Epee" },
	["Chef de l'Alliance"] = { Sex = "M", Age = 2, Tall = 1.12, Wide = 1.12, Outfit = "Noble", Set = 1, Hair = "Chignon", Beard = "Longue", Prop = "Epee", Scar = true },
	["Serveuse de thé"] = { Sex = "F", Age = 0, Outfit = "Robe", Set = 9, Hair = "Macarons", Prop = "Plateau" },
	["Capitaine de la garde"] = { Sex = "M", Age = 1, Tall = 1.08, Wide = 1.14, Outfit = "Armure", Set = 2, Hat = "Casque", Beard = "Pleine", Prop = "Epee", Plume = true, Scar = true },
	Garde = { Sex = "M", Wide = 1.06, Outfit = "Armure", Set = 6, Hat = "Casque", Prop = "Lance" },
	["Prêtre"] = { Sex = "M", Age = 2, Outfit = "Ample", Set = 11, Hat = "Lettre", Beard = "Longue", Prop = "Baton" },
	Banquier = { Sex = "M", Age = 2, Wide = 1.1, Outfit = "Noble", Set = 6, Hat = "Lettre", Beard = "Bouc", Prop = "Boulier" },
	Apothicaire = { Sex = "F", Age = 2, Outfit = "Tablier", Set = 3, Hair = "Chignon", Prop = "Panier" },
	Armurier = { Sex = "F", Age = 1, Outfit = "Gilet", Set = 6, Hair = "Queue", Prop = "Epee", Scar = true },
	Tailleur = { Sex = "F", Age = 1, Outfit = "Robe", Set = 4, Hair = "Epingles", Prop = "Tissu" },
	Libraire = { Sex = "M", Age = 2, Wide = 0.9, Outfit = "Ample", Set = 7, Hair = "Degarni", Beard = "Bouc", Prop = "Rouleau" },
	Professeur = { Sex = "M", Age = 1, Wide = 0.92, Tall = 1.05, Outfit = "Ample", Set = 8, Hat = "Lettre", Prop = "Rouleau" },
	Moine = { Sex = "M", Outfit = "Moine", Hair = "Chauve", Prop = "Aucun", Dots = true },
	Abbe = { Sex = "M", Age = 2, Outfit = "Moine", Hair = "Chauve", Beard = "Longue", Prop = "Baton", Dots = true, Noble = true },
	["Chanteuse"] = { Sex = "F", Age = 0, Tall = 1, Outfit = "Robe", Set = 9, Hair = "Epingles", Prop = "Eventail" },
	["Joueuse de cithare"] = { Sex = "F", Age = 0, Outfit = "Robe", Set = 12, Hair = "Long", Prop = "Cithare" },
	["Épéiste du Mont Hua"] = { Sex = "M", Age = 0, Outfit = "Ample", Set = 9, Hair = "Queue", Prop = "Epee" },
	["Taoïste de Wudang"] = { Sex = "M", Age = 2, Outfit = "Ample", Set = 12, Hair = "Chignon", Beard = "Longue", Prop = "Epee" },
	["Mendiant errant"] = { Sex = "M", Age = 1, Outfit = "Paysan", Set = 10, Hair = "Long", Beard = "Pleine", Prop = "Baton" },
	["Dame aux éventails"] = { Sex = "F", Age = 1, Outfit = "Noble", Set = 9, Hair = "Epingles", Prop = "Eventail" },
	["Courtier en secrets"] = { Sex = "M", Age = 1, Outfit = "Noble", Set = 9, Hair = "Chignon", Beard = "Bouc", Prop = "Eventail" },
	["Mendiant aux neuf nœuds"] = { Sex = "M", Age = 2, Outfit = "Paysan", Set = 10, Hair = "Long", Beard = "Longue", Prop = "Baton" },
	["Lancière sans maître"] = { Sex = "F", Age = 1, Outfit = "Gilet", Set = 13, Hair = "Queue", Prop = "Epee", Scar = true },
	["Vagabond au chapeau"] = { Outfit = "Cape", Hat = "Voile", Prop = "Epee" },
	["Moine buveur"] = { Sex = "M", Age = 1, Wide = 1.3, Outfit = "Moine", Hair = "Chauve", Beard = "Pleine", Prop = "Aucun", Dots = true },
	["Sabreur des Peng"] = { Sex = "M", Age = 1, Wide = 1.28, Tall = 1.1, Outfit = "Torse", Set = 2, Hair = "Court", Beard = "Pleine", Prop = "Epee", Scar = true },
	["Dame de la famille Tang"] = { Sex = "F", Age = 0, Outfit = "Noble", Set = 3, Hair = "Epingles", Prop = "Eventail" },
	["Jeune maître Namgung"] = { Sex = "M", Age = 0, Outfit = "Noble", Set = 1, Hair = "Chignon", Prop = "Epee" },
	["Veilleur de nuit"] = { Sex = "M", Age = 2, Outfit = "Gilet", Set = 6, Hat = "Bonnet", Beard = "Moustache", Prop = "Lanterne" },
	Paysan = { Outfit = "Paysan", Hat = "Paille", Prop = "Aucun" },
	Bandit = { Sex = "M", Outfit = "Gilet", Set = 10, Hat = "Bandeau", Prop = "Epee" },
	["Chef des bandits"] = { Sex = "M", Age = 1, Wide = 1.28, Tall = 1.12, Outfit = "Gilet", Set = 13, Hair = "Long", Beard = "Pleine", Prop = "Lance", Scar = true },
	["Maître du dojo"] = { Sex = "M", Age = 2, Tall = 1.06, Outfit = "Noble", Set = 6, Hair = "Chignon", Beard = "Longue", Prop = "Epee" },
	["Maître charpentier"] = { Sex = "M", Age = 1, Wide = 1.16, Outfit = "Tablier", Set = 7, Beard = "Pleine", Prop = "Aucun" },
	Enfant = { Age = 0, Prop = "Aucun", Beard = "Aucune", Hat = "Aucun" },
	Voyageur = { Outfit = "Cape", Hat = "Voile", Prop = "Epee" },
}
-- Les gens de chaque maison, à leurs couleurs ; chaque chef porte l'objet de sa maison
do
	local ok, Config = pcall(function() return require(script.Parent:WaitForChild("Config")) end)
	local MASTERS = {
		Shaolin = { Sex = "M", Age = 2, Tall = 1.05, Outfit = "Moine", Hair = "Chauve", Beard = "Longue", Dots = true, Noble = true }, MontHua = { Sex = "M", Age = 1, Tall = 1.06, Outfit = "Ample", Hair = "Queue" },
		Peng = { Sex = "M", Age = 1, Wide = 1.4, Tall = 1.2, Outfit = "Torse", Hair = "Long", Beard = "Pleine", Scar = true }, Namgung = { Sex = "M", Age = 2, Tall = 1.12, Outfit = "Noble", Hair = "Chignon", Beard = "Bouc" },
		Tang = { Sex = "F", Age = 1, Tall = 1.05, Outfit = "Noble", Hair = "Epingles" }, Murong = { Sex = "M", Age = 1, Tall = 1.1, Outfit = "Noble", Hair = "Long" }, Zhuge = { Sex = "M", Age = 1, Tall = 1.05, Wide = 0.92, Outfit = "Noble", Hat = "Lettre" },
		Culte = { Sex = "M", Age = 0, Tall = 1.18, Wide = 1.08, Outfit = "Noble", Hair = "Long", Scar = true }, Wudang = { Sex = "M", Age = 2, Tall = 1.06, Outfit = "Ample", Hair = "Chignon", Beard = "Longue" },
		Kunlun = { Sex = "M", Age = 1, Tall = 1.1, Outfit = "Cape", Hair = "Long", Beard = "Bouc" }, Emei = { Sex = "F", Age = 1, Tall = 1.04, Outfit = "Robe", Hair = "Epingles" }, Kongtong = { Sex = "M", Age = 2, Wide = 1.3, Tall = 1.08, Outfit = "Torse", Hair = "Chauve", Beard = "Pleine", Scar = true },
		Qingcheng = { Sex = "M", Age = 1, Tall = 1.05, Wide = 0.94, Outfit = "Ample", Hair = "Queue", Beard = "Bouc" }, Zhongnan = { Sex = "M", Age = 1, Tall = 1.1, Outfit = "Noble", Hair = "Chignon", Beard = "Moustache" },
		Mendiants = { Sex = "M", Age = 2, Outfit = "Paysan", Hair = "Long", Beard = "Pleine", Hat = "Aucun" }, ForetVerte = { Sex = "M", Age = 1, Wide = 1.45, Tall = 1.22, Outfit = "Gilet", Hair = "Long", Beard = "Pleine", Hat = "Bandeau", Scar = true },
		CoursDeau = { Sex = "F", Age = 1, Tall = 1.08, Outfit = "Gilet", Hair = "Queue", Hat = "Bandeau", Scar = true }, HallMort = { Sex = "M", Age = 0, Tall = 1.06, Wide = 0.9, Outfit = "Cape", Hair = "Queue" },
		Sang = { Sex = "M", Age = 1, Tall = 1.14, Wide = 0.94, Outfit = "Noble", Hair = "Long" }, Glace = { Sex = "F", Age = 0, Tall = 1.1, Outfit = "Noble", Hair = "Long" }, Bete = { Sex = "M", Age = 1, Wide = 1.32, Tall = 1.16, Outfit = "Torse", Hair = "Long", Skin = 4 },
		Soleil = { Sex = "M", Age = 0, Tall = 1.1, Outfit = "Noble", Hair = "Queue", Skin = 3 }, Potala = { Sex = "M", Age = 2, Wide = 1.16, Outfit = "Moine", Hair = "Chauve", Dots = true, Noble = true, Skin = 3 },
		Hao = { Sex = "F", Age = 1, Tall = 1.06, Outfit = "Noble", Hair = "Epingles" },
	}
	local signs = {}
	for _, d in ipairs(ok and Config.Domains or {}) do signs[d.Id] = d.Glyph end
	local function seal(id) return ok and Config.EmblemImage and Config.EmblemImage(id) or nil end
	for id, h in pairs(ok and Config.Houses or {}) do
		local c, look = { h[1], h[2], h[3] }, h.Look
		local monk = look == "Moine"
		local function job(o)
			o.Sex, o.Mask = o.Sex or h.Sex, h.Mask
			if monk then o.Outfit, o.Hair, o.Dots = "Moine", "Chauve", true end
			o.Set, o.Own, o.Plaque, o.Emblem, o.Seal = c, true, true, signs[id], seal(id)
			return o
		end
		local blade = Config.Arts[id].Weapon == "Epee" and "Epee" or "Aucun"
		JOBS["Disciple " .. id] = job({ Outfit = look, Prop = monk and "Aucun" or blade, Age = 0, Hat = (look == "Gilet" or look == "Torse") and "Bandeau" or nil })
		JOBS["Garde " .. id] = job({ Wide = h.Sex and 1 or 1.1, Tall = 1.06, Outfit = (look == "Gilet" or look == "Torse" or look == "Paysan") and look or "Armure", Prop = (monk or id == "Mendiants") and "Baton" or "Lance", Hat = (look == "Ample" or look == "Noble" or look == "Cape") and "Casque" or nil })
		JOBS["Ancien " .. id] = job({ Age = 2, Outfit = (look == "Paysan" or look == "Torse") and look or "Noble", Prop = (monk or look == "Paysan") and "Baton" or "Rouleau" })
		local m = MASTERS[id]
		m.Set, m.Prop, m.Own = c, "Maitre", true
		m.House, m.Plaque, m.Emblem, m.Seal = id, true, signs[id], seal(id)
		JOBS["Maître " .. id] = m
	end
end
local FREE = { M = { "Ample", "Gilet", "Noble", "Tablier", "Gilet", "Ample", "Paysan" }, F = { "Robe", "Robe", "Tablier", "Ample", "Noble" } }
local HAIR = { M = { "Queue", "Chignon", "Court", "Long", "Chignon", "Tresse" }, F = { "Macarons", "Epingles", "Long", "Tresse", "Queue" } }
local PROPS = { "Panier", "Aucun", "Eventail", "Aucun", "Balai", "Rouleau", "Ombrelle", "Hotte", "Aucun", "Lanterne" }

function People.Look(seed, job)
	local x = (seed * seed * 104729 + seed * 7919 + 12345) % 2147483647
	local function roll(n)
		x = x * 48271 % 2147483647
		return x % n + 1
	end
	for _ = 1, 3 do roll(2) end
	local fixed = JOBS[job] or {}
	local sex = fixed.Sex or (roll(2) == 1 and "F" or "M")
	local age = fixed.Age or ({ 0, 0, 1, 1, 2 })[roll(5)]
	local look = {
		Sex = sex, Age = age, Skin = SKINS[fixed.Skin or roll(#SKINS)],
		Wide = (fixed.Wide or 0.9 + roll(26) / 100) * (sex == "F" and 0.9 or 1), Tall = (fixed.Tall or 0.94 + roll(14) / 100) * (age == 2 and 0.94 or 1),
		Outfit = fixed.Outfit or FREE[sex][roll(#FREE[sex])], Set = type(fixed.Set) == "table" and fixed.Set or SETS[fixed.Set or roll(#SETS)],
		Hair = fixed.Hair or HAIR[sex][roll(#HAIR[sex])], HairColor = age == 2 and (roll(2) == 1 and WHITE or GREY) or (roll(3) == 1 and BROWN or BLACK),
		Beard = fixed.Beard, Hat = fixed.Hat, Prop = fixed.Prop or PROPS[roll(#PROPS)],
		Eyes = roll(4), Brow = roll(3), Mouth = roll(4), Iris = ({ rgb(70, 46, 34), rgb(40, 34, 40), rgb(96, 70, 40), rgb(70, 96, 120) })[roll(4)],
		Scar = fixed.Scar or (sex == "M" and roll(9) == 1), Mole = roll(6) == 1, Plume = fixed.Plume, Dots = fixed.Dots, Noble = fixed.Noble, Mask = fixed.Mask, House = fixed.House, Own = fixed.Own, Plaque = fixed.Plaque, Emblem = fixed.Emblem, Seal = fixed.Seal,
	}
	if sex == "M" and not fixed.Beard and age > 0 then look.Beard = ({ "Moustache", "Bouc", "Pleine", "Aucune", "Longue" })[roll(age == 2 and 5 or 4)] end
	if sex == "M" and age == 2 and not fixed.Hair and roll(3) == 1 then look.Hair = "Degarni" end
	if not fixed.Hat and not JOBS[job] then look.Hat = ({ "Bandeau", "Paille", "Bonnet" })[roll(10)] end
	return look
end

-- Les rôles des films parlent en couleurs : on complète avec une vraie apparence
local function fromFilm(look, seed)
	if look.Outfit then return look end
	local base = People.Look(seed, nil)
	base.Scar, base.Mole, base.Prop = false, false, look.Sword and "Epee" or "Aucun"
	base.Sex = look.Bundle and not look.Beard and "F" or base.Sex
	base.Set = { look.Robe or base.Set[1], look.Belt == GOLD and rgb(240, 228, 200) or rgb(228, 224, 214), look.Belt or base.Set[3] }
	base.Outfit = look.Sword and "Gilet" or (look.Belt and look.Beard) and "Noble" or base.Sex == "F" and "Robe" or "Ample"
	base.Hat, base.Beard = look.Hat and "Paille" or nil, look.Beard and "Longue" or nil
	base.HairColor = look.Hair or look.Beard or BLACK
	base.Hair = look.Hair == false and "Chauve" or base.Sex == "F" and "Epingles" or "Chignon"
	if look.Hair == false then base.Outfit, base.Dots = "Moine", true end
	base.Age = look.Beard and 2 or 0
	base.Bundle, base.Cloth, base.Cart = look.Bundle, look.Cloth, look.Cart
	base.Wide, base.Tall = 1, 1
	return base
end

------------------------------------------------------------------
-- Visage : dessiné sur le devant de la tête
------------------------------------------------------------------
local function face(head, look)
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = "Visage", Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(120, 120), 1, 110
	local function dot(x, y, w, h, color, turn, round)
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.new(0, x, 0, y), UDim2.new(0, w, 0, h)
		f.BackgroundColor3, f.BorderSizePixel, f.Rotation = color, 0, turn or 0
		if round then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
		end
		f.Parent = g
		return f
	end
	local girl, old = look.Sex == "F", look.Age == 2
	local h = ({ 17, 13, 10, 15 })[look.Eyes] - (old and 4 or 0) + (girl and 3 or 0)
	local shade = look.Skin:Lerp(rgb(110, 60, 50), 0.35)
	for _, s in ipairs({ -1, 1 }) do
		local x = 60 + s * 23
		dot(x, 62, 19, h, rgb(250, 248, 244), s * -3, true)
		dot(x - s, 62, 10, math.min(h, 12), look.Iris, 0, true)
		dot(x - s, 62, 5, 6, INK, 0, true)
		dot(x + 1, 59, 3, 3, rgb(255, 255, 255), 0, true)
		dot(x, 62 - h / 2, 23, girl and 4 or 3, INK, s * ({ -6, 4, 10 })[look.Brow] * 0.6)
		dot(x, 46 - h / 4, 24, girl and 3 or 6, look.HairColor, s * ({ -8, 6, 16 })[look.Brow])
		if girl then
			dot(x + s * 12, 58, 7, 3, INK, s * -28)
			dot(x + s * 5, 78, 15, 7, rgb(240, 150, 140), 0, true).BackgroundTransparency = 0.45
		end
		if old then
			dot(x, 73, 17, 2, shade, s * 8)
			dot(x + s * 14, 60, 8, 2, shade, s * -20)
			dot(60 + s * 17, 86, 2, 13, shade, s * -20)
		end
	end
	if old then for i = 0, 1 do dot(60, 24 + i * 9, 46 - i * 8, 2, shade) end end
	dot(60, 76, 7, 3, shade, 0, true)
	if look.Mouth == 1 then
		dot(60, 95, 20, 3, rgb(120, 52, 48))
	elseif look.Mouth == 2 then
		dot(54, 94, 12, 3, rgb(120, 52, 48), 14)
		dot(66, 94, 12, 3, rgb(120, 52, 48), -14)
	elseif look.Mouth == 3 then
		dot(60, 95, 14, girl and 6 or 4, rgb(176, 70, 72), 0, true)
	else
		dot(62, 95, 16, 3, rgb(120, 52, 48), -8)
	end
	if look.Scar then
		dot(86, 62, 3, 40, rgb(196, 110, 96), 14)
		dot(86, 66, 10, 2, rgb(196, 110, 96), 14)
	end
	if look.Mole then dot(42, 88, 4, 4, rgb(80, 46, 40), 0, true) end
	if look.Bundle or look.Outfit == "Robe" and look.Eyes == 1 then dot(60, 38, 5, 9, rgb(200, 50, 50), 0, true) end
	g.Parent = head
end

-- Un emblème brodé : le signe de la maison dans un cercle clair
function People.Crest(part, glyph, image)
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = "Embleme", Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(100, 100), 1, 90
	if image then
		part.Transparency, part.CastShadow = 1, false -- pas de carré de tissu derrière un emblème rond
		local pic = Instance.new("ImageLabel")
		pic.Size, pic.BackgroundTransparency, pic.Image, pic.ScaleType = UDim2.new(0, 100, 0, 100), 1, image, Enum.ScaleType.Fit
		local mask = Instance.new("UICorner")
		mask.CornerRadius, mask.Parent = UDim.new(0.5, 0), pic
		pic.Parent, g.Parent = g, part
		return g
	end
	local ring = Instance.new("Frame")
	ring.AnchorPoint, ring.Position, ring.Size = Vector2.new(0.5, 0.5), UDim2.new(0, 50, 0, 50), UDim2.new(0, 92, 0, 92)
	ring.BackgroundColor3, ring.BorderSizePixel = rgb(244, 236, 220), 0
	local round = Instance.new("UICorner")
	round.CornerRadius, round.Parent = UDim.new(0.5, 0), ring
	local sign = Instance.new("TextLabel")
	sign.AnchorPoint, sign.Position, sign.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0.8, 0, 0.8, 0)
	sign.BackgroundTransparency, sign.Text, sign.TextColor3, sign.Font, sign.TextScaled = 1, glyph, part.Color:Lerp(INK, 0.35), Enum.Font.GothamBlack, true
	sign.Parent, ring.Parent, g.Parent = ring, g, part
	return g
end

------------------------------------------------------------------
-- Le corps. Repère : pieds à 0, hanches à 2, épaules à 4, tête de 4 à 5,3. Le regard va vers -Z.
------------------------------------------------------------------
local PIVOT = { T = V(0, 2, 0), H = V(0, 4, 0), RA = V(1.45, 3.75, 0), LA = V(-1.45, 3.75, 0), RL = V(0.5, 2, 0), LL = V(-0.5, 2, 0) }

function People.new(parent, look, scale, seed)
	look = fromFilm(look, seed or 1)
	local s = (scale or 1) * 1.06
	local sx, sy = s * look.Wide, s * look.Tall
	local model = Instance.new("Model")
	model.Name = "Habitant"
	local pieces = {}
	-- Pose une pièce sur un membre. at : place dans le repère du corps, personnage debout.
	local function add(limb, size, at, color, material, shape)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		local head = limb == "H"
		p.Size = V(size.X * (head and s or sx), size.Y * (head and s or sy), size.Z * s)
		if shape then
			p.Shape = shape
			if shape == BALL or shape == CYL then p.Size = size * s end
		end
		p.Color, p.Material = color, material or M.SmoothPlastic
		local d = at.Position - (PIVOT[limb] or V())
		table.insert(pieces, { Part = p, Limb = limb, Offset = CF(V(d.X * (head and s or sx), d.Y * (head and s or sy), d.Z * s)) * at.Rotation })
		p.Parent = model
		return p
	end
	local A, B, C = look.Set[1], look.Set[2], look.Set[3]
	local skin, outfit = look.Skin, look.Outfit
	if look.Own then
		if look.House == "Shaolin" then A = rgb(168, 44, 40) end -- la robe rouge de l'abbé
	elseif outfit == "Moine" then A, B, C = look.Noble and rgb(168, 44, 40) or rgb(214, 132, 54), rgb(236, 196, 120), rgb(108, 58, 34)
	end
	local girl = look.Sex == "F"
	local bare = outfit == "Torse"

	-- Jambes et chaussures
	local pants = (outfit == "Armure" or outfit == "Gilet" or outfit == "Cape") and C or outfit == "Paysan" and B or outfit == "Torse" and rgb(66, 58, 56) or B
	for _, l in ipairs({ "RL", "LL" }) do
		local x = PIVOT[l].X
		add(l, V(0.94, 1.75, 0.98), CF(x, 1.15, 0), pants, M.Fabric)
		add(l, V(0.98, 0.45, 1.2), CF(x, 0.24, -0.08), outfit == "Paysan" and STRAW or INK)
		if outfit == "Moine" or outfit == "Paysan" or outfit == "Gilet" then add(l, V(1, 0.6, 1.04), CF(x, 0.75, 0), rgb(226, 218, 200), M.Fabric) end
		if outfit == "Armure" then add(l, V(1.02, 0.8, 0.2), CF(x, 0.95, -0.5), STEEL, M.Metal) end
	end

	-- Buste
	add("T", V(2, 2, 1.02), CF(0, 3, 0), bare and skin or A, bare and M.SmoothPlastic or M.Fabric)
	-- Col croisé : deux bandes qui se rejoignent à la ceinture
	if not bare and outfit ~= "Armure" then
		for _, k in ipairs({ -1, 1 }) do add("T", V(0.34, 1.6, 0.1), CF(k * 0.36, 3.25, -0.54 - (k + 1) * 0.02) * rot(0, 0, k * -24), k == 1 and C or B, M.Fabric) end
		add("T", V(0.7, 0.4, 0.06), CF(0, 3.85, -0.52), rgb(240, 236, 226), M.Fabric)
	end
	local sash = outfit == "Noble" and GOLD or C
	add("T", V(2.08, 0.42, 1.12), CF(0, 2.28, 0), sash, M.Fabric)
	if look.Plaque then -- la plaque de sa secte, pendue à la ceinture
		add("T", V(0.36, 0.62, 0.1), CF(0.66, 1.78, -0.6), C:Lerp(rgb(70, 46, 30), 0.5), M.Wood)
		add("T", V(0.2, 0.3, 0.04), CF(0.66, 1.8, -0.66), GOLD, M.Metal)
	end
	add("T", V(0.3, 1.1, 0.08), CF(0.35, 1.7, -0.66) * rot(0, 0, 4), sash, M.Fabric)
	if outfit == "Ample" or outfit == "Noble" or outfit == "Robe" or outfit == "Moine" then
		-- Pans de robe, plus larges en bas
		local long = outfit == "Robe" and 1.75 or outfit == "Moine" and 1 or 1.5
		add("T", V(2.16, long, 1.2), CF(0, 2.1 - long / 2, 0), A, M.Fabric)
		add("T", V(2.24, 0.16, 1.28), CF(0, 2.12 - long, 0), outfit == "Noble" and GOLD or C, M.Fabric)
		add("T", V(0.75, long, 0.06), CF(-0.1, 2.1 - long / 2, -0.63), B, M.Fabric)
		if outfit == "Robe" then
			for _, k in ipairs({ -1, 1 }) do add("T", V(0.16, 2.6, 0.08), CF(k * 0.75, 1.5, 0.66) * rot(0, 0, k * 6), C, M.Fabric) end -- rubans
		elseif outfit == "Noble" then
			for _, k in ipairs({ -1, 1 }) do add("T", V(0.5, 3, 1.26), CF(k * 0.98, 2.6, 0.04), C, M.Fabric) end -- manteau ouvert
			add("T", V(0.55, 0.55, 0.06), CF(-0.55, 3.2, -0.57) * rot(0, 0, 45), GOLD, M.Metal)
			add("T", V(0.22, 0.5, 0.1), CF(-0.7, 1.75, -0.7), rgb(110, 190, 150)) -- jade
		end
	elseif outfit == "Gilet" or outfit == "Cape" then
		for _, k in ipairs({ -1, 1 }) do
			add("T", V(0.62, 2.3, 1.16), CF(k * 0.74, 2.85, 0), C, M.Fabric)
			add("T", V(0.1, 2.3, 1.2), CF(k * 0.42, 2.85, 0), B, M.Fabric)
		end
		add("T", V(2.06, 0.7, 1.1), CF(0, 1.8, 0), A, M.Fabric)
		if outfit == "Cape" then
			add("T", V(2.5, 3.2, 0.16), CF(0, 2.5, 0.68) * rot(-7, 0, 0), A, M.Fabric)
			add("T", V(2.6, 0.5, 1.4), CF(0, 3.9, 0.04), A, M.Fabric)
		end
	elseif outfit == "Tablier" then
		add("T", V(2.06, 0.9, 1.1), CF(0, 1.7, 0), A, M.Fabric)
		add("T", V(1.5, 2.4, 0.08), CF(0, 2.35, -0.62), B, M.Fabric)
		add("T", V(1.6, 0.14, 0.1), CF(0, 1.2, -0.64), C, M.Fabric)
		add("T", V(0.6, 0.45, 0.1), CF(0.3, 1.9, -0.68), C, M.Fabric)
	elseif outfit == "Torse" then
		add("T", V(1.6, 1.7, 0.1), CF(0, 2.1, -0.6), rgb(84, 58, 42), M.Fabric)
		add("T", V(0.3, 2.5, 0.08), CF(0, 3.1, -0.56) * rot(0, 0, 38), rgb(64, 44, 34), M.Fabric)
		for _, k in ipairs({ -1, 1 }) do add("T", V(0.8, 0.55, 0.12), CF(k * 0.46, 3.45, -0.5), skin:Lerp(rgb(120, 70, 50), 0.12)) end
	elseif outfit == "Paysan" then
		add("T", V(2.04, 0.8, 1.08), CF(0, 1.75, 0), A, M.Fabric)
		add("T", V(2.5, 1.1, 1.5), CF(0, 3.5, 0.05), STRAW, M.Grass)
		add("T", V(0.6, 0.6, 0.1), CF(-0.5, 2.7, -0.56) * rot(0, 0, 12), C, M.Fabric) -- pièce recousue
	elseif outfit == "Armure" then
		for i = 0, 3 do add("T", V(2.1 - i * 0.02, 0.42, 1.14), CF(0, 3.75 - i * 0.46, 0), i % 2 == 0 and A:Lerp(INK, 0.25) or A, M.Metal) end
		add("T", V(0.8, 0.8, 0.1), CF(0, 3.25, -0.62) * rot(0, 0, 45), GOLD, M.Metal)
		for k = -1, 1 do add("T", V(0.68, 1.1, 1.2), CF(k * 0.72, 1.6, 0), k == 0 and rgb(150, 38, 38) or A, k == 0 and M.Fabric or M.Metal) end
		for _, l in ipairs({ "RA", "LA" }) do add(l, V(1.3, 0.75, 1.35), CF(PIVOT[l].X * 1.05, 3.75, 0) * rot(0, 0, PIVOT[l].X > 0 and -10 or 10), A:Lerp(INK, 0.25), M.Metal) end
	end
	if outfit == "Moine" then
		add("T", V(0.75, 2.5, 1.16), CF(-0.3, 3, 0) * rot(0, 0, 32), B, M.Fabric)
		for i = 0, 8 do
			local a = i / 8 * math.pi
			add("T", V(0.26, 0.26, 0.26), CF(math.cos(a) * 0.72, 3.75 - math.sin(a) * 0.85, -0.6), rgb(92, 52, 34), M.Wood, BALL)
		end
	end

	-- L'emblème de sa maison, brodé dans le dos
	if look.Emblem then
		local back = (outfit == "Cape" and 0.86 or outfit == "Noble" and 0.7 or outfit == "Paysan" and 0.84 or 0.62)
		People.Crest(add("T", V(1.15, 1.15, 0.05), CF(0, 3.15, back), C, M.Fabric), look.Emblem, look.Seal)
	end

	-- Bras, manches et mains
	for _, l in ipairs({ "RA", "LA" }) do
		local x = PIVOT[l].X
		local sleeve = (outfit == "Gilet" or outfit == "Cape") and B or outfit == "Armure" and rgb(120, 34, 34) or A
		if bare or outfit == "Moine" and l == "RA" then
			add(l, V(0.92, 1.85, 0.94), CF(x, 3.05, 0), skin)
			add(l, V(0.98, 0.5, 1), CF(x, 2.45, 0), rgb(84, 58, 42), M.Fabric)
		elseif outfit == "Tablier" or outfit == "Paysan" then
			add(l, V(0.94, 1, 0.96), CF(x, 3.45, 0), sleeve, M.Fabric)
			add(l, V(1.04, 0.24, 1.06), CF(x, 2.95, 0), rgb(236, 230, 216), M.Fabric)
			add(l, V(0.78, 0.8, 0.8), CF(x, 2.5, 0), skin)
		else
			local wide = (outfit == "Noble" or outfit == "Ample" or outfit == "Robe") and 1.28 or 1
			add(l, V(0.96, 1.1, 0.98), CF(x, 3.42, 0), sleeve, M.Fabric)
			add(l, V(0.98 * wide, 0.8, 1 * wide), CF(x, 2.55, 0), sleeve, M.Fabric)
			add(l, V(1.02 * wide, 0.16, 1.04 * wide), CF(x, 2.2, 0), outfit == "Noble" and GOLD or C, M.Fabric)
		end
		add(l, V(0.66, 0.42, 0.7), CF(x, 1.92, 0), skin)
	end

	-- Tête
	local head = add("H", V(1.22, 1.22, 1.2), CF(0, 4.68, 0), skin)
	face(head, look)
	add("T", V(0.6, 0.3, 0.6), CF(0, 4.05, 0), skin)
	for _, k in ipairs({ -1, 1 }) do add("H", V(0.12, 0.32, 0.26), CF(k * 0.65, 4.66, 0.02), skin) end
	local hair, style = look.HairColor, look.Hair
	local covered = look.Hat == "Casque" or look.Hat == "Bonnet"
	if style == "Chauve" then
		if look.Dots then for i = 0, 5 do add("H", V(0.09, 0.03, 0.09), CF(-0.14 + i % 2 * 0.28, 5.3, -0.36 + math.floor(i / 2) * 0.2), rgb(120, 74, 60)) end end
	elseif style == "Degarni" then
		add("H", V(1.32, 0.6, 0.6), CF(0, 4.75, 0.38), hair)
		add("H", V(0.4, 0.4, 0.4), CF(0, 5.2, 0.45), hair, nil, BALL)
	else
		if not covered then add("H", V(1.32, 0.34, 1.3), CF(0, 5.25, 0.02), hair) end
		add("H", V(1.32, 1.1, 0.42), CF(0, 4.85, 0.46), hair)
		for _, k in ipairs({ -1, 1 }) do
			add("H", V(0.14, girl and 1.25 or 0.75, 0.4), CF(k * 0.66, girl and 4.6 or 4.95, -0.22), hair)
			if not covered then add("H", V(0.5, 0.26, 0.14), CF(k * 0.36, 5.12, -0.62) * rot(0, 0, k * -14), hair) end
		end
	end
	if style == "Chignon" and not covered then
		add("H", V(0.62, 0.62, 0.62), CF(0, 5.68, 0.1), hair, nil, BALL)
		add("H", V(1.1, 0.1, 0.1), CF(0, 5.62, 0.1) * rot(0, 20, 0), look.Outfit == "Noble" and GOLD or WOOD, M.Wood)
	elseif style == "Queue" then
		if not covered then add("H", V(0.44, 0.44, 0.44), CF(0, 5.5, 0.45), C) end
		add("H", V(0.46, 2, 0.34), CF(0, 4.6, 0.86) * rot(-10, 0, 0), hair)
	elseif style == "Long" then
		add("H", V(1.2, 2, 0.32), CF(0, 4, 0.62), hair)
	elseif style == "Tresse" then
		for i = 0, 4 do add("H", V(0.42 - i * 0.03, 0.42, 0.38), CF(girl and 0.5 or 0, 4.45 - i * 0.38, 0.72), i == 4 and C or hair, nil, BALL) end
	elseif style == "Macarons" then
		for _, k in ipairs({ -1, 1 }) do
			add("H", V(0.62, 0.62, 0.62), CF(k * 0.56, 5.5, 0.1), hair, nil, BALL)
			add("H", V(0.12, 0.9, 0.06), CF(k * 0.78, 4.95, -0.05), C, M.Fabric)
		end
	elseif style == "Epingles" then
		add("H", V(0.8, 0.8, 0.8), CF(0, 5.6, 0.25), hair, nil, BALL)
		add("H", V(1.7, 0.09, 0.09), CF(0, 5.6, 0.25) * rot(0, 0, 14), GOLD, M.Metal)
		add("H", V(0.3, 0.3, 0.3), CF(0.55, 5.42, -0.25), rgb(226, 90, 110), nil, BALL)
		add("H", V(1.1, 1.5, 0.3), CF(0, 4.2, 0.6), hair)
	end
	-- Barbes
	if look.Beard == "Moustache" or look.Beard == "Longue" or look.Beard == "Pleine" then
		for _, k in ipairs({ -1, 1 }) do add("H", V(0.44, 0.13, 0.12), CF(k * 0.2, 4.42, -0.64) * rot(0, 0, k * -16), hair) end
	end
	if look.Beard == "Bouc" then
		add("H", V(0.3, 0.5, 0.2), CF(0, 4, -0.58), hair)
	elseif look.Beard == "Pleine" then
		add("H", V(1.28, 0.42, 0.5), CF(0, 4.16, -0.42), hair)
		add("H", V(0.9, 0.4, 0.4), CF(0, 3.92, -0.45), hair)
	elseif look.Beard == "Longue" then
		add("H", V(1.1, 0.36, 0.36), CF(0, 4.14, -0.5), hair)
		add("H", V(0.72, 0.8, 0.3), CF(0, 3.72, -0.6), hair)
		add("H", V(0.4, 0.6, 0.22), CF(0, 3.2, -0.62), hair)
	end
	-- Coiffes
	local hat = look.Hat
	if hat == "Paille" or hat == "Voile" then
		local straw = hat == "Voile" and rgb(70, 62, 58) or STRAW
		for i = 0, 3 do add("H", V(0.2, 2.9 - i * 0.72, 2.9 - i * 0.72), CF(0, 5.28 + i * 0.2, 0) * rot(0, 0, 90), straw:Lerp(INK, i % 2 * 0.12), M.WoodPlanks, CYL) end
		add("H", V(0.3, 0.3, 0.3), CF(0, 6.02, 0), straw:Lerp(INK, 0.4), nil, BALL)
		if hat == "Voile" then
			for i = 0, 5 do
				local a = i / 6 * math.pi * 2 + 0.52
				local p = add("H", V(1.4, 1.1, 0.05), CF(0, 4.75, 0) * rot(0, math.deg(a), 0) * CF(0, 0, -1.25), rgb(40, 38, 46), M.Fabric)
				p.Transparency = i == 0 and 1 or 0.35
			end
		else
			for _, k in ipairs({ -1, 1 }) do add("H", V(0.06, 1.25, 0.06), CF(k * 0.62, 4.65, -0.3) * rot(-12, 0, k * -8), rgb(140, 60, 40)) end
		end
	elseif hat == "Lettre" then
		add("H", V(1.4, 0.42, 1.36), CF(0, 5.38, 0), INK, M.Fabric)
		add("H", V(1, 0.6, 0.8), CF(0, 5.75, 0.2), INK, M.Fabric)
		for _, k in ipairs({ -1, 1 }) do add("H", V(1.1, 0.24, 0.06), CF(k * 1.15, 5.45, 0.4) * rot(0, 0, k * -6), INK, M.Fabric) end
		add("H", V(0.24, 0.24, 0.1), CF(0, 5.4, -0.7), rgb(110, 190, 150))
	elseif hat == "Bandeau" then
		add("H", V(1.3, 0.24, 1.28), CF(0, 5.08, 0), C, M.Fabric)
		for _, k in ipairs({ -1, 1 }) do add("H", V(0.2, 0.8, 0.06), CF(k * 0.16, 4.75, 0.74) * rot(-14, 0, k * 14), C, M.Fabric) end
	elseif hat == "Bonnet" then
		add("H", V(1.4, 0.4, 1.38), CF(0, 5.3, 0), C, M.Fabric)
		add("H", V(1.2, 0.5, 1.2), CF(0, 5.62, 0.05), A, M.Fabric)
	elseif hat == "Casque" then
		add("H", V(1.44, 0.62, 1.42), CF(0, 5.28, 0.02), STEEL:Lerp(INK, 0.45), M.Metal)
		add("H", V(1, 0.4, 1), CF(0, 5.72, 0), STEEL:Lerp(INK, 0.35), M.Metal)
		add("H", V(1.5, 0.7, 0.2), CF(0, 4.6, 0.72), STEEL:Lerp(INK, 0.5), M.Metal)
		add("H", V(0.5, 0.2, 0.12), CF(0, 5.2, -0.74), GOLD, M.Metal)
		add("H", V(0.12, look.Plume and 0.9 or 0.35, look.Plume and 0.9 or 0.12), CF(0, look.Plume and 6.3 or 6.05, 0.1), rgb(190, 36, 36), M.Fabric)
	end

	-- Objet du métier : dans la main droite, sur le dos ou à la ceinture
	local prop, hx = look.Prop, PIVOT.RA.X
	if prop == "Epee" then
		add("T", V(0.2, 3.1, 0.34), CF(-1.12, 1.95, 0.35) * rot(28, 0, 6), rgb(44, 32, 40), M.Wood)
		add("T", V(0.3, 0.12, 0.6), CF(-1.2, 3.35, -0.42) * rot(28, 0, 6), GOLD, M.Metal)
		add("T", V(0.18, 0.7, 0.2), CF(-1.23, 3.7, -0.6) * rot(28, 0, 6), rgb(120, 36, 36), M.Fabric)
	elseif prop == "Lance" then
		add("RA", V(0.18, 7.6, 0.18), CF(hx, 3.6, -0.42), WOOD, M.Wood)
		add("RA", V(0.12, 1.1, 0.42), CF(hx, 7.8, -0.42), STEEL, M.Metal)
		add("RA", V(0.36, 0.4, 0.36), CF(hx, 7.15, -0.42), rgb(180, 30, 34), M.Fabric)
	elseif prop == "Marteau" then
		add("RA", V(0.2, 0.2, 1.7), CF(hx, 1.9, -0.7), WOOD, M.Wood)
		add("RA", V(0.55, 0.95, 0.6), CF(hx, 1.9, -1.5), rgb(76, 76, 86), M.Metal)
	elseif prop == "Fourche" or prop == "Houe" or prop == "Balai" or prop == "Baton" then
		add("RA", V(0.17, 5.4, 0.17), CF(hx, 2.7, -0.45), WOOD, M.Wood)
		if prop == "Fourche" then
			for k = -1, 1 do add("RA", V(0.1, 0.9, 0.1), CF(hx + k * 0.25, 5.8, -0.45), STEEL, M.Metal) end
			add("RA", V(0.62, 0.12, 0.12), CF(hx, 5.35, -0.45), STEEL, M.Metal)
		elseif prop == "Houe" then
			add("RA", V(0.7, 0.14, 0.8), CF(hx, 5.35, -0.85), STEEL, M.Metal)
		elseif prop == "Balai" then
			add("RA", V(0.9, 0.9, 0.4), CF(hx, 0.4, -0.45), STRAW, M.Grass)
		else
			add("RA", V(0.7, 0.7, 0.16), CF(hx, 5.7, -0.45) * rot(0, 0, 45), GOLD, M.Metal)
		end
	elseif prop == "Plateau" then
		add("RA", V(1.5, 0.12, 1.2), CF(hx - 0.3, 1.95, -0.85), WOOD, M.WoodPlanks)
		add("RA", V(0.45, 0.5, 0.45), CF(hx - 0.55, 2.25, -0.85), rgb(150, 190, 180), nil, BALL)
		add("RA", V(0.28, 0.26, 0.28), CF(hx, 2.12, -0.75), rgb(240, 238, 230))
	elseif prop == "Boulier" then
		add("RA", V(1.3, 0.12, 0.8), CF(hx - 0.3, 1.95, -0.7), WOOD, M.Wood)
		for k = -1, 1 do add("RA", V(0.16, 0.2, 0.6), CF(hx - 0.3 + k * 0.35, 2.05, -0.7), rgb(180, 40, 36)) end
	elseif prop == "Panier" then
		add("RA", V(1.1, 0.7, 0.9), CF(hx, 1.35, -0.2), STRAW, M.WoodPlanks)
		for k = -1, 1 do add("RA", V(0.4, 0.4, 0.4), CF(hx + k * 0.3, 1.8, -0.2), ({ rgb(200, 70, 50), rgb(120, 160, 70), rgb(230, 170, 70) })[k + 2], nil, BALL) end
	elseif prop == "Hotte" then
		add("T", V(1.5, 1.9, 0.9), CF(0, 3.1, 1.02), STRAW, M.WoodPlanks)
		for k = -1, 1 do add("T", V(0.5, 0.7, 0.5), CF(k * 0.42, 4.2, 1.02), rgb(90 + k * 25, 140, 72), M.Grass, BALL) end
	elseif prop == "Eventail" then
		add("RA", V(1.2, 0.75, 0.06), CF(hx, 1.75, -0.75) * rot(-20, 0, 0), B, M.Fabric)
		add("RA", V(0.14, 0.5, 0.1), CF(hx, 1.75, -0.6), C, M.Wood)
	elseif prop == "Rouleau" then
		add("RA", V(0.3, 1.5, 0.3), CF(hx, 1.95, -0.5) * rot(70, 0, 0), rgb(240, 230, 205))
		add("RA", V(0.36, 0.2, 0.36), CF(hx, 1.95, -0.5) * rot(70, 0, 0), rgb(170, 44, 40))
	elseif prop == "Planche" then
		add("RA", V(0.7, 0.18, 5), CF(hx + 0.3, 4.35, 0), rgb(196, 150, 100), M.WoodPlanks)
	elseif prop == "Tissu" then
		add("RA", V(0.6, 0.6, 1.6), CF(hx, 2, -0.6), rgb(200, 70, 90), M.Fabric)
		add("RA", V(0.5, 1.3, 0.08), CF(hx, 1.5, -1.3), rgb(200, 70, 90), M.Fabric)
	elseif prop == "Cithare" then -- guzheng : longue caisse bombée, 21 cordes, chevalets blancs en diagonale, deux tréteaux
		local long, y, z = 7.2, 2.95, -2.05
		local SOUND, SIDE, INLAY = rgb(206, 158, 98), rgb(74, 30, 24), rgb(214, 176, 92)
		add("T", V(long, 0.3, 1.5), CF(0, y - 0.12, z), SIDE, M.Wood)
		add("T", V(long - 0.5, 0.12, 0.62), CF(0, y + 0.12, z), SOUND, M.Wood)
		for k = -1, 1, 2 do
			add("T", V(long - 0.5, 0.12, 0.5), CF(0, y + 0.075, z + k * 0.51) * rot(k * 13, 0, 0), SOUND, M.Wood)
			add("T", V(0.42, 0.34, 1.56), CF(k * (long / 2 - 0.1), y - 0.04, z) * rot(0, 0, k * -9), SIDE, M.Wood) -- têtes recourbées
			add("T", V(0.1, 0.16, 1.4), CF(k * (long / 2 - 0.62), y + 0.2, z), rgb(238, 230, 212)) -- sillets
			add("T", V(0.5, 0.02, 0.9), CF(k * (long / 2 - 0.34), y + 0.2, z), INLAY, M.Metal)
			-- Tréteaux
			for n = -1, 1, 2 do add("T", V(0.16, 2.75, 0.16), CF(k * 2.5, y - 1.62, z + n * 0.42) * rot(n * 13, 0, 0), SIDE, M.Wood) end
			add("T", V(0.14, 0.14, 1.1), CF(k * 2.5, y - 1.9, z), SIDE, M.Wood)
			add("T", V(0.24, 0.12, 1.5), CF(k * 2.5, y - 0.3, z), SIDE, M.Wood)
		end
		for k = 0, 20 do -- cordes et chevalets
			local f = k / 20
			add("T", V(long - 1.3, 0.018, 0.018), CF(0, y + 0.3 - 0.1 * (2 * f - 1) ^ 2, z - 0.64 + f * 1.28), k % 5 == 0 and rgb(70, 150, 96) or rgb(244, 240, 230), M.Metal)
			if k % 2 == 0 then add("T", V(0.12, 0.2, 0.09), CF(1.9 - f * 3.1, y + 0.21 - 0.09 * (2 * f - 1) ^ 2, z - 0.64 + f * 1.28), rgb(250, 246, 236)) end
		end
		add("T", V(1.7, 0.25, 1.3), CF(0, 1.62, 0.1), SIDE, M.Wood) -- tabouret
		for k = -1, 1, 2 do for n = -1, 1, 2 do add("T", V(0.18, 1.55, 0.18), CF(k * 0.65, 0.78, 0.1 + n * 0.45), SIDE, M.Wood) end end
	elseif prop == "Ombrelle" then
		add("RA", V(0.12, 4.4, 0.12), CF(hx, 3.9, -0.5), WOOD, M.Wood)
		add("RA", V(0.14, 3.6, 3.6), CF(hx, 6, -0.5) * rot(0, 0, 90), A, M.Fabric, CYL)
		add("RA", V(0.2, 2, 2), CF(hx, 6.2, -0.5) * rot(0, 0, 90), B, M.Fabric, CYL)
	elseif prop == "Lanterne" then
		add("RA", V(0.1, 0.1, 1.5), CF(hx, 1.95, -0.8), WOOD, M.Wood)
		local l = add("RA", V(0.7, 0.8, 0.7), CF(hx, 1.35, -1.5), rgb(255, 170, 90), M.Neon)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = rgb(255, 190, 135), 9, 0.55
		light.Parent = l
	end
	-- Objets des chefs : chacun porte le symbole de sa maison
	local function hand(l, size, x, y, z, turn, color, material, shape, clear)
		local px = l == "RA" and hx or -hx
		local p = add(l, size, CF(px + (l == "RA" and x or -x), y, z) * (turn or CF()), color, material, shape)
		if clear then p.Transparency = clear end
		return p
	end
	if prop == "Maitre" then
		local JADE, IRON, BONE = rgb(96, 178, 130), rgb(70, 72, 82), rgb(226, 214, 188)
		local function staff(h, color, r) hand("RA", V(r or 0.2, h, r or 0.2), 0, h / 2, -0.5, nil, color, M.Wood) end
		local function sword(blade, guard, long, wide)
			hand("RA", V(0.18, 0.9, 0.2), 0, 1.92, -0.45, rot(-90, 0, 0), INK, M.Wood)
			hand("RA", V(0.75, 0.16, 0.26), 0, 1.92, -0.95, rot(-90, 0, 0), guard, M.Metal)
			hand("RA", V(wide or 0.3, long, 0.09), 0, 1.92, -1.05 - long / 2, rot(-90, 0, 0), blade, M.Metal)
		end
		local make = {
			Shaolin = function() -- khakkhara aux douze anneaux, sceptre ruyi de jade
				staff(7.2, rgb(92, 48, 32)) hand("RA", V(0.4, 0.5, 0.4), 0, 7.3, -0.5, nil, GOLD, M.Metal)
				for k = 0, 9 do local a = k / 10 * math.pi * 2 hand("RA", V(0.44, 0.16, 0.16), math.cos(a) * 0.62, 8.2 + math.sin(a) * 0.78, -0.5, rot(0, 0, math.deg(a) + 90), GOLD, M.Metal) end
				hand("RA", V(0.14, 1.5, 0.14), 0, 8.2, -0.5, nil, GOLD, M.Metal) hand("RA", V(0.34, 0.34, 0.34), 0, 9.2, -0.5, nil, GOLD, M.Metal, BALL)
				for k = 0, 5 do hand("RA", V(0.08, 0.52, 0.52), (k % 2 == 0 and -1 or 1) * 0.66, 7.5 + math.floor(k / 2) * 0.42, -0.5, rot(0, 24 * (k % 3), 0), rgb(244, 206, 110), M.Metal, CYL) end
				hand("LA", V(0.2, 1.7, 0.26), 0, 2.35, -0.7, rot(-28, 0, 0), JADE, M.Marble) hand("LA", V(0.85, 0.24, 0.6), 0, 3.15, -1.15, rot(-60, 0, 0), JADE, M.Marble) hand("LA", V(0.44, 0.4, 0.44), 0, 1.55, -0.3, nil, JADE, M.Marble, BALL)
				hand("LA", V(0.08, 0.8, 0.08), 0, 1.1, -0.25, nil, rgb(180, 40, 40), M.Fabric)
			end,
			Wudang = function() -- chasse-mouches de crin blanc
				hand("RA", V(0.2, 1.5, 0.2), 0, 2, -0.6, rot(-50, 0, 0), rgb(92, 54, 38), M.Wood) hand("RA", V(0.34, 0.3, 0.34), 0, 2.5, -1.15, nil, GOLD, M.Metal, BALL)
				for k = -2, 2 do hand("RA", V(0.16, 2.3, 0.16), k * 0.13, 1.5, -1.35 - math.abs(k) * 0.05, rot(8, 0, k * -5), rgb(246, 246, 250), M.Fabric) end
			end,
			MontHua = function() -- branche de prunier en fleur
				hand("RA", V(0.16, 2.9, 0.16), 0, 2.9, -0.75, rot(-18, 0, 0), rgb(82, 54, 46), M.Wood) hand("RA", V(0.12, 1.3, 0.12), 0.3, 3.8, -1.05, rot(-10, 0, -38), rgb(82, 54, 46), M.Wood) hand("RA", V(0.12, 1.1, 0.12), -0.28, 3.3, -0.95, rot(-10, 0, 42), rgb(82, 54, 46), M.Wood)
				for k = 0, 8 do hand("RA", V(0.36, 0.36, 0.36), math.sin(k * 2.1) * 0.55, 3 + k * 0.17, -0.95 - k % 3 * 0.12, nil, k % 3 == 0 and rgb(255, 232, 240) or rgb(244, 140, 176), nil, BALL) end
			end,
			Kunlun = function() -- flûte de jade blanc
				hand("RA", V(0.24, 2.9, 0.24), -0.5, 2, -0.85, rot(0, 0, 82), rgb(226, 242, 234), M.Marble) for k = -2, 2 do hand("RA", V(0.1, 0.1, 0.08), -0.5 + k * 0.34, 2 - k * 0.05, -0.99, nil, INK) end
				hand("RA", V(0.08, 0.9, 0.08), 0.85, 1.6, -0.85, nil, rgb(90, 150, 210), M.Fabric)
			end,
			Emei = function() -- lotus d'or, aiguilles entre les doigts
				hand("LA", V(0.6, 0.6, 0.6), 0, 2.35, -0.7, nil, rgb(250, 224, 140), M.Metal, BALL) for k = 0, 7 do local a = k / 8 * 360 hand("LA", V(0.34, 0.85, 0.1), 0, 2.4, -0.7, rot(0, a, 0) * CF(0, 0, -0.42) * rot(-34, 0, 0), GOLD, M.Metal) end
				for k = -1, 1 do hand("RA", V(0.06, 1.7, 0.06), k * 0.2, 1.5, -0.8, rot(-70, k * -9, 0), STEEL, M.Metal) end
			end,
			Kongtong = function() -- gantelets de bronze aux sept clous
				for _, l in ipairs({ "RA", "LA" }) do hand(l, V(1.14, 1.2, 1.16), 0, 2.35, 0, nil, rgb(176, 112, 56), M.Metal) hand(l, V(1, 0.62, 1), 0, 1.75, 0, nil, rgb(140, 84, 44), M.Metal) for k = 0, 6 do hand(l, V(0.22, 0.22, 0.22), -0.36 + k % 4 * 0.24, 1.6 + math.floor(k / 4) * 0.26, -0.52, nil, GOLD, M.Metal, BALL) end end
			end,
			Qingcheng = function() -- gourde et tablette de jade
				hand("RA", V(0.95, 0.95, 0.95), 0, 1.2, -0.4, nil, rgb(190, 126, 62), M.Wood, BALL) hand("RA", V(0.62, 0.62, 0.62), 0, 1.85, -0.4, nil, rgb(200, 138, 70), M.Wood, BALL) hand("RA", V(0.18, 0.3, 0.18), 0, 2.2, -0.4, nil, rgb(90, 50, 36), M.Wood) hand("RA", V(0.7, 0.12, 0.7), 0, 1.58, -0.4, nil, rgb(170, 40, 40), M.Fabric)
				hand("LA", V(0.6, 1.9, 0.1), 0, 2.75, -0.75, rot(-8, 0, 0), JADE, M.Marble) hand("LA", V(0.36, 1.2, 0.12), 0, 2.85, -0.77, rot(-8, 0, 0), rgb(150, 214, 176), M.Marble)
			end,
			Zhongnan = function() -- règle de fer et rouleau
				hand("RA", V(0.44, 3.3, 0.16), 0, 1.92, -2, rot(-90, 0, 0), IRON, M.Metal) for k = 0, 6 do hand("RA", V(0.46, 0.05, 0.18), 0, 1.92, -0.7 - k * 0.42, rot(-90, 0, 0), GOLD, M.Metal) end
				hand("LA", V(0.36, 1.7, 0.36), 0, 2, -0.6, rot(80, 0, 0), rgb(240, 230, 205)) hand("LA", V(0.42, 0.24, 0.42), 0, 2, -0.6, rot(80, 0, 0), rgb(60, 74, 112))
			end,
			Mendiants = function() -- bâton de jade vert et gourde de vin
				staff(6.4, rgb(74, 160, 88), 0.26) for k = 0, 5 do hand("RA", V(0.34, 0.12, 0.34), 0, 0.7 + k * 1.05, -0.5, nil, rgb(46, 112, 62), M.Wood) end
				hand("LA", V(0.9, 0.9, 0.9), 0, 1.3, -0.5, nil, rgb(176, 100, 48), M.Wood, BALL) hand("LA", V(0.56, 0.56, 0.56), 0, 1.9, -0.5, nil, rgb(186, 110, 54), M.Wood, BALL) hand("LA", V(0.6, 0.1, 0.6), 0, 1.66, -0.5, nil, rgb(170, 40, 36), M.Fabric)
			end,
			Namgung = function() -- l'épée de l'Empereur
				sword(rgb(224, 236, 250), GOLD, 4.4, 0.42) hand("RA", V(0.14, 4, 0.12), 0, 1.92, -3.1, rot(-90, 0, 0), GOLD, M.Metal) hand("RA", V(0.36, 0.36, 0.36), 0, 1.92, -0.95, nil, rgb(60, 130, 230), M.Neon, BALL)
			end,
			Tang = function() -- éventail d'acier
				for k = -4, 4 do hand("RA", V(0.36, 1.7, 0.07), 0, 1.95, -0.75, rot(-14, 0, k * -15) * CF(0, 0.95, k * 0.012), k % 2 == 0 and STEEL or rgb(90, 160, 104), M.Metal) hand("RA", V(0.08, 0.5, 0.08), 0, 1.95, -0.75, rot(-14, 0, k * -15) * CF(0, 1.95, 0), STEEL, M.Metal) end
			end,
			Hao = function() -- un demi-masque et l'éventail noir
				add("H", V(0.56, 0.62, 0.14), CF(-0.27, 4.86, -0.66), rgb(240, 228, 220)) add("H", V(0.24, 0.1, 0.06), CF(-0.27, 4.84, -0.74), INK)
				for k = -4, 4 do hand("RA", V(0.36, 1.7, 0.07), 0, 1.95, -0.75, rot(-14, 0, k * -15) * CF(0, 0.95, k * 0.012), k % 2 == 0 and INK or rgb(176, 50, 96), M.Fabric) end
			end,
			Zhuge = function() -- éventail en plumes de grue
				hand("RA", V(0.16, 1.1, 0.16), 0, 1.9, -0.7, nil, rgb(92, 54, 38), M.Wood) for k = -3, 3 do hand("RA", V(0.46, 2, 0.08), 0, 2.2, -0.75, rot(-10, 0, k * -17) * CF(0, 1.15, k * 0.015), WHITE, M.Fabric) hand("RA", V(0.36, 0.5, 0.09), 0, 2.2, -0.75, rot(-10, 0, k * -17) * CF(0, 2.05, k * 0.015), rgb(60, 56, 70), M.Fabric) end
				hand("RA", V(0.4, 0.4, 0.2), 0, 2.4, -0.78, nil, JADE, M.Marble)
			end,
			Murong = function() -- miroir de bronze
				hand("LA", V(0.2, 2.1, 2.1), 0, 2.5, -1, rot(0, 90, 0), rgb(176, 124, 66), M.Metal, CYL) hand("LA", V(0.24, 1.7, 1.7), 0, 2.5, -1.02, rot(0, 90, 0), rgb(206, 236, 240), M.Glass, CYL)
				sword(rgb(214, 236, 238), rgb(70, 160, 170), 3.6)
			end,
			Peng = function() -- le grand sabre aux neuf anneaux
				hand("RA", V(0.24, 1.5, 0.26), 0, 1.92, -0.5, rot(-90, 0, 0), rgb(120, 30, 30), M.Fabric) hand("RA", V(0.9, 0.2, 0.6), 0, 1.92, -1.25, rot(-90, 0, 0), GOLD, M.Metal)
				hand("RA", V(0.16, 4.2, 1.15), 0, 2.05, -3.3, rot(-90, 0, 0), STEEL, M.Metal) hand("RA", V(0.18, 1, 1.5), 0, 2.2, -5.1, rot(-70, 0, 0), STEEL, M.Metal)
				for k = 0, 8 do hand("RA", V(0.1, 0.42, 0.42), 0, 2.72, -1.6 - k * 0.42, nil, GOLD, M.Metal, CYL) end
			end,
			ForetVerte = function() -- hache à deux tranchants
				staff(6, rgb(84, 56, 40), 0.3) for _, k in ipairs({ -1, 1 }) do hand("RA", V(1.2, 1.7, 0.2), k * 0.8, 5.5, -0.5, nil, rgb(150, 154, 160), M.Metal) hand("RA", V(0.4, 2.4, 0.14), k * 1.4, 5.5, -0.5, nil, STEEL, M.Metal) end
				hand("RA", V(0.5, 0.7, 0.4), 0, 5.5, -0.5, nil, IRON, M.Metal) add("T", V(2.7, 0.7, 1.5), CF(0, 3.95, 0.1), rgb(110, 78, 54), M.Fabric)
			end,
			CoursDeau = function() -- trident et compas
				staff(7, rgb(60, 84, 110)) hand("RA", V(1.3, 0.2, 0.2), 0, 6.9, -0.5, nil, GOLD, M.Metal) for k = -1, 1 do hand("RA", V(0.16, k == 0 and 1.8 or 1.3, 0.16), k * 0.55, k == 0 and 7.8 or 7.5, -0.5, nil, STEEL, M.Metal) end
				hand("LA", V(0.24, 0.9, 0.9), 0, 2.1, -0.7, rot(0, 0, 90), GOLD, M.Metal, CYL) hand("LA", V(0.08, 0.06, 0.6), 0, 2.26, -0.7, rot(0, 35, 0), rgb(200, 40, 40))
			end,
			HallMort = function() -- masque blanc, deux dagues
				add("H", V(1.1, 1.16, 0.14), CF(0, 4.68, -0.66), rgb(238, 238, 240)) for _, k in ipairs({ -1, 1 }) do add("H", V(0.3, 0.1, 0.06), CF(k * 0.24, 4.78, -0.74) * rot(0, 0, k * 10), INK) end add("H", V(0.08, 0.5, 0.06), CF(0.28, 4.5, -0.74), rgb(170, 20, 30))
				for _, l in ipairs({ "RA", "LA" }) do hand(l, V(0.2, 0.7, 0.2), 0, 1.85, -0.35, rot(-90, 0, 0), INK, M.Wood) hand(l, V(0.26, 1.7, 0.07), 0, 1.85, -1.5, rot(-90, 0, 0), STEEL, M.Metal) end
			end,
			Sang = function() -- faux et coupe de sang
				staff(7.4, rgb(50, 22, 28)) for k = 0, 4 do hand("RA", V(0.12, 0.9, 0.5 - k * 0.07), 0, 7.4 - k * k * 0.12, -0.9 - k * 0.75, rot(-70 - k * 9, 0, 0), rgb(196, 40, 48), M.Metal) end
				hand("LA", V(0.24, 0.6, 0.24), 0, 2.1, -0.7, nil, BONE, M.Marble) hand("LA", V(0.85, 0.7, 0.85), 0, 2.65, -0.7, nil, BONE, M.Marble, BALL) hand("LA", V(0.1, 0.62, 0.62), 0, 2.94, -0.7, rot(0, 0, 90), rgb(170, 10, 20), M.Neon, CYL)
			end,
			Culte = function() -- couronne et sabre du Démon
				for k = 0, 6 do local a = math.rad(-105 + k * 35) add("H", V(0.16, k == 3 and 1.3 or 0.7 + k % 2 * 0.2, 0.16), CF(math.sin(a) * 0.62, 5.7, -math.cos(a) * 0.62), k % 2 == 0 and rgb(170, 22, 32) or rgb(50, 40, 48), M.Metal) end
				add("H", V(1.4, 0.24, 1.38), CF(0, 5.3, 0), rgb(40, 32, 38), M.Metal) add("H", V(0.26, 0.26, 0.12), CF(0, 5.34, -0.7), rgb(255, 40, 40), M.Neon)
				sword(rgb(44, 34, 42), rgb(150, 20, 28), 4.8, 0.62) hand("RA", V(0.12, 4.4, 0.12), 0, 1.92, -3.3, rot(-90, 0, 0), rgb(255, 46, 40), M.Neon)
				for _, k in ipairs({ -1, 1 }) do add("T", V(1.1, 0.4, 1.2), CF(k * 1.4, 4.05, 0) * rot(0, 0, k * 24), rgb(50, 40, 48), M.Metal) add("T", V(0.3, 1, 0.3), CF(k * 1.85, 4.6, 0) * rot(0, 0, k * -20), BONE, M.Marble) end
			end,
			Glace = function() -- sceptre de glace, diadème
				staff(6.6, rgb(200, 226, 244)) for k = 0, 5 do hand("RA", V(0.3, 1.3 - k % 2 * 0.4, 0.3), 0, 6.9, -0.5, rot(k * 60, 0, 40) * CF(0, 0.5, 0), rgb(176, 224, 255), M.Glass, nil, 0.15) end
				local core = hand("RA", V(0.6, 0.6, 0.6), 0, 6.9, -0.5, nil, rgb(160, 220, 255), M.Neon, BALL) core.Transparency = 0.2
				for k = -2, 2 do add("H", V(0.14, 0.9 - math.abs(k) * 0.2, 0.1), CF(k * 0.26, 5.6, -0.58) * rot(0, 0, k * -10), rgb(190, 230, 255), M.Glass) end
			end,
			Bete = function() -- bâton au crâne de tigre, peau sur les épaules
				staff(6.4, rgb(96, 64, 40), 0.28) hand("RA", V(1, 0.85, 1.1), 0, 6.8, -0.6, nil, BONE, M.Marble) hand("RA", V(0.7, 0.4, 0.6), 0, 6.5, -1.2, nil, BONE, M.Marble) for _, k in ipairs({ -1, 1 }) do hand("RA", V(0.24, 0.24, 0.1), k * 0.25, 6.9, -1.16, nil, INK) hand("RA", V(0.12, 0.6, 0.12), k * 0.22, 6.2, -1.42, nil, WHITE) end
				add("T", V(2.7, 0.8, 1.6), CF(0, 3.95, 0.1), rgb(222, 138, 48), M.Fabric) add("T", V(2.2, 2.6, 0.2), CF(0, 2.8, 0.72) * rot(-6, 0, 0), rgb(222, 138, 48), M.Fabric) for k = 0, 3 do add("T", V(2.24, 0.18, 0.22), CF(0, 3.6 - k * 0.6, 0.74 + k * 0.05) * rot(-6, 0, k % 2 * 10 - 5), INK, M.Fabric) end
			end,
			Soleil = function() -- disque solaire
				hand("RA", V(0.2, 1.7, 1.7), 0, 2.6, -0.9, rot(0, 90, 0), rgb(255, 214, 110), M.Neon, CYL) for k = 0, 9 do hand("RA", V(0.22, 0.6, 0.12), 0, 2.6, -0.9, rot(0, 0, k * 36) * CF(0, 1.15, 0), GOLD, M.Metal) end
				add("H", V(1.4, 0.24, 1.38), CF(0, 5.3, 0), GOLD, M.Metal) add("H", V(0.2, 0.8, 0.8), CF(0, 5.75, -0.55) * rot(0, 90, 0), rgb(255, 200, 90), M.Metal, CYL)
			end,
			Potala = function() -- moulin à prières et vajra
				hand("RA", V(0.16, 1.6, 0.16), 0, 2.2, -0.6, nil, rgb(92, 54, 38), M.Wood) hand("RA", V(0.8, 0.8, 0.8), 0, 3.2, -0.6, rot(0, 0, 90), GOLD, M.Metal, CYL) hand("RA", V(0.12, 0.86, 0.86), 0, 3.2, -0.6, rot(0, 0, 90), rgb(170, 30, 36), M.Metal, CYL) hand("RA", V(0.3, 0.3, 0.3), 0, 3.75, -0.6, nil, GOLD, M.Metal, BALL)
				hand("LA", V(0.2, 0.7, 0.2), 0, 1.95, -0.5, nil, GOLD, M.Metal) for _, y in ipairs({ 1.45, 2.45 }) do hand("LA", V(0.44, 0.44, 0.44), 0, y, -0.5, nil, GOLD, M.Metal, BALL) end
				add("H", V(1.3, 0.7, 1.5), CF(0, 5.55, 0), rgb(226, 170, 60), M.Fabric) add("H", V(0.4, 1, 1.6), CF(0, 5.95, 0), rgb(226, 170, 60), M.Fabric)
			end,
		}
		if make[look.House] then make[look.House]() end
	end
	if look.Mask then add("H", V(1.26, 0.5, 0.14), CF(0, 4.4, -0.6), C:Lerp(INK, 0.5), M.Fabric) end
	-- Accessoires d'activité : cachés tant qu'on ne fait pas ce geste. Membre « B » : posé au sol, devant la personne.
	local has = {}
	for _, k in ipairs(look.Acts or {}) do has[k] = true end
	local function tool(kind, l, size, at, color, material, shape)
		if has[kind] then
			add(l, size, at, color, material, shape)
			pieces[#pieces].For = kind
		end
	end
	tool("Lit", "RA", V(1.5, 1.1, 0.08), CF(0.75, 2.15, -0.95) * rot(-40, 0, 0), rgb(244, 236, 214)) tool("Lit", "RA", V(1.6, 0.14, 0.14), CF(0.75, 2.6, -1.25), rgb(150, 44, 40), M.Wood)
	tool("Mange", "LA", V(0.7, 0.4, 0.7), CF(-hx, 2.05, -0.6), rgb(238, 236, 228)) tool("Mange", "RA", V(0.06, 0.06, 1), CF(hx, 1.9, -0.9), rgb(120, 70, 44), M.Wood) tool("Mange", "RA", V(0.06, 0.06, 1), CF(hx + 0.12, 1.9, -0.9), rgb(120, 70, 44), M.Wood)
	tool("Boit", "RA", V(0.7, 0.7, 0.7), CF(hx, 1.6, -0.6), rgb(176, 104, 50), M.Wood, BALL) tool("Boit", "RA", V(0.44, 0.44, 0.44), CF(hx, 2.05, -0.6), rgb(186, 114, 56), M.Wood, BALL)
	tool("Balaye", "RA", V(0.15, 5.2, 0.15), CF(hx - 0.3, 2.5, -0.55), WOOD, M.Wood) tool("Balaye", "RA", V(1.1, 0.9, 0.4), CF(hx - 0.3, 0.2, -0.55), STRAW, M.Grass)
	tool("Champ", "RA", V(0.15, 4.8, 0.15), CF(hx, 2.4, -0.5), WOOD, M.Wood) tool("Champ", "RA", V(0.7, 0.14, 0.8), CF(hx, 0.1, -0.85), STEEL, M.Metal)
	tool("Poteau", "B", V(6.4, 0.9, 0.9), CF(0, 3.2, -2.6) * rot(0, 0, 90), rgb(150, 104, 66), M.Wood, CYL) tool("Poteau", "B", V(0.9, 1.06, 1.06), CF(0, 3.9, -2.6) * rot(0, 0, 90), rgb(206, 178, 120), M.Grass, CYL)
	for k = -1, 1 do tool("Poteau", "B", V(0.24, 0.24, 1.5), CF(k * 0.5, 3.9 - math.abs(k) * 0.9 + (k + 1) * 0.3, -2) * rot(0, k * -24, 0), rgb(120, 80, 52), M.Wood) end
	tool("Equilibre", "B", V(1.5, 1, 1), CF(0, 0.75, 0) * rot(0, 0, 90), rgb(140, 98, 64), M.Wood, CYL)
	tool("Cuisine", "B", V(2.3, 1.5, 2.3), CF(0, 1.5, -2.3), rgb(52, 48, 52), M.Metal, BALL) tool("Cuisine", "B", V(0.16, 1.7, 1.7), CF(0, 2.1, -2.3) * rot(0, 0, 90), rgb(196, 150, 84), nil, CYL) tool("Cuisine", "B", V(1.5, 0.4, 1.5), CF(0, 0.35, -2.3), rgb(255, 130, 50), M.Neon) tool("Cuisine", "RA", V(0.14, 2, 0.14), CF(hx - 0.2, 1.3, -0.9) * rot(30, 0, 0), WOOD, M.Wood)
	tool("Tir", "LA", V(0.12, 1.6, 0.16), CF(-hx, 1.9, 0.6) * rot(68, 0, 0), WOOD, M.Wood) tool("Tir", "LA", V(0.12, 1.6, 0.16), CF(-hx, 1.9, -0.7) * rot(-68, 0, 0), WOOD, M.Wood) tool("Tir", "LA", V(0.04, 0.04, 2.8), CF(-hx, 2.3, 0), rgb(240, 236, 226)) tool("Tir", "LA", V(0.06, 2.2, 0.06), CF(-hx, 2.3, 0), rgb(210, 190, 150), M.Wood)
	tool("Peint", "B", V(3.4, 0.2, 1.7), CF(0, 1.35, -1.9), rgb(96, 56, 40), M.Wood) for k = -1, 1, 2 do tool("Peint", "B", V(0.2, 1.3, 1.5), CF(k * 1.5, 0.65, -1.9), rgb(80, 46, 34), M.Wood) end tool("Peint", "B", V(1.8, 0.04, 1.2), CF(0, 1.48, -1.9), rgb(246, 240, 224)) tool("Peint", "RA", V(0.1, 1.1, 0.1), CF(hx, 1.6, -0.5) * rot(20, 0, 0), INK, M.Wood)
	tool("Affute", "B", V(1.2, 0.5, 0.6), CF(0, 0.6, -1.7), rgb(120, 122, 128), M.Slate) tool("Affute", "RA", V(3, 0.3, 0.08), CF(hx - 1, 1.9, -0.55), STEEL, M.Metal)
	tool("Tambour", "B", V(1.5, 2.6, 2.6), CF(0, 2.6, -2.4) * rot(0, 90, 0), rgb(160, 40, 34), M.Wood, CYL) tool("Tambour", "B", V(1.6, 2.3, 2.3), CF(0, 2.6, -2.4) * rot(0, 90, 0), rgb(236, 222, 190), nil, CYL) for k = -1, 1, 2 do tool("Tambour", k == 1 and "RA" or "LA", V(0.14, 1.2, 0.14), CF(k * hx, 1.5, -0.4) * rot(-60, 0, 0), WOOD, M.Wood) end
	tool("Jeu", "B", V(1.9, 0.9, 1.9), CF(0, 0.45, -2.2), rgb(196, 146, 86), M.Wood) for k = 0, 8 do tool("Jeu", "B", V(0.2, 0.14, 0.2), CF(-0.6 + k % 3 * 0.55, 0.96, -2.8 + math.floor(k / 3) * 0.55), k % 2 == 0 and INK or rgb(244, 242, 236)) end
	-- Ce qu'on porte en marchant
	tool("Seaux", "T", V(5.6, 0.18, 0.18), CF(0, 4.12, 0.05), WOOD, M.Wood) for k = -1, 1, 2 do tool("Seaux", "T", V(0.06, 1.7, 0.06), CF(k * 2.6, 3.2, 0.05), STRAW) tool("Seaux", "T", V(1.1, 1.2, 1.2), CF(k * 2.6, 1.9, 0.05) * rot(0, 0, 90), rgb(150, 104, 66), M.WoodPlanks, CYL) tool("Seaux", "T", V(0.08, 1, 1), CF(k * 2.6, 2.48, 0.05) * rot(0, 0, 90), rgb(90, 160, 190), nil, CYL) end
	tool("Caisse", "T", V(1.9, 1.4, 1.4), CF(0, 2.9, -1.5), rgb(160, 116, 72), M.WoodPlanks) tool("Livres", "T", V(1.2, 1.3, 0.9), CF(0, 2.9, -1.2), rgb(70, 90, 130)) tool("Livres", "T", V(1.1, 0.5, 0.8), CF(0, 3.7, -1.2), rgb(160, 60, 50))
	if has.Duel then -- lame tirée pendant l'assaut
		if look.Set and prop == "Epee" then tool("Duel", "RA", V(0.24, 3.2, 0.08), CF(hx, 1.92, -2.2) * rot(-90, 0, 0), STEEL, M.Metal) tool("Duel", "RA", V(0.7, 0.14, 0.2), CF(hx, 1.92, -0.6) * rot(-90, 0, 0), GOLD, M.Metal) end
	end
	-- Rôles des films
	if look.Bundle then
		add("T", V(1.7, 0.9, 0.9), CF(0, 3, -1.15), look.Cloth or rgb(245, 238, 226), M.Fabric, BALL)
		add("T", V(0.62, 0.62, 0.62), CF(0.42, 3.3, -1.25), rgb(244, 210, 180), nil, BALL)
		local glow = add("T", V(0.3, 0.3, 0.3), CF(0, 3.2, -1.4), look.Bundle, M.Neon)
		glow.Transparency = 1
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = look.Bundle, 14, 2.5
		light.Parent = glow
	end
	if look.Cart then
		add("T", V(4.6, 0.5, 8), CF(0, 2.2, 8.5), WOOD, M.WoodPlanks)
		add("T", V(3.8, 2.6, 6), CF(0, 3.7, 8.5), rgb(150, 120, 85), M.Fabric)
		for k = 0, 2 do add("T", V(1.2, 1.2, 1.2), CF(-1.1 + k * 1.1, 5.5, 7 + k), k == 1 and rgb(170, 60, 50) or WOOD, M.WoodPlanks) end
		for _, k in ipairs({ -1, 1 }) do
			add("T", V(0.4, 3.6, 3.6), CF(k * 2.5, 1.8, 8.5), rgb(58, 34, 28), M.Wood, CYL)
			add("T", V(0.25, 0.25, 6), CF(k * 1.5, 2.6, 2.4), WOOD, M.Wood)
		end
	end
	model.PrimaryPart = head
	model.Parent = parent

	-- Bras portés d'office par la tenue : ombrelle, plateau, nouveau-né…
	local BUSY = { Repos = true, Parle = true, Regarde = true, Assis = true, Comptoir = true, Chante = true }
	local carry = look.Bundle and "Berce" or (prop == "Plateau" or prop == "Boulier" or prop == "Rouleau") and "Tient" or (prop == "Ombrelle" or prop == "Lance") and "Droit" or prop == "Planche" and "Epaule" or nil
	local self = { Model = model, Head = head, Walked = 0, Pieces = pieces }
	-- pose : { Kind, T (temps), Lean }. Remplit parts et frames, à envoyer d'un coup.
	function self.Frame(where, pose, parts, frames)
		local t, kind = pose.T or 0, pose.Kind or "Repos"
		-- Les jambes suivent la distance vraiment parcourue
		local step = self.Last and (where.Position - self.Last).Magnitude or 0
		self.Last = where.Position
		if step < 6 then self.Walked += step end
		self.Pace = (self.Pace or 0) * 0.85 + (step > 0.004 and 0.15 or 0)
		local swing = math.sin(self.Walked * 1.55 / s) * 34 * math.min(1, self.Pace * 1.4)
		local breath = math.sin(t * 1.7) * 1.5
		local RA, LA, RL, LL, H, T = { -swing * 0.8 + breath, 0, 3 }, { swing * 0.8 - breath, 0, -3 }, { swing }, { -swing }, { 0, 0 }, { -math.deg(pose.Lean or 0) }
		local drop = 0
		if kind == "Forge" then
			local k = math.max(0, math.sin(t * 4.2))
			RA, LA, T = { 60 + 95 * k }, { 45, 0, 10 }, { -14 + 8 * k }
		elseif kind == "Balaye" then
			local k = math.sin(t * 2.6)
			RA, LA, T = { 42, 0, -18 + 10 * k }, { 55, 0, 24 }, { -10, 16 * k }
		elseif kind == "Champ" then
			local k = math.sin(t * 2.4)
			RA, LA, T = { 60 + 55 * k }, { 70 + 45 * k, 0, 14 }, { -28 + 14 * k }
		elseif kind == "Comptoir" then
			RA, LA, H = { 48 + 6 * math.sin(t * 5), 0, -8 }, { 48 - 6 * math.sin(t * 5), 0, 8 }, { -12, 12 * math.sin(t * 0.6) }
		elseif kind == "Parle" then
			RA, LA, H = { 55 + 22 * math.sin(t * 3.1), 0, 8 }, { 20 + 14 * math.sin(t * 2.3) }, { 3 * math.sin(t * 4), 0 }
		elseif kind == "Exercice" then
			local k = math.sin(t * 2.2)
			RA, LA, T = { 45 + 45 * k }, { 45 - 45 * k }, { -4, 14 * k }
			RL, LL, drop = { 28, 0, 14 }, { -22, 0, -14 }, 0.22
		elseif kind == "Peur" then
			-- Il recule, les mains devant lui : debout, on ne le prend plus pour quelqu'un qui tombe
			local k = math.sin(t * 20) * 3
			RA, LA, T, H = { 82 + k, 0, -14 }, { 82 - k, 0, 14 }, { 9, 6 }, { -6, 10 * math.sin(t * 3) }
			RL, LL, drop = { 14, 0, 6 }, { -16, 0, -6 }, 0.08
		elseif kind == "Sonne" then -- assis par terre, il se tient la tête
			RA, LA, T, H = { 138 + breath, 0, -26 }, { 40, 0, 16 }, { -14 }, { -16 + 5 * math.sin(t * 1.4), 7 * math.sin(t * 0.9) }
			RL, LL, drop = { 82, 0, 12 }, { 70, 0, -14 }, 1.55
		elseif kind == "Duel" then -- frappe, pare, tourne ; Side décale les deux adversaires d'un demi-temps
			local c = (t * 0.62 + (pose.Side or 0) * 0.5) % 1
			local hit, guard = math.max(0, math.sin(c * 12.566)), c > 0.5
			if guard then RA, LA, T = { 96 + 24 * hit, 0, -30 }, { 70, 0, 24 }, { 6 * hit, -14 } else RA, LA, T = { 50 + 110 * hit, 0, 14 - 40 * hit }, { 42, 0, 8 }, { -10 * hit, 28 - 52 * hit } end
			RL, LL, drop = { guard and -18 or 24 + 16 * hit, 0, 8 }, { guard and 22 or -24, 0, -8 }, 0.2
			where = where * CF(math.sin(t * 0.5) * 0.7, 0, (guard and 0.5 or -0.9) * hit)
		elseif kind == "Poteau" then
			local a, b = math.max(0, math.sin(t * 5.2)), math.max(0, -math.sin(t * 5.2))
			RA, LA, T = { 60 + 34 * a, 0, -10 * a }, { 60 + 34 * b, 0, 10 * b }, { -6, 16 * (a - b) }
			RL, LL, drop = { 24, 0, 12 }, { -20, 0, -12 }, 0.2
			where = where * CF(0, 0, -0.3 * (a + b))
		elseif kind == "Pompes" then
			local k = 0.5 + 0.5 * math.sin(t * 2.4)
			RA, LA, H = { 92 - 16 * k, 0, 10 + 22 * k }, { 92 - 16 * k, 0, -10 - 22 * k }, { 26 }
			where = where * CF(0, (1.55 - 0.85 * k) * s, 1.8 * s) * rot(-84 + 5 * k, 0, 0) * CF(0, -1.2 * s, 0)
		elseif kind == "Equilibre" then
			RA, LA, H = { 96, 0, 70 + 4 * math.sin(t * 1.3) }, { 96, 0, -70 + 4 * math.sin(t * 1.3) }, { 0 }
			RL, LL, T = { 0 }, { 88, 0, -10 }, { 0, 0, 4 * math.sin(t * 1.1) }
			where = where * CF(0, 1.5, 0)
		elseif kind == "Prie" then -- se prosterne, se relève
			local k = math.clamp(math.sin(t * 0.8) * 1.6, 0, 1)
			RL, LL, drop = { 6, 0, 4 }, { 6, 0, -4 }, 1.45
			T, H = { -62 * k }, { -14 * k }
			RA, LA = { 70 + 60 * k, 0, -24 + 24 * k }, { 70 + 60 * k, 0, 24 - 24 * k }
		elseif kind == "Lit" then
			RA, LA, H = { 58, 0, -16 }, { 58, 0, 22 }, { -20, 7 * math.sin(t * 0.7) }
		elseif kind == "Mange" then -- assis en tailleur, un bol à la main
			local k = math.max(0, math.sin(t * 1.7)) ^ 3
			RL, LL, drop = { 84, 0, 34 }, { 84, 0, -34 }, 1.5
			RA, LA, H = { 58 + 56 * k, 0, -22 }, { 74, 0, 16 }, { -10 + 6 * k, 10 * math.sin(t * 0.5) }
		elseif kind == "Boit" then
			local k = math.max(0, math.sin(t * 0.8)) ^ 3
			RA, LA, H, T = { 40 + 100 * k, 0, -8 }, { 8 + breath, 0, -4 }, { 22 * k, 12 * math.sin(t * 0.4) }, { 6 * k }
		elseif kind == "Cuisine" then
			RA, LA, T = { 62 + 8 * math.sin(t * 3), 0, 14 * math.sin(t * 3 + 1.57) }, { 30, 0, -8 }, { -12, 5 * math.sin(t * 3) }
		elseif kind == "Tir" then -- arc bandé, puis la flèche part
			local c = (t * 0.3) % 1
			local k = math.clamp(c * 1.6, 0, 1) * (c < 0.92 and 1 or 0)
			LA, RA, T, H = { 90, 0, -6 }, { 88, 0, -70 * k }, { 0, -60 }, { 0, 56 }
			RL, LL = { 0, 0, 14 }, { 0, 0, -14 }
		elseif kind == "Peint" then
			RL, LL, drop = { 84, 0, 30 }, { 84, 0, -30 }, 1.5
			RA, LA, T, H = { 58 + 8 * math.sin(t * 2.3), 0, -12 + 10 * math.sin(t * 1.6) }, { 30, 0, 6 }, { -14 }, { -18 }
		elseif kind == "Affute" then
			local k = math.sin(t * 4)
			RL, LL, drop = { 84, 0, 30 }, { 84, 0, -30 }, 1.5
			RA, LA, T, H = { 48 + 14 * k, 0, -10 }, { 52 + 14 * k, 0, 20 }, { -12 + 3 * k }, { -14 }
		elseif kind == "Tambour" then
			RA, LA, T = { 84 + 46 * math.max(0, math.sin(t * 6)), 0, -8 }, { 84 + 46 * math.max(0, -math.sin(t * 6)), 0, 8 }, { -4, 6 * math.sin(t * 6) }
		elseif kind == "Jeu" then -- go : réfléchir longtemps, poser une pierre
			local k = math.max(0, math.sin(t * 0.55)) ^ 8
			RL, LL, drop = { 84, 0, 34 }, { 84, 0, -34 }, 1.5
			RA, LA, H = k > 0.02 and { 40 + 30 * k, 0, -10 } or { 118, 0, -30 }, { 38, 0, 14 }, { -18 + 4 * math.sin(t * 0.4) }
		elseif kind == "Applaudit" then
			local k = math.abs(math.sin(t * 7))
			RA, LA, H = { 84, 0, -34 + 26 * k }, { 84, 0, 34 - 26 * k }, { 4, 8 * math.sin(t * 0.9) }
			where = where * CF(0, 0.12 * math.max(0, math.sin(t * 3.5)), 0)
		elseif kind == "Regarde" then -- bras croisés
			RA, LA, H = { 62 + breath, 0, -52 }, { 56 + breath, 0, 48 }, { -3, 16 * math.sin(t * 0.5) }
		elseif kind == "Crie" then
			local k = math.max(0, math.sin(t * 2.2))
			RA, LA, H = { 170 * k + 20, 0, 16 }, { 24, 0, -8 }, { 12 * k }
		elseif kind == "Salue" then
			local k = math.clamp(math.sin(t * 0.7) * 2, 0, 1)
			RA, LA, T, H = { 82, 0, -32 }, { 82, 0, 32 }, { -34 * k }, { -8 * k }
		elseif kind == "Danse" then -- forme lente à l'épée, ou tai-chi
			local a = t * 0.9
			RA, LA, T = { 80 + 50 * math.sin(a), 0, 40 * math.cos(a) }, { 80 - 50 * math.sin(a), 0, -40 * math.cos(a) }, { -4, 34 * math.sin(a * 0.5) }
			RL, LL, drop = { 22 * math.sin(a * 0.5), 0, 14 }, { -22 * math.sin(a * 0.5), 0, -14 }, 0.25 + 0.18 * math.sin(a)
		elseif kind == "Mendie" then
			RL, LL, drop = { 84, 0, 34 }, { 84, 0, -34 }, 1.5
			RA, LA, H = { 66 + 6 * math.sin(t * 2), 0, 4 }, { 20, 0, 8 }, { -8, 18 * math.sin(t * 0.45) }
		elseif kind == "Adosse" then -- assis, le chapeau sur les yeux
			RL, LL, drop = { 78, 0, 6 }, { 50, 0, -10 }, 1.55
			RA, LA, T, H = { 24, 0, 18 }, { 150, 0, 40 }, { 14 }, { -22 + breath }
		elseif kind == "Assis" then -- à table, on boit et on discute
			local sip = math.max(0, math.sin(t * 0.55)) ^ 6
			RA, LA = { 52 + 62 * sip, 0, -10 * sip }, { 46 + 5 * math.sin(t * 1.3), 0, 6 }
			RL, LL, drop = { 88, 0, 8 }, { 88, 0, -8 }, 0.12
			H = { -4 + 16 * sip, 18 * math.sin(t * 0.43) }
		elseif kind == "Zen" or kind == "Cithare" then
			if kind == "Zen" then
				RL, LL, drop = { 84, 0, 34 }, { 84, 0, -34 }, 1.5
				RA, LA = { 38, 0, -16 }, { 38, 0, 16 }
			else -- main droite près du sillet, main gauche qui appuie derrière les chevalets
				RL, LL, drop = { 80, 0, 6 }, { 80, 0, -6 }, 0
				RA, LA = { 62 + 5 * math.sin(t * 7), 0, 10 + 7 * math.sin(t * 2.1) }, { 62 + 4 * math.sin(t * 5.3), 0, -8 - 9 * math.sin(t * 1.7) }
				H = { -16, 8 * math.sin(t * 0.8) }
			end
		elseif kind == "Chante" then
			RA, LA = { 60 + 24 * math.sin(t * 0.9), 0, 16 + 12 * math.sin(t * 0.7) }, { 24 + 10 * math.sin(t * 0.8), 0, -14 }
			H, T = { 6 * math.sin(t * 1.4), 12 * math.sin(t * 0.6) }, { 0, 10 * math.sin(t * 0.6), 3 * math.sin(t * 0.9) }
		elseif kind == "Dort" then
			RA, LA, RL, LL, H = { 4 + breath, 0, 4 }, { 26 + breath, 0, 22 }, { 0, 0, 5 }, { 6, 0, -4 }, { 0, 14 }
			where = where * CF(0, 0.7 * s, 2.7 * s) * rot(90, 0, 0)
		elseif kind == "Terre" then
			RA, LA, RL, LL, T, H = { 30, 0, 50 }, { 20, 0, -65 }, { 12, 0, 12 }, { -8, 0, -10 }, { 0 }, { 0, 35 }
			where = where * CF(0, 0.55 * s, 2.4 * s) * rot(90, 0, 0)
		elseif kind == "Repos" then
			H = { 2 * math.sin(t * 0.9), 14 * math.sin(t * 0.37) }
		end
		if pose.Load then -- marcher chargé
			if pose.Load == "Seaux" then RA, LA = { 0, 0, 104 }, { 0, 0, -104 } else RA, LA = { 66, 0, -8 }, { 66, 0, 8 } end
		end
		if carry and not pose.Load and BUSY[kind] then
			if carry == "Berce" then RA, LA = { 62, 0, -14 }, { 62, 0, 14 } elseif carry == "Tient" then RA = { 58, 0, -4 } elseif carry == "Droit" then RA = { 0, 0, 2 } else RA = { 0, 0, 4 } end
		end
		local base = where * CF(0, -drop * s, 0)
		local torso = base * CF(0, 2 * sy, 0) * rot(T[1], T[2], T[3])
		local limbs = {
			T = torso, H = torso * CF(0, 2 * sy, 0) * rot(H[1], H[2], H[3]),
			RA = torso * CF(PIVOT.RA.X * sx, 1.75 * sy, 0) * rot(RA[1], RA[2], RA[3]), LA = torso * CF(PIVOT.LA.X * sx, 1.75 * sy, 0) * rot(LA[1], LA[2], LA[3]),
			RL = base * CF(0.5 * sx, 2 * sy, 0) * rot(RL[1], RL[2], RL[3]), LL = base * CF(-0.5 * sx, 2 * sy, 0) * rot(LL[1], LL[2], LL[3]),
		}
		limbs.B = where
		for _, p in ipairs(pieces) do
			if p.For and p.For ~= kind and p.For ~= pose.Load then
				-- Un accessoire rangé ne bouge plus : on ne l'envoie qu'une fois sous terre
				if not p.Away then
					p.Away = true
					table.insert(parts, p.Part)
					table.insert(frames, CF(where.X, -400, where.Z))
				end
			else
				p.Away = nil
				table.insert(parts, p.Part)
				table.insert(frames, limbs[p.Limb] * p.Offset)
			end
		end
	end
	return self
end

------------------------------------------------------------------
-- Habiller un combattant : le même corps que l'habitant, cousu sur un squelette R15 qui sait se battre.
-- Même graine et même métier = exactement la même personne : cheveux, visage, tenue et taille ne changent pas quand il se lève.
------------------------------------------------------------------
local BONES = { -- [membre] = { haut, bas, extrémité, attache du bas, attache de l'extrémité }
	RA = { "RightUpperArm", "RightLowerArm", "RightHand", "RightElbowRigAttachment", "RightWristRigAttachment" },
	LA = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "LeftElbowRigAttachment", "LeftWristRigAttachment" },
	RL = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "RightKneeRigAttachment", "RightAnkleRigAttachment" },
	LL = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftKneeRigAttachment", "LeftAnkleRigAttachment" },
}
local LINKS = {
	{ "HumanoidRootPart", "LowerTorso", "Root" }, { "LowerTorso", "UpperTorso", "Waist" }, { "UpperTorso", "Head", "Neck" },
	{ "UpperTorso", "RightUpperArm", "RightShoulder" }, { "RightUpperArm", "RightLowerArm", "RightElbow" }, { "RightLowerArm", "RightHand", "RightWrist" },
	{ "UpperTorso", "LeftUpperArm", "LeftShoulder" }, { "LeftUpperArm", "LeftLowerArm", "LeftElbow" }, { "LeftLowerArm", "LeftHand", "LeftWrist" },
	{ "LowerTorso", "RightUpperLeg", "RightHip" }, { "RightUpperLeg", "RightLowerLeg", "RightKnee" }, { "RightLowerLeg", "RightFoot", "RightAnkle" },
	{ "LowerTorso", "LeftUpperLeg", "LeftHip" }, { "LeftUpperLeg", "LeftLowerLeg", "LeftKnee" }, { "LeftLowerLeg", "LeftFoot", "LeftAnkle" },
}
function People.Wear(rig, look, scale, seed)
	local s = (scale or 1) * 1.06
	local sx, sy = s * look.Wide, s * look.Tall
	rig:ScaleTo(sy)
	-- Où est chaque membre quand le squelette se tient droit
	local rest, limbs = { HumanoidRootPart = CF() }, {}
	for _, l in ipairs(LINKS) do
		local a, b = rig:FindFirstChild(l[1]), rig:FindFirstChild(l[2])
		local from, to = a:FindFirstChild(l[3] .. "RigAttachment"), b:FindFirstChild(l[3] .. "RigAttachment")
		rest[l[2]] = rest[l[1]] * from.CFrame * to.CFrame:Inverse()
		limbs[l[2]] = b
	end
	local foot = limbs.RightFoot
	local floor = rest.RightFoot.Position.Y - foot.Size.Y / 2
	local hum = rig:FindFirstChildOfClass("Humanoid")
	if hum then hum.AutomaticScalingEnabled, hum.HipHeight = false, -floor - rig:FindFirstChild("HumanoidRootPart").Size.Y / 2 end -- les pieds au sol, quelle que soit la taille
	local stand = CF(0, floor, 0)
	local at = {
		T = CF(0, 2 * sy, 0), H = CF(0, 4 * sy, 0), B = CF(),
		RA = CF(PIVOT.RA.X * sx, 3.75 * sy, 0), LA = CF(PIVOT.LA.X * sx, 3.75 * sy, 0), RL = CF(0.5 * sx, 2 * sy, 0), LL = CF(-0.5 * sx, 2 * sy, 0),
	}
	local body = People.new(nil, look, scale, seed)
	local skin = Instance.new("Model")
	skin.Name = "Peau"
	local function sew(part, where, bone)
		part.Anchored, part.Massless, part.Parent = false, true, skin
		local offset = rest[bone]:Inverse() * where
		part.CFrame = limbs[bone].CFrame * offset
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0, weld.Parent = limbs[bone], part, offset, part
	end
	local waist = (rest.UpperTorso * limbs.UpperTorso:FindFirstChild("WaistRigAttachment").CFrame).Position.Y
	for _, p in ipairs(body.Pieces) do
		local where = stand * at[p.Limb] * p.Offset
		local y = where.Position.Y
		local b = BONES[p.Limb]
		if p.Limb == "H" then
			sew(p.Part, where, "Head")
		elseif not b then
			sew(p.Part, where, y < waist and "LowerTorso" or "UpperTorso")
		else
			local joint = (rest[b[1]] * limbs[b[1]]:FindFirstChild(b[4]).CFrame).Position.Y
			local wrist = (rest[b[2]] * limbs[b[2]]:FindFirstChild(b[5]).CFrame).Position.Y
			local half = p.Part.Size.Y / 2
			-- Une manche d'un seul tenant est coupée au coude, une jambe au genou
			if where.UpVector.Y > 0.999 and p.Part.Shape == Enum.PartType.Block and y + half > joint + 0.2 and y - half < joint - 0.2 then
				local low = p.Part:Clone()
				local up, down = y + half - joint, joint - y + half
				p.Part.Size, low.Size = V(p.Part.Size.X, up, p.Part.Size.Z), V(p.Part.Size.X * 0.99, down, p.Part.Size.Z * 0.99)
				sew(p.Part, where + V(0, joint + up / 2 - y, 0), b[1])
				sew(low, where + V(0, joint - down / 2 - y, 0), b[2])
			else
				sew(p.Part, where, y > joint and b[1] or y > wrist and b[2] or b[3])
			end
		end
	end
	for _, limb in pairs(limbs) do limb.Transparency = 1 end
	for _, d in ipairs(limbs.Head:GetChildren()) do if d:IsA("Decal") then d:Destroy() end end
	body.Model:Destroy()
	skin.Parent = rig
	return skin
end

-- Personnage des films : même interface que dans le reste du jeu
local count = 0
function People.Figure(parent, cf, look, scale)
	count += 1
	local body = People.new(parent, look, (scale or 1) * 1.05, count)
	local function set(where, lean)
		local parts, frames = {}, {}
		body.Frame(where, { Lean = lean, T = os.clock() }, parts, frames)
		for i, p in ipairs(parts) do p.CFrame = frames[i] end
	end
	set(cf, 0)
	return { Model = body.Model, Home = cf, Set = set }
end

return People
