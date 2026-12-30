-- Écran du joueur : réception de l'état et des effets. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
return function(S)
local Config, stateEvent, fxEvent, workshop, arena, state, fx, qiFill, drawGoal = S.Config, S.stateEvent, S.fxEvent, S.workshop, S.arena, S.state, S.fx, S.qiFill, S.drawGoal
local drawTechs, redrawHelp, drawBanners, placeBeacon = S.drawTechs, S.redrawHelp, S.drawBanners, S.placeBeacon

local Qualite = require(S.folder:WaitForChild("Qualite"))
Qualite.Start(S.onTouch())
-- Tout ce qui arrive du serveur : l'état du joueur et les effets
-- Ce que l'on a déjà pris disparaît de la salle secrète, pour soi seulement
local function emptied()
	local secret = arena:FindFirstChild("Secret")
	for _, d in ipairs(secret and secret:GetChildren() or {}) do
		local gone = state.Relic and string.sub(d.Name, 1, 4) == "Lame" or state.Elixir and string.sub(d.Name, 1, 6) == "Elixir"
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = gone and 1 or 0
			for _, c in ipairs(d:GetChildren()) do if c:IsA("ProximityPrompt") or c:IsA("PointLight") then c.Enabled = not gone end end
		end
	end
end
S.whenHere("Secret", emptied)
S.whenHere("Bannieres", drawBanners)
S.whenHere("PorteMurim", drawGoal)
stateEvent.OnClientEvent:Connect(function(s)
	table.clear(state) -- la même table pour tous les modules, remplie à neuf
	for k, v in pairs(s) do state[k] = v end
	state.At = os.clock()
	qiFill.BackgroundColor3 = Config.QiColor(s)
	drawTechs()
	redrawHelp()
	drawBanners()
	placeBeacon()
	drawGoal()
	if s.Discret then Qualite.Load(s.Discret.Qualite) end
	emptied()
	fx.refresh()
end)
task.spawn(function() workshop:InvokeServer("get") end)

fxEvent.OnClientEvent:Connect(function(kind, ...)
	local f = fx[kind]
	if f then f(...) end
end)
end
