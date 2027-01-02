-- Écran du joueur : menu admin, ouvrir et fermer les menus. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
return function(S)
local player, folder, Config, workshop, arena, RED, flag, fx, button = S.player, S.folder, S.Config, S.workshop, S.arena, S.RED, S.flag, S.fx, S.button
local lawBox, feudBox, feuds, tell, setPanel, OFF, newPanel, ask, lab = S.lawBox, S.feudBox, S.feuds, S.tell, S.setPanel, S.OFF, S.newPanel, S.ask, S.lab
local hallUi, hqUi, marketUi, carpUi, cityUi = S.hallUi, S.hqUi, S.marketUi, S.carpUi, S.cityUi

-- Menu admin
local adminUi = newPanel("Menu admin", 44)
adminUi.Message.Position = UDim2.new(0, 18, 1, -10)
adminUi.title("Débloquer")
for _, action in ipairs(Config.AdminActions) do
	local b = button({ Size = UDim2.new(1, -4, 0, 38), LayoutOrder = adminUi.next(), Text = action.Name, BackgroundColor3 = action.Confirm and RED or OFF }, adminUi.List)
	local sure = false
	b.Activated:Connect(function()
		if action.Photo then return S.photo.start() end
		if action.Confirm and not sure then
			sure = true
			b.Text = "Sûr ? Tout sera effacé. Clique encore."
			task.delay(3, function()
				sure = false
				b.Text = action.Name
			end)
			return
		end
		ask(adminUi, "admin", action.Id)
	end)
end
adminUi.title("Se téléporter")
local placeOptions = {}
for i, place in ipairs(Config.AdminPlaces) do placeOptions[i] = { Id = i, Text = place.Name } end
adminUi.choices(placeOptions, function() return nil end, function(i) task.spawn(ask, adminUi, "goto", i) end, 4)

local panels = { lab = lab, sect = hallUi, hq = hqUi, market = marketUi, admin = adminUi, carp = carpUi }
for id, ui in pairs(cityUi) do panels[id] = ui end
for _, id in ipairs(Config.ResOrder) do
	player:GetAttributeChangedSignal(id):Connect(function() if hqUi.Frame.Visible then hqUi.refresh() end end)
end

local current
-- En première personne la caméra bloque la souris à chaque image : on la relâche juste après elle
local function freeMouse()
	RunService:UnbindFromRenderStep("MurimSouris")
	if flag.panel then
		RunService:BindToRenderStep("MurimSouris", Enum.RenderPriority.Camera.Value + 1, function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		end)
	end
end
function fx.panel(which)
	if current == which then which = nil end
	for id, ui in pairs(panels) do ui.Frame.Visible = id == which end
	current = which
	flag.panel = which ~= nil
	freeMouse()
	if which == "lab" then
		lab.Message.Text = ""
		lab.reload()
		lab.refresh()
	elseif which == "sect" then
		hallUi.Message.Text = ""
		hallUi.reload()
		hallUi.refresh()
	elseif which then
		panels[which].Message.Text = ""
		panels[which].refresh()
	end
end
function fx.refresh() if current then panels[current].refresh() end end
for _, ui in pairs(panels) do ui.Close.Activated:Connect(function() setPanel(nil) end) end
-- Une seule écoute pour toutes les tables du monde : rien à attendre, même si la table n'est pas encore arrivée sur cet appareil
local tables = {} -- [nom du lieu] = panneau
local function openAt(modelName, which) tables[modelName] = which end
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
	local slab = prompt.Parent
	local place = slab and slab.Name == "Table" and slab.Parent
	local which = place and place.Parent == arena and tables[place.Name]
	if not which then return end
	if current ~= which then setPanel(which) end
	local folk = require(folder:WaitForChild("Habitants"))
	if folk.Greet and string.sub(place.Name, 1, 4) == "Lieu" then folk.Greet(string.sub(place.Name, 5)) end
end)
lawBox.Activated:Connect(function()
	if (player:GetAttribute("Prison") or 0) <= 0 then return end
	local _, text = workshop:InvokeServer("fine", "payer")
	tell(text or "Réessaie.")
end)
feudBox.Activated:Connect(function()
	local top = feuds()[1]
	if not top then return end
	local _, text = workshop:InvokeServer("pardon", top.Id)
	tell(text or "Réessaie.")
end)
openAt("Atelier", "lab")
openAt("Autel", "sect")
openAt("Marche", "market")
openAt("Charpentier", "carp")
for place, which in pairs({
	LieuAuberge = "inn", LieuThe = "tea", LieuTailleur = "tailor", LieuArmurerie = "armoury", LieuApothicaire = "pharmacy", LieuBanque = "bank", LieuLibrairie = "library", LieuTrone = "throne", LieuClinique = "clinic", LieuForge = "forge", LieuRelais = "travel", LieuAlliance = "alliance", LieuSiege = "alliance", LieuGuilde = "market", LieuMenuisier = "carp", LieuGarde = "guard",
	Relais1 = "travel", Relais3 = "travel", Relais4 = "travel",
}) do openAt(place, which) end
for _, w in ipairs(Config.Workshops) do openAt(w.Kind .. w.Id, w.Kind == "Forge" and "forge" or "alchimie") end
-- Le temps restant des chantiers défile
task.spawn(function()
	while true do
		task.wait(1)
		if current == "hq" or current == "carp" or current == "library" then panels[current].refresh() end
	end
end)
end
