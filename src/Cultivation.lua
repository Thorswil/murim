--!nocheck
-- La voie martiale : royaumes, stades, méridiens, neigong, percées, détection.
-- Module pur, partagé par le serveur et l'écran du joueur : il calcule, il ne décide de rien.
-- Les valeurs d'un joueur vivent dans p.cultivation, côté serveur seulement.
local Config = require(script.Parent:WaitForChild("Config"))
local C = {}

------------------------------------------------------------------
-- Les sept royaumes. Xp : seuil de chacun des trois stades (1 XP = 1 seconde de méditation, sans bonus)
-- Hp, Qi : bonus à l'entrée du royaume ; Regen : souffle rendu ; Force : dégâts donnés
-- Gifts : { nom, true si la capacité existe déjà dans le jeu }
------------------------------------------------------------------
C.Stages = { "Débutant", "Intermédiaire", "Pic" }
C.Realms = {
	{ Name = "Mortel", Sub = "Non-initié", Xp = { 60, 90, 120 }, Hp = 0, Qi = 0, Regen = 1, Force = 1, Color = Color3.fromRGB(190, 184, 176),
		Text = "Un corps, du courage, et rien d'autre. Le Qi passe sans que tu le sentes.", Gifts = { { "Arts externes : grimper, encaisser, frapper", true } } },
	{ Name = "Troisième Classe", Sub = "Éveil du dantian", Xp = { 180, 260, 360 }, Hp = 15, Qi = 20, Regen = 1.15, Force = 1, Color = Color3.fromRGB(150, 200, 170),
		Text = "Une braise s'allume sous le nombril. Elle ne s'éteindra plus.", Gifts = { { "Neigong : un art du souffle à faire circuler", true }, { "Jauger la force d'un autre", true }, { "Respiration de la Tortue : ni aura, ni nom, ni bruit de pas", true } } },
	{ Name = "Deuxième Classe", Sub = "Douze méridiens principaux", Xp = { 500, 700, 950 }, Hp = 35, Qi = 45, Regen = 1.3, Force = 1.05, Color = Color3.fromRGB(110, 180, 230),
		Text = "Le Qi quitte le ventre et court dans tes membres.", Gifts = { { "Les douze méridiens principaux à ouvrir : +2 Qi chacun", true }, { "Pas léger plus rapide", true }, { "Coups chargés de Qi : +5 % de dégâts", true } } },
	{ Name = "Première Classe", Sub = "Huit méridiens extraordinaires", Xp = { 1300, 1800, 2400 }, Hp = 60, Qi = 80, Regen = 1.5, Force = 1.1, Color = Color3.fromRGB(90, 130, 240),
		Text = "La moelle est lavée. Ce qui sort de toi est noir, ce qui reste est neuf.", Gifts = { { "Purification de la Moelle : les impuretés sortent, +5 % de vitesse", true }, { "Les huit méridiens extraordinaires à ouvrir : +5 Qi et +3 vie chacun", true }, { "Coups chargés de Qi : +10 % de dégâts", true }, { "Aura de surface sur la lame, au combat", true } } },
	{ Name = "Pic", Sub = "Maître", Xp = { 3200, 4300, 5600 }, Hp = 95, Qi = 130, Regen = 1.75, Force = 1.15, Color = Color3.fromRGB(170, 110, 240),
		Text = "On se tait quand tu entres.", Gifts = { { "Coups chargés de Qi : +15 % de dégâts", true }, { "Épée de Qi (Ganggi), au combat", true }, { "Marcher sur l'eau, au pas léger", true }, { "Marcher sur les murs", false }, { "Sens du Qi étendu", false } } },
	{ Name = "Transcendant", Sub = "Porte des Trois Fleurs", Xp = { 7500, 9500, 12000 }, Hp = 140, Qi = 200, Regen = 2.1, Force = 1.2, Color = Color3.fromRGB(240, 150, 200),
		Text = "Trois fleurs s'ouvrent au-dessus de ta tête. Le ciel et toi respirez ensemble.", Gifts = { { "Force de la Nature : le souffle revient deux fois plus vite dehors", true }, { "Lames de Qi projetées", false }, { "Vol sur l'épée : le contrôle de l'épée te porte", true }, { "Pas du vide : marcher dans l'air", true } } },
	{ Name = "Vie et Mort", Sub = "Divin", Xp = { 15000, 20000, 26000 }, Hp = 200, Qi = 300, Regen = 2.5, Force = 1.25, Color = Color3.fromRGB(255, 214, 110),
		Text = "Il n'y a plus d'épée. Il n'y a plus de main. Il y a l'intention.", Gifts = { { "Coups chargés de Qi : +25 % de dégâts", true }, { "Domaine de l'épée", false }, { "Corps de Diamant", false }, { "Lame Sans Forme", false } } },
}
C.MaxRealm = #C.Realms
C.SwordNames = { "Physique", "Aura", "Ganggi", "Contrôle", "Sans forme" }

