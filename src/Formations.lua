--!nocheck
-- Serveur : les formations. Le lac des Zhuge perd qui quitte le pont ; une escouade peut former le cercle et mieux encaisser.
return function(ctx)
	local form = {}
	local Config, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive
	local R = Config.Circle
	local mazes = {}
	for _, d in ipairs(Config.Domains) do
		local m = Config.Mazes[d.Id]
		if m then table.insert(mazes, { Id = d.Id, M = m, CF = Config.DomainFrame(d) }) end
	end

	function form.unpack(p, data)
		p.mazes = {}
		local saved = type(data.Portes) == "table" and data.Portes or {}
		for id in pairs(Config.Mazes) do if saved[id] == true then p.mazes[id] = true end end
	end
	function form.pack(p, out) out.Portes = p.mazes end
	-- Celui qui sait lire une formation ne la voit plus
	function form.learn(player, p, id)
		if p.mazes[id] then return end
		p.mazes[id] = true
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	function form.safe(player, p, id)
		if p.mazes[id] or ctx.portes.right(p, id) then return true end
		for _, q in ipairs(p.band and p.band.List or {}) do -- un allié qui connaît le chemin guide les autres
			local other = profiles[q]
			if q ~= player and other and (other.mazes and other.mazes[id] or ctx.portes.right(other, id)) then return true end
		end
		return false
	end

	local function maze(player, p, e)
		for _, z in ipairs(mazes) do
			local at = z.CF:PointToObjectSpace(e.root.Position)
			local m = z.M
			local dx, dz = at.X - m.X, at.Z - m.Z
			if dx * dx + dz * dz < m.R * m.R and math.abs(at.Y) < 60 and not form.safe(player, p, z.Id) then
				local read = m.Read
				if (at.X - read[1]) ^ 2 + (at.Z - read[2]) ^ 2 < read[3] ^ 2 and at.Y > m.Low - 1 then
					form.learn(player, p, z.Id)
					return tell(player, "Tu as franchi la " .. m.Name .. " : la brume ne te cachera plus rien")
				end
				if at.Y < m.Low and not e.air and not e.climbing then
					e.lost = (e.lost or 0) + 1
					if e.lost == 1 then tell(player, "La brume se referme. Seul le pont est vrai") end
					ctx.setQi(e, e.qi - m.Qi)
					ctx.slow(e, m.Slow)
					if e.lost >= m.Lost then
						e.lost = 0
						local out = (z.CF * CFrame.new(m.Out[1], m.Out[2], m.Out[3])).Position
						ctx.stopMeditating(e)
						e.root.AssemblyLinearVelocity = Vector3.zero
						e.model:PivotTo(CFrame.lookAt(out, Vector3.new(z.CF.Position.X, out.Y, z.CF.Position.Z)))
						tell(player, "Tu marchais tout droit. Te voilà revenu à l'entrée")
					end
				else
					e.lost = math.max(0, (e.lost or 0) - 1)
				end
				return
			end
		end
		e.lost = nil
	end

	--------------------------------------------------------------
	-- Le cercle de l'escouade
	--------------------------------------------------------------
	local function near(b, center)
		local list = {}
		for _, q in ipairs(b.List) do
			local e = profiles[q] and profiles[q].ent
			if e and alive(e) and (e.root.Position - center.root.Position).Magnitude <= R.Reach then table.insert(list, e) end
		end
		return list
	end
	function form.close(b, why)
		if not b or not b.circle then return end
		b.circle, b.circleAt = nil, now() + R.Rest
		for _, q in ipairs(b.List) do
			fxEvent:FireClient(q, "cercle", nil)
			if why then tell(q, why) end
		end
	end
	function form.toggle(player, p, e)
		local b = p.band
		if not b then return tell(player, "Il faut une escouade pour former le cercle : [Escouade]") end
		if b.List[1] ~= player then return tell(player, "Seul le meneur forme le cercle") end
		if b.circle then return form.close(b, "Le cercle se rompt") end
		if now() < (b.circleAt or 0) then return tell(player, "Le cercle se reforme dans " .. math.ceil(b.circleAt - now()) .. " s") end
		if #near(b, e) < 2 then return tell(player, "Tes alliés sont trop loin") end
		if e.qi < R.Cost * 3 then return tell(player, "Pas assez de Qi pour nourrir le cercle") end
		b.circle = {}
		form.turn(b, p, e)
	end
	-- Chaque seconde : qui est dans le cercle, et son prix
	function form.turn(b, p, e)
		local list = near(b, e)
		if #list < 2 then return form.close(b, "Le cercle se rompt : trop loin les uns des autres") end
		if e.qi < R.Cost then return form.close(b, "Plus de Qi : le cercle se rompt") end
		ctx.setQi(e, e.qi - R.Cost)
		local shape = Config.CircleForm(#list)
		local inside = {}
		for _, m in ipairs(list) do inside[m] = shape[2] end
		local fresh = b.circle.N ~= #list
		b.circle = { N = #list, In = inside }
		if fresh then for _, q in ipairs(b.List) do tell(q, "Cercle des " .. shape[1] .. " : " .. math.floor((1 - shape[2]) * 100 + 0.5) .. " % de dégâts en moins") end end
		fxEvent:FireAllClients("cercle", { Model = e.model, N = #list, Time = 1.6 })
	end
	-- Part des dégâts qui passe
	function form.guard(e)
		local p = e.player and profiles[e.player]
		local c = p and p.band and p.band.circle
		return c and c.In and c.In[e] or 1
	end

	function form.step(player, p, e, dt)
		e.formAt = (e.formAt or 0) + dt
		if e.formAt < 1 then return end
		e.formAt -= 1
		if not p.jail and not p.dream then maze(player, p, e) end
		local b = p.band
		if b and b.circle and b.List[1] == player then form.turn(b, p, e) end
	end
	return form
end
