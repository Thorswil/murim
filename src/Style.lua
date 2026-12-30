-- Fabrique l'animation d'une technique à partir de son numéro de style.
-- Même numéro = même animation, sur tous les écrans.
local Style = {}

Style.Shapes = { "Croissants", "Pétales", "Lances", "Spirale", "Lotus", "Griffes", "Foudre", "Anneaux" }

function Style.Seed(style, userId)
	return (style * 7919 + (userId or 0) % 1000003 * 31) % 2147483647
end

-- Angles en degrés. RS/LS épaules, RE/LE coudes, W buste, N tête, RH/LH hanches, RK/LK genoux,
-- RW = poignet qui tient l'arme (négatif : la pointe part en avant), R = rotation puis déplacement du corps entier.
local PREP = {
	{ RS = { 170, 0, 12 }, RE = { 30 }, LS = { 60, 0, -20 }, W = { -12 } }, -- arme au-dessus de la tête
	{ RS = { 25, 0, -40 }, RE = { 75 }, LS = { 15, 0, -10 }, W = { 8, 50 }, RH = { 35 }, RK = { -50 }, LH = { 35 }, LK = { -50 }, R = { 0, 0, 0, 0, -0.5, 0 } }, -- dégaine
	{ RS = { -50, 0, 30 }, W = { 15, -50 }, LS = { 70, 0, 20 }, LH = { 30 }, LK = { -35 } }, -- arme basse derrière
	{ RS = { 80, 0, -30 }, RE = { 70 }, LS = { 80, 0, 30 }, LE = { 70 }, N = { 15 } }, -- mains jointes
	{ RS = { 100, 0, 85 }, LS = { 100, 0, -85 }, LH = { 90 }, LK = { -95 } }, -- grue
	{ RS = { 20, 0, 85 }, LS = { 20, 0, -85 }, W = { -18 }, N = { -15 } }, -- bras ouverts
	{ RS = { 40, 0, -60 }, RE = { 40 }, W = { 25, 30 }, RH = { 80 }, RK = { -110 }, LH = { 60 }, LK = { -90 }, R = { 0, 0, 0, 0, -1.1, 0 } }, -- ramassé
	{ LS = { 92 }, RS = { 90, 0, 60 }, RE = { 110 }, W = { 0, -35 }, RH = { -20 }, LH = { 25 }, LK = { -25 } }, -- arc tendu
}
local STRIKE = {
	{ RS = { 35 }, LS = { -30, 0, -20 }, W = { 30 }, LH = { 45 }, LK = { -45 }, RH = { -20 } }, -- haut vers bas
	{ RS = { 90, 0, -55 }, W = { 5, 60 }, LS = { -20, 0, -40 }, LH = { 25 }, LK = { -25 } }, -- balayage à gauche
	{ RS = { 90, 0, 80 }, W = { 0, -55 }, LS = { 30, 0, -60 }, RH = { 25 }, RK = { -25 } }, -- revers
	{ RS = { 95 }, W = { 6, 38 }, LS = { -40, 0, -30 }, LH = { 65 }, LK = { -55 }, RH = { -35 }, R = { 0, 0, 0, 0, -0.5, -0.8 } }, -- estoc
	{ RS = { 165 }, W = { -18, 25 }, LS = { -30, 0, -30 }, R = { 0, 0, 0, 0, 0.6, 0 } }, -- montant
	{ RS = { 90, 0, 88 }, LS = { 90, 0, -88 }, Spin = 360 }, -- toupie
	{ RS = { 60 }, W = { 25 }, RH = { 50 }, RK = { -80 }, LH = { -10 }, LK = { -60 }, R = { 0, 0, 0, 0, 2.4, 0 } }, -- saut
	{ RS = { 92, 0, -8 }, LS = { 92, 0, 8 }, W = { 12 }, LH = { 50 }, LK = { -50 }, RH = { -20 } }, -- double paume
	{ RS = { -20, 0, 40 }, LS = { 40, 0, -40 }, W = { -20 }, RH = { 100 }, Spin = 360 }, -- pied retourné
}
local FINISH = {
	{ RS = { 25, 0, -40 }, RE = { 60 }, W = { 5, 25 } }, -- rengaine
	{ RS = { 80, 0, -30 }, RE = { 75 }, LS = { 80, 0, 30 }, LE = { 75 }, W = { 22 }, N = { 12 } }, -- salut
	{ RS = { -30, 0, 45 }, LS = { 50, 0, -20 }, RH = { 50 }, RK = { -70 }, LH = { 50 }, LK = { -70 }, R = { 0, 0, 0, 0, -0.8, 0 } }, -- garde basse
	{ RS = { 90, 0, 75 }, N = { 0, -40 }, W = { 0, -15 } }, -- bras tendu
	{ RS = { 45, 0, -45 }, RE = { 85 }, LS = { 45, 0, 45 }, LE = { 85 }, N = { -8 } }, -- bras croisés
	{ RS = { 170 }, LS = { -20, 0, -25 }, N = { -20 } }, -- arme au ciel
}
local JOINTS = { "RS", "RE", "RW", "LS", "LE", "W", "N", "RH", "RK", "LH", "LK", "R" }

