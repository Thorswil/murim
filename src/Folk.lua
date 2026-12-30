-- Les habitants des Plaines centrales. Leur journée se calcule à partir de l'heure du serveur :
-- tout le monde voit donc les mêmes gens aux mêmes endroits, sans rien envoyer sur le réseau.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local folder = script.Parent
local Config = require(folder:WaitForChild("Config"))
local Lieux = require(folder:WaitForChild("Lieux"))

local Folk = {}
local P = Config.Plains
local SPEED = 7.5 -- pas d'un habitant, par seconde
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function v(x, z) return Vector3.new(P.X + x, 0.4, P.Z + z) end

------------------------------------------------------------------
-- Qui ils sont
------------------------------------------------------------------
local SURNAMES = { "Li", "Wang", "Zhang", "Chen", "Zhao", "Zhou", "Xu", "Sun", "Ma", "Guo", "He", "Luo", "Song", "Han", "Feng", "Cao", "Peng", "Yuan" }
local GIVEN = { "Wei", "Mei", "Fang", "Bao", "Lan", "Jun", "Ying", "Tao", "Xiu", "Hong", "Ping", "Lei", "Qing", "Shan", "Yue", "Dong" }
local LINES = {
	["Vieux balayeur"] = { "Les feuilles tombent. Je balaie. Elles tombent.", "Tu marches fort. Ça réveille les fourmis.", "Moi ? Je tiens le balai, c'est tout." },
	["Vieil ermite"] = { "…", "Tu cherches le maître ? Il est en haut. Ils sont toujours en haut.", "La pluie aussi monte la montagne. Elle n'est pas pressée." },
	["Vieux gardien"] = { "Ce prunier a fleuri trois fois cette année. Il s'ennuie.", "Bois, ou passe. Mais ne reste pas planté là.", "Ma garde est finie depuis vingt ans. J'aime l'endroit." },
	["Vieux joueur de go"] = { "Tu regardes la pierre. Regarde le vide.", "J'ai perdu contre moi-même, ce matin. Belle partie.", "Le pont fait des angles. L'eau, elle, fait des promesses." },
	Aubergiste = { "Du vin de prunier ? Il fait oublier les défaites.", "Un cultivateur a cassé ma table hier. Il a payé avec un manuel… illisible.", "Repose-toi bien : un corps fatigué n'apprend rien." },
	Forgeron = { "Le métal parle. Le tien se plaint.", "Apporte du fer des carrières de l'est, je ferai chanter ta lame.", "On dit que les forgerons divins n'ont plus un cheveu sur la tête." },
	Palefrenier = { "Va une fois quelque part à pied, et mes chevaux connaîtront la route.", "Shaolin est à l'est, juste derrière la colline. On voit la pagode de loin." },
	Charpentier = { "Un toit, ça se respecte. Comme un maître.", "Un vrai palais ? Il te faut un charpentier parmi les tiens." },
	["Médecin"] = { "Respire. Non, par le ventre.", "Le Médecin divin ? Personne ne l'a vu depuis dix ans." },
	Marchand = { "Bon prix pour toi, l'ami !", "La guilde achète tout. Elle ne demande rien." },
	["Envoyé de l'Alliance"] = { "L'Alliance paie bien ceux qui gardent les routes sûres.", "Neuf grandes sectes, une seule table, et jamais d'accord." },
	["Chef de l'Alliance"] = { "Neuf bannières au mur, neuf avis à table. Assieds-toi, ça va durer.", "Les missions sont au pupitre, près de l'entrée. Choisis bien.", "Un jour, peut-être, une dixième bannière. La tienne ?" },
	["Serveuse de thé"] = { "Ici, les murs ont mille oreilles. Le thé est bon aussi.", "Un homme en rouge a demandé après toi. Ou après un autre." },
	["Capitaine de la garde"] = { "Pas de lame tirée dans ma ville.", "Les Collines du Loup, au sud-est : n'y va pas seul." },
	Garde = { "Circule.", "La porte ouest mène au Village des Saules.", "Rien à signaler." },
	["Prêtre"] = { "Tes ancêtres te regardent. Tiens-toi droit." },
	Banquier = { "L'or dort mieux chez nous que dans ta ceinture." },
	Apothicaire = { "Ginseng de cent ans. Enfin… presque cent." },
	Armurier = { "Une bonne épée ne fait pas un bon épéiste." },
	Tailleur = { "Une secte sans belle robe, c'est une bande." },
	Libraire = { "Des manuels secrets ? Tous faux. Mais bien reliés." },
	Professeur = { "Le pinceau ouvre plus de portes que l'épée." },
	["Vendeur"] = { "Brioches chaudes !", "Tissus de Suzhou, touche-moi ça !", "Deux pour le prix de trois !" },
	Habitant = { "Belle journée pour ne pas se battre.", "Mon fils veut entrer à Shaolin. Il ne tient pas debout cinq minutes.", "Les prix montent depuis que les bandits tiennent les collines.", "Tu as vu le siège de l'Alliance ? Toute cette dorure…" },
	["Chanteuse"] = { "« La lune descend dans ta coupe, bois-la avant l'aube… »", "« Mille lieues de neige, et pas une lettre de toi… »", "« Il a posé son épée, il a gardé sa peine… »" },
	["Joueuse de cithare"] = { "Chaque corde a un nom. Celle-ci s'appelle Regret.", "Écoute la dernière note : c'est la seule qui dit vrai." },
	["Épéiste du Mont Hua"] = { "Chez nous, l'épée fleurit. Le vin aussi, un peu.", "Mon maître croit que je m'entraîne. Tu ne m'as pas vu.", "Les pruniers du Mont Hua sont plus beaux que ceux d'ici. Ne le dis pas à la ville." },
	["Taoïste de Wudang"] = { "Le mou vainc le dur. Sauf ce pain.", "Laisse venir le coup. Il se fatiguera avant toi." },
	["Mendiant errant"] = { "Une pièce ? Non ? Alors une rumeur : on dit que le libraire vend de vrais manuels sans le savoir.", "Les mendiants entendent tout. On ne nous regarde jamais." },
	["Dame aux éventails"] = { "Parle plus bas.", "Tout se vend. Même ce que tu viens de penser." },
	["Courtier en secrets"] = { "Tu as trouvé le vallon. C'est déjà une recommandation.", "Dis-moi un secret, je t'en rends deux. Le second est payant." },
	["Mendiant aux neuf nœuds"] = { "Neuf nœuds à ma ceinture. Neuf raisons de m'écouter." },
	["Lancière sans maître"] = { "Une secte ? J'en ai quitté trois.", "Tu tiens ta garde trop haut. Je l'ai vu à ta façon d'entrer." },
	["Vagabond au chapeau"] = { "…", "Ne t'assieds pas dos à la porte. Jamais.", "J'ai connu un homme qui portait ton visage. Il me doit encore un duel." },
	["Moine buveur"] = { "Le thé, c'est pour le corps. Ça, c'est pour l'âme.", "Shaolin interdit l'alcool. Heureusement, je suis en voyage." },
	["Sabreur des Peng"] = { "Un sabre, ça se porte. Une épée, ça se décore.", "Les Namgung sont assis là-bas. Retiens-moi." },
	["Dame de la famille Tang"] = { "Bois tranquille. Si je voulais t'empoisonner, ce serait déjà fait.", "Mes aiguilles ? Quelles aiguilles ?" },
	["Jeune maître Namgung"] = { "Tu sais à qui tu parles ? Non ? Quel soulagement.", "Mon père paie ma note. Et mes duels." },
	["Veilleur de nuit"] = { "Toc, toc… Temps sec, attention au feu !", "Troisième veille. Tout dort, sauf l'auberge." },
	["Disciple Shaolin"] = { "Cent huit marches le matin, cent huit le soir.", "Amitabha." }, ["Garde Shaolin"] = { "Pose ta colère ici, tu la reprendras en sortant." }, ["Ancien Shaolin"] = { "Le Bouddha de la falaise ? Il a fallu trois générations.", "Les hommes de bronze ne dorment jamais vraiment." }, ["Maître Shaolin"] = { "La stèle de la cour attend ceux qui doutent d'eux-mêmes.", "Un bronze qui ne sonne pas n'a rien appris." },
	["Disciple MontHua"] = { "Un pétale, une coupe. Un pétale, une coupe…", "Le maître dit que je danse. Ce n'était pas un compliment." }, ["Garde MontHua"] = { "Attention aux ponts, ils bougent. C'est voulu." }, ["Ancien MontHua"] = { "On nous croyait finis. Les pruniers fleurissent en hiver." }, ["Maître MontHua"] = { "L'épée fleurit, puis elle se tait. C'est là qu'il faut avoir peur." },
	["Disciple Peng"] = { "Encore trois cents coups et je mange.", "La finesse ? On la laisse aux Namgung." }, ["Garde Peng"] = { "Si tu passes sous les sabres sans trembler, entre." }, ["Ancien Peng"] = { "Un mur, ça se traverse ou ça se construit." }, ["Maître Peng"] = { "Tu veux parler ? Monte sur l'estrade." },
	["Disciple Namgung"] = { "Garde la tête droite. On nous regarde.", "L'Épée du Ciel tombera le jour où un Namgung mentira. Elle penche déjà un peu." }, ["Garde Namgung"] = { "Essuie tes pieds." }, ["Ancien Namgung"] = { "La noblesse, c'est de se lever le premier." }, ["Maître Namgung"] = { "Tu es venu apprendre ou te montrer ? Les deux se paient." },
	["Disciple Tang"] = { "Ne touche pas aux fleurs violettes. Ni aux rouges. Ni aux autres.", "J'ai goûté dix-sept poisons. Le dix-huitième, c'est demain." }, ["Garde Tang"] = { "Tu as déjà marché sur trois pièges. Ils étaient éteints." }, ["Ancien Tang"] = { "Remède ou poison, c'est une question de cuillère." }, ["Maître Tang"] = { "Tu as bu quelque chose en entrant ? Non ? Dommage." },
	["Disciple Murong"] = { "Frappe-moi. Allez. Tu verras.", "L'eau ne se défend pas, elle rend." }, ["Garde Murong"] = { "Le lac a vu ton visage avant moi." }, ["Ancien Murong"] = { "Certains enfants reviennent par ce pont. Pas tous." }, ["Maître Murong"] = { "Tout ce que tu donnes te sera rendu. Choisis bien." },
	["Disciple Zhuge"] = { "Tu as pris la mauvaise porte. Tout le monde prend la mauvaise porte.", "J'avais prévu que tu dirais ça." }, ["Garde Zhuge"] = { "Le pont fait des angles pour que les imbéciles tombent à l'eau." }, ["Ancien Zhuge"] = { "Les étoiles ne mentent pas. Elles se contentent d'omettre." }, ["Maître Zhuge"] = { "Tu as onze coups d'avance à rattraper. Commence par t'asseoir." },
	["Disciple Culte"] = { "Le fort mange. Le faible apprend.", "Hier, nous étions treize." }, ["Garde Culte"] = { "Entre. Sortir, c'est autre chose." }, ["Ancien Culte"] = { "L'Alliance nous appelle démons. Demande-lui pourquoi elle a peur.", "Le trône change de maître. Jamais d'appétit." }, ["Maître Culte"] = { "Tu as marché jusqu'ici. C'est déjà plus que la plupart.", "À genoux ou sur l'estrade. Décide-toi." },
	Moine = { "Le poing part du sol.", "Mille fois le même geste. Puis mille autres.", "Amitabha." },
	Paysan = { "Le riz n'attend pas.", "Des loups ? Non. Des hommes. C'est pire.", "La rivière est haute cette année." },
	Enfant = { "Attrape-moi si tu peux !", "Plus tard, je serai chef de l'Alliance !", "T'es fort, toi ? Montre !" },
	Voyageur = { "La route est longue jusqu'à Luoyang.", "Garde ta main sur ta bourse, l'ami." },
}
local SLEEP = { "Zzz…", "Mmh… encore cinq minutes, maître…", "Zzz… rends-moi mon canard…" }
local NIGHT = { "Il est tard. Rentre avant que les ombres bougent.", "La nuit, même les gardes marchent à deux." }

