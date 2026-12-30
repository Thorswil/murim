-- Formations, maîtres cachés, blessures de méridien, tribulation, pilules pures et manuscrits : les réglages, rien que les réglages.

-- Formation des Huit Portes, autour du lac des Zhuge. Le pont est le vrai chemin ; l'eau est un piège pour qui n'a ni droit d'entrée, ni lu la formation.
-- En coordonnées du domaine : centre du lac, rayon, hauteur sous laquelle on n'est plus sur le pont ni sur une île
Config.Mazes = {
	Zhuge = { X = 0, Z = 0, R = 244, Low = 4.9, Out = { 0, 4, -272 }, Qi = 9, Slow = 1.2, Lost = 5, Read = { 0, 46, 60 }, Name = "Formation des Huit Portes" },
}
-- Le cercle d'une escouade : autour du meneur, chacun reçoit moins de dégâts. Le meneur le nourrit de son Qi.
Config.Circle = { Reach = 18, Cost = 6, Rest = 8, Forms = { [2] = { "Deux Principes", 0.92 }, [3] = { "Trois Talents", 0.86 }, [4] = { "Quatre Symboles", 0.8 } } }
function Config.CircleForm(n) return Config.Circle.Forms[math.clamp(n, 0, 4)] end

-- Maîtres cachés. X, Out : à côté de la porte et devant elle ; Kind : ce qu'il fait toute la journée ; Gift : ce que sa leçon laisse
Config.Hermits = {
	{ Id = "Balayeur", House = "Shaolin", Job = "Vieux balayeur", Name = "Vieux Mok", X = 12, Out = 16, Kind = "Balaye", Gift = "Corps",
		Bows = { "Il balaie autour de tes pieds, sans lever les yeux", "« Les feuilles reviennent toujours. Toi aussi, on dirait. »" }, Task = "Suis son balai", Done = "« Tes pieds ont compris. Ta tête suivra. »" },
	{ Id = "Ermite", House = "Wudang", Job = "Vieil ermite", Name = "Vieux Un", X = -12, Out = 16, Kind = "Zen", Gift = "Souffle",
		Bows = { "Il respire. Tu n'es pas sûr qu'il t'ait vu", "« Encore là ? Le vent, lui, n'insiste pas. »" }, Task = "Respire avec lui", Done = "« Voilà. C'était là depuis le début. »" },
	{ Id = "Gardien", House = "MontHua", Job = "Vieux gardien", Name = "Vieux Baek", X = 12, Out = 16, Kind = "Boit", Gift = "Sens",
		Bows = { "Il boit une gorgée et regarde ailleurs", "« Garder une porte ? Non. Je garde ce prunier. »" }, Task = "Tends ta coupe quand il verse", Done = "« Tu écoutes mieux que les jeunes d'en haut. »" },
	{ Id = "Joueur", House = "Zhuge", Job = "Vieux joueur de go", Name = "Vieux Seo", X = -12, Out = 16, Kind = "Peint", Gift = "Portes",
		Bows = { "Il trace huit traits, puis les efface", "« Huit portes. Tu regardes toujours la mauvaise. »" }, Task = "Pose ta pierre au bon moment", Done = "« Repos, Vie, Ouverture. Le reste mord. » L'eau du lac ne te perdra plus." },
}
Config.HermitRule = { Bows = 3, Gap = 2.5, Forget = 90, Sulk = 300, Day = 72000, Beats = { 1.6, 3, 4.2, 5.8, 6.8 }, Window = 0.26, Need = 4, Body = 40, Breath = 90 }

-- Méridiens abîmés : combien au plus, combien de temps, ce que la méditation accélère
Config.Tear = { Max = 3, Time = 240, Calm = 4, Loss = 0.1, Poison = 3, PoisonSpan = 60, Toxic = 15 }
-- Tribulation : la foudre répond à qui veut entrer dans ces royaumes. Coups de foudre à la réussite, douleur d'un souffle manqué
Config.Storm = { From = 6, Bolts = { [6] = 3, [7] = 9 }, Hurt = 0.08, Low = 0.15 }
-- Une pilule pure : feu parfait au chaudron
Config.Pure = { Power = 1.25, Toxin = 0.4 }

-- Manuscrits : la copie d'un manuel, que l'on porte sur soi. Left : lectures avant que les pages s'effacent
Config.Scroll = { Max = 3, Left = 3, Cost = 60, Day = 72000, Reach = 12, Steal = 7, Rest = 30, Safe = 600, Realm = 2, Fall = 45 }
function Config.ScrollName(b) return "« " .. Config.Grimoires[b.Id][b.N].Name .. " »" end
