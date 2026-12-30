--!nocheck
-- Espionnage : réseaux, fausses plaques, missions, infiltrés. Données et calculs purs, partagés par le serveur et l'écran.
local Config, F = require(script.Parent:WaitForChild("Config")), require(script.Parent:WaitForChild("Factions"))
local S = {}

-- Respiration de la Tortue : Start pour l'entamer, Drain par seconde, un niveau toutes les Step secondes passées sous les yeux d'une secte
S.Breath = { Realm = 2, Start = 10, Drain = 3, Step = 60, Max = 10 }
function S.BreathDrain(level) return S.Breath.Drain * (1 - level * 0.06) end

-- Un costume et une plaque au nom d'un mort. Look : ce que laisse passer le regard d'un garde ; Trust : missions réussies avant d'y avoir droit
S.Plates = {
	{ Name = "grossière", Or = 40, Look = 0.5, Trust = 0, Text = "De loin, la nuit, ça passe." },
	{ Name = "soignée", Or = 110, Look = 0.32, Trust = 2, Text = "Un garde pressé n'y verra rien." },
	{ Name = "parfaite", Or = 240, Look = 0.18, Trust = 5, Text = "Même son propriétaire s'y tromperait. S'il vivait encore." },
}
S.PlateDays = 2
S.RoundsTime, S.Rounds = 1200, 0.6 -- connaître les rondes d'une maison : 20 minutes, un regard sur trois évité

-- Le soupçon, de 0 à 100
S.Doubt, S.Caught, S.Cool = 50, 100, 5
S.Sight = 34 -- montée par seconde sous un regard certain
function S.Rise(o) -- o : { Sight, Far, Plate, Breath, Rounds, Elder }
	local r = S.Sight * o.Sight * math.max(0, 1.2 - o.Far)
	if o.Plate then r *= S.Plates[o.Plate].Look * (o.Elder and 1.5 or 1) end
	if o.Breath then r *= 0.5 end
	if o.Rounds then r *= S.Rounds end
	return r
end

-- Les missions. Gold : or de base ; Need : secondes ; Near, Far : distances
S.JobOrder = { "Voler", "Ecouter", "Suivre" }
S.Jobs = {
	Voler = { Name = "Voler un document", Gold = 70, Text = "Fouille les papiers, sous la salle du maître, puis ressors." },
	Ecouter = { Name = "Écouter le maître", Gold = 55, Need = 20, Far = 34, High = 27, Text = "Reste caché près de sa salle. L'étage du dessous suffit." },
	Suivre = { Name = "Suivre un disciple", Gold = 40, Need = 40, Near = 9, Far = 48, Text = "Ni trop près, ni trop loin. Il finira par parler." },
}
S.Rest = 60 -- secondes entre deux missions
function S.Pay(kind, id) return math.floor(S.Jobs[kind].Gold * (0.8 + 0.4 * Config.Arts[id].Power) / 5 + 0.5) * 5 end

-- Qui emploie des espions
S.NetOrder = { "Hao", "Mendiants", "Alliance", "Culte" }
S.Nets = {
	Hao = { Name = "Secte Hao", Say = "« Filles d'auberge, joueurs, voleurs, porteurs d'eau : personne ne nous regarde. Que veux-tu savoir ? »", Plates = true, Rounds = 25, Jobs = { "Voler", "Ecouter", "Suivre" }, Color = Color3.fromRGB(150, 60, 110) },
	Mendiants = { Name = "Réseau des Mendiants", Say = "« Pose une pièce dans mon bol, et parle bas. »", Rounds = 15, Jobs = { "Suivre", "Ecouter" }, Color = Color3.fromRGB(120, 96, 60) },
	Alliance = { Name = "Yeux de l'Alliance", Say = "« Officiellement, cette conversation n'a pas lieu. »", Jobs = { "Voler", "Ecouter" }, Color = Color3.fromRGB(46, 58, 110) },
	Culte = { Name = "Ombres du Culte", Say = "« Leurs temples ont des portes. Leurs disciples ont des dettes. »", Jobs = { "Voler", "Ecouter" }, Color = Color3.fromRGB(140, 26, 34) },
}
local orthodox = {}
for _, id in ipairs(F.Orthodox) do orthodox[id] = not F.Open[id] end
-- Une maison sans porte n'a pas de secret ; le Palais du Soleil reçoit en plein air : rien à écouter à travers un plancher
S.OpenAir = { Soleil = true }
function S.Target(net, kind, id)
	if not F.ById[id] or F.Open[id] or id == net or kind == "Ecouter" and S.OpenAir[id] then return false end
	if net == "Alliance" then return F.Outlaw[id] == true end
	if net == "Culte" then return orthodox[id] == true end
	return true
end

-- Agents doubles : on entre chez l'ennemi sous un faux nom, et on rapporte
S.Mole = { Fame = 30, Rank = 2, Heat = 18, Fade = 1 / 240, Bonus = 1.5, Prize = 40 }
S.MoleIn = { Alliance = { "Culte" }, Culte = {} }
for _, id in ipairs(F.Orthodox) do if orthodox[id] then table.insert(S.MoleIn.Culte, id) end end

function S.Fresh() return { Plate = nil, Trust = 0, Breath = 0, Job = nil, Mole = nil } end
local function int(v, lo, hi) return type(v) == "number" and v == v and math.clamp(math.floor(v), lo, hi) or nil end
local function house(id) return type(id) == "string" and F.ById[id] ~= nil end
local function served(f) -- une appartenance relue sans confiance
	if type(f) ~= "table" or not house(f.Id) then return nil end
	return { Id = f.Id, Merit = int(f.Merit, 0, 100000) or 0, Rank = int(f.Rank, 1, 5) or 1, Day = int(f.Day, 0, 1000000) or 0 }
end
function S.Unpack(data, faction, t)
	local q = S.Fresh()
	if type(data) ~= "table" then return q end
	q.Trust, q.Breath = int(data.Trust, 0, 9999) or 0, int(data.Breath, 0, S.Breath.Step * S.Breath.Max) or 0
	local a = data.Plate
	if type(a) == "table" and house(a.Id) and S.Plates[a.Grade] and (int(a.Until, 0, t + S.PlateDays * 86400) or 0) > t then
		q.Plate = { Id = a.Id, Grade = a.Grade, Until = int(a.Until, 0, t + S.PlateDays * 86400), On = a.On == true }
	end
	local j = data.Job
	if type(j) == "table" and S.Nets[j.Net] and S.Jobs[j.Kind] and house(j.Id) and S.Target(j.Net, j.Kind, j.Id) then
		q.Job = { Net = j.Net, Kind = j.Kind, Id = j.Id, Done = j.Done == true, N = 0 }
	end
	local m = data.Mole
	if type(m) == "table" and S.MoleIn[m.For] and table.find(S.MoleIn[m.For], m.In) and faction and faction.Id == m.In then
		q.Mole = { For = m.For, In = m.In, Heat = int(m.Heat, 0, 99) or 0, N = int(m.N, 0, 9999) or 0, Keep = served(m.Keep) }
	end
	return q
end
return S