local list = {} -- habitants
local seedState = 77
local function roll(n) -- toujours la même suite, sur tous les écrans
	seedState = seedState * 48271 % 2147483647
	return seedState % n + 1
end
local function add(job, look, plan)
	local name = SURNAMES[roll(#SURNAMES)] .. " " .. GIVEN[roll(#GIVEN)]
	table.insert(list, { Name = name, Job = job, Extra = look, Plan = plan, Phase = roll(100) / 10 })
end

------------------------------------------------------------------
-- Où ils vont. Chaque lieu a son chemin jusqu'à l'avenue nord-sud ; le dernier point est sur l'avenue.
------------------------------------------------------------------
local UP = Vector3.new(0, 0.95, 0)
local guests = {} -- combien de gens dans chaque maison
local function home(i)
	local columns, rows = Config.HouseColumns, Config.HouseRows
	local side = i % 2 == 0 and 1 or -1
	local x = side * columns[(i * 3) % #columns + 1]
	local z = rows[(i * 5 + math.floor(i / 4)) % #rows + 1]
	-- Chacun sa natte dans la maison
	local key = x .. "/" .. z
	guests[key] = (guests[key] or 0) + 1
	local bed = ({ -4.6, 4.6, 0 })[(guests[key] - 1) % 3 + 1]
	return { v(x + bed, z - 1.6) + UP, v(x, z - 4) + UP, v(x, z - 10), v(x, z - 20), v(side * 8, z - 20) }
end
local function shop(b, inside) return inside and { v(b.Side * 45, b.Z), v(b.Side * 26, b.Z), v(b.Side * 8, b.Z) } or { v(b.Side * 29, b.Z + 6), v(b.Side * 24, b.Z), v(b.Side * 8, b.Z) } end
local function stall(x, s) return { v(x, s * 21), v(x + 9.5, s * 21), v(x + 9.5, s * 8), v((x > 0 and 1 or -1) * 34, s * 8), v((x > 0 and 1 or -1) * 8, s * 30) } end
local function square(i)
	local a = i * 2.4
	return { v(math.cos(a) * 20, math.sin(a) * 20), v(8 * (math.cos(a) > 0 and 1 or -1), (math.sin(a) > 0 and 1 or -1) * 32) }
end
local function join(a, b)
	local path = {}
	for _, p in ipairs(a) do table.insert(path, p) end
	local last, first = path[#path], b[#b]
	-- Sur l'avenue, on contourne la statue au centre
	if (last.Z - P.Z) * (first.Z - P.Z) < 0 then
		local side = last.X >= P.X and 11 or -11
		table.insert(path, v(side, 0))
	end
	for i = #b, 1, -1 do table.insert(path, b[i]) end
	return path
end
local function measure(path)
	local total, sums = 0, { 0 }
	for i = 2, #path do
		total += (path[i] - path[i - 1]).Magnitude
		sums[i] = total
	end
	return { Points = path, Sums = sums, Length = total }
end
-- Point à la distance d le long d'un chemin, et direction de marche
local function along(route, d)
	local points, sums = route.Points, route.Sums
	for i = 2, #points do
		if d <= sums[i] or i == #points then
			local span = sums[i] - sums[i - 1]
			local k = span > 0 and math.clamp((d - sums[i - 1]) / span, 0, 1) or 1
			return points[i - 1]:Lerp(points[i], k), points[i] - points[i - 1]
		end
	end
	return points[1], Vector3.new(0, 0, 1)
end
-- Une journée : liste de { heure, chemin, regard une fois arrivé, caché une fois arrivé }
local function day(i, work, look)
	local late = (i * 37 % 50) / 60 -- personne ne part à la même minute
	local h, meal, rest = home(i), square(i), square(i + 40)
	if i % 3 == 0 then -- la soirée devant l'auberge ou la maison de thé
		local b = Config.City[i % 2 == 0 and 1 or 8]
		rest = { v(b.Side * (30 + i % 4), b.Z + (i % 5 - 2) * 3.2), v(b.Side * 24, b.Z), v(b.Side * 8, b.Z) }
	end
	local bedtime = i % 4 == 0 and 24.5 or i % 4 == 1 and 21.5 or 19.3 -- il y a des couche-tard
	return {
		{ At = Config.DaySecond(6 + late), Route = measure(join(h, work)), Look = look },
		{ At = Config.DaySecond(11.6 + late), Route = measure(join(work, meal)), Look = P },
		{ At = Config.DaySecond(13.2 + late), Route = measure(join(meal, work)), Look = look },
		{ At = Config.DaySecond(17.2 + late), Route = measure(join(work, rest)), Look = i % 3 == 0 and v(rest[1].X - P.X, 0) or P },
		{ At = Config.DaySecond(bedtime + late), Route = measure(join(rest, h)), Bed = true },
	}
end

for i, b in ipairs(Config.City) do
	-- Les commerces ne ferment jamais : quelqu'un reste derrière le comptoir
	local spot = Config.CityPoint(b, b.At[1], b.Kind == "Temple" and 2.8 or b.Kind == "Relais" and 0.5 or 1.05, b.At[2])
	add(b.Host, { Shop = b.Id and b.Kind or nil }, { Fixed = CFrame.lookAt(spot, Vector3.new(P.X, spot.Y, spot.Z)), Kind = b.Kind == "Forge" and "Forge" or "Comptoir" })
	-- Et un commis fait la navette avec sa maison
	add("Habitant", {}, { Day = day(i, shop(b, false), v(0, b.Z)) })
end
local n = #Config.City
for _, x in ipairs(Config.StallColumns) do
	for _, sx in ipairs({ -1, 1 }) do
		n += 1
		local s = n % 2 == 0 and 1 or -1
		add("Vendeur", {}, { Day = day(n, stall(sx * x, s), v(sx * x, 0)) })
	end
end
-- Promeneurs
for _ = 1, 14 do
	n += 1
	add("Habitant", {}, { Day = day(n, square(n * 3), P) })
end
-- La garde fait sa ronde, de jour comme de nuit
local function loop(points) table.insert(points, points[1]) return measure(points) end
for i = 0, 3 do
	add("Garde", {}, { Loop = loop({ v(10, 250), v(10, 34), v(34, 9), v(245, 9), v(245, -9), v(34, -9), v(10, -34), v(10, -200), v(-10, -200), v(-10, -34), v(-34, -9), v(-245, -9), v(-245, 9), v(-34, 9), v(-10, 34), v(-10, 250) }), Start = i * 480 })
end
for _, q in ipairs({ { 17, 276, 0, 400 }, { -17, 276, 0, 400 }, { 276, 17, 400, 0 }, { -276, 17, -400, 0 } }) do
	add("Garde", {}, { Fixed = CFrame.lookAt(v(q[1], q[2]), v(q[3], q[4])) })
end
-- Le village : les paysans aux champs le jour, autour du puits le soir
for i = 0, 7 do
	local field = v(-700 + i % 3 * 42 + 4, 252 + math.floor(i / 2) * 42)
	local well = v(-560 + math.cos(i) * 9, 330 + math.sin(i) * 9)
	add("Paysan", {}, { Day = {
		{ At = Config.DaySecond(5.6 + i * 0.05), Route = measure({ well, v(-622, 330), v(-622, field.Z - P.Z), field }), Work = true },
		{ At = Config.DaySecond(17.5 + i * 0.05), Route = measure({ field, v(-622, field.Z - P.Z), v(-622, 330), well }), Look = v(-560, 330) },
	} })
end
-- Le siège de l'Alliance : son chef devant le trône, et deux gardes à la porte
add("Chef de l'Alliance", {}, { Fixed = CFrame.lookAt(Config.Trone + Vector3.new(6.78, -1.1, 0), Config.Trone + Vector3.new(-10, -1.1, 0)), Still = true, Kind = "Assis" }) -- assis tout en haut
for _, s in ipairs({ -1, 1 }) do add("Garde", {}, { Fixed = CFrame.lookAt(v(s * 12.8, -216.4), v(s * 12.8, 0)) + Vector3.new(0, 3.75, 0) }) end

for _, w in ipairs(list) do if w.Job == "Chef de l'Alliance" then w.Extra.Shop = "Trone" end end
-- L'auberge et la maison de thé : artistes martiaux de passage, musique le soir
do
	local inn, tea = Config.City[1], Config.City[8]
	local function guest(job, b, x, y, z, lookX, lookZ, kind, from, to)
		local at, eye = Config.CityPoint(b, x, y, z), Config.CityPoint(b, lookX, y, lookZ)
		add(job, {}, { Fixed = CFrame.lookAt(at, eye), Kind = kind, Still = true, From = from, To = to })
	end
	local S = 2.05 -- du centre de la table au tabouret
	guest("Épéiste du Mont Hua", inn, -8 - S, 1.05, -7 + S, -8, -7, "Assis", 11, 2)
	guest("Moine buveur", inn, -8 + S, 1.05, -7 + S, -8, -7, "Assis", 9, 4)
	guest("Mendiant errant", inn, -8 - S, 1.05, -7 - S, -8, -7, "Assis", 16, 3)
	guest("Sabreur des Peng", inn, 8.4 - S, 1.05, -7 + S, 8.4, -7, "Assis", 12, 1)
	guest("Lancière sans maître", inn, 8.4 + S, 1.05, -7 - S, 8.4, -7, "Assis", 17, 4)
	guest("Vagabond au chapeau", inn, 8.4 + S, 1.05, -7 + S, 8.4, -7, "Assis", 20, 5)
	guest("Chanteuse", inn, 6.2, 1.75, 0.7, 6.2, -20, "Chante", 16, 3)
	guest("Joueuse de cithare", inn, 8.9, 1.75, 4.6, 8.9, -20, "Cithare", 10, 3)
	for i, g in ipairs({ { "Taoïste de Wudang", 1, 1, 7, 23 }, { "Jeune maître Namgung", -1, -1, 10, 24 }, { "Dame de la famille Tang", -1, 1, 13, 1 } }) do
		local x, z = i == 1 and -8.6 or 8.6, -7
		guest(g[1], tea, x + g[2] * S, 1.05, z + g[3] * S, x, z, "Assis", g[4], g[5] % 24)
	end
	-- Les veilleurs de nuit font le tour de la ville, lanterne à la main
	for i = 0, 2 do
		add("Veilleur de nuit", {}, { Loop = loop({ v(13, 235), v(13, 34), v(34, 13), v(235, 13), v(235, 42), v(8, 42), v(-8, 42), v(-235, 42), v(-235, 13), v(-34, 13), v(-13, 34), v(-13, 235) }), Start = i * 700, From = 20, To = 5.5 })
	end
end
-- Les paroles des maisons ajoutées ensuite : deux de disciples, puis garde, ancien, maître
for id, l in pairs({
	Wudang = { "Le cercle n'a pas de premier pas.", "J'ai repoussé un bœuf. Enfin, il est parti.", "Respire, puis entre.", "Le Taiji se lit avec les pieds.", "Pousse-moi. Doucement. Voilà, tu es par terre." },
	Kunlun = { "Mes sourcils ont gelé pendant la leçon.", "L'épée du fondateur ? Tout le monde a essayé.", "Ferme la porte, le vent est de l'autre côté.", "Ici, on compte les hivers, pas les ennemis.", "Tu es monté jusqu'ici à pied. C'est déjà une technique." },
	Emei = { "Une aiguille, un point, une excuse.", "Les hommes attendent en bas. Toi, on t'a laissé passer.", "Tes mains, bien en vue.", "Le lotus sort de la boue. Toi aussi, peut-être.", "Je ne frappe qu'une fois. C'est par politesse." },
	Kongtong = { "Sept blessures : la septième, c'est la tienne.", "J'ai cassé le poteau. Et ma main.", "Montre tes poings avant tes papiers.", "Le corps se souvient de tout ce qu'on lui fait.", "Ce poing abîme celui qui le lance. Regarde-moi bien." },
	Qingcheng = { "Tu l'as vue bouger ? Trop tard.", "La cascade couvre le bruit des lames. Pratique.", "Marche sur le chemin, pas sur la mousse.", "Un pin met cent ans à pousser droit.", "Parle vite. J'ai déjà fini." },
	Zhongnan = { "Coup mille deux cent quatre. Mille deux cent cinq…", "Le Mont Hua a des fleurs. Nous, on a des résultats.", "Tu as deux minutes de retard.", "La règle mesure aussi les hommes.", "Refais-le. Mieux." },
	Mendiants = { "Une pièce ? Une brioche ? Un secret ?", "Je sais ce que tu as mangé ce matin.", "La porte est ouverte. Il n'y a pas de porte.", "Le chef dort. Ou il t'écoute. Souvent les deux.", "Partage ta gourde et je te dirai qui te cherche." },
	ForetVerte = { "Péage. Pour l'entretien de la forêt.", "Ce coffre ? On l'a trouvé. Dans une caravane.", "Ta bourse a l'air lourde. On peut t'aider.", "J'ai connu trois rois. Un seul savait compter.", "Ma montagne, ma route, mes règles." },
	CoursDeau = { "Le fleuve monte quand l'amirale se fâche.", "Tu sais nager ? Non ? Alors paie.", "Accoste sans geste brusque.", "Il y a plus d'or au fond du lac que dans ta ville.", "L'eau garde tout. Même les noms." },
	HallMort = { "…", "Ne lis pas les tablettes. Tu pourrais te reconnaître.", "Tu n'es jamais venu.", "On ne tue personne. On exécute des commandes.", "Il reste de la place sur la troisième rangée." },
	Sang = { "La rivière n'est pas rouge à cause de l'argile.", "Il a soif. Il a toujours soif.", "Entre. Le bassin est tiède.", "Autrefois, j'avais deux cents ans.", "Ton cœur bat fort. Je l'entends d'ici." },
	Glace = { "Même le vent gèle, ici.", "Ne touche pas le mur avec la langue. On te l'aura dit.", "Le lac tient. En général.", "La reine n'a pas souri depuis onze hivers.", "Tu trembles. De froid, j'espère." },
	Bete = { "Ne cours pas. Surtout, ne cours pas.", "Il a l'air méchant, mais il l'est.", "Les cages, c'est pour les visiteurs.", "Le tigre choisit son maître. Il choisit aussi son repas.", "Mes bêtes t'aiment bien. C'est mauvais signe." },
	Soleil = { "Le sable brûle encore la nuit.", "Neuf soleils se sont levés. J'ai raté le huitième.", "Le désert t'a laissé passer. Pas moi, pas encore.", "La flamme purifie. Et cuit très bien le mouton.", "Midi est mon heure. Quelle est la tienne ?" },
	Potala = { "Om mani padme hum.", "Mille marches. J'en ai compté mille et une.", "Tourne les moulins dans le bon sens.", "Dans une autre vie, tu étais plus ponctuel.", "Frappe la montagne : elle ne t'en voudra pas." },
	Hao = { "Tu cherches quelqu'un ? Tout le monde cherche quelqu'un.", "Les dés ne sont pas pipés. Enfin, pas ceux-là.", "Tu n'as vu personne. Et personne ne t'a vu.", "J'ai servi le thé à trois patriarches. Ils parlent beaucoup.", "Je connais ton vrai nom. Assieds-toi." },
}) do
	LINES["Disciple " .. id], LINES["Garde " .. id], LINES["Ancien " .. id], LINES["Maître " .. id] = { l[1], l[2] }, { l[3] }, { l[4] }, { l[5] }
end
-- La voix de chaque maison. Dit : ce qu'on entend en passant ; Salut : à un inconnu ; Nous : à l'un des leurs ; Chef : à leur chef ; Cri : au combat
Folk.Voice = {
	Shaolin = { Dit = { "Amitabha… Balaie d'abord devant ton cœur.", "La colère est un seau percé. Pose-le.", "Je n'ai pas gagné. Il a cessé d'avoir envie de se battre." }, Salut = "Amitabha. Sois le bienvenu, voyageur.", Nous = "Amitabha, frère. As-tu mangé ? As-tu respiré ?", Chef = "Amitabha. Nous suivons tes pas, humblement.", Cri = { "Amitabha… pardonne-moi.", "Que ce coup soit le dernier." } },
	Wudang = { Dit = { "L'eau contourne la pierre, et c'est la pierre qui s'use.", "Agir sans forcer : tout est là, et c'est très long.", "Le plein naît du vide. Mon bol aussi, j'espère." }, Salut = "La Voie t'a mené ici. Elle sait sûrement pourquoi.", Nous = "Laisse tomber les épaules, frère. Le Dao s'occupe du reste.", Chef = "Le ciel est haut, et tu es calme. Nous t'écoutons.", Cri = { "Le doux vainc le dur !", "Ton élan me suffit." } },
	MontHua = { Dit = { "La neige tombe, le prunier fleurit. Lequel des deux a froid ?", "Une épée du Mont Hua laisse un parfum, jamais une cicatrice laide.", "Qu'on nous ait oubliés, soit. On nous verra refleurir." }, Salut = "Lève les yeux : tu marches sous les pruniers du Mont Hua.", Nous = "Tiens ton épée comme une branche en fleur. Fièrement.", Chef = "Tant que tu es là, la montagne ne connaîtra pas l'hiver.", Cri = { "Regarde fleurir ma lame !", "Un pétale suffit pour toi !" } },
	Peng = { Dit = { "Tu appelles ça un sabre ? Chez nous, on coupe le pain avec.", "Un Peng ne recule pas. Il prend son élan.", "J'ai battu trois hommes ce matin. Avant de me lever." }, Salut = "Tu es devant les Peng. Baisse les yeux, ou lève un sabre.", Nous = "Marche au milieu de la route. Que les autres s'écartent.", Chef = "Ordonne, chef ! Quel mur on abat ?", Cri = { "À genoux devant les Peng !", "Un seul coup, et c'est déjà trop pour toi !" } },
	Namgung = { Dit = { "Un Namgung ne se vante pas. On le fait pour lui.", "Notre épée est droite. Nos avis aussi.", "Le ciel est immense. Il nous appartient un peu." }, Salut = "Tu entres chez les Namgung. Tiens-toi en conséquence.", Nous = "Tenue impeccable, garde haute. C'est bien.", Chef = "Patriarche. La maison est à tes ordres.", Cri = { "Au nom des Namgung !", "Ta garde est une insulte." } },
	Tang = { Dit = { "Souris. Ça détend les muscles, et le poison circule mieux.", "Le thé est sans danger. La tasse, moins.", "Un Tang rend tout : les bienfaits au double, les offenses au centuple." }, Salut = "Bienvenue. Ne touche à rien, et ça se passera très bien.", Nous = "L'antidote est dans la manche gauche. Toujours la gauche.", Chef = "Tes ennemis dînent ce soir. On assaisonne ?", Cri = { "Tu as déjà été piqué.", "Compte jusqu'à trois." } },
	Murong = { Dit = { "Ce que tu donnes au lac, le lac te le rend.", "Je connais ta technique. Depuis une minute.", "Un reflet ne se fatigue jamais." }, Salut = "Montre-moi un geste. Je te dirai qui tu es.", Nous = "Reste lisse comme l'eau. Laisse-les se voir en toi.", Chef = "Seigneur, le lac est calme. Il n'attend qu'un signe.", Cri = { "Je te rends la pareille !", "Joli coup. À moi." } },
	Zhuge = { Dit = { "J'ai perdu cette partie exprès. Tu comprendras jeudi.", "Un plan simple a trois issues. J'en utilise la quatrième.", "Compte tes pas. Moi, je les ai déjà comptés." }, Salut = "Tu arrives avec onze minutes d'avance sur mon calcul.", Nous = "Réfléchis d'abord, dégaine ensuite. Ou ne dégaine pas.", Chef = "Stratège, les pièces sont en place.", Cri = { "Exactement là où je te voulais.", "Porte de l'effroi, ouvre-toi !" } },
	Culte = { Dit = { "La Flamme Sacrée brûle, et je ne crains plus la nuit.", "Le Démon Céleste a parlé. Le monde n'a plus qu'à obéir.", "Mille ans de vie au Démon Céleste !", "Ce que le feu prend, il le purifie." }, Salut = "Incline-toi devant la Flamme Sacrée, étranger. Elle te regarde.", Nous = "Que la Flamme te consume, frère, et te laisse plus fort !", Chef = "Démon Céleste ! Nos vies sont des étincelles pour ta gloire !", Cri = { "Pour la Flamme Sacrée !", "Le Démon Céleste te réclame !", "Brûle, incroyant !" } },
	Kunlun = { Dit = { "Là-haut, on parle peu. Les mots gèlent.", "Le vent a emporté mon chapeau. Il en avait plus besoin.", "Un dragon dort sous la neige. Marche doucement." }, Salut = "Tu as monté tout ça ? Assieds-toi près du feu.", Nous = "Couvre-toi, et garde ta lame plus froide que tes mains.", Chef = "Maître, la montagne t'écoute. Même le vent s'est tu.", Cri = { "Que la tempête t'emporte !", "Sens le vent des sommets !" } },
	Emei = { Dit = { "La douceur est une lame qu'on ne voit pas venir.", "Une sœur ne frappe jamais en colère. Elle attend demain.", "Neuf pétales, neuf raisons de se taire." }, Salut = "Parle doucement. Les lotus dorment encore.", Nous = "Ma sœur, mon frère, garde le cœur clair et l'aiguille droite.", Chef = "Abbesse ou non, c'est ta voix que nous suivons.", Cri = { "Pardonne cette aiguille.", "Le lotus s'ouvre !" } },
	Kongtong = { Dit = { "Ça fait mal ? Bien. Ça marche.", "Mes os ont cassé sept fois. Ils ont compris.", "Le poteau a abandonné le premier." }, Salut = "Serre-moi la main. Fort. Plus fort.", Nous = "Tape. Encore. La douleur finit par s'ennuyer.", Chef = "Montre-nous le poing, chef, et on suit.", Cri = { "Première blessure !", "Encaisse !" } },
	Qingcheng = { Dit = { "Chut. Le pin écoute.", "Vite, bien, et sans témoin.", "Trois souffles pour venir, un seul pour frapper." }, Salut = "Tu fais beaucoup de bruit pour un seul homme.", Nous = "Pieds légers, langue courte. Tu apprends.", Chef = "Tout est prêt. C'était prêt hier.", Cri = { "Trop lent.", "C'est déjà fini." } },
	Zhongnan = { Dit = { "La règle numéro douze : on ne discute pas la règle numéro onze.", "Le talent dort. La discipline se lève à quatre heures.", "Deux mille neuf cents. Il en reste cent." }, Salut = "Nom, motif de la visite, heure de départ.", Nous = "Ton salut était penché. Recommence.", Chef = "À vos ordres. Les rangs sont droits.", Cri = { "Comme à l'exercice !", "Position. Frappe." } },
	Mendiants = { Dit = { "Un bol vide pèse moins lourd à porter.", "Le riche a peur du voleur. Moi, le voleur m'offre à boire.", "On est mille dans cette ville. Tu en as vu trois." }, Salut = "Salut l'ami ! T'aurais pas une cuisse de poulet ?", Nous = "Viens, frère, il reste une gorgée. Une petite.", Chef = "Eh, chef ! On t'a gardé la meilleure marche pour dormir.", Cri = { "Prends ça, et garde la monnaie !", "Même les chiens frappent mieux !" } },
	ForetVerte = { Dit = { "La forêt est à tout le monde. Le chemin est à nous.", "On ne vole pas. On allège.", "Le dernier marchand a chanté pour passer. Il chantait mal." }, Salut = "Halte ! La bourse, ou une bonne histoire.", Nous = "T'as mangé, t'as bu ? Alors au boulot.", Chef = "Hé, le chef est là ! Rangez les dés !", Cri = { "Ta bourse ou tes dents !", "Sortez les haches !" } },
	CoursDeau = { Dit = { "La terre ferme, ça bouge pas assez. Je m'y sens mal.", "Vent d'est, bonne prise. Vent d'ouest, on dort.", "Le fleuve donne, le fleuve reprend. Nous, on prend." }, Salut = "Monte à bord, mais compte tes doigts en sortant.", Nous = "Tiens la barre, matelot, et l'œil sur l'horizon.", Chef = "Capitaine sur le pont !", Cri = { "Par le fond !", "À l'abordage !" } },
	HallMort = { Dit = { "Ton nom s'écrit avec combien de traits ?", "Le silence est payé d'avance.", "La lampe du fond s'est éteinte. Quelqu'un est rentré." }, Salut = "…Tu n'es pas sur la liste. Pas aujourd'hui.", Nous = "Pas de nom. Pas de bruit. Pas de trace.", Chef = "Désigne. C'est tout.", Cri = { "Contrat accepté.", "Ton nom s'efface." } },
	Sang = { Dit = { "Tu es pâle. Quel gâchis.", "Le rouge ne part pas. On a cessé d'essayer.", "Une coupe pour la vie, une coupe pour la mienne." }, Salut = "Entre, entre… Tu as l'air en si bonne santé.", Nous = "Bois. La nuit sera longue, et la soif aussi.", Chef = "Seigneur, la coupe est pleine. Elle t'attend.", Cri = { "J'ai soif !", "Chaque goutte compte !" } },
	Glace = { Dit = { "La chaleur est une faiblesse passagère.", "Quand elle parle, il neige. Alors elle parle peu.", "Une larme, ici, ça tombe et ça se brise." }, Salut = "Ne reste pas immobile. On te prendrait pour une statue.", Nous = "Garde le cœur froid, et les mains plus encore.", Chef = "Majesté. L'hiver s'incline.", Cri = { "Gèle.", "L'hiver n'attend pas." } },
	Bete = { Dit = { "Grrr… Pardon. L'habitude.", "Ne le caresse pas là. Ni là. Ni ailleurs.", "La forêt mange les bavards en premier." }, Salut = "Toi sentir la ville. Les bêtes pas aimer la ville.", Nous = "La meute mange ensemble. Viens.", Chef = "Le plus fort marche devant. Toi, marche.", Cri = { "La meute a faim !", "Cours, petite proie !" } },
	Soleil = { Dit = { "L'ombre est pour les coupables et les chameaux.", "Bénis soient midi, le pain chaud et les longues lames.", "Le soleil voit tout. Moi, je plisse un peu les yeux." }, Salut = "Que midi t'éclaire, étranger. Il y a de l'eau, à l'ombre.", Nous = "Lève la tête, enfant du soleil. Brille.", Chef = "Le soleil se lève où tu regardes, prince !", Cri = { "Par le feu de midi !", "Brûle à la lumière !" } },
	Potala = { Dit = { "Om… La roue tourne, et toi avec.", "Dans ta dernière vie, tu étais un yak patient.", "Le vajra frappe une fois. Le silence frappe toujours." }, Salut = "Om mani padme hum. Repose tes jambes, tu as beaucoup marché.", Nous = "Fais tourner la roue, frère. Le reste suivra.", Chef = "Vénérable, les cloches sonnent pour toi.", Cri = { "Om !", "Que la roue t'emporte !" } },
	Hao = { Dit = { "Psst. T'as rien entendu, hein ? Parfait. Ça fera deux pièces.", "Le gros, là-bas ? Trois dettes, deux femmes, zéro chance.", "Un tuyau, ça se refile de la main à la main. Jamais tout haut.", "Fais gaffe à la ruelle. Y a du guet." }, Salut = "T'es paumé, l'ami ? Ou tu cherches quéqu'un ? Baisse d'un ton.", Nous = "Ça roule, cousin ? Garde les oreilles ouvertes.", Chef = "Patron. Tout est calme, et tout est noté.", Cri = { "Rien de perso, l'ami.", "T'aurais dû regarder tes poches !" } },
}
for id, v in pairs(Folk.Voice) do
	for _, job in ipairs({ "Disciple ", "Garde ", "Ancien " }) do
		local l = LINES[job .. id]
		if l then for _, text in ipairs(v.Dit) do table.insert(l, text) end end
	end
end
-- Ce qu'un membre d'une maison dit à ce joueur-là. side : sa faction, avec son rang
function Folk.Address(id, side)
	local v = Folk.Voice[id]
	return v and (side and side.Id == id and (side.Rank == 5 and v.Chef or v.Nous) or v.Salut)
end
-- Un point d'un grand domaine, le regard vers l'entrée (ou tourné de turn degrés)
local frames = {}
for _, d in ipairs(Config.Domains) do frames[d.Id] = Config.DomainFrame(d) end
local function spot(id, x, y, z, turn) return frames[id] * CFrame.new(x, y + 0.03, z) * CFrame.Angles(0, math.rad(turn or 0), 0) end
-- Une vie : suite d'arrêts et de marches qui revient à son point de départ
local function life(stops, dwell)
	local steps, at = {}, 0
	for i, s in ipairs(stops) do
		local stay = dwell(i)
		table.insert(steps, { At = at, CF = s.CF, Act = s.Act, In = s.In })
		at += stay
		local route = measure(s.Way)
		table.insert(steps, { At = at, Route = route })
		at += route.Length / 6
	end
	return { Steps = steps, Total = at }
end
do
	-- Ce qu'on fait dehors et dedans dans chaque maison ; Load : ce qu'on y porte
	local OUT, IN = { "Poteau", "Danse", "Balaye", "Regarde", "Lit", "Affute", "Tir", "Pompes" }, { "Lit", "Mange", "Peint", "Zen", "Affute" }
	local HABITS = {
		Shaolin = { { "Poteau", "Equilibre", "Pompes", "Balaye", "Danse", "Salue", "Tambour" }, { "Prie", "Lit", "Mange", "Zen" }, "Seaux" }, MontHua = { { "Danse", "Equilibre", "Boit", "Balaye", "Peint", "Regarde", "Affute" }, { "Peint", "Mange", "Lit", "Zen" }, "Seaux" },
		Peng = { { "Pompes", "Poteau", "Affute", "Boit", "Tambour", "Crie", "Mange" }, { "Mange", "Affute", "Boit" }, "Caisse" }, Namgung = { { "Danse", "Salue", "Tir", "Lit", "Affute", "Regarde" }, { "Peint", "Lit", "Prie", "Affute" }, "Livres" },
		Tang = { { "Champ", "Cuisine", "Tir", "Balaye", "Regarde", "Danse" }, { "Cuisine", "Lit", "Peint", "Mange" }, "Caisse" }, Murong = { { "Danse", "Equilibre", "Salue", "Peint", "Jeu", "Balaye" }, { "Lit", "Peint", "Zen" }, "Livres" },
		Zhuge = { { "Jeu", "Peint", "Lit", "Danse", "Regarde", "Balaye" }, { "Peint", "Lit", "Jeu" }, "Livres" }, Culte = { { "Prie", "Affute", "Pompes", "Poteau", "Crie", "Tambour", "Danse" }, { "Prie", "Zen", "Affute" }, "Caisse" },
		Wudang = { { "Danse", "Danse", "Equilibre", "Balaye", "Zen", "Jeu" }, { "Zen", "Prie", "Lit", "Peint" }, "Seaux" }, Kunlun = { { "Danse", "Balaye", "Equilibre", "Poteau", "Affute", "Boit" }, { "Mange", "Zen", "Lit" }, "Seaux" },
		Emei = { { "Danse", "Tir", "Champ", "Lit", "Balaye", "Salue" }, { "Prie", "Lit", "Peint", "Zen" }, "Seaux" }, Kongtong = { { "Poteau", "Poteau", "Pompes", "Equilibre", "Crie", "Boit" }, { "Mange", "Zen", "Boit" }, "Seaux" },
		Qingcheng = { { "Danse", "Champ", "Lit", "Boit", "Balaye", "Tir" }, { "Lit", "Mange", "Peint" }, "Seaux" }, Zhongnan = { { "Danse", "Salue", "Tir", "Lit", "Pompes", "Balaye" }, { "Lit", "Peint", "Zen" }, "Livres" },
		Mendiants = { { "Mendie", "Adosse", "Boit", "Mange", "Jeu", "Danse", "Cuisine", "Applaudit" }, { "Mange", "Adosse", "Boit" }, "Caisse" }, ForetVerte = { { "Boit", "Affute", "Mange", "Crie", "Poteau", "Jeu", "Tir" }, { "Mange", "Boit", "Jeu" }, "Caisse" },
		CoursDeau = { { "Affute", "Boit", "Balaye", "Jeu", "Tir", "Regarde", "Cuisine" }, { "Mange", "Peint", "Boit" }, "Caisse" }, HallMort = { { "Zen", "Affute", "Tir", "Prie", "Regarde", "Danse" }, { "Prie", "Affute", "Peint" }, "Caisse" },
		Sang = { { "Prie", "Danse", "Affute", "Zen", "Poteau", "Regarde" }, { "Prie", "Boit", "Zen" }, "Seaux" }, Glace = { { "Danse", "Balaye", "Zen", "Tir", "Regarde", "Equilibre" }, { "Lit", "Zen", "Peint" }, "Livres" },
		Bete = { { "Cuisine", "Danse", "Tambour", "Pompes", "Mange", "Crie", "Tir" }, { "Mange", "Affute", "Boit" }, "Caisse" }, Soleil = { { "Prie", "Danse", "Tir", "Boit", "Tambour", "Cuisine" }, { "Prie", "Mange", "Lit" }, "Seaux" },
		Potala = { { "Prie", "Balaye", "Lit", "Tambour", "Zen", "Salue" }, { "Prie", "Zen", "Lit", "Mange" }, "Livres" },
		Hao = { { "Jeu", "Boit", "Adosse", "Danse", "Regarde", "Mange", "Applaudit", "Cuisine" }, { "Boit", "Jeu", "Peint", "Mange" }, "Caisse" },
	}
	for _, d in ipairs(Config.Domains) do
		local L, H = Lieux[d.Id], HABITS[d.Id] or { OUT, IN, "Caisse" }
		local first = #list + 1
		local function one(job, plan, extra)
			add(job .. " " .. d.Id, extra or {}, plan)
			return list[#list]
		end
		-- Le dortoir : on y monte le soir par l'escalier, on en redescend à l'aube
		local beds, way = L.B or {}, {}
		for x, y, z in string.gmatch(L.R or "", "(%-?[%d%.]+),(%-?[%d%.]+),(%-?[%d%.]+)") do table.insert(way, spot(d.Id, tonumber(x), tonumber(y), tonumber(z)).Position) end
		local function sleep(n, from, down, up)
			local b = beds[n]
			if not b or #way == 0 then return nil end
			local bed = spot(d.Id, b[1], b[2], b[3], b[4])
			local foot = (bed * CFrame.new(0, 0, -2.4)).Position
			local last = way[#way]
			local path = { from }
			for _, q in ipairs(way) do table.insert(path, q) end
			-- L'allée d'abord, puis tout droit vers le lit
			local along_ = (bed * CFrame.new(1, 0, 0)).Position - bed.Position
			table.insert(path, Vector3.new(last.X, last.Y, last.Z) + along_ * ((foot.X - last.X) * along_.X + (foot.Z - last.Z) * along_.Z))
			table.insert(path, Vector3.new(foot.X, last.Y, foot.Z))
			return { Route = measure(path), Bed = bed, Down = Config.DaySecond(down), Up = Config.DaySecond(up) }
		end
		-- L'exercice, mené par un ancien qui crie les temps
		if L.D then
			local x, y, z = L.D[1], L.D[2], L.D[3]
			for i = 0, 11 do
				local at = spot(d.Id, x - 10.5 + i % 4 * 7, y, z - 2 + math.floor(i / 4) * 5)
				one("Disciple", { Fixed = at, Drill = true, From = 6, To = d.Id == "Culte" and 23 or 20, Night = "Zen", Sleep = sleep(i + 1, at.Position, (d.Id == "Culte" and 23.2 or 20.4) + i * 0.07, 28.6 + i * 0.05) }, { Acts = { "Dort" } })
			end
			one("Ancien", { Fixed = spot(d.Id, x, y, z - 8.5, 180), Still = true, Cycle = { "Crie", "Regarde", "Exercice" }, Night = "Zen" })
		end
		-- Les duels d'entraînement et leurs spectateurs
		for n, s in ipairs(L.S) do
			local turn = n * 50
			local mid = spot(d.Id, s[1], s[2], s[3], turn)
			local phase = roll(100) / 10
			for k = 0, 1 do
				local w = one("Disciple", { Fixed = mid * CFrame.Angles(0, k * math.pi, 0) * CFrame.new(0, 0, 2.7), Still = true, Kind = "Duel", From = 5.5, To = 21.5, Night = "Zen" }, { Side = k, Acts = { "Duel" } })
				w.Phase = phase
			end
			for k = 0, n % 2 do
				local at = mid * CFrame.Angles(0, 1.1 + k * 2.2, 0) * CFrame.new(0, 0, -6.6)
				one("Disciple", { Fixed = CFrame.lookAt(at.Position, Vector3.new(mid.Position.X, at.Position.Y, mid.Position.Z)), Still = true, Cycle = k == 0 and { "Applaudit", "Regarde", "Regarde", "Crie" } or { "Regarde", "Applaudit", "Parle" }, Night = "Boit" }, { Acts = { "Boit" } })
			end
		end
		-- Deux anciens au jeu de go, les autres à leurs livres
		for n, e in ipairs(L.E) do
			local cf = spot(d.Id, e[1], e[2], e[3], e[4])
			if n == 1 then
				one("Ancien", { Fixed = cf, Still = true, Kind = "Jeu", Night = "Zen" }, { Acts = { "Jeu" } })
				one("Ancien", { Fixed = cf * CFrame.new(0, 0, -4.4) * CFrame.Angles(0, math.pi, 0), Still = true, Kind = "Jeu", Night = "Zen" })
			else
				one("Ancien", { Fixed = cf, Still = n % 2 == 0, Cycle = n % 2 == 0 and { "Peint", "Peint", "Lit" } or { "Lit", "Regarde", "Parle", "Boit" }, Night = "Zen" }, { Acts = { "Peint", "Lit", "Boit" } })
			end
		end
		-- Ceux qui ont veillé dorment encore en plein jour
		for n = #beds, math.max(13, #beds - 2), -1 do
			local b = beds[n]
			one("Disciple", { Fixed = spot(d.Id, b[1], b[2], b[3], b[4]), Still = true, Kind = "Dort" }, { Acts = { "Dort" } })
		end
		-- La garde à la porte
		for _, s in ipairs({ -1, 1 }) do one("Garde", { Fixed = spot(d.Id, s * 7.4, d.Id == "CoursDeau" and 3.1 or 0, -d.Front - (d.Id == "CoursDeau" and -4 or 9)), Cycle = { "Repos", "Repos", "Regarde" } }) end
		-- Les tournées : chacun va d'une occupation à l'autre
		for n, text in ipairs(L.T) do
			local points = {}
			for x, y, z, place, turn in string.gmatch(text, "(%-?[%d%.]+),(%-?[%d%.]+),(%-?[%d%.]+)(%a?)(%d*)") do
				table.insert(points, { spot(d.Id, tonumber(x), tonumber(y), tonumber(z), tonumber(turn) or 0), place })
			end
			local people = n <= 2 and 3 or 2
			for k = 0, people - 1 do
				local guard = k == 2
				local stops, acts = {}, {}
				for i, p in ipairs(points) do
					if p[2] ~= "" then
						local pool = p[2] == "i" and H[2] or H[1]
						local act = guard and "Regarde" or pool[(roll(#pool) + i + k) % #pool + 1]
						table.insert(stops, { CF = p[1], Act = act, In = p[2] == "i", Way = { p[1].Position } })
						table.insert(acts, act)
					else
						table.insert(stops[#stops].Way, p[1].Position)
					end
				end
				for i, s in ipairs(stops) do table.insert(s.Way, stops[i % #stops + 1].CF.Position) end
				local tour = life(stops, function(i) return guard and 7 or 24 + (i * 17 + n * 11 + k * 5) % 27 end)
				local load = not guard and k == 1 and n % 2 == 0 and H[3] or nil
				if load then table.insert(acts, load) end
				one(guard and "Garde" or n == 4 and k == 0 and "Ancien" or "Disciple", { Tour = tour, Start = tour.Total * k / people + n * 37 }, { Acts = acts, Load = load, Scale = not guard and k == 1 and n % 4 == 1 and 0.74 or nil })
			end
		end
		-- Le chef et l'objet de sa maison
		local m = one("Maître", L.M[4] and { Fixed = spot(d.Id, L.M[1], L.M[2], L.M[3], L.M[4]), Still = true, Kind = "Assis" } or { Fixed = spot(d.Id, L.M[1], L.M[2], L.M[3]), Cycle = { "Repos", "Parle", "Repos" } }, { Master = true })
		m.Name = string.gsub(string.gsub(string.gsub(Config.Arts[d.Id].Master, "^Abbé ", ""), "^Maître ", ""), "^Chef ", "")
		for i = first, #list do list[i].House = d.Id end
	end
	-- Les hameaux : on y cuisine, on y bêche, les enfants courent autour du puits
	for n, s in ipairs(Config.Spots) do
		if s.Kind == "Corps" then
			local F = Config.SpotFrame(s)
			local function face(x, z, tx, tz) return CFrame.lookAt((F * CFrame.new(x, 0.35, z)).Position, (F * CFrame.new(tx, 0.35, tz)).Position) end
			for i = 0, 3 do add("Disciple", { Acts = { "Repos" }, Free = true }, { Fixed = face(8 + i * 9, -21 + i % 2 * 14, 8 + i * 9, 0), Drill = true, From = 6, To = 21, Night = "Boit" }) end
			add("Ancien", { Acts = { "Parle", "Regarde", "Crie" }, Free = true }, { Fixed = face(-4, 2, 12, -10), Still = true, Cycle = { "Regarde", "Crie", "Regarde", "Parle" }, Night = "Boit" })
			add("Habitant", { Acts = { "Balaye" }, Free = true }, { Fixed = face(-14, 16, 0, 0), Kind = "Balaye", Still = true, Night = "Adosse" })
		elseif s.Kind == "Hameau" then
			local function at(x, z) return Vector3.new(P.X + s.X + x, s.Y + 0.2, s.Z + z) end
			local KINDS = { "Cuisine", "Boit", "Parle", "Jeu", "Affute", "Balaye", "Mange", "Parle", "Lit" }
			for i = 0, 8 do
				local a = i * 0.7 + 0.3
				local p = at(math.cos(a) * (11 + i % 3 * 2), math.sin(a) * 10 - 2)
				add(i % 2 == 0 and "Paysan" or "Habitant", { Acts = { KINDS[i + 1] }, Free = true }, { Fixed = CFrame.lookAt(p, i % 2 == 0 and at(0, 0) or p + (p - at(0, 0))), Kind = KINDS[i + 1], Still = true, Night = i % 2 == 0 and "Adosse" or "Boit" })
			end
			local ring = {}
			for i = 0, 11 do local a = i / 12 * math.pi * 2 table.insert(ring, at(math.cos(a) * 33, math.sin(a) * 33)) end
			local round = loop(ring)
			for i = 0, 5 do add(i < 3 and "Enfant" or i == 3 and "Paysan" or "Habitant", { Acts = i == 3 and { "Seaux" } or nil, Load = i == 3 and "Seaux" or nil, Scale = i < 3 and 0.66 or nil, Free = true }, { Loop = round, Start = i < 3 and i * 7 or i * 55 + n, Fast = i < 3 and 2.1 or nil }) end
		end
	end
	-- Voyageurs, pèlerins et caravanes sur toutes les routes, à flanc de montagne et sur les ponts
	for n, line in ipairs(Config.Paths) do
		local points = {}
		for i = 2, #line do
			local a, b = line[math.max(2, i - 1)], line[math.min(#line, i + 1)]
			local dir = Vector3.new(b[1] - a[1], 0, b[2] - a[2]).Unit
			local side = math.min(2.6, line[1] / 2 - 1.5)
			table.insert(points, Vector3.new(P.X + line[i][1] - dir.Z * side, line[i][3] + 0.34, line[i][2] + dir.X * side))
		end
		local back = table.clone(points)
		for i = #points - 1, 1, -1 do table.insert(back, points[i]) end
		local route = measure(back)
		local count = math.clamp(math.floor(route.Length / 420), 2, 7)
		for k = 0, count - 1 do
			local cart = k == 1 and n % 2 == 0
			add(cart and "Marchand" or k % 3 == 2 and "Paysan" or "Voyageur", { Cart = cart or nil, Load = not cart and k % 3 == 2 and "Caisse" or nil, Acts = k % 3 == 2 and { "Caisse" } or nil, Free = true }, { Loop = route, Start = n * 170 + route.Length * k / count })
		end
	end
	-- Luoyang : la rue vit aussi. Porteurs, enfants qui courent, bateleur et son public
	for side = -1, 1, 2 do
		for q = -1, 1, 2 do
			local street = loop({ v(side * 7, q * 40), v(side * 7, q * (q < 0 and 196 or 244)), v(side * 11, q * (q < 0 and 196 or 244)), v(side * 11, q * 40) })
			local cross = loop({ v(q * 40, side * 7), v(q * 244, side * 7), v(q * 244, side * 11), v(q * 40, side * 11) })
			for k = 0, 2 do
				local load = k == 1 and (side == q and "Seaux" or "Caisse") or nil
				add(k == 2 and "Enfant" or "Habitant", { Load = load, Acts = load and { load } or nil, Scale = k == 2 and 0.66 or nil }, { Loop = street, Start = k * 130 + side * 20, Fast = k == 2 and 2 or nil })
				add(k == 0 and "Voyageur" or "Habitant", { Load = k == 1 and "Livres" or nil, Acts = k == 1 and { "Livres" } or nil }, { Loop = cross, Start = k * 140 + q * 30 })
			end
		end
	end
end
-- Qui passe ses heures libres sur la place ne reste pas les bras ballants
do
	local FREE = { "Parle", "Mange", "Applaudit", "Boit", "Lit", "Regarde", "Jeu", "Parle" }
	for i, w in ipairs(list) do
		if w.Plan.Day and w.Job == "Paysan" then w.Extra.Acts = { "Champ" } end
		if w.Plan.Day and w.Job ~= "Paysan" then
			local a, b = FREE[i % #FREE + 1], FREE[(i * 3 + 2) % #FREE + 1]
			w.Extra.Acts = { a, b, "Balaye", "Caisse" }
			w.Plan.Day[2].Act, w.Plan.Day[4].Act = a, b
			if w.Job == "Habitant" and i % 2 == 0 then w.Plan.Day[1].Act, w.Plan.Day[3].Act = "Balaye", "Parle" end
			if i % 5 == 0 then w.Extra.Load = "Caisse" end
		end
	end
	-- Les oreilles de la ville : la Secte Hao à la maison de thé, un mendiant près de la porte sud
	do
		local tea = Config.City[8]
		local cf = CFrame.lookAt(Config.CityPoint(tea, 10.65, 1.05, 4.65), Config.CityPoint(tea, 8.6, 1.05, 2.6))
		add("Dame aux éventails", { Net = "Hao" }, { Fixed = cf, Kind = "Assis", Still = true })
		-- Et chez eux, dans la rue des lanternes : le même réseau, à la source
		add("Courtier en secrets", { Net = "Hao", Second = true }, { Fixed = spot("Hao", 24, 0.12, -112), Cycle = { "Regarde", "Repos", "Regarde" }, Still = true })
		local p = Config.Plains + Vector3.new(17, 0.3, 236)
		add("Mendiant aux neuf nœuds", { Net = "Mendiants" }, { Fixed = CFrame.lookAt(p, p - Vector3.new(10, 0, 0)), Kind = "Mendie", Still = true })
	end
	-- Culte : huit fidèles à genoux autour du brasier sacré, le devant reste libre pour qui vient prier, jour et nuit
	for i = 0, 7 do
		local a = (i - 3.5) * 0.62
		local at, fire = spot("Culte", math.sin(a) * 21, 44.24, 116 + math.cos(a) * 21).Position, spot("Culte", 0, 44.24, 116).Position
		add("Disciple Culte", { Acts = { "Prie" } }, { Fixed = CFrame.lookAt(at, fire), Kind = "Prie", Still = true })
		list[#list].House = "Culte"
	end
	-- Près de quelques grandes portes, quelqu'un que personne ne remarque
	for _, h in ipairs(Config.Hermits) do
		for _, d in ipairs(Config.Domains) do
			if d.Id == h.House then
				add(h.Job, { Acts = { h.Kind } }, { Fixed = spot(d.Id, h.X, 0, -d.Front - h.Out), Kind = h.Kind, Still = true })
				list[#list].Name, list[#list].Hermit = h.Name, h.Id
			end
		end
	end
	-- Où il vit et jusqu'où il s'éloigne : on ne calcule rien pour ceux qui sont loin
	for _, w in ipairs(list) do
		local low, high
		local function see(p)
			low = low and Vector3.new(math.min(low.X, p.X), 0, math.min(low.Z, p.Z)) or Vector3.new(p.X, 0, p.Z)
			high = high and Vector3.new(math.max(high.X, p.X), 0, math.max(high.Z, p.Z)) or Vector3.new(p.X, 0, p.Z)
		end
		if w.Plan.Fixed then see(w.Plan.Fixed.Position) end
		if w.Plan.Sleep then see(w.Plan.Sleep.Bed.Position) for _, p in ipairs(w.Plan.Sleep.Route.Points) do see(p) end end
		if w.Plan.Loop then for _, p in ipairs(w.Plan.Loop.Points) do see(p) end end
		for _, l in ipairs(w.Plan.Day or {}) do for _, p in ipairs(l.Route.Points) do see(p) end end
		if w.Plan.Tour then for _, s in ipairs(w.Plan.Tour.Steps) do for _, p in ipairs(s.Route and s.Route.Points or {}) do see(p) end end end
		w.Home, w.Reach = (low + high) / 2, (high - low).Magnitude / 2
	end
end
function Folk.Close(who, pos, reach)
	local dx, dz = who.Home.X - pos.X, who.Home.Z - pos.Z
	local far = who.Reach + reach
	return dx * dx + dz * dz < far * far
end
local function awake(plan, t)
	if not plan.From then return true end
	local hour = Config.Hour(t)
	if plan.From < plan.To then return hour >= plan.From and hour <= plan.To end
	return hour >= plan.From or hour <= plan.To
end

-- Où est cet habitant ? Renvoie sa position, son inclinaison et s'il marche ; nil s'il est chez lui.
function Folk.Where(who, t)
	local plan = who.Plan
	if plan.Fixed then
		local bed = plan.Sleep
		if bed then
			local s, day = t % Config.DayLength, Config.DayLength
			local since, late = (s - bed.Down) % day, (s - bed.Up) % day
			local night = (bed.Up - bed.Down) % day
			local d = since < night and since * SPEED or bed.Route.Length - late * SPEED
			if since < night and d >= bed.Route.Length then return bed.Bed, 0, false, "Dort" end
			if since < night or d > 0 then
				local pos, dir = along(bed.Route, d)
				dir = Vector3.new(dir.X, 0, dir.Z) * (since < night and 1 or -1)
				if dir.Magnitude < 0.01 then dir = Vector3.new(0, 0, 1) end
				return CFrame.lookAt(pos, pos + dir), 0.05, true
			end
		end
		if not awake(plan, t) then
			if plan.Night then return plan.Fixed, 0, false, plan.Night end -- la nuit, on médite ou on boit, mais on reste
			return nil
		end
		local act = plan.Cycle and plan.Cycle[math.floor((t + who.Phase * 9) / 17) % #plan.Cycle + 1] or plan.Kind
		if plan.Night and not plan.From and not plan.Drill then
			local hour = Config.Hour(t)
			if hour > 21.5 or hour < 5.5 then return plan.Fixed, 0, false, plan.Night end
		end
		if plan.Still then return plan.Fixed, 0, false, act end
		local lean = 0
		return plan.Fixed * CFrame.Angles(0, plan.Drill and 0 or 0.25 * math.sin(t * 0.3 + who.Phase), 0), lean, false, act
	end
	if plan.Tour then
		local clock = (t + plan.Start) % plan.Tour.Total
		local steps = plan.Tour.Steps
		local s = steps[#steps]
		for i = 2, #steps do if clock < steps[i].At then s = steps[i - 1] break end end
		if s.CF then
			local hour, act = Config.Hour(t), s.Act
			if hour > 22 or hour < 5 then act = s.In and (who.Phase > 5 and "Dort" or "Zen") or who.Phase > 6 and "Boit" or who.Phase > 3 and "Adosse" or "Regarde" end
			return s.CF, 0, false, act
		end
		local pos, dir = along(s.Route, (clock - s.At) * 6)
		dir = Vector3.new(dir.X, 0, dir.Z)
		if dir.Magnitude < 0.05 then dir = Vector3.new(0, 0, 1) end
		return CFrame.lookAt(pos, pos + dir) + Vector3.new(0, 0.06 * math.abs(math.sin(t * 6.5 + who.Phase)), 0), 0.05, true
	end
	local route, d, leg
	if plan.Loop then
		if not awake(plan, t) then return nil end
		route = plan.Loop
		d = (t * SPEED * 0.9 * (plan.Fast or 1) + plan.Start) % route.Length
	else
		local s = t % Config.DayLength
		leg = plan.Day[#plan.Day] -- avant le premier départ : comme la veille au soir
		local since = s + Config.DayLength - leg.At
		for _, l in ipairs(plan.Day) do if s >= l.At then leg, since = l, s - l.At end end
		route, d = leg.Route, since * SPEED
	end
	if leg and d >= route.Length then
		if leg.Bed then
			local bed = route.Points[#route.Points]
			return CFrame.lookAt(bed, bed - Vector3.new(0, 0, 10)), 0, false, "Dort"
		end
		local pos, dir = along(route, route.Length)
		local look = leg.Look and leg.Look - pos or dir
		look = Vector3.new(look.X, 0, look.Z)
		if look.Magnitude < 0.1 then look = Vector3.new(0, 0, 1) end
		local sway = 0.35 * math.sin(t * 0.4 + who.Phase)
		return CFrame.lookAt(pos, pos + look) * CFrame.Angles(0, sway, 0), 0, false, leg.Work and "Champ" or leg.Act
	end
	local pos, dir = along(route, d)
	if Vector3.new(dir.X, 0, dir.Z).Magnitude < 0.05 then dir = Vector3.new(0, 0, 1) end
	local bob = 0.07 * math.abs(math.sin(t * 6.5 + who.Phase))
	return CFrame.lookAt(pos, pos + Vector3.new(dir.X, 0, dir.Z)) + Vector3.new(0, bob, 0), plan.Fast and 0.2 or 0.07, true
end
Folk.List = list
function Folk.IsGuard(who) return who.Job == "Garde" or who.Job == "Capitaine de la garde" end

-- Ce que le serveur a décidé pour certains : à terre, figé de peur, parti se battre.
-- [numéro] = { I, Kind = "Sonne" | "Peur" | "Parti", At = place, Free = heure de fin }
Folk.Status = {}
function Folk.Now(i, t)
	local who, s = list[i], Folk.Status[i]
	if s and s.At and t < s.Free then
		if s.Kind == "Parti" then return nil end
		return s.At, 0, false, s.Kind
	end
	local cf, lean, walking, kind = Folk.Where(who, t)
	-- Après une frayeur, il rattrape sa journée en courant
	if cf and s and (s.Kind == "Peur" or s.Kind == "Sonne") and s.At and t < s.Free + 5 then
		local gap = cf.Position - s.At.Position
		local flatGap = Vector3.new(gap.X, 0, gap.Z)
		if flatGap.Magnitude > 1 and flatGap.Magnitude < 130 then
			local pos = s.At.Position:Lerp(cf.Position, (t - s.Free) / 5)
			return CFrame.lookAt(pos, pos + flatGap), 0.15, true
		end
	end
	return cf, lean, walking, kind
end

------------------------------------------------------------------
-- À l'écran
------------------------------------------------------------------
-- La graine du chef d'une maison : son corps est le même à l'écran et au combat
function Folk.Master(id)
	for i, who in ipairs(list) do if who.Extra.Master and who.House == id then return i * 3 + 1 end end
	return 1
end
-- ctx : make, label, busy() (film ou placement en cours), fame() (nom de la réputation), root()
function Folk.Start(ctx)
	local People = require(folder:WaitForChild("Gens"))
	local crowd = Instance.new("Folder")
	crowd.Name = "Habitants"
	crowd.Parent = Workspace
	local bodies = {} -- [habitant] = personnage affiché
	Folk.Shown = bodies
	local SHOW, crowdSize = 170, 0 -- la distance d'affichage se resserre quand la foule est trop dense

	-- Une seule bulle « Parler », posée sur la personne la plus proche
	local ear = ctx.make("Part", { Name = "Oreille", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1) }, nil)
	local prompt = ctx.make("ProximityPrompt", { ActionText = "Parler", RequiresLineOfSight = false, MaxActivationDistance = 9, KeyboardKeyCode = Enum.KeyCode.C, Style = Enum.ProximityPromptStyle.Custom, Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally }, ear)
	local nearest
	local bubble, quiet = nil, 0
	local function say(who, text, seconds)
		local body = bodies[who]
		local head = body and body.Head
		if not head then return end
		-- Une seule parole à la fois à l'écran
		if bubble and bubble.Parent then bubble:Destroy() end
		local board = ctx.make("BillboardGui", { Name = "Bulle", Size = UDim2.new(0, 240, 0, 62), StudsOffset = Vector3.new(0, 3.4, 0), AlwaysOnTop = true, MaxDistance = 60, LightInfluence = 0, Adornee = head }, body.Model)
		local text1 = ctx.label({ Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.12, BackgroundColor3 = rgb(245, 238, 226), TextColor3 = rgb(22, 16, 20), TextSize = 14, Text = text, TextXAlignment = Enum.TextXAlignment.Center }, board)
		ctx.make("UICorner", { CornerRadius = UDim.new(0, 10) }, text1)
		bubble, quiet = board, os.clock() + seconds
		task.delay(seconds, function() if board.Parent then board:Destroy() end end)
	end
	local turn = 0
	local function line(who)
		local _, _, _, kind = Folk.Now(table.find(list, who), Workspace:GetServerTimeNow())
		if kind == "Dort" then return SLEEP[math.random(1, #SLEEP)] end
		turn += 1
		local hour = Config.Hour(Workspace:GetServerTimeNow())
		if (hour > 20.5 or hour < 5) and turn % 2 == 0 then return NIGHT[turn // 2 % #NIGHT + 1] end
		-- Les gens d'une maison parlent à leur manière, et pas pareil à l'un des leurs
		if who.House and turn % 2 == 0 then
			local word = Folk.Address(who.House, ctx.side and ctx.side())
			if word then return word end
		end
		local rep, title = ctx.fame()
		if turn % 3 == 0 and not who.House then
			if rep >= 60 then return "C'est toi, « " .. title .. " » ? On parle de toi jusque dans les villages." end
			if rep >= 20 then return "Ton visage me dit quelque chose… Continue comme ça." end
			return "Un nouveau ? Va voir l'Alliance, au nord de l'avenue, si tu cherches du travail."
		end
		local lines = LINES[who.Job] or LINES.Habitant
		return lines[turn % #lines + 1]
	end
	prompt.Triggered:Connect(function()
		if nearest then say(nearest, line(nearest), 5) end
	end)
	-- Le marchand dit un mot quand on ouvre son comptoir
	function Folk.Greet(kind)
		for _, who in ipairs(list) do if who.Extra.Shop == kind then say(who, line(who), 5) end end
	end
	-- Nouvelles du serveur
	function Folk.Tell(news)
		for _, d in ipairs(news) do
			if d.Kind ~= "Voit" then Folk.Status[d.I] = d end
			if d.Say then say(list[d.I], d.Say, 3.5) end
		end
	end
	local function body(i, who)
		local look = People.Look(i * 3 + 1, who.Extra.Style or who.Job)
		if who.Extra.Cart then look.Cart, look.Prop, look.Hat = true, "Aucun", "Paille" end
		look.Acts = who.Extra.Acts
		return People.new(crowd, look, who.Extra.Scale or 1, i)
	end

	local frameCount = 0
	RunService.Heartbeat:Connect(function()
		frameCount += 1
		if frameCount % 30 == 0 then
			crowdSize = 0
			for _ in pairs(bodies) do crowdSize += 1 end
			SHOW = math.clamp(SHOW + (crowdSize > 58 and -12 or crowdSize < 48 and 6 or 0), 85, 170)
		end
		local root = ctx.root()
		local eye = Workspace.CurrentCamera.CFrame.Position
		local t = Workspace:GetServerTimeNow()
		-- Loin des Plaines, plus personne à dessiner
		local here = (Vector3.new(eye.X, 0, eye.Z) - P).Magnitude < 5200
		if not here and not next(bodies) then return end
		local parts, frames = {}, {}
		local best, bestDistance = nil, 9
		local built = false
		for i, who in ipairs(list) do
			local shown = bodies[who]
			-- Les gens au loin bougent moins souvent
			if shown and shown.Far and (frameCount + i) % (shown.Still and 15 or 4) ~= 0 then continue end
			if not shown and (frameCount + i) % 12 ~= 0 then continue end
			local cf, lean, walking, kind = nil, 0, false, nil
			if here and (shown or Folk.Close(who, eye, SHOW)) then cf, lean, walking, kind = Folk.Now(i, t) end
			local distance = cf and (cf.Position - eye).Magnitude or math.huge
			if distance > SHOW + (shown and 20 or 0) then
				if shown then
					shown.Model:Destroy()
					bodies[who] = nil
				end
				continue
			end
			if not shown then
				-- Un seul nouveau visage par image : pas d'à-coup en arrivant en ville
				if built then continue end
				built = true
				shown = body(i, who)
				bodies[who] = shown
			end
			shown.Far, shown.Still = distance > 80, not walking
			kind = kind or not walking and (who.Plan.Kind or who.Plan.Drill and "Exercice" or who.Job == "Vendeur" and "Comptoir") or nil
			-- On se tourne vers le joueur qui approche
			local toMe = root and kind ~= "Sonne" and kind ~= "Dort" and Vector3.new(root.Position.X - cf.Position.X, 0, root.Position.Z - cf.Position.Z)
			if toMe and math.abs(root.Position.Y - cf.Position.Y) < 9 and toMe.Magnitude < 9 then
				if toMe.Magnitude < bestDistance and kind ~= "Peur" and not who.Extra.Shop and not who.Extra.Net then best, bestDistance = who, toMe.Magnitude end
				if not walking and not who.Plan.Drill and not who.Plan.Still and (not who.Plan.Tour or kind == "Regarde" or kind == "Parle") and toMe.Magnitude > 0.5 then cf = CFrame.lookAt(cf.Position, cf.Position + toMe) end
				if bubble and bubble.Parent == shown.Model and kind ~= "Peur" and not who.Plan.Still then kind = "Parle" end
			end
			-- Un pas à chaque appui du pied
			if walking and distance < 42 and ctx.step then
				local beat = math.floor((t * 6.5 + who.Phase) / math.pi)
				if shown.Beat ~= beat then
					shown.Beat = beat
					ctx.step(cf.Position, distance)
				end
			end
			shown.Frame(cf, { Kind = kind, T = t + who.Phase, Lean = lean, Side = who.Extra.Side, Load = walking and who.Extra.Load or nil }, parts, frames)
		end
		if #parts > 0 then Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
		if os.clock() < quiet then best = nil end -- pendant qu'on parle, pas de bulle par-dessus
		if best ~= nearest then
			nearest = best
			prompt.ObjectText = best and best.Name .. ", " .. string.lower(best.Job) or ""
			ear.Parent = best and crowd or nil
		end
		if nearest and bodies[nearest] then
			ear.Position = bodies[nearest].Head.Position - Vector3.new(0, 1.2, 0)
		end
	end)

	-- Le jour passe. Le film de la naissance règle sa propre lumière.
	task.spawn(function()
		while true do
			task.wait(0.5)
			if not Workspace:FindFirstChild("SongeNaissance") then Lighting.ClockTime = Config.Hour(Workspace:GetServerTimeNow()) end
		end
	end)
	-- La cithare : une gamme de cinq notes, jamais deux fois le même air
	task.spawn(function()
		local rng, scale, at = Random.new(), { 0.5, 0.56, 0.63, 0.75, 0.84, 1, 1.12, 1.26 }, 4
		while true do
			local player
			for who, shown in pairs(bodies) do if who.Job == "Joueuse de cithare" and (shown.Head.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude < 75 then player = shown end end
			if player and not ctx.busy() then
				at = math.clamp(at + rng:NextInteger(-2, 2), 1, #scale)
				local note = ctx.make("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", PlaybackSpeed = scale[at], Volume = 0.22, RollOffMaxDistance = 75, RollOffMinDistance = 8 }, player.Head)
				note:Play()
				task.delay(1.6, function() note:Destroy() end)
				task.wait(({ 0.24, 0.24, 0.48, 0.48, 0.96 })[rng:NextInteger(1, 5)])
			else
				task.wait(1)
			end
		end
	end)
	-- De temps en temps, quelqu'un parle tout seul
	task.spawn(function()
		local rng = Random.new()
		while true do
			task.wait(rng:NextNumber(8, 15))
			local close = {}
			local eye = Workspace.CurrentCamera.CFrame.Position
			for who, shown in pairs(bodies) do if who ~= nearest and not shown.Far and (shown.Head.Position - eye).Magnitude < 60 then table.insert(close, who) end end
			if #close > 0 and not nearest and os.clock() > quiet and not ctx.busy() and (eye - P).Magnitude < 5200 then
				local who = close[rng:NextInteger(1, #close)]
				local _, _, _, kind = Folk.Now(table.find(list, who), Workspace:GetServerTimeNow())
				local lines = kind == "Dort" and SLEEP or LINES[who.Job] or LINES.Habitant
				say(who, lines[rng:NextInteger(1, #lines)], 4)
			end
		end
	end)
end

return Folk
