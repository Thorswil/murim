--!nocheck
-- Serveur : ce que l'on apprend dans les livres et chez sa maison. Techniques rangées dans l'Atelier, méthodes que l'on fait circuler en méditant.
-- p.lore : Techs et Methods apprises pour toujours (on peut oublier une technique et la reprendre), Studied : méthodes dont on a déjà vu le circuit
return function(ctx)
	local lore = {}
	local Config, C, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.Cultivation, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive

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
		p.lore = { Techs = keep(raw.Techs, Config.BookTechs), Methods = keep(raw.Methods, C.Neigong), Studied = keep(raw.Studied, C.Neigong) }
		-- Les livres lus avant que les livres n'enseignent vraiment : rien n'est perdu
		for _, m in ipairs(Config.Manuals) do if p.town.Manuals[m.Id] then absorb(p, m) end end
		for id, books in pairs(Config.Grimoires) do for i, book in ipairs(books) do if p.read[id .. i] then absorb(p, book) end end end
		for id, book in pairs(Config.RareManuals) do if p.read["Rare" .. id] then absorb(p, book) end end
	end
	function lore.pack(p, out) out.Savoir = p.lore end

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
	-- Relit une technique de livre ou de maison : ses chiffres viennent toujours de la table, seuls la suite et le départ sont à lui
	function lore.reread(p, raw)
		local id = type(raw) == "table" and (raw.Book or raw.Base)
		local spec = type(id) == "string" and (raw.Book and p.lore.Techs[id] and Config.BookTechs[id] or not raw.Book and Config.HouseTechs[id])
		if not spec then return nil end
		local t = table.clone(spec)
		t.Seq, t.Start = raw.Seq, raw.Start
		local clean = Config.Validate(t, p.techs, 2)
		if clean then clean.Book, clean.Base = raw.Book and id or nil, not raw.Book and id or nil end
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
		local spec = Config.BookTechs[id]
		if not spec or not p.lore.Techs[id] then return nil, "Tu n'as pas appris cette technique." end
		for i, t in pairs(p.techs) do if t.Book == id then return nil, "« " .. spec.Name .. " » est déjà dans ton Atelier, place " .. i .. "." end end
		local free
		for i = 1, math.min(p.slots or 3, Config.Slots) do if not p.techs[i] then free = i break end end
		if not free then return nil, "Plus de place : oublie une technique dans l'Atelier, puis reprends « " .. spec.Name .. " »." end
		local seq = combo(p, spec)
		if not seq then return nil, "Toutes les suites sont prises : change celle d'une autre technique." end
		local t = fresh(spec)
		t.Book, t.Seq, t.Ready = id, seq, now() + 2
		p.techs[free] = t
		p.dirty = true
		return free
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
	function lore.step(player, p, e)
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
