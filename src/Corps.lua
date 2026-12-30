------------------------------------------------------------------
-- Constitutions spéciales : le corps reçu à la naissance, gardé dans town.Constitution (nil : pas encore tiré).
-- Chance : sur 100 naissances. Par palier : mythiques 2, légendaires 6, épiques 15 ; le reste est ordinaire.
-- Resist : 0 immunisé, 1 normal, au-dessus de 1 fragile. Le serveur lit tout par Config.BodyFx ; un champ absent ne change rien.
-- Cultiv, Calm (percées), Injury (gravité d'une déviation), Purge : cultivation. Qi, Hp : en plus au maximum. QiRegen : multiplie ; HpRegen : vie par seconde hors combat.
-- Taken : coups physiques reçus. Sword, SwordGain, SwordStep : dégâts, apprentissage et niveau d'épée. QiPower : techniques. Dot : dégâts de poison infligés.
-- LowHp : dégâts sous Config.LowHp de vie. Leech : part des dégâts rendue en vie. Heat : soupçon. Move, Dodge (attente), Stamina (coût) : le corps en mouvement.
------------------------------------------------------------------
Config.LowHp = 0.4
Config.ConstitutionOrder = { "Ordinaire", "Celeste", "NineYin", "NineYang", "MyriadPoison", "SwordBody", "DiamondBody", "AsuraBody", "PureLotus", "IronBody", "WindBody", "OpenMeridians" }
do
	local MYTH, LEGEND, EPIC = Color3.fromRGB(255, 205, 80), Color3.fromRGB(200, 130, 255), Color3.fromRGB(110, 190, 255)
	local function body(name, tier, chance, color, text, fx)
		fx.Name, fx.Tier, fx.Chance, fx.Color, fx.Text = name, tier, chance, color, text
		return fx
	end
	Config.Constitutions = {
		Ordinaire = body("Ordinaire", "", 77, Color3.fromRGB(205, 200, 195), "Un corps comme les autres. Le reste dépend de toi.", {}),
		Celeste = body("Corps Céleste", "mythique", 0.4, MYTH, "Cultive moitié plus vite, craint moins poisons, brûlures et déviations.", { Cultiv = 1.5, Calm = 1.12, Injury = 0.6, Resist = { Poison = 0.5, Brulure = 0.5 } }),
		NineYin = body("Corps des Neuf Yins", "mythique", 0.4, MYTH, "Le gel ne le touche pas, le feu le brûle davantage. Rapide et insaisissable.", { Move = 1.05, Dodge = 0.85, Qi = 15, Resist = { Gel = 0, Brulure = 1.2 } }),
		NineYang = body("Corps des Neuf Yangs", "mythique", 0.4, MYTH, "Le feu ne le touche pas, le gel le retient davantage. Vie et Qi reviennent vite.", { HpRegen = 1, QiRegen = 1.25, QiPower = 1.05, Resist = { Brulure = 0, Gel = 1.2 } }),
		MyriadPoison = body("Corps des Dix Mille Poisons", "mythique", 0.4, MYTH, "Aucun poison ne l'atteint, et les siens rongent moitié plus.", { Dot = 1.5, Resist = { Poison = 0 } }),
		SwordBody = body("Corps de l'Épée Divine", "mythique", 0.4, MYTH, "L'épée lui obéit : elle frappe plus fort et s'apprend plus vite.", { Sword = 1.1, SwordGain = 1.5, SwordStep = 1 }),
		DiamondBody = body("Corps de Diamant", "légendaire", 2, LEGEND, "Les coups glissent sur lui, presque rien ne le ralentit.", { Taken = 0.85, Resist = { Slow = 0.3 } }),
		AsuraBody = body("Corps d'Asura", "légendaire", 2, LEGEND, "Blessé, il frappe plus fort et boit la vie. On se méfie de lui.", { LowHp = 1.2, Leech = 0.04, Heat = 1.15 }),
		PureLotus = body("Corps du Lotus Blanc", "légendaire", 2, LEGEND, "Il se purge trois fois plus vite, médite mieux et craint moins les déviations.", { Cultiv = 1.15, Purge = 3, Calm = 1.15, Injury = 0.6 }),
		IronBody = body("Corps de Fer", "épique", 5, EPIC, "Plus de vie, et la peau dure.", { Hp = 25, Taken = 0.94 }),
		WindBody = body("Corps du Vent", "épique", 5, EPIC, "Rapide, vif à l'esquive, long à fatiguer.", { Move = 1.06, Dodge = 0.8, Stamina = 0.7 }),
		OpenMeridians = body("Méridiens Ouverts", "épique", 5, EPIC, "Une plus grande réserve de Qi, qui se remplit plus vite.", { Qi = 30, QiRegen = 1.3 }),
	}
end
function Config.DrawBody(k) return Config.Draw(Config.ConstitutionOrder, Config.Constitutions, k) end
-- L'effet du corps d'un joueur, ou none. Accepte un profil neuf, pas encore né, ou une vieille sauvegarde.
function Config.BodyFx(p, key, none)
	local own = p and p.town and p.town.Constitution
	local def = own and Config.Constitutions[own]
	return def and def[key] or none
end
