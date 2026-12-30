-- Écran du joueur : qualité des effets. « Auto » prend les effets légers sur téléphone, ou quand les images par seconde s'écroulent.
-- Une seule passe sur les effets du monde, les siens et ceux que le serveur a posés : fumées, étincelles, traînées, lumières.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Q = { Low = false, Choice = "Auto" }
local PART = 0.25 -- ce qui reste des particules en qualité légère
local LAMPS, REACH = 6, 90 -- lampes du monde allumées à la fois, et jusqu'où (studs)
local slow = false

-- La valeur d'origine reste écrite sur l'effet, de ce côté-ci seulement : on la rend telle quelle
local function swap(o, prop, light)
	local full = o:GetAttribute("Plein")
	if Q.Low then
		if full == nil then
			full = o[prop]
			o:SetAttribute("Plein", full)
		end
		o[prop] = light(full)
	elseif full ~= nil then
		o[prop] = full
		o:SetAttribute("Plein", nil)
	end
end
local function off() return false end
local lamps = setmetatable({}, { __mode = "k" }) -- lampes du monde, triées par distance en qualité légère
local function lamp(o)
	swap(o, "Shadows", off)
	local arena = Workspace:FindFirstChild("MurimArena")
	if Q.Low and lamps[o] == nil and o.Enabled and arena and o:IsDescendantOf(arena) and not o:FindFirstAncestor("Secret") then lamps[o] = true end
end
-- Par classe : le monde arrive par morceaux, chaque pièce passe ici, il faut écarter les autres au plus vite
local KIND = {
	ParticleEmitter = function(o) swap(o, "Rate", function(full) return full * PART end) end,
	Beam = function(o) swap(o, "Segments", function(full) return math.min(full, 4) end) end,
	Fire = function(o) if Q.Low and o.Enabled then lamps[o] = true end end, -- un feu proche brûle toujours
	Smoke = function(o) swap(o, "Enabled", off) end,
	PointLight = lamp, SpotLight = lamp,
}
local function dress(o)
	local f = KIND[o.ClassName]
	if f then f(o) end
end
-- Seules les lampes les plus proches brillent ; les autres s'éteignent, la lanterne reste visible
local function dim()
	local eye, near = Workspace.CurrentCamera.CFrame.Position, {}
	for o in pairs(lamps) do
		local at = o.Parent
		if not at or not o:IsDescendantOf(Workspace) then
			o.Enabled = true -- partie avec son morceau de monde : elle repassera par ici en revenant
			lamps[o] = nil
		else
			local d = ((at:IsA("Attachment") and at.WorldPosition or at:IsA("BasePart") and at.Position or eye) - eye).Magnitude
			if o:IsA("Fire") then
				if o.Enabled ~= (d < REACH) then o.Enabled = d < REACH end
			elseif d < REACH then table.insert(near, { o, d }) elseif o.Enabled then o.Enabled = false end
		end
	end
	table.sort(near, function(a, b) return a[2] < b[2] end)
	for i, l in ipairs(near) do
		local on = i <= LAMPS
		if l[1].Enabled ~= on then l[1].Enabled = on end
	end
end
local function relight()
	for o in pairs(lamps) do o.Enabled = true end
	table.clear(lamps)
end
-- L'herbe animée du terrain : coupée si le moteur l'accepte, sinon au plus court
local turf
local function grass()
	local ground = Workspace.Terrain
	turf = turf or {}
	for prop, light in pairs({ Decoration = false, GrassLength = 0.1 }) do
		pcall(function()
			if Q.Low and turf[prop] == nil then
				turf[prop] = ground[prop]
				ground[prop] = light
			elseif not Q.Low and turf[prop] ~= nil then
				ground[prop] = turf[prop]
				turf[prop] = nil
			end
		end)
	end
end
local pass = 0
local function apply()
	pass += 1
	local mine = pass
	grass()
	if not Q.Low then relight() end
	for _, o in ipairs(Lighting:GetChildren()) do if o:IsA("BloomEffect") then swap(o, "Enabled", off) end end
	-- Le monde compte des dizaines de milliers de pièces : on le parcourt par morceaux, pour ne pas figer l'image
	task.spawn(function()
		for i, o in ipairs(Workspace:GetDescendants()) do
			if pass ~= mine then return end
			dress(o)
			if i % 4000 == 0 then task.wait() end
		end
	end)
end
local function decide()
	local low = Q.Choice == "Legere" or Q.Choice == "Auto" and (Q.Touch or slow)
	if low == Q.Low then return end
	Q.Low = low
	apply()
end
function Q.Set(choice)
	if choice ~= "Auto" and choice ~= "Legere" and choice ~= "Complete" or choice == Q.Choice then return end
	Q.Choice, slow = choice, false
	decide()
end
-- Le réglage gardé par le serveur : une seule fois, ensuite c'est cet écran qui décide
function Q.Load(saved)
	if Q.Loaded then return end
	Q.Loaded = true
	if saved then Q.Set(saved) end
end
function Q.Start(touch)
	Q.Touch = touch
	Workspace.DescendantAdded:Connect(function(o) if Q.Low then dress(o) end end)
	decide()
	task.spawn(function()
		while true do
			task.wait(0.7)
			if Q.Low then dim() end
		end
	end)
	-- Dix secondes sous 28 images par seconde : on allège, et on ne revient pas en arrière tout seul
	local frames, since, bad = 0, 0, 0
	RunService.Heartbeat:Connect(function(dt)
		frames, since = frames + 1, since + dt
		if since < 2 then return end
		bad = frames / since < 28 and bad + 1 or 0
		frames, since = 0, 0
		if bad >= 5 and Q.Choice == "Auto" and not slow then
			slow = true
			decide()
		end
	end)
end
return Q
