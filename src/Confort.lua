--!nocheck
-- Serveur : la carte parcourue, les maux que l'on subit, et la discrétion (cacher son uniforme, son emblème).
return function(ctx)
	local confort = {}
	local Config, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive
	local F = Config.Fog

	--------------------------------------------------------------
	-- La carte : le serveur note où l'on est vraiment allé, l'écran ne fait que montrer
	--------------------------------------------------------------
	local function reveal(p, x, z, reach, new)
		for _, cell in ipairs(F.Around(x, z, reach)) do
			if not p.fog[cell] then
				p.fog[cell] = true
				p.fogText = nil
				if new then table.insert(new, cell) end
			end
		end
	end
	function confort.unpack(p, data)
		p.fog, p.fogText = F.Unpack(data.Fog), nil
		local d = type(data.Discret) == "table" and data.Discret or {}
		p.discret = { Tenue = d.Tenue == true or nil, Embleme = d.Embleme == true or nil, Qualite = (d.Qualite == "Legere" or d.Qualite == "Complete") and d.Qualite or nil }
		-- Une partie d'avant la mini-carte : autour des relais déjà trouvés, on connaît
		if type(data.Fog) ~= "string" then
			for i, relay in ipairs(Config.Relays) do if p.seen[i] then reveal(p, relay.X, relay.Z, 320) end end
		end
	end
	function confort.pack(p)
		if not p.fog then return nil end
		p.fogText = p.fogText or F.Pack(p.fog)
		return p.fogText
	end
	function confort.show(player, p) fxEvent:FireClient(player, "brume", { All = confort.pack(p) }) end
	function confort.step(player, p, e, dt)
		if not p.loaded or p.dream or p.jail then return end
		p.fogAt = (p.fogAt or 0) + dt
		if p.fogAt < 1 then return end
		p.fogAt = 0
		local pos, new = e.root.Position, {}
		if pos.X < 1012 then return end
		-- D'en haut, on voit plus loin
		local up = math.clamp(pos.Y - math.max(0, Config.Ground(pos.X, pos.Z)) - 10, 0, F.High)
		reveal(p, pos.X, pos.Z, F.Sight + up, new)
		if #new > 0 then
			p.dirty = true
			fxEvent:FireClient(player, "brume", { Add = new })
		end
	end

	--------------------------------------------------------------
	-- Poison, brûlure, gel, ralenti : dits à celui qui les subit, à personne d'autre
	--------------------------------------------------------------
	function confort.ail(b, kind, seconds)
		if b.player and Config.Ailments[kind] then fxEvent:FireClient(b.player, "statut", { Kind = kind, Until = now() + seconds, Time = seconds }) end
	end

	--------------------------------------------------------------
	-- Discrétion. Le déguisement d'un espion reste un déguisement ; les gardes connaissent les papiers, pas l'habit.
	--------------------------------------------------------------
	local WORDS = { Tenue = { "Uniforme caché : tu portes une tenue de voyage", "Tu montres ton uniforme" }, Embleme = { "Emblème et nom de secte cachés", "Tu montres ton emblème" } }
	-- Qualité des effets : un réglage d'écran, gardé avec le reste
	function confort.quality(player, p, what)
		if not p.loaded or what ~= "Auto" and what ~= "Legere" and what ~= "Complete" then return end
		p.discret.Qualite = what ~= "Auto" and what or nil
		p.dirty = true
		ctx.sendState(player)
	end
	function confort.discret(player, p, what)
		if not p.loaded then return end
		local d = p.discret
		if what == "Tout" then
			local on = not (d.Tenue and d.Embleme) or nil
			d.Tenue, d.Embleme = on, on
			tell(player, on and "Discret : ni uniforme, ni emblème" or "Tu montres tes couleurs")
		elseif WORDS[what] then
			d[what] = not d[what] or nil
			tell(player, WORDS[what][d[what] and 1 or 2])
		else
			return
		end
		p.dirty = true
		if p.ent and alive(p.ent) then ctx.clothe(p.ent) end
		ctx.sendState(player)
	end
	return confort
end