Style.Meditation = {
	RS = { 38, 0, -8 }, RE = { 45 }, LS = { 38, 0, 8 }, LE = { 45 }, N = { 8 }, W = { 0 },
	RH = { 156, -48, 78 }, RK = { -138 }, LH = { 156, 48, -78 }, LK = { -138 }, R = { 0, 0, 0, 0, -1.4, 0 },
}

-- Vaincu : un genou à terre, une main au sol
Style.Kneel = {
	RS = { 40, 0, 6 }, RE = { 12 }, LS = { 50, 0, -10 }, LE = { 70 }, N = { -22 }, W = { -24 },
	RH = { 4, 0, 4 }, RK = { -92 }, LH = { 88, 0, -6 }, LK = { -88 }, R = { 0, 0, 0, 0, -1.25, 0 },
}
-- Copie une pose en ajoutant une petite variation personnelle
local function vary(pose, rng, amount, spin)
	local out = {}
	for _, j in ipairs(JOINTS) do
		local p = pose[j] or {}
		local v = {}
		for i = 1, j == "R" and 6 or 3 do v[i] = p[i] or 0 end
		if j ~= "R" then
			local k = (j == "RS" or j == "LS") and amount or amount * 0.5
			if pose[j] then
				v[1] += rng:NextNumber(-k, k)
				if j ~= "RE" and j ~= "LE" and j ~= "RK" and j ~= "LK" and j ~= "RW" then
					v[2] += rng:NextNumber(-k, k) * 0.6
					v[3] += rng:NextNumber(-k, k) * 0.6
				end
			end
		else
			v[2] += spin
		end
		out[j] = v
	end
	return out
