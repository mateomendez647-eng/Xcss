-- ==========================================
-- 🖱️ BOTONES RÁPIDOS Y EVENTOS GLOBALES
-- ==========================================
local function makeDraggable(dragHandle, targetFrame, saveKey, respectLock)
	local dragging, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if respectLock and Config.LockButtons then return end
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if saveKey then setSavedUDim2(saveKey, targetFrame.Position) end
				end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	HubMaid:GiveTask(Services.UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			if respectLock and Config.LockButtons then
				dragging = false
				return
			end
			local cam = Services.Workspace.CurrentCamera or Camera
			local delta = input.Position - dragStart
			local vp = cam.ViewportSize
			local newX = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - targetFrame.AbsoluteSize.X))
			local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - targetFrame.AbsoluteSize.Y))
			targetFrame.Position = UDim2.new(0, newX, 0, newY)
		end
	end))
end

makeDraggable(UI.Header, UI.MainFrame, "MainFrame", false)
makeDraggable(UI.MiniBtn, UI.MiniBtn, "MiniBtn", true)

local function createQuickBtn(name, shortText, onClick, isActionBtn)
	local btn = Stealth.New("TextButton", UI.ScreenGui)
	btn.Size = UDim2.new(0, 36, 0, 36)
	btn.Position = getSavedUDim2("Quick_" .. name)
	btn.BackgroundTransparency = 0.15
	btn.Text = shortText
	btn.TextSize = 9
	btn.Font = Enum.Font.GothamBold
	btn.Visible = (name == "TPS" and not isTouchDevice) and false or (Config.QuickVisible[name] ~= false)
	Stealth.New("UICorner", btn).CornerRadius = UDim.new(1, 0)
	local stroke = UI.applyNeonStroke(btn, isActionBtn and THEME.AccentRed or THEME.Accent, 0.4, 1.3)

	QuickButtons[name] = btn
	QuickButtonStrokes[name] = stroke

	registerThemeCallback(function(t)
		if isActionBtn then
			btn.BackgroundColor3 = t.BgMain
			btn.TextColor3 = t.AccentRed
			stroke.Color = t.AccentRed
		else
			Funcs.syncQuickBtnVisual(name, State[name] or false)
		end
	end)

	local startPos, isDragging, dragStartScreen, initBtnPos
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			startPos = input.Position
			isDragging = false
			dragStartScreen = input.Position
			initBtnPos = btn.Position
		end
	end)
	btn.InputChanged:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) and dragStartScreen then
			if Config.LockButtons then return end
			if (input.Position - dragStartScreen).Magnitude > 6 then
				isDragging = true
				local cam = Services.Workspace.CurrentCamera or Camera
				local delta = input.Position - dragStartScreen
				local vp = cam.ViewportSize
				local newX = math.clamp(initBtnPos.X.Offset + delta.X, 0, math.max(0, vp.X - btn.AbsoluteSize.X))
				local newY = math.clamp(initBtnPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - btn.AbsoluteSize.Y))
				btn.Position = UDim2.new(0, newX, 0, newY)
			end
		end
	end)
	btn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if startPos and not isDragging then
				onClick(btn, stroke)
			elseif isDragging and not Config.LockButtons then
				local snap = 35
				for otherName, otherBtn in pairs(QuickButtons) do
					if otherName ~= name and otherBtn.Visible then
						local dx = math.abs(btn.Position.X.Offset - otherBtn.Position.X.Offset)
						local dy = math.abs(btn.Position.Y.Offset - otherBtn.Position.Y.Offset)
						if dx < snap and dy < 50 then
							btn.Position = UDim2.new(0, otherBtn.Position.X.Offset, 0, btn.Position.Y.Offset)
						elseif dy < snap and dx < 50 then
							btn.Position = UDim2.new(0, btn.Position.X.Offset, 0, otherBtn.Position.Y.Offset)
						end
					end
				end
				setSavedUDim2("Quick_" .. name, btn.Position)
			end
			startPos, isDragging, dragStartScreen = nil, false, nil
		end
	end)
end

if isTouchDevice then
	createQuickBtn("TPS", "TPS", function() Funcs.setFeatureState("TPS", not State.TPS) end)
