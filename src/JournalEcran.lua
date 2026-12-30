-- Écran du joueur : le journal des quêtes, l'objectif suivi et son repère dans le monde.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local folder = script.Parent
local Config = require(folder:WaitForChild("Config"))
local J = {}
local GOLD = Color3.fromRGB(255, 215, 110)

function J.Panels(ctx)
	local S, fx, make, label = ctx.state, ctx.fx, ctx.make, ctx.label
	local Confort = require(folder:WaitForChild("ConfortEcran"))
	local ui = ctx.panel("quetes", "Journal")
	local function find(kind) for _, q in ipairs(Config.QuestList(S())) do if q.Kind == kind then return q end end end
	local function clock(q) return q.Until and "   ·   " .. math.max(0, math.ceil((q.Until - os.time()) / 60)) .. " min" or "" end
	local EMPTY = { Fil = "Histoire : " .. Config.StoryEnd .. ".", Contrat = "Contrat : aucun. Le pupitre est au siège de l'Alliance, au nord de Luoyang.", Entree = "Épreuve d'entrée : aucune. Chaque secte a son registre, à côté de son relais." }
	for _, kind in ipairs(Config.TrackOrder) do
		local head = ui.title("")
		local text = ui.note(56, function()
			local q = find(kind)
			head.Text = q and q.Title .. "  ·  " .. q.Name or ""
			head.Visible = q ~= nil
			return q and ctx.keyed(q.Text) .. (q.Need > 1 and not q.Done and "   " .. q.N .. " / " .. q.Need or "") .. clock(q) or S().Birth and EMPTY[kind] or kind == "Fil" and "Ton histoire commence de l'autre côté de la Porte du murim." or ""
		end)
		text.AutomaticSize = Enum.AutomaticSize.Y
		local b = ctx.big(ui, function() return find(kind) and (S().Quests.Suivi == kind and "Suivie   ·   cacher le repère" or "Suivre") or nil end, ctx.OFF, function() ctx.ask(ui, "quete", kind) end)
		ui.onRefresh(function() b.BackgroundColor3 = S().Quests and S().Quests.Suivi == kind and ctx.GREEN or ctx.OFF end)
	end
	ctx.big(ui, function() return find("Entree") and "Abandonner l'épreuve d'entrée" or nil end, ctx.RED, function() ctx.ask(ui, "quete", "laisser") end)
	function ctx.ACTIONS.Quetes() if ui.Frame.Visible then ctx.setPanel(nil) elseif ctx.free() then ctx.setPanel("quetes") end end
	function fx.quete(d)
		fx.announce(d.Name, "+" .. (d.Gold or 0) .. " or" .. (d.Rep and ", +" .. d.Rep .. " de réputation" or ""))
		task.delay(3.2, function() fx.tell(d.Next) end)
	end

	-- Le repère : un losange d'or posé vers le but, avec la distance. Le point voyage à 250 studs au plus, il reste visible de loin.
	local mark = make("Part", { Name = "RepereQuete", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1) }, nil)
	local board = make("BillboardGui", { Size = UDim2.new(0, 150, 0, 42), AlwaysOnTop = true, LightInfluence = 0 }, mark)
	label({ Size = UDim2.new(1, 0, 0, 22), Text = "◆", TextSize = 20, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3 }, board)
	local far = label({ Position = UDim2.new(0, 0, 0, 21), Size = UDim2.new(1, 0, 0, 18), Text = "", TextSize = 13, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3 }, board)
	local tick, X, Z, Y = 1, nil, nil, 0
	RunService.Heartbeat:Connect(function(dt)
		tick += dt
		if tick < 0.2 then return end
		tick = 0
		local model = ctx.player.Character
		local root = model and model:FindFirstChild("HumanoidRootPart")
		local q = root and root.Position.X > 1010 and S().Birth and Config.QuestTracked(S())
		if not q then
			X, Confort.Goal, mark.Parent = nil, nil, nil
			return
		end
		local x, z = q.X, q.Z
		if not x then x, z = Config.QuestAt(q.At, root.Position.X, root.Position.Z) end
		if not x then
			X, Confort.Goal, mark.Parent = nil, nil, nil
			return
		end
		if x ~= X or z ~= Z then X, Z, Y = x, z, q.At == "Alliance" and Config.Siege.Y or Config.Ground(x, z) end
		Confort.Goal = { X = X, Z = Z }
		local way = Vector3.new(X, math.max(Y, root.Position.Y - 60) + 14, Z) - root.Position
		local d = Vector3.new(way.X, 0, way.Z).Magnitude
		mark.Position = root.Position + (way.Magnitude > 250 and way.Unit * 250 or way)
		mark.Parent = d > 24 and Workspace or nil
		far.Text = d >= 1000 and string.format("%.1f km", d / 1000) or math.floor(d) .. " m"
	end)
end
return J