------------------------------------------------------------------
-- Méridiens : les royaumes 3 et 4 les mettent à portée, un à un ; c'est au joueur de les ouvrir
------------------------------------------------------------------
C.Main = { "Poumon", "Gros intestin", "Estomac", "Rate", "Cœur", "Intestin grêle", "Vessie", "Rein", "Maître du cœur", "Triple réchauffeur", "Vésicule", "Foie" }
C.Extra = { "Du Mai", "Ren Mai", "Chong Mai", "Dai Mai", "Yin Qiao", "Yang Qiao", "Yin Wei", "Yang Wei" }
C.MainQi, C.ExtraQi, C.ExtraHp = 2, 5, 3

------------------------------------------------------------------
-- Neigong : un seul circule à la fois. Speed : cultivation ; Qi, Hp : en plus ; Regen : souffle rendu ;
-- Calm : largeur du souffle en percée (plus petit = plus dur) ; Poison : vitesse à laquelle la toxicité part
------------------------------------------------------------------
C.Neigong = {
	Commun = { Name = "Respiration des Trois Souffles", Speed = 1.05, Text = "Ce que tout le murim sait déjà." },
	Shaolin = { Name = "Neigong de Shaolin", Speed = 0.95, Hp = 20, Calm = 1.2, Text = "Lent, large, impossible à renverser." },
	MontHua = { Name = "Sutra du Mont Hua", Speed = 1.15, Regen = 1.1, Calm = 0.95, Text = "Le souffle tombe comme un pétale, et remonte." },
	Peng = { Name = "Souffle des Cinq Tigres", Speed = 1.1, Hp = 15, Regen = 0.9, Text = "On rugit d'abord, on respire après." },
	Namgung = { Name = "Méthode du Ciel Immense", Speed = 1.15, Qi = 20, Calm = 0.92, Text = "Un souffle d'empereur : il ne supporte pas l'erreur." },
	Tang = { Name = "Circulation des Cent Poisons", Speed = 1.05, Poison = 2, Hp = -5, Resist = { Poison = 0 }, Text = "Le poison devient une habitude." },
	Murong = { Name = "Souffle du Miroir", Speed = 1.08, Qi = 10, Regen = 1.05, Text = "Ce qui entre ressort, un peu plus fort." },
	Zhuge = { Name = "Respiration des Huit Portes", Speed = 1.12, Calm = 1.1, Hp = -5, Text = "Huit chemins, et tu sais lequel." },
	Culte = { Name = "Souffle de la Flamme Sacrée", Speed = 1.25, Qi = 10, Calm = 0.85, Text = "Chaque souffle attise la braise. Ne la laisse pas s'éteindre." },
	Demon = { Name = "Méthode du Démon Céleste", Speed = 1.4, Qi = 15, Calm = 0.72, Text = "Réservée au chef du Culte et à son héritier. Demande à ceux qui y ont survécu." },
	Wudang = { Name = "Souffle du Taiji", Speed = 1.05, Regen = 1.2, Calm = 1.1, Text = "Rien ne force. Tout revient." },
	Kunlun = { Name = "Souffle des Nuages Glacés", Speed = 1.1, Qi = 15, Regen = 0.95, Text = "L'air est rare là-haut. On apprend à le garder." },
	Emei = { Name = "Sutra des Neuf Lotus", Speed = 1.1, Regen = 1.1, Hp = -5, Text = "Neuf fleurs, neuf silences." },
	Kongtong = { Name = "Souffle des Sept Blessures", Speed = 1.25, Hp = -15, Calm = 0.9, Text = "Il te frappe en premier." },
	Qingcheng = { Name = "Souffle du Pin Vert", Speed = 1.12, Regen = 1.05, Qi = -5, Text = "Droit, vert, têtu." },
	Zhongnan = { Name = "Méthode des Trois Mille Souffles", Speed = 1.08, Calm = 1.15, Text = "On recommence jusqu'à ce que ce soit juste." },
	Mendiants = { Name = "Souffle du Ventre Vide", Speed = 1.1, Regen = 1.15, Qi = -10, Text = "Quand il n'y a rien à manger, on mange le vent." },
	ForetVerte = { Name = "Souffle de la Montagne", Speed = 1.08, Hp = 20, Regen = 0.9, Text = "Il tient chaud l'hiver, et debout en été." },
	CoursDeau = { Name = "Souffle des Grands Fonds", Speed = 1.08, Qi = 20, Calm = 0.95, Text = "On retient sa respiration plus longtemps que la peur." },
	HallMort = { Name = "Souffle sans Nom", Speed = 1.2, Hp = -10, Regen = 1.05, Text = "Un cœur qui bat trop fort se fait entendre." },
	Sang = { Name = "Méthode de la Mer de Sang", Speed = 1.3, Hp = 10, Calm = 0.78, Text = "Elle a faim. Ne la laisse pas choisir." },
	Glace = { Name = "Souffle de l'Hiver Éternel", Speed = 1.12, Qi = 20, Regen = 0.92, Text = "Le Qi gèle, puis il obéit." },
	Bete = { Name = "Souffle des Mille Crocs", Speed = 1.1, Hp = 15, Calm = 0.92, Text = "Respire comme ce qui te chasse." },
	Soleil = { Name = "Méthode du Soleil de Midi", Speed = 1.18, Regen = 1.05, Calm = 0.9, Text = "Il brûle les impuretés, et parfois le reste." },
	Potala = { Name = "Souffle du Vajra", Speed = 0.98, Hp = 15, Qi = 10, Calm = 1.12, Text = "Mille marches, un souffle par marche." },
	Hao = { Name = "Souffle des Mille Oreilles", Speed = 1.12, Regen = 1.05, Hp = -5, Text = "Respire comme la foule, et personne ne t'entendra." },
}
for id, m in pairs(Config.BookMethods or {}) do C.Neigong[id] = m end -- celles des livres (Savoirs.lua)
C.NeigongOrder = { "Commun" }
for _, d in ipairs(Config.Domains) do
	table.insert(C.NeigongOrder, d.Id)
	if d.Id == "Culte" then table.insert(C.NeigongOrder, "Demon") end
