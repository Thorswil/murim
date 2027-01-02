-- Les effets visuels de chaque secte : rien que des réglages, lus par VfxEcran. Changer une ligne ici change l'effet, sans toucher au moteur.
-- couleurPrincipale, couleurSecondaire, couleurPointe (facultative) ; typeParticule : petales, flammes, foudre, givre, brume, ondes, plumes, feuilles, sang, etoiles, rune
-- formeTrainee : sillage de l'arme ou des poings (lames : combien de traînées parallèles) ; effetSol : motif posé à plat ; effetImpact : ce qui jaillit sur la cible
-- signature : le motif propre à la secte (voir VfxEcran) ; sobre : toujours discret
local c = Color3.fromHex
local V = { Profils = {}, Hauts = {} }
local function trainee(couleur, transparence, epaisseur, duree, lames) return { couleur = couleur, transparence = transparence, epaisseur = epaisseur, duree = duree, lames = lames or 1 } end
local function sol(motif, taille, duree, tour) return { motif = motif, taille = taille, duree = duree, tour = tour or 0 } end
local function impact(flash, secousse, eclats, matiere, anneaux) return { flash = flash, secousse = secousse, eclats = eclats, matiere = matiere, anneaux = anneaux or 0 } end
local function secte(id, a, b, particule, signature, forme, auSol, choc, plus)
	local p = { couleurPrincipale = c(a), couleurSecondaire = c(b), typeParticule = particule, signature = signature, formeTrainee = forme, effetSol = auSol, effetImpact = choc }
	for k, v in pairs(plus or {}) do p[k] = v end
	return p, id
end
local function pose(p, id) V.Profils[id] = p end