end
createQuickBtn("Invisicam",       "INV", function() Funcs.setFeatureState("Invisicam",       not State.Invisicam) end)
createQuickBtn("FPXRay",          "XRY", function() Funcs.setFeatureState("FPXRay",          not State.FPXRay) end)
createQuickBtn("ESP",             "ESP", function() Funcs.setFeatureState("ESP",             not State.ESP) end)
createQuickBtn("InstantInteract", "INT", function() Funcs.setFeatureState("InstantInteract", not State.InstantInteract) end)
createQuickBtn("DeleteMode",      "DEL", function() Funcs.setFeatureState("DeleteMode",      not State.DeleteMode) end)
createQuickBtn("Noclip",          "NOC", function() Funcs.setFeatureState("Noclip",          not State.Noclip) end)
createQuickBtn("InfJump",         "JMP", function() Funcs.setFeatureState("InfJump",         not State.InfJump) end)
createQuickBtn("AntiVoid",        "AVD", function() Funcs.setFeatureState("AntiVoid",        not State.AntiVoid) end)
createQuickBtn("AntiSeats",       "SIT", function() Funcs.setFeatureState("AntiSeats",       not State.AntiSeats) end)
createQuickBtn("Fly",             "FLY", function() Funcs.setFeatureState("Fly",             not State.Fly) end)
createQuickBtn("FreeCam",         "CAM", function() Funcs.setFeatureState("FreeCam",         not State.FreeCam) end)
createQuickBtn("Fullbright",      "LGT", function() Funcs.setFeatureState("Fullbright",      not State.Fullbright) end)
createQuickBtn("NoFog",           "FOG", function() Funcs.setFeatureState("NoFog",           not State.NoFog) end)
createQuickBtn("ThirdPerson",     "3PS", function() Funcs.setFeatureState("ThirdPerson",     not State.ThirdPerson) end)
createQuickBtn("Restore",         "RST", function(btn, stroke)
	Funcs.RestoreMap()
	btn.TextColor3 = THEME.AccentGreen
	stroke.Color = THEME.AccentGreen
	task.wait(0.3)
	btn.TextColor3 = THEME.AccentRed
	stroke.Color = THEME.AccentRed
end, true)

UI.MasterQuickBtn.MouseButton1Click:Connect(function()
	Runtime.quickButtonsMaster = not Runtime.quickButtonsMaster
	UI.MasterQuickBtn.BackgroundColor3 = Runtime.quickButtonsMaster and THEME.AccentGreen or THEME.SwitchOff
	UI.masterQuickStroke.Color = Runtime.quickButtonsMaster and THEME.AccentGreen or THEME.Accent
	refreshAllQuickButtonVisibility()
end)

UI.MinimizeBtn.MouseButton1Click:Connect(function()
	UI.MainFrame.Visible = false
	UI.MiniBtn.Visible = true
end)
UI.MiniBtn.Activated:Connect(function()
	if not Runtime.isReady then return end
	UI.MainFrame.Visible = true
	UI.MiniBtn.Visible = false
end)

local function raycastIgnoringDeleted(origin, direction)
	local cam = Services.Workspace.CurrentCamera
	local filter = {LocalPlayer.Character, cam}
	for _, p in ipairs(Services.Players:GetPlayers()) do
		if p.Character then table.insert(filter, p.Character) end
	end
	for _, data in ipairs(Modules.deletedPartsMemory) do
		if data.part and data.part.Parent then table.insert(filter, data.part) end
	end

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = filter
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true

	local currentOrigin = origin
	local remainingDist = direction.Magnitude
	local unitDir = direction.Unit

	for _ = 1, 10 do
		local result = Services.Workspace:Raycast(currentOrigin, unitDir * remainingDist, params)
		if not result then return nil end

		local hit = result.Instance
		if hit and hit:IsA("BasePart") and not hit.CanCollide and hit.Transparency >= 0.85 then
			table.insert(filter, hit)
			params.FilterDescendantsInstances = filter
			local traveled = (result.Position - currentOrigin).Magnitude
			remainingDist -= (traveled + 0.05)
			if remainingDist <= 0 then return nil end
			currentOrigin = result.Position + unitDir * 0.05
		else
			return result
		end
	end
	return nil
end

local function buildCameraRay(screenPos, isViewportSpace)
	local cam = Services.Workspace.CurrentCamera
	if not cam then return nil end
	if isViewportSpace then
		return cam:ViewportPointToRay(screenPos.X, screenPos.Y)
	else
		return cam:ScreenPointToRay(screenPos.X, screenPos.Y)
	end
end

local function DeletePartAt(screenPos, isViewportSpace)
	local ray = buildCameraRay(screenPos, isViewportSpace)
	if not ray then return end
	local result = raycastIgnoringDeleted(ray.Origin, ray.Direction * 1500)
	local part = result and result.Instance
	if part and part:IsA("BasePart") and not part:FindFirstAncestorOfClass("Accessory") then
		table.insert(Modules.deletedPartsMemory, {part = part, trans = part.Transparency, collide = part.CanCollide})
		part.Transparency = 1
		part.CanCollide = false
	end
