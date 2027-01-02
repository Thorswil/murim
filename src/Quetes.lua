-- Quêtes : le fil de l'histoire, l'épreuve d'entrée de chaque maison, et de quoi montrer le chemin. Données partagées, aucun droit ici.
-- Do : Aller (être dans le rayon R de At), Mediter (Need secondes, dans R de At), Battre (Need fois l'événement Key), Etat (la valeur Key atteint Need), Donner (Give, au registre)
-- At : "@Nom" un lieu de la carte, "#Secte" son relais, "%Bandit" ou "%Culte" le camp le plus proche, "Alliance", "!Registre" la secte honorable la plus proche
do
	Config.Story = {
		{ Name = "La lettre sans nom", Text = "Une lettre, dans ta manche. Un seul mot dessus : Luoyang. Suis la route.", Do = "Aller", At = "@Luoyang", R = 235, Gold = 10 },
		{ Name = "Le cachet noir", Text = "Montre le cachet au siège de l'Alliance, au bout de l'avenue, au nord.", Do = "Aller", At = "Alliance", R = 26, Gold = 15 },
		{ Name = "Ceux du bord de la route", Text = "« Ce cachet ? Des bandits en portent un. » Bats 3 bandits.", Do = "Battre", Key = "Bandit", Need = 3, At = "%Bandit", Gold = 40, Rep = 5 },
		{ Name = "Un nom à soi", Text = "Personne ne répond à un inconnu. Remplis un contrat de l'Alliance.", Do = "Etat", Key = "Contrats", Need = 1, At = "Alliance", Gold = 40, Rep = 6 },
		{ Name = "Le premier souffle", Text = "La lettre est écrite en Qi. Éveille ton dantian : [Mediter] puis [Percee].", Do = "Etat", Key = "Royaume", Need = 2, Gold = 50, Rep = 5 },
		{ Name = "Là où l'eau respire", Text = "Une ligne apparaît : « Assieds-toi sous le Dragon d'argent. » Médite 20 s à la cascade.", Do = "Mediter", Need = 20, At = "@Cascade du Dragon d'argent", R = 70, Gold = 60, Rep = 5 },
		{ Name = "L'homme au balai", Text = "« Shaolin. L'homme au balai. » Range ton arme, incline-toi trois fois, suis sa leçon.", Do = "Etat", Key = "Lecons", Need = 1, At = "#Shaolin", Gold = 60, Rep = 8 },
		{ Name = "Une feuille, un arbre", Text = "« Seule, une feuille se perd. » Entre dans une secte à son registre, ou fonde la tienne ([Secte]). Le choix est dans le [Quetes].", Do = "Etat", Key = "Maison", Need = 1, At = "!Registre", Gold = 80, Rep = 10 },
		{ Name = "Deuxième Classe", Text = "Le reste de la lettre demande plus de souffle que tu n'en as. Atteins « Deuxième Classe ».", Do = "Etat", Key = "Royaume", Need = 3, Gold = 100, Rep = 8 },
		{ Name = "Ouvrir les barrages", Text = "Ouvre 3 méridiens : [Perso], Cultivation, pendant que tu médites.", Do = "Etat", Key = "Meridiens", Need = 3, Gold = 80, Rep = 5 },
		{ Name = "Mille lames, un cachet", Text = "Le même cachet est gravé sur les lames de la Plaine des Mille Lames.", Do = "Aller", At = "@Plaine des Mille Lames", R = 95, Gold = 80, Rep = 5 },
		{ Name = "Montrer sa valeur", Text = "Bats un maître à la stèle du défi, dans n'importe quel domaine. On parlera de toi.", Do = "Battre", Key = "Defi", Need = 1, Gold = 150, Rep = 15 },
		{ Name = "Huit portes", Text = "Les Zhuge savent lire ce cachet, si tu arrives jusqu'à leur île. Seul le pont est vrai.", Do = "Etat", Key = "Portes", Need = 1, At = "#Zhuge", Gold = 120, Rep = 10 },
		{ Name = "Le fanal rouge", Text = "« Ce sceau a été volé par le Culte. » Bats 6 fidèles sur le sentier du sud.", Do = "Battre", Key = "Culte", Need = 6, At = "%Culte", Gold = 200, Rep = 20 },
		{ Name = "Première Classe", Text = "Une main écarlate t'a laissé en vie, exprès. Atteins « Première Classe ».", Do = "Etat", Key = "Royaume", Need = 4, Gold = 200, Rep = 12 },
		{ Name = "Le dieu sans tête", Text = "Au Temple oublié, le cachet est posé là où devrait être un visage.", Do = "Aller", At = "@Temple oublié", R = 85, Gold = 150, Rep = 8 },
		{ Name = "Quatre vieux hommes", Text = "Une seule écriture pour quatre vieux hommes : Shaolin, Wudang, Mont Hua, Zhuge. Reçois leurs leçons.", Do = "Etat", Key = "Lecons", Need = 4, Gold = 300, Rep = 25 },
		{ Name = "Le Pic", Text = "La dernière ligne reste blanche. Atteins le royaume « Pic ».", Do = "Etat", Key = "Royaume", Need = 5, Gold = 350, Rep = 25 },
		{ Name = "Le ciel répond", Text = "Franchis la tribulation et deviens « Transcendant ».", Do = "Etat", Key = "Royaume", Need = 6, Gold = 600, Rep = 60 },
	}
	Config.StoryEnd = "La dernière ligne se remplit toute seule. Tu connais cette écriture. C'est la tienne"

	local function go(text, at, r) return { Text = text, Do = "Aller", At = at, R = r or 70 } end
	local function sit(text, at, need, r) return { Text = text, Do = "Mediter", At = at, R = r or 90, Need = need or 20 } end
	local function beat(text, key, need) return { Text = text, Do = "Battre", Key = key, Need = need, At = "%" .. key } end
	local function give(text, cost) return { Text = text, Do = "Donner", Give = cost } end
	-- Deux gestes par maison, qui lui ressemblent
	Config.Entries = {
		Shaolin = { sit("Assieds-toi près de la porte et tais-toi vingt secondes.", "#Shaolin"), give("Offre 10 bois pour le feu des cuisines.", { Bois = 10 }) },
		MontHua = { beat("Une épée qui fleurit coupe aussi. Bats 4 bandits.", "Bandit", 4), sit("Reviens devant la porte et médite jusqu'à oublier les bandits.", "#MontHua") },
		Peng = { beat("Peng ne lit pas les lettres de recommandation. Bats 6 bandits.", "Bandit", 6) },
		Namgung = { go("Va voir la Plaine des Mille Lames, et souviens-toi qui a perdu.", "@Plaine des Mille Lames", 95), beat("Une route sûre, voilà une preuve. Bats 4 bandits.", "Bandit", 4) },
		Tang = { give("Le clan paie ses herbes. Apporte 40 or.", { Or = 40 }), sit("Médite au milieu des bambous. Ne touche à rien.", "@Mer de bambous", 20, 140) },
		Murong = { go("Porte ce sceau au Hameau des Potiers, puis reviens.", "@Hameau des Potiers", 110), sit("Regarde le lac jusqu'à ne plus t'y voir.", "#Murong") },
		Zhuge = { go("Trouve le Ginkgo millénaire. Compte ses branches mortes.", "@Le Ginkgo millénaire", 85), sit("Maintenant, réfléchis. Ici, vingt secondes.", "#Zhuge") },
		Wudang = { sit("Va respirer dans la Mer de bambous, sans rien vouloir.", "@Mer de bambous", 25, 140), sit("Fais de même ici.", "#Wudang") },
		Kunlun = { go("Traverse l'Oasis de Turfan. Les tièdes s'arrêtent avant.", "@Oasis de Turfan", 110), sit("Tiens vingt secondes assis dans ce froid.", "#Kunlun") },
		Emei = { sit("Médite aux Sources de la Grue, là où l'on ne se bat pas.", "@Sources de la Grue", 20, 100), give("Donne 30 or pour les malades.", { Or = 30 }) },
		Kongtong = { beat("Sept blessures, un poing. Commence par 5 bandits.", "Bandit", 5) },
		Qingcheng = { go("Va jusqu'à la Chute des Neuf Brumes et reviens. On te suivra. Tu ne nous verras pas.", "@Chute des Neuf Brumes", 75) },
		Zhongnan = { sit("Au Mont Hua ils s'assoient vingt secondes. Toi, trente.", "#Zhongnan", 30), beat("Et bats 5 bandits. Un de plus qu'eux.", "Bandit", 5) },
		Mendiants = { give("Un repas pour les frères : 15 or.", { Or = 15 }), go("Porte la nouvelle à Luoyang, sans qu'on te remarque.", "@Luoyang", 235) },
		ForetVerte = { give("Le droit d'entrée. 60 or, et ne demande pas de reçu.", { Or = 60 }) },
		CoursDeau = { give("Une jonque a besoin de planches : 15 bois.", { Bois = 15 }) },
		HallMort = { go("Va au Temple oublié. Reviens sans parler de ce que tu y as vu.", "@Temple oublié", 85), sit("Assieds-toi. Pense à ton nom, puis oublie-le.", "#HallMort") },
		Sang = { beat("Une goutte pour commencer. Bats 6 bandits.", "Bandit", 6) },
		Culte = { sit("La Flamme veut te voir immobile. Trente secondes.", "#Culte", 30, 110), give("Laisse ton or derrière toi : 80.", { Or = 80 }) },
		Glace = { sit("Reste assis dans la neige. Ceux qui tremblent repartent.", "#Glace", 30) },
		Bete = { go("Traverse le Port de la Mer du Sud à pied. Les bêtes sentiront si tu mens.", "@Port de la Mer du Sud", 110), beat("Chasse. Bats 4 bandits.", "Bandit", 4) },
		Soleil = { sit("Va saluer l'aube au Rocher du Corbeau d'or.", "@Rocher du Corbeau d'or", 20, 75) },
		Potala = { sit("Mille marches, puis vingt secondes de silence.", "#Potala"), give("Une offrande : 25 or.", { Or = 25 }) },
		Hao = { go("Fais un tour à Luoyang et ouvre grand les oreilles.", "@Luoyang", 235), give("Une information se paie. 50 or.", { Or = 50 }) },
	}

	local SHADY = { Culte = true, ForetVerte = true, CoursDeau = true, HallMort = true, Sang = true }
	-- Où aller. X, Z et le nom du lieu ; x, z : d'où l'on part, pour choisir le camp le plus proche
	-- Les sectes qui s'affichent au grand jour, et le panneau où l'on s'y inscrit : à côté du relais, devant l'entrée
	function Config.Registers()
		local list = {}
		for _, d in ipairs(Config.Domains) do
			if not d.Hidden and not SHADY[d.Id] then
				for _, r in ipairs(Config.Relays) do if r.Name == d.Name then table.insert(list, { Id = d.Id, Name = d.Name, X = r.X + 12, Z = r.Z + 4 }) break end end
			end
		end
		return list
	end
	function Config.QuestAt(ref, x, z)
		if not ref then return nil end
		if ref == "!Registre" then
			local best, near = math.huge, nil
			for _, r in ipairs(Config.Registers()) do
				local far = (r.X - (x or Config.Plains.X)) ^ 2 + (r.Z - (z or 0)) ^ 2
				if far < best then best, near = far, r end
			end
			return near.X, near.Z, near.Name
		end
		if ref == "Alliance" then return Config.Siege.X, Config.Siege.Z, "Alliance" end
		local kind, name = string.sub(ref, 1, 1), string.sub(ref, 2)
		if kind == "@" then
			for _, p in ipairs(Config.Places) do if p.Name == name then return p.X, p.Z, p.Name end end
		elseif kind == "#" then
			for _, d in ipairs(Config.Domains) do
				if d.Id == name then for _, r in ipairs(Config.Relays) do if r.Name == d.Name then return r.X, r.Z, r.Name end end end
			end
		elseif kind == "%" then
			local best, camp = math.huge, nil
			for _, c in ipairs(Config.Camps) do
				if c.X > 1500 and (c.Kind or "Bandit") == (name == "Chef" and "Bandit" or name) and (name ~= "Chef" or c.Boss) then
					local far = (c.X - (x or Config.Plains.X)) ^ 2 + (c.Z - (z or 0)) ^ 2
					if far < best then best, camp = far, c end
				end
			end
			if camp then return camp.X, camp.Z, name == "Culte" and "Avant-poste du Culte" or "Camp de bandits" end
		end
		return nil
	end
	-- Les contrats dont le but est un lieu : le relais refuse d'y porter le colis, comme pour les anciens
	for _, m in ipairs(Config.Missions) do
		if m.At and not m.X and not m.Sit and string.sub(m.At, 1, 1) ~= "%" then m.X, m.Z = Config.QuestAt(m.At) end
	end
	Config.TrackOrder = { "Fil", "Contrat", "Entree" }
	-- Les quêtes en cours, prêtes à afficher : { Kind, Title, Name, Text, N, Need, At, Done }. s : l'état envoyé par le serveur
	function Config.QuestList(s)
		local list, q = {}, s.Quests
		if not q then return list end
		local step = Config.Story[q.Fil]
		if step then table.insert(list, { Kind = "Fil", Title = "Histoire  ·  " .. q.Fil .. " / " .. #Config.Story, Name = step.Name, Text = step.Text, N = q.N, Need = step.Need or 1, At = step.At }) end
		local m = s.Mission and Config.Missions[s.Mission.Id]
		if m then
			local done = not m.Give and s.Mission.N >= m.Need
			table.insert(list, { Kind = "Contrat", Title = "Contrat", Name = m.Name, Text = done and "C'est fait. Va chercher ta récompense à l'Alliance." or m.Text, N = m.Give and 0 or s.Mission.N, Need = m.Give and 1 or m.Need,
				At = (done or m.Give) and "Alliance" or m.At, X = not done and m.X or nil, Z = not done and m.Z or nil, Done = done, Until = s.Mission.Until })
		end
		local e = q.Entree
		local steps = e and Config.Entries[e.Id]
		if steps then
			local now = steps[e.Step]
			local house
			for _, d in ipairs(Config.Domains) do if d.Id == e.Id then house = d.Name end end
			table.insert(list, { Kind = "Entree", Title = "Épreuve d'entrée", Name = house, Text = now and now.Text or "Tu as tenu parole. Va écrire ton nom au registre.", N = now and e.N or 1, Need = now and now.Need or 1,
				At = (not now or now.Do == "Donner") and "#" .. e.Id or now.At, Done = now == nil })
		end
		return list
	end
	-- Celle que l'on suit ; à défaut, la première
	-- Config.Guide : la secte choisie dans le journal, sur cet écran seulement. Elle s'efface dès qu'on a parlé au registre.
	function Config.QuestTracked(s)
		local g = Config.Guide
		if g and s.Quests and not s.Faction and not s.Quests.Entree then
			return { Kind = "Guide", Name = g.Name, Text = "Son registre est devant l'entrée, à côté du relais. Suis le losange d'or.", N = 0, Need = 1, X = g.X, Z = g.Z }
		end
		local list = Config.QuestList(s)
		for _, q in ipairs(list) do if s.Quests.Suivi == q.Kind then return q end end
		return s.Quests and s.Quests.Suivi ~= "Rien" and list[1] or nil
	end
end
