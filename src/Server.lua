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
local actionEvent = folder:WaitForChild("Action")
local stateEvent = folder:WaitForChild("State")
local fxEvent = folder:WaitForChild("Fx")
local workshop = folder:WaitForChild("Workshop")
local arena = Workspace:WaitForChild("MurimArena")
local fighters = arena:WaitForChild("Combattants")

local ANIM = {
	Light = "rbxassetid://522635514",
	Heavy = "rbxassetid://522638767",
	Run = "rbxassetid://913376220",
	Idle = "rbxassetid://507766388",
}

local ents = {} -- [Model] = combattant
local profiles = {} -- [Player] = techniques, arme, couleur
local buckets = {}

-- Ce que le joueur possède en ville : tenue, armure, pilules, coffre, manuels, épées forgées
local town = {}
function town.fresh()
	return { Owned = {}, Armours = { false, false, false }, Armour = 0, Pills = { Sang = 0, Qi = 0, Tigre = 0, Purge = 0 }, Bank = 0, BankDay = 0, Manuals = {}, PayDay = 0, SearchAt = 0, Blades = {}, Hold = 0, Smith = 0 }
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
	if b.player then return b.model:SetAttribute("Ralenti", b.slowed) end
	b.pace = b.pace or b.hum.WalkSpeed
	b.hum.WalkSpeed = b.pace * 0.5
	task.delay(seconds + 0.05, function()
		if Workspace:GetServerTimeNow() >= b.slowed and b.pace then b.hum.WalkSpeed, b.pace = b.pace, nil end
	end)