end

local function isWalkableSurface(part)
	if not part or not part:IsA("BasePart") then return false end
	if not part.CanCollide or part.Transparency >= 0.95 then return false end
	if part:FindFirstAncestorOfClass("Humanoid") then return false end
	return true
end

local function hasClearanceAbove(surfacePos, halfHeight, params)
	local headCheckOrigin = surfacePos + Vector3.new(0, 0.3, 0)
	local headCheck = Services.Workspace:Raycast(headCheckOrigin, Vector3.new(0, (halfHeight * 2) + 2.2, 0), params)
	return headCheck == nil
end

local function pullPointInwardFromEdge(surfacePos, horizontalNormal, halfHeight, params)
	local inwardDir = Vector3.new(-horizontalNormal.X, 0, -horizontalNormal.Z)
	if inwardDir.Magnitude <= 0.05 then
		return surfacePos
	end
	inwardDir = inwardDir.Unit

	local probeOrigin = surfacePos + (inwardDir * 2.4) + Vector3.new(0, 2.5, 0)
	local downHit = Services.Workspace:Raycast(probeOrigin, Vector3.new(0, -5.2, 0), params)
	if downHit and downHit.Normal.Y >= 0.55 and isWalkableSurface(downHit.Instance) then
		if hasClearanceAbove(downHit.Position, halfHeight, params) then
			return downHit.Position
		end
	end

	return surfacePos
end

local function findRoofTopAbove(hitPos, hitNormal, halfHeight, filter)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = filter
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true

	local upHit = Services.Workspace:Raycast(hitPos + Vector3.new(0, 1.0, 0), Vector3.new(0, 50, 0), params)
	if upHit and upHit.Normal.Y >= 0.55 and isWalkableSurface(upHit.Instance) then
		local safeSurface = pullPointInwardFromEdge(upHit.Position, hitNormal, halfHeight, params)
		if hasClearanceAbove(safeSurface, halfHeight, params) then
			return safeSurface + Vector3.new(0, halfHeight + 0.08, 0)
		end
	end

	local edgeHit = Services.Workspace:Raycast(hitPos + Vector3.new(0, 6.0, 0), Vector3.new(0, -6.5, 0), params)
	if edgeHit and edgeHit.Normal.Y >= 0.55 and isWalkableSurface(edgeHit.Instance) then
		local safeSurface = pullPointInwardFromEdge(edgeHit.Position, hitNormal, halfHeight, params)
		if hasClearanceAbove(safeSurface, halfHeight, params) then
			return safeSurface + Vector3.new(0, halfHeight + 0.08, 0)
		end
	end

	return nil
end

local function TeleportAt(screenPos, isViewportSpace)
	local ray = buildCameraRay(screenPos, isViewportSpace)
	if not ray then return end
	local result = raycastIgnoringDeleted(ray.Origin, ray.Direction * 1500)
	if not result then return end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end

	local halfHeight = (hum and hum.RigType == Enum.HumanoidRigType.R6)
		and (2 + hrp.Size.Y * 0.5)
		or ((hum and hum.HipHeight or 2) + hrp.Size.Y * 0.5)

	local cam = Services.Workspace.CurrentCamera
	local filter = { LocalPlayer.Character, cam }
	for _, p in ipairs(Services.Players:GetPlayers()) do
		if p.Character then table.insert(filter, p.Character) end
	end
	for _, data in ipairs(Modules.deletedPartsMemory) do
		if data.part and data.part.Parent then table.insert(filter, data.part) end
	end

	local isCeilingFromBelow = (result.Normal.Y <= -0.35)
		or (result.Position.Y > hrp.Position.Y + 2.2 and result.Normal.Y < 0.35)

	if isCeilingFromBelow then
		local roofTopPos = findRoofTopAbove(result.Position, result.Normal, halfHeight, filter)
		if roofTopPos then
			Funcs.SafeTeleport(CFrame.new(roofTopPos) * hrp.CFrame.Rotation)
			return
		end
	end

	local isHorizontalWall = (math.abs(result.Normal.Y) < 0.35)
	if not isHorizontalWall then
		local edgeTopPos = findRoofTopAbove(result.Position, result.Normal, halfHeight, filter)
		if edgeTopPos then
			Funcs.SafeTeleport(CFrame.new(edgeTopPos) * hrp.CFrame.Rotation)
			return
		end
	else
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = filter
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.IgnoreWater = true

		local rimCheck = Services.Workspace:Raycast(result.Position + Vector3.new(0, 5.0, 0), Vector3.new(0, -5.2, 0), params)
		if rimCheck and rimCheck.Normal.Y >= 0.55 and isWalkableSurface(rimCheck.Instance) then
			local safeSurface = pullPointInwardFromEdge(rimCheck.Position, result.Normal, halfHeight, params)
			if hasClearanceAbove(safeSurface, halfHeight, params) then
				Funcs.SafeTeleport(CFrame.new(safeSurface + Vector3.new(0, halfHeight + 0.08, 0)) * hrp.CFrame.Rotation)
				return
			end
		end
	end

	local targetPos
	if result.Normal.Y >= 0.5 then
		targetPos = result.Position + Vector3.new(0, halfHeight + 0.05, 0)
	else
		targetPos = result.Position + (result.Normal * 1.6) + Vector3.new(0, halfHeight * 0.5, 0)
	end

	Funcs.SafeTeleport(CFrame.new(targetPos) * hrp.CFrame.Rotation)