end
for _, id in ipairs(Config.BookMethodOrder or {}) do table.insert(C.NeigongOrder, id) end
-- Résistances / immunités (0 = immunisé, 1 = normal). Facile à étendre pour d'autres constitutions.
C.TalentResist = {
	Celeste = { Poison = 0.65, Brulure = 0.65, Slow = 0.75 },
}
C.Constitutions = {
	Diamant = { Realm = 7, Resist = { Poison = 0.5, Brulure = 0.5, Slow = 0.5 } },
}
function C.ResistOf(p, effectType)
	local mult = 1
	if not p or not effectType then return mult end
	local c = p.cultivation
	local n = c and c.Neigong and C.Neigong[c.Neigong]
	if n and n.Resist and type(n.Resist[effectType]) == "number" then mult *= n.Resist[effectType] end
	if effectType == "Poison" and p.faction and p.faction.Id == "Tang" and (not c or c.Neigong ~= "Tang") then mult *= 0.5 end
	local talent = p.birth and C.TalentResist[p.birth.Talent]
	if talent and type(talent[effectType]) == "number" then mult *= talent[effectType] end
	if c then
		for id, def in pairs(C.Constitutions) do
			local active = (c.Constitution == id) or (def.Realm ~= nil and c.Realm >= def.Realm)
			if active and def.Resist and type(def.Resist[effectType]) == "number" then mult *= def.Resist[effectType] end
		end
	end
	local body = Config.BodyFx(p, "Resist")
	if body and type(body[effectType]) == "number" then mult *= body[effectType] end
	return math.clamp(mult, 0, 1.5) -- au-dessus de 1 : une faiblesse
