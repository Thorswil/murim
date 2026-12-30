--!nocheck
-- Écran du joueur : soupçon, souffle caché, cible d'une mission d'espion, réseaux. Il montre et demande ; le serveur décide.
local TweenService, RunService, Workspace, Lighting = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("Workspace"), game:GetService("Lighting")
local Config = require(script.Parent:WaitForChild("Config"))
local F, S = require(script.Parent:WaitForChild("Factions")), require(script.Parent:WaitForChild("Espions"))
return function(ctx)
	local make, label, round, fx, gui, player = ctx.make, ctx.label, ctx.round, ctx.fx, ctx.gui, ctx.player
	local PAPER, RED, OFF, GREEN = ctx.PAPER, ctx.RED, ctx.OFF, ctx.GREEN
	local MID = Enum.TextXAlignment.Center
	local GOLD = Color3.fromRGB(255, 205, 80)
	local function spy() return ctx.state().Spy or {} end

	-- Le soupçon : un œil et un trait, seulement quand on te regarde
	local eye = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 96), Size = UDim2.new(0, 190, 0, 26), BackgroundTransparency = 1, Visible = false }, gui)
	local iris = label({ Size = UDim2.new(1, 0, 0, 18), Text = "目", TextSize = 18, TextXAlignment = MID, TextStrokeTransparency = 0.4 }, eye)
	local back = make("Frame", { Position = UDim2.new(0, 0, 0, 21), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = OFF, BorderSizePixel = 0 }, eye)
	round(back, 2)
	local fill = make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, back)
	round(fill, 2)
	function fx.soupcon(v)
		v = type(v) == "number" and v or 0
		eye.Visible = v >= 4
		local color = v >= S.Doubt and RED or v >= S.Doubt / 2 and GOLD or PAPER
		iris.TextColor3, fill.BackgroundColor3 = color, color
		TweenService:Create(fill, TweenInfo.new(0.8), { Size = UDim2.new(math.clamp(v / S.Caught, 0, 1), 0, 1, 0) }):Play()
	end

	-- Le souffle caché : les couleurs s'éloignent
	function ctx.ACTIONS.Tortue() if ctx.free() then ctx.send("tortue") end end
	-- Masque d'aura : chaque appui montre un royaume plus bas, puis la vraie force revient
	function ctx.ACTIONS.Masque() if ctx.free() then ctx.send("masquer", "suivant") end end
	function ctx.ACTIONS.Intention() if ctx.free() then ctx.send("intention") end end
	local still = make("ColorCorrectionEffect", { Name = "MurimTortue", Saturation = 0, Enabled = false }, Lighting)
	local function breath()
		local on = player.Character ~= nil and player.Character:GetAttribute("Tortue") == true
		if on == still.Enabled then return end
		still.Enabled = on
		still.Saturation, still.Brightness = on and -0.45 or 0, on and -0.03 or 0
	end

	-- La cible : un petit signe au-dessus d'un lieu ou d'une personne
	local mark = make("Part", { Name = "CibleEspion", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1) }, nil)
	local sign = make("BillboardGui", { Size = UDim2.new(0, 190, 0, 40), StudsOffset = Vector3.new(0, 4, 0), AlwaysOnTop = true, LightInfluence = 0 }, mark)
	local words = label({ Size = UDim2.new(1, 0, 1, 0), Text = "", TextSize = 13, TextXAlignment = MID, TextColor3 = GOLD, TextStrokeTransparency = 0.3 }, sign)
	local goal, Folk
	function fx.cible(d)
		goal = type(d) == "table" and d or nil
		mark.Parent = goal and Workspace or nil
	end
	RunService.Heartbeat:Connect(function()
		breath()
		if not goal then return end
		local at = goal.Pos
		if goal.Who then
			Folk = Folk or require(script.Parent:WaitForChild("Habitants"))
			local cf = Folk.Now(goal.Who, Workspace:GetServerTimeNow())
			at = cf and cf.Position or at
		end
		if not at then return end
		mark.CFrame = CFrame.new(at)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		words.Text = "▼\n" .. goal.Text .. (root and "   " .. math.floor((root.Position - at).Magnitude) .. " m" or "")
	end)

	-- Un réseau : ses missions, ses plaques, ses secrets
	local big, ask = ctx.big, ctx.ask
	local net, pick, grade = "Hao", {}, 1
	local ui = ctx.panel("reseau", "Parler bas")
	local function n() return S.Nets[net] end
	local function job() return spy().Job end
	local function able(id) -- une maison dont ce réseau veut savoir quelque chose
		if not F.ById[id] or F.Open[id] then return false end
		for _, kind in ipairs(n().Jobs) do if S.Target(net, kind, id) then return true end end
		return false
	end
	local function target()
		if pick[net] and able(pick[net]) then return pick[net] end
		for _, d in ipairs(Config.Domains) do if able(d.Id) then pick[net] = d.Id return d.Id end end
	end
	local function turn()
		local at = 1
		for i, d in ipairs(Config.Domains) do if d.Id == target() then at = i end end
		for i = 1, #Config.Domains do
			local d = Config.Domains[(at + i - 1) % #Config.Domains + 1]
			if able(d.Id) then pick[net] = d.Id break end
		end
		ui.refresh()
	end
	ui.note(62, function() return n().Name .. "\n" .. n().Say end)
	big(ui, function()
		local j = job()
		return j and j.Net == net and (j.Done and "Faire mon rapport   (+" .. S.Pay(j.Kind, j.Id) .. " or)" or "En cours : " .. S.Jobs[j.Kind].Name .. ", " .. F.ById[j.Id].Name .. "\n" .. S.Jobs[j.Kind].Text) or nil
	end, RED, function() ask(ui, "spyreport", net) end)
	big(ui, function() return job() and "Abandonner ma mission" or nil end, OFF, function() ask(ui, "spyleave") end)
	big(ui, function() return "Maison : " .. F.ById[target()].Name .. "\nCliquer pour changer" end, Color3.fromRGB(62, 54, 48), turn)
	for _, kind in ipairs(S.JobOrder) do
		big(ui, function()
			return not job() and table.find(n().Jobs, kind) and S.Target(net, kind, target()) and S.Jobs[kind].Name .. "   (+" .. S.Pay(kind, target()) .. " or)\n" .. S.Jobs[kind].Text or nil
		end, RED, function() ask(ui, "spyjob", { Net = net, Kind = kind, Id = target() }) end)
	end
	big(ui, function() return n().Rounds and "Acheter leurs rondes   (" .. n().Rounds .. " or)\nVingt minutes pendant lesquelles on te remarque moins" or nil end, OFF, function() ask(ui, "spyrounds", { Net = net, Id = target() }) end)
	for i, g in ipairs(S.Plates) do
		big(ui, function()
			if not n().Plates then return nil end
			local trust = spy().Trust or 0
			return "Costume et plaque " .. g.Name .. "   (" .. g.Or .. " or)\n" .. (trust >= g.Trust and g.Text or "Après " .. g.Trust .. " missions réussies. Tu en as " .. trust .. ".")
		end, OFF, function() ask(ui, "spyplate", { Id = target(), Grade = i }) end)
	end
	local sure = 0
	big(ui, function()
		if not S.MoleIn[net] then return nil end
		local m = spy().Mole
		if m then return m.For == net and "Fin de l'infiltration : redevenir moi-même\n" .. m.N .. " rapports, +" .. math.min(10, m.N) * S.Mole.Prize .. " or" or nil end
		return os.clock() < sure and "Sûr ? S'ils te démasquent, ils te chercheront longtemps." or "Devenir agent double   (" .. (net == "Alliance" and "chez le Culte" or "dans une secte honnête") .. ")\nTes rapports valent moitié plus, et chacun te trahit un peu"
	end, Color3.fromRGB(110, 40, 90), function()
		if spy().Mole or os.clock() < sure then
			sure = 0
			ask(ui, "mole", net)
		else
			sure = os.clock() + 5
			ui.refresh()
		end
	end)
	function ctx.openNet(id)
		if not S.Nets[id] then return end
		net = id
		ctx.setPanel("reseau")
	end
	fx.openNet = ctx.openNet
	function fx.reseau(id) if ctx.free() then ctx.openNet(id) end end
end