end
-- La matière de son Qi, et la lueur de son arme en plein combat. On montre la force affichée, jamais la vraie : un souffle caché ne brille pas.
function town.glow(e, p)
	local c, t = p.cultivation, Workspace:GetServerTimeNow()
	local soul = Config.QiOf(p)
	local shown = c.MaskedRealm or c.Realm
	local glow = not c.StealthActive and not e.sheathed and t < (e.fought or 0) + 8 and (shown >= 5 and 2 or shown >= 4 and 1) or nil
	if e.model:GetAttribute("Souffle") ~= soul then e.model:SetAttribute("Souffle", soul) end
	if e.model:GetAttribute("Lame") ~= glow then e.model:SetAttribute("Lame", glow) end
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
		return inRing(a.root.Position) and inRing(b.root.Position) or law.outlaw(a, b)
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
	if bp then damage *= Config.ArtFx(bp.art, "Taken") end
	if bp and not opts.Tech then damage *= Config.BodyFx(bp, "Taken", 1) end
	local ap = a.player and profiles[a.player]
	if ap then
		local c = ap.cultivation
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
		Pos = b.root.Position, Color = opts.Color, Final = b.hum.Health <= 0 and not b.static, By = a.model, On = b.model,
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
				Shape = s.Shape, Style = s.Style, Mastery = s.Mastery, Ready = s.Ready, CooldownTime = s.CooldownTime,
			})
		end
	end
	player:SetAttribute("Couleur", p.color)
	stateEvent:FireClient(player, { Techs = list, Weapon = p.weapon, Color = p.color, Sect = p.sect, Seal = p.seal, Land = p.land, Build = p.build, Body = p.body, Relic = p.relic, Elixir = p.elixir,
		Pieces = p.pieces, Size = p.size, Look = p.look, Craft = p.craft, Birth = p.birth, Now = os.time(),
		Rep = p.rep, Mission = p.mission, Seen = p.seen, Forge = p.forge, Town = p.town, Rested = p.rested, Keys = p.keys, Slots = p.slots, Martial = town.martial(p), Arts = p.arts, Art = p.art,
		Cult = p.cultivation, Faction = p.faction, Line = p.line, Fiefs = p.fiefs, Racket = p.racket, Passes = p.passes, Met = p.met, Spy = p.spy, Read = p.read, Arcanes = p.arcanes, Arcane = p.arcane, ArcaneAt = p.arcaneAt, Speed = Cultivation.Speed(p.cultivation) * Config.BodyFx(p, "Move", 1), Rush = Cultivation.Rush(p.cultivation), Jump = Cultivation.Jump(p.cultivation), Veil = p.ent and p.ent.veil })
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
		tell(player, tech.Name .. " : " .. m.Stars .. (m.Stars == Config.MaxStars and " étoiles, maîtrise totale !" or " étoiles"))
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
	local blade = town.blade(p, weaponId)
	if blade then r.Damage = math.min(Config.DamageCap, r.Damage * (1 + Config.BladePower(blade) * 0.7)) end
	if p.relic and weaponId == "Epee" and not blade then r.Damage = math.min(Config.DamageCap, r.Damage * Config.Relic.Tech) end
	r.Damage = math.min(Config.DamageCap, r.Damage * Config.ArtFx(p.art, "Tech"))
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
	local color = soul and Config.QiAttr[soul].Main or Config.Colors[p.color].Color -- l'art porté donne sa couleur au Qi
	fxEvent:FireAllClients("cast", {
		Qi = soul,
		Model = e.model, Name = tech.Name, Color = color, Time = r.Windup, Full = mastery.Stars >= Config.MaxStars,
		Seed = Style.Seed(tech.Style, player.UserId), Hits = r.Hits,
	})
	sendState(player)
	task.delay(r.Windup, function()
		if e.token ~= token or not alive(e) then return end
		if tech.Principle == "Fluide" then
			e.invuln = now() + 0.35
			fxEvent:FireClient(player, "dash", { Speed = 65, Time = 0.2, Forward = true })
		elseif tech.Principle == "Defense" then
			e.reduce = now() + 3
			fxEvent:FireAllClients("shield", { Model = e.model, Color = color, Time = 3 })
		end
		local landed = false
		for i = 1, r.Hits do
			if e.token ~= token or not alive(e) then break end
			fxEvent:FireAllClients("tech", {
				CF = e.root.CFrame, Range = r.Range, Angle = r.Angle, Color = color, Qi = soul, Principle = tech.Principle,
				Seed = Style.Seed(tech.Style, player.UserId), Shape = tech.Shape, Index = i, Full = mastery.Stars >= Config.MaxStars,
			})
			for _, b in ipairs(findTargets(e, r.Range, r.Angle, r.Targets)) do
				local hit = strike(e, b, r.Damage / r.Hits, {
					Break = r.Break, Knock = r.Knock, Stun = 0.35, Tech = true, Color = color, Sword = weaponId == "Epee",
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

------------------------------------------------------------------
-- Arme tenue en main
------------------------------------------------------------------
local function giveWeapon(e, weaponId)
	local old = e.model:FindFirstChild("ArmeMurim")
	if old then old:Destroy() end
	local hand = e.model:FindFirstChild("RightHand") or e.model:FindFirstChild("Right Arm")
	local held = e.player and profiles[e.player] and town.blade(profiles[e.player], weaponId)
	-- Le style de geste : une lame large ou courbe se manie comme un sabre
	e.model:SetAttribute("Geste", weaponId == "Epee" and (e.sabre or held and (held.Shape == 2 or held.Shape == 4)) and "Sabre" or weaponId)
	if not hand or weaponId == "Poing" or e.own then return end -- e.own : il tient déjà l'objet de sa maison
	-- Où va chaque pièce : dans la main, au fourreau contre la hanche, ou en travers du dos
	local owner = e.player and profiles[e.player]
	local own = owner and town.blade(owner, weaponId)
	local back = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
	local hips = e.model:FindFirstChild("LowerTorso") or back
	local base, hip = CFrame.new(0, -0.15, 0), nil
	if back then hip = CFrame.new(-back.Size.X / 2 - 0.2, hips == back and -back.Size.Y * 0.4 or 0.1, -0.75) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-24), 0, 0) end
	local away = e.sheathed and weaponId ~= "Marteau" and back ~= nil
	if away and own then
		hand, base = hips, hip
	elseif away then
		hand, base = back, CFrame.new(0, 0, back.Size.Z / 2 + 0.36) * CFrame.Angles(0, 0, math.rad(weaponId == "Lance" and 145 or -35)) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.new(0, 0, weaponId == "Lance" and 1.7 or 1.9)
	end
	local m = Instance.new("Model")
	m.Name = "ArmeMurim"
	local function piece(size, offset, color, material, shape)
		local q = Instance.new(shape == "WedgePart" and shape or "Part")
		if shape == "Ball" then q.Shape = Enum.PartType.Ball elseif shape == "Cylinder" then q.Shape = Enum.PartType.Cylinder end
		q.Size, q.Color, q.Material = size, color, material
		q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
		q.CFrame = hand.CFrame * base * offset
		q.Parent = m
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = hand, q, q
		return q
	end
	local M = Enum.Material
	local steel, wood, gold = Color3.fromRGB(206, 214, 224), Color3.fromRGB(62, 32, 26), Color3.fromRGB(196, 150, 62)
	local dark = Color3.fromRGB(34, 28, 32)
	local function roll(z) return CFrame.new(0, 0, z) * CFrame.Angles(0, math.rad(90), 0) end
	-- Une pointe : deux biseaux qui se rejoignent, ou un seul pour un sabre
	local function tip(width, height, long, at, color, single)
		if single then return piece(Vector3.new(width, height, long), at * CFrame.new(0, 0, -long / 2), color, M.Metal, "WedgePart") end
		piece(Vector3.new(width, height / 2, long), at * CFrame.new(0, height / 4, -long / 2), color, M.Metal, "WedgePart")
		piece(Vector3.new(width, height / 2, long), at * CFrame.new(0, -height / 4, -long / 2) * CFrame.Angles(0, 0, math.pi), color, M.Metal, "WedgePart")
	end
	-- Poignée lacée, pommeau et gland de soie
	local function handle(cloth, metal, long)
		piece(Vector3.new(0.2, 0.27, long), CFrame.new(0, 0, 0.05), dark, M.Wood)
		for k = 0, 4 do piece(Vector3.new(0.23, 0.3, 0.07), CFrame.new(0, 0, 0.05 - long / 2 + (k + 0.5) * long / 5) * CFrame.Angles(math.rad(k % 2 == 0 and 14 or -14), 0, 0), cloth, M.Fabric) end
		piece(Vector3.new(0.27, 0.36, 0.14), CFrame.new(0, 0, 0.05 + long / 2), metal, M.Metal)
		piece(Vector3.new(0.26, 0.26, 0.26), CFrame.new(0, 0, 0.2 + long / 2), metal, M.Metal, "Ball")
		piece(Vector3.new(0.04, 0.42, 0.04), CFrame.new(0, -0.26, 0.24 + long / 2), cloth, M.Fabric)
		piece(Vector3.new(0.13, 0.12, 0.13), CFrame.new(0, -0.5, 0.24 + long / 2), metal, M.Metal, "Ball")
		piece(Vector3.new(0.11, 0.5, 0.11), CFrame.new(0, -0.8, 0.24 + long / 2), cloth, M.Fabric)
	end
	-- Lame droite à deux tranchants : trois tronçons qui s'affinent, arête centrale, pointe
	local function straight(width, height, long, color, ridge)
		local z = -0.62
		for k = 0, 2 do
			local h = height * (1 - k * 0.1)
			piece(Vector3.new(width, h, long / 3 + 0.01), CFrame.new(0, 0, z - long / 6), color, M.Metal)
			z -= long / 3
		end
		tip(width, height * 0.8, height * 1.7, CFrame.new(0, 0, z), color)
		piece(Vector3.new(width + 0.035, height * 0.13, long * 0.97), CFrame.new(0, 0, -0.62 - long / 2), ridge, M.Metal)
	end
	-- Lame courbe : le dos se relève peu à peu, le tranchant reste clair
	local function curved(width, h0, h1, long, bend, color, edge)
		local at, n = CFrame.new(0, 0, -0.6), 8
		for k = 0, n - 1 do
			local h = h0 + (h1 - h0) * k / (n - 1)
			at *= CFrame.Angles(math.rad(bend / n), 0, 0)
			piece(Vector3.new(width, h, long / n + 0.05), at * CFrame.new(0, 0, -long / n / 2), color, M.Metal)
			piece(Vector3.new(width * 0.55, h * 0.24, long / n + 0.05), at * CFrame.new(0, -h * 0.55, -long / n / 2), edge, M.Metal)
			at *= CFrame.new(0, 0, -long / n)
		end
		tip(width, h1, h1 * 1.5, at * CFrame.Angles(0, 0, math.pi), color, true)
	end
	if weaponId == "Epee" then
		local p = e.player and profiles[e.player]
		local blade = p and town.blade(p, weaponId)
		if blade then
			local metal, cloth = Config.Metals[blade.Metal].Color, Config.Colors[blade.Color].Color
			local light = metal:Lerp(Color3.new(1, 1, 1), 0.45)
			local fit = blade.Quality >= 65 and gold or Color3.fromRGB(112, 104, 104)
			handle(cloth, fit, blade.Shape == 2 and 1.25 or 1.05)
			if blade.Shape == 1 then -- jian : garde en ailes
				piece(Vector3.new(0.24, 0.46, 0.2), CFrame.new(0, 0, -0.55), fit, M.Metal)
				for _, s in ipairs({ -1, 1 }) do piece(Vector3.new(0.2, 0.3, 0.18), CFrame.new(0, s * 0.34, -0.62) * CFrame.Angles(math.rad(s * 28), 0, 0), fit, M.Metal) end
				if not away then -- lame large et franche, gouttière sombre au milieu
					straight(0.085, 0.5, 3.1, metal, light)
					piece(Vector3.new(0.13, 0.14, 2.2), CFrame.new(0, 0, -1.8), metal:Lerp(Color3.new(0, 0, 0), 0.4), M.Metal)
				end
			elseif blade.Shape == 2 then -- grand sabre qui s'élargit
				piece(Vector3.new(0.12, 0.72, 0.72), roll(-0.56), fit, M.Metal, "Cylinder")
				if not away then curved(0.11, 0.4, 0.68, 3.3, 9, metal, light) end
			elseif blade.Shape == 3 then -- rapière du murim : longue et mince
				piece(Vector3.new(0.18, 0.34, 0.12), CFrame.new(0, 0, -0.54), fit, M.Metal)
				piece(Vector3.new(0.14, 0.14, 0.34), CFrame.new(0, 0, -0.66), fit, M.Metal)
				-- Garde ronde en fleur, aiguille d'acier
				piece(Vector3.new(0.07, 0.5, 0.5), roll(-0.6), fit, M.Metal, "Cylinder")
				for k = 0, 4 do piece(Vector3.new(0.17, 0.17, 0.1), CFrame.new(0, 0, -0.62) * CFrame.Angles(0, 0, math.rad(k * 72)) * CFrame.new(0, 0.27, 0), fit, M.Metal, "Ball") end
				if not away then straight(0.05, 0.13, 4.5, metal:Lerp(Color3.new(1, 1, 1), 0.2), light) end
			else -- sabre courbe
				piece(Vector3.new(0.1, 0.56, 0.56), roll(-0.55), fit, M.Metal, "Cylinder")
				if not away then curved(0.085, 0.32, 0.26, 3.7, 26, metal, light) end
			end
			-- Une belle lame garde un reflet de couleur près de la garde
			if blade.Quality >= 82 and not away then piece(Vector3.new(0.13, 0.05, 1.1), CFrame.new(0, 0, -1.25), cloth, M.Neon) end
			-- Son nom : une petite gravure contre la garde, lisible de près seulement
			local plate = not away and piece(Vector3.new(0.14, 0.13, 0.95), CFrame.new(0, blade.Shape == 3 and 0 or 0.08, -1.2), metal, M.Metal)
			if plate then plate.Transparency, plate.Name = 1, "Gravure" end
			for _, face in ipairs(plate and { Enum.NormalId.Left, Enum.NormalId.Right } or {}) do
				local g = Instance.new("SurfaceGui")
				g.Face, g.SizingMode, g.PixelsPerStud, g.MaxDistance, g.LightInfluence, g.Parent = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 200, 9, 1, plate
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency, l.Size, l.Text, l.TextScaled = 1, UDim2.new(1, 0, 1, 0), blade.Name, true
				l.TextColor3, l.Font, l.Parent = metal:Lerp(Color3.new(0, 0, 0), 0.62), Enum.Font.Garamond, g
			end
			-- Le fourreau laqué reste à la hanche, lame dedans ou non
			if hip then
				hand, base = hips, hip
				local lacquer = cloth:Lerp(Color3.fromRGB(20, 16, 20), 0.72)
				local function ring(at, h) piece(Vector3.new(0.23, h, 0.2), at, fit, M.Metal) end
				if blade.Shape == 1 or blade.Shape == 3 then
					local h, long = blade.Shape == 1 and 0.58 or 0.24, blade.Shape == 1 and 4 or 4.8
					piece(Vector3.new(0.18, h, long), CFrame.new(0, 0, -0.66 - long / 2), lacquer, M.SmoothPlastic)
					for _, z in ipairs({ -0.8, -1.9, -0.7 - long }) do ring(CFrame.new(0, 0, z), h + 0.06) end
					piece(Vector3.new(0.06, 0.6, 0.12), CFrame.new(0.13, -0.3, -1.9), cloth, M.Fabric)
				else
					local large = blade.Shape == 2
					local h0, h1, long, bend, at, n = large and 0.5 or 0.42, large and 0.8 or 0.36, large and 3.9 or 4.1, large and 9 or 26, CFrame.new(0, 0, -0.62), 8
					for k = 0, n - 1 do
						local h = h0 + (h1 - h0) * k / (n - 1)
						at *= CFrame.Angles(math.rad(bend / n), 0, 0)
						piece(Vector3.new(0.19, h, long / n + 0.06), at * CFrame.new(0, 0, -long / n / 2), lacquer, M.SmoothPlastic)
						if k == 0 or k == 2 or k == n - 1 then ring(at * CFrame.new(0, 0, -long / n / 2), h + 0.06) end
						at *= CFrame.new(0, 0, -long / n)
					end
					piece(Vector3.new(0.06, 0.6, 0.12), CFrame.new(0.13, -0.3, -1.6), cloth, M.Fabric)
				end
			end
		elseif p and p.relic then
			local night, moon = Color3.fromRGB(40, 38, 56), Color3.fromRGB(150, 215, 255)
			handle(Color3.fromRGB(70, 90, 130), Color3.fromRGB(150, 160, 180), 1.1)
			piece(Vector3.new(0.22, 0.62, 0.16), CFrame.new(0, 0, -0.55), Color3.fromRGB(150, 160, 180), M.Metal)
			straight(0.08, 0.38, 3.8, night, Color3.fromRGB(80, 84, 116))
			piece(Vector3.new(0.13, 0.04, 3.5), CFrame.new(0, 0, -2.45), moon, M.Neon)
		elseif e.sabre then
			handle(Color3.fromRGB(120, 30, 30), gold, 1.2)
			piece(Vector3.new(0.12, 0.66, 0.66), roll(-0.56), gold, M.Metal, "Cylinder")
			curved(0.11, 0.38, 0.6, 3.4, 12, steel, Color3.fromRGB(236, 242, 248))
		else
			handle(Color3.fromRGB(150, 34, 34), Color3.fromRGB(120, 108, 100), 1)
			piece(Vector3.new(0.22, 0.6, 0.14), CFrame.new(0, 0, -0.55), Color3.fromRGB(120, 108, 100), M.Metal)
			straight(0.08, 0.32, 3.2, steel, Color3.fromRGB(236, 242, 248))
		end
	elseif weaponId == "Marteau" then -- à la forge
		piece(Vector3.new(0.2, 0.2, 1.7), CFrame.new(0, 0, -0.5), wood, M.Wood)
		piece(Vector3.new(0.5, 0.95, 0.55), CFrame.new(0, 0, -1.4), Color3.fromRGB(78, 78, 88), M.Metal)
		piece(Vector3.new(0.54, 0.16, 0.6), CFrame.new(0, -0.42, -1.4), Color3.fromRGB(120, 120, 132), M.Metal)
	else
		piece(Vector3.new(0.2, 0.2, 7), CFrame.new(0, 0, -1.2), wood, M.Wood)
		for k = 0, 2 do piece(Vector3.new(0.24, 0.24, 0.12), CFrame.new(0, 0, -3.9 + k * 2.7), gold, M.Metal) end
		piece(Vector3.new(0.3, 0.34, 0.3), CFrame.new(0, 0, -4.8), gold, M.Metal)
		piece(Vector3.new(0.09, 0.5, 0.8), CFrame.new(0, 0, -5.35), steel, M.Metal)
		tip(0.09, 0.5, 0.75, CFrame.new(0, 0, -5.75), steel)
		piece(Vector3.new(0.4, 0.4, 0.5), CFrame.new(0, 0, -4.45), Color3.fromRGB(170, 25, 30), M.Fabric)
		piece(Vector3.new(0.12, 0.7, 0.12), CFrame.new(0, -0.45, -4.4), Color3.fromRGB(170, 25, 30), M.Fabric)
	end
	m.Parent = e.model
end

-- Dégainer est immédiat ; ranger prend le temps du geste
function town.wield(e)
	local p = profiles[e.player]
	e.sheathed, e.stowing, e.useAt = false, nil, now()
	e.model:SetAttribute("Range", nil)
	giveWeapon(e, p.weapon)
end
function town.draw(e)
	if not e.player or not profiles[e.player] or e.forging then return end
	e.useAt = now()
	if e.sheathed or e.stowing then town.wield(e) end
end
function town.stow(e)
	local p, token = profiles[e.player], {}
	e.stowing = token
	e.model:SetAttribute("Range", town.blade(p, p.weapon) and "Fourreau" or "Dos")
	task.delay(0.4, function()
		if e.stowing ~= token or not alive(e) or profiles[e.player] ~= p or e.forging then return end
		e.stowing, e.sheathed = nil, true
		giveWeapon(e, p.weapon)
	end)
end

------------------------------------------------------------------
-- Joueurs
------------------------------------------------------------------
local function starterTech()
	local mastery = {}
	for id in pairs(Config.Weapons) do mastery[id] = { Stars = id == "Epee" and 1 or 0, Xp = 0 } end
	return {
		Name = "Premier Souffle", Weapon = "Epee", Principle = "Rapide", Flaw = "Aucune", Seq = "LLH",
		Shape = 1, Style = 1, Stats = { Puissance = 4, Portee = 2, Zone = 2, Vitesse = 2 }, Mastery = mastery, Ready = 0, CooldownTime = 1,
	}
end

-- La tenue du tailleur et l'armure, posées sur le corps du joueur ; l'usure se voit
local BODY = { -- [nom R15] = { nom R6, couleur, épaisseur }
	{ "UpperTorso", "Torso", "A", 0.14 }, { "LowerTorso", "", "B", 0.13 },
	{ "LeftUpperArm", "Left Arm", "A", 0.12 }, { "RightUpperArm", "Right Arm", "A", 0.12 }, { "LeftLowerArm", "", "A", 0.18 }, { "RightLowerArm", "", "A", 0.18 },
	{ "LeftUpperLeg", "Left Leg", "B", 0.1 }, { "RightUpperLeg", "Right Leg", "B", 0.1 }, { "LeftLowerLeg", "", "C", 0.12 }, { "RightLowerLeg", "", "C", 0.12 },
}
function town.crest(part, glyph, image) pcall(function() require(folder:WaitForChild("Gens")).Crest(part, glyph, image) end) end
-- Un combattant garde le corps de l'habitant qu'il était : visage, cheveux, tenue, taille. look : { Job, Seed, Scale }
function town.skin(e, look, weaponId, id)
	local ok, why = pcall(function()
		local People = require(folder:WaitForChild("Gens"))
		local body = People.Look(look.Seed or 1, look.Job)
		local own = body.Prop == "Maitre"
		if not own and weaponId ~= "Poing" then body.Prop = "Aucun" end -- l'arme de combat remplace l'objet qu'il portait
		People.Wear(e.model, body, look.Scale, look.Seed or 1)
		e.own = own
	end)
	e.sabre = id and Config.SabreHouses[id] or nil
	if ok then return true end
	warn("[Murim] Apparence de " .. tostring(look.Job) .. " :", why)
	if id then town.dress(e, { town = { Look = Config.Outfits[id], Outfit = id, Owned = {}, Armour = 0 } }) end
	return false
end
function town.dress(e, p)
	local old = e.model:FindFirstChild("TenueMurim")
	if old then old:Destroy() end
	local w = p.town
	if e.forging then return end -- torse nu à la forge
	local look, armour = p.costume or w.Look or w.Outfit and Config.Outfits[w.Outfit], Config.Armours[w.Armour]
	if not look and not armour then return end
	local m = Instance.new("Model")
	m.Name = "TenueMurim"
	local function put(limb, size, offset, color, material)
		local q = Instance.new("Part")
		q.Size, q.Color, q.Material = size, color, material or Enum.Material.Fabric
		q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
		q.CFrame = limb.CFrame * offset
		q.Parent = m
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = limb, q, q
		return q
	end
	local chest = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
	local hips = e.model:FindFirstChild("LowerTorso") or chest
	local head = e.model:FindFirstChild("Head")
	if not chest then return end
	local c = chest.Size
	if look then
		local wear = not p.costume and w.Owned[w.Outfit] or 100
		local dirt = wear >= 65 and 0 or wear >= 30 and 0.25 or 0.45
		local mud = Color3.fromRGB(74, 62, 52)
		local function tint(k) return look[k]:Lerp(mud, dirt) end
		local skin = Color3.fromRGB(52, 40, 36)
		for i, b in ipairs(BODY) do
			local limb = e.model:FindFirstChild(b[1]) or b[2] ~= "" and e.model:FindFirstChild(b[2])
			-- En lambeaux : une manche et une botte ont disparu
			if limb and not (wear < 30 and (i == 5 or i == 10)) then
				local s = limb.Size
				put(limb, Vector3.new(s.X + b[4], s.Y * 0.98, s.Z + b[4]), CFrame.new(), tint(b[3]))
				if i == 5 or i == 6 then put(limb, Vector3.new(s.X + b[4] + 0.06, 0.14, s.Z + b[4] + 0.06), CFrame.new(0, -s.Y * 0.4, 0), tint("C")) end
				if wear < 65 and i % 2 == 1 then
					put(limb, Vector3.new(s.X * 0.5, 0.12, 0.05), CFrame.new(s.X * 0.1, s.Y * 0.1, -(s.Z + b[4]) / 2 - 0.01) * CFrame.Angles(0, 0, math.rad(35)), skin)
					put(limb, Vector3.new(s.X * 0.35, 0.1, 0.05), CFrame.new(-s.X * 0.12, -s.Y * 0.2, (s.Z + b[4]) / 2 + 0.01) * CFrame.Angles(0, 0, math.rad(-40)), skin)
				end
			end
		end
		-- Col croisé et ceinture
		local front = -(c.Z + 0.14) / 2 - 0.03
		for _, s in ipairs({ -1, 1 }) do put(chest, Vector3.new(0.18, c.Y * 0.85, 0.06), CFrame.new(s * c.X * 0.12, c.Y * 0.08, front - (s > 0 and 0.02 or 0)) * CFrame.Angles(0, 0, math.rad(s * -24)), tint("C")) end
		put(hips, Vector3.new(c.X + 0.26, 0.3, c.Z + 0.26), CFrame.new(0, hips == chest and -c.Y * 0.42 or hips.Size.Y * 0.3, 0), tint("C"))
		if look.Skirt then
			local long = wear < 30 and 0.8 or 1.7
			for _, s in ipairs({ -1, 1 }) do
				put(hips, Vector3.new(c.X * 0.92, s > 0 and long or 1.7, 0.08), CFrame.new(0, -(s > 0 and long or 1.7) / 2 - hips.Size.Y * 0.2, s * (c.Z / 2 + 0.16)) * CFrame.Angles(math.rad(s * -7), 0, 0), tint("A"))
			end
		end
		if look.Cape then
			local long = wear < 30 and 1.5 or 3
			put(chest, Vector3.new(c.X * 1.05, long, 0.08), CFrame.new(0, c.Y / 2 - long / 2, c.Z / 2 + 0.24) * CFrame.Angles(math.rad(-7), 0, 0), tint("B"))
		end
		if look.Glyph then town.crest(put(chest, Vector3.new(1, 1, 0.05), CFrame.new(0, c.Y * 0.06, c.Z / 2 + (look.Cape and 0.42 or 0.14)) * CFrame.Angles(math.rad(look.Cape and -7 or 0), 0, 0), tint("C")), look.Glyph, Config.EmblemImage(look.House)) end
		if look.Mask and head then put(head, Vector3.new(head.Size.X * 1.05, head.Size.Y * 0.4, head.Size.Z * 1.05), CFrame.new(0, -head.Size.Y * 0.24, 0), tint("B")) end
	end
	if armour then
		local metal = w.Armour == 1 and Enum.Material.Leather or Enum.Material.Metal
		put(chest, Vector3.new(c.X + 0.24, c.Y * 0.78, c.Z + 0.26), CFrame.new(0, c.Y * 0.02, 0), armour.Color, metal)
		if w.Armour > 1 then
			for k = -1, 1 do put(chest, Vector3.new(c.X + 0.28, 0.06, c.Z + 0.3), CFrame.new(0, k * c.Y * 0.2, 0), armour.Color:Lerp(Color3.new(0, 0, 0), 0.4), metal) end
			for _, s in ipairs({ -1, 1 }) do put(chest, Vector3.new(0.9, 0.25, c.Z + 0.3), CFrame.new(s * (c.X / 2 + 0.4), c.Y * 0.46, 0) * CFrame.Angles(0, 0, math.rad(s * -14)), armour.Color, metal) end
		end
		if w.Armour == 3 then put(chest, Vector3.new(0.5, 0.5, 0.1), CFrame.new(0, c.Y * 0.12, -(c.Z + 0.26) / 2 - 0.04) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(190, 40, 40), Enum.Material.Metal) end
	end
	m.Parent = e.model
end
-- Chaque coup reçu use la tenue
function town.wear(e, p, damage)
	local id = p.town.Outfit
	local wear = id and p.town.Owned[id]
	if not wear or wear <= 0 then return end
	local after = math.max(0, wear - math.max(1, math.floor(damage * 0.18 + 0.5)))
	p.town.Owned[id] = after
	p.dirty = true
	if Config.WearText(after) ~= Config.WearText(wear) then
		town.dress(e, p)
		town.said(e.player, "Ta tenue est " .. Config.WearText(after) .. " : le tailleur de Luoyang peut la réparer")
	end
end

-- Ceinture aux couleurs de la secte et blason au-dessus de la tête
local function dress(e)
	local p = profiles[e.player]
	for _, n in ipairs({ "CeintureMurim", "BlasonMurim", "EcussonMurim" }) do
		local old = e.model:FindFirstChild(n, true)
		if old then old:Destroy() end
	end
	if p then town.dress(e, p) end
	if not p or not p.sect then return end
	local color = Config.Colors[p.sect.Color].Color
	local waist = e.model:FindFirstChild("LowerTorso") or e.model:FindFirstChild("Torso")
	if waist then
		local belt = Instance.new("Part")
		belt.Name = "CeintureMurim"
		belt.Size = Vector3.new(waist.Size.X + 0.15, 0.35, waist.Size.Z + 0.15)
		belt.Color, belt.Material = color, Enum.Material.Fabric
		belt.CanCollide, belt.CanQuery, belt.CanTouch, belt.Massless = false, false, false, true
		belt.CFrame = waist.CFrame
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = waist, belt, belt
		belt.Parent = e.model
	end
	-- Son propre blason, brodé dans le dos quand la tenue n'en porte pas déjà un
	local back = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
	local worn = p.costume or p.town.Outfit and Config.Outfits[p.town.Outfit]
	if back and not (worn and worn.Glyph) and not e.forging then
		local patch = Instance.new("Part")
		patch.Name, patch.Size, patch.Transparency = "EcussonMurim", Vector3.new(1.1, 1.1, 0.05), 1
		patch.CanCollide, patch.CanQuery, patch.CanTouch, patch.Massless = false, false, false, true
		patch.CFrame = back.CFrame * CFrame.new(0, 0.05, back.Size.Z / 2 + (worn and worn.Cape and 0.42 or 0.12)) * CFrame.Angles(math.rad(worn and worn.Cape and -7 or 0), 0, 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = back, patch, patch
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(100, 100), 1, 90
		Config.DrawEmblem(g, p.sect)
		g.Parent, patch.Parent = patch, e.model
	end
	local head = e.model:FindFirstChild("Head")
	if head then
		local bb = Instance.new("BillboardGui")
		bb.Name = "BlasonMurim"
		bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.new(0, 220, 0, 74), Vector3.new(0, 3, 0), 60
		local icon = Instance.new("Frame")
		icon.BackgroundTransparency = 1
		icon.AnchorPoint, icon.Position, icon.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 0), UDim2.new(0, 40, 0, 40)
		icon.Parent = bb
		Config.DrawEmblem(icon, p.sect)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position, l.Size = UDim2.new(0, 0, 0, 42), UDim2.new(1, 0, 0, 32)
		l.Text = p.sect.Name .. "\n" .. p.sect.Ranks[#p.sect.Ranks]
		l.TextColor3, l.TextStrokeTransparency = Color3.fromRGB(245, 238, 226), 0.1
		l.Font, l.TextSize = Enum.Font.GothamBold, 13
		l.Parent = bb
		bb.Parent = head
	end
end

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

function site.colors(p) return { Roof = Config.Roofs[p.look.Roof].Color, Wall = Config.Walls[p.look.Wall].Color } end
function site.cf(p, piece) return Config.LandCFrame(p.land) * Config.PieceCFrame(piece) end
function site.find(p, uid)
	for i, piece in ipairs(p.pieces) do if piece.Uid == uid then return piece, i end end
	return nil, nil
end
-- Avancement de 0 à 1, ou nil tant que ce n'est qu'un plan
function site.progress(piece)
	local job = piece.Job
	if not job or not job.Mode then return nil end
	if job.Mode == "npc" then return math.clamp(1 - (job.EndsAt - os.time()) / Config.NpcTime[job.Target], 0, 1) end
	return math.clamp(job.Done / Config.Strikes[job.Target], 0, 1)
end
-- Les bonus viennent des bâtiments terminés
function site.count(p)
	for _, id in ipairs(Config.BuildingOrder) do p.build[id] = 0 end
	for _, piece in ipairs(p.pieces) do
		if Config.Pieces[piece.Kind].Building then p.build[piece.Kind] = piece.Level end
	end
end
function site.label(piece, board)
	if not board then return end
	local f = site.progress(piece)
	local name = Config.Pieces[piece.Kind].Name .. (piece.Job.Target > 1 and " niveau " .. piece.Job.Target or "")
	board.Panneau.Texte.Text = name .. "\n" .. (f and "Chantier : " .. math.floor(f * 100) .. " %" or "Plan : il faut un charpentier")
end
function site.dummies(p)
	for _, model in ipairs(p.dummies) do
		ents[model] = nil
		model:Destroy()
	end
	p.dummies = {}
	for _, piece in ipairs(p.pieces) do
		if p.hq and piece.Kind == "Dojo" and piece.Level > 0 then
			for i = 0, piece.Level do
				local at = site.cf(p, piece) * CFrame.new((i - piece.Level / 2) * 7, 0, -(9 + piece.Level) - 5)
				local model, hum, root = Build.dummy(fighters, at, "Mannequin", false)
				newEnt(model, hum, root, nil).static = true
				table.insert(p.dummies, model)
			end
		end
	end
end
function site.draw(player, p, piece)
	if not p.hq then return end
	local old = p.models[piece.Uid]
	if old then old.Model:Destroy() end
	local f = site.progress(piece)
	local model, board = Build.piece(p.hq, site.cf(p, piece), piece, p.sect, Config, site.colors(p), f and math.floor(f * 8) / 8)
	p.models[piece.Uid] = { Model = model, Board = board, Stage = f and math.floor(f * 8) }
	if board then
		site.label(piece, board)
		board.ProximityPrompt.Enabled = not piece.Job.Mode or piece.Job.Mode == "player"
		board.ProximityPrompt.Triggered:Connect(function(worker) site.work(worker, player, piece.Uid, board) end)
	end
end
function site.finish(player, p, piece)
	piece.Level = piece.Job.Target
	piece.Job = nil
	site.count(p)
	site.draw(player, p, piece)
	if piece.Kind == "Dojo" then site.dummies(p) end
	saveSoon(p)
	sendState(player)
	if p.land then fxEvent:FireAllClients("built", { Pos = site.cf(p, piece).Position + Vector3.new(0, 3, 0), Color = Config.Colors[p.color].Color }) end
	tell(player, Config.Pieces[piece.Kind].Name .. " : niveau " .. piece.Level .. " terminé !")
end
-- Un joueur utilise le panneau d'un chantier
function site.work(worker, owner, uid, board)
	local c, p = profiles[worker], profiles[owner]
	local piece = p and site.find(p, uid)
	local job = piece and piece.Job
	if not c or not c.loaded or not job or not c.ent or not alive(c.ent) or (c.ent.root.Position - board.Position).Magnitude > 20 then return end
	if job.Mode == "npc" then return end
	if c.craft.Level < 1 then
		tell(worker, "Il faut un charpentier : va voir celui de la ville")
		return
	elseif c.craft.Level < job.Target then
		tell(worker, "Il faut être charpentier niveau " .. job.Target)
		return
	end
	if not job.Mode then
		if worker == owner then
			local cost = Config.BuildCost(piece.Kind, job.Target)
			if not pay(owner, cost) then
				tell(owner, "Il te faut " .. Config.CostText(cost))
				return
			end
			site.begin(owner, p, piece, worker, 0)
		else
			local offer = site.offers[owner]
			if offer and offer.Until > now() then
				tell(worker, "Le chef de secte répond déjà à une proposition")
				return
			end
			local labour = Config.PlayerLabour[job.Target]
			site.offers[owner] = { Worker = worker, Uid = uid, Until = now() + 25 }
			fxEvent:FireClient(owner, "offer", {
				Who = worker.DisplayName, What = Config.Pieces[piece.Kind].Name .. " niveau " .. job.Target,
				Cost = Config.CostText(Config.WithLabour(Config.BuildCost(piece.Kind, job.Target), labour)),
			})
			tell(worker, "Proposition envoyée au chef de secte : tu gagnerais " .. labour .. " or")
		end
		return
	end
	-- Le chantier est payé : on martèle
	if job.Builder and job.Builder ~= worker and profiles[job.Builder] and now() - (job.Last or 0) < 45 then
		tell(worker, "Un autre charpentier travaille ici")
		return
	end
	if now() < (c.nextStrike or 0) then return end
	c.nextStrike = now() + 0.6
	job.Builder, job.Last = worker, now()
	job.Done += 1
	p.dirty, c.dirty = true, true
	play(c.ent, "Heavy", 1.4)
	fxEvent:FireAllClients("spark", { Pos = board.Position })
	if c.craft.Level < Config.MaxCraft then
		c.craft.Xp += 1
		if c.craft.Xp >= Config.CraftNeed(c.craft.Level) then
			c.craft.Level, c.craft.Xp = c.craft.Level + 1, 0
			tell(worker, "Charpentier niveau " .. c.craft.Level .. " !")
			sendState(worker)
		end
	end
	if job.Done >= Config.Strikes[job.Target] then
		if job.Labour > 0 then
			addRes(worker, "Or", job.Labour)
			tell(worker, "Chantier fini : +" .. job.Labour .. " or")
			saveSoon(c)
		end
		site.finish(owner, p, piece)
	else
		local shown = p.models[uid]
		if shown and shown.Stage ~= math.floor(site.progress(piece) * 8) then site.draw(owner, p, piece) else site.label(piece, board) end
	end
end
function site.begin(owner, p, piece, worker, labour)
	piece.Job.Mode, piece.Job.Done, piece.Job.Labour = "player", 0, labour
	piece.Job.Builder, piece.Job.Last = worker, now()
	site.draw(owner, p, piece)
	saveSoon(p)
	sendState(owner)
	tell(worker, "Le chantier commence : utilise le panneau pour marteler")
end
-- Chantiers du PNJ, y compris le temps passé hors ligne
function site.tick()
	for player, p in pairs(table.clone(profiles)) do
		for _, piece in ipairs(p.loaded and table.clone(p.pieces) or {}) do
			if piece.Job and piece.Job.Mode == "npc" and profiles[player] == p then
				local f, shown = site.progress(piece), p.models[piece.Uid]
				if f >= 1 then
					site.finish(player, p, piece)
				elseif shown and shown.Stage ~= math.floor(f * 8) then
					site.draw(player, p, piece)
				elseif shown then
					site.label(piece, shown.Board)
				end
			end
		end
	end
end

local function drawHQ(player, p)
	clearHQ(p)
	p.models = {}
	if not p.land or not p.sect then return end
	p.hq = Build.land(hqs, "QG_" .. player.UserId, Config.LandCFrame(p.land), p.sect, Config, p.land.Depth, ground, p.land.Half, site.colors(p))
	-- L'herbe haute ne doit pas percer les sols de la secte
	pcall(function()
		local mid, side = Vector3.new(p.land.X, p.land.Y or 0, p.land.Z), p.land.Half * 1.5 + 12
		Workspace.Terrain:ReplaceMaterial(Region3.new(mid - Vector3.new(side, 60, side), mid + Vector3.new(side, 40, side)):ExpandToGrid(4), 4, Enum.Material.Grass, Enum.Material.LeafyGrass)
	end)
	p.hq:SetAttribute("X", p.land.X)
	p.hq:SetAttribute("Z", p.land.Z)
	p.hq:SetAttribute("Half", p.land.Half)
	p.hq:SetAttribute("Secte", p.sect.Name)
	for _, piece in ipairs(p.pieces) do site.draw(player, p, piece) end
	site.dummies(p)
end
local function otherLands(p)
	local list = {}
	for _, other in pairs(profiles) do
		if other ~= p and other.land then table.insert(list, other.land) end
	end
	return list
end
-- spot : { X, Z, Turn }. Renvoie true, ou false et la raison.
local function takeLand(player, p, spot, cost)
	spot.Half = Config.LandHalf[p.size]
	local y, depth = Config.CheckLand(spot, ground, otherLands(p))
	if not y then return false, depth end
	if cost and not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
	releaseLand(p)
	p.land = { X = spot.X, Y = y, Z = spot.Z, Turn = spot.Turn, Depth = depth, Half = spot.Half }
	for _, group in ipairs({ nature, harvest }) do
		for _, item in ipairs(group:GetChildren()) do
			local x, z = item:GetAttribute("X"), item:GetAttribute("Z")
			if x and flat(Vector3.new(x, 0, z), Vector3.new(spot.X, 0, spot.Z)) < spot.Half * 1.42 + 8 then
				table.insert(p.cleared, { item, group })
				item.Parent = nil
			end
		end
	end
	drawHQ(player, p)
	return true
end
-- Au chargement : l'endroit choisi, sinon le plus proche qui convient
local function restoreLand(player, p, wanted)
	if not p.sect then return end
	if takeLand(player, p, wanted) then return end
	for ring = 1, 8 do
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			local spot = { X = wanted.X + math.cos(a) * ring * 70, Z = wanted.Z + math.sin(a) * ring * 70, Turn = wanted.Turn }
			if takeLand(player, p, spot) then
				p.wantedLand = wanted -- on garde le vrai endroit en mémoire
				tell(player, "Ton terrain est pris sur ce serveur : ton QG est juste à côté")
				return
			end
		end
	end
	p.wantedLand = wanted
	tell(player, "Aucune place près de ton terrain sur ce serveur : ton QG t'attend")
end

function site.pack(p)
	local out = {}
	for i, piece in ipairs(p.pieces) do
		local job = piece.Job
		out[i] = {
			Uid = piece.Uid, Kind = piece.Kind, X = piece.X, Z = piece.Z, Turn = piece.Turn, Level = piece.Level,
			Job = job and { Target = job.Target, Mode = job.Mode, EndsAt = job.EndsAt, Done = job.Done, Labour = job.Labour } or nil,
		}
	end
	return out
end
-- Relit les pièces sauvegardées, ou convertit les trois bâtiments fixes des anciennes versions
function site.unpack(p, data, int)
	p.size = int(data.Size, 1, 3) or 1
	if type(data.Look) == "table" then p.look = { Roof = int(data.Look.Roof, 1, #Config.Roofs) or 1, Wall = int(data.Look.Wall, 1, #Config.Walls) or 1 } end
	if type(data.Craft) == "table" then p.craft = { Level = int(data.Craft.Level, 0, Config.MaxCraft) or 0, Xp = int(data.Craft.Xp, 0, 1000) or 0 } end
	p.pieces = {}
	local seen = {}
	if type(data.Pieces) == "table" then
		for _, raw in ipairs(data.Pieces) do
			local info = type(raw) == "table" and Config.Pieces[raw.Kind]
			local x, z, turn = int(raw.X, -80, 80), int(raw.Z, -80, 80), int(raw.Turn, 0, 359)
			if info and x and z and turn and not (info.Building and seen[raw.Kind]) and #p.pieces < 120 then
				seen[raw.Kind] = true
				local piece = { Uid = p.nextUid, Kind = raw.Kind, X = x, Z = z, Turn = turn, Level = int(raw.Level, 0, Config.MaxLevel) or 0 }
				p.nextUid += 1
				local job = raw.Job
				if info.Building and type(job) == "table" and int(job.Target, 1, Config.MaxLevel) == piece.Level + 1 then
					piece.Job = { Target = piece.Level + 1 }
					if job.Mode == "npc" and Config.NpcTime[job.Target] then
						piece.Job.Mode, piece.Job.EndsAt = "npc", int(job.EndsAt, 0, os.time() + 3600) or os.time()
					elseif job.Mode == "player" then
						piece.Job.Mode, piece.Job.Done, piece.Job.Labour = "player", int(job.Done, 0, 99) or 0, int(job.Labour, 0, 999) or 0
					end
				end
				if piece.Level > 0 or piece.Job then table.insert(p.pieces, piece) end
			end
		end
	elseif type(data.Build) == "table" then
		for _, id in ipairs(Config.BuildingOrder) do
			local level = int(data.Build[id], 0, Config.MaxLevel) or 0
			if level > 0 then
				local info = Config.Buildings[id]
				table.insert(p.pieces, { Uid = p.nextUid, Kind = id, X = info.X, Z = info.Z, Turn = info.Turn % 360, Level = level })
				p.nextUid += 1
			end
		end
	end
	site.count(p)
end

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
			.. (Config.Leaps(p.body.Level) > Config.Leaps(p.body.Level - 1) and ", sauts de mur en mur : " .. Config.Leaps(p.body.Level) or ""))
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
			Stats = tech.Stats, Shape = tech.Shape, Style = tech.Style, Mastery = tech.Mastery,
		}
	end
	return {
		Version = 1, Techs = techs, Weapon = p.weapon, Color = p.color, Sect = p.sect, Seal = p.seal or false,
		Res = table.clone(p.res), Pieces = site.pack(p), Size = p.size, Look = table.clone(p.look), Craft = table.clone(p.craft),
		Land = p.wantedLand or p.land,
		Body = table.clone(p.body), Relic = p.relic, Elixir = p.elixir, Tuto = p.tuto, Birth = p.birth,
		Rep = p.rep, Mission = p.mission, Seen = p.seen, Forge = p.forge, Rested = p.rested, Town = p.town, Keys = p.keys, Slots = p.slots,
		Arts = p.arts, Art = p.art, Cultivation = p.cultivation, Faction = p.faction, Line = p.line, Fiefs = p.fiefs, Racket = p.racket, Passes = p.passes, Met = p.met, Spy = p.spy, Read = p.read,
		At = p.last, Arcanes = p.arcanes, Arcane = p.arcane, ArcaneAt = p.arcaneAt,
		Wanted = p.wanted, Jail = p.jail, Crimes = p.crimes, Grudge = table.clone(p.grudge),
		Lock = not release and { Job = game.JobId, Time = os.time() } or nil,
	}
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
	while not ombres.unpack or not quarters.unpack or not town.line or not town.eveil do task.wait() end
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
				for _, free in ipairs({ "N", "J", "X", "Z", "O", "L", "P", "B", "V", "Seven", "Eight", "Nine", "Zero", "Minus", "Equals", "Comma", "Period" }) do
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
		p.mission = { Id = data.Mission.Id, N = int(data.Mission.N, 0, 99) or 0 }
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
	p.cultivation = Cultivation.Unpack(data.Cultivation, function(id, c) if id == "Commun" then return c.Realm >= 2 end return voie.knows(p, id) end)
	local b = data.Birth
	if type(b) == "table" and Config.Origins[b.Origin] and Config.Talents[b.Talent] then
		p.birth = { Origin = b.Origin, Talent = b.Talent, Family = b.Origin == "Famille" and (int(b.Family, 1, #Config.Families) or 1) or nil }
		if not p.town.Constitution then p.town.Constitution, p.dirty = Config.DrawBody(Random.new():NextNumber()), true end -- né avant les constitutions : un seul tirage, gardé
	end
	if type(data.Techs) == "table" then
		p.techs = {}
		for i = 1, Config.Slots do
			local raw = data.Techs[tostring(i)]
			local clean = raw and Config.Validate(raw, p.techs, 1)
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
		for i = 1, 4 do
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
			if not ok or not busy or profiles[player] ~= p then break end
			task.wait(4)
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
	player:SetAttribute("Arme", p.weapon)
	if p.ent and alive(p.ent) then
		giveWeapon(p.ent, p.weapon)
		dress(p.ent)
		applyBody(p.ent, true)
		if p.jail then law.lock(p) end
		town.eveil.back(player, p, p.ent) -- là où il était en partant
	end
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
		if profiles[player] then profiles[player].fell = true end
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
	if p and p.loaded then town.eveil.back(player, p, e) end
	character.Destroying:Once(function() ents[character] = nil end)
end

-- Demandes du chef de secte. Chacune renvoie true ou false, puis un texte.
site.actions = {}
local function whole(v, lo, hi) return type(v) == "number" and v == v and v >= lo and v <= hi and v % 1 == 0 end
function site.actions.piece(player, p, a)
	if not p.land then return false, "Choisis d'abord où installer ta secte." end
	if type(a) ~= "table" or not whole(a.X, -80, 80) or not whole(a.Z, -80, 80) or not whole(a.Turn, 0, 359) then return false, "Endroit illisible." end
	local moved = a.Uid ~= nil and site.find(p, a.Uid) or nil
	if a.Uid ~= nil and not moved then return false, "Cette pièce n'existe plus." end
	local kind = moved and moved.Kind or a.Kind
	local info = type(kind) == "string" and Config.Pieces[kind]
	if not info then return false, "Pièce inconnue." end
	local new = { Kind = kind, X = a.X, Z = a.Z, Turn = a.Turn }
	local ok, reason = Config.CheckPiece(new, p.pieces, p.size, moved and moved.Uid)
	if not ok then return false, reason end
	if moved then
		if info.Building and moved.Level > 0 and not pay(player, Config.MoveCost) then return false, "Déplacer un bâtiment coûte " .. Config.CostText(Config.MoveCost) .. "." end
		moved.X, moved.Z, moved.Turn = a.X, a.Z, a.Turn
		new = moved
	else
		if not info.Building and not pay(player, info.Cost) then return false, "Il te faut " .. Config.CostText(info.Cost) .. "." end
		new.Uid, new.Level = p.nextUid, info.Building and 0 or 1
		if info.Building then new.Job = { Target = 1 } end
		p.nextUid += 1
		table.insert(p.pieces, new)
	end
	site.draw(player, p, new)
	if kind == "Dojo" then site.dummies(p) end
	saveSoon(p)
	sendState(player)
	if moved then return true, info.Name .. " : déplacé." end
	return true, info.Building and "Plan posé ! Va voir un charpentier, en ville ou parmi les joueurs." or info.Name .. " : posé."
end
function site.actions.unpiece(player, p, uid)
	local piece, index = site.find(p, uid)
	if not piece then return false, "Cette pièce n'existe plus." end
	local info = Config.Pieces[piece.Kind]
	local text
	if not info.Building then
		for id, n in pairs(info.Cost) do addRes(player, id, math.floor(n / 2)) end
		text = info.Name .. " : retiré, moitié du prix rendue."
	elseif piece.Job and not piece.Job.Mode then
		text = "Plan annulé."
	else
		return false, piece.Job and "Le chantier a commencé." or "Un bâtiment se déplace, mais ne se retire pas."
	end
	if info.Building and piece.Level > 0 then
		piece.Job = nil
		site.draw(player, p, piece)
	else
		table.remove(p.pieces, index)
		if p.models[uid] then p.models[uid].Model:Destroy() end
		p.models[uid] = nil
	end
	saveSoon(p)
	sendState(player)
	return true, text
end
function site.actions.upgrade(player, p, uid)
	local piece = site.find(p, uid)
	if not piece or not Config.Pieces[piece.Kind].Building then return false, "Bâtiment inconnu." end
	if piece.Job then return false, "Il y a déjà un plan pour ce bâtiment." end
	if piece.Level >= Config.MaxLevel then return false, "Ce bâtiment est déjà au niveau maximum." end
	piece.Job = { Target = piece.Level + 1 }
	site.draw(player, p, piece)
	saveSoon(p)
	sendState(player)
	return true, "Plan d'agrandissement posé. Va voir un charpentier."
end
function site.actions.hire(player, p, uid)
	local piece = site.find(p, uid)
	local job = piece and piece.Job
	if not job or job.Mode then return false, "Aucun plan en attente." end
	if not nearEnough(player, Config.Carpenter, 28) and not nearEnough(player, Config.CitySpot("Menuisier"), 30) then return false, "Le charpentier est trop loin." end
	if not p.land then return false, "Ta secte n'est pas installée sur ce serveur." end
	if job.Target > Config.NpcMaxLevel then return false, "Je ne sais pas faire aussi beau. Trouve un joueur charpentier de niveau " .. job.Target .. "." end
	local cost = Config.WithLabour(Config.BuildCost(piece.Kind, job.Target), Config.NpcLabour[job.Target])
	if not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
	job.Mode, job.EndsAt = "npc", os.time() + Config.NpcTime[job.Target]
	site.draw(player, p, piece)
	saveSoon(p)
	sendState(player)
	return true, "Marché conclu ! Mes hommes finiront dans " .. Config.NpcTime[job.Target] / 60 .. " minutes, même si tu pars."
end
function site.actions.craft(player, p)
	if not nearEnough(player, Config.Carpenter, 28) and not nearEnough(player, Config.CitySpot("Menuisier"), 30) then return false, "Le charpentier est trop loin." end
	if p.craft.Level > 0 then return false, "Tu es déjà charpentier." end
	p.craft = { Level = 1, Xp = 0 }
	saveSoon(p)
	sendState(player)
	return true, "Te voilà apprenti charpentier ! Utilise le panneau d'un plan pour proposer tes services."
end
function site.actions.accept(player, p, yes)
	local offer = site.offers[player]
	site.offers[player] = nil
	if not offer or offer.Until < now() then return false, "La proposition a expiré." end
	local worker = profiles[offer.Worker]
	if yes ~= true then
		if worker then tell(offer.Worker, "Le chef de secte a refusé") end
		return true, "Proposition refusée."
	end
	local piece = site.find(p, offer.Uid)
	if not worker or not piece or not piece.Job or piece.Job.Mode then return false, "Ce n'est plus possible." end
	local labour = Config.PlayerLabour[piece.Job.Target]
	local cost = Config.WithLabour(Config.BuildCost(piece.Kind, piece.Job.Target), labour)
	if not pay(player, cost) then
		tell(offer.Worker, "Le chef de secte n'a pas de quoi payer")
		return false, "Il te faut " .. Config.CostText(cost) .. "."
	end
	site.begin(player, p, piece, offer.Worker, labour)
	return true, "Contrat signé !"
end
function site.actions.look(player, p, a)
	if type(a) ~= "table" or not whole(a.Roof, 1, #Config.Roofs) or not whole(a.Wall, 1, #Config.Walls) then return false, "Couleur inconnue." end
	p.look = { Roof = a.Roof, Wall = a.Wall }
	p.dirty = true
	drawHQ(player, p)
	sendState(player)
	return true, "Couleurs changées."
end
function site.actions.expand(player, p)
	local cost = Config.LandCost[p.size + 1]
	if not cost then return false, "Ton terrain est déjà au maximum." end
	if not p.land then return false, "Choisis d'abord où installer ta secte." end
	local spot = { X = p.land.X, Z = p.land.Z, Turn = p.land.Turn }
	p.size += 1
	local ok, reason = takeLand(player, p, spot, cost)
	if not ok then
		p.size -= 1
		return false, reason
	end
	saveSoon(p)
	sendState(player)
	return true, "Ton terrain s'agrandit !"
end

-- Services de Luoyang et missions
function site.mission(player, id)
	local p = profiles[player]
	local mission = p and p.mission and Config.Missions[p.mission.Id]
	if not mission or mission.Id ~= id or p.mission.N >= mission.Need then return end
	p.mission.N += 1
	p.dirty = true
	tell(player, mission.Name .. " : " .. p.mission.N .. " / " .. mission.Need .. (p.mission.N >= mission.Need and ". Va chercher ta récompense à l'Alliance !" or ""))
	sendState(player)
end
local function atPlace(player, id) return nearEnough(player, Config.CitySpot(id), 30) end
function site.actions.mission(player, p, id)
	if not atPlace(player, "Alliance") and not nearEnough(player, Config.Siege, 20) then return false, "Le bureau de l'Alliance est trop loin." end
	if id == "rendre" then
		local mission = p.mission and Config.Missions[p.mission.Id]
		if not mission then return false, "Tu n'as pas de mission." end
		if mission.Give then
			if not pay(player, mission.Give) then return false, "Il manque : " .. Config.CostText(mission.Give) .. "." end
		elseif p.mission.N < mission.Need then
			return false, "Ce n'est pas encore fait."
		end
		p.mission = nil
		local neat = p.town.Outfit and Config.WearText(p.town.Owned[p.town.Outfit]) == "propre" and Config.NeatRep or 0
		p.rep += mission.Rep + neat
		addRes(player, "Or", mission.Gold)
		saveSoon(p)
		sendState(player)
		return true, "Bien joué : +" .. mission.Gold .. " or, +" .. (mission.Rep + neat) .. " de réputation" .. (neat > 0 and " (tenue propre)" or "") .. ". On te dit « " .. Config.FameName(p.rep) .. " »."
	elseif id == "laisser" then
		p.mission = nil
		saveSoon(p)
		sendState(player)
		return true, "Mission abandonnée."
	end
	if not whole(id, 1, #Config.Missions) then return false, "Mission inconnue." end
	if p.mission then return false, "Finis d'abord ta mission en cours." end
	p.mission = { Id = id, N = 0 }
	saveSoon(p)
	sendState(player)
	return true, Config.Missions[id].Text
end
function site.actions.care(player, p)
	if not atPlace(player, "Clinique") then return false, "La clinique est trop loin." end
	local e = p.ent
	if e.hum.Health >= e.hum.MaxHealth then return false, "Tu es en pleine santé. Garde ton or." end
	if not pay(player, { Or = Config.HealCost }) then return false, "Il te faut " .. Config.HealCost .. " or." end
	e.hum.Health = e.hum.MaxHealth
	return true, "Le médecin referme tes blessures."
end
function site.actions.forge(player, p)
	if not atPlace(player, "Forge") then return false, "La forge est trop loin." end
	local cost = Config.ForgeCost[p.forge + 1]
	if not cost then return false, "Je ne peux pas faire mieux. Il faudrait un forgeron de légende." end
	if not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
	p.forge += 1
	saveSoon(p)
	sendState(player)
	return true, "Tes armes sont affûtées : +" .. math.floor(p.forge * Config.ForgePower * 100 + 0.5) .. " % de dégâts à l'épée et à la lance."
end
function site.actions.travel(player, p, id)
	local goal = whole(id, 1, #Config.Relays) and Config.Relays[id]
	if not goal then return false, "Relais inconnu." end
	local here
	for i, relay in ipairs(Config.Relays) do if nearEnough(player, Vector3.new(relay.X, (relay.Y or 0) + 3, relay.Z), 32) then here = i end end
	if not here then return false, "Le relais est trop loin." end
	if here == id then return false, "Tu y es déjà." end
	if not p.seen[id] then return false, "Va d'abord là-bas à pied une fois." end
	local mission = p.mission and Config.Missions[p.mission.Id]
	if mission and mission.X and p.mission.N == 0 and flat(Vector3.new(goal.X, 0, goal.Z), Vector3.new(mission.X, 0, mission.Z)) < 150 then
		return false, "Ta mission se fait à pied : le relais refuse de porter ce colis."
	end
	if not pay(player, { Or = Config.TravelCost }) then return false, "Il te faut " .. Config.TravelCost .. " or." end
	local pos = Vector3.new(goal.X, (goal.Y or 0) + 4, goal.Z)
	stopClimbing(p.ent)
	pcall(function() player:RequestStreamAroundAsync(pos, 3) end)
	if not p.ent or not alive(p.ent) then return false, "Réessaie." end
	p.ent.model:PivotTo(CFrame.new(pos))
	return true, "Te voilà à destination : " .. goal.Name .. "."
end
-- Relais découverts et livraisons
task.spawn(function()
	while true do
		task.wait(1)
		for player, p in pairs(table.clone(profiles)) do
			local e = p.ent
			if p.loaded and e and alive(e) and not p.dream then
				-- Filet de sécurité : passé sous la carte, on est remonté sur le sol au même endroit
				local at = e.root.Position
				local floor = at.X > 1010 and Config.Ground(at.X, at.Z) or 0
				if at.Y < floor - 14 then
					pcall(function() player:RequestStreamAroundAsync(Vector3.new(at.X, floor, at.Z), 3) end)
					if alive(e) then
						stopClimbing(e)
						e.root.AssemblyLinearVelocity = Vector3.zero
						e.model:PivotTo(CFrame.new(at.X, math.max(ground(at.X, at.Z) or floor, floor) + 5, at.Z))
						e.invuln = now() + 3
					end
				end
				for i, relay in ipairs(Config.Relays) do
					if not p.seen[i] and flat(e.root.Position, Vector3.new(relay.X, 0, relay.Z)) < 45 then
						p.seen[i] = true
						p.dirty = true
						tell(player, "Relais découvert : " .. relay.Name)
						sendState(player)
					end
				end
				local mission = p.mission and Config.Missions[p.mission.Id]
				if mission and mission.X and p.mission.N == 0 and flat(e.root.Position, Vector3.new(mission.X, 0, mission.Z)) < 60 then
					site.mission(player, mission.Id)
				end
			end
		end
	end
end)

-- Menu admin : le serveur vérifie lui-même qui demande
local function isAdmin(player)
	return game:GetService("RunService"):IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
end

local function onPlayer(player)
	if profiles[player] then return end
	buckets[player] = {}
	local profile = {
		techs = { starterTech() }, weapon = "Epee", color = 1, sect = nil, seal = false, banBroken = 0,
		res = table.clone(Config.StartRes), build = { Dojo = 0, Biblio = 0, Meditation = 0 }, dummies = {}, models = {},
		pieces = {}, nextUid = 1, size = 1, look = { Roof = 1, Wall = 1 }, craft = { Level = 0, Xp = 0 }, cleared = {},
		body = { Level = 0, Xp = 0 }, relic = false, elixir = false, tuto = 1, tutoN = 0,
		rep = 0, mission = nil, seen = table.create(#Config.Relays, false), forge = 0, rested = 0, arts = {}, art = nil, town = town.fresh(), keys = {}, slots = 3,
		wanted = 0, crimes = 0, jail = nil, grudge = {},
		line = { Heirs = {}, Prize = 0 }, cultivation = Cultivation.Fresh(), faction = nil, fiefs = {}, racket = {}, passes = {}, met = {}, read = {}, spy = { Trust = 0, Breath = 0 }, arcanes = {}, arcaneAt = {},
		loaded = false, canSave = false, dirty = false,
	}
	profiles[player] = profile
	player:SetAttribute("Arme", "Epee")
	player:SetAttribute("Admin", isAdmin(player))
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
	if kind == "voler" then return town.eveil.fly(player, p, e, arg) end
	if e.air == "Epee" and (kind == "key" or kind == "climb" or kind == "leap" or kind == "weapon" or kind == "transmis" or kind == "interdit" or kind == "light") then return end -- debout sur son épée, on ne se bat pas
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
		if p.lift then town.eveil.beat(player, p, arg) elseif p.brew then quarters.beat(player, p, arg) else voie.beat(player, p, arg) end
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
	-- Né dans une maison, on en porte la tenue et l'emblème ; son Qi vient de Config.QiOf
	local robe = Config.BirthHouse(p.birth) or origin == "Disciple" and "Disciple" or nil
	if robe then p.town.Owned[robe], p.town.Outfit = 100, robe end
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

local admin = {}
function admin.wanted(p, player)
	if p.jail then return "Tu es en prison : efface d'abord ta prime." end
	law.crime(player, p, 150, 0, "Accusé")
	if p.ent and law.near(p.ent.root.Position) then law.chase(player, p, 3) end
	return "Prime sur ta tête : " .. p.wanted .. " or. Va voir le mur des recherchés, place centrale de Luoyang."
end
function admin.clean(p, player)
	law.free(player, p)
	p.grudge, p.feud = {}, nil
	law.remember(player, p)
	return "Ton nom est propre, et tu es libre."
end
function admin.fame(p) p.rep += 50 return "Réputation : " .. p.rep .. ", " .. Config.FameName(p.rep) .. "." end
function admin.tuto(p, player)
	if p.birth then return "Le tuto est déjà fini." end
	p.tuto, p.tutoN = #Config.Tuto + 1, 0
	birth.show(player, p)
	return "Tuto fini : la Porte du murim est ouverte, dans la cour du dojo."
end
for _, id in ipairs(Config.OriginOrder) do
	admin["naitre" .. id] = function(p, player)
		if p.dream then return "Attends la fin du songe." end
		p.tuto = #Config.Tuto + 1
		birth.start(player, p, id)
		return Config.OriginText(p.birth) .. ", talent " .. string.lower(Config.Talents[p.birth.Talent].Name) .. "."
	end
end
-- Pour essayer chaque corps, dans l'ordre
function admin.corps(p, player, e)
	local order = Config.ConstitutionOrder
	p.town.Constitution = order[(table.find(order, p.town.Constitution or "Ordinaire") or 1) % #order + 1]
	p.cultivation.SwordMastery = 1
	applyBody(e, false)
	sendState(player)
	local def = Config.Constitutions[p.town.Constitution]
	return def.Name .. (def.Tier ~= "" and " (" .. def.Tier .. ")" or "") .. " : " .. def.Text
end
function admin.arts(p)
	for _, d in ipairs(Config.Domains) do
		p.arts[d.Id] = p.arts[d.Id] or { N = 1, At = 0 }
		p.town.Owned[d.Id] = 100
	end
	return "Les " .. #Config.Domains .. " arts, leurs tenues et leurs neigong sont à toi (Mon personnage, Techniques)."
end
function admin.seal(p) p.seal = true return "Tu as le Sceau du maître." end
function admin.res(_, player)
	for _, id in ipairs(Config.ResOrder) do addRes(player, id, 500) end
	return "+500 de chaque ressource."
end
function admin.body(p, _, e)
	p.body.Level, p.body.Xp = math.min(Config.MaxBody, p.body.Level + 2), 0
	applyBody(e, true)
	return "Arts externes niveau " .. p.body.Level .. ", " .. Config.Leaps(p.body.Level) .. " saut(s) de mur en mur."
end
function admin.stars(p)
	for _, tech in pairs(p.techs) do
		for _, m in pairs(tech.Mastery) do m.Stars, m.Xp = Config.MaxStars, 0 end
	end
	return "Toutes tes techniques sont à 12 étoiles."
end
function admin.relic(p, _, e)
	p.relic, p.elixir = true, true
	giveWeapon(e, p.weapon)
	applyBody(e, false)
	return "Tu as la Lame du Silence et l'élixir."
end
function admin.craft(p) p.craft = { Level = Config.MaxCraft, Xp = 0 } return "Tu es maître charpentier." end
function admin.finish(p, player)
	local n = 0
	for _, piece in ipairs(p.pieces) do
		if piece.Job then
			n += 1
			site.finish(player, p, piece)
		end
	end
	return n .. " chantier(s) terminé(s)."
end
function admin.heal(_, _, e)
	e.hum.Health = e.hum.MaxHealth
	setQi(e, maxQi(e))
	setStamina(e, math.huge)
	return "Vie et Qi au maximum."
end
function admin.god(p)
	p.god = not p.god
	return p.god and "Tu es invincible." or "Tu n'es plus invincible."
end
function admin.reset(p, player, e)
	releaseLand(p)
	p.wantedLand, p.sect, p.seal, p.god, p.relic, p.elixir = nil, nil, false, false, false, false
	p.techs, p.weapon, p.color = { starterTech() }, "Epee", 1
	p.pieces, p.models, p.size, p.look, p.craft = {}, {}, 1, { Roof = 1, Wall = 1 }, { Level = 0, Xp = 0 }
	site.count(p)
	p.body = { Level = 0, Xp = 0 }
	p.arts, p.art = {}, nil
	p.cultivation, p.trial, p.epiphany, p.nextEpiphany, p.qiSeal = Cultivation.Fresh(), nil, nil, nil, nil
	p.faction, p.fiefs, p.racket, p.saved, p.callAt = nil, {}, {}, nil, nil
	p.line, p.lineTech = { Heirs = {}, Prize = 0 }, nil
	town.line.show(player, p)
	p.passes, p.met, p.heat, p.rounds, p.costume = {}, {}, nil, nil, nil
	ombres.unpack(p, {})
	quarters.unpack(p, {})
	p.brew = nil
	town.eveil.unpack(p, {}, function() end)
	town.eveil.land(e)
	p.birth, p.tuto, p.tutoN = nil, 1, 0
	p.rep, p.mission, p.seen, p.forge, p.rested = 0, nil, table.create(#Config.Relays, false), 0, 0
	p.town, p.tiger, p.pillAt, p.slots = town.fresh(), nil, nil, 3
	law.free(player, p)
	p.crimes, p.grudge, p.feud = 0, {}, nil
	law.remember(player, p)
	birth.show(player, p)
	for id, n in pairs(Config.StartRes) do addRes(player, id, n - p.res[id]) end
	player:SetAttribute("Arme", "Epee")
	giveWeapon(e, "Epee")
	dress(e)
	applyBody(e, true)
	return "Partie remise à zéro."
end
local function teleport(p, player, e, place)
	if p.jail then return false, "Tu es en prison : utilise d'abord « Effacer ma prime »." end
	local goal
	if place.X then
		goal = Vector3.new(place.X, place.Y, place.Z)
	elseif p.land then
		goal = (Config.LandCFrame(p.land) * CFrame.new(0, 4, -20)).Position
	else
		return false, "Tu n'as pas encore de QG."
	end
	stopClimbing(e)
	pcall(function() player:RequestStreamAroundAsync(goal, 3) end)
	if not alive(e) then return false, "Réessaie après ta réapparition." end
	e.model:PivotTo(CFrame.new(goal))
	return true, "Te voilà : " .. place.Name .. "."
end

@@TRADES@@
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
		p.techs[slot] = nil
		p.dirty = true
		sendState(player)
		return true, "Technique oubliée."
	elseif kind == "create" then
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
		p.techs[slot] = clean
		saveSoon(p)
		sendState(player)
		birth.step(player, "Creer", 1)
		return true, "« " .. name .. " » est née !"
	end
	return false, "Demande inconnue."
end

------------------------------------------------------------------
-- Mannequins (posés par l'installateur) et maître du dojo
------------------------------------------------------------------
for _, model in ipairs(fighters:GetChildren()) do
	local hum = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if hum and root then
		local e = newEnt(model, hum, root, nil)
		e.static = true
		if model:GetAttribute("Frappe") then
			task.spawn(function()
				while model.Parent do
					task.wait(2.6)
					if now() >= e.stun and #findTargets(e, 9, 360, 1) > 0 then
						local target = findTargets(e, 9, 360, 1)[1]
						local pos = root.Position
						local look = Vector3.new(target.root.Position.X, pos.Y, target.root.Position.Z)
						if (look - pos).Magnitude > 0.5 then model:PivotTo(CFrame.lookAt(pos, look)) end
						fxEvent:FireAllClients("warn", { Model = model, Time = 0.6 })
						task.wait(0.6)
						fxEvent:FireAllClients("slash", { CF = root.CFrame, Range = 9, Angle = 140, Heavy = true, Weapon = "Lance" })
						for _, b in ipairs(findTargets(e, 9, 140, 4)) do strike(e, b, 8, { Stun = 0.2, Knock = 12 }) end
					end
				end
			end)
		end
	end
end

local HOME = CFrame.new(Config.RingCenter + Vector3.new(0, 4, -16)) * CFrame.Angles(0, math.pi, 0)

local function buildHuman(name, cloth, legs, health, speed, at)
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = Color3.fromRGB(225, 180, 145)
	desc.TorsoColor, desc.LeftArmColor, desc.RightArmColor = cloth, cloth, cloth
	desc.LeftLegColor, desc.RightLegColor = legs, legs
	local model = Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	model.Name = name
	local animate = model:FindFirstChild("Animate")
	if animate then animate:Destroy() end
	local hum = model:FindFirstChildOfClass("Humanoid")
	hum.MaxHealth, hum.Health = health, health
	hum.WalkSpeed = speed
	hum.DisplayName = name
	model:PivotTo(at)
	-- Un coup ne fait plus basculer personne ; un vaincu met un genou à terre au lieu de s'écrouler
	hum.BreakJointsOnDeath, hum.RequiresNeck = false, false
	for _, s in ipairs({ "FallingDown", "Ragdoll", "Tripped" }) do pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType[s], false) end) end
	local root = model:FindFirstChild("HumanoidRootPart")
	hum.Died:Once(function()
		local e = ents[model]
		if e then for _, track in pairs(e.tracks) do track:Stop(0.1) end end
		if root and root.Parent then
			root.AssemblyLinearVelocity = Vector3.zero
			local look = root.CFrame.LookVector
			look = Vector3.new(look.X, 0, look.Z)
			if look.Magnitude > 0.05 then root.CFrame = CFrame.lookAt(root.Position, root.Position + look) end
			root.Anchored = true
		end
		model:SetAttribute("Genou", true)
	end)
	return model, hum, root
end

local function nearestInRing(e)
	local best, dist = nil, math.huge
	for _, b in pairs(ents) do
		if b.player and alive(b) and inRing(b.root.Position) then
			local d = (b.root.Position - e.root.Position).Magnitude
			if d < dist then best, dist = b, d end
		end
	end
	return best, dist
end

local function face(e, target)
	local a, b = e.root.Position, target.root.Position
	local look = Vector3.new(b.X, a.Y, b.Z)
	if (look - a).Magnitude > 0.5 then e.root.CFrame = CFrame.lookAt(a, look) end
end

local ORANGE = Color3.fromRGB(255, 120, 60)
local MASTER = { Name = "Lune Brisée", Weapon = "Epee", Light = 8, Heavy = 15, Tech = 26, TechDelay = 9, Color = ORANGE, Seed = 4242, Shape = 3 }

local function foeAttack(e, target, kind, spec)
	local windup = kind == "tech" and 1 or kind == "heavy" and 0.65 or 0.45
	e.token += 1
	local token = e.token
	face(e, target)
	e.hum:Move(Vector3.zero)
	if kind == "tech" then
		fxEvent:FireAllClients("cast", { Model = e.model, Name = spec.Name, Color = spec.Color, Time = windup, Seed = spec.Seed, Hits = 1 })
	else
		fxEvent:FireAllClients("warn", { Model = e.model, Time = windup, Light = kind == "light" })
		town.swing(e, kind == "heavy", windup, kind == "light" and 0.3 or 0.6)
	end
	task.wait(windup)
	if e.token ~= token or not alive(e) then return end
	if kind == "tech" then
		fxEvent:FireAllClients("tech", { CF = e.root.CFrame, Range = 13, Angle = 110, Color = spec.Color, Principle = "Lourd", Index = 1, Seed = spec.Seed, Shape = spec.Shape })
		for _, b in ipairs(findTargets(e, 13, 110, 4)) do
			strike(e, b, spec.Tech, { Break = true, Knock = 50, Stun = 0.4, Tech = true, Color = spec.Color })
		end
	else
		local heavy = kind == "heavy"
		fxEvent:FireAllClients("slash", { CF = e.root.CFrame, Range = 8, Angle = heavy and 120 or 80, Heavy = heavy, Weapon = spec.Weapon, Model = e.model })
		for _, b in ipairs(findTargets(e, 8, 100, heavy and 3 or 1)) do
			strike(e, b, heavy and spec.Heavy or spec.Light, { Stun = heavy and 0.4 or 0.15, Knock = heavy and 25 or 4, Heavy = heavy })
		end
	end
	task.wait(kind == "light" and 0.3 or 0.6)
end

-- Au contact : technique, coup léger, coup lourd ou garde
local function foeFight(e, target, spec, rng)
	if brain.fight(e, target, spec, rng) then return end
	e.hum:MoveTo(e.root.Position)
	local roll = rng:NextNumber()
	if spec.Tech and not spec.Tier and now() > e.nextTech then
		e.nextTech = now() + spec.TechDelay
		foeAttack(e, target, "tech", spec)
	elseif roll < 0.5 then
		foeAttack(e, target, "light", spec)
	elseif roll < 0.75 then
		foeAttack(e, target, "heavy", spec)
	else
		face(e, target)
		e.blocking, e.blockStart = true, now() - 1
		e.model:SetAttribute("Garde", true)
		task.wait(rng:NextNumber(0.6, 1.1))
		e.blocking = false
		e.model:SetAttribute("Garde", false)
	end
end

local function walkAnim(e, moving)
	if moving then
		play(e, "Run")
	elseif e.tracks.Run and e.tracks.Run.IsPlaying then
		e.tracks.Run:Stop(0.15)
	end
end

local function runMaster()
	local rng = Random.new()
	while true do
		local ok, model, hum, root = pcall(buildHuman, "Maître du dojo", Color3.fromRGB(35, 32, 45), Color3.fromRGB(20, 18, 25), 300, 13, HOME)
		if not ok or not hum or not root then
			warn("[Murim] Le maître n'a pas pu apparaître :", model)
			task.wait(10)
			continue
		end
		model.Parent = fighters
		pcall(function() root:SetNetworkOwner(nil) end)
		local e = newEnt(model, hum, root, nil)
		e.boss = true
		e.hitBy = {}
		town.skin(e, { Job = "Maître du dojo", Seed = 77 }, "Epee")
		giveWeapon(e, "Epee")
		play(e, "Idle")
		e.nextTech = now() + 8
		while alive(e) do
			task.wait(0.1)
			if root.Position.Y < Config.RingCenter.Y - 30 then model:PivotTo(HOME) end
			local target, dist = nearestInRing(e)
			local moving = false
			if now() < e.stun then
				hum:MoveTo(root.Position)
			elseif not target then
				-- Personne sur l'estrade : il rentre et récupère
				if (root.Position - HOME.Position).Magnitude > 6 then
					hum:MoveTo(HOME.Position)
					moving = true
				end
				hum.Health = math.min(hum.MaxHealth, hum.Health + 3)
			elseif dist > 6.5 then
				hum:MoveTo(target.root.Position)
				moving = true
			else
				foeFight(e, target, MASTER, rng)
			end
			walkAnim(e, moving)
		end
		ents[model] = nil
		fxEvent:FireAllClients("tell", "Le maître s'incline. Il revient dans 6 secondes.")
		for player in pairs(e.hitBy) do
			local p = profiles[player]
			birth.step(player, "Maitre", 1)
			if p and not p.seal then
				p.seal = true
				saveSoon(p)
				sendState(player)
				tell(player, p.birth and "Le maître te remet son Sceau : tu peux fonder ta secte ([Secte])" or "Le maître te remet son Sceau, la clé du vrai murim")
			end
		end
		task.wait(6)
		model:Destroy()
	end
end
task.spawn(runMaster)

-- Marchand et charpentier derrière leur comptoir
task.spawn(function()
	for _, npc in ipairs({
		{ "Marchand", Color3.fromRGB(120, 45, 60), Config.Market + Vector3.new(0, 3.7, 1), Config.Town },
		{ "Maître charpentier", Color3.fromRGB(125, 90, 55), Config.Carpenter + Vector3.new(0, 3.8, 0), Config.Town },
	}) do
		local at = CFrame.lookAt(npc[3], Vector3.new(npc[4].X, npc[3].Y, npc[4].Z))
		local ok, model, hum, root = pcall(buildHuman, npc[1], npc[2], Color3.fromRGB(50, 42, 40), 100, 0, at)
		if ok and hum and root then
			root.Anchored = true
			model.Parent = arena
			town.skin({ model = model }, { Job = npc[1], Seed = 41 }, "Poing")
			local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator")
			animator.Parent = hum
			local anim = Instance.new("Animation")
			anim.AnimationId = ANIM.Idle
			pcall(function()
				local track = animator:LoadAnimation(anim)
				track.Looped = true
				track:Play()
			end)
		else
			warn("[Murim] PNJ absent :", model)
		end
	end
end)
-- Avancée des chantiers
task.spawn(function()
	while true do
		task.wait(2)
		site.tick()
	end
end)

------------------------------------------------------------------
-- Bandits
------------------------------------------------------------------
local BANDIT = { Tier = 1, Qi = "ForetVerte", Weapon = "Epee", Light = 6, Heavy = 11, Health = 70, Speed = 14, Gold = 8, Respawn = 25 }
local CHIEF = {
	Tier = 3, Qi = "ForetVerte", Name = "Croc du Loup Noir", Weapon = "Lance", Light = 9, Heavy = 16, Tech = 24, TechDelay = 8, Color = Color3.fromRGB(190, 60, 255), Seed = 777, Shape = 6,
	Health = 260, Speed = 13, Gold = 45, Iron = 4, Respawn = 75, Boss = true,
}
local SIGHT, LEASH = 30, 65

local function nearestPlayer(from, center, reach, side)
	local best, dist = nil, math.huge
	for _, b in pairs(ents) do
		if b.player and alive(b) and flat(b.root.Position, center) <= LEASH and not fiefs.friend(b.player, side) then
			local d = (b.root.Position - from).Magnitude
			if d < dist and d <= reach then best, dist = b, d end
		end
	end
	return best, dist
end
local function anyoneNear(center)
	for _, b in pairs(ents) do
		if b.player and flat(b.root.Position, center) < 220 then return true end
	end
	return false
end
-- Deux bandits au plus frappent le même joueur en même temps
local function mayAttack(e, target)
	target.pressed = target.pressed or {}
	local n = 0
	for foe, untilTime in pairs(target.pressed) do
		if untilTime < now() or not alive(foe) then target.pressed[foe] = nil elseif foe ~= e then n += 1 end
	end
	if n >= 2 then return false end
	target.pressed[e] = now() + 2
	return true
end

local CULTIST = { Tier = 1, Qi = "Culte", Title = "Fidèle du culte", Mission = "Culte", Look = "Culte", Weapon = "Epee", Light = 8, Heavy = 14, Health = 95, Speed = 15, Gold = 14, Respawn = 30 }
local PRIEST = {
	Tier = 3, Qi = "Culte", Title = "Prêtre de sang", Mission = "Culte", Look = "Culte", Name = "Main écarlate", Weapon = "Poing", Light = 11, Heavy = 19, Tech = 28, TechDelay = 7, Color = Color3.fromRGB(230, 40, 50), Seed = 666, Shape = 4,
	Health = 340, Speed = 15, Gold = 70, Iron = 5, Respawn = 90, Boss = true,
}
local function runBandit(spec, camp, index)
	local rng = Random.new()
	local floor = camp.Y or 0
	local center = Vector3.new(camp.X, floor, camp.Z)
	local angle = index * 1.7
	local home = CFrame.new(camp.X + math.cos(angle) * 11, floor + 4, camp.Z + math.sin(angle) * 11) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
	while true do
		while not anyoneNear(center) do task.wait(2) end
		local ok, model, hum, root = pcall(buildHuman, spec.Title or spec.Boss and "Chef des bandits" or "Bandit",
			spec.Boss and Color3.fromRGB(80, 25, 30) or Color3.fromRGB(95, 80, 55), Color3.fromRGB(45, 38, 35), spec.Health, spec.Speed, home)
		if not ok or not hum or not root then
			warn("[Murim] Un bandit n'a pas pu apparaître :", model)
			task.wait(15)
			continue
		end
		model.Parent = fighters
		pcall(function() root:SetNetworkOwner(nil) end)
		local e = newEnt(model, hum, root, nil)
		e.boss = spec.Boss
		local job = spec.Look and (spec.Boss and "Ancien " or "Disciple ") .. spec.Look or spec.Boss and "Chef des bandits" or "Bandit"
		town.skin(e, { Job = job, Seed = math.floor(camp.X) % 997 + index * 13 + 1 }, spec.Weapon, spec.Look or "ForetVerte")
		e.side = spec.Look or "ForetVerte" -- les siens ne l'attaquent pas
		e.hitBy = {}
		e.nextTech = now() + 4
		giveWeapon(e, spec.Weapon)
		play(e, "Idle")
		local angry
		while alive(e) do
			task.wait(0.12)
			if root.Position.Y < floor - 20 then model:PivotTo(home) end
			local target, dist = nearestPlayer(root.Position, center, angry and LEASH * 2 or SIGHT, e.side)
			angry = target ~= nil
			local moving = false
			if now() < e.stun then
				hum:MoveTo(root.Position)
			elseif not target then
				if flat(root.Position, home.Position) > 5 then
					hum:MoveTo(home.Position)
					moving = true
				end
				hum.Health = math.min(hum.MaxHealth, hum.Health + spec.Health * 0.01)
				if not anyoneNear(center) then task.wait(1) end
			elseif brain.far(e, target, spec, rng, dist) then
				moving = false
			elseif dist > 6.5 then
				-- Garde un peu d'écart si deux autres sont déjà au contact
				if dist > 13 or mayAttack(e, target) then
					hum:MoveTo(target.root.Position)
					moving = true
				else
					hum:MoveTo(root.Position)
					face(e, target)
				end
			elseif mayAttack(e, target) then
				foeFight(e, target, spec, rng)
				task.wait(spec.Boss and 0.1 or rng:NextNumber(0.2, 0.6))
			end
			walkAnim(e, moving)
		end
		ents[model] = nil
		if hum.Health <= 0 then
			for player in pairs(e.hitBy) do
				if profiles[player] then
					site.mission(player, spec.Mission or spec.Boss and "Chef" or "Bandit")
					if spec.Look and Config.Arts[spec.Look] then law.offend(player, profiles[player], spec.Look, spec.Boss and Config.Grudge.Ko or Config.Grudge.Coup) end
					if profiles[player].faction then fiefs.merit(player, profiles[player], spec.Boss and 10 or 2) end
					addRes(player, "Or", spec.Gold)
					if spec.Iron then addRes(player, "Fer", spec.Iron) end
					fxEvent:FireClient(player, "pop", { Pos = root.Position + Vector3.new(0, 4, 0), Text = "+" .. spec.Gold .. " or" .. (spec.Iron and ", +" .. spec.Iron .. " fer" or ""), Style = "gain" })
				end
			end
		end
		task.wait(3)
		model:Destroy()
		task.wait(spec.Respawn)
	end
end
for _, camp in ipairs(Config.Camps) do
	local cult = camp.Kind == "Culte"
	for i = 1, camp.Count do task.spawn(runBandit, cult and CULTIST or BANDIT, camp, i) end
	if camp.Boss then task.spawn(runBandit, cult and PRIEST or CHIEF, camp, 0) end
end

@@SECTS@@
@@LAW@@
-- Cultivation et factions, dans leurs propres modules (rangés sous ce script : les joueurs ne peuvent pas les lire)
do
	local ctx = {
		Config = Config, Cultivation = Cultivation, Folk = Folk, Build = Build, law = law, arena = arena, fighters = fighters, ents = ents, profiles = profiles, actions = site.actions, admin = admin, fxEvent = fxEvent,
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
			town.glow(e, p)
			if e.meditating then birth.step(e.player, "Mediter", dt) end
			if e.meditating then e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + 4 * (e.veil or 1) * dt) end
			local mend = Config.BodyFx(p, "HpRegen", 0)
			if mend > 0 and now() > (e.fought or -math.huge) + 5 then e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + mend * (e.veil or 1) * dt) end
		end
	end
end
