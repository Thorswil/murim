-- Combat du dojo : tout est décidé ici, l'écran du joueur ne fait que demander.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")
local DataStoreService = game:GetService("DataStoreService")

local folder = ReplicatedStorage:WaitForChild("Murim")
local Config = require(folder:WaitForChild("Config"))
local Style = require(folder:WaitForChild("Style"))
local Build = require(folder:WaitForChild("Build"))
local Folk = require(folder:WaitForChild("Habitants"))
local Cultivation = require(folder:WaitForChild("Cultivation"))
-- Une seule partie à la fois : un second script du serveur écrirait dans les mêmes sauvegardes
if folder:GetAttribute("Ouvert") then
	warn("[Murim] Le jeu est installé en double : ce second serveur s'arrête. Recolle l'installateur une seule fois.")
	return
end
folder:SetAttribute("Ouvert", true)
local actionEvent = folder:WaitForChild("Action")
local stateEvent = folder:WaitForChild("State")
local fxEvent = folder:WaitForChild("Fx")
local workshop = folder:WaitForChild("Workshop")
local arena = Workspace:WaitForChild("MurimArena")
for _, o in ipairs(Workspace:GetChildren()) do if o ~= arena and o.Name == "MurimArena" then o:Destroy() end end
local fighters = arena:WaitForChild("Combattants")

local ANIM = {
	Light = "rbxassetid://522635514",
	Heavy = "rbxassetid://522638767",
	Run = "rbxassetid://913376220",
	Idle = "rbxassetid://507766388",
}

-- Le serveur est découpé en modules, rangés sous ce script (aucun joueur ne peut les lire). Chacun reçoit la même table S.
-- Une valeur se partage AVANT de charger le module qui s'en sert ; on ne remplace jamais une table partagée, on la remplit.
local S = {}
local function share(list) for k, v in pairs(list) do S[k] = v end end
local function part(name) return require(script:WaitForChild(name))(S) end

local ents = {} -- [Model] = combattant
local profiles = {} -- [Player] = techniques, arme, couleur
local buckets = {}

-- Ce que le joueur possède en ville : tenue, armure, pilules, coffre, manuels, épées forgées
local town = {}
function town.fresh()
	return { Owned = {}, Armours = { false, false, false }, Armour = 0, Pills = { Sang = 0, Qi = 0, Tigre = 0, Purge = 0 }, Pure = {}, Bank = 0, BankDay = 0, Manuals = {}, PayDay = 0, SearchAt = 0, Blades = {}, Hold = 0, Smith = 0 }