end
-- « cultivation +15 %, souffle +10 %, percées plus dures » : écrit d'après les chiffres, il ne peut pas mentir
function C.NeigongText(id)
	local n = C.Neigong[id]
	local out = {}
	local function percent(v, name) if v and v ~= 1 then table.insert(out, name .. " " .. (v > 1 and "+" or "") .. math.floor((v - 1) * 100 + 0.5) .. " %") end end
	percent(n.Speed, "cultivation")
	percent(n.Regen, "souffle")
	if n.Qi then table.insert(out, (n.Qi > 0 and "+" or "") .. n.Qi .. " Qi") end
	if n.Hp then table.insert(out, (n.Hp > 0 and "+" or "") .. n.Hp .. " vie") end
	if n.Poison then table.insert(out, "toxicité purgée deux fois plus vite") end
	if n.Resist and n.Resist.Poison == 0 then table.insert(out, "immunisé au poison") end
	if n.Calm then table.insert(out, n.Calm > 1 and "percées plus faciles" or n.Calm < 0.85 and "percées très dangereuses" or "percées plus dures") end
	return table.concat(out, ", ")
end
function C.NeigongFx(c, key, none)
	local n = c and c.Neigong and C.Neigong[c.Neigong]
	return n and n[key] or none
end

------------------------------------------------------------------
-- La sauvegarde d'un joueur
------------------------------------------------------------------
function C.Fresh()
	return {
		Realm = 1, Stage = 1, Xp = 0, Neigong = nil, Meridians = {}, Torn = {}, Paths = 2, Injury = 0, Toxicity = 0, SwordMastery = 1, -- Torn : [méridien abîmé] = secondes de guérison ; Paths : sauvegarde d'après la v35
		StealthActive = false, MaskedRealm = nil, KillingIntent = false,
		Perception = 0, Tortoise = 0, -- maîtrises qui entrent dans la détection
	}
