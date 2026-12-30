--!nocheck
-- Rejoindre une faction, y monter, et les villages que chacun protège ou rançonne. Données partagées.
local Config = require(script.Parent:WaitForChild("Config"))
local F = {}

-- Rangs : mérite et royaume demandés. Le dernier se prend : il faut battre le chef.
F.Merit = { 0, 40, 120, 280, 500 }
F.Realm = { 1, 1, 2, 3, 3 }
F.Wage = { 10, 25, 50, 90, 160 } -- solde de chaque jour
local NAMES = {
	Culte = { "Fidèle", "Porteur de lame", "Garde écarlate", "Grand Ancien", "Maître du Culte" },
	Hao = { "Petite main", "Oreille", "Visage", "Grande oreille", "Maître des secrets" },
	ForetVerte = { "Guetteur", "Brigand", "Chef de bande", "Bras droit", "Chef de la Forêt Verte" },
	CoursDeau = { "Mousse", "Rameur", "Capitaine de jonque", "Second du fleuve", "Chef des pirates du Yangtsé" },
	HallMort = { "Ombre", "Lame grise", "Exécuteur", "Juge", "Maître du Hall" },
	Sang = { "Goutte", "Veine", "Main écarlate", "Ancien du Sang", "Maître de la Vallée" },
}
local COMMON = { Secte = { "Disciple externe", "Disciple interne", "Disciple d'élite", "Ancien", "Chef de secte" }, Clan = { "Hôte du clan", "Garde du clan", "Lame du clan", "Ancien", "Chef de clan" }, Lointain = { "Étranger", "Invité", "Garde du palais", "Ancien", "Maître du palais" } }
F.ById = {}
for _, d in ipairs(Config.Domains) do F.ById[d.Id] = d end
function F.RankName(id, rank) return (NAMES[id] or COMMON[F.ById[id].Kind] or COMMON.Secte)[rank] end
-- Les hors-la-loi vivent du tribut ; les autres protègent
F.Outlaw = { Culte = true, ForetVerte = true, CoursDeau = true, HallMort = true, Sang = true }
-- Portes : qui laisse entrer n'importe qui, réputation d'un laissez-passer gratuit, prix pour un inconnu, sceau de l'Alliance, rancune d'une intrusion
F.Open = { Mendiants = true }
F.PassFame, F.SealFame, F.Intrusion = 10, 50, 15
F.PassPrice = { Ecole = 15, Ombre = 30 }
F.Orthodox = { "Shaolin", "MontHua", "Wudang", "Kunlun", "Emei", "Kongtong", "Qingcheng", "Zhongnan", "Mendiants" }
F.CultGrudge = 12 -- les neuf sectes n'oublient jamais tout à fait un membre du Culte
F.JoinFame = 20 -- réputation demandée par les sectes qui protègent
F.LeavePrice = { Culte = 150, HallMort = 130, Sang = 130 }
F.Raise = { Raid = 15, Tribut = 20, Ennemi = 2, Maitre = 10 } -- mérite gagné
function F.MeritRank(merit, realm)
	local rank = 1
	for i = 2, 4 do if merit >= F.Merit[i] and realm >= F.Realm[i] then rank = i end end
	return rank
end

-- Les villages : qui les protège, qui les menace. X, Z : place de l'ancien et de son panneau, en coordonnées du monde
local P = Config.Plains
F.Fiefs = { { Id = "Saules", Name = "Village des Saules", X = 3440, Z = 330, R = 95, Guard = "Zhongnan", Threat = "ForetVerte", Board = { 0, -22 } } }
local MORE = {
	["Hameau des Potiers"] = { "Potiers", "Mendiants", "ForetVerte" }, ["Hameau de la Brume"] = { "Brume", "Wudang", "CoursDeau" },
	["Port de la Mer du Sud"] = { "Port", "Namgung", "CoursDeau" }, ["Oasis de Turfan"] = { "Turfan", "Kunlun", "Culte" },
}
for _, s in ipairs(Config.Spots) do
	local m = MORE[s.Name]
	if m then table.insert(F.Fiefs, { Id = m[1], Name = s.Name, X = P.X + s.X, Z = s.Z, Y = s.Y, R = s.R, Guard = m[2], Threat = m[3], Board = { 19, 8 } }) end
end
F.Fief = {}
for _, f in ipairs(F.Fiefs) do F.Fief[f.Id] = f end
F.RaidTime, F.RaidRest, F.RaidFirst = 90, { 240, 420 }, 40
F.RacketRest = 900 -- secondes avant de pouvoir revenir rançonner le même village
F.RacketGold = { 25, 35, 50, 70, 100 }
-- Tribut d'un village que ta propre secte protège : il monte avec le temps, même hors ligne
F.TributeMax, F.TributeEvery = 90, 600
function F.Tribute(since, t) return math.clamp(math.floor((t - since) / F.TributeEvery), 0, F.TributeMax) end

return F
