-- Écran du joueur : les menus des lieux de la ville et des systèmes à part. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
return function(S)
local player, folder, Config, actionEvent, stateEvent, workshop, INK, PAPER, RED = S.player, S.folder, S.Config, S.actionEvent, S.stateEvent, S.workshop, S.INK, S.PAPER, S.RED
local GREY, KEYCOLOR, state, flag, fx, ACTIONS, make, keyOf, keyName = S.GREY, S.KEYCOLOR, S.state, S.flag, S.fx, S.ACTIONS, S.make, S.keyOf, S.keyName
local keyed, round, stroke, label, button, gui, myRoot, hud, showKey = S.keyed, S.round, S.stroke, S.label, S.button, S.gui, S.myRoot, S.hud, S.showKey
local seqText, tell, faceNearest, stunned, release, setPanel, OFF, newPanel, colorOptions = S.seqText, S.tell, S.faceNearest, S.stunned, S.release, S.setPanel, S.OFF, S.newPanel, S.colorOptions
local ask, openSlot = S.ask, S.openSlot

-- Services de Luoyang : une même fenêtre simple pour chaque lieu
local cityUi = {}
do
	local function big(ui, text, color, run)
		local b = button({ Size = UDim2.new(1, -4, 0, 44), LayoutOrder = ui.next(), Text = "", BackgroundColor3 = color }, ui.List)
		b.Activated:Connect(run)
		ui.onRefresh(function()
			local t = text()
			b.Visible = t ~= nil
			b.Text = t or ""
		end)
		return b
	end
	local function panel(id, title)
		local ui = newPanel(title, 44)
		ui.Message.Position = UDim2.new(0, 18, 1, -10)
		cityUi[id] = ui
		return ui
	end

@@TOWN@@
	local screen = {
		touch = S.onTouch, make = make, label = label, button = button, round = round, stroke = stroke, fx = fx, gui = gui, player = player, INK = INK, PAPER = PAPER, RED = RED, OFF = OFF, GREEN = KEYCOLOR.L,
		ACTIONS = ACTIONS, keyed = keyed, big = big, ask = ask, panel = panel, state = function() return state end, send = function(...) actionEvent:FireServer(...) end,
		free = function() return not flag.panel and not flag.placing end, setPanel = function(id) setPanel(id) end,
	}
	screen.below = S.below
	require(folder:WaitForChild("OmbresEcran"))(screen)
	require(folder:WaitForChild("LigneeEcran"))(screen)
	require(folder:WaitForChild("EveilEcran")).Panels(screen)
	screen.hud, screen.release = hud, release
	function screen.quick(n)
		S.faceNearest()
		actionEvent:FireServer("tech", n)
	end
	function screen.hit(key, start) -- une touche de suite, comme si on l'avait pressée
		if stunned() or not myRoot() then return false end
		faceNearest()
		showKey(key)
		actionEvent:FireServer("key", key, start)
		return true
	end
	require(folder:WaitForChild("ConfortEcran")).Panels(screen)
	require(folder:WaitForChild("SecretsEcran")).Panels(screen)
	require(folder:WaitForChild("JournalEcran")).Panels(screen)
	require(folder:WaitForChild("VoieEcran"))(screen)
	require(folder:WaitForChild("CircuitEcran"))(screen)
	require(folder:WaitForChild("QiEcran")).Panels(screen)
	local clinic = panel("clinic", "Clinique des Cent Herbes")
	clinic.note(44, function() return "« Montre-moi ça. Oui… oui. Tu vivras. »" end)
	big(clinic, function() return "Se faire soigner   (" .. Config.HealCost .. " or)" end, RED, function() ask(clinic, "care") end)

	local travel = panel("travel", "Relais de voyage")
	travel.note(44, function() return "Un relais visité une fois à pied reste ouvert pour toujours. Trajet : " .. Config.TravelCost .. " or." end)
	for i, relay in ipairs(Config.Relays) do
		local b = big(travel, function() return (state.Seen or {})[i] and relay.Name or (relay.Hidden and "???" or relay.Name) .. "   (pas encore visité)" end, OFF, function()
			if not (state.Seen or {})[i] then return end
			ask(travel, "travel", i)
		end)
		travel.onRefresh(function() b.BackgroundColor3 = (state.Seen or {})[i] and KEYCOLOR.L or OFF end)
	end

	local guard = panel("guard", "Poste de garde de Luoyang")
	guard.note(44, function()
		local prize = player:GetAttribute("Prime") or 0
		return prize > 0 and "« Ce visage… Je l'ai affiché ce matin. » Prime sur ta tête : " .. prize .. " or." or "« Rien contre toi. Garde ta lame au fourreau, et ça restera ainsi. »"
	end)
	big(guard, function()
		local prize = player:GetAttribute("Prime") or 0
		return prize > 0 and "Payer l'amende   (" .. math.max(10, prize) .. " or)\nTon affiche est déchirée tout de suite" or nil
	end, RED, function() ask(guard, "fine", "payer") end)
	big(guard, function() return (player:GetAttribute("Prime") or 0) > 0 and "Me rendre\nPeine de prison réduite de moitié" or nil end, OFF, function()
		ask(guard, "fine", "rendre")
		if (player:GetAttribute("Prison") or 0) > 0 then setPanel(nil) end
	end)
	player:GetAttributeChangedSignal("Prime"):Connect(function() if guard.Frame.Visible then guard.refresh() end end)

	local alliance = panel("alliance", "Bureau de l'Alliance murim")
	alliance.note(24, function() return "Réputation : " .. (state.Rep or 0) .. "   ·   " .. Config.FameName(state.Rep or 0) end)
	alliance.note(40, function()
		local m = state.Mission
		local info = m and Config.Missions[m.Id]
		return info and "En cours : " .. info.Text .. (info.Give and "" or "   " .. m.N .. " / " .. info.Need) or "Choisis une mission. Une seule à la fois."
	end)
	big(alliance, function() return state.Mission and "Rendre la mission" or nil end, RED, function() ask(alliance, "mission", "rendre") end)
	big(alliance, function() return state.Mission and "Abandonner" or nil end, OFF, function() ask(alliance, "mission", "laisser") end)
	for _, kind in ipairs(Config.MissionKinds) do
		local head = alliance.title(kind[1])
		alliance.onRefresh(function() head.Visible = not state.Mission end)
		for _, id in ipairs(kind[2]) do
			local i, mission
			for k, m in ipairs(Config.Missions) do if m.Id == id then i, mission = k, m end end
			local b = big(alliance, function()
				if state.Mission then return nil end
				local short = (state.Rep or 0) < (mission.Fame or 0)
				return mission.Name .. "   (+" .. mission.Gold .. " or, +" .. mission.Rep .. " réputation)\n" .. (short and "Il faut " .. mission.Fame .. " de réputation" or mission.Text)
			end, OFF, function() ask(alliance, "mission", i) end)
			b.Size = UDim2.new(1, -4, 0, 52)
		end
	end
end

S.cityUi = cityUi
end