end
function town.unpack(data, int)
	local w = town.fresh()
	if type(data) ~= "table" then return w end
	local function map(v) return type(v) == "table" and v or {} end
	for id in pairs(Config.Outfits) do w.Owned[id] = int(map(data.Owned)[id], 0, 100) end
	w.Outfit = w.Owned[data.Outfit or ""] and data.Outfit or nil
	for i = 1, #Config.Armours do w.Armours[i] = map(data.Armours)[i] == true end
	w.Armour = int(data.Armour, 0, #Config.Armours) or 0
	if not w.Armours[w.Armour] then w.Armour = 0 end
	for _, id in ipairs(Config.PillOrder) do w.Pills[id] = int(map(data.Pills)[id], 0, Config.MaxPills) or 0 end
	for _, id in ipairs(Config.PillOrder) do w.Pure[id] = int(map(data.Pure)[id], 0, w.Pills[id]) end
	w.Bank, w.BankDay = int(data.Bank, 0, Config.MaxBank) or 0, int(data.BankDay, 0, 1e6) or 0
	w.PayDay, w.SearchAt = int(data.PayDay, 0, 1e6) or 0, int(data.SearchAt, 0, os.time() + Config.SearchDelay) or 0
	for _, m in ipairs(Config.Manuals) do w.Manuals[m.Id] = map(data.Manuals)[m.Id] == true or nil end
	local function blade(b)
		b = map(b)
		local metal, shape, color = int(b.Metal, 1, #Config.Metals), int(b.Shape, 1, #Config.Shapes), int(b.Color, 1, #Config.Colors)
		return metal and shape and color and type(b.Name) == "string" and { Metal = metal, Shape = shape, Color = color, Name = b.Name } or nil
	end
	for i = 1, Config.MaxBlades do
		local b = blade(map(data.Blades)[i])
		if b then
			b.Quality = int(data.Blades[i].Quality, 1, 100) or 1
			table.insert(w.Blades, b)
		end
	end
	w.Hold, w.Smith = int(data.Hold, 0, #w.Blades) or 0, int(data.Smith, 0, 100000) or 0
	w.Anvil = blade(data.Anvil)
	if w.Anvil then
		local kept = data.Anvil.Steps == 4 -- les lames commencées avant la forge en quatre gestes repartent du feu
		w.Anvil.Steps = 4
		w.Anvil.Hits = kept and int(data.Anvil.Hits, 0, Config.ForgeHits - 1) or 0
		w.Anvil.Score = kept and type(data.Anvil.Score) == "number" and data.Anvil.Score == data.Anvil.Score and math.clamp(data.Anvil.Score, 0, 90) or 0
	end
	w.Constitution = type(data.Constitution) == "string" and Config.Constitutions[data.Constitution] and data.Constitution or nil
	return w
end
-- L'épée forgée tenue en main, s'il y en a une
function town.martial(p)
	local total = Config.Martial(p.techs, p.body.Level)
	p.slots = math.max(p.slots, Config.SlotsFor(total)) -- une place ouverte ne se referme jamais
	return total
end
-- Touches choisies par le joueur : seulement celles qui diffèrent de la normale
function town.keys(data)
	local out, used = {}, {}
	if type(data) ~= "table" then return out end
	for _, id in ipairs(Config.KeyOrder) do
		local key = data[id]
		if type(key) == "string" and #key <= 20 and string.match(key, "^%w+$") and not table.find(Config.KeyTaken, key) and key ~= Config.KeyActions[id][2] and not used[key] then
			out[id], used[key] = key, true
		end
	end
	return out
end
function town.light(e, on)
	e.light = on or nil
	e.model:SetAttribute("Leger", on)
end
local brain = { fight = function() return false end, far = function() return false end, element = function() end, dot = function() end, getResist = function() return 1 end } -- techniques des combattants du jeu : module Combat
-- Ralentir un adversaire quelques secondes
function town.slow(b, seconds, element) -- element : "Gel" si c'est le froid qui retient
	seconds *= brain.getResist(b, "Slow") * (element == "Gel" and brain.getResist(b, "Gel") or 1)
	if seconds <= 0 then return end
	local t = Workspace:GetServerTimeNow()
	b.slowed = math.max(b.slowed or 0, t + seconds)
	if b.player then return town.confort.ail(b, element == "Gel" and "Gel" or "Ralenti", b.slowed - t) end -- en privé : son écran ralentit ses pas
	b.pace = b.pace or b.hum.WalkSpeed
	b.hum.WalkSpeed = b.pace * 0.5
	task.delay(seconds + 0.05, function()
		if Workspace:GetServerTimeNow() >= b.slowed and b.pace then b.hum.WalkSpeed, b.pace = b.pace, nil end
	end)
end
town.factions = require(folder:WaitForChild("Factions"))
function town.demonic(p) return not (p.spy and p.spy.Mole) and town.factions.Demonic(p.faction, p.line) or nil end
-- La matière de son Qi, et la lueur de son arme en plein combat. On montre la force affichée, jamais la vraie : un souffle caché ne brille pas.
function town.glow(e, p)
	local c, t = p.cultivation, Workspace:GetServerTimeNow()
	local soul = Config.QiOf(p)
	local shown = c.MaskedRealm or c.Realm
	local glow = not c.StealthActive and not e.sheathed and t < (e.fought or 0) + 8 and (shown >= 5 and 2 or shown >= 4 and 1) or nil
	if e.model:GetAttribute("Souffle") ~= soul then e.model:SetAttribute("Souffle", soul) end
	if e.model:GetAttribute("Lame") ~= glow then e.model:SetAttribute("Lame", glow) end
	-- Haut : Qi du Démon Céleste, pour le chef et l'héritier. Sobre : souffle caché, aura masquée ou couleurs cachées, l'écran atténue ses effets
	local high = soul == "Culte" and town.demonic(p) or nil
	local d = p.discret or {}
	local plain = (c.StealthActive or c.MaskedRealm and c.MaskedRealm < c.Realm or d.Tenue or d.Embleme) and true or nil
	if e.model:GetAttribute("Haut") ~= high then e.model:SetAttribute("Haut", high) end
	if e.model:GetAttribute("Sobre") ~= plain then e.model:SetAttribute("Sobre", plain) end
end
function town.blade(p, weaponId) return weaponId == "Epee" and p.town.Blades[p.town.Hold] or nil end
local law = { guards = {}, health = {} } -- gardes, prison, recherchés : voir plus bas
local quarters = { shop = function() end, beat = function() end, calm = function() return 1 end } -- bâtiments utiles des sectes : module Quartiers
local voie, portes, ombres, fiefs = {}, {}, {}, { hostile = function() end, friend = function() return false end } -- cultivation et factions : modules branchés plus bas

local function now() return Workspace:GetServerTimeNow() end

local function allow(player, key, rate, burst)
	local b = buckets[player]
	if not b then return false end
	local t = os.clock()
	local e = b[key]
	if not e then
		e = { n = burst, t = t }
		b[key] = e
	end
	e.n = math.min(burst, e.n + (t - e.t) * rate)
	e.t = t
	if e.n < 1 then return false end
	e.n -= 1
	return true
end

local function inRing(pos)
	local d = pos - Config.RingCenter
	return Vector3.new(d.X, 0, d.Z).Magnitude <= Config.RingRadius
end

local function alive(e)
	return e and e.model.Parent and e.root.Parent and e.hum.Health > 0
end

local function flat(a, b) return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end

-- Le joueur est-il sur le terrain de sa secte ?
local function atHQ(e)
	local p = e.player and profiles[e.player]
	local land = p and p.land
	return land ~= nil and flat(e.root.Position, Vector3.new(land.X, 0, land.Z)) <= land.Half + 17 and math.abs(e.root.Position.Y - land.Y) < 60
end

local function newEnt(model, hum, root, player)
	local e = {
		model = model, hum = hum, root = root, player = player,
		qi = Config.MaxQi, blocking = false, blockStart = 0,
		stun = 0, busy = 0, cast = 0, invuln = 0, reduce = 0, dodge = 0,
		stamina = 100, buffer = "", starts = {}, lastKey = 0, meditating = false, token = 0, tracks = {},
	}
	ents[model] = e
	return e
end

local function play(e, kind, speed)
	local track = e.tracks[kind]
	if not track then
		local animator = e.hum:FindFirstChildOfClass("Animator")
		if not animator then
			if e.player then return end
			animator = Instance.new("Animator")
			animator.Parent = e.hum
		end
		local anim = Instance.new("Animation")
		anim.AnimationId = ANIM[kind]
		local ok, result = pcall(function() return animator:LoadAnimation(anim) end)
		if not ok then return end
		track = result
		track.Priority = (kind == "Run" and Enum.AnimationPriority.Movement)
			or (kind == "Idle" and Enum.AnimationPriority.Idle)
			or Enum.AnimationPriority.Action
		track.Looped = kind == "Run" or kind == "Idle"
		e.tracks[kind] = track
	end
	if track.Looped and track.IsPlaying then return end
	track:Play(0.08, 1, speed or 1)
end

local function pop(target, text, style)
	fxEvent:FireAllClients("pop", { Pos = target.root.Position + Vector3.new(0, 3, 0), Text = text, Style = style })
end

local function maxQi(e)
	if e.qiMax then return e.qiMax end -- combattant du jeu
	local p = e.player and profiles[e.player]
	return Config.MaxQi + (p and p.elixir and Config.Elixir.Qi or 0) + (p and p.birth and p.birth.Origin == "Famille" and 10 or 0) + (p and Config.HasRead(p.read, "Qi") and Config.GrimoireQi or 0) + (p and Cultivation.QiBonus(p.cultivation) or 0) + Config.BodyFx(p, "Qi", 0)
end
-- Le Qi ne part qu'à son propriétaire : lisible de tous, son maximum trahirait un royaume masqué
function town.qi(e)
	local q, max = math.floor(e.qi), maxQi(e)
	if q == e.qiSent and max == e.qiMaxSent then return end
	e.qiSent, e.qiMaxSent = q, max
	fxEvent:FireClient(e.player, "qi", q, max)
end
local function setQi(e, value)
	e.qi = math.clamp(value, 0, maxQi(e))
	if e.player then town.qi(e) end
end

local function setStamina(e, value)
	local p = profiles[e.player]
	local max = Config.MaxStamina(p and p.body.Level or 0)
	e.stamina = math.clamp(value, 0, max)
	e.player:SetAttribute("Endurance", math.floor(e.stamina))
	e.player:SetAttribute("EnduranceMax", max)
end

local function stopMeditating(e)
	if e.meditating then
		e.meditating = false
		e.model:SetAttribute("Medite", false)
		if e.player then e.player:SetAttribute("Medite", false) end
	end
end

local function stopClimbing(e)
	if e.climbing then
		e.climbing = false
		e.model:SetAttribute("Grimpe", false)
	end
end

local function stun(e, seconds)
	e.stun = math.max(e.stun, now() + seconds)
	e.token += 1 -- annule le coup en préparation
	e.cast = 0
	e.blocking = false
	stopMeditating(e)
	stopClimbing(e)
	e.model:SetAttribute("Etourdi", e.stun)
	e.model:SetAttribute("Garde", false)
end

local function push(target, from, force)
	if target.static or force <= 0 then return end
	local d = target.root.Position - from
	d = Vector3.new(d.X, 0, d.Z)
	if d.Magnitude < 0.1 then return end
	local v = d.Unit * force + Vector3.new(0, force * 0.25, 0)
	if target.player then
		fxEvent:FireClient(target.player, "push", v)
	else
		target.root.AssemblyLinearVelocity = v
	end
end

local function hostile(a, b)
	if a == b or not alive(b) then return false end
	local side = fiefs.hostile(a, b)
	if side ~= nil then return side end
	if not a.player and not b.player then return false end
	if a.player and b.player then
		if inRing(a.root.Position) and inRing(b.root.Position) then return true end -- le cercle du dojo est fait pour ça
		return not town.band.mates(a.player, b.player) and law.outlaw(a, b)
	end
	if a.law then return b.player == a.law and law.jailed(profiles[b.player]) == false end -- un garde n'en veut qu'à son fuyard
	return true
end

-- Lève la garde dès que possible tant que la touche est tenue
local function raiseGuard(e)
	local t = now()
	if not e.guard or e.blocking or e.climbing or t < e.stun or t < e.busy or t < e.cast then return end
	-- Parade parfaite seulement si la touche vient d'être pressée, et pas en la martelant
	local fresh = t - e.guardAt <= 0.2 and t - (e.lastBlock or 0) > 0.6
	e.blockStart = fresh and t or t - 1
	if fresh then e.lastBlock = t end
	e.blocking = true
	e.model:SetAttribute("Garde", true)
end

-- Interdits de la secte : un bonus tant qu'ils sont respectés
local function keepsBan(e, id)
	local p = e.player and profiles[e.player]
	return p and p.sect and p.sect.Ban == id and now() > p.banBroken
end
local function breakBan(e, id)
	local p = e.player and profiles[e.player]
	if not (p and p.sect and p.sect.Ban == id) then return end
	if now() > p.banBroken then
		fxEvent:FireClient(e.player, "tell", "Interdit brisé : bonus perdu " .. Config.BanPenalty .. " s")
	end
	p.banBroken = now() + Config.BanPenalty
end

-- Renvoie true si le coup touche vraiment
-- Tuto : avance l'objectif en cours s'il s'agit bien de celui-là
local birth = {}
function birth.step(player, id, amount)
	local p = profiles[player]
	local goal = p and p.loaded and not p.birth and Config.Tuto[p.tuto]
	if not goal or goal.Id ~= id then return end
	p.tutoN += amount
	if p.tutoN >= goal.Need then
		p.tuto, p.tutoN = p.tuto + 1, 0
		-- Le maître est peut-être déjà battu
		if Config.Tuto[p.tuto] and Config.Tuto[p.tuto].Id == "Maitre" and p.seal then p.tuto += 1 end
		p.dirty = true
		fxEvent:FireClient(player, "tell", Config.Tuto[p.tuto] and "Bien ! " .. Config.Tuto[p.tuto].Text or "Le tuto est fini : la Porte du murim s'ouvre dans la cour")
	end
	birth.show(player, p)
end
function birth.show(player, p)
	player:SetAttribute("Tuto", p.birth and 0 or p.tuto)
	player:SetAttribute("TutoN", math.floor(p.tutoN))
end

-- La posture : pleine, elle cède, et la garde s'ouvre en grand
function town.strain(b, amount)
	local t, k = now(), Config.Posture
	if b.static or not alive(b) or t < (b.broken or 0) then return end
	b.posture, b.postureAt = (b.posture or 0) + amount * 100 / (b.player and 100 or k.Tiers[b.tier or b.boss and 3 or 1]), t
	if b.posture >= 100 then
		b.posture, b.broken = 0, t + k.Break
		stun(b, k.Break)
		pop(b, "Garde brisée !", "break")
		fxEvent:FireAllClients("perfect", { Kind = "Brise", On = b.model, Pos = b.root.Position })
	end
	b.model:SetAttribute("Posture", math.floor(b.posture))
end
-- Parade ou esquive au bon moment : l'autre est ouvert, le prochain coup part plus fort
function town.perfect(b, a, kind)
	b.counter = now() + Config.CounterTime
	setQi(b, b.qi + (kind == "Parade" and 15 or 10))
	stun(a, kind == "Parade" and 1.1 or a.boss and 0.35 or 0.6)
	town.strain(a, Config.Posture[kind == "Parade" and "Parry" or "Dodge"])
	fxEvent:FireAllClients("perfect", { Kind = kind, By = b.model, On = a.model, Pos = b.root.Position + b.root.CFrame.LookVector * 2 })
end

local function strike(a, b, damage, opts)
	local t = now()
	local bp = b.player and profiles[b.player]
	if t < b.invuln or (bp and bp.god) then
		if b.dodgeAt and t - b.dodgeAt <= Config.DodgeWindow and not (bp and bp.god) then
			b.dodgeAt = nil -- une seule récompense par esquive
			a.fought, b.fought = t, t
			pop(b, "Esquive parfaite !", "parry")
			town.perfect(b, a, "Esquive")
			return false
		end
		pop(b, "Esquive", "info")
		return false
	end
	local still = b.meditating -- surpris en pleine méditation : coup critique, sans défense possible
	stopMeditating(b)
	a.fought, b.fought = t, t -- même paré, un coup reste un combat : cinq secondes avant de pouvoir méditer
	local toA = a.root.Position - b.root.Position
	toA = Vector3.new(toA.X, 0, toA.Z)
	local facing = toA.Magnitude < 0.1 or b.root.CFrame.LookVector:Dot(toA.Unit) > 0
	if not facing and not b.static then breakBan(a, "Dos") end
	if keepsBan(a, "Esquive") then damage *= 1.1 end
	if keepsBan(b, "Dos") then damage *= 0.9 end
	if a.player and b.hitBy then b.hitBy[a.player] = true end
	if a.player and b.player and not inRing(b.root.Position) then
		b.huntedBy = b.huntedBy or {}
		b.huntedBy[a.player] = t + 25
	end
	if a.player and b.law then
		local pa = profiles[a.player]
		if pa and (pa.guardHit or 0) < t then
			pa.guardHit = t + 6
			if b.house then
				law.offend(a.player, pa, b.house, 5)
				law.avenge(a.player, pa, b.house, 1)
			else
				law.crime(a.player, pa, Config.Crimes.Garde, 1, "Tu résistes à la garde")
				law.chase(a.player, pa, 1)
			end
		end
	end
	local blocked = false
	if b.blocking and facing then
		if t - b.blockStart <= Config.ParryWindow * (bp and bp.town.Manuals.Faucon and 1.25 or 1) then
			if b.player then birth.step(b.player, "Parer", 1) end
			local back = bp and Config.ArtFx(bp.art, "Parry", 0) or 0
			back = math.floor(back * (a.veil or 1) + 0.5)
			if back > 0 and not a.static and a.hum.Health > back + 1 then
				a.hum:TakeDamage(back)
				pop(a, "Rendu  " .. back, "tech")
			end
			pop(b, "Parade parfaite !", "parry")
			fxEvent:FireAllClients("spark", { Pos = b.root.Position + b.root.CFrame.LookVector * 2, Perfect = true })
			town.perfect(b, a, "Parade")
			return false
		elseif opts.Break or (b.player and b.qi < 6) then
			stun(b, 0.9)
			damage *= 0.7
			pop(b, "Garde brisée !", "break")
		else
			damage *= 0.25
			setQi(b, b.qi - 6) -- tenir la garde use le Qi
			blocked = true
			if b.player then birth.step(b.player, "Parer", 1) end
			fxEvent:FireAllClients("spark", { Pos = b.root.Position + b.root.CFrame.LookVector * 2 })
		end
	elseif opts.Stun and opts.Stun > 0 then
		stun(b, b.boss and opts.Stun * 0.5 or opts.Stun)
	end
	if still then
		damage *= Config.MeditCrit
		pop(b, "Coup critique !", "break")
	end
	if t < (a.fury or 0) then damage *= a.furyPower end
	if b.air then town.eveil.land(b, "Touché : l'air se dérobe") end
	if t < (b.broken or 0) then damage *= Config.Posture.Power end
	if t < (a.counter or 0) then
		a.counter = nil
		damage *= Config.CounterPower
	end
	if t < b.reduce then damage *= 0.5 end
	if bp then damage *= town.formations.guard(b) end
	if bp then damage *= Config.ArtFx(bp.art, "Taken") end
	if bp and not opts.Tech then damage *= Config.BodyFx(bp, "Taken", 1) end
	local ap = a.player and profiles[a.player]
	-- L'écart de royaume ne compte que pour les techniques, et seulement du plus fort vers le plus faible (vrais royaumes : frapper trahit un souffle masqué)
	local gap = ap and bp and opts.Purse and Config.GapPower(ap.cultivation.Realm - bp.cultivation.Realm) or 1
	if ap then
		local c = ap.cultivation
		damage *= gap
		damage *= Cultivation.Force(c) * Cultivation.AuraPower(c)
		if c.KillingIntent then damage *= 1.08 end
		if ap.weapon == "Epee" or opts.Sword then damage *= Cultivation.SwordPower(c) * Config.BodyFx(ap, "Sword", 1) end
		if opts.Tech then damage *= Config.BodyFx(ap, "QiPower", 1) end
		if a.hum.Health < a.hum.MaxHealth * Config.LowHp then damage *= Config.BodyFx(ap, "LowHp", 1) end
		if (opts.Tech or opts.Heavy) and not c.StealthActive and (c.MaskedRealm or c.Realm) >= 5 then
			local col = opts.Color or Config.Colors[ap.color].Color
			fxEvent:FireAllClients("ring", b.root.Position, col, 1, 6, 0.35)
		end
		voie.fought(a.player)
	end
	if ap then
		if ap.art and b.hum.Health < b.hum.MaxHealth * 0.3 then damage *= Config.ArtFx(ap.art, "Edge") end
		local leech = (ap.art and Config.ArtFx(ap.art, "Leech", 0) or 0) + Config.BodyFx(ap, "Leech", 0)
		if leech > 0 and not b.static then a.hum.Health = math.min(a.hum.MaxHealth, a.hum.Health + damage * leech * (a.veil or 1)) end
	end
	a.fought, b.fought = t, t
	a.useAt, b.useAt = t, t
	if bp then
		local armour = Config.Armours[bp.town.Armour]
		if armour then damage *= 1 - armour.Guard end
		town.wear(b, bp, damage)
		damage *= b.veil or 1
	end
	damage = math.max(1, math.floor(damage + 0.5))
	-- Le plafond compte tout le lancer, bonus compris : ses trois frappes ensemble ne retirent jamais plus que le plafond du palier
	if bp and opts.Purse then
		local full, purse = b.hum.MaxHealth, opts.Purse[b]
		if not purse then
			purse = { Done = 0, Start = b.hum.Health }
			opts.Purse[b] = purse
		end
		local left = math.huge
		if opts.Cap and Config.CapTotal then
			-- Grand écart : le royaume dépasse le plafond. Sous une Défense, il se réduit de moitié : sinon les 50 % ne se verraient pas sur les gros coups
			local lift = gap > 1 and gap * Cultivation.Force(ap.cultivation) * Cultivation.AuraPower(ap.cultivation) or 1
			left = math.floor(full * opts.Cap / 100 * lift * (t < b.reduce and 0.5 or 1)) - purse.Done
		end
		if gap > 1 and purse.Start >= full * Config.Gap.Full then left = math.min(left, math.floor(b.hum.Health - full * Config.Gap.Floor)) end
		damage = math.max(0, math.min(damage, left))
		purse.Done += damage
	end
	if b.static then
		b.hum.Health = math.max(1, b.hum.Health - damage)
		b.lastHit = t
		if a.player then
			birth.step(a.player, "Frapper", 1)
			if not opts.Tech then town.eveil.dummy(a, opts.Heavy) end
		end
	elseif law.fall(a, b, damage) then
		pop(b, "Arrêté !", "break")
		return true
	else
		b.hum:TakeDamage(damage)
	end
	pop(b, blocked and "Bloqué  " .. damage or tostring(damage), blocked and "block" or opts.Tech and "tech" or "hit")
	push(b, a.root.Position, (opts.Knock or 0) * (blocked and 0.3 or 1))
	town.strain(b, Config.Posture[opts.Tech and "Tech" or opts.Heavy and "Heavy" or "Light"] * (blocked and Config.Posture.Guard or 1))
	fxEvent:FireAllClients("impact", {
		Pos = b.root.Position, Color = opts.Color, Final = b.hum.Health <= 0 and not b.static, By = a.model, On = b.model, Qi = opts.Qi,
	})
	return true
end

-- Cibles devant l'attaquant, de la plus proche à la plus lointaine
local function findTargets(a, range, angle, max)
	local origin, look = a.root.Position, a.root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
	local minDot = math.cos(math.rad(math.min(angle, 360) / 2))
	local list = {}
	for _, b in pairs(ents) do
		if hostile(a, b) then
			local d = b.root.Position - origin
			local h = Vector3.new(d.X, 0, d.Z)
			if math.abs(d.Y) < 7 and h.Magnitude <= range + 1.5 then
				if angle >= 360 or h.Magnitude < 2.5 or h.Unit:Dot(flat) >= minDot then
					table.insert(list, { e = b, d = h.Magnitude })
				end
			end
		end
	end
	table.sort(list, function(x, y) return x.d < y.d end)
	local out = {}
	for i = 1, math.min(max, #list) do out[i] = list[i].e end
	return out
end

-- Un geste propre à l'arme tenue ; les coups rapprochés s'enchaînent
function town.swing(e, heavy, wind, rest)
	local t = now()
	e.chain = t - (e.swungAt or 0) < 1.3 and e.swungHeavy == heavy and (e.chain or 0) + 1 or 1
	e.swungAt, e.swungHeavy = t, heavy
	fxEvent:FireAllClients("swing", { Model = e.model, Heavy = heavy, N = e.chain, Wind = wind, Rest = rest })
end
local function basicAttack(e, heavy, weaponId)
	local w = Config.Weapons[weaponId]
	local t = now()
	if t < e.busy or t < e.stun or t < e.cast then return end
	local duration = heavy and w.HeavyTime or w.LightTime
	local p = profiles[e.player]
	local power = Config.BodyPower(p.body.Level) * (p.relic and weaponId == "Epee" and not town.blade(p, weaponId) and Config.Relic.Basic or 1) * (weaponId ~= "Poing" and 1 + Config.ForgePower * p.forge or 1)
	local blade = town.blade(p, weaponId)
	if blade then power *= 1 + Config.BladePower(blade) end
	if heavy and p.town.Manuals.Paume then power *= 1.08 end
	if t < (p.tiger or 0) then power *= Config.TigerPower end
	if p.art then
		local kind = heavy and "Heavy" or "Light"
		power *= Config.ArtFx(p.art, kind) * Config.ArtFx(p.art, weaponId) * Config.ArtFx(p.art, kind .. weaponId)
	end
	local venom, burn, slow = heavy and Config.ArtFx(p.art, "Poison", 0) or 0, heavy and Config.ArtFx(p.art, "Brulure", 0) or 0, heavy and Config.ArtFx(p.art, "Slow", 0) or 0
	e.busy = t + duration
	e.blocking = false
	e.model:SetAttribute("Garde", false)
	e.token += 1
	local token = e.token
	town.swing(e, heavy, duration * 0.35, duration * 0.65)
	task.delay(duration * 0.35, function()
		if e.token ~= token or not alive(e) then return end
		fxEvent:FireAllClients("slash", {
			CF = e.root.CFrame, Range = w.Range, Angle = heavy and 120 or 80, Heavy = heavy, Weapon = weaponId, Model = e.model,
		})
		for _, b in ipairs(findTargets(e, w.Range, 100, heavy and 3 or 1)) do
			local hit = strike(e, b, (heavy and w.Heavy or w.Light) * power, { Stun = heavy and 0.4 or 0.12, Knock = heavy and 22 or 4, Heavy = heavy, Sword = weaponId == "Epee" })
			if hit then setQi(e, e.qi + (heavy and 8 or 5) + Config.ArtFx(p.art, "Qi", 0)) end
			if hit and slow > 0 and not b.static then town.slow(b, slow, Config.QiAttr[p.art] and Config.QiAttr[p.art].Element) end
			if hit and venom > 0 then brain.dot(b, "Poison", venom, 3, 1, "Poison", e) end
			if hit and burn > 0 then brain.dot(b, "Brulure", burn, 3, 1, "Brûlure", e) end
			if e.token ~= token then break end
		end
		law.hit(e, w.Range, 100, (heavy and w.Heavy or w.Light) * power, heavy and 3 or 1)
	end)
end

------------------------------------------------------------------
-- Techniques
------------------------------------------------------------------
local function sendState(player)
	local p = profiles[player]
	if not p then return end
	town.martial(p)
	local list = {}
	for i = 1, Config.Slots do
		local s = p.techs[i]
		if s then
			table.insert(list, {
				Slot = i, Name = s.Name, Weapon = s.Weapon, Principle = s.Principle, Flaw = s.Flaw, Stats = s.Stats, Seq = s.Seq, Start = s.Start,
				Shape = s.Shape, Style = s.Style, Book = s.Book, Base = s.Base, Vfx = s.Vfx, Mastery = s.Mastery, Ready = s.Ready, CooldownTime = s.CooldownTime,
			})
		end
	end
	player:SetAttribute("Couleur", p.color)
	stateEvent:FireClient(player, { Techs = list, Weapon = p.weapon, Color = p.color, Soul = Config.QiOf(p), High = town.demonic(p), Sect = p.sect, Seal = p.seal, Land = p.land, Build = p.build, Body = p.body, Relic = p.relic, Elixir = p.elixir,
		Pieces = p.pieces, Size = p.size, Look = p.look, Craft = p.craft, Birth = p.birth, Now = os.time(),
		Rep = p.rep, Mission = p.mission, Seen = p.seen, Forge = p.forge, Town = p.town, Rested = p.rested, Keys = p.keys, Slots = p.slots, Martial = town.martial(p), Arts = p.arts, Art = p.art,
		Cult = p.cultivation, Faction = p.faction, Line = p.line, Fiefs = p.fiefs, Racket = p.racket, Passes = p.passes, Met = p.met, Spy = p.spy, Read = p.read, Lore = p.lore, Learn = town.savoir.view(p), Arcanes = p.arcanes, Arcane = p.arcane, ArcaneAt = p.arcaneAt, Scrolls = p.scrolls, Hermits = p.hermits, Mazes = p.mazes, Quests = p.quests, Discret = p.discret, Speed = Cultivation.Speed(p.cultivation) * Config.BodyFx(p, "Move", 1), Rush = Cultivation.Rush(p.cultivation), Jump = Cultivation.Jump(p.cultivation), Veil = p.ent and p.ent.veil })
end

-- Après un moment important, on n'attend pas la prochaine sauvegarde automatique
local function saveSoon(p)
	p.dirty = true
	p.nextSave = math.min(p.nextSave or math.huge, os.clock() + 7)
end

local function tell(player, text) fxEvent:FireClient(player, "tell", text) end
town.said = tell

local function gainMastery(player, tech, weaponId)
	local m = tech.Mastery[weaponId]
	if m.Stars >= Config.MaxStars then return end
	local p = profiles[player]
	local gain = p.birth and Config.Talents[p.birth.Talent].Gain * (p.birth.Origin == "Disciple" and 1.25 or 1) or 1
	if os.time() < p.rested then gain *= Config.RestGain end
	if Config.HasRead(p.read, "Maitrise") then gain *= Config.GrimoireGain end
	if weaponId == "Epee" then gain *= Config.BodyFx(p, "SwordGain", 1) end
	m.Xp += (p.sect and p.sect.Weapon == weaponId and 2 or 1) * gain -- la voie de la secte s'apprend deux fois plus vite
	if p.ent and atHQ(p.ent) then m.Xp += p.build.Dojo end
	p.dirty = true
	if m.Xp >= 4 * m.Stars then
		m.Xp = 0
		m.Stars += 1
		local forms = Config.FormText(tech, m.Stars)
		tell(player, tech.Name .. " : " .. m.Stars .. (m.Stars == Config.MaxStars and " étoiles, maîtrise totale !" or " étoiles") .. (forms and ", " .. forms or ""))
	end
end

local function castTechnique(e, tech)
	local player, p = e.player, profiles[e.player]
	local t = now()
	if t < e.stun or t < e.cast then return end
	if voie.sealed(p) then
		tell(player, "Déviation de Qi : ton souffle ne répond plus (" .. math.ceil(p.qiSeal - t) .. " s)")
		return
	end
	if t < tech.Ready then
		tell(player, tech.Name .. " n'est pas encore prête")
		return
	end
	local weaponId = p.weapon
	local mastery = tech.Mastery[weaponId]
	-- Une technique se réapprend avec chaque arme
	if mastery.Stars == 0 then
		if e.qi < 8 then
			tell(player, "Pas assez de Qi")
			return
		end
		setQi(e, e.qi - 8)
		tech.Ready = t + 1
		tech.CooldownTime = 1
		mastery.Xp += p.sect and p.sect.Weapon == weaponId and 2 or 1
		p.dirty = true
		local need = Config.LearnNeed(p.build.Biblio)
		if mastery.Xp >= need then
			mastery.Stars, mastery.Xp = 1, 0
			tell(player, tech.Name .. " apprise : " .. Config.Weapons[weaponId].Name .. " !")
		else
			tell(player, "Tu cherches le geste : " .. mastery.Xp .. " / " .. need)
		end
		town.swing(e, false, 0.2, 0.3)
		sendState(player)
		return
	end
	local r = Config.Compute(tech, weaponId, mastery.Stars)
	if e.qi < r.Cost then
		tell(player, "Pas assez de Qi")
		return
	end
	local blade, cap = town.blade(p, weaponId), Config.CapOf(tech)
	if blade then r.Damage = math.min(cap, r.Damage * (1 + Config.BladePower(blade) * 0.7)) end
	if p.relic and weaponId == "Epee" and not blade then r.Damage = math.min(cap, r.Damage * Config.Relic.Tech) end
	r.Damage = math.min(cap, r.Damage * Config.ArtFx(p.art, "Tech"))
	r.Cooldown *= Config.ArtFx(p.art, "Cool")
	setQi(e, e.qi - r.Cost)
	if r.SelfDamage > 0 then e.hum.Health = math.max(1, e.hum.Health - r.SelfDamage * (e.veil or 1)) end
	tech.Ready = t + r.Cooldown
	tech.CooldownTime = r.Cooldown
	e.blocking = false
	e.model:SetAttribute("Garde", false)
	e.token += 1
	local token = e.token
	e.cast = t + r.Windup + 0.15 + 0.14 * (r.Hits - 1)
	e.busy = e.cast
	local soul = Config.QiOf(p)
	local look = town.savoir.vfx(p, tech) -- le style choisi ne change que l'image
	local color = look and Config.QiLook(look, town.demonic(p)).Main or Config.Colors[p.color].Color -- l'art porté donne sa couleur au Qi
	-- Chaque lancer enchaîne sur la forme suivante, parmi celles que l'on connaît
	local forms, all = Config.Forms(tech, mastery.Stars)
	local name, seed, part = tech.Name, Style.Seed(tech.Style, player.UserId), forms and forms / all or nil
	if forms then
		tech.Form = (tech.Form or 0) % forms + 1
		name ..= ", " .. (tech.Form == 1 and "1re" or tech.Form .. "e") .. " forme"
		seed = (seed + (tech.Form - 1) * 104729) % 2147483647
	end
	fxEvent:FireAllClients("cast", {
		Qi = look, Part = part,
		Model = e.model, Name = name, Color = color, Time = r.Windup, Full = mastery.Stars >= Config.MaxStars,
		Seed = seed, Hits = r.Hits,
	})
	sendState(player)
	task.delay(r.Windup, function()
		if e.token ~= token or not alive(e) then return end
		if tech.Principle == "Fluide" then
			e.invuln = now() + 0.35
			fxEvent:FireClient(player, "dash", { Speed = 65 * Cultivation.Speed(p.cultivation), Time = 0.2, Forward = true })
		elseif tech.Principle == "Defense" then
			e.reduce = now() + 3
			fxEvent:FireAllClients("shield", { Model = e.model, Color = color, Time = 3 })
		end
		local landed, purse = false, {} -- purse : ce que ce lancer a déjà retiré à chacun
		for i = 1, r.Hits do
			if e.token ~= token or not alive(e) then break end
			fxEvent:FireAllClients("tech", {
				Model = e.model, CF = e.root.CFrame, Range = r.Range, Angle = r.Angle, Color = color, Qi = look, Part = part, Principle = tech.Principle,
				Seed = seed, Shape = tech.Shape, Index = i, Full = mastery.Stars >= Config.MaxStars,
			})
			for _, b in ipairs(findTargets(e, r.Range, r.Angle, r.Targets)) do
				local hit = strike(e, b, r.Damage / r.Hits, {
					Break = r.Break, Knock = r.Knock, Stun = 0.35, Tech = true, Color = color, Qi = look, Purse = purse, Cap = cap, Sword = weaponId == "Epee",
				})
				if hit and i == 1 then brain.element(e, b, soul) end
				landed = landed or hit
				if e.token ~= token then break end
			end
			law.hit(e, r.Range, r.Angle, r.Damage / r.Hits, r.Targets)
			if i < r.Hits then task.wait(0.14) end
		end
		if landed and profiles[player] then
			gainMastery(player, tech, weaponId)
			sendState(player)
		end
	end)
end

local function pressKey(e, key, start)
	local p = profiles[e.player]
	local t = now()
	if not p.jail and t >= e.stun and not e.climbing then town.draw(e) end
	if key == "P" then
		e.guard, e.guardAt = true, t -- retenu même si on est étourdi ou en plein coup
	end
	if t < e.stun or e.climbing then return end
	if p.jail then return end
	stopMeditating(e)
	if key ~= "P" and p.sect and p.sect.Weapon ~= p.weapon then breakBan(e, "Arme") end
	if t - e.lastKey > Config.ComboWindow then e.buffer, e.starts = "", {} end
	e.lastKey = t
	e.buffer = string.sub(e.buffer .. key, -Config.MaxSeq)
	table.insert(e.starts, type(start) == "string" and Config.Starts[start] and start or "Neutre")
	while #e.starts > #e.buffer do table.remove(e.starts, 1) end
	local tech, more = Config.Match(p.techs, e.buffer, e.starts)
	local waiting = e.pending
	e.pending = nil
	local function go(which)
		e.pending, e.buffer, e.starts = nil, "", {}
		castTechnique(e, which)
	end
	if tech or waiting and more then
		if not more then return go(tech) end
		-- Une suite plus longue commence pareil : on laisse un court instant pour continuer
		local chain = { Tech = tech or waiting.Tech }
		e.pending = chain
		task.delay(Config.ChainWait, function()
			if e.pending == chain and alive(e) and profiles[e.player] == p then go(chain.Tech) end
		end)
		return
	elseif waiting then
		return go(waiting.Tech)
	end
	if key == "P" then
		raiseGuard(e)
	else
		basicAttack(e, key == "H", p.weapon)
	end
end

-- Une technique lancée d'un seul appui : ni suite à taper, ni coups avant. Même Qi, même repos, même temps d'élan.
function town.quick(p, e, slot)
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > Config.QuickTechs then return end
	local tech = p.techs[slot]
	if not tech or p.jail or e.climbing or now() < e.stun then return end
	town.draw(e)
	stopMeditating(e)
	if p.sect and p.sect.Weapon ~= p.weapon then breakBan(e, "Arme") end
	e.pending, e.buffer, e.starts = nil, "", {}
	castTechnique(e, tech)
end

-- Arme en main, tenue, armure, ceinture et blason du joueur : module Tenue
share({ Config = Config, Cultivation = Cultivation, alive = alive, folder = folder, now = now, profiles = profiles, town = town })
local tenue = part("Tenue")
local giveWeapon, starterTech, dress = tenue.giveWeapon, tenue.starterTech, tenue.dress

------------------------------------------------------------------
-- Ressources et quartier général
------------------------------------------------------------------
local function addRes(player, id, amount)
	local p = profiles[player]
	if not p then return end
	p.res[id] = math.clamp(p.res[id] + amount, 0, Config.MaxRes)
	p.dirty = true
	player:SetAttribute(id, p.res[id])
end
local function pay(player, cost)
	local p = profiles[player]
	for id, n in pairs(cost) do
		if p.res[id] < n then return false end
	end
	for id, n in pairs(cost) do addRes(player, id, -n) end
	return true
end

local nature = arena:WaitForChild("Nature")
local harvest = arena:WaitForChild("Recoltes")
local hqs = arena:WaitForChild("Sieges")

local groundRay = RaycastParams.new()
groundRay.FilterType = Enum.RaycastFilterType.Include
groundRay.FilterDescendantsInstances = { Workspace.Terrain, arena:WaitForChild("Sol") }
groundRay.IgnoreWater = true
local function ground(x, z)
	local hit = Workspace:Raycast(Vector3.new(x, 900, z), Vector3.new(0, -1000, 0), groundRay)
	return hit and hit.Position.Y or nil
end

local function clearHQ(p)
	for _, model in ipairs(p.dummies) do
		ents[model] = nil
		model:Destroy()
	end
	p.dummies = {}
	if p.hq then
		p.hq:Destroy()
		p.hq = nil
	end
end
local function releaseLand(p)
	clearHQ(p)
	p.land = nil
	-- La nature reprend sa place
	for _, item in ipairs(p.cleared) do item[1].Parent = item[2] end
	p.cleared = {}
end
-- Chantiers et pièces de la secte
local site = { offers = {} }
-- Les pièces de la secte, leurs chantiers et le terrain : module Chantiers
share({ Build = Build, addRes = addRes, clearHQ = clearHQ, ents = ents, fighters = fighters, flat = flat, fxEvent = fxEvent, ground = ground, harvest = harvest,
	hqs = hqs, nature = nature, newEnt = newEnt, pay = pay, play = play, releaseLand = releaseLand, saveSoon = saveSoon, sendState = sendState, site = site,
	tell = tell })
local chantiers = part("Chantiers")
local drawHQ, takeLand, restoreLand = chantiers.drawHQ, chantiers.takeLand, chantiers.restoreLand

local function nearEnough(player, pos, reach)
	local p = profiles[player]
	local e = p and p.ent
	return e and alive(e) and (e.root.Position - pos).Magnitude <= reach
end

-- Bambou, pierre et fer
for _, node in ipairs(arena:WaitForChild("Recoltes"):GetChildren()) do
	local target = node:WaitForChild("Cible")
	local prompt = target:WaitForChild("ProximityPrompt")
	local kind = node:GetAttribute("Type")
	local empty = false
	local function show(on)
		empty = not on
		prompt.Enabled = on
		for _, d in ipairs(node:GetDescendants()) do
			if d:IsA("BasePart") then d.Transparency, d.CanCollide = on and 0 or 1, on end
		end
	end
	prompt.Triggered:Connect(function(player)
		local p = profiles[player]
		if empty or not p or not p.loaded or not nearEnough(player, target.Position, 22) then return end
		show(false)
		addRes(player, kind, Config.Harvest[kind])
		fxEvent:FireClient(player, "pop", { Pos = target.Position + Vector3.new(0, 3, 0), Text = "+" .. Config.Harvest[kind] .. " " .. string.lower(kind), Style = "gain" })
		task.delay(Config.HarvestDelay, show, true)
	end)
end

-- Le corps : vie et force gagnées en grimpant
local function applyBody(e, heal)
	local p = profiles[e.player]
	if not p then return end
	Cultivation.SyncSword(p.cultivation, Config.BodyFx(p, "SwordStep", 0))
	-- La vie d'un personnage est lisible de tous. Sous un masque, elle prend l'échelle du royaume montré, et les coups reçus comme les soins sont
	-- réduits d'autant (e.veil) : on encaisse exactement pareil. Le joueur, lui, lit sa vraie vie.
	local base = Config.MaxHealth(p.body.Level) + (p.town.Manuals.Os and 10 or 0) + Config.BodyFx(p, "Hp", 0)
	local veil = (base + Cultivation.HpShown(p.cultivation)) / (base + Cultivation.HpBonus(p.cultivation))
	local life = e.hum.Health / (e.veil or 1)
	local moved = veil ~= (e.veil or 1)
	e.veil = veil
	e.hum.MaxHealth = base + Cultivation.HpShown(p.cultivation)
	if moved and life > 0 then e.hum.Health = math.min(e.hum.MaxHealth, life * veil) end
	if heal then e.hum.Health = e.hum.MaxHealth end
	e.player:SetAttribute("Vitesse", nil) -- le bonus de vitesse part en privé (sendState) : visible de tous, il trahirait un royaume masqué
	town.qi(e)
	e.player:SetAttribute("Corps", p.body.Level)
	e.player:SetAttribute("CorpsXp", p.body.Xp / Config.BodyNeed(p.body.Level))
end
local function trainBody(e, amount)
	local p = profiles[e.player]
	if not p or not p.loaded or p.body.Level >= Config.MaxBody then return end
	p.body.Xp += amount * (os.time() < (p.body.Soak or 0) and Config.Bath.Gain or 1) * (p.birth and p.birth.Origin == "Orphelin" and 1.25 or 1)
	p.dirty = true
	if p.body.Xp >= Config.BodyNeed(p.body.Level) then
		p.body.Xp -= Config.BodyNeed(p.body.Level) -- le surplus compte pour le niveau suivant
		p.body.Level += 1
		if p.body.Level >= Config.MaxBody then p.body.Xp = 0 end
		saveSoon(p) -- un niveau gagné se garde tout de suite, même si on coupe Play juste après
		tell(e.player, "Arts externes niveau " .. p.body.Level .. " : +2 vie, +1 % de force"
			.. (Config.Leaps(p.body.Level) > Config.Leaps(p.body.Level - 1) and ", sauts de mur en mur : " .. Config.Leaps(p.body.Level, p.cultivation.Realm) or ""))
	end
	applyBody(e, false)
end

local climbRay = RaycastParams.new()
climbRay.RespectCanCollide = true
climbRay.FilterDescendantsInstances = { fighters }
function town.walled(e)
	if Workspace:Raycast(e.root.Position, Vector3.new(0, -3.4, 0), climbRay) then return false end -- les pieds au sol : un saut ordinaire
	for i = 0, 7 do
		if Workspace:Raycast(e.root.Position, Vector3.new(math.cos(i * math.pi / 4), 0, math.sin(i * math.pi / 4)) * 9, climbRay) then return true end
	end
	return false
end
local function climbTick(e, dt)
	local y = e.root.Position.Y
	local up = math.min(y - (e.climbY or y), 14 * dt) -- plafonné : monter plus vite ne rapporte rien
	e.climbY = y
	local hit = Workspace:Raycast(e.root.Position + e.root.CFrame.LookVector * 0.9, e.root.CFrame.LookVector * 6, climbRay)
	e.noWall = hit and 0 or (e.noWall or 0) + 1
	if e.noWall > 4 then
		stopClimbing(e)
		return
	end
	setStamina(e, e.stamina - Config.ClimbCost * Config.BodyFx(profiles[e.player], "Stamina", 1) * dt)
	if hit and up > 0 then birth.step(e.player, "Grimper", up) end
	if hit and up > 0 then trainBody(e, up * (hit.Instance:IsA("Terrain") and Config.ClimbGain.Mountain or Config.ClimbGain.Wall)) end
end

-- Salle secrète
local secret = arena:WaitForChild("Secret")
local function treasure(name, field, text)
	local item = secret:WaitForChild(name)
	item:WaitForChild("ProximityPrompt").Triggered:Connect(function(player)
		local p = profiles[player]
		if not p or not p.loaded or p[field] or not nearEnough(player, item.Position, 13) then return end
		p[field] = true
		saveSoon(p)
		giveWeapon(p.ent, p.weapon)
		applyBody(p.ent, false)
		sendState(player)
		tell(player, text)
	end)
end
treasure("Lame", "relic", "« " .. Config.Relic.Name .. " » : ton épée frappe 12 % plus fort")
treasure("Elixir", "elixir", "« " .. Config.Elixir.Name .. " » : +" .. Config.Elixir.Qi .. " Qi maximum, pour toujours")

------------------------------------------------------------------
-- Sauvegarde
------------------------------------------------------------------
local AUTOSAVE, LOCK_LIFE = 60, 150
local store
do
	local ok, result = pcall(function() return DataStoreService:GetDataStore("Murim_v1") end)
	if ok then store = result else warn("[Murim] Sauvegarde indisponible :", result) end
end

local function retry(fn)
	local wait = 1
	for i = 1, 3 do
		local ok, result = pcall(fn)
		if ok then return true, result end
		warn("[Murim] Sauvegarde, essai " .. i .. " raté :", result)
		if i < 3 then task.wait(wait) end
		wait *= 2
	end
	return false
end

local function pack(p, release)
	local techs = {}
	for i, tech in pairs(p.techs) do
		techs[tostring(i)] = {
			Name = tech.Name, Weapon = tech.Weapon, Principle = tech.Principle, Flaw = tech.Flaw, Seq = tech.Seq, Start = tech.Start,
			Stats = tech.Stats, Shape = tech.Shape, Style = tech.Style, Mastery = tech.Mastery, Book = tech.Book, Base = tech.Base, Vfx = tech.Vfx,
		}
	end
	local out = {
		Version = 1, Teinte = 1, Techs = techs, Weapon = p.weapon, Color = p.color, Sect = p.sect, Seal = p.seal or false,
		Res = table.clone(p.res), Pieces = site.pack(p), Size = p.size, Look = table.clone(p.look), Craft = table.clone(p.craft),
		Land = p.wantedLand or p.land,
		Body = table.clone(p.body), Relic = p.relic, Elixir = p.elixir, Tuto = p.tuto, Birth = p.birth,
		Rep = p.rep, Mission = p.mission, Seen = p.seen, Forge = p.forge, Rested = p.rested, Town = p.town, Keys = p.keys, Slots = p.slots,
		Arts = p.arts, Art = p.art, Cultivation = p.cultivation, Faction = p.faction, Line = p.line, Fiefs = p.fiefs, Racket = p.racket, Passes = p.passes, Met = p.met, Spy = p.spy, Read = p.read,
		At = p.last, Arcanes = p.arcanes, Arcane = p.arcane, ArcaneAt = p.arcaneAt, Fog = town.confort.pack(p), Discret = p.discret,
		Wanted = p.wanted, Jail = p.jail, Crimes = p.crimes, Grudge = table.clone(p.grudge),
		Lock = not release and { Job = game.JobId, Time = os.time() } or nil,
	}
	for _, m in ipairs(town.lots or {}) do if m.pack then m.pack(p, out) end end
	return out
end

local function save(player, p, release)
	if not store or not p.canSave then return end
	local data = pack(p, release)
	p.dirty = false
	if not release then player:SetAttribute("Sauve", 0) end
	local ok = retry(function()
		return store:UpdateAsync("Joueur_" .. player.UserId, function(old)
			-- Un autre serveur a repris ce joueur : ne rien écraser
			if p.gone and not release then return nil end -- le joueur est parti : la sauvegarde de départ fait foi
			if old and old.Lock and old.Lock.Job ~= game.JobId and os.time() - old.Lock.Time < LOCK_LIFE then return nil end
			return data
		end)
	end)
	if not ok then p.dirty = true end
	if not release then player:SetAttribute("Sauve", ok and os.time() or -1) end
end

local function unpackData(player, p, data)
	while not ombres.unpack or not quarters.unpack or not town.line or not town.eveil or not town.confort or not town.lots do task.wait() end
	if Config.Weapons[data.Weapon] then p.weapon = data.Weapon end
	if Config.Colors[data.Color] then p.color = data.Color end
	p.seal = data.Seal == true
	p.sect = data.Sect and Config.ValidateSect(data.Sect) or nil
	local function int(v, lo, hi) return type(v) == "number" and v == v and math.clamp(math.floor(v), lo, hi) or nil end
	for _, id in ipairs(Config.ResOrder) do
		p.res[id] = type(data.Res) == "table" and int(data.Res[id], 0, Config.MaxRes) or p.res[id]
	end
	site.unpack(p, data, int)
	if type(data.Body) == "table" then
		p.body.Level = int(data.Body.Level, 0, Config.MaxBody) or 0
		local xp = data.Body.Xp -- avec ses décimales : l'arrondir faisait perdre un peu à chaque chargement
		p.body.Xp = type(xp) == "number" and xp == xp and math.clamp(xp, 0, Config.BodyNeed(p.body.Level)) or 0
	end
	p.relic, p.elixir = data.Relic == true, data.Elixir == true
	-- Les anciens joueurs qui ont déjà le Sceau n'ont plus que la Porte à franchir
	p.tuto = int(data.Tuto, 1, #Config.Tuto + 1) or p.seal and #Config.Tuto + 1 or 1
	p.rep, p.forge = int(data.Rep, 0, 1000000) or 0, int(data.Forge, 0, #Config.ForgeCost) or 0
	p.rested = int(data.Rested, 0, os.time() + Config.RestTime) or 0
	p.town = town.unpack(data.Town, int)
	p.keys = town.keys(data.Keys)
	-- Une action nouvelle dont la touche d'origine est déjà prise en reçoit une autre
	local used = {}
	for _, id in ipairs(Config.KeyOrder) do if p.keys[id] then used[p.keys[id]] = true end end
	for _, id in ipairs(Config.KeyOrder) do
		if not p.keys[id] then
			local key = Config.KeyActions[id][2]
			if used[key] then
				for _, free in ipairs({ "N", "J", "X", "Z", "O", "L", "P", "B", "V", "Seven", "Eight", "Nine", "Zero", "Minus", "Equals", "Comma", "Period", "LeftBracket", "RightBracket", "Semicolon", "Quote", "BackSlash", "F6", "F7", "F8" }) do
					local taken = used[free]
					for _, other in ipairs(Config.KeyOrder) do taken = taken or not p.keys[other] and Config.KeyActions[other][2] == free end
					if not taken then key = free break end
				end
				p.keys[id] = key
			end
			used[key] = true
		end
	end
	p.slots = int(data.Slots, 3, Config.Slots) or 3
	p.wanted, p.crimes = int(data.Wanted, 0, Config.MaxWanted) or 0, int(data.Crimes, 0, 1000000) or 0
	p.jail = int(data.Jail, 0, os.time() + Config.JailMax)
	p.posted = p.wanted
	for _, d in ipairs(Config.Domains) do
		local n = type(data.Grudge) == "table" and int(data.Grudge[d.Id], 0, Config.Grudge.Max) or 0
		p.grudge[d.Id] = n > 0 and n or nil
	end
	for i = 1, #Config.Relays do p.seen[i] = type(data.Seen) == "table" and data.Seen[i] == true end
	if type(data.Mission) == "table" and int(data.Mission.Id, 1, #Config.Missions) == data.Mission.Id then
		p.mission = { Id = data.Mission.Id, N = int(data.Mission.N, 0, 99) or 0, Until = int(data.Mission.Until, 0, os.time() + 3600) }
	end
	for _, d in ipairs(Config.Domains) do
		local won = type(data.Arts) == "table" and data.Arts[d.Id]
		if type(won) == "table" then p.arts[d.Id] = { N = int(won.N, 1, 100000) or 1, At = int(won.At, 0, os.time()) or 0 } end
	end
	p.art = type(data.Art) == "string" and p.arts[data.Art] and data.Art or nil
	fiefs.unpack(p, data, int)
	portes.unpack(p, data, int)
	ombres.unpack(p, data)
	quarters.unpack(p, data)
	town.line.unpack(player, p, data, int)
	town.eveil.unpack(p, data, int)
	town.confort.unpack(p, data)
	for _, m in ipairs(town.lots) do if m.unpack then m.unpack(p, data, int) end end
	if data.Teinte ~= 1 and p.faction and p.art ~= p.faction.Id then p.art = p.arts[p.faction.Id] and p.faction.Id or nil end -- parties d'avant : un art d'une autre vie teintait encore le Qi
	local b = data.Birth
	if type(b) == "table" and Config.Origins[b.Origin] and Config.Talents[b.Talent] then
		p.birth = { Origin = b.Origin, Talent = b.Talent, Family = b.Origin == "Famille" and (int(b.Family, 1, #Config.Families) or 1) or nil }
		if not p.town.Constitution then p.town.Constitution, p.dirty = Config.DrawBody(Random.new():NextNumber()), true end -- né avant les constitutions : un seul tirage, gardé
	end
	-- Après la naissance et la faction : ce sont elles qui disent quel souffle on connaît
	p.cultivation = Cultivation.Unpack(data.Cultivation, function(id, c) if id == "Commun" then return c.Realm >= 2 end return voie.knows(p, id) end)
	if type(data.Techs) == "table" then
		p.techs = {}
		for i = 1, Config.Slots do
			local raw = data.Techs[tostring(i)]
			local clean = raw and (town.savoir.reread(p, raw) or Config.Validate(raw, p.techs, 1))
			if clean then
				clean.Mastery = {}
				for id in pairs(Config.Weapons) do
					local m = raw.Mastery and raw.Mastery[id] or {}
					clean.Mastery[id] = { Stars = math.clamp(m.Stars or 0, 0, Config.MaxStars), Xp = m.Xp or 0 }
				end
				clean.Ready, clean.CooldownTime = 0, 1
				p.techs[i] = clean
			end
		end
	end
end

local function loadProfile(player, p)
	local ok, data, busy = false, nil, false
	if store then
		-- Un autre serveur tient encore la sauvegarde (changement d'appareil, coupure) : on attend qu'il la rende, ou que son verrou expire
		local since, fails, said = os.clock(), 0, -math.huge
		while profiles[player] == p do
			busy = false
			ok, data = retry(function()
				return store:UpdateAsync("Joueur_" .. player.UserId, function(old)
					old = old or {}
					busy = old.Lock ~= nil and old.Lock.Job ~= game.JobId and os.time() - old.Lock.Time < LOCK_LIFE
					if busy then return nil end
					old.Lock = { Job = game.JobId, Time = os.time() }
					return old
				end)
			end)
			if ok and not busy then break end
			if not ok then
				fails += 1
				if fails >= 4 then break end
			elseif os.clock() - since > LOCK_LIFE + 20 then
				break
			elseif os.clock() - said > 20 then
				said = os.clock()
				tell(player, "Ta sauvegarde est encore ouverte ailleurs : elle arrive, patiente un peu")
			end
			task.wait(ok and 7 or 4)
		end
		if ok and busy and profiles[player] == p then
			player:Kick("Ta sauvegarde est encore ouverte ailleurs. Reviens dans deux minutes : rien n'est perdu.")
			return -- jamais de personnage vide à la place du vrai
		end
	end
	if profiles[player] ~= p then
		if ok and data and not busy then
			store:UpdateAsync("Joueur_" .. player.UserId, function(old)
				if old then old.Lock = nil end
				return old
			end)
		end
		return
	end
	if ok and data and not busy then
		if data.Version then unpackData(player, p, data) end
		p.canSave = true
	end
	p.loaded = true
	player:SetAttribute("Sauve", p.canSave and os.time() or -1)
	birth.show(player, p)
	for id, n in pairs(p.res) do player:SetAttribute(id, n) end
	if p.canSave then
		local land, old = data.Land, Config.OldPlots[data.Plot]
		if type(land) == "table" and type(land.X) == "number" and type(land.Z) == "number" and type(land.Turn) == "number" then
			restoreLand(player, p, { X = land.X, Z = land.Z, Turn = land.Turn })
		elseif old then
			restoreLand(player, p, { X = old.X, Z = old.Z, Turn = math.deg(math.atan2(old.X, old.Z)) })
		end
	end
	-- Membre d'une maison depuis une partie d'avant, jamais équipé par elle : c'est fait maintenant, une fois
	if p.birth and p.faction and not p.town.Owned[p.faction.Id] and not (p.spy and p.spy.Mole) then town.house(player, p, p.faction.Id) end
	-- Partie d'avant : Premier Souffle laisse la place à la technique de sa maison
	local home = p.birth and not (p.spy and p.spy.Mole) and (p.faction and p.faction.Id or Config.BirthHouse(p.birth))
	if home and Config.HouseTechs[home] then town.savoir.base(p, home) end
	player:SetAttribute("Arme", p.weapon)
	if p.ent and alive(p.ent) then
		giveWeapon(p.ent, p.weapon)
		dress(p.ent)
		applyBody(p.ent, true)
		if p.jail then law.lock(p) end
		town.eveil.back(player, p, p.ent) -- là où il était en partant
	end
	town.confort.show(player, p)
	law.mark(player, p)
	law.remember(player, p)
	law.sync(player)
	sendState(player)
	if not p.canSave then tell(player, "Sauvegarde coupée : ta partie ne sera pas gardée") end
end

local function onCharacter(player, character)
	local hum = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root or not profiles[player] then return end
	local e = newEnt(character, hum, root, player)
	e.sheathed = true -- on arrive l'arme rangée
	character:SetAttribute("Range", "Dos")
	profiles[player].ent = e
	applyBody(e, true)
	setQi(e, maxQi(e))
	setStamina(e, math.huge)
	player:SetAttribute("Medite", false)
	-- Attend la main avant d'y attacher l'arme
	if hum.RigType == Enum.HumanoidRigType.R15 then character:WaitForChild("RightHand", 10) end
	if hum.RigType == Enum.HumanoidRigType.R15 then character:WaitForChild("LowerTorso", 10) end
	if ents[character] and profiles[player] then
		giveWeapon(e, profiles[player].weapon)
		dress(e)
	end
	hum.Died:Once(function()
		ents[character] = nil
		local p = profiles[player]
		if p then
			p.fell = true
			if town.lots then
				if p.band and p.band.List[1] == player then town.formations.close(p.band, "Le meneur tombe : le cercle se rompt") end
				town.meridiens.fell(player, p, e)
				town.scrolls.fell(player, p, e)
			end
		end
	end)
	-- Après une défaite, on se réveille à son QG
	local p = profiles[player]
	if p and p.jail then
		p.fell = false
		task.wait(0.2)
		law.lock(p)
	elseif p and p.fell and (p.land or p.birth) then
		p.fell = false
		local goal = p.land and Config.LandCFrame(p.land) * CFrame.new(0, 4, -20) or CFrame.new(Config.Arrival)
		pcall(function() player:RequestStreamAroundAsync(goal.Position, 3) end)
		task.wait(0.2)
		if alive(e) then character:PivotTo(goal) end
	end
	if p and p.loaded then
		town.meridiens.back(player, p)
		town.eveil.back(player, p, e)
	end
	character.Destroying:Once(function() ents[character] = nil end)
end

-- Les demandes du chef de secte, missions, relais et voyages : module Services
share({ drawHQ = drawHQ, nearEnough = nearEnough, stopClimbing = stopClimbing, takeLand = takeLand })
local services = part("Services")
local whole, atPlace = services.whole, services.atPlace

-- Menu admin : le serveur vérifie lui-même qui demande
local function isAdmin(player)
	return game:GetService("RunService"):IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
end

-- Mode photo : l'admin, et le propriétaire d'un serveur privé (qui ne reçoit rien d'autre du menu admin)
local function canPhoto(player)
	return isAdmin(player) or (game.PrivateServerId or "") ~= "" and game.PrivateServerOwnerId == player.UserId
end

local function onPlayer(player)
	if profiles[player] then return end
	buckets[player] = {}
	local profile = {
		techs = { starterTech() }, weapon = "Epee", color = 1, sect = nil, seal = false, banBroken = 0,
		res = table.clone(Config.StartRes), build = { Dojo = 0, Biblio = 0, Meditation = 0 }, dummies = {}, models = {},
		pieces = {}, nextUid = 1, size = 1, look = { Roof = 1, Wall = 1 }, craft = { Level = 0, Xp = 0 }, cleared = {},
		body = { Level = 0, Xp = 0 }, relic = false, elixir = false, tuto = 1, tutoN = 0,
		rep = 0, mission = nil, quests = { Fil = 1, N = 0, Faits = 0, Passe = {}, Suivi = "Fil" }, seen = table.create(#Config.Relays, false), forge = 0, rested = 0, arts = {}, art = nil, town = town.fresh(), keys = {}, slots = 3,
		wanted = 0, crimes = 0, jail = nil, grudge = {},
		line = { Heirs = {}, Prize = 0 }, cultivation = Cultivation.Fresh(), faction = nil, fiefs = {}, racket = {}, passes = {}, met = {}, read = {}, lore = { Techs = {}, Methods = {}, Studied = {}, Told = {}, Kept = {} }, spy = { Trust = 0, Breath = 0 }, arcanes = {}, arcaneAt = {}, discret = {}, fog = {},
		loaded = false, canSave = false, dirty = false,
	}
	profiles[player] = profile
	player:SetAttribute("Arme", "Epee")
	player:SetAttribute("Admin", isAdmin(player))
	player:SetAttribute("Photo", canPhoto(player))
	player.CharacterAdded:Connect(function(c) onCharacter(player, c) end)
	-- Le corps change de taille quand l'avatar finit de charger : on réajuste les vêtements
	player.CharacterAppearanceLoaded:Connect(function(c)
		task.wait(0.2)
		if profile.ent and profile.ent.model == c and c.Parent then dress(profile.ent) end
	end)
	if player.Character then task.spawn(onCharacter, player, player.Character) end
	task.spawn(loadProfile, player, profile)
end
Players.PlayerAdded:Connect(onPlayer)
for _, pl in ipairs(Players:GetPlayers()) do onPlayer(pl) end
-- La fermeture du serveur attend toutes les sauvegardes de départ
local saving = 0
local function leave(player)
	local p = profiles[player]
	if not p then return end
	if p.band then town.band.leave(player, p) end
	profiles[player] = nil
	buckets[player] = nil
	p.gone = true
	if player.Character then ents[player.Character] = nil end
	local land = p.land
	releaseLand(p)
	p.land = land -- encore utile à la sauvegarde
	saving += 1
	pcall(save, player, p, true)
	law.publish(player, p)
	law.stale = true
	saving -= 1
end
Players.PlayerRemoving:Connect(leave)
game:BindToClose(function()
	for player in pairs(profiles) do task.spawn(leave, player) end
	local limit = os.clock() + 25
	repeat task.wait(0.1) until (saving == 0 and next(profiles) == nil) or os.clock() > limit
end)

actionEvent.OnServerEvent:Connect(function(player, kind, arg, start)
	if type(kind) ~= "string" then return end
	local p = profiles[player]
	local e = p and p.ent
	if kind == "woke" then
		if p then birth.wake(player, p) end
		return
	end
	if not e or not alive(e) or p.dream then return end
	-- Relâcher la garde ou le mur passe toujours, sinon on resterait bloqué
	if kind == "release" then
		e.guard = false
		if e.blocking then
			e.blocking = false
			e.model:SetAttribute("Garde", false)
		end
		return
	elseif kind == "climb" and arg ~= true then
		stopClimbing(e)
		return
	end
	if kind == "light" and arg ~= true then
		town.light(e, false)
		return
	end
	if not allow(player, "action", 12, 14) then return end
	if e.forging or e.asleep then return end
	if kind == "formation" then return town.formations.toggle(player, p, e) end
	if kind == "qualite" then return town.confort.quality(player, p, arg) end
	if kind == "discret" then return town.confort.discret(player, p, arg) end
	if kind == "voler" then return town.eveil.fly(player, p, e, arg) end
	if e.air == "Epee" and (kind == "key" or kind == "climb" or kind == "leap" or kind == "weapon" or kind == "transmis" or kind == "interdit" or kind == "tech" or kind == "light") then return end -- debout sur son épée, on ne se bat pas
	local t = now()
	if kind == "light" then
		if not e.climbing and not e.meditating and not p.jail and t >= e.stun then town.light(e, true) end
		return
	end
	if kind == "key" then
		if arg == "L" or arg == "H" or arg == "P" then pressKey(e, arg, start) end
	elseif kind == "climb" then
		if e.climbing or p.jail or t < e.stun or t < e.cast or e.stamina < 5 then return end
		stopMeditating(e)
		e.climbing, e.climbY, e.noWall = true, e.root.Position.Y, 0
		e.blocking = false
		e.model:SetAttribute("Garde", false)
		e.model:SetAttribute("Grimpe", true)
	elseif kind == "leap" then
		-- Un rebond direct vaut autant qu'un saut depuis la paroi : le serveur vérifie qu'il y a bien un mur
		if p.jail or t < e.stun or e.stamina < Config.LeapCost or t < (e.leapAt or 0) or not (e.climbing or town.walled(e)) then return end
		e.leapAt = t + 0.1
		setStamina(e, e.stamina - Config.LeapCost * Config.BodyFx(p, "Stamina", 1))
		trainBody(e, 1.5)
		stopClimbing(e)
	elseif kind == "dodge" then
		if e.climbing or t < e.stun or t < e.dodge or t < e.cast then return end
		stopMeditating(e)
		breakBan(e, "Esquive")
		e.dodge = t + (p.town.Manuals.Nuage and 0.8 or 0.95) * Config.BodyFx(p, "Dodge", 1)
		e.invuln, e.dodgeAt = t + 0.35, t
		e.blocking = false
		e.model:SetAttribute("Garde", false)
	elseif kind == "tech" then
		town.quick(p, e, arg)
	elseif kind == "meditate" then
		if e.meditating then
			stopMeditating(e)
		elseif t < (e.fought or -math.huge) + Cultivation.Calm then
			tell(player, "Ton cœur bat encore trop vite : attends " .. math.ceil(e.fought + Cultivation.Calm - t) .. " s sans combattre")
		elseif not e.climbing and t >= e.stun and t >= e.busy and e.root.AssemblyLinearVelocity.Magnitude < 3 then
			e.meditating = true
			p.cultivation.KillingIntent = false
			player:SetAttribute("Medite", true)
			e.model:SetAttribute("Medite", true)
		end
	elseif kind == "percee" then
		voie.breakthrough(player, p, e)
	elseif kind == "souffle" then
		if p.lesson then town.maitres.beat(player, p, arg) elseif p.lift then town.eveil.beat(player, p, arg) elseif p.brew then quarters.beat(player, p, arg) else voie.beat(player, p, arg) end
	elseif kind == "jauger" then
		voie.gauge(player, p, e)
	elseif kind == "transmis" then
		town.line.cast(player, p, e)
	elseif kind == "interdit" then
		town.eveil.cast(player, p, e)
	elseif kind == "tortue" then
		ombres.breathe(player, p, e)
	elseif kind == "masquer" then
		local c = p.cultivation
		if arg == "suivant" and c.Realm >= 2 then arg = math.min(c.MaskedRealm or c.Realm, c.Realm) - 1 end -- un cran plus bas ; sous le premier royaume, 0 : on se découvre
		if arg == nil or arg == false or arg == 0 or (type(arg) == "number" and arg >= c.Realm) then
			c.MaskedRealm = nil
			tell(player, "Tu laisses paraître ta vraie force")
		elseif c.Realm < 2 then
			return tell(player, "Il faut sentir le Qi pour masquer son aura")
		elseif type(arg) == "number" and arg == arg and arg >= 1 then
			local target = math.floor(arg)
			if target < c.Realm then
				c.MaskedRealm = target
				tell(player, "Aura masquée : tu parais « " .. Cultivation.Realms[target].Name .. " »")
			end
		end
		applyBody(e, false)
		town.glow(e, p)
		saveSoon(p)
		sendState(player)
	elseif kind == "intention" then
		local c = p.cultivation
		local on = arg == nil and not c.KillingIntent or arg == true
		if not on then
			c.KillingIntent = false
			tell(player, "Ton intention meurtrière s'apaise")
			return sendState(player)
		end
		if c.Realm < 3 then return tell(player, "L'intention meurtrière demande le royaume « " .. Cultivation.Realms[3].Name .. " »") end
		if e.qi < 10 then return tell(player, "Pas assez de Qi") end
		if c.StealthActive then ombres.breathe(player, p, e, false, "Ton intention meurtrière te trahit") end
		c.KillingIntent = true
		setQi(e, e.qi - 10)
		if t >= (e.intentAt or 0) then
			e.intentAt = t + 8
			fxEvent:FireAllClients("intention", { Pos = e.root.Position, R = 18, Qi = Config.QiOf(p) })
			for _, b in ipairs(findTargets(e, 18, 360, 8)) do
				if not b.static then town.slow(b, 1.5) end
			end
		end
		tell(player, "Intention meurtrière active (+8 % de dégâts)")
		sendState(player)
	elseif kind == "weapon" then
		if arg == "Epee" and p.weapon == arg and t >= e.busy then
			-- Déjà à l'épée : la même touche passe à la suivante du râtelier
			if #p.town.Blades > 0 and t > (e.fought or -math.huge) + 5 then
				p.town.Hold = (p.town.Hold + 1) % (#p.town.Blades + 1)
				local blade = p.town.Blades[p.town.Hold]
				tell(player, blade and "« " .. blade.Name .. " »" or p.relic and Config.Relic.Name or "Ton ancienne épée")
				p.dirty = true
				town.wield(e)
				sendState(player)
			else
				town.draw(e)
			end
		elseif type(arg) == "string" and Config.Weapons[arg] and arg ~= p.weapon and t >= e.busy then
			p.weapon = arg
			p.dirty = true
			e.buffer = ""
			player:SetAttribute("Arme", arg)
			town.wield(e)
			sendState(player)
		end
	end
end)

local function filterName(player, name)
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(name, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	return ok and result or nil
end

------------------------------------------------------------------
-- La naissance : tirage au sort, songe à l'écran du joueur, puis départ sur la route
------------------------------------------------------------------
local luck = Random.new()
function birth.start(player, p, origin)
	local e = p.ent
	local first = p.birth == nil
	if not first then town.line.reborn(player, p) end -- on ne renaît jamais chef
	origin = origin or Config.Draw(Config.OriginOrder, Config.Origins, luck:NextNumber())
	p.birth = {
		Origin = origin, Talent = Config.Draw(Config.TalentOrder, Config.Talents, luck:NextNumber()),
		Family = origin == "Famille" and luck:NextInteger(1, #Config.Families) or nil,
	}
	p.town.Constitution, p.last = Config.DrawBody(luck:NextNumber()), nil
	p.art, p.color = nil, 1 -- les arts gagnés restent acquis, mais le Qi repart de la nouvelle maison
	-- Né dans une maison, on en porte la tenue et l'emblème ; son Qi vient de Config.QiOf
	-- Recueilli par une maison : son nom est au registre dès maintenant, sans épreuve ni réputation
	local raised = Config.RaisedBy[origin]
	if raised then
		p.faction = { Id = raised, Merit = 0, Rank = 1, Day = 0 }
		p.grudge[raised] = nil
		if p.quests then p.quests.Passe[raised] = true end
		law.remember(player, p)
	end
	local robe = raised or Config.BirthHouse(p.birth) or origin == "Disciple" and "Disciple" or nil
	for _, d in ipairs(Config.Domains) do if not p.arts[d.Id] then p.town.Owned[d.Id] = nil end end -- les tenues prêtées par l'ancienne vie
	if robe then town.house(player, p, robe) end
	if not Config.HouseTechs[robe or ""] then town.savoir.base(p, nil) end -- pas de maison : on repart de Premier Souffle
	town.glow(e, p)
	dress(e)
	applyBody(e, false)
	if first and Config.Origins[origin].Gold > 0 then addRes(player, "Or", Config.Origins[origin].Gold) end
	stopClimbing(e)
	stopMeditating(e)
	local dream = { Root = e.root, Ent = e }
	p.dream = dream
	e.root.Anchored = true
	e.invuln = now() + 75
	saveSoon(p)
	birth.show(player, p)
	sendState(player)
	fxEvent:FireClient(player, "birth", p.birth)
	-- Si l'écran du joueur ne répond pas, il se réveille quand même
	task.delay(70, function() if p.dream == dream then birth.wake(player, p) end end)
end
function birth.wake(player, p)
	local dream = p.dream
	if not dream then return end
	p.dream = nil
	local goal = CFrame.new(Config.Arrival) -- face à la ville
	pcall(function() player:RequestStreamAroundAsync(goal.Position, 3) end)
	dream.Root.Anchored = false
	local e = p.ent
	if not e or not alive(e) then return end
	e.root.Anchored = false
	e.invuln = now() + 3
	e.model:PivotTo(goal)
	setQi(e, maxQi(e))
end
task.spawn(function()
	local veil = arena:WaitForChild("PorteMurim"):WaitForChild("Table")
	veil:WaitForChild("ProximityPrompt").Triggered:Connect(function(player)
		local p = profiles[player]
		if not p or not p.loaded or p.dream or not p.ent or not alive(p.ent) or not nearEnough(player, veil.Position, 16) then return end
		if p.birth then
			-- Déjà né : la porte sert de passage vers Luoyang, gratuit
			local e = p.ent
			stopClimbing(e)
			stopMeditating(e)
			pcall(function() player:RequestStreamAroundAsync(Config.Arrival, 3) end)
			if p.ent ~= e or not alive(e) or p.jail or p.dream then return end
			e.invuln = now() + 3
			e.model:PivotTo(CFrame.new(Config.Arrival))
			tell(player, "Te voilà sur la route de Luoyang")
		elseif p.tuto <= #Config.Tuto then
			tell(player, "La porte reste fermée. " .. Config.Tuto[p.tuto].Text)
		else
			birth.start(player, p)
		end
	end)
end)

-- Le menu admin (essais de Lionel) : module Essais
share({ Cultivation = Cultivation, applyBody = applyBody, birth = birth, dress = dress, giveWeapon = giveWeapon, law = law, maxQi = maxQi, ombres = ombres, quarters = quarters,
	setQi = setQi, setStamina = setStamina, starterTech = starterTech })
local essais = part("Essais")
local admin, teleport = essais.admin, essais.teleport

-- La vie en ville : auberge, tailleur, pilules, banque, forge, touches : module Metiers
share({ admin = admin, arena = arena, atPlace = atPlace, filterName = filterName, gainMastery = gainMastery, portes = portes, stopMeditating = stopMeditating, voie = voie, whole = whole })
part("Metiers")
workshop.OnServerInvoke = function(player, kind, slot, spec)
	local p = profiles[player]
	if not p or not allow(player, "workshop", 2, 5) then return false, "Doucement, réessaie dans un instant." end
	if kind == "get" then
		sendState(player)
		return true
	end
	if not p.loaded then return false, "Tes données se chargent encore, réessaie." end
	if kind == "admin" or kind == "goto" then
		if not isAdmin(player) then return false, "Réservé à l'admin." end
		local e = p.ent
		if not e or not alive(e) then return false, "Réessaie après ta réapparition." end
		if kind == "goto" then
			local place = type(slot) == "number" and Config.AdminPlaces[slot]
			if not place then return false, "Lieu inconnu." end
			return teleport(p, player, e, place)
		end
		local action = type(slot) == "string" and admin[slot]
		if not action then return false, "Action inconnue." end
		local text = action(p, player, e)
		saveSoon(p)
		sendState(player)
		return true, text
	elseif site.actions[kind] then
		return site.actions[kind](player, p, slot)
	elseif kind == "settle" then
		if not p.sect then return false, "Il te faut d'abord une secte ([Secte])." end
		if type(slot) ~= "table" then return false, "Endroit illisible." end
		local x, z, turn = slot.X, slot.Z, slot.Turn
		for _, v in ipairs({ x or false, z or false, turn or false }) do
			if type(v) ~= "number" or v ~= v or math.abs(v) > 6000 then return false, "Endroit illisible." end
		end
		if not p.ent or not alive(p.ent) or flat(p.ent.root.Position, Vector3.new(x, 0, z)) > 130 then return false, "Rapproche-toi de l'endroit choisi." end
		local ok, reason = takeLand(player, p, { X = math.floor(x), Z = math.floor(z), Turn = math.floor(turn) % 360 }, { Or = Config.PlotCost })
		if not ok then return false, reason end
		p.wantedLand = nil
		saveSoon(p)
		sendState(player)
		fxEvent:FireAllClients("tell", "La secte « " .. p.sect.Name .. " » s'installe dans le murim")
		-- Personne ne reste coincé sous le plateau
		for _, e in pairs(ents) do
			if e.player and alive(e) and flat(e.root.Position, Vector3.new(p.land.X, 0, p.land.Z)) < 66 and e.root.Position.Y < p.land.Y + 3 then
				e.model:PivotTo(CFrame.new(e.root.Position.X, p.land.Y + 4, e.root.Position.Z))
			end
		end
		return true, "Ta secte est installée ! Appuie sur [QG] pour construire."
	elseif kind == "trade" then
		local offer = type(slot) == "number" and Config.Offers[slot]
		if not offer then return false, "Offre inconnue." end
		if not nearEnough(player, Config.Market, 28) and not nearEnough(player, Config.CitySpot("Guilde"), 30) then return false, "Le marchand est trop loin." end
		if not pay(player, offer.Give) then return false, "Il te faut " .. Config.CostText(offer.Give) .. "." end
		local got = table.clone(offer.Get)
		if got.Or and p.birth and p.birth.Origin == "Marchand" then got.Or = math.floor(got.Or * 1.2 + 0.5) end
		for id, n in pairs(got) do addRes(player, id, n) end
		return true, "Marché conclu : + " .. Config.CostText(got) .. "."
	elseif kind == "sect" then
		if not p.seal then return false, "Bats d'abord le maître du dojo pour obtenir son Sceau." end
		if not p.birth and not p.sect then return false, "On fonde sa secte dans le vrai murim : franchis d'abord la Porte, dans la cour du dojo." end
		if not p.sect and p.rep < Config.SectFame then return false, "Personne ne te suivrait encore : il te faut " .. Config.SectFame .. " de réputation (tu en as " .. p.rep .. "). Vois les missions de l'Alliance." end
		local clean, reason = Config.ValidateSect(spec)
		if not clean then return false, reason end
		local function check(value)
			if value == "" then return "" end
			for _, default in ipairs(Config.DefaultRanks) do
				if value == default then return value end
			end
			local result = filterName(player, value)
			return result and not string.find(result, "#", 1, true) and result or nil
		end
		clean.Name, clean.Motto = check(clean.Name), check(clean.Motto)
		if not clean.Name then return false, "Roblox refuse le nom de ta secte." end
		if not clean.Motto then return false, "Roblox refuse ta devise." end
		for i, rank in ipairs(clean.Ranks) do
			clean.Ranks[i] = check(rank)
			if not clean.Ranks[i] then return false, "Roblox refuse le nom du rang " .. i .. "." end
		end
		if profiles[player] ~= p then return false, "" end
		local new = p.sect == nil
		if not new and p.sect.Ban ~= clean.Ban then p.banBroken = now() + Config.BanPenalty end
		p.sect, p.color = clean, clean.Color
		saveSoon(p)
		if p.ent and alive(p.ent) then dress(p.ent) end
		drawHQ(player, p)
		sendState(player)
		if new then
			fxEvent:FireAllClients("found", { Sect = clean, Master = player.DisplayName })
			return true, "La secte « " .. clean.Name .. " » est fondée ! Appuie sur [QG] pour choisir où l'installer."
		end
		return true, "Ta secte est mise à jour."
	elseif kind == "color" then
		if p.sect then return false, "La couleur vient de ta secte : change-la dans le menu Secte." end
		if type(slot) ~= "number" or not Config.Colors[slot] then return false, "Couleur inconnue." end
		p.color = slot
		p.dirty = true
		sendState(player)
		return true, "Couleur de la secte changée."
	end
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > Config.Slots then return false, "Emplacement inconnu." end
	if slot > p.slots then return false, "Emplacement fermé : il faut " .. Config.SlotNeed[slot] .. " d'expérience martiale, tu en as " .. town.martial(p) .. "." end
	if kind == "delete" then
		town.savoir.drop(p, slot)
		sendState(player)
		return true, "Technique oubliée."
	elseif kind == "create" then
		local there = p.techs[slot]
		if there and (there.Book or there.Base) then return false, "« " .. there.Name .. " » occupe cette place : oublie-la d'abord, ou prends une place libre." end
		local others = {}
		for i, tech in pairs(p.techs) do
			if i ~= slot then others[i] = tech end
		end
		local clean, reason = Config.Validate(spec, others, type(spec) == "table" and Config.ExtraPoints(p.sect, spec.Principle) or 0)
		if not clean then return false, reason end
		local name = filterName(player, clean.Name)
		if not name then return false, "Le nom n'a pas pu être vérifié, réessaie." end
		if string.find(name, "#", 1, true) then return false, "Roblox refuse ce nom, choisis-en un autre." end
		if profiles[player] ~= p then return false, "" end
		clean.Name = name
		clean.Mastery = {}
		for id in pairs(Config.Weapons) do
			clean.Mastery[id] = { Stars = id == clean.Weapon and 1 or 0, Xp = 0 }
		end
		-- Deux techniques présentes sur le serveur n'ont jamais exactement la même animation
		local used = {}
		for owner, other in pairs(profiles) do
			for i, tech in pairs(other.techs) do
				if owner ~= player or i ~= slot then used[Style.Seed(tech.Style, owner.UserId)] = true end
			end
		end
		while used[Style.Seed(clean.Style, player.UserId)] do clean.Style = (clean.Style + 1) % (Config.MaxStyle + 1) end
		local old = p.techs[slot]
		clean.Ready = math.max(now() + 2, old and old.Ready or 0) -- recréer ne remet pas le délai à zéro
		clean.CooldownTime = 2
		if clean.Vfx and not town.savoir.styles(p)[clean.Vfx] then clean.Vfx = nil end
		town.savoir.drop(p, slot)
		p.techs[slot] = clean
		saveSoon(p)
		sendState(player)
		birth.step(player, "Creer", 1)
		return true, "« " .. name .. " » est née !"
	end
	return false, "Demande inconnue."
end

-- Mannequins, maître du dojo, bandits, et le corps des combattants du jeu : module Adversaires
share({ ANIM = ANIM, brain = brain, fiefs = fiefs, findTargets = findTargets, inRing = inRing, strike = strike })
local adversaires = part("Adversaires")
local buildHuman, face, foeFight, walkAnim, nearestPlayer, mayAttack = adversaires.buildHuman, adversaires.face, adversaires.foeFight, adversaires.walkAnim, adversaires.nearestPlayer, adversaires.mayAttack
-- Les défis des grands domaines : module Defis
share({ Folk = Folk, buildHuman = buildHuman, face = face, foeFight = foeFight, mayAttack = mayAttack, nearestPlayer = nearestPlayer, walkAnim = walkAnim })
part("Defis")
-- La loi de Luoyang, la rancune des maisons, les primes : module Loi
share({ atHQ = atHQ })
part("Loi")
-- Cultivation et factions, dans leurs propres modules (rangés sous ce script : les joueurs ne peuvent pas les lire)
do
	local ctx = {
		factions = town.factions, glow = town.glow, house = town.house, unhouse = town.unhouse, Config = Config, Cultivation = Cultivation, Folk = Folk, Build = Build, law = law, arena = arena, fighters = fighters, ents = ents, profiles = profiles, actions = site.actions, admin = admin, fxEvent = fxEvent,
		now = now, tell = tell, alive = alive, flat = flat, near = law.near, atHQ = atHQ, nearEnough = nearEnough, ground = ground, applyBody = applyBody, trainBody = trainBody, setStamina = setStamina, stopClimbing = stopClimbing, setQi = setQi, addRes = addRes,
		saveSoon = saveSoon, sendState = sendState, stopMeditating = stopMeditating, buildHuman = buildHuman, newEnt = newEnt, giveWeapon = giveWeapon, dress = town.dress, clothe = dress, skin = town.skin, play = play,
		cast = castTechnique, releaseLand = releaseLand, sealed = function(p) return voie.sealed(p) end, strike = strike, findTargets = findTargets, hostile = hostile, push = push, pop = pop, slow = town.slow, pay = pay,
		face = face, foeFight = foeFight, walkAnim = walkAnim, mayAttack = mayAttack,
		fighting = function(p) return p.ent ~= nil and now() < (p.ent.fought or 0) + 5 end,
	}
	for k, f in pairs(require(script:WaitForChild("Voie"))(ctx)) do voie[k] = f end
	for k, f in pairs(require(script:WaitForChild("Fiefs"))(ctx)) do fiefs[k] = f end
	town.eveil = require(script:WaitForChild("Eveil"))(ctx)
	ctx.eveil = town.eveil
	town.band = require(script:WaitForChild("Escouade"))(ctx)
	town.confort = require(script:WaitForChild("Confort"))(ctx)
	ctx.portes, ctx.voie = portes, voie
	ctx.mates = town.band.mates
	town.formations = require(script:WaitForChild("Formations"))(ctx)
	ctx.formations = town.formations
	town.maitres = require(script:WaitForChild("Maitres"))(ctx)
	ctx.maitres = town.maitres
	town.meridiens = require(script:WaitForChild("Meridiens"))(ctx)
	town.savoir = require(script:WaitForChild("Savoir"))(ctx)
	ctx.savoir = town.savoir
	town.scrolls = require(script:WaitForChild("Manuscrits"))(ctx)
	town.journal = require(script:WaitForChild("Journal"))(ctx)
	ctx.journal = town.journal
	town.lots = { town.formations, town.maitres, town.meridiens, town.savoir, town.scrolls, town.journal }
	function ctx.ail(b, kind, seconds)
		town.confort.ail(b, kind, seconds)
		if kind == "Poison" then town.meridiens.poison(b) end
	end
	ctx.portes, ctx.fiefs, ctx.ombres, ctx.brain, ctx.quarters = portes, fiefs, ombres, brain, quarters
	for k, f in pairs(require(script:WaitForChild("Combat"))(ctx)) do brain[k] = f end
	for k, f in pairs(require(script:WaitForChild("Quartiers"))(ctx)) do quarters[k] = f end
	for k, f in pairs(require(script:WaitForChild("Portes"))(ctx)) do portes[k] = f end
	town.line = require(script:WaitForChild("Lignee"))(ctx)
	for k, f in pairs(require(script:WaitForChild("Ombres"))(ctx)) do ombres[k] = f end
end

-- Sauvegarde régulière, décalée d'un joueur à l'autre
task.spawn(function()
	while true do
		task.wait(5)
		for player, p in pairs(profiles) do
			p.nextSave = p.nextSave or os.clock() + AUTOSAVE * (0.5 + player.UserId % 10 / 20)
			if os.clock() >= p.nextSave then
				p.nextSave = os.clock() + AUTOSAVE
				task.spawn(function()
					save(player, p, false) -- rafraîchit aussi le verrou
					law.publish(player, p)
				end)
			end
		end
	end
end)

-- La garde se relève toute seule tant que la touche est tenue
task.spawn(function()
	while true do
		task.wait(0.05)
		for _, e in pairs(ents) do
			if e.guard and not e.blocking and alive(e) then raiseGuard(e) end
		end
	end
end)

-- Qi, méditation et réparation des mannequins
while true do
	local dt = task.wait(0.25)
	for _, e in pairs(ents) do
		if (e.posture or 0) > 0 and now() > e.postureAt + Config.Posture.Rest then
			e.posture = math.max(0, e.posture - Config.Posture.Heal * dt)
			e.model:SetAttribute("Posture", math.floor(e.posture))
		end
		if e.static then
			if e.lastHit and now() - e.lastHit > 3 then
				e.hum.Health = e.hum.MaxHealth
				e.lastHit = nil
			end
		elseif e.player and alive(e) then
			if e.meditating and e.root.AssemblyLinearVelocity.Magnitude > 6 then stopMeditating(e) end
			if e.climbing then
				climbTick(e, dt)
			elseif e.stamina < Config.MaxStamina(profiles[e.player].body.Level) and e.hum.FloorMaterial ~= Enum.Material.Air then
				setStamina(e, e.stamina + Config.StaminaRest * dt)
			end
			if e.stowing == nil and not e.sheathed and not e.forging and not e.blocking and profiles[e.player].weapon ~= "Poing" and now() > (e.useAt or 0) + Config.StowAfter then town.stow(e) end
			if e.light and (e.climbing or e.meditating or e.blocking or now() < e.stun) then town.light(e, false) end
			local v = e.root.AssemblyLinearVelocity
			local p = profiles[e.player]
			if p.cultivation.KillingIntent then
				setQi(e, e.qi - 2 * dt)
				if e.qi < 1 then
					p.cultivation.KillingIntent = false
					tell(e.player, "Plus de Qi : ton intention meurtrière retombe")
				end
			end
			if e.light and Vector3.new(v.X, 0, v.Z).Magnitude > 8 then
				setQi(e, e.qi - Config.LightCost * dt)
			elseif not p.cultivation.KillingIntent and not e.air and e.qi < maxQi(e) then
				setQi(e, e.qi + (e.meditating and 18 * (atHQ(e) and 1 + 0.5 * p.build.Meditation or 1) or 2.5) * (keepsBan(e, "Arme") and 1.25 or 1) * (p.town.Manuals.Grue and 1.15 or 1) * voie.regen(p, e) * dt)
			end
			voie.step(e.player, p, e, dt)
			town.eveil.step(p, e, dt)
			town.confort.step(e.player, p, e, dt)
			for _, m in ipairs(town.lots) do if m.step then m.step(e.player, p, e, dt) end end
			town.glow(e, p)
			if e.meditating then birth.step(e.player, "Mediter", dt) end
			if e.meditating then e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + 4 * (e.veil or 1) * dt) end
			local mend = Config.BodyFx(p, "HpRegen", 0)
			if mend > 0 and now() > (e.fought or -math.huge) + 5 then e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + mend * (e.veil or 1) * dt) end
		end
	end
end
