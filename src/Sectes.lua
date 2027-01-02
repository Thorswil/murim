-- Couleurs, arts, maîtres et objets symboliques de chaque maison
do
	local c = Color3.fromRGB
	-- Tissu, second tissu, liseré ; Look : coupe des disciples ; Sex : secte de femmes ou d'hommes
	Config.Houses = {
		Shaolin = { c(214, 132, 54), c(236, 196, 120), c(128, 44, 34), Look = "Moine", Cape = true }, MontHua = { c(244, 236, 232), c(196, 70, 110), c(96, 40, 52), Look = "Ample", Skirt = true },
		Peng = { c(150, 46, 38), c(66, 50, 44), c(206, 160, 80), Look = "Gilet" }, Namgung = { c(238, 242, 248), c(48, 98, 172), c(206, 166, 84), Look = "Noble", Skirt = true, Cape = true },
		Tang = { c(40, 62, 50), c(28, 34, 32), c(120, 200, 110), Look = "Ample", Mask = true }, Murong = { c(70, 160, 170), c(232, 240, 238), c(32, 62, 70), Look = "Noble", Skirt = true },
		Zhuge = { c(110, 80, 150), c(228, 222, 234), c(196, 156, 74), Look = "Ample", Skirt = true, Cape = true }, Culte = { c(38, 30, 36), c(110, 16, 24), c(170, 22, 32), Look = "Ample", Skirt = true, Cape = true },
		Wudang = { c(224, 232, 232), c(40, 78, 92), c(24, 34, 42), Look = "Ample", Skirt = true }, Kunlun = { c(214, 230, 242), c(92, 134, 176), c(236, 240, 246), Look = "Cape", Skirt = true, Cape = true },
		Emei = { c(246, 226, 230), c(196, 120, 150), c(206, 170, 90), Look = "Robe", Sex = "F", Skirt = true }, Kongtong = { c(150, 84, 52), c(76, 54, 44), c(214, 178, 110), Look = "Torse" },
		Qingcheng = { c(112, 154, 122), c(226, 232, 214), c(44, 72, 54), Look = "Ample", Skirt = true }, Zhongnan = { c(96, 110, 142), c(224, 226, 230), c(44, 52, 78), Look = "Ample", Skirt = true },
		Mendiants = { c(132, 108, 76), c(96, 84, 68), c(74, 60, 46), Look = "Paysan" }, ForetVerte = { c(78, 98, 58), c(92, 66, 46), c(54, 42, 34), Look = "Gilet" },
		CoursDeau = { c(58, 92, 132), c(206, 196, 170), c(150, 52, 44), Look = "Gilet" }, HallMort = { c(38, 40, 50), c(58, 60, 72), c(206, 206, 214), Look = "Cape", Mask = true, Cape = true },
		Sang = { c(112, 18, 28), c(40, 18, 24), c(210, 190, 170), Look = "Ample", Skirt = true, Cape = true }, Glace = { c(196, 224, 244), c(110, 160, 206), c(244, 248, 252), Look = "Noble", Skirt = true, Cape = true },
		Bete = { c(176, 116, 56), c(96, 62, 38), c(228, 206, 160), Look = "Torse" }, Soleil = { c(238, 196, 92), c(178, 62, 38), c(250, 240, 214), Look = "Ample", Skirt = true, Cape = true },
		Potala = { c(150, 40, 44), c(226, 170, 60), c(96, 26, 34), Look = "Moine", Cape = true },
		Hao = { c(120, 54, 96), c(226, 190, 170), c(206, 158, 80), Look = "Ample", Mask = true },
	}
	for id, r in pairs(Config.Houses) do Config.Outfits[id] = { Name = "Tenue de " .. id, A = r[1], B = r[2], C = r[3], Skirt = r.Skirt, Cape = r.Cape, Mask = r.Mask } end
	for _, d in ipairs(Config.Domains) do Config.Outfits[d.Id].Name, Config.Outfits[d.Id].Glyph, Config.Outfits[d.Id].House = "Tenue : " .. d.Name, d.Glyph, d.Id end
	Config.SabreHouses = { Peng = true, ForetVerte = true, CoursDeau = true, Culte = true } -- leurs combattants portent le sabre, pas l'épée droite
	Config.StaffHouses = { Shaolin = true, Mendiants = true } -- chez eux, la hampe est un bâton : pas de fer au bout
	-- Un défi par domaine : trois disciples, deux anciens, puis le maître. Un seul art porté à la fois.
	-- Fx : Light, Heavy, Epee, Poing, Lance, Tech multiplient les dégâts donnés ; Taken ceux reçus ; Cool l'attente des techniques ;
	-- Qi en plus par coup ; Leech : part des dégâts rendue en vie ; Poison, Brulure, Parry : dégâts ; Slow : secondes de ralenti ; Edge : dégâts quand l'autre est sous 30 % de vie.
	Config.Arts = {
		Shaolin = { Name = "Corps de bronze", Text = "Tu reçois 8 % de dégâts en moins.", Master = "Abbé Xuanhe", Weapon = "Lance", Power = 1, Tech = "Paume du Grand Silence", Symbol = "Khakkhara et sceptre ruyi de jade", Fx = { Taken = 0.92 } },
		MontHua = { Name = "Pas des pétales", Text = "Tes coups légers font 10 % de dégâts en plus.", Master = "Maître Hua Lin", Weapon = "Epee", Power = 1, Tech = "Vingt-quatre pétales", Symbol = "Branche de prunier", Fx = { Light = 1.1 } },
		Peng = { Name = "Poids de la montagne", Text = "Tes coups lourds font 12 % de dégâts en plus.", Master = "Chef Peng Dashan", Weapon = "Epee", Power = 1.05, Tech = "Sabre fendeur de monts", Symbol = "Le grand sabre aux neuf anneaux", Fx = { Heavy = 1.12 } },
		Namgung = { Name = "Souffle de l'azur", Text = "Tes coups d'épée font 8 % de dégâts en plus.", Master = "Patriarche Namgung Cheon", Weapon = "Epee", Power = 1.1, Tech = "Épée du ciel immense", Symbol = "L'épée de l'Empereur", Fx = { Epee = 1.08 } },
		Tang = { Name = "Aiguilles cachées", Text = "Tes coups lourds empoisonnent : 6 dégâts en trois secondes.", Master = "Dame Tang Yeon", Weapon = "Poing", Power = 1, Tech = "Pluie de mille aiguilles", Symbol = "Éventail d'acier", Fx = { Poison = 2 } },
		Murong = { Name = "Miroir du lac", Text = "Une parade parfaite rend 8 dégâts.", Master = "Seigneur Moyong Bai", Weapon = "Epee", Power = 1.1, Tech = "Le coup rendu", Symbol = "Miroir de bronze", Fx = { Parry = 8 } },
		Zhuge = { Name = "Esprit des huit portes", Text = "Tes techniques reviennent 10 % plus vite.", Master = "Stratège Zhuge Ming", Weapon = "Lance", Power = 1, Tech = "Porte de la mort", Symbol = "Éventail en plumes de grue", Fx = { Cool = 0.9 } },
		Culte = { Name = "Sang ardent", Text = "Tes techniques font 10 % de dégâts en plus, mais tu en reçois 5 % en plus.", Master = "Le Démon céleste", Weapon = "Epee", Power = 1.35, Tech = "Lune de sang", Symbol = "Couronne et sabre du Démon", Fx = { Tech = 1.1, Taken = 1.05 } },
		Wudang = { Name = "Deux souffles", Text = "Une parade parfaite rend 5 dégâts et tu reçois 3 % de dégâts en moins.", Master = "Maître Song Heyuan", Weapon = "Epee", Power = 1.05, Tech = "Cercle sans fin", Symbol = "Chasse-mouches en crin blanc", Fx = { Parry = 5, Taken = 0.97 } },
		Kunlun = { Name = "Vent des neiges", Text = "Tes coups lourds ralentissent l'adversaire une seconde.", Master = "Maître Yun Hanzhou", Weapon = "Epee", Power = 1.05, Tech = "Dragon dans la tempête", Symbol = "Flûte de jade blanc", Fx = { Slow = 1 } },
		Emei = { Name = "Aiguilles de lotus", Text = "Tes coups légers font 6 % de dégâts en plus et rendent 1 Qi.", Master = "Abbesse Jingyue", Weapon = "Epee", Power = 1, Tech = "Neuf lotus d'or", Symbol = "Lotus d'or et aiguilles", Fx = { Light = 1.06, Qi = 1 } },
		Kongtong = { Name = "Poing des sept blessures", Text = "Tes poings font 14 % de dégâts en plus, mais tu reçois 4 % de dégâts en plus.", Master = "Maître Ku Zhen", Weapon = "Poing", Power = 1.05, Tech = "Septième blessure", Symbol = "Gantelets de bronze", Fx = { Poing = 1.14, Taken = 1.04 } },
		Qingcheng = { Name = "Vent dans les pins", Text = "Tes techniques reviennent 6 % plus vite et tes coups légers font 5 % de dégâts en plus.", Master = "Maître Yu Canglan", Weapon = "Epee", Power = 1, Tech = "Neuf aiguilles de pin", Symbol = "Gourde de calebasse et tablette de jade", Fx = { Cool = 0.94, Light = 1.05 } },
		Zhongnan = { Name = "Discipline des trois mille coups", Text = "Tes techniques font 7 % de dégâts en plus.", Master = "Maître Jong Seolmun", Weapon = "Epee", Power = 1, Tech = "Trente-six épées du ciel", Symbol = "Règle de fer et rouleau de la secte", Fx = { Tech = 1.07 } },
		Mendiants = { Name = "Paume du dragon", Text = "Tes coups lourds au poing ou au bâton font 10 % de dégâts en plus.", Master = "Vieux Hong Sans-Souliers", Weapon = "Lance", Power = 1.05, Tech = "Le souffle s'éteint, la terre répond", Symbol = "Bâton de bambou vert et gourde de vin", Fx = { HeavyPoing = 1.1, HeavyLance = 1.1 } },
		ForetVerte = { Name = "Loi du plus fort", Text = "Tes coups lourds font 8 % de dégâts en plus.", Master = "Roi Nok Daesan", Weapon = "Epee", Power = 1, Tech = "La montagne passe", Symbol = "Hache à deux tranchants", Fx = { Heavy = 1.08 } },
		CoursDeau = { Name = "Courant profond", Text = "Tes coups de lance font 10 % de dégâts en plus.", Master = "Amirale Su Jang", Weapon = "Lance", Power = 1, Tech = "Vague qui ne rend rien", Symbol = "Trident et compas", Fx = { Lance = 1.1 } },
		HallMort = { Name = "Dernier souffle", Text = "Sous 30 % de vie, ta cible prend 18 % de dégâts en plus.", Master = "Le Sans-Visage", Weapon = "Epee", Power = 1.1, Tech = "Le nom effacé", Symbol = "Masque blanc et deux dagues", Fx = { Edge = 1.18 } },
		Sang = { Name = "Coupe écarlate", Text = "Tu récupères en vie 6 % des dégâts que tu infliges.", Master = "Seigneur Xue Mo", Weapon = "Poing", Power = 1.15, Tech = "Marée de sang", Symbol = "Coupe de sang et faux", Fx = { Leech = 0.06 } },
		Glace = { Name = "Peau de givre", Text = "Tu reçois 4 % de dégâts en moins, et tes coups lourds ralentissent une demi-seconde.", Master = "Reine Seol Binghwa", Weapon = "Epee", Power = 1.1, Tech = "Hiver sans matin", Symbol = "Sceptre de glace éternelle", Fx = { Taken = 0.96, Slow = 0.5 } },
		Bete = { Name = "Instinct du tigre", Text = "Tes coups légers font 7 % de dégâts en plus, tes poings 5 % de plus encore.", Master = "Chef Baraka des Mille Crocs", Weapon = "Poing", Power = 1.05, Tech = "Le tigre et sa faim", Symbol = "Bâton au crâne de tigre", Fx = { Light = 1.07, Poing = 1.05 } },
		Soleil = { Name = "Feu de midi", Text = "Tes techniques font 5 % de dégâts en plus et tes coups lourds brûlent : 3 dégâts.", Master = "Prince Yang Guangming", Weapon = "Lance", Power = 1.05, Tech = "Neuf soleils levés", Symbol = "Disque solaire", Fx = { Tech = 1.05, Brulure = 1 } },
		Potala = { Name = "Sceau du vajra", Text = "Tu reçois 5 % de dégâts en moins et chaque coup rend 1 Qi.", Master = "Grand Lama Tenzin Rabgyal", Weapon = "Poing", Power = 1.1, Tech = "Grande main du sceau", Symbol = "Moulin à prières et vajra", Fx = { Taken = 0.95, Qi = 1 } },
		Hao = { Name = "Mains légères", Text = "Tes coups légers font 5 % de dégâts en plus et tes techniques reviennent 4 % plus vite.", Master = "Dame Ryu aux Mille Visages", Weapon = "Epee", Power = 1.05, Tech = "Personne n'a rien vu", Symbol = "Masque à demi et éventail noir", Fx = { Light = 1.05, Cool = 0.96 } },
	}
	-- Multiplicateur de l'art porté (1 si rien)
	function Config.ArtFx(art, key, none)
		local a = art and Config.Arts[art]
		return a and a.Fx[key] or none or 1
	end
	-- Un coup donné à un membre d'une maison : ce qu'elle retient contre toi
	Config.Grudge = { Coup = 15, Ko = 40, Max = 600, Fade = 2, Hunters = 120 } -- Fade : points oubliés par minute
	-- Les maisons qui ne laissent partir personne : leurs chasseurs suivent plus loin
	Config.Vengeful = { Culte = 700, HallMort = 600, Sang = 550 }
	-- Quartiers utiles d'une secte. Rank : rang demandé ; Gain : ce que le manuel laisse pour toujours à qui l'étudie.
	Config.Grimoires = {
		MontHua = {
			{ Name = "Le premier pétale", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "Regard sous la neige", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Vingt-quatre saisons", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
		Shaolin = {
			{ Name = "Les dix-huit mains", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "Neuf ans face au mur", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Sutra des tendons et de la moelle", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
		Wudang = {
			{ Name = "Pousser les nuages", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "Écouter la force", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Le retour au sans-forme", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
		Tang = {
			{ Name = "Herbier des cent venins", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "Entendre tomber l'aiguille", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Le corps qui ne craint plus rien", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
		Namgung = {
			{ Name = "La garde haute", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "Regard de souverain", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Mémoires du ciel immense", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
		Culte = {
			{ Name = "Prière de la première étincelle", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "L'œil de la flamme", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Le feu qui ne s'éteint pas", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
		Hao = {
			{ Name = "Cent façons d'entrer", Rank = 1, Gain = "Maitrise", Text = "tes techniques progressent 10 % plus vite" },
			{ Name = "Ce que disent les murs", Rank = 2, Gain = "Sens", Text = "tu perçois mieux le Qi des autres" },
			{ Name = "Le registre des vrais noms", Rank = 4, Gain = "Qi", Text = "+15 Qi maximum" },
		},
	}
	Config.GrimoireQi, Config.GrimoireGain, Config.GrimoireSense = 15, 1.1, 0.5
	-- Alchimie : la pilule coûte moins cher qu'en ville, mais il faut tenir le feu. Beats : secondes ; Window : tolérance
	Config.Brew = { Price = 0.6, Beats = { 1.6, 2.9, 4.0, 5.3 }, Window = 0.3 }
	local home = {}
	for _, d in ipairs(Config.Domains) do home[d.Id] = d end
	-- Quartiers utiles des grandes sectes, dans le repère du domaine : Y : leur terrasse ; puis x et z du bâtiment. Ailes.lua les bâtit au même endroit.
	Config.Quarters = {
		MontHua = { Y = 86.4, Library = { -100, 206 }, Alchimie = { 104, 187 }, Forge = { 104, 234 }, Cave = { -54, 282 } },
		Shaolin = { Y = 68.4, Library = { -106, 195 }, Alchimie = { 110, 175 }, Forge = { 110, 222 }, Cave = { -54, 270 } },
		Wudang = { Y = 86.4, Library = { -100, 211 }, Alchimie = { 104, 191 }, Forge = { 104, 238 }, Cave = { -54, 286 } },
		Tang = { Y = 57.6, Library = { -100, 201 }, Alchimie = { 104, 181 }, Forge = { 104, 228 }, Cave = { -54, 276 } },
		Culte = { Y = 55, Library = { -100, 220 }, Alchimie = { 104, 200 }, Forge = { 104, 247 }, Cave = { -54, 295 } },
		Hao = { Y = 32.4, Library = { -100, 129 }, Alchimie = { 104, 109 }, Forge = { 104, 156 }, Cave = { -54, 204 } },
		Namgung = { Y = 54, Library = { -100, 211 }, Alchimie = { 104, 191 }, Forge = { 104, 238 }, Cave = { -54, 286 } },
	}
	-- Grottes de réclusion : le Qi y est plus dense que partout ailleurs. Calm : la percée y est plus facile
	Config.Workshops, Config.Caves = {}, {}
	for _, id in ipairs({ "MontHua", "Shaolin", "Wudang", "Tang", "Namgung", "Culte", "Hao" }) do
		local q, d = Config.Quarters[id], home[id]
		for _, kind in ipairs({ "Forge", "Alchimie" }) do
			table.insert(Config.Workshops, { Id = id, Kind = kind, CF = Config.DomainFrame(d) * CFrame.new(q[kind][1], q.Y + 2.2, q[kind][2]) * CFrame.Angles(0, math.pi / 2, 0) })
		end
		table.insert(Config.Caves, { Id = id, Name = "Grotte de réclusion", At = Config.DomainPoint(d, q.Cave[1] + 3, q.Y + 3.6, q.Cave[2] - 1), R = 30, Qi = 2.6, Calm = 1.25 })
	end
end
