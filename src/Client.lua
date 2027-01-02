-- Commandes, affichage et effets. Aucun dégât n'est décidé ici.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
-- Un second écran enverrait chaque touche deux fois : méditer s'allumerait puis s'éteindrait aussitôt
if player:GetAttribute("EcranMurim") then
	warn("[Murim] Le jeu est installé en double : ce second écran s'arrête.")
	return
end
player:SetAttribute("EcranMurim", true)
local folder = ReplicatedStorage:WaitForChild("Murim")
local Config = require(folder:WaitForChild("Config"))
local Style = require(folder:WaitForChild("Style"))
local actionEvent = folder:WaitForChild("Action")
local stateEvent = folder:WaitForChild("State")
local fxEvent = folder:WaitForChild("Fx")
local workshop = folder:WaitForChild("Workshop")
local arena = Workspace:WaitForChild("MurimArena")
local fighters = arena:WaitForChild("Combattants")
local camera = Workspace.CurrentCamera

local INK, PAPER, RED = Color3.fromRGB(22, 16, 20), Color3.fromRGB(245, 238, 226), Color3.fromRGB(190, 35, 35)
local GREY = Color3.fromRGB(95, 85, 88)
local KEYCOLOR = { L = Color3.fromRGB(70, 140, 220), H = Color3.fromRGB(215, 70, 50), P = Color3.fromRGB(215, 165, 45) }

local state = { Techs = {}, Weapon = "Epee", Color = 1 }
local flag = { panel = false, placing = false, guard = false, light = false } -- menu ouvert, pose en cours, garde tenue, pas léger demandé ; capturing : action dont on change la touche
local duel = {} -- verrouillage et rythme des coups, rempli par le module Duel
local fx = {} -- effets, remplis par les modules
local ACTIONS = {} -- [action] = fonction

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

-- Les morceaux de l'écran. S : ce qu'ils se partagent, dans l'ordre où il se remplit
local S = {
	player = player, folder = folder, Config = Config, Style = Style, actionEvent = actionEvent, stateEvent = stateEvent, fxEvent = fxEvent, workshop = workshop, arena = arena,
	fighters = fighters, camera = camera, INK = INK, PAPER = PAPER, RED = RED, GREY = GREY, KEYCOLOR = KEYCOLOR, state = state, flag = flag,
	duel = duel, fx = fx, ACTIONS = ACTIONS, photo = {}, -- photo : rempli par le dernier morceau
}
for _, name in ipairs({ "Outils", "Affichage", "Commandes", "Menus", "Atelier", "MenuSecte", "Ville", "Panneaux", "Tableau", "Corps", "Effets", "Reseau", "Voyage", "Escalade", "Placement", "Bulles", "Photo" }) do require(script:WaitForChild(name))(S) end
local make, label, myRoot = S.make, S.label, S.myRoot

-- Les habitants des Plaines centrales, et le jour qui passe
task.spawn(function()
	require(folder:WaitForChild("Habitants")).Start({
		make = make, label = label, step = function(pos, distance) if fx.footstep then fx.footstep(pos, distance) end end, root = function() return (myRoot()) end, busy = function() return flag.placing end,
		fame = function() return state.Rep or 0, Config.FameName(state.Rep or 0) end, side = function() return state.Faction end,
	})
end)