-- Sectes orthodoxes
pose(secte("Shaolin", "#FFD166", "#D97706", "rune", "Paume", trainee(c("#FFD166"), 0.25, 1, 0.35), sol("Roue", 15, 1.5, 1.6), impact(1.1, 1, 10, "rune", 1)))
pose(secte("MontHua", "#F472B6", "#FFF1F2", "petales", "Pruniers", trainee(c("#F472B6"), 0.2, 0.7, 0.4), sol("Fleur", 13, 1.3, 0.8), impact(0.8, 0.4, 16, "petales"), { couleurPointe = c("#BE185D") }))
pose(secte("Wudang", "#1E3A8A", "#F8FAFC", "ondes", "Spirale", trainee(c("#F8FAFC"), 0.3, 1, 0.6), sol("Taiji", 16, 1.8, 2.4), impact(0.9, 0.5, 8, "ondes", 1)))
pose(secte("Kunlun", "#34D399", "#ECFEFF", "brume", "Nuages", trainee(c("#ECFEFF"), 0.35, 0.9, 0.5), sol("Anneau", 13, 0.8), impact(0.9, 0.5, 10, "givre")))
pose(secte("Emei", "#FBCFE8", "#FDE68A", "petales", "Lotus", trainee(c("#FBCFE8"), 0.3, 0.8, 0.45), sol("Lotus", 14, 1.5, 0.9), impact(0.8, 0.3, 12, "petales")))
pose(secte("Kongtong", "#B45309", "#F59E0B", "ondes", "SeptPoings", trainee(c("#F59E0B"), 0.45, 1, 0.2), sol("Fissures", 12, 1.3), impact(1.1, 1.3, 8, "pierre", 3)))
pose(secte("Qingcheng", "#10B981", "#065F46", "feuilles", "Bambou", trainee(c("#10B981"), 0.05, 0.4, 0.18), sol("Anneau", 11, 0.6), impact(0.7, 0.4, 12, "feuilles")))
pose(secte("Zhongnan", "#38BDF8", "#FFFFFF", "plumes", "Grue", trainee(c("#FFFFFF"), 0.15, 0.5, 0.25), sol("Anneau", 12, 0.7), impact(1, 0.5, 6, "plumes")))
pose(secte("Mendiants", "#F59E0B", "#92400E", "ondes", "Dragon", trainee(c("#F59E0B"), 0.4, 1.1, 0.35), sol("Anneau", 15, 0.9), impact(1.1, 1.2, 8, "pierre", 1)))
-- Grands clans
pose(secte("Peng", "#EF4444", "#F97316", "flammes", "Sabre", trainee(c("#EF4444"), 0.1, 1.5, 0.35), sol("Fissures", 15, 1.5), impact(1.3, 1.6, 14, "pierre")))
pose(secte("Namgung", "#2563EB", "#E0F2FE", "foudre", "Foudre", trainee(c("#2563EB"), 0.2, 0.8, 0.25), sol("Anneau", 14, 0.7), impact(1.4, 0.9, 10, "foudre")))
pose(secte("Tang", "#A855F7", "#84CC16", "brume", "Aiguilles", trainee(c("#84CC16"), 0.3, 0.3, 0.2), sol("Ondes", 11, 1.2), impact(0.5, 0.2, 6, "foudre"), { brumeBasse = true }))
pose(secte("Murong", "#1D4ED8", "#CBD5E1", "etoiles", "Etoiles", trainee(c("#CBD5E1"), 0.3, 0.8, 0.45), sol("Ondes", 15, 1.5), impact(0.9, 0.4, 12, "etoiles", 1)))
pose(secte("Zhuge", "#06B6D4", "#FDE047", "rune", "Bagua", trainee(c("#06B6D4"), 0.35, 0.8, 0.35), sol("Bagua", 17, 1.7, 1.2), impact(0.9, 0.5, 8, "rune"), { solCible = true }))
-- Culte, factions non orthodoxes et lointaines
pose(secte("Culte", "#FB923C", "#FEF3C7", "flammes", "FlammeSacree", trainee(c("#FB923C"), 0.25, 0.9, 0.35), sol("Anneau", 13, 0.8), impact(1, 0.7, 8, "flammes")))
pose(secte("HallMort", "#111827", "#6B7280", "brume", "Ames", trainee(c("#111827"), 0.15, 1, 0.7), sol("Ondes", 12, 1.1), impact(0.6, 0.4, 8, "ames"), { couleurPointe = c("#2DD4BF") }))
pose(secte("Sang", "#991B1B", "#1F2937", "sang", "Sang", trainee(c("#991B1B"), 0.1, 0.9, 0.5), sol("Flaque", 11, 1.6), impact(0.8, 0.7, 18, "sang")))
pose(secte("ForetVerte", "#166534", "#78350F", "feuilles", "Haches", trainee(c("#166534"), 0.25, 1.3, 0.25), sol("Fissures", 13, 1.3), impact(1, 1.4, 14, "ecorce")))
pose(secte("CoursDeau", "#0EA5E9", "#F0F9FF", "sang", "Vagues", trainee(c("#0EA5E9"), 0.25, 1, 0.5), sol("Ondes", 15, 1.3), impact(0.8, 0.5, 16, "gouttes")))
pose(secte("Glace", "#7DD3FC", "#FFFFFF", "givre", "Cristaux", trainee(c("#7DD3FC"), 0.2, 0.9, 0.4), sol("Flocon", 15, 1.8, 0.3), impact(1, 0.6, 14, "givre")))
pose(secte("Bete", "#D97706", "#EA580C", "ondes", "Griffes", trainee(c("#EA580C"), 0.2, 0.45, 0.3, 3), sol("Griffe", 12, 1.1), impact(1, 1.1, 8, "pierre")))
pose(secte("Soleil", "#FACC15", "#F97316", "flammes", "Soleil", trainee(c("#FACC15"), 0.15, 1.1, 0.35), sol("Soleil", 16, 1.3, 0.8), impact(1.4, 0.8, 10, "flammes")))
pose(secte("Potala", "#EA580C", "#FBBF24", "ondes", "Cloche", trainee(c("#FBBF24"), 0.35, 1, 0.3), sol("Ondes", 18, 1.4), impact(1.1, 0.9, 6, "rune", 2)))
pose(secte("Hao", "#4B5563", "#7F1D1D", "brume", "Ombre", trainee(c("#4B5563"), 0.45, 0.3, 0.12), sol("Aucun", 0, 0), impact(0.35, 0, 3, "foudre"), { sobre = true }))

-- Le chef du Culte et son héritier : Démon Céleste et Lune de Sang
V.Hauts.Culte = (secte("Culte", "#09090B", "#DC2626", "flammes", "Lune", trainee(c("#09090B"), 0, 1.4, 0.5), sol("Lune", 18, 1.7, -0.9), impact(1.3, 1.5, 14, "sombres"), { couleurPointe = c("#7C3AED"), bord = c("#DC2626") }))

function V.Get(id, haut) return id and (haut and V.Hauts[id] or V.Profils[id]) or nil end
return V