end

local lastAirJumpTick = 0

local function triggerInfiniteJump()
	if Runtime.attachedPlayer then
		Funcs.detachPlayer(true)
		return
	end
	if not State.InfJump then return end

	local now = os.clock()
	if (now - lastAirJumpTick) < 0.14 then return end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then return end

	if hum.Sit then
		hum.Sit = false
	end

	local jumpPower = hum.UseJumpPower and (hum.JumpPower > 0 and hum.JumpPower or 50)
		or math.sqrt(2 * Services.Workspace.Gravity * (hum.JumpHeight > 0 and hum.JumpHeight or 7.2))

	lastAirJumpTick = now
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	local horizVel = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
	hrp.AssemblyLinearVelocity = horizVel + Vector3.new(0, jumpPower, 0)
end

HubMaid:GiveTask(Services.UserInputService.JumpRequest:Connect(function()
	if Runtime.hubUnloaded then return end
	if State.InfJump or Runtime.attachedPlayer then
		triggerInfiniteJump()
	end
end))

HubMaid:GiveTask(Services.UserInputService.InputBegan:Connect(function(input, gp)
	if Runtime.hubUnloaded then return end

	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Space then
		if Runtime.attachedPlayer and not gp then
			Funcs.detachPlayer(true)
			return
		end
		if State.InfJump then
			triggerInfiniteJump()
		end
	end

	if gp and input.UserInputType == Enum.UserInputType.Keyboard then return end
	if Runtime.listeningFor then return end

	local pressedName = nil
	if input.UserInputType == Enum.UserInputType.Keyboard then
		pressedName = input.KeyCode.Name
	elseif input.UserInputType == Enum.UserInputType.MouseButton4
		or input.UserInputType == Enum.UserInputType.MouseButton5
		or input.UserInputType == Enum.UserInputType.MouseButton3 then
		pressedName = input.UserInputType.Name
	end

	if pressedName then
		local binds = Config.Keybinds or {}
		if not isTouchDevice and binds.Teleport and binds.Teleport ~= "None" and pressedName == binds.Teleport then
			local mouseLoc = Services.UserInputService:GetMouseLocation()
			TeleportAt(mouseLoc, true)
			return
		end
		if binds.Invisicam  and binds.Invisicam  ~= "None" and pressedName == binds.Invisicam  then Funcs.setFeatureState("Invisicam",  not State.Invisicam)  return end
		if binds.Noclip     and binds.Noclip     ~= "None" and pressedName == binds.Noclip     then Funcs.setFeatureState("Noclip",     not State.Noclip)     return end
		if binds.AntiVoid   and binds.AntiVoid   ~= "None" and pressedName == binds.AntiVoid   then Funcs.setFeatureState("AntiVoid",   not State.AntiVoid)   return end
		if binds.AntiSeats  and binds.AntiSeats  ~= "None" and pressedName == binds.AntiSeats  then Funcs.setFeatureState("AntiSeats",  not State.AntiSeats)  return end
		if binds.Fly        and binds.Fly        ~= "None" and pressedName == binds.Fly        then Funcs.setFeatureState("Fly",        not State.Fly)        return end
		if binds.FreeCam    and binds.FreeCam    ~= "None" and pressedName == binds.FreeCam    then Funcs.setFeatureState("FreeCam",    not State.FreeCam)    return end
		if binds.Fullbright and binds.Fullbright ~= "None" and pressedName == binds.Fullbright then Funcs.setFeatureState("Fullbright", not State.Fullbright) return end
		if binds.NoFog      and binds.NoFog      ~= "None" and pressedName == binds.NoFog      then Funcs.setFeatureState("NoFog",      not State.NoFog)      return end
		if binds.XRay       and binds.XRay       ~= "None" and pressedName == binds.XRay       then Funcs.setFeatureState("FPXRay",     not State.FPXRay)     return end
		if binds.ESP        and binds.ESP        ~= "None" and pressedName == binds.ESP        then Funcs.setFeatureState("ESP",        not State.ESP)        return end
		if binds.InfJump    and binds.InfJump    ~= "None" and pressedName == binds.InfJump    then Funcs.setFeatureState("InfJump",    not State.InfJump)    return end
		if binds.Delete     and binds.Delete     ~= "None" and pressedName == binds.Delete     then Funcs.setFeatureState("DeleteMode", not State.DeleteMode) return end
		if binds.Restore    and binds.Restore    ~= "None" and pressedName == binds.Restore    then Funcs.RestoreMap() return end
	end

	if gp then return end
	if State.DeleteMode and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		DeletePartAt(input.Position, false)
	elseif isTouchDevice and State.TPS and input.UserInputType == Enum.UserInputType.Touch then
		TeleportAt(input.Position, false)
	end
end))

