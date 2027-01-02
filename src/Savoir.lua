--!nocheck
-- Serveur : ce que l'on apprend dans les livres et chez sa maison. Techniques rangées dans l'Atelier, méthodes que l'on fait circuler en méditant.
-- p.lore : Techs et Methods apprises pour toujours (on peut oublier une technique et la reprendre), Studied : méthodes dont on a déjà vu le circuit
-- Kept : la maîtrise des techniques sorties de l'Atelier, rendue si on les reprend ; Told : arts de sa maison déjà annoncés
-- Ce qu'une maison enseigne (Config.Repertoire) n'est jamais écrit dans Techs : le droit se relit au rang, et part avec lui
return function(ctx)
	local lore = {}
	local Config, C, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.Cultivation, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive

	local F = ctx.factions

	-- Sa place dans sa maison : maison, rang, titre. Un espion n'y apprend rien.
	local function place(p)
		local f = p.faction
		if not f or p.spy and p.spy.Mole then return nil end
		return f.Id, f.Rank, F.Standing(f, p.line)
	end
	local function taught(p, house, tier)
		local id, rank, standing = place(p)
		return id == house and Config.TierOpen(house, tier, rank, standing)
	end
	function lore.knows(p, id) -- une technique
		local spec = Config.BookTechs[id]
		return spec ~= nil and (p.lore.Techs[id] == true or spec.House ~= nil and taught(p, spec.House, spec.Tier))
	end
	function lore.method(p, id) -- une méthode de cultivation
		local m = Config.BookMethods[id]
		return p.lore.Methods[id] == true or m ~= nil and m.From ~= nil and taught(p, m.From, m.Tier)
	end
	-- Les styles d'effets débloqués : sa maison, celles dont on a battu le maître, celles dont on a lu un livre ou appris une technique
	function lore.styles(p)
		local out = {}
		local function add(id) if id and Config.QiAttr[id] then out[id] = true end end
		add(Config.QiOf(p))
		add(p.faction and p.faction.Id)
		add(Config.BirthHouse(p.birth))
		for id in pairs(p.arts) do add(id) end
		for id in pairs(p.lore.Techs) do add(Config.BookTechs[id].House) end
		for id in pairs(p.lore.Methods) do add(Config.BookMethods[id] and Config.BookMethods[id].From or id) end
		for id, books in pairs(Config.Grimoires) do for i in ipairs(books) do if p.read[id .. i] then add(id) end end end
		return out
	end
	-- Le style que montre une technique. Rien que l'image : le pouvoir du Qi reste celui de sa maison.
	function lore.vfx(p, tech)
		local own = Config.QiOf(p)
		if tech.Vfx and tech.Vfx ~= own and lore.styles(p)[tech.Vfx] then return tech.Vfx end
		return own
	end
	-- Sa technique de base, si on l'a oubliée : la maison dont elle vient
	local function lost(p)
		local id = place(p) or Config.BirthHouse(p.birth)
		if not id or not Config.HouseTechs[id] then return nil end
		for _, t in pairs(p.techs) do if t.Base == id then return nil end end
		return id
	end
	-- Ce que l'écran a le droit de montrer
	function lore.view(p)
		local out = { Techs = {}, Methods = {}, Vfx = lore.styles(p), Lost = lost(p), House = place(p) or Config.BirthHouse(p.birth) }
		for id in pairs(Config.BookTechs) do if lore.knows(p, id) then out.Techs[id] = true end end
		for id in pairs(Config.BookMethods) do if lore.method(p, id) then out.Methods[id] = true end end
		return out
	end

	local function absorb(p, book)
		if book.Tech and Config.BookTechs[book.Tech] then p.lore.Techs[book.Tech] = true end
		if book.Method and C.Neigong[book.Method] then p.lore.Methods[book.Method] = true end
	end
	function lore.unpack(p, data)
		local raw = type(data.Savoir) == "table" and data.Savoir or {}
		local function keep(list, known)
			local out = {}
			for id in pairs(known) do if type(list) == "table" and list[id] == true then out[id] = true end end
			return out
		end
		if type(raw.Techs) == "table" then for old, id in pairs(Config.OldTechs) do if raw.Techs[old] == true then raw.Techs[id] = true end end end
		p.lore = { Techs = keep(raw.Techs, Config.BookTechs), Methods = keep(raw.Methods, C.Neigong), Studied = keep(raw.Studied, C.Neigong), Told = keep(raw.Told, Config.RareManuals), Kept = {} }
		for id, m in pairs(type(raw.Kept) == "table" and raw.Kept or {}) do
			if (Config.BookTechs[id] or Config.HouseTechs[string.match(tostring(id), "^(%a+)Base$") or ""]) and type(m) == "table" then p.lore.Kept[id] = lore.mastery(m) end
		end
		p.loreSig = nil
		-- Les livres lus avant que les livres n'enseignent vraiment : rien n'est perdu
		for _, m in ipairs(Config.Manuals) do if p.town.Manuals[m.Id] then absorb(p, m) end end
		for id, books in pairs(Config.Grimoires) do for i, book in ipairs(books) do if p.read[id .. i] then absorb(p, book) end end end
		for id, book in pairs(Config.RareManuals) do if p.read["Rare" .. id] then absorb(p, book) end end
	end
	function lore.pack(p, out) out.Savoir = p.lore end

	function lore.mastery(raw)
		local out = {}
		for id in pairs(Config.Weapons) do
			local m = type(raw[id]) == "table" and raw[id] or {}
			out[id] = { Stars = type(m.Stars) == "number" and math.clamp(m.Stars, 0, Config.MaxStars) or 0, Xp = type(m.Xp) == "number" and m.Xp or 0 }
		end
		return out
	end
	local function mastery(weapon)
		local out = {}
		for id in pairs(Config.Weapons) do out[id] = { Stars = id == weapon and 1 or 0, Xp = 0 } end
		return out
	end
	local function fresh(spec)
		local t = table.clone(spec)
		t.Stats, t.Mastery, t.Ready, t.CooldownTime = table.clone(spec.Stats), mastery(spec.Weapon), 0, 1
		return t
	end
	function lore.carry(list, weapon)
		local best = 0
		for _, m in pairs(list) do if type(m) == "table" and type(m.Stars) == "number" then best = math.max(best, m.Stars) end end
		local m = list[weapon]
		if type(m) ~= "table" or (m.Stars or 0) < best then list[weapon] = { Stars = best, Xp = 0 } end
	end
	-- Relit une technique de livre ou de maison : ses chiffres viennent toujours de la table, seuls la suite et le départ sont à lui
	function lore.reread(p, raw)
		local id = type(raw) == "table" and (raw.Book or raw.Base)
		if raw and raw.Book then id = Config.OldTechs[id] or id end
		local spec = type(id) == "string" and (raw.Book and Config.BookTechs[id] or not raw.Book and Config.HouseTechs[id])
		if not spec then return nil end
		local t = table.clone(spec)
		t.Seq, t.Start, t.Vfx = raw.Seq, raw.Start, raw.Vfx
		local clean = Config.Validate(t, p.techs, Config.TierMargin)
		if not clean then return nil end
		clean.Book, clean.Base = raw.Book and id or nil, not raw.Book and id or nil
		-- La technique a changé d'arme depuis : ce que l'on savait passe à la nouvelle
		if raw.Weapon ~= clean.Weapon and type(raw.Mastery) == "table" then lore.carry(raw.Mastery, clean.Weapon) end
		return clean
	end

	--------------------------------------------------------------
	-- La technique de base de la maison, à la place de Premier Souffle
	--------------------------------------------------------------
	local function plain(t)
		local f = Config.FirstTech
		if not t or t.Book then return false end
		if t.Base then return true end
		if t.Name ~= f.Name or t.Weapon ~= f.Weapon or t.Style ~= f.Style then return false end
		for k, v in pairs(f.Stats) do if t.Stats[k] ~= v then return false end end
		return true
	end
	-- id : la maison, ou rien pour repartir de Premier Souffle. Les étoiles gagnées restent.
	function lore.base(p, id)
		local spec = id and Config.HouseTechs[id] or Config.FirstTech
		for i = 1, Config.Slots do
			local old = p.techs[i]
			if plain(old) then
				if old.Base == id and (id or old.Name == spec.Name) then return end
				local t = fresh(spec)
				t.Vfx = old.Vfx
				t.Seq, t.Start, t.Base = old.Seq, old.Start, Config.HouseTechs[id or ""] and id or nil
				-- Ce qui était su avec l'ancienne arme passe à celle de la maison
				local best = 1
				for w, m in pairs(old.Mastery) do
					t.Mastery[w] = { Stars = m.Stars, Xp = m.Xp }
					best = math.max(best, m.Stars)
				end
				t.Mastery[t.Weapon].Stars = math.max(t.Mastery[t.Weapon].Stars, best)
				t.Ready = old.Ready or 0
				p.techs[i] = t
				p.dirty = true
				return t
			end
		end
	end

	--------------------------------------------------------------
	-- Ranger une technique de livre dans l'Atelier
	--------------------------------------------------------------
	local function taken(p, seq, start)
		for _, t in pairs(p.techs) do if t.Seq == seq and (t.Start or "Neutre") == start then return true end end
		return false
	end
	local OTHERS = { "HLLH", "LHHL", "HHLH", "LLHH", "HLHL", "LPHH", "HPLH", "LLLHH", "HLLLH", "LHLLH" }
	local function combo(p, spec) -- sa suite, sinon une autre, libre
		if not taken(p, spec.Seq, "Neutre") then return spec.Seq end
		for _, seq in ipairs(OTHERS) do if not taken(p, seq, "Neutre") then return seq end end
		return nil
	end
	function lore.place(p, id)
		local home = id == "Base" and lost(p) or nil
		local spec = home and Config.HouseTechs[home] or Config.BookTechs[id]
		if not spec or not home and not lore.knows(p, id) then return nil, "Tu n'as pas appris cette technique." end
		for i, t in pairs(p.techs) do if t.Book == id then return nil, "« " .. spec.Name .. " » est déjà dans ton Atelier, place " .. i .. "." end end
		local free
		for i = 1, math.min(p.slots or 3, Config.Slots) do if not p.techs[i] then free = i break end end
		if not free then return nil, "Plus de place : oublie une technique dans l'Atelier, puis reprends « " .. spec.Name .. " »." end
		local seq = combo(p, spec)
		if not seq then return nil, "Toutes les suites sont prises : change celle d'une autre technique." end
		local t = fresh(spec)
		t.Book, t.Base, t.Seq, t.Ready = not home and id or nil, home, seq, now() + 2
		if home then id = home .. "Base" end
		t.Ready = math.max(t.Ready, (p.restAt or {})[id] or 0) -- la sortir puis la reposer ne remet pas le délai à zéro
		if p.lore.Kept[id] then t.Mastery, p.lore.Kept[id] = p.lore.Kept[id], nil end -- déjà sue : les étoiles reviennent
		p.techs[free] = t
		p.dirty = true
		return free
	end
	-- Une technique quitte l'Atelier : sa maîtrise attend qu'on la reprenne
	function lore.drop(p, slot)
		local t = p.techs[slot]
		if t and (t.Book or t.Base) then
			p.lore.Kept[t.Book or t.Base .. "Base"] = t.Mastery
			p.restAt = p.restAt or {}
			p.restAt[t.Book or t.Base .. "Base"] = t.Ready
		end
		p.techs[slot] = nil
		p.dirty = true
	end
	-- Une technique de maison ou de livre garde son nom et ses chiffres ; seules sa suite de touches et son départ se changent
	function ctx.actions.suite(player, p, v)
		local slot = type(v) == "table" and v.Slot
		local t = type(slot) == "number" and p.techs[slot]
		if not t or not (t.Book or t.Base) then return false, "Cette place n'a pas de technique de maison." end
		if ctx.fighting(p) then return false, "Pas en plein combat." end
		local spec, others = table.clone(Config.TechSpec(t)), {}
		spec.Seq, spec.Start = v.Seq, v.Start
		for i, other in pairs(p.techs) do if i ~= slot then others[i] = other end end
		local clean, why = Config.Validate(spec, others, Config.TierMargin)
		if not clean then return false, why end
		t.Seq, t.Start = clean.Seq, clean.Start
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, "« " .. t.Name .. " » : nouvelle suite enregistrée."
	end
	-- Le style d'effets d'une technique : n'y touche à rien d'autre
	function ctx.actions.vfx(player, p, v)
		local slot, id = type(v) == "table" and v.Slot, type(v) == "table" and v.Id
		local t = type(slot) == "number" and p.techs[slot]
		if not t then return false, "Cette place est vide." end
		if id ~= nil and (type(id) ~= "string" or not lore.styles(p)[id]) then return false, "Tu ne connais pas encore ce style." end
		if id == Config.QiOf(p) then id = nil end
		t.Vfx = id
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, "« " .. t.Name .. " » : effets " .. (id and F.ById[id].Name or "de ta maison") .. "."
	end
	function ctx.actions.savoir(player, p, id)
		if type(id) ~= "string" or not p.ent or not alive(p.ent) or p.dream then return false, "Pas maintenant." end
		if ctx.fighting(p) then return false, "Pas en plein combat." end
		local slot, why = lore.place(p, id)
		if not slot then return false, why end
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, "« " .. p.techs[slot].Name .. " » : place " .. slot .. " de ton Atelier."
	end

	--------------------------------------------------------------
	-- Apprendre un livre : technique et méthode, en plus de son bonus. Rend la phrase à ajouter.
	--------------------------------------------------------------
	function lore.learn(p, book)
		absorb(p, book)
		local out = {}
		if book.Tech then
			local slot, why = lore.place(p, book.Tech)
			table.insert(out, slot and "Technique « " .. Config.BookTechs[book.Tech].Name .. " » : place " .. slot .. " de ton Atelier." or why)
		end
		if book.Method then
			local c, m = p.cultivation, C.Neigong[book.Method]
			if not c.Neigong or c.Neigong == "Commun" then
				c.Neigong = book.Method
				table.insert(out, m.Name .. " circule en toi.")
			else
				table.insert(out, m.Name .. " : à faire circuler dans Mon personnage, Cultivation.")
			end
			if p.ent and alive(p.ent) then ctx.applyBody(p.ent, false) end
		end
		p.dirty = true
		return #out > 0 and " " .. table.concat(out, " ") or ""
	end
	-- Offrir un manuel rare : à appeler depuis n'importe quel événement du serveur
	function lore.give(player, id)
		local p, book = profiles[player], Config.RareManuals[id]
		if not p or not p.loaded or not book then return false, "Manuel inconnu." end
		if p.read["Rare" .. id] then return false, "Tu connais déjà « " .. book.Name .. " »." end
		p.read["Rare" .. id] = true
		local text = lore.learn(p, book)
		fxEvent:FireClient(player, "announce", book.Name, Config.BookText(book))
		if p.ent then fxEvent:FireAllClients("ring", p.ent.root.Position, Color3.fromRGB(255, 205, 90), 1, 18, 1.1) end
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, "« " .. book.Name .. " » est à toi." .. text
	end

	--------------------------------------------------------------
	-- La première fois qu'une méthode circule : son chemin dans le corps, sur l'écran du joueur
	--------------------------------------------------------------
	function lore.soon(p) p.circuitAt = now() end
	-- Rang, titre ou maison ont changé : les arts ouverts s'annoncent, ceux que l'on n'a plus le droit de pratiquer repartent
	local function settle(player, p, e)
		local id, rank, standing = place(p)
		local sig = tostring(id) .. tostring(rank) .. tostring(standing)
		if sig == p.loreSig or p.dream or ctx.fighting(p) then return end
		p.loreSig = sig
		local changed, news, gone = false, {}, {}
		for i, t in pairs(table.clone(p.techs)) do
			if t.Book and not lore.knows(p, t.Book) then
				table.insert(gone, "« " .. t.Name .. " »")
				lore.drop(p, i)
				changed = true
			end
		end
		local m = Config.BookMethods[p.cultivation.Neigong or ""]
		if m and not lore.method(p, p.cultivation.Neigong) then
			table.insert(gone, "« " .. m.Name .. " »")
			p.cultivation.Neigong = id and C.Neigong[id] and id or "Commun"
			ctx.applyBody(e, false)
			changed = true
		end
		for _, line in ipairs(id and Config.Repertoire[id] or {}) do
			if line.Tier ~= "Base" and not p.lore.Told[line.Id] and taught(p, id, line.Tier) then
				p.lore.Told[line.Id] = true
				table.insert(news, "« " .. line.Name .. " »")
				changed = true
			end
		end
		if #gone > 0 then tell(player, "Cet art n'est plus à toi : " .. table.concat(gone, ", ")) end
		if #news > 0 then fxEvent:FireClient(player, "announce", F.ById[id].Name .. " t'ouvre " .. (#news > 1 and "ses arts" or "un art"), table.concat(news, ", ") .. " ([Atelier])") end
		if changed then ctx.saveSoon(p) end
		ctx.sendState(player)
	end
	function lore.step(player, p, e)
		settle(player, p, e)
		local id = p.cultivation.Neigong
		if not id or p.lore.Studied[id] then
			p.circuitAt = nil
			return
		end
		if not p.birth or p.dream or p.trial or p.brew or p.lesson or p.jail or now() < (e.fought or -math.huge) + 6 then return end
		p.circuitAt = p.circuitAt or now() + 4 -- l'annonce de la maison ou de la percée passe d'abord
		if now() < p.circuitAt then return end
		p.circuitAt = nil
		p.lore.Studied[id] = true
		p.dirty = true
		fxEvent:FireClient(player, "circuit", { Id = id })
	end
	return lore
end