end
-- Chaque arme a son attitude au repos, sa garde et ses coups. Les jambes des attitudes et des gardes restent libres pour marcher.
Style.Stances = {
	Epee = { RS = { 28, 0, 14 }, RE = { 48 }, RW = { -34 }, LS = { -8, 0, -16 }, LE = { 62 }, W = { 0, -18 }, N = { 0, 14 } },
	Sabre = { RS = { 18, 0, 26 }, RE = { 22 }, RW = { -8 }, LS = { 34, 0, 18 }, LE = { 58 }, W = { 6, -24 }, N = { -2, 20 } },
	Lance = { RS = { 6, 0, 16 }, RE = { 62 }, RW = { -52 }, LS = { 48, 0, 18 }, LE = { 40 }, W = { 0, -34 }, N = { 0, 30 } },
	Poing = { RS = { 48, 0, -10 }, RE = { 82 }, LS = { 62, 0, 8 }, LE = { 66 }, W = { 8, -20 }, N = { 0, 16 } },
}
-- On pare avec ce qu'on tient : lame en travers, sabre appuyé de la paume, hampe à deux mains ; à mains nues, avec les avant-bras
Style.Guards = {
	Epee = { RS = { 72, 0, -24 }, RE = { 44 }, RW = { -14, 50 }, LS = { 34, 0, 14 }, LE = { 84 }, W = { 4, 10 }, N = { 4, -8 } },
	Sabre = { RS = { 92, 0, 10 }, RE = { 34 }, RW = { 20, 78 }, LS = { 92, 0, 12 }, LE = { 48 }, W = { 8, 0 }, N = { 8, 0 } },
	Lance = { RS = { 66, 0, 18 }, RE = { 44 }, RW = { -4, 58 }, LS = { 82, 0, -6 }, LE = { 26 }, W = { 6, 0 }, N = { 6, 0 } },
	Poing = { RS = { 88, 0, -38 }, RE = { 62 }, LS = { 78, 0, 38 }, LE = { 70 }, W = { 8, 12 }, N = { 4, -10 } },
}
-- Coups simples : { élan, frappe }. Les légers s'enchaînent dans l'ordre, les lourds aussi.
local SWINGS = {
	Epee = {
		L = {
			{ { RS = { 128, 0, 34 }, RE = { 58 }, RW = { 10 }, LS = { 30, 0, -14 }, LE = { 50 }, W = { -4, -42 }, N = { 0, 34 } }, { RS = { 66, 0, -40 }, RE = { 8 }, RW = { -58 }, LS = { -28, 0, -30 }, W = { 8, 46 }, N = { 0, -34 }, LH = { 34 }, LK = { -34 }, RH = { -16 } } },
			{ { RS = { 84, 0, -66 }, RE = { 76 }, RW = { -30 }, LS = { 20, 0, -10 }, LE = { 40 }, W = { 0, 46 }, N = { 0, -36 } }, { RS = { 88, 0, 58 }, RE = { 6 }, RW = { -66 }, LS = { 26, 0, -48 }, W = { 0, -42 }, N = { 0, 34 }, RH = { 24 }, RK = { -24 } } },
			{ { RS = { 12, 0, 12 }, RE = { 104 }, RW = { -74 }, LS = { 74, 0, 6 }, LE = { 12 }, W = { 0, -40 }, N = { 0, 36 } }, { RS = { 90 }, RE = { 0 }, RW = { -86 }, LS = { -44, 0, -26 }, W = { 6, 38 }, N = { 0, -32 }, LH = { 58 }, LK = { -52 }, RH = { -32 }, R = { 0, 0, 0, 0, -0.42, -0.5 } } },
		},
		H = {
			{ { RS = { 172, 0, 8 }, RE = { 58 }, RW = { 16 }, LS = { 120, 0, -30 }, LE = { 30 }, W = { -14, -20 }, N = { 8, 16 } }, { RS = { 42, 0, -14 }, RE = { 4 }, RW = { -44 }, LS = { -36, 0, -36 }, W = { 30, 22 }, N = { -14, -10 }, LH = { 50 }, LK = { -50 }, RH = { -24 }, R = { 0, 0, 0, 0, -0.45, -0.3 } } },
			{ { RS = { -34, 0, 26 }, RE = { 14 }, RW = { -20 }, LS = { 66, 0, 20 }, W = { 16, -56 }, N = { 0, 44 }, RH = { 26 }, RK = { -42 }, LH = { 34 }, LK = { -46 }, R = { 0, 0, 0, 0, -0.5, 0 } }, { RS = { 164, 0, -10 }, RE = { 0 }, RW = { -26 }, LS = { -30, 0, -34 }, W = { -16, 40 }, N = { 8, -26 }, RH = { -14 }, R = { 0, 0, 0, 0, 0.35, 0 } } },
		},
	},
	Sabre = { -- plus ample, tout le corps derrière la lame
		L = {
			{ { RS = { 150, 0, 48 }, RE = { 82 }, RW = { 24 }, LS = { 60, 0, 24 }, LE = { 50 }, W = { -8, -58 }, N = { 0, 46 } }, { RS = { 48, 0, -52 }, RE = { 10 }, RW = { -40 }, LS = { -20, 0, -40 }, W = { 22, 60 }, N = { -8, -44 }, LH = { 44 }, LK = { -44 }, RH = { -20 } } },
			{ { RS = { 38, 0, -72 }, RE = { 60 }, RW = { 0 }, LS = { 30, 0, 20 }, LE = { 60 }, W = { 14, 58 }, N = { 0, -44 } }, { RS = { 118, 0, 72 }, RE = { 8 }, RW = { -36 }, LS = { 40, 0, -66 }, W = { -8, -56 }, N = { 0, 44 }, RH = { 34 }, RK = { -34 } } },
		},
		H = {
			{ { RS = { 176, 0, -6 }, RE = { 92 }, RW = { 34 }, LS = { 168, 0, 6 }, LE = { 80 }, W = { -24 }, N = { 14 } }, { RS = { 34, 0, -20 }, RE = { 6 }, RW = { -30 }, LS = { 38, 0, 26 }, LE = { 12 }, W = { 42 }, N = { -24 }, LH = { 62 }, LK = { -66 }, RH = { -26 }, R = { 0, 0, 0, 0, -0.7, -0.35 } } },
			{ { RS = { 88, 0, 78 }, RE = { 30 }, RW = { -20 }, LS = { 70, 0, 30 }, LE = { 60 }, W = { 4, -66 }, N = { 0, 52 } }, { RS = { 88, 0, -46 }, RE = { 4 }, RW = { -70 }, LS = { 40, 0, -80 }, W = { 8, 60 }, N = { 0, -20 }, LH = { 30 }, LK = { -34 }, RH = { 14 }, RK = { -20 }, R = { 0, 0, 0, 0, -0.3, 0 } } },
		},
	},
	Lance = { -- la hampe à deux mains : estocs longs, puis balayage
		L = {
			{ { RS = { -26, 0, 14 }, RE = { 92 }, RW = { -66 }, LS = { 62, 0, 22 }, LE = { 24 }, W = { 0, -54 }, N = { 0, 48 } }, { RS = { 74, 0, -8 }, RE = { 8 }, RW = { -82 }, LS = { 78, 0, 30 }, LE = { 56 }, W = { 4, 16 }, N = { 0, -12 }, LH = { 48 }, LK = { -44 }, RH = { -28 }, R = { 0, 0, 0, 0, -0.35, -0.45 } } },
			{ { RS = { 96, 0, 26 }, RE = { 86 }, RW = { -92 }, LS = { 104, 0, 22 }, LE = { 30 }, W = { -4, -46 }, N = { 0, 40 } }, { RS = { 104, 0, -10 }, RE = { 2 }, RW = { -108 }, LS = { 92, 0, 34 }, LE = { 60 }, W = { 14, 18 }, N = { -4, -12 }, LH = { 40 }, LK = { -40 }, RH = { -22 }, R = { 0, 0, 0, 0, -0.25, -0.3 } } },
			{ { RS = { 40, 0, 70 }, RE = { 20 }, RW = { -50 }, LS = { 80, 0, 60 }, LE = { 40 }, W = { 6, -60 }, N = { 0, 48 } }, { RS = { 62, 0, -46 }, RE = { 14 }, RW = { -62 }, LS = { 34, 0, -20 }, LE = { 50 }, W = { 10, 56 }, N = { 0, -40 }, RH = { 26 }, RK = { -28 } } },
		},
		H = {
			{ { RS = { 164, 0, 6 }, RE = { 46 }, RW = { -10 }, LS = { 158, 0, 24 }, LE = { 50 }, W = { -18, -14 }, N = { 10 } }, { RS = { 44, 0, -8 }, RE = { 6 }, RW = { -52 }, LS = { 58, 0, 34 }, LE = { 40 }, W = { 34, 6 }, N = { -18 }, LH = { 58 }, LK = { -62 }, RH = { -26 }, R = { 0, 0, 0, 0, -0.65, -0.3 } } },
			{ { RS = { 70, 0, 74 }, RE = { 10 }, RW = { -70 }, LS = { 70, 0, 50 }, LE = { 60 }, W = { 0, -50 }, N = { 0, 40 } }, { RS = { 80, 0, 20 }, RE = { 4 }, RW = { -78 }, LS = { 50, 0, -30 }, LE = { 40 }, W = { 8, 30 }, RH = { 20 }, RK = { -30 }, LH = { 20 }, LK = { -30 }, R = { 0, 0, 0, 0, -0.3, 0 }, Spin = 360 } },
		},
	},
	Poing = { -- direct, direct de l'autre main, coude ; puis double paume et coup de pied retourné
		L = {
			{ { RS = { 24, 0, 8 }, RE = { 112 }, LS = { 66, 0, 10 }, LE = { 58 }, W = { 2, -34 }, N = { 0, 28 } }, { RS = { 92, 0, -6 }, RE = { 0 }, LS = { 14, 0, -4 }, LE = { 112 }, W = { 6, 36 }, N = { 0, -30 }, LH = { 32 }, LK = { -30 }, RH = { -14 } } },
			{ { LS = { 22, 0, -8 }, LE = { 112 }, RS = { 66, 0, -10 }, RE = { 60 }, W = { 2, 34 }, N = { 0, -28 } }, { LS = { 92, 0, 6 }, LE = { 0 }, RS = { 14, 0, 4 }, RE = { 112 }, W = { 6, -36 }, N = { 0, 30 }, RH = { 32 }, RK = { -30 }, LH = { -14 } } },
			{ { RS = { 70, 0, 60 }, RE = { 128 }, LS = { 50, 0, 14 }, LE = { 70 }, W = { 0, -46 }, N = { 0, 38 } }, { RS = { 96, 0, -50 }, RE = { 130 }, LS = { 10, 0, -20 }, LE = { 80 }, W = { 6, 52 }, N = { 0, -40 }, LH = { 36 }, LK = { -34 }, RH = { -18 } } },
		},
		H = {
			{ { RS = { 14, 0, -6 }, RE = { 122 }, LS = { 14, 0, 6 }, LE = { 122 }, W = { -10 }, RH = { 30 }, RK = { -46 }, LH = { 30 }, LK = { -46 }, R = { 0, 0, 0, 0, -0.45, 0.2 } }, { RS = { 92, 0, -10 }, RE = { 4 }, LS = { 92, 0, 10 }, LE = { 4 }, W = { 14 }, N = { -6 }, LH = { 56 }, LK = { -52 }, RH = { -30 }, R = { 0, 0, 0, 0, -0.4, -0.6 } } },
			{ { RS = { 50, 0, -20 }, RE = { 80 }, LS = { 50, 0, 20 }, LE = { 80 }, W = { 6, 50 }, RH = { 20 }, RK = { -60 } }, { RS = { 20, 0, 60 }, RE = { 30 }, LS = { 40, 0, -50 }, LE = { 30 }, W = { -26, -20 }, N = { 14 }, RH = { 106 }, RK = { -4 }, Spin = 360 } },
		},
	},
}
-- Un coup simple. wind : temps avant l'impact ; rest : retour ; from : pose en cours, pour enchaîner sans à-coup
function Style.Full(pose) return vary(pose, Random.new(1), 0, 0) end
function Style.Swing(weapon, heavy, n, wind, rest, from, to)
	local list = (SWINGS[weapon] or SWINGS.Poing)[heavy and "H" or "L"]
	local move = list[((n or 1) - 1) % #list + 1]
	local still = Random.new(1)
	local spin = move[2].Spin or 0
	local frames = {}
	if from then table.insert(frames, { t = 0, Pose = from }) end
	table.insert(frames, { t = wind * 0.55, Pose = vary(move[1], still, 0, 0) })
	table.insert(frames, { t = wind * 0.82, Pose = vary(move[1], still, 0, 0) })
	table.insert(frames, { t = wind + 0.02, Pose = vary(move[2], still, 0, spin) })
	table.insert(frames, { t = wind + 0.02 + rest * 0.45, Pose = vary(move[2], still, 0, spin) })
	if to then table.insert(frames, { t = wind + rest + 0.18, Pose = vary(to, still, 0, spin) }) end -- retour droit à l'attitude de l'arme
	return { Frames = frames, Length = wind + rest + 0.2, Swing = true, Chained = from ~= nil, Stay = to ~= nil }
end

-- Escalade : une main après l'autre. k va de -1 à 1.
function Style.Climb(k)
	return {
		RS = { 150 + 25 * k, 0, 10 }, RE = { 35 - 25 * k }, LS = { 150 - 25 * k, 0, -10 }, LE = { 35 + 25 * k }, N = { 18 }, W = { 0, 6 * k },
		RH = { 55 - 35 * k, 0, 18 }, RK = { -75 + 35 * k }, LH = { 55 + 35 * k, 0, -18 }, LK = { -75 - 35 * k },
	}
end

Style.Neutral = vary({}, Random.new(1), 0, 0)

-- Liste d'images clés : { t = instant, Pose = angles }
-- Frappes de base propres à l'arme : estocs à la lance, arcs au sabre, paumes et pieds à mains nues
local SUITED = { Epee = { 1, 2, 3, 4, 5, 6 }, Sabre = { 1, 2, 3, 5, 6, 7 }, Lance = { 4, 4, 1, 2, 6, 7 }, Poing = { 8, 9, 5, 7, 8 } }
function Style.Build(seed, windup, hits, weapon)
	local rng = Random.new(seed)
	local frames = {}
	local prep = rng:NextInteger(1, #PREP)
	local spin = 0
	local function add(t, pose, amount) table.insert(frames, { t = t, Pose = vary(pose, rng, amount, spin) }) end
	add(windup * rng:NextNumber(0.55, 0.8), PREP[prep], 14)
	add(windup, PREP[prep], 18)
	local moves = {}
	local last = 0
	for i = 1, math.max(hits, rng:NextInteger(1, 2)) do
		local id = rng:NextInteger(1, #STRIKE)
		local suited = SUITED[weapon]
		if suited then id = suited[(id - 1) % #suited + 1] end
		if id == last then id = suited and suited[(table.find(suited, id) :: number) % #suited + 1] or id % #STRIKE + 1 end
		last = id
		moves[i] = id
		local pose = STRIKE[id]
		if pose.Spin then spin += pose.Spin * (rng:NextInteger(0, 1) * 2 - 1) end
		if weapon and weapon ~= "Poing" then -- la pointe suit le bras tendu
			pose = table.clone(pose)
			pose.RW = { id == 4 and -86 or id == 5 and -20 or -56 }
		end
		add(windup + 0.09 + (i - 1) * 0.14, pose, 14)
	end
	local finish = rng:NextInteger(1, #FINISH)
	local t = frames[#frames].t
	add(t + rng:NextNumber(0.16, 0.24), FINISH[finish], 12)
	add(t + rng:NextNumber(0.34, 0.5), FINISH[finish], 4)
	return {
		Frames = frames,
		Length = frames[#frames].t + 0.22, -- retour à la pose normale
		Fx = {
			Hue = rng:NextNumber(-0.09, 0.09), -- seconde couleur, proche de celle de la secte
			Tilt = rng:NextNumber(-0.9, 0.9),
			Count = rng:NextInteger(5, 11),
			Twist = rng:NextNumber(-1, 1),
			Size = rng:NextNumber(0.75, 1.3),
			Lift = rng:NextNumber(0, 2.2),
		},
		Moves = moves, Prep = prep, Finish = finish,
	}
end

-- Pose à l'instant t, et poids de l'animation (0 = pose normale)
function Style.Sample(built, t)
	local frames = built.Frames
	local a, b = nil, frames[1]
	for i = 1, #frames do
		if t >= frames[i].t then a, b = frames[i], frames[i + 1] end
	end
	local weight = math.clamp(math.min(built.Chained and 1 or t / 0.09, built.Stay and 1 or (built.Length - t) / 0.22), 0, 1)
	if not b then return (a :: any).Pose, weight end
	if not a then return b.Pose, weight end
	local f = math.clamp((t - a.t) / math.max(0.01, b.t - a.t), 0, 1)
	f = 1 - (1 - f) ^ 3 -- départ sec, arrivée douce
	local out = {}
	for _, j in ipairs(JOINTS) do
		local v = {}
		for i, x in ipairs(a.Pose[j]) do v[i] = x + (b.Pose[j][i] - x) * f end
		out[j] = v
	end
	return out, weight
end

return Style