end
local function int(v, lo, hi) return type(v) == "number" and v == v and math.clamp(math.floor(v), lo, hi) or nil end
local function num(v, lo, hi) return type(v) == "number" and v == v and math.clamp(v, lo, hi) or nil end
-- Relit une sauvegarde sans lui faire confiance. knows(id) : le joueur a-t-il vraiment ce neigong ?
function C.Unpack(data, knows)
	local c = C.Fresh()
	if type(data) ~= "table" then return c end
	c.Realm, c.Stage = int(data.Realm, 1, C.MaxRealm) or 1, int(data.Stage, 1, 3) or 1
	c.Xp = num(data.Xp, 0, C.Need(c)) or 0
	c.Injury, c.Toxicity = num(data.Injury, 0, 100) or 0, num(data.Toxicity, 0, 100) or 0
	c.SwordMastery = int(data.SwordMastery, 1, #C.SwordNames) or 1
	c.Perception, c.Tortoise = int(data.Perception, 0, 10) or 0, int(data.Tortoise, 0, 10) or 0
	local masked = int(data.MaskedRealm, 1, C.MaxRealm)
	c.MaskedRealm = masked and masked < c.Realm and masked or nil
	if type(data.Neigong) == "string" and C.Neigong[data.Neigong] and knows(data.Neigong, c) then c.Neigong = data.Neigong end
	if data.Paths == 2 and type(data.Meridians) == "table" then
		local main, extra = C.Allowed(c)
		for i = 1, main do if data.Meridians[C.Main[i]] == true then c.Meridians[C.Main[i]] = true end end
		for i = 1, extra do if data.Meridians[C.Extra[i]] == true then c.Meridians[C.Extra[i]] = true end end
		for id, left in pairs(type(data.Torn) == "table" and data.Torn or {}) do
			if c.Meridians[id] and num(left, 1, 3600) then c.Torn[id] = num(left, 1, Config.Tear.Time) end
		end
		C.SyncSword(c)
	else
		C.Open(c) -- les anciennes parties gardent tout ce que leur chemin avait ouvert
	end
	return c
end

------------------------------------------------------------------
-- Calculs
------------------------------------------------------------------
function C.Need(c) return C.Realms[c.Realm].Xp[c.Stage] end
function C.Rank(c) return C.Realms[c.Realm].Name .. ", " .. string.lower(C.Stages[c.Stage]) end
function C.AtPeak(c) return c.Stage == 3 and c.Xp >= C.Need(c) end
-- Avancée dans le royaume, de 0 à 1
function C.Progress(c)
	local xp = C.Realms[c.Realm].Xp
	local done = c.Xp
	for i = 1, c.Stage - 1 do done += xp[i] end
	return math.clamp(done / (xp[1] + xp[2] + xp[3]), 0, 1)
end
-- Une valeur du royaume, avec un tiers du chemin vers la suivante à chaque stade
local function grow(c, key)
	local a, b = C.Realms[c.Realm][key], C.Realms[c.Realm + 1]
	return a + ((b and b[key] or a * 1.15) - a) * (c.Stage - 1) / 3
end
local function count(c, list)
	local n = 0
	for _, id in ipairs(list) do if c.Meridians[id] and not (c.Torn and c.Torn[id]) then n += 1 end end
	return n
end
-- Combien sont à portée : principaux, extraordinaires
function C.Allowed(c)
	local p = C.Progress(c)
	return c.Realm > 3 and 12 or c.Realm == 3 and math.floor(p * 12) or 0, c.Realm > 4 and 8 or c.Realm == 4 and math.floor(p * 8) or 0
end
-- Le prochain à ouvrir et son prix en Qi, ou nil
function C.NextMeridian(c)
	local main, extra = C.Allowed(c)
	for i = 1, main do if not c.Meridians[C.Main[i]] then return C.Main[i], 30 + 4 * i end end
	for i = 1, extra do if not c.Meridians[C.Extra[i]] then return C.Extra[i], 90 + 8 * i end end
	return nil
end
function C.Blocked(c) -- à portée, mais encore fermés
	local main, extra = C.Allowed(c)
	local n = 0
	for i = 1, main do if not c.Meridians[C.Main[i]] then n += 1 end end
	for i = 1, extra do if not c.Meridians[C.Extra[i]] then n += 1 end end
	return n
end
-- Abîme le dernier méridien ouvert encore sain. Renvoie son nom.
function C.Tear(c, rule)
	local torn = 0
	for _ in pairs(c.Torn) do torn += 1 end
	if torn >= rule.Max then return nil end
	for _, list in ipairs({ C.Extra, C.Main }) do
		for i = #list, 1, -1 do
			if c.Meridians[list[i]] and not c.Torn[list[i]] then
				c.Torn[list[i]] = rule.Time
				return list[i]
			end
		end
	end
	return nil
end
function C.Mend(c, seconds)
	local healed = {}
	for id, left in pairs(c.Torn) do
		left -= seconds
		c.Torn[id] = left > 0 and left or nil
		if left <= 0 then table.insert(healed, id) end
	end
	table.sort(healed)
	return healed
end
function C.TornCount(c)
	local n = 0
	for _ in pairs(c.Torn or {}) do n += 1 end
	return n
end
function C.Opened(c) return count(c, C.Main), count(c, C.Extra) end
-- Ouvre d'un coup tout ce qui est à portée : anciennes parties, menu d'essai, mesures. Renvoie la liste de ceux qui viennent de s'ouvrir.
function C.Open(c)
	local new = {}
	local function upTo(list, n)
		for i = 1, n do
			if not c.Meridians[list[i]] then
				c.Meridians[list[i]] = true
				table.insert(new, list[i])
			end
		end
	end
	local main, extra = C.Allowed(c)
	upTo(C.Main, main)
	upTo(C.Extra, extra)
	C.SyncSword(c)
	return new
end
function C.SyncSword(c, ahead) -- ahead : niveaux d'avance d'un corps fait pour l'épée
	local minLevel = c.Realm >= 7 and 5 or c.Realm >= 6 and 4 or c.Realm >= 5 and 3 or c.Realm >= 4 and 2 or 1
	minLevel = math.min(#C.SwordNames, minLevel + (ahead or 0))
	c.SwordMastery = math.max(c.SwordMastery or 1, minLevel)
	return c.SwordMastery
end
function C.QiBonus(c)
	local main, extra = C.Opened(c)
	local all = grow(c, "Qi") + main * C.MainQi + extra * C.ExtraQi + C.NeigongFx(c, "Qi", 0)
	return math.floor(all - C.TornCount(c) * Config.Tear.Loss * (Config.MaxQi + all)) -- un méridien abîmé fuit
end
function C.HpBonus(c)
	local _, extra = C.Opened(c)
	return math.floor(grow(c, "Hp") + extra * C.ExtraHp + C.NeigongFx(c, "Hp", 0))
end
-- Le royaume que l'on montre
function C.Shown(c) return math.min(c.MaskedRealm or c.Realm, c.Realm) end
-- La vie qu'aurait quelqu'un du royaume montré : c'est tout ce que les autres peuvent lire d'un souffle masqué
function C.HpShown(c)
	if C.Shown(c) >= c.Realm then return C.HpBonus(c) end
	local fake = { Realm = C.Shown(c), Stage = c.Stage, Xp = 0, Neigong = c.Neigong, Meridians = {}, SwordMastery = 1 }
	C.Open(fake)
	return C.HpBonus(fake)
end
function C.Regen(c, outside) return grow(c, "Regen") * C.NeigongFx(c, "Regen", 1) * (outside and c.Realm >= 6 and 2 or 1) end
function C.Force(c) return C.Realms[c.Realm].Force end
-- Le corps s'allège à chaque royaume : marche et course (Speed), pas léger en plus (Rush), hauteur des bonds (Jump)
C.Pace = { Speed = { 1, 1.03, 1.08, 1.16, 1.26, 1.36, 1.45 }, Rush = { 1, 1.02, 1.05, 1.08, 1.12, 1.16, 1.2 }, Jump = { 1, 1.06, 1.15, 1.3, 1.5, 1.7, 1.9 } }
-- Chaque stade rapproche du royaume suivant ; au dernier royaume, les stades ne changent plus rien
local function pace(c, key)
	local list = C.Pace[key]
	local a = list[c.Realm]
	return a + ((list[c.Realm + 1] or a) - a) * ((c.Stage or 1) - 1) / 3
end
function C.Speed(c) return pace(c, "Speed") end
function C.Rush(c) return pace(c, "Rush") end
function C.Jump(c) return pace(c, "Jump") end
-- Aura (royaume 4+) et Ganggi (royaume 5+) actifs en combat ; cachés si souffle masqué ou abaissé
function C.AuraPower(c)
	if not c or c.StealthActive then return 1 end
	local shown = c.MaskedRealm or c.Realm
	return shown >= 5 and 1.12 or shown >= 4 and 1.06 or 1
end
function C.SwordPower(c)
	return c and (1 + 0.04 * math.max(0, (c.SwordMastery or 1) - 1)) or 1
end

------------------------------------------------------------------
-- Zones de Qi : { nom, multiplicateur } ou nil
------------------------------------------------------------------
C.SpotQi = { Sources = 2, Ginkgo = 2.2, Bambous = 1.4, Pics = 1.5 }
C.DomainQi = 1.25
-- Yin et Yang : le souffle d'une maison a son heure. La nuit est courte, son bonus est plus fort. Sans penchant : un peu à toute heure.
C.Pole = {
	Shaolin = "Yang", Peng = "Yang", Namgung = "Yang", Culte = "Yang", Demon = "Yang", Kongtong = "Yang", Soleil = "Yang", Bete = "Yang", ForetVerte = "Yang", Qingcheng = "Yang",
	Tang = "Yin", Murong = "Yin", Kunlun = "Yin", Emei = "Yin", Glace = "Yin", Sang = "Yin", HallMort = "Yin", CoursDeau = "Yin", Hao = "Yin",
}
C.TideGain = { Yin = 1.5, Yang = 1.15, None = 1.1 }
-- place : penchant du lieu. Renvoie le multiplicateur et le pôle de l'heure.
function C.Tide(c, place, night)
	local pole = night and "Yin" or "Yang"
	local mine, m = C.Pole[c.Neigong or ""], 1
	if mine == pole then m *= C.TideGain[pole] elseif not mine then m *= C.TideGain.None end
	if place == pole then m *= C.TideGain[pole] elseif place == "Deux" then m *= C.TideGain.Yang end
	return math.floor(m * 100 + 0.5) / 100, pole
end
C.NightStealth = 0.75 -- la nuit, on se cache comme si l'on avait presque un royaume de plus
function C.Zone(pos)
	local best, name, pole = 1, nil, nil
	local function offer(mult, text, kind) if mult > best then best, name, pole = mult, text, kind end end
	-- Chutes, falaises et grottes de Qi : il faut être assis au bon endroit
	for _, h in ipairs(Config.Havens) do
		if math.abs(pos.Y - h.At.Y) < h.High and (pos.X - h.At.X) ^ 2 + (pos.Z - h.At.Z) ^ 2 < h.R ^ 2 then offer(h.Qi, h.Name, h.Pole) end
	end
	local x, z = pos.X - Config.Plains.X, pos.Z
	for _, s in ipairs(Config.Spots) do
		local k = C.SpotQi[s.Kind]
		if k and (x - s.X) ^ 2 + (z - s.Z) ^ 2 < s.R ^ 2 then offer(k, s.Name) end
	end
	-- Les grottes de réclusion : il faut être dedans, pas au-dessus
	for _, cave in ipairs(Config.Caves) do
		if math.abs(pos.Y - cave.At.Y) < 12 and (pos.X - cave.At.X) ^ 2 + (pos.Z - cave.At.Z) ^ 2 < cave.R ^ 2 then offer(cave.Qi, cave.Name) end
	end
	-- Une montagne sacrée se mérite : il faut être monté assez haut
	for _, m in ipairs(Config.Mounts) do
		if pos.Y > m.H * 0.4 and (x - m.X) ^ 2 + (z - m.Z) ^ 2 < m.R ^ 2 then offer(math.clamp(1.4 + m.H / 650, 1.5, 2.2), m.Name) end
	end
	for _, d in ipairs(Config.Domains) do
		if (x - d.X) ^ 2 + (z - d.Z) ^ 2 < d.R ^ 2 then offer(C.DomainQi, d.Name) end
	end
	return name, math.floor(best * 100 + 0.5) / 100, pole
end

------------------------------------------------------------------
-- Vitesse de cultivation, en XP par seconde de méditation
-- o : { Talent = 1.15, Hall = 0 à 3, Zone = 2, Tide = 1.5, Crane = true, Epiphany = true }
------------------------------------------------------------------
C.Hall = { [0] = 1, 1.25, 1.5, 2 } -- niveau de la salle de méditation du QG
function C.StormOf(realm) return Config.Storm.Bolts[realm] end -- coups de foudre qui saluent l'entrée dans ce royaume
C.CraneGain, C.EpiphanyGain, C.EpiphanyTime = 1.15, 5, 60
function C.Rate(c, o)
	local r = (o.Talent or 1) * (C.Hall[o.Hall or 0] or 1) * (o.Zone or 1) * (o.Tide or 1) * C.NeigongFx(c, "Speed", 1)
	if o.Crane then r *= C.CraneGain end
	if o.Epiphany then r *= C.EpiphanyGain end
	if c.Injury >= C.InjuryBad then r *= 0.5 end
	return r
end

------------------------------------------------------------------
-- Percée : une épreuve de respiration. On appuie quand le cercle touche l'anneau.
------------------------------------------------------------------
C.Calm = 5 -- secondes sans coup donné ni reçu avant de pouvoir méditer
C.InjuryBad, C.SealTime = 25, 45
C.Luck = { Ordinaire = 0.1, Doue = 0.2, Genie = 0.35, Celeste = 0.5 } -- chance de rattraper un seul souffle manqué
-- Renvoie Beats (secondes depuis le début), Window (tolérance en secondes), Need
function C.Trial(c, talent)
	local n = 5 + math.floor(c.Realm / 2)
	local gap = math.max(1.05, 1.75 - c.Realm * 0.1)
	local beats, at = {}, 2.5
	for i = 1, n do
		beats[i] = at
		at += gap * (i % 3 == 0 and 0.75 or 1)
	end
	local window = (0.34 - c.Realm * 0.02) * C.NeigongFx(c, "Calm", 1) * (1 + ((talent or 1) - 1) * 0.3) * (1 - c.Injury / 300) * (1 - c.Toxicity / 400)
	return { Beats = beats, Window = math.clamp(window, 0.1, 0.4), Need = n - (c.Realm <= 3 and 1 or 0) }
end
function C.TrialWon(trial, hits, talentId, epiphany, roll)
	if epiphany or hits >= trial.Need then return true end
	return hits == trial.Need - 1 and roll < (C.Luck[talentId] or C.Luck.Ordinaire)
end
function C.TrialInjury(c) return 25 + 5 * c.Realm end

------------------------------------------------------------------
-- Toxicité des pilules
------------------------------------------------------------------
C.PillToxin = { Sang = 12, Qi = 15, Tigre = 20 }
C.ToxicWeak, C.ToxicPoison, C.Purge, C.PurgePill = 60, 85, 1.2, 50
-- Force d'une pilule selon ce que le corps contient déjà : 1, 0,5, ou 0 (elle empoisonne)
function C.PillPower(toxicity) return toxicity >= C.ToxicPoison and 0 or toxicity >= C.ToxicWeak and 0.5 or 1 end

------------------------------------------------------------------
-- Sens du Qi et jaugeage. Tout se calcule côté serveur ; seul le résultat part au joueur concerné.
------------------------------------------------------------------
C.SectSense = { Kunlun = 0.5, Zhuge = 0.5, HallMort = 0.5, Mendiants = 0.3, Bete = 0.5, Hao = 0.5 } -- bonus de secte
C.StealthPower = 2
function C.Detection(c, sect) return c.Realm + (c.Stage - 1) / 3 + c.Perception * 0.25 + (sect and C.SectSense[sect] or 0) end
function C.Stealth(c, night)
	local mask = (c.MaskedRealm and c.MaskedRealm < c.Realm) and (c.Realm - c.MaskedRealm) * 0.5 or 0
	return c.Realm + (c.Stage - 1) / 3 + c.Tortoise * 0.25 + (c.StealthActive and C.StealthPower or 0) + mask + (night and C.NightStealth or 0)
end
function C.Senses(a, sectA, b, night) return C.Detection(a, sectA) > C.Stealth(b, night) end
-- Ce que a comprend de b : { Kind, Text, Realm, Masked }
function C.Gauge(a, b)
	local gap = a.Realm - b.Realm
	if gap >= 2 then
		return { Kind = "Exact", Realm = b.Realm, Masked = b.MaskedRealm ~= nil, Text = C.Rank(b) .. (b.MaskedRealm and ". Cette personne cache sa force" or "") }
	end
	-- Celui qui masque son aura se fait passer pour plus faible qu'il n'est
	local seen = b.MaskedRealm or b.Realm
	gap = a.Realm - seen
	if gap <= -2 then return { Kind = "Insondable", Text = "??? Insondable. Ne le provoque pas" } end
	if gap == -1 then return { Kind = "Vague", Text = "Aura dangereuse : au-dessus de toi" } end
	if gap == 0 then return { Kind = "Vague", Text = "Niveau similaire au tien" } end
	return { Kind = "Vague", Text = "Aura faible : en dessous de toi" }
end
-- Le royaume d'un personnage du jeu, d'après sa vie : de quoi le jauger comme un joueur
function C.FoeRealm(health, boss)
	local realm = health >= 480 and 5 or health >= 330 and 4 or health >= 150 and 3 or health >= 90 and 2 or 1
	return { Realm = boss and math.max(3, realm) or realm, Stage = 2, Xp = 0, Injury = 0, Toxicity = 0, Perception = 0, Tortoise = 0, Meridians = {} }
end

return C