HubMaid:GiveTask(Services.Players.PlayerAdded:Connect(function(p)
	if Runtime.hubUnloaded then return end
	Funcs.createPlayerRow(p)
	Funcs.setupPlayerTracker(p)
	Funcs.rebuildXRayFilter()
	Funcs.checkPlayerAdmin(p)
	if State.ESP then task.defer(Funcs.refreshESPBillboards) end
end))

HubMaid:GiveTask(Services.Players.PlayerRemoving:Connect(function(p)
	if Runtime.hubUnloaded then return end
	if Runtime.attachedPlayer == p then Funcs.detachPlayer(false) end
	if Modules.playerCards[p] then Modules.playerCards[p].Row:Destroy(); Modules.playerCards[p] = nil end
	if Modules.espCharConns[p] then Stealth.Disconnect(Modules.espCharConns[p]); Modules.espCharConns[p] = nil end
	if Modules.muteCharConns[p] then Stealth.Disconnect(Modules.muteCharConns[p]); Modules.muteCharConns[p] = nil end
	Modules.mutedPlayers[p.UserId] = nil
	Modules.detectedAdmins[p.UserId] = nil
	Funcs.removeESPEntry(p)
	Funcs.rebuildXRayFilter()
	if Runtime.spectatingPlayer == p then Funcs.resetSpectate() end
end))

HubMaid:GiveTask(LocalPlayer.CharacterAdded:Connect(function(char)
	if Runtime.hubUnloaded then return end
	cleanupSitAnimation()
	Funcs.stopCustomAnimation()
	cleanupAttachGravity()
	Modules.attachOrigCollide = setmetatable({}, { __mode = "k" })
	Runtime.attachedPlayer = nil
	if Funcs.updateAttachVisuals then Funcs.updateAttachVisuals() end

	Funcs.bindCharacterDeathTracker(char)
	Funcs.cacheCharacterParts(char)
	Funcs.rebuildXRayFilter()
	if State.Fly then task.wait(0.2); Funcs.setFeatureState("Fly", true) end
	if State.FreeCam then task.wait(0.2); Funcs.setFeatureState("FreeCam", true) end
	if Runtime.spectatingPlayer then
		task.wait(0.2)
		local cam = Services.Workspace.CurrentCamera
		local rig = Funcs.getPlayerRig(Runtime.spectatingPlayer)
		local hum = rig and rig:FindFirstChildOfClass("Humanoid")
		if hum and cam then cam.CameraSubject = hum end
	end
	if State.ESP then task.defer(Funcs.refreshESPBillboards) end
end))

-- ==========================================
-- 🚀 INICIALIZACIÓN FINAL DEL HUB
-- ==========================================
UI.selectTab("Mov.")
Funcs.updatePlayersSubTabVisuals()
Funcs.updateMuteVisuals()
Funcs.updateAttachVisuals()
refreshAllQuickButtonVisibility()

if Config.FPSBooster then
	task.defer(function()
		Funcs.toggleFPSBooster(true)
	end)
end

if Config.AdminDetector then
	task.defer(function()
		Funcs.scanAllAdmins()
	end)
end

Runtime.isReady = true
UI.MiniBtn.Text = "XCS"
UI.MiniBtn.TextColor3 = THEME.Accent
UI.miniStroke.Color = THEME.Accent
