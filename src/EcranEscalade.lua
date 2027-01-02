-- Écran du joueur : saut mural et escalade. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
return function(S)
local player, Config, actionEvent, fighters, camera, state, flag, fx, myRoot = S.player, S.Config, S.actionEvent, S.fighters, S.camera, S.state, S.flag, S.fx, S.myRoot
local tell, slide, stunned = S.tell, S.slide, S.stunned

------------------------------------------------------------------
-- Saut mural : en l'air contre un mur, un appui sur Espace. Escalade : garder Espace appuyé, puis avancer pour monter
------------------------------------------------------------------
do
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	local UP = Vector3.new(0, 1, 0)
	local climbing, vaulting = false, false
	local normal = Vector3.new(0, 0, 1)
	local startedAt, endedAt, lastJump, airSince = 0, 0, 0, nil
	local leaps, flight = 0, nil -- sauts faits depuis le sol, saut en cours
	local pressedAt, wish, leapAt = 0, nil, 0 -- dernier appui sur Espace, appui arrivé juste avant le mur, dernier rebond

	local function cast(from, dir) return Workspace:Raycast(from, dir, params) end
	local function steep(hit) return hit ~= nil and math.abs(hit.Normal.Y) < 0.6 end
	local function level(v) return Vector3.new(v.X, 0, v.Z) end

	local function stop(push)
		if not climbing then return end
		climbing, vaulting = false, false
		endedAt = os.clock()
		actionEvent:FireServer("climb", false)
		local root, hum = myRoot()
		if not root then return end
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
		root.AssemblyLinearVelocity = push or Vector3.zero
	end

	local function barred() return flag.panel or flag.placing or stunned() or player:GetAttribute("Medite") or (player:GetAttribute("Prison") or 0) > 0 or player.Character ~= nil and player.Character:GetAttribute("Vol") == "Epee" end
	local function ignore()
		local ignored = { fighters }
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignored, p.Character) end end
		params.FilterDescendantsInstances = ignored
	end
	local function start()
		local root, hum = myRoot()
		if not root or barred() or (player:GetAttribute("Endurance") or 0) < 5 then return end
		ignore()
		local hit = cast(root.Position, root.CFrame.LookVector * 3.4)
		if not steep(hit) or level(hit.Normal).Magnitude < 0.1 then return end
		normal = level(hit.Normal).Unit
		climbing, startedAt = true, os.clock()
		if flight then
			flight.Push:Destroy()
			flight = nil
		end
		hum.PlatformStand = true
		actionEvent:FireServer("climb", true)
	end

	-- Passe par-dessus un rebord, en deux temps : dehors et en haut, puis dessus
	local function vault(points)
		vaulting = true
		task.spawn(function()
			for _, goal in ipairs(points) do
				local root = myRoot()
				if not root or not climbing then break end
				local from = root.Position
				local seconds = math.clamp((goal - from).Magnitude / 26, 0.1, 0.7)
				local t = 0
				while t < seconds and climbing do
					t += RunService.PreSimulation:Wait()
					root = myRoot()
					if not root then break end
					local pos = from:Lerp(goal, math.min(1, t / seconds))
					root.CFrame = CFrame.lookAt(pos, pos - normal)
					root.AssemblyLinearVelocity = Vector3.zero
				end
			end
			stop(-normal * 4)
		end)
	end

	-- Cherche où prendre pied au sommet
	local function overTop(pos)
		local down = cast(pos - normal * 2.6 + UP * 4, UP * -8)
		if down and down.Normal.Y > 0.5 and not cast(down.Position + UP * 0.3, UP * 4.6) then
			local top = down.Position + UP * 3.1
			vault({ Vector3.new(pos.X, math.max(pos.Y, top.Y), pos.Z), top })
			return true
		end
		return false
	end
	-- Un toit dépasse : on cherche son bord en s'écartant du mur
	local function aroundEave(pos)
		for out = 2, 14 do
			local q = pos + normal * out
			if cast(pos, normal * (out + 1)) then return false end
			if not cast(q, UP * 16) then
				local down = cast(q - normal * 2 + UP * 16, UP * -18)
				if down and down.Position.Y > pos.Y and down.Normal.Y > 0.5 then
					local top = down.Position + UP * 3.1
					local side = pos + normal * (out + 0.8)
					vault({ side, Vector3.new(side.X, top.Y, side.Z), top })
					return true
				end
			end
		end
		return false
	end

	-- Le mur que l'on touche, de face, de côté ou de dos : le plus proche
	local function touched(reach)
		local root, hum = myRoot()
		if not root then return nil end
		ignore()
		local best
		local look, side = level(root.CFrame.LookVector), level(root.CFrame.RightVector)
		for _, dir in ipairs({ level(hum.MoveDirection), level(root.AssemblyLinearVelocity), look, side, -side, -look, look + side, look - side }) do
			if dir.Magnitude > 0.1 then
				local hit = cast(root.Position, dir.Unit * reach)
				if steep(hit) and level(hit.Normal).Magnitude > 0.1 and (not best or hit.Distance < best.Distance) then best = hit end
			end
		end
		return best and level(best.Normal).Unit
	end
	-- Le rebond : tout de suite, vers là où l'on se dirige, sinon vers là où l'on regarde
	local function leap(from)
		local root, hum = myRoot()
		if not root then return end
		local body = player:GetAttribute("Corps") or 0
		local most = Config.Leaps(body, state.Cult and state.Cult.Realm)
		wish = nil
		if leaps >= most or (player:GetAttribute("Endurance") or 0) < Config.LeapCost then
			if os.clock() - leapAt > 0.25 then tell(leaps >= most and "Plus de saut : touche le sol pour te reposer" or "Plus d'endurance") end
			leapAt = os.clock()
			stop(normal * 34 + UP * 38)
			return
		end
		leaps += 1
		normal = from
		local look, power = camera.CFrame.LookVector, math.sqrt(state.Jump or 1)
		local dir = Config.WallLeap(from, hum.MoveDirection, look)
		local speed = Config.LeapSpeed(body) * power
		actionEvent:FireServer("leap")
		stop()
		leapAt, endedAt = os.clock(), os.clock()
		if flight then flight.Push:Destroy() end
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
		root.CFrame = CFrame.lookAt(root.Position, root.Position + dir)
		root.AssemblyLinearVelocity = dir * speed + UP * (46 + body * 0.6 + math.clamp(look.Y, 0, 0.8) * 14) * power -- lever les yeux fait monter plus haut
		flight = { Dir = dir, Speed = speed, Start = os.clock(), Push = slide(dir * speed, 0.45) }
		fx.ring(root.Position, Config.QiColor(state), 2, 9, 0.35)
	end
	-- Un appui sur Espace. Au sol, c'est un saut normal ; un peu trop tôt avant le mur, il compte quand même à l'impact.
	local function tap()
		local t = os.clock()
		pressedAt = t
		if vaulting or barred() then return end
		if climbing then
			leap(normal)
		elseif airSince and t - leapAt > 0.12 then
			local wall = touched(3.4)
			if wall then leap(wall) else wish = t end
		end
	end

	RunService.PreSimulation:Connect(function(dt)
		local root, hum = myRoot()
		if not root then flight = nil end
		if flight and root then
			local age = os.clock() - flight.Start
			if age > 0.45 or age > 0.15 and hum.FloorMaterial ~= Enum.Material.Air or age > 0.1 and steep(cast(root.Position, flight.Dir * 2.6)) then
				flight.Push:Destroy() -- sol ou mur d'en face : plus rien ne pousse, prêt à rebondir
				flight = nil
			elseif hum.MoveDirection.Magnitude > 0.1 then
				-- On garde la main sur sa trajectoire
				local dir = level(flight.Dir:Lerp(hum.MoveDirection, math.min(1, dt * 4)))
				if dir.Magnitude > 0.1 then
					flight.Dir = dir.Unit
					flight.Push.VectorVelocity = flight.Dir * flight.Speed
				end
			end
		end
		if not root then
			if climbing then climbing, vaulting = false, false end
			airSince = nil
			return
		end
		if hum.FloorMaterial == Enum.Material.Air then airSince = airSince or os.clock() else airSince, leaps, wish = nil, climbing and leaps or 0, nil end
		if wish and not climbing then
			if os.clock() - wish > 0.22 or barred() then wish = nil else
				local wall = touched(3)
				if wall then leap(wall) end
			end
		end
		if not climbing or vaulting then return end
		if stunned() or flag.panel or (player:GetAttribute("Endurance") or 0) < 1 then
			stop(normal * 8)
			return
		end
		local pos = root.Position
		local hit = cast(pos + normal * 0.5, -normal * 5)
		if not hit then
			if not overTop(pos) then stop(UP * 20 - normal * 10) end
			return
		end
		if hit.Normal.Y >= 0.6 then -- pente assez douce : on marche
			stop(UP * 12 - normal * 10)
			return
		end
		local flat = level(hit.Normal)
		if flat.Magnitude > 0.1 then normal = flat.Unit end
		local right = UP:Cross(normal)
		local move = hum.MoveDirection
		local up, side = -move:Dot(normal), move:Dot(right)
		local speed = 11 * (1 + 0.02 * (player:GetAttribute("Corps") or 0))
		if up > 0.3 and cast(pos, UP * 3.4) then
			if aroundEave(pos) then return end
			up = 0
		elseif up < -0.3 and cast(pos, UP * -3.3) then
			stop(normal * 4) -- les pieds touchent le sol
			return
		end
		if side ~= 0 and (cast(pos, right * math.sign(side) * 2) or not cast(pos + right * side * 0.8 + normal * 0.5, -normal * 6)) then side = 0 end
		local step = (UP * up + right * side) * speed * dt
		-- Avance le long de la paroi en gardant la même distance avec elle
		local gap = (hit.Position + normal * 1.7 - pos):Dot(normal)
		local goal = pos + step + normal * gap * 0.4
		root.CFrame = CFrame.lookAt(goal, goal - normal)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)

	-- Le jeu se réserve Espace pour sauter : on écoute quand même l'appui, sauf pendant qu'on écrit
	UserInputService.InputBegan:Connect(function(input)
		if (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA) and not UserInputService:GetFocusedTextBox() then tap() end
	end)
	UserInputService.JumpRequest:Connect(function()
		local t = os.clock()
		local fresh = t - lastJump > 0.12 -- la touche tenue envoie des demandes sans arrêt
		lastJump = t
		if fresh and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then return tap() end
		-- Espace gardé appuyé contre un mur : on grimpe
		if not climbing and airSince and t - pressedAt > 0.3 and t - airSince > 0.12 and t - endedAt > 0.45 then start() end
	end)
	-- Au doigt : garder le bouton Saut appuyé contre un mur, comme Espace
	task.spawn(function()
		local pad = player:WaitForChild("PlayerGui"):WaitForChild("TouchGui", 30)
		pad = pad and pad:WaitForChild("TouchControlFrame", 30)
		local jump = pad and pad:WaitForChild("JumpButton", 30)
		if not jump then return end
		local held = 0
		jump.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			held += 1
			local mine = held
			flag.jump = true -- en vol sur l'épée, le garder appuyé fait monter
			while held == mine and input.UserInputState ~= Enum.UserInputState.End do
				task.wait(0.1)
				local t = os.clock()
				if held == mine and input.UserInputState ~= Enum.UserInputState.End and not climbing and airSince and t - pressedAt > 0.3 and t - airSince > 0.12 and t - endedAt > 0.45 then start() end
			end
		end)
		jump.InputEnded:Connect(function()
			held += 1
			flag.jump = false
		end)
	end)
	player.CharacterAdded:Connect(function() climbing, vaulting, flight, leaps, wish = false, false, nil, 0, nil end)
end
end
