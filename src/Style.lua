-- Fabrique l'animation d'une technique à partir de son numéro de style.
-- Même numéro = même animation, sur tous les écrans.
local Style = {}

Style.Shapes = { "Croissants", "Pétales", "Lances", "Spirale", "Lotus", "Griffes", "Foudre", "Anneaux" }

function Style.Seed(style, userId)
	return (style * 7919 + (userId or 0) % 1000003 * 31) % 2147483647
end

-- Angles en degrés. RS/LS épaules, RE/LE coudes, W buste, N tête, RH/LH hanches, RK/LK genoux,
-- R = rotation puis déplacement du corps entier.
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
local JOINTS = { "RS", "RE", "LS", "LE", "W", "N", "RH", "RK", "LH", "LK", "R" }

Style.Meditation = {
	RS = { 38, 0, -8 }, RE = { 45 }, LS = { 38, 0, 8 }, LE = { 45 }, N = { 8 }, W = { 0 },
	RH = { 156, -48, 78 }, RK = { -138 }, LH = { 156, 48, -78 }, LK = { -138 }, R = { 0, 0, 0, 0, -1.4, 0 },
}

-- Vaincu : un genou à terre, une main au sol
Style.Kneel = {
	RS = { 40, 0, 6 }, RE = { 12 }, LS = { 50, 0, -10 }, LE = { 70 }, N = { -22 }, W = { -24 },
	RH = { 4, 0, 4 }, RK = { -92 }, LH = { 88, 0, -6 }, LK = { -88 }, R = { 0, 0, 0, 0, -1.25, 0 },
}
-- Garde : bras croisés devant soi. Les jambes restent libres pour marcher.
Style.Guard = {
	RS = { 88, 0, -38 }, RE = { 62 }, LS = { 78, 0, 38 }, LE = { 70 }, W = { 8, 12 }, N = { 4, -10 },
}
-- Escalade : une main après l'autre. k va de -1 à 1.
function Style.Climb(k)
	return {
		RS = { 150 + 25 * k, 0, 10 }, RE = { 35 - 25 * k }, LS = { 150 - 25 * k, 0, -10 }, LE = { 35 + 25 * k }, N = { 18 }, W = { 0, 6 * k },
		RH = { 55 - 35 * k, 0, 18 }, RK = { -75 + 35 * k }, LH = { 55 + 35 * k, 0, -18 }, LK = { -75 - 35 * k },
	}
end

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
				if j ~= "RE" and j ~= "LE" and j ~= "RK" and j ~= "LK" then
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
Style.Neutral = vary({}, Random.new(1), 0, 0)

-- Liste d'images clés : { t = instant, Pose = angles }
function Style.Build(seed, windup, hits)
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
		if id == last then id = id % #STRIKE + 1 end
		last = id
		moves[i] = id
		local pose = STRIKE[id]
		if pose.Spin then spin += pose.Spin * (rng:NextInteger(0, 1) * 2 - 1) end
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
	local weight = math.clamp(math.min(t / 0.09, (built.Length - t) / 0.22), 0, 1)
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
