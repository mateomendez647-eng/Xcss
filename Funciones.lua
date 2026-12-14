-- ==========================================
-- 🎮 MÓDULO DE FUNCIONES CORE
-- ==========================================
function Funcs.rebuildXRayFilter()
	table.clear(Modules.xrayFilterList)
	local cam = Services.Workspace.CurrentCamera or Camera
	if cam then table.insert(Modules.xrayFilterList, cam) end
	if LocalPlayer.Character then
		table.insert(Modules.xrayFilterList, LocalPlayer.Character)
	end
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			table.insert(Modules.xrayFilterList, plr.Character)
		end
	end
	Modules.xrayRayParams.FilterDescendantsInstances = Modules.xrayFilterList
end

function Funcs.SafeTeleport(targetCFrame)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end

	if hum and hum.Sit and not Runtime.attachedPlayer then
		hum.Sit = false
	end

	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = targetCFrame

	task.spawn(function()
		Services.RunService.Heartbeat:Wait()
		local c = LocalPlayer.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = targetCFrame
		end
	end)
end

function Funcs.syncQuickBtnVisual(key, enabled)
	local btn = QuickButtons[key]
	local stroke = QuickButtonStrokes[key]
	if not btn then return end
	Services.TweenService:Create(btn, TWEEN_FAST, {
		BackgroundColor3 = enabled and THEME.BgCardOn or THEME.BgMain,
		TextColor3 = enabled and THEME.AccentGreen or THEME.TextMain
	}):Play()
	if stroke then
		Services.TweenService:Create(stroke, TWEEN_FAST, {
			Color = enabled and THEME.AccentGreen or THEME.Accent,
			Transparency = enabled and 0.15 or 0.45
		}):Play()
	end
end

function Funcs.setFeatureState(key, enabled, skipCallback)
	State[key] = enabled
	if ToggleUpdaters[key] then
		ToggleUpdaters[key](enabled, skipCallback)
	else
		Funcs.syncQuickBtnVisual(key, enabled)
	end
end

local DEFAULT_NEUTRAL_COLOR = BrickColor.new("Medium stone grey")

function Funcs.getPlayerRig(plr)
	if not plr then return nil end
	local char = plr.Character
	if char and char.Parent and char:FindFirstChildWhichIsA("BasePart", true) then
		return char
	end
	local candidateFolders = {
		Services.Workspace:FindFirstChild("Characters"),
		Services.Workspace:FindFirstChild("Players"),
		Services.Workspace:FindFirstChild("Entities"),
		Services.Workspace
	}
	for _, folder in ipairs(candidateFolders) do
		if folder then
			local m = folder:FindFirstChild(plr.Name)
			if m and m:IsA("Model") and m:FindFirstChildWhichIsA("BasePart", true) then
				return m
			end
		end
	end
	return char
end

local TEAM_ATTR_KEYS = {
	"Team", "team", "TeamName", "teamName", "Side", "side",
	"Faction", "faction", "Squad", "squad", "Role", "role",
	"Group", "group", "Band", "TeamId", "TeamID", "TeamColor",
	"Allegiance", "allegiance", "Clan", "clan", "Alignment", "alignment"
}

local TEAM_VAL_KEYWORDS = {
	"team", "side", "faction", "squad", "role", "group", "band", "color",
	"status", "allegiance", "clan", "alignment", "bando"
}

local function isTeamValueName(name)
	local low = string.lower(name or "")
	for _, kw in ipairs(TEAM_VAL_KEYWORDS) do
		if string.find(low, kw, 1, true) then
			return true
		end
	end
	return false
end

local function readValueBaseTag(container)
	if not container then return nil end
	local ok, tag = pcall(function()
		for _, child in ipairs(container:GetDescendants()) do
			if child:IsA("ValueBase") and isTeamValueName(child.Name) then
				local v = child.Value
				local s = tostring(v or "")
				if v ~= nil and s ~= "" and s ~= "None" and s ~= "Neutral" and s ~= "Spectator" then
					return "val:" .. string.lower(child.Name) .. ":" .. string.lower(s)
				end
			end
		end
		return nil
	end)
	return ok and tag or nil
end

local function getEntityTeamTag(plr, rig)
	if not plr then return nil end
	local ok, tag = pcall(function()
		for _, key in ipairs(TEAM_ATTR_KEYS) do
			local val = plr:GetAttribute(key)
			local sVal = tostring(val or "")
			if val ~= nil and sVal ~= "" and sVal ~= "None" and sVal ~= "Neutral" then
				return "attr:" .. string.lower(key) .. ":" .. string.lower(sVal)
			end
			if rig and typeof(rig) == "Instance" then
				local rVal = rig:GetAttribute(key)
				local sRVal = tostring(rVal or "")
				if rVal ~= nil and sRVal ~= "" and sRVal ~= "None" and sRVal ~= "Neutral" then
					return "attr:" .. string.lower(key) .. ":" .. string.lower(sRVal)
				end
			end
		end

		for attrName, attrVal in pairs(plr:GetAttributes()) do
			if isTeamValueName(attrName) then
				local sVal = tostring(attrVal or "")
				if attrVal ~= nil and sVal ~= "" and sVal ~= "None" and sVal ~= "Neutral" then
					return "dynattr:" .. string.lower(attrName) .. ":" .. string.lower(sVal)
				end
			end
		end
		if rig and typeof(rig) == "Instance" then
			for attrName, attrVal in pairs(rig:GetAttributes()) do
				if isTeamValueName(attrName) then
					local sVal = tostring(attrVal or "")
					if attrVal ~= nil and sVal ~= "" and sVal ~= "None" and sVal ~= "Neutral" then
						return "dynattr:" .. string.lower(attrName) .. ":" .. string.lower(sVal)
					end
				end
			end
		end

		local pValTag = readValueBaseTag(plr)
		if pValTag then return pValTag end

		local rValTag = readValueBaseTag(rig)
		if rValTag then return rValTag end

		if rig and typeof(rig) == "Instance" and rig.Parent and rig.Parent ~= Services.Workspace then
			local pName = string.lower(rig.Parent.Name)
			if pName ~= "characters" and pName ~= "players" and pName ~= "entities" and pName ~= "live" and pName ~= "living" then
				return "folder:" .. pName
			end
		end

		return nil
	end)
	return ok and tag or nil
end

local function classifyColorGreenOrRed(col3)
	if not col3 or typeof(col3) ~= "Color3" then return nil end
	local r, g, b = col3.R, col3.G, col3.B
	if g > 0.35 and g > (r + 0.14) and g > (b + 0.08) then
		return "green"
	end
	if r > 0.35 and r > (g + 0.14) and r > (b + 0.10) then
		return "red"
	end
	return nil
end

local function detectArmOrBandSide(rig)
	if not rig or typeof(rig) ~= "Instance" then return nil end
	local ok, side = pcall(function()
		for _, desc in ipairs(rig:GetDescendants()) do
			local low = string.lower(desc.Name)
			local isArmContext = string.find(low, "arm", 1, true)
				or string.find(low, "band", 1, true)
				or string.find(low, "sleeve", 1, true)
				or string.find(low, "team", 1, true)
				or string.find(low, "side", 1, true)
				or string.find(low, "mark", 1, true)
				or string.find(low, "tag", 1, true)

			if desc:IsA("BasePart") and desc.Transparency < 0.95 then
				local cType = classifyColorGreenOrRed(desc.Color)
				if cType and (isArmContext or desc.Material == Enum.Material.Neon) then
					return cType
				end
			elseif (desc:IsA("Decal") or desc:IsA("Texture")) and desc.Transparency < 0.95 then
				local cType = classifyColorGreenOrRed(desc.Color3)
				if cType then return cType end
			elseif desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
				if desc.Visible and desc.ImageTransparency < 0.9 then
					local cType = classifyColorGreenOrRed(desc.ImageColor3)
					if cType then return cType end
				end
			elseif desc:IsA("Frame") then
				if desc.Visible and desc.BackgroundTransparency < 0.9 then
					local cType = classifyColorGreenOrRed(desc.BackgroundColor3)
					if cType then return cType end
				end
			end
		end

		for _, desc in ipairs(rig:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Transparency < 0.95 then
				local low = string.lower(desc.Name)
				if string.find(low, "arm", 1, true) or string.find(low, "hand", 1, true) then
					local cType = classifyColorGreenOrRed(desc.Color)
					if cType then return cType end
				end
			end
		end

		return nil
	end)
	return ok and side or nil
end

local function getGameMarkerSignature(rig)
	if not rig or typeof(rig) ~= "Instance" then return nil end
	local okPgui, pGui = pcall(function()
		return LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end)
	if okPgui and pGui then
		local okScan, sig = pcall(function()
			for _, guiObj in ipairs(pGui:GetDescendants()) do
				if (guiObj:IsA("BillboardGui") or guiObj:IsA("Highlight")) and guiObj.Enabled then
					local adornee = guiObj.Adornee
					if adornee and typeof(adornee) == "Instance" and (adornee == rig or adornee:IsDescendantOf(rig)) then
						local lowName = string.lower(guiObj.Name)
						if string.find(lowName, "ally", 1, true)
							or string.find(lowName, "friend", 1, true)
							or string.find(lowName, "team", 1, true)
							or string.find(lowName, "mate", 1, true) then
							local img = guiObj:FindFirstChildWhichIsA("ImageLabel", true)
							if img and img.Visible then
								return "pgui_ally_img:" .. tostring(img.Image) .. ":" .. tostring(img.ImageColor3)
							end
							local frm = guiObj:FindFirstChildWhichIsA("Frame", true)
							if frm and frm.Visible and frm.BackgroundTransparency < 1 then
								return "pgui_ally_frm:" .. tostring(frm.BackgroundColor3)
							end
							return "pgui_ally:" .. lowName
						end
					end
				end
			end
			return nil
		end)
		if okScan and sig then return sig end
	end
	return nil
end

function Funcs.isPlayerTeammate(plr)
	if not plr or plr == LocalPlayer then return false end
	if Config.ESPIgnoreTeams == true then return false end

	local okNative, sameNative = pcall(function()
		if LocalPlayer.Team ~= nil and plr.Team ~= nil then
			return plr.Team == LocalPlayer.Team
		end
		if LocalPlayer.TeamColor and plr.TeamColor then
			if not LocalPlayer.Neutral and not plr.Neutral then
				return LocalPlayer.TeamColor == plr.TeamColor
			elseif LocalPlayer.TeamColor ~= DEFAULT_NEUTRAL_COLOR and plr.TeamColor ~= DEFAULT_NEUTRAL_COLOR then
				return LocalPlayer.TeamColor == plr.TeamColor
			end
		end
		return nil
	end)
	if okNative and sameNative ~= nil then
		return sameNative
	end

	local myRig = Funcs.getPlayerRig(LocalPlayer)
	local theirRig = Funcs.getPlayerRig(plr)

	local myTag = getEntityTeamTag(LocalPlayer, myRig)
	local theirTag = getEntityTeamTag(plr, theirRig)
	if myTag ~= nil and theirTag ~= nil then
		return myTag == theirTag
	end

	local mySide = detectArmOrBandSide(myRig)
	local theirSide = detectArmOrBandSide(theirRig)
	if theirSide ~= nil then
		if mySide ~= nil then
			return mySide == theirSide
		end
		return theirSide == "green"
	end

	local myMarker = getGameMarkerSignature(myRig)
	local theirMarker = getGameMarkerSignature(theirRig)
	if theirMarker ~= nil and myMarker ~= nil and theirMarker == myMarker then
		local allPlayers = Services.Players:GetPlayers()
		local sameMarkerCount = 0
		local totalOthers = 0
		for _, other in ipairs(allPlayers) do
			if other ~= LocalPlayer then
				totalOthers += 1
				local otherRig = Funcs.getPlayerRig(other)
				if getGameMarkerSignature(otherRig) == theirMarker then
					sameMarkerCount += 1
				end
			end
		end
		if totalOthers > 1 and sameMarkerCount < totalOthers then
			return true
		end
	end

	return false
end

function Funcs.shouldTrackPlayerESP(plr)
	if not State.ESP or not plr or plr == LocalPlayer then return false end
	if Config.ESPIgnoreTeams == true then return true end
	if Funcs.isPlayerTeammate(plr) then
		return Config.ESPTeammates == true
	else
		return Config.ESPEnemies ~= false
	end
end

function Funcs.applyHitboxToPlayer(plr)
	if not State.HitboxExpander or plr == LocalPlayer then return end
	if Funcs.isPlayerTeammate(plr) then return end
	local rig = Funcs.getPlayerRig(plr)
	local hrp = rig and (rig:FindFirstChild("HumanoidRootPart") or rig:FindFirstChild("Torso") or rig:FindFirstChild("UpperTorso"))
	if not hrp or not hrp:IsA("BasePart") then return end

	if not Modules.originalHitboxProps[hrp] then
		Modules.originalHitboxProps[hrp] = {
			Size = hrp.Size,
			Transparency = hrp.Transparency,
			Material = hrp.Material,
			Color = hrp.Color,
			CanCollide = hrp.CanCollide,
			Massless = hrp.Massless,
		}
	end

	local s = Config.HitboxSize or 8
	local targetSize = Vector3.new(s, s, s)
	local targetTrans = Config.HitboxTransparency or 0.70

	if hrp.Size ~= targetSize then hrp.Size = targetSize end
	if math.abs(hrp.Transparency - targetTrans) > 0.005 then hrp.Transparency = targetTrans end
	if hrp.Material ~= Enum.Material.Neon then hrp.Material = Enum.Material.Neon end
	if hrp.Color ~= THEME.Accent then hrp.Color = THEME.Accent end
	if hrp.CanCollide then hrp.CanCollide = false end
	if not hrp.Massless then hrp.Massless = true end
end

function Funcs.refreshAllHitboxes()
	if not State.HitboxExpander then return end
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			Funcs.applyHitboxToPlayer(plr)
		end
	end
end

function Funcs.restoreAllHitboxes()
	for hrp, orig in pairs(Modules.originalHitboxProps) do
		if hrp and hrp.Parent then
			pcall(function()
				hrp.Size = orig.Size
				hrp.Transparency = orig.Transparency
				hrp.Material = orig.Material
				hrp.Color = orig.Color
				hrp.CanCollide = orig.CanCollide
				hrp.Massless = orig.Massless
			end)
		end
	end
	Modules.originalHitboxProps = setmetatable({}, { __mode = "k" })
end

function Funcs.toggleHitboxExpander(state)
	State.HitboxExpander = state
	if state then
		Funcs.refreshAllHitboxes()
	else
		Funcs.restoreAllHitboxes()
	end
end

-- ==========================================
-- 🛡️ ANTI-VOID (SALVAVIDAS DE CAÍDA AL VACÍO)
-- ==========================================
function Funcs.toggleAntiVoid(state)
	State.AntiVoid = state
	Funcs.syncQuickBtnVisual("AntiVoid", state)

	if state then
		Stealth.Disconnect(Modules.antiVoidConn)
		Modules.antiVoidConn = Services.RunService.Heartbeat:Connect(function()
			if not State.AntiVoid or Runtime.hubUnloaded then return end
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not hrp or not hum or hum.Health <= 0 then return end

			local voidLimit = Services.Workspace.FallenPartsDestroyHeight
			if voidLimit ~= voidLimit then voidLimit = -500 end

			if hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > (voidLimit + 20) then
				Modules.lastSafeCFrame = hrp.CFrame
			end

			if hrp.Position.Y <= (voidLimit + 14) then
				if Modules.lastSafeCFrame then
					Funcs.SafeTeleport(Modules.lastSafeCFrame + Vector3.new(0, 3.5, 0))
				else
					local plat = Stealth.New("Part", Services.Workspace)
					plat.Size = Vector3.new(14, 1, 14)
					plat.Anchored = true
					plat.CanCollide = true
					plat.Material = Enum.Material.Neon
					plat.Color = THEME.Accent
					plat.Transparency = 0.45
					plat.CFrame = CFrame.new(hrp.Position.X, voidLimit + 35, hrp.Position.Z)
					Funcs.SafeTeleport(CFrame.new(hrp.Position.X, voidLimit + 39, hrp.Position.Z))
					task.delay(8, function()
						if plat and plat.Parent then plat:Destroy() end
					end)
				end
			end
		end)
	else
		Stealth.Disconnect(Modules.antiVoidConn)
		Modules.antiVoidConn = nil
	end
end

-- ==========================================
-- 🚫 ANTI-SILLAS DEL MAPA (SIN INTERFERIR CON HEAD)
-- ==========================================
local function disableMapSeat(obj)
	if obj and (obj:IsA("Seat") or obj:IsA("VehicleSeat")) then
		if Modules.savedSeats[obj] == nil then
			Modules.savedSeats[obj] = obj.Disabled
		end
		obj.Disabled = true
	end
end

function Funcs.toggleAntiSeats(state)
	State.AntiSeats = state
	Funcs.syncQuickBtnVisual("AntiSeats", state)

	if state then
		for _, obj in ipairs(Services.Workspace:GetDescendants()) do
			disableMapSeat(obj)
		end

		Stealth.Disconnect(Modules.antiSeatsAddedConn)
		Modules.antiSeatsAddedConn = Services.Workspace.DescendantAdded:Connect(function(obj)
			if State.AntiSeats and not Runtime.hubUnloaded then
				disableMapSeat(obj)
			end
		end)

		Stealth.Disconnect(Modules.antiSeatsConn)
		Modules.antiSeatsConn = Services.RunService.Stepped:Connect(function()
			if not State.AntiSeats or Runtime.hubUnloaded then return end
			if Runtime.attachedPlayer then return end
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and (hum.Sit or hum.SeatPart ~= nil) then
				hum.Sit = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	else
		Stealth.Disconnect(Modules.antiSeatsConn)
		Modules.antiSeatsConn = nil
		Stealth.Disconnect(Modules.antiSeatsAddedConn)
		Modules.antiSeatsAddedConn = nil

		for seat, origDisabled in pairs(Modules.savedSeats) do
			if seat and seat.Parent then
				pcall(function() seat.Disabled = origDisabled end)
			end
		end
		Modules.savedSeats = setmetatable({}, { __mode = "k" })
	end
end

-- ==========================================
-- 💀 REGISTRO DE MUERTE Y RETORNO INSTANTÁNEO
-- ==========================================
function Funcs.bindCharacterDeathTracker(char)
	Stealth.Disconnect(Modules.deathTrackConn)
	Modules.deathTrackConn = nil
	if not char then return end

	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end

	Modules.deathTrackConn = hum.Died:Connect(function()
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			Modules.lastDeathCFrame = hrp.CFrame
		end
		if Runtime.attachedPlayer and Funcs.detachPlayer then
			Funcs.detachPlayer(false)
		end
	end)
end

if LocalPlayer.Character then
	Funcs.bindCharacterDeathTracker(LocalPlayer.Character)
end

function Funcs.returnToDeathLocation(btn)
	if not Modules.lastDeathCFrame then
		if btn then
			local orig = btn.Text
			btn.Text = "⚠️ Aún no has muerto"
			task.delay(1.4, function()
				if btn and btn.Parent then btn.Text = orig end
			end)
		end
		return
	end
	Funcs.SafeTeleport(Modules.lastDeathCFrame + Vector3.new(0, 2.5, 0))
end

-- ==========================================
-- 🎭 REPRODUCTOR DE ANIMACIONES PROPIAS + HEAD SIT SIN TEMBLOR
-- ==========================================
local DEFAULT_LOCOMOTION_NAMES = {
	idle = true, animation1 = true, animation2 = true,
	walk = true, run = true, jump = true,
	fall = true, swim = true, swimidle = true,
	climb = true, sit = true, toolnone = true,
	toolslash = true, toollunge = true
}

local function hasExternalAnimationPlaying(animator)
	if not animator then return false end
	if Modules.customAnimTrack and Modules.customAnimTrack.IsPlaying then
		return true
	end
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		if track ~= Modules.sitAnimTrack and track.IsPlaying then
			local lowerName = string.lower(track.Name or "")
			if not DEFAULT_LOCOMOTION_NAMES[lowerName] then
				return true
			end
		end
	end
	return false
end

local function cleanupSitAnimation()
	if Modules.sitAnimTrack then
		pcall(function() Modules.sitAnimTrack:Stop(0.1) end)
		Modules.sitAnimTrack = nil
	end
	if Modules.sitAnimInstance then
		pcall(function() Modules.sitAnimInstance:Destroy() end)
		Modules.sitAnimInstance = nil
	end
end

function Funcs.stopCustomAnimation()
	if Modules.customAnimTrack then
		pcall(function() Modules.customAnimTrack:Stop(0.15) end)
		Modules.customAnimTrack = nil
	end
	if Modules.customAnimInstance then
		pcall(function() Modules.customAnimInstance:Destroy() end)
		Modules.customAnimInstance = nil
	end
end

function Funcs.playCustomAnimation(rawId, speed)
	local digits = string.match(tostring(rawId or ""), "%d+")
	if not digits or digits == "" then return false end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end

	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end

	Funcs.stopCustomAnimation()
	cleanupSitAnimation()
	if hum.Sit then hum.Sit = false end

	local animInst = Instance.new("Animation")
	animInst.AnimationId = "rbxassetid://" .. digits
	Modules.customAnimInstance = animInst

	local ok, track = pcall(function()
		return animator:LoadAnimation(animInst)
	end)

	if ok and track then
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play(0.15)
		track:AdjustSpeed(speed or Modules.customAnimSpeed or 1.0)
		Modules.customAnimTrack = track
		return true
	end

	cleanupSitAnimation()
	Funcs.stopCustomAnimation()
	return false
end

local function cleanupAttachGravity()
	if Modules.attachGravityForce then
		pcall(function() Modules.attachGravityForce:Destroy() end)
		Modules.attachGravityForce = nil
	end
	if Modules.attachGravityAtt then
		pcall(function() Modules.attachGravityAtt:Destroy() end)
		Modules.attachGravityAtt = nil
	end
end

local function setupAttachAntiGravity(char, hrp)
	cleanupAttachGravity()
	if not char or not hrp then return end

	local totalMass = 0
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			totalMass += part:GetMass()
		end
	end

	local att = Stealth.New("Attachment", hrp)
	local vf = Stealth.New("VectorForce", hrp)
	vf.Attachment0 = att
	vf.RelativeTo = Enum.ActuatorRelativeTo.World
	vf.ApplyAtCenterOfMass = true
	vf.Force = Vector3.new(0, totalMass * Services.Workspace.Gravity, 0)

	Modules.attachGravityAtt = att
	Modules.attachGravityForce = vf
end

local function setLocalAttachCollision(disableCollide)
	local char = LocalPlayer.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if disableCollide then
				if Modules.attachOrigCollide[part] == nil then
					Modules.attachOrigCollide[part] = part.CanCollide
				end
				part.CanCollide = false
			elseif Modules.attachOrigCollide[part] ~= nil then
				part.CanCollide = Modules.attachOrigCollide[part]
			end
		end
	end
	if not disableCollide then
		Modules.attachOrigCollide = setmetatable({}, { __mode = "k" })
	end
end

local function getSitAnimationId(char, hum)
	if char then
		local animate = char:FindFirstChild("Animate")
		if animate then
			local sitFolder = animate:FindFirstChild("sit")
			if sitFolder then
				local animObj = sitFolder:FindFirstChildOfClass("Animation")
				if animObj and animObj.AnimationId ~= "" then
					return animObj.AnimationId
				end
			end
		end
	end
	if hum and hum.RigType == Enum.HumanoidRigType.R6 then
		return "rbxassetid://178130996"
	end
	return "rbxassetid://2506281703"
end

local function ensureSitAnimationPlaying(char, hum)
	if not char or not hum then return end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end

	if not Runtime.headPoseEnabled or hasExternalAnimationPlaying(animator) then
		cleanupSitAnimation()
		return
	end

	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		if track ~= Modules.sitAnimTrack then
			local n = string.lower(track.Name or "")
			if n == "fall" or n == "jump" or n == "swim" or n == "swimidle" then
				track:Stop(0)
			end
		end
	end

	if not Modules.sitAnimTrack then
		local animInst = Instance.new("Animation")
		animInst.AnimationId = getSitAnimationId(char, hum)
		Modules.sitAnimInstance = animInst

		local ok, track = pcall(function()
			return animator:LoadAnimation(animInst)
		end)
		if ok and track then
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = true
			track:Play(0.15)
			Modules.sitAnimTrack = track
		end
	elseif not Modules.sitAnimTrack.IsPlaying then
		pcall(function()
			Modules.sitAnimTrack:Play(0.1)
		end)
	end
end

function Funcs.detachPlayer(withJumpHop)
	Runtime.attachedPlayer = nil
	Stealth.Disconnect(Modules.attachSteppedConn)
	Modules.attachSteppedConn = nil
	Stealth.Disconnect(Modules.attachHeartbeatConn)
	Modules.attachHeartbeatConn = nil
	Stealth.Disconnect(Modules.attachRenderConn)
	Modules.attachRenderConn = nil

	cleanupAttachGravity()
	cleanupSitAnimation()
	setLocalAttachCollision(false)

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health > 0 then
		hum.PlatformStand = false
		hum.Sit = false
		hum:ChangeState(withJumpHop and Enum.HumanoidStateType.Jumping or Enum.HumanoidStateType.GettingUp)
	end
	if hrp and hum and hum.Health > 0 then
		local jumpBoost = withJumpHop and math.max(35, hum.JumpPower or 50) or 0
		hrp.AssemblyLinearVelocity = Vector3.new(0, jumpBoost, 0)
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = hrp.CFrame + Vector3.new(0, 1.5, 0)
	end
	if Funcs.updateAttachVisuals then Funcs.updateAttachVisuals() end
end

function Funcs.attachToPlayer(targetPlayer)
	if not targetPlayer or targetPlayer == LocalPlayer or Runtime.attachedPlayer == targetPlayer then
		Funcs.detachPlayer(false)
		return
	end

	if State.Fly then Funcs.setFeatureState("Fly", false) end
	if State.FreeCam then Funcs.setFeatureState("FreeCam", false) end

	Runtime.attachedPlayer = targetPlayer
	Stealth.Disconnect(Modules.attachSteppedConn)
	Modules.attachSteppedConn = nil
	Stealth.Disconnect(Modules.attachHeartbeatConn)
	Modules.attachHeartbeatConn = nil
	Stealth.Disconnect(Modules.attachRenderConn)
	Modules.attachRenderConn = nil
	cleanupAttachGravity()
	cleanupSitAnimation()

	local orbitAngle = 0
	local lastCharRef = nil

	local function syncHeadTransform(dt)
		if not Runtime.attachedPlayer or Runtime.hubUnloaded then
			Funcs.detachPlayer(false)
			return
		end

		local myChar = LocalPlayer.Character
		local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")

		if not myChar or not myHrp or not myHum or myHum.Health <= 0 then
			Funcs.detachPlayer(false)
			return
		end

		local targetRig = Funcs.getPlayerRig(Runtime.attachedPlayer)
		if not targetRig then return end

		local targetRoot = targetRig:FindFirstChild("HumanoidRootPart")
			or targetRig:FindFirstChild("UpperTorso")
			or targetRig:FindFirstChild("Torso")
			or targetRig:FindFirstChildWhichIsA("BasePart", true)
		local targetHead = targetRig:FindFirstChild("Head") or targetRoot
		if not targetRoot or not targetHead then return end

		if myChar ~= lastCharRef then
			lastCharRef = myChar
			cleanupSitAnimation()
			setLocalAttachCollision(true)
			setupAttachAntiGravity(myChar, myHrp)
		end

		if not myHum.PlatformStand then
			myHum.PlatformStand = true
		end
		if myHum.Sit then
			myHum.Sit = false
		end

		local animator = myHum:FindFirstChildOfClass("Animator")
		local playingEmote = hasExternalAnimationPlaying(animator)
		ensureSitAnimationPlaying(myChar, myHum)

		local baseHeightOffset = (Runtime.headPoseEnabled and not playingEmote) and 0.16 or 0.40
		local headTopY = targetHead.Position.Y + (targetHead.Size.Y * 0.5)
		local targetY = headTopY + (myHrp.Size.Y * 0.5) + baseHeightOffset

		local finalCFrame
		if Runtime.attachOrbitMode then
			orbitAngle = (orbitAngle + (dt or 0.016) * 3.8) % (math.pi * 2)
			local radius = 3.0
			local ox = math.cos(orbitAngle) * radius
			local oz = math.sin(orbitAngle) * radius
			local orbitPos = Vector3.new(targetHead.Position.X + ox, targetY + 0.45, targetHead.Position.Z + oz)
			local lookAtPos = Vector3.new(targetHead.Position.X, orbitPos.Y, targetHead.Position.Z)
			finalCFrame = CFrame.lookAt(orbitPos, lookAtPos)
		else
			local _, rootYaw, _ = targetRoot.CFrame:ToEulerAnglesYXZ()
			local anchorPos = Vector3.new(targetHead.Position.X, targetY, targetHead.Position.Z)
			finalCFrame = (CFrame.new(anchorPos) * CFrame.Angles(0, rootYaw, 0)) * CFrame.new(0, 0, 0.10)
		end

		myHrp.AssemblyLinearVelocity = Vector3.zero
		myHrp.AssemblyAngularVelocity = Vector3.zero
		myHrp.CFrame = finalCFrame
	end

	Modules.attachSteppedConn = Services.RunService.Stepped:Connect(function(_, dt)
		syncHeadTransform(dt)
	end)
	Modules.attachHeartbeatConn = Services.RunService.Heartbeat:Connect(function()
		syncHeadTransform(0)
	end)
	Modules.attachRenderConn = Services.RunService.RenderStepped:Connect(function()
		syncHeadTransform(0)
	end)

	if Funcs.updateAttachVisuals then Funcs.updateAttachVisuals() end
end

local function makePromptInstant(prompt)
	if not prompt or not prompt:IsA("ProximityPrompt") then return end
	if Modules.originalPromptDurations[prompt] == nil then
		Modules.originalPromptDurations[prompt] = prompt.HoldDuration
	end
	prompt.HoldDuration = 0
end

function Funcs.toggleInstantInteract(state)
	State.InstantInteract = state
	Funcs.syncQuickBtnVisual("InstantInteract", state)

	if state then
		for _, obj in ipairs(Services.Workspace:GetDescendants()) do
			if obj:IsA("ProximityPrompt") then
				makePromptInstant(obj)
			end
		end

		Stealth.Disconnect(Modules.instantPromptShownConn)
		Modules.instantPromptShownConn = Services.ProximityPromptService.PromptShown:Connect(function(prompt)
			if State.InstantInteract then makePromptInstant(prompt) end
		end)

		Stealth.Disconnect(Modules.instantPromptAddedConn)
		Modules.instantPromptAddedConn = Services.Workspace.DescendantAdded:Connect(function(obj)
			if State.InstantInteract and obj:IsA("ProximityPrompt") then
				makePromptInstant(obj)
			end
		end)
	else
		Stealth.Disconnect(Modules.instantPromptShownConn)
		Modules.instantPromptShownConn = nil
		Stealth.Disconnect(Modules.instantPromptAddedConn)
		Modules.instantPromptAddedConn = nil

		for prompt, origDuration in pairs(Modules.originalPromptDurations) do
			if prompt and prompt.Parent then
				pcall(function() prompt.HoldDuration = origDuration end)
			end
		end
		Modules.originalPromptDurations = setmetatable({}, { __mode = "k" })
	end
end

-- ==========================================
-- 👁️ INVISICAM CON RESTAURACIÓN DE ZOOM ORIGINAL
-- ==========================================
function Funcs.toggleInvisicam(state)
	State.Invisicam = state
	Funcs.syncQuickBtnVisual("Invisicam", state)
	if state then
		if not Modules.savedInvisicam then
			pcall(function()
				Modules.savedInvisicam = {
					OcclusionMode = LocalPlayer.DevCameraOcclusionMode,
					MaxZoom = LocalPlayer.CameraMaxZoomDistance,
					MinZoom = LocalPlayer.CameraMinZoomDistance,
				}
			end)
		end
		pcall(function()
			LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
			LocalPlayer.CameraMaxZoomDistance = 400
			LocalPlayer.CameraMinZoomDistance = 0.5
		end)
		Stealth.Disconnect(Modules.invisicamConn)
		Modules.invisicamConn = Services.RunService.RenderStepped:Connect(function()
			if not State.Invisicam then return end
			pcall(function()
				if LocalPlayer.CameraMaxZoomDistance < 400 then
					LocalPlayer.CameraMaxZoomDistance = 400
				end
				if LocalPlayer.DevCameraOcclusionMode ~= Enum.DevCameraOcclusionMode.Invisicam then
					LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
				end
			end)
		end)
	else
		Stealth.Disconnect(Modules.invisicamConn)
		Modules.invisicamConn = nil
		local saved = Modules.savedInvisicam
		Modules.savedInvisicam = nil
		pcall(function()
			if saved then
				LocalPlayer.DevCameraOcclusionMode = saved.OcclusionMode
				LocalPlayer.CameraMaxZoomDistance = saved.MaxZoom
				LocalPlayer.CameraMinZoomDistance = saved.MinZoom
			else
				LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
			end
		end)
	end
end

function Funcs.toggleThirdPerson(state)
	State.ThirdPerson = state
	Funcs.syncQuickBtnVisual("ThirdPerson", state)
	if state then
		pcall(function()
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
			LocalPlayer.DevComputerCameraMode = Enum.CameraMode.Classic
			LocalPlayer.DevTouchCameraMode = Enum.CameraMode.Classic
		end)
		Stealth.Disconnect(Modules.thirdPersonConn)
		Modules.thirdPersonConn = Services.RunService.RenderStepped:Connect(function()
			if not State.ThirdPerson then return end
			pcall(function()
				if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
					LocalPlayer.CameraMode = Enum.CameraMode.Classic
				end
			end)
		end)
	else
		Stealth.Disconnect(Modules.thirdPersonConn)
		Modules.thirdPersonConn = nil
	end
end

-- ==========================================
-- 🎯 SISTEMA ESP (ÍTEMS SIN TEXTO + BANDOS VERDE/ROJO + NPCS DINÁMICOS AL AVANZAR)
-- ==========================================
local ENEMY_OUTLINE = Color3.fromRGB(255, 45, 85)
local TEAM_OUTLINE  = Color3.fromRGB(0, 255, 115)
local NPC_OUTLINE   = Color3.fromRGB(255, 185, 40)
local OBJ_OUTLINE   = Color3.fromRGB(0, 210, 255)

local function shouldShowESPBillboard(modeTag)
	if modeTag == "Object" then return false end
	return State.ESP
		and (Config.ESPInfo == true)
		and (Config.ESPName == true or Config.ESPHealth == true or Config.ESPDistance == true)
end

local function getHealthHex(hum)
	if not hum or hum.MaxHealth <= 0 then return "#00DC78" end
	local pct = hum.Health / hum.MaxHealth
	if pct > 0.6 then return "#00DC78"
	elseif pct > 0.3 then return "#F0961E"
	else return "#EB4155" end
end

local function buildESPString(displayName, hum, dist, modeTag)
	if modeTag == "Object" then return "" end
	local parts = {}
	if Config.ESPName == true then
		local safeName = string.gsub(tostring(displayName), "[<>&]", "")
		local nameColor = (modeTag == "Team") and "#00FF73" or ((modeTag == "NPC") and "#FFD166" or "#F0F5FF")
		table.insert(parts, string.format('<font color="%s">%s</font>', nameColor, safeName))
	end
	if Config.ESPHealth == true then
		local hp = hum and math.max(0, math.floor(hum.Health + 0.5)) or 0
		table.insert(parts, string.format('<font color="%s">%d HP</font>', getHealthHex(hum), hp))
	end
	if Config.ESPDistance == true then
		local dText = dist and (dist .. "m") or "--m"
		table.insert(parts, string.format('<font color="#91A0B9">%s</font>', dText))
	end
	return table.concat(parts, ' <font color="#5A6982">•</font> ')
end

function Funcs.removeESPEntry(key)
	local entry = Modules.espEntries[key]
	if not entry then return end
	if entry.Highlight and entry.Highlight.Parent then pcall(function() entry.Highlight:Destroy() end) end
	if entry.InfoGui and entry.InfoGui.Parent then pcall(function() entry.InfoGui:Destroy() end) end
	if entry.BodyGui and entry.BodyGui.Parent then pcall(function() entry.BodyGui:Destroy() end) end
	Modules.espEntries[key] = nil
end

local function getRigParts(rig)
	if not rig then return nil, nil end
	if rig:IsA("BasePart") then return rig, rig end
	local torso = rig:FindFirstChild("UpperTorso")
		or rig:FindFirstChild("Torso")
		or rig:FindFirstChild("HumanoidRootPart")
		or rig.PrimaryPart
		or rig:FindFirstChildWhichIsA("BasePart", true)
	local head = rig:FindFirstChild("Head") or torso
	return head, torso
end

local espVisFilter = {}
local espVisParams = RaycastParams.new()
espVisParams.FilterType = Enum.RaycastFilterType.Exclude
espVisParams.IgnoreWater = true

local function isPartVisibleFromCamera(camPos, targetPart, targetRig)
	if not targetPart then return false end
	table.clear(espVisFilter)
	local cam = Services.Workspace.CurrentCamera
	if cam then table.insert(espVisFilter, cam) end
	if LocalPlayer.Character then table.insert(espVisFilter, LocalPlayer.Character) end
	if targetRig then table.insert(espVisFilter, targetRig) end
	espVisParams.FilterDescendantsInstances = espVisFilter

	local origin = camPos
	local goal = targetPart.Position
	for _ = 1, 5 do
		local dir = goal - origin
		if dir.Magnitude <= 0.5 then return true end

		local result = Services.Workspace:Raycast(origin, dir, espVisParams)
		if not result then return true end

		local hit = result.Instance
		if hit and hit:IsA("BasePart") and (not hit.CanCollide or hit.Transparency >= 0.85) then
			table.insert(espVisFilter, hit)
			espVisParams.FilterDescendantsInstances = espVisFilter
			origin = result.Position + dir.Unit * 0.05
		else
			return false
		end
	end
	return false
end

local function isRigVisible(rig, headPart, torsoPart)
	local cam = Services.Workspace.CurrentCamera
	if not cam then return false end
	local camPos = cam.CFrame.Position
	if headPart and isPartVisibleFromCamera(camPos, headPart, rig) then
		return true
	end
	if torsoPart and torsoPart ~= headPart and isPartVisibleFromCamera(camPos, torsoPart, rig) then
		return true
	end
	return false
end

function Funcs.applyESPToRig(key, displayName, rig, modeTag)
	local myRig = Funcs.getPlayerRig(LocalPlayer)
	if not State.ESP or not rig or not rig.Parent or key == LocalPlayer or rig == myRig then
		Funcs.removeESPEntry(key)
		return
	end

	local headPart, torsoPart = getRigParts(rig)
	if not torsoPart then
		Funcs.removeESPEntry(key)
		return
	end

	Funcs.removeESPEntry(key)

	local isObj = (modeTag == "Object")
	local isVisibleMode = (Config.ESPMode == "Visible")
	local canSee = isObj or (not isVisibleMode) or isRigVisible(rig, headPart, torsoPart)
	local borderCol = (modeTag == "Team") and TEAM_OUTLINE or ((modeTag == "NPC") and NPC_OUTLINE or (isObj and OBJ_OUTLINE or ENEMY_OUTLINE))

	local hl = Stealth.New("Highlight", UI.ScreenGui)
	hl.Adornee = rig
	hl.FillColor = borderCol
	hl.OutlineColor = borderCol
	hl.FillTransparency = 1
	hl.OutlineTransparency = 0
	hl.DepthMode = (not isObj and isVisibleMode) and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
	hl.Enabled = canSee

	local bodyGui = nil
	local boxFrame = nil
	local boxStroke = nil
	if not isObj then
		bodyGui = Stealth.New("BillboardGui", UI.ScreenGui)
		bodyGui.Adornee = torsoPart
		bodyGui.AlwaysOnTop = not isVisibleMode
		bodyGui.Size = UDim2.new(0, 14, 0, 14)
		bodyGui.MaxDistance = 3500
		bodyGui.Enabled = canSee and (Config.ESPBodyMarker == true)

		boxFrame = Stealth.New("Frame", bodyGui)
		boxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		boxFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		boxFrame.Size = UDim2.new(0, 10, 0, 10)
		boxFrame.BackgroundColor3 = borderCol
		boxFrame.BackgroundTransparency = 0.75
		boxFrame.BorderSizePixel = 0
		Stealth.New("UICorner", boxFrame).CornerRadius = UDim.new(0, 3)

		boxStroke = Stealth.New("UIStroke", boxFrame)
		boxStroke.Color = borderCol
		boxStroke.Thickness = 1.4
		boxStroke.Transparency = 0
	end

	local infoGui = nil
	local pillStroke = nil
	local lbl = nil
	if not isObj then
		infoGui = Stealth.New("BillboardGui", UI.ScreenGui)
		infoGui.Adornee = headPart
		infoGui.AlwaysOnTop = not isVisibleMode
		infoGui.Size = UDim2.new(0, 220, 0, 22)
		infoGui.StudsOffset = (headPart.Name == "Head") and Vector3.new(0, 2.1, 0) or Vector3.new(0, 3.2, 0)
		infoGui.MaxDistance = 3500
		infoGui.Enabled = canSee and shouldShowESPBillboard(modeTag)

		local pill = Stealth.New("Frame", infoGui)
		pill.AnchorPoint = Vector2.new(0.5, 0.5)
		pill.Position = UDim2.new(0.5, 0, 0.5, 0)
		pill.Size = UDim2.new(0, 0, 0, 18)
		pill.AutomaticSize = Enum.AutomaticSize.X
		pill.BackgroundColor3 = Color3.fromRGB(13, 17, 26)
		pill.BackgroundTransparency = 0.35
		pill.BorderSizePixel = 0
		Stealth.New("UICorner", pill).CornerRadius = UDim.new(1, 0)

		pillStroke = Stealth.New("UIStroke", pill)
		pillStroke.Color = borderCol
		pillStroke.Transparency = 0.25
		pillStroke.Thickness = 1

		local pad = Stealth.New("UIPadding", pill)
		pad.PaddingLeft = UDim.new(0, 7)
		pad.PaddingRight = UDim.new(0, 7)

		lbl = Stealth.New("TextLabel", pill)
		lbl.Size = UDim2.new(0, 0, 1, 0)
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.BackgroundTransparency = 1
		lbl.RichText = true
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10
		lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
		lbl.TextStrokeTransparency = 0.65

		local hum = rig:FindFirstChildOfClass("Humanoid")
		local _, myTorso = getRigParts(myRig)
		local dist = (myTorso and torsoPart) and math.floor((myTorso.Position - torsoPart.Position).Magnitude) or nil
		lbl.Text = buildESPString(displayName, hum, dist, modeTag)
	end

	Modules.espEntries[key] = {
		Rig = rig,
		Highlight = hl,
		BodyGui = bodyGui,
		BoxFrame = boxFrame,
		BoxStroke = boxStroke,
		InfoGui = infoGui,
		Label = lbl,
		Stroke = pillStroke,
	}
end

local NPC_FOLDER_KEYWORDS = {
	"npc", "npcs", "enemy", "enemies", "mob", "mobs",
	"monster", "monsters", "zombie", "zombies", "bot", "bots", "hostile", "entities", "entity"
}

local function isInNPCFolder(model)
	local curr = model and model.Parent
	while curr and curr ~= Services.Workspace do
		if curr:IsA("Folder") or curr:IsA("Model") then
			local low = string.lower(curr.Name)
			for _, kw in ipairs(NPC_FOLDER_KEYWORDS) do
				if low == kw or string.find(low, kw, 1, true) then
					return true
				end
			end
		end
		curr = curr.Parent
	end
	return false
end

local function isValidNPCModel(model)
	if not model or not model.Parent or not model:IsA("Model") then return false end
	if model == Services.Workspace or model:IsA("Workspace") then return false end
	if Services.Players:GetPlayerFromCharacter(model) then return false end
	if not model:FindFirstChildWhichIsA("BasePart", true) then return false end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		if hum.MaxHealth > 0 and hum.Health <= 0 then
			return false
		end
		return true
	end

	return isInNPCFolder(model)
end

function Funcs.rescanAllNPCs()
	for _, desc in ipairs(Services.Workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
			local model = desc.Parent
			if not Services.Players:GetPlayerFromCharacter(model) then
				Modules.npcCache[model] = desc
			end
		elseif desc:IsA("Model") and isInNPCFolder(desc) and not Services.Players:GetPlayerFromCharacter(desc) then
			if desc:FindFirstChildWhichIsA("BasePart", true) then
				Modules.npcCache[desc] = desc:FindFirstChildOfClass("Humanoid") or Modules.npcCache[desc] or true
			end
		end
	end
	Modules.lastNPCFullScan = os.clock()
end

local function ensureNPCCache()
	if not Modules.npcScanInitialized then
		Modules.npcScanInitialized = true

		HubMaid:GiveTask(Services.Workspace.DescendantAdded:Connect(function(obj)
			if Runtime.hubUnloaded then return end
			if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
				local model = obj.Parent
				if not Services.Players:GetPlayerFromCharacter(model) then
					Modules.npcCache[model] = obj
				end
			elseif obj:IsA("Model") then
				task.defer(function()
					if isValidNPCModel(obj) then
						Modules.npcCache[obj] = obj:FindFirstChildOfClass("Humanoid") or true
					end
				end)
				task.delay(0.35, function()
					if obj and obj.Parent and isValidNPCModel(obj) then
						Modules.npcCache[obj] = obj:FindFirstChildOfClass("Humanoid") or Modules.npcCache[obj] or true
					end
				end)
			end
		end))

		HubMaid:GiveTask(Services.Workspace.DescendantRemoving:Connect(function(obj)
			if Modules.npcCache[obj] then
				Modules.npcCache[obj] = nil
			elseif obj:IsA("Humanoid") and obj.Parent and Modules.npcCache[obj.Parent] then
				Modules.npcCache[obj.Parent] = nil
			end
		end))
	end

	if (os.clock() - Modules.lastNPCFullScan) >= 0.9 then
		Funcs.rescanAllNPCs()
	end
end

local function getCachedNPCModels()
	local npcs = {}
	if Config.ESPNPCs ~= true then return npcs end
	ensureNPCCache()

	local playerRigs = {}
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		local r = Funcs.getPlayerRig(plr)
		if r then playerRigs[r] = true end
	end

	for model, cachedVal in pairs(Modules.npcCache) do
		if not playerRigs[model] and isValidNPCModel(model) then
			local hum = (typeof(cachedVal) == "Instance" and cachedVal:IsA("Humanoid")) and cachedVal or model:FindFirstChildOfClass("Humanoid")
			if hum then
				Modules.npcCache[model] = hum
				if hum.MaxHealth <= 0 or hum.Health > 0 then
					table.insert(npcs, model)
				else
					Modules.npcCache[model] = nil
				end
			else
				table.insert(npcs, model)
			end
		else
			Modules.npcCache[model] = nil
		end
	end
	return npcs
end

local LOOT_FOLDER_KEYWORDS = {
	"item", "loot", "drop", "collect", "pickup",
	"treasure", "artifact", "relic", "scrap", "ore", "chest", "dig", "node", "resource"
}

local function isLootContainer(inst)
	local current = inst and inst.Parent
	while current and current ~= Services.Workspace do
		if current:IsA("Folder") or current:IsA("Model") then
			local low = string.lower(current.Name)
			for _, kw in ipairs(LOOT_FOLDER_KEYWORDS) do
				if string.find(low, kw, 1, true) then
					return true
				end
			end
		end
		current = current.Parent
	end
	return false
end

local function resolveRootTarget(obj)
	local target = obj
	if target:IsA("ProximityPrompt") or target:IsA("ClickDetector") or target:IsA("TouchTransmitter") then
		target = target.Parent
	end
	if target and target:IsA("Attachment") then
		target = target.Parent
	end
	if not target or not target:IsA("Instance") then return nil end

	local model = target:IsA("Model") and target or target:FindFirstAncestorOfClass("Model")
	if model and model ~= Services.Workspace and not model:IsA("Workspace") then
		if Services.Players:GetPlayerFromCharacter(model) then
			return nil
		end
		if #model:GetChildren() <= 35 then
			return model
		end
	end

	if target:IsA("BasePart") then
		local ownerChar = target:FindFirstAncestorOfClass("Model")
		if ownerChar and Services.Players:GetPlayerFromCharacter(ownerChar) then
			return nil
		end
		return target
	end
	return nil
end

local function registerInteractiveCandidate(obj)
	if not obj or not obj.Parent then return end
	if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") or obj:IsA("Tool") then
		Modules.interactiveCache[obj] = true
	elseif obj:IsA("TouchTransmitter") and isLootContainer(obj) then
		Modules.interactiveCache[obj] = true
	elseif (obj:IsA("Model") or obj:IsA("BasePart")) and isLootContainer(obj) then
		if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and obj.Parent ~= Services.Workspace then
			return
		end
		Modules.interactiveCache[obj] = true
	end
end

function Funcs.rescanAllInteractives()
	table.clear(Modules.interactiveCache)
	for _, obj in ipairs(Services.Workspace:GetDescendants()) do
		registerInteractiveCandidate(obj)
	end
end

local function ensureInteractiveCache()
	if Modules.interactiveScanInitialized then return end
	Modules.interactiveScanInitialized = true

	Funcs.rescanAllInteractives()

	HubMaid:GiveTask(Services.Workspace.DescendantAdded:Connect(function(obj)
		registerInteractiveCandidate(obj)
	end))

	HubMaid:GiveTask(Services.Workspace.DescendantRemoving:Connect(function(obj)
		Modules.interactiveCache[obj] = nil
	end))
end

local function getVisiblePartFromTarget(target)
	if target:IsA("BasePart") then
		return target
	end
	if target.PrimaryPart and target.PrimaryPart.Transparency < 1 then
		return target.PrimaryPart
	end
	for _, desc in ipairs(target:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Transparency < 1 then
			return desc
		end
	end
	return target:FindFirstChildWhichIsA("BasePart", true)
end

local function getCachedInteractiveTargets(myTorso)
	local results = {}
	if Config.ESPInteractives ~= true or not myTorso then return results end
	ensureInteractiveCache()

	local maxRange = Config.ESPInteractiveRange or 200
	local seenAdornees = {}

	for interObj in pairs(Modules.interactiveCache) do
		if not interObj or not interObj.Parent or not interObj:IsDescendantOf(Services.Workspace) then
			Modules.interactiveCache[interObj] = nil
		else
			if interObj:IsA("Tool") and Services.Players:GetPlayerFromCharacter(interObj.Parent) then
				continue
			end

			local adornee = resolveRootTarget(interObj)
			if adornee and adornee:IsDescendantOf(Services.Workspace) and not seenAdornees[adornee] then
				local part = getVisiblePartFromTarget(adornee)
				if part then
					local dist = (myTorso.Position - part.Position).Magnitude
					if dist <= maxRange then
						seenAdornees[adornee] = true
						table.insert(results, { Adornee = adornee, Dist = math.floor(dist) })
					end
				end
			end
		end
	end

	table.sort(results, function(a, b) return a.Dist < b.Dist end)
	for i, item in ipairs(results) do
		item.UseHighlight = (i <= 28)
	end
	return results
end

function Funcs.refreshESPBillboards()
	if Modules.espEntries[LocalPlayer] then
		Funcs.removeESPEntry(LocalPlayer)
	end
	if not State.ESP then return end

	local showBody = (Config.ESPBodyMarker == true)
	local isVisibleMode = (Config.ESPMode == "Visible")
	local myRig = Funcs.getPlayerRig(LocalPlayer)
	local _, myTorso = getRigParts(myRig)

	local activeKeys = {}

	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local rig = Funcs.getPlayerRig(plr)
			local shouldTrack = Funcs.shouldTrackPlayerESP(plr) and rig and rig ~= myRig and rig.Parent ~= nil
			if shouldTrack then
				activeKeys[plr] = true
				local isMate = (Config.ESPIgnoreTeams ~= true) and Funcs.isPlayerTeammate(plr)
				local modeTag = isMate and "Team" or "Enemy"
				local showInfo = shouldShowESPBillboard(modeTag)
				local entry = Modules.espEntries[plr]
				local headPart, torsoPart = getRigParts(rig)

				if not torsoPart then
					Funcs.removeESPEntry(plr)
				elseif not entry or entry.Rig ~= rig
					or not entry.Highlight or not entry.Highlight.Parent then
					Funcs.applyESPToRig(plr, plr.DisplayName, rig, modeTag)
				else
					local borderCol = isMate and TEAM_OUTLINE or ENEMY_OUTLINE
					local canSee = (not isVisibleMode) or isRigVisible(rig, headPart, torsoPart)

					if entry.Highlight and entry.Highlight.Parent then
						entry.Highlight.FillColor = borderCol
						entry.Highlight.OutlineColor = borderCol
						entry.Highlight.FillTransparency = 1
						entry.Highlight.OutlineTransparency = 0
						entry.Highlight.DepthMode = isVisibleMode and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
						entry.Highlight.Enabled = canSee
					end
					if entry.BodyGui and entry.BodyGui.Parent then
						entry.BodyGui.AlwaysOnTop = not isVisibleMode
						entry.BodyGui.Enabled = canSee and showBody
						if entry.BoxFrame then entry.BoxFrame.BackgroundColor3 = borderCol end
						if entry.BoxStroke then entry.BoxStroke.Color = borderCol end
					end
					if entry.InfoGui and entry.InfoGui.Parent then
						entry.InfoGui.AlwaysOnTop = not isVisibleMode
						entry.InfoGui.Enabled = canSee and showInfo
						if entry.Stroke then entry.Stroke.Color = borderCol end
						if canSee and showInfo and entry.Label then
							local hum = rig:FindFirstChildOfClass("Humanoid")
							local dist = (myTorso and torsoPart) and math.floor((myTorso.Position - torsoPart.Position).Magnitude) or nil
							entry.Label.Text = buildESPString(plr.DisplayName, hum, dist, modeTag)
						end
					end
				end
			else
				Funcs.removeESPEntry(plr)
			end
		end
	end

	for _, npcModel in ipairs(getCachedNPCModels()) do
		activeKeys[npcModel] = true
		local showInfo = shouldShowESPBillboard("NPC")
		local entry = Modules.espEntries[npcModel]
		local headPart, torsoPart = getRigParts(npcModel)
		if torsoPart then
			if not entry or entry.Rig ~= npcModel or not entry.Highlight or not entry.Highlight.Parent then
				Funcs.applyESPToRig(npcModel, npcModel.Name, npcModel, "NPC")
			else
				local canSee = (not isVisibleMode) or isRigVisible(npcModel, headPart, torsoPart)
				if entry.Highlight then
					entry.Highlight.DepthMode = isVisibleMode and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
					entry.Highlight.Enabled = canSee
				end
				if entry.BodyGui then
					entry.BodyGui.AlwaysOnTop = not isVisibleMode
					entry.BodyGui.Enabled = canSee and showBody
				end
				if entry.InfoGui then
					entry.InfoGui.AlwaysOnTop = not isVisibleMode
					entry.InfoGui.Enabled = canSee and showInfo
					if canSee and showInfo and entry.Label then
						local hum = npcModel:FindFirstChildOfClass("Humanoid")
						local dist = (myTorso and torsoPart) and math.floor((myTorso.Position - torsoPart.Position).Magnitude) or nil
						entry.Label.Text = buildESPString(npcModel.Name, hum, dist, "NPC")
					end
				end
			end
		end
	end

	for _, item in ipairs(getCachedInteractiveTargets(myTorso)) do
		local adornee = item.Adornee
		activeKeys[adornee] = true
		local entry = Modules.espEntries[adornee]
		if not entry or entry.Rig ~= adornee or not entry.Highlight or not entry.Highlight.Parent then
			Funcs.applyESPToRig(adornee, "", adornee, "Object")
			entry = Modules.espEntries[adornee]
		end
		if entry and entry.Highlight then
			entry.Highlight.Enabled = item.UseHighlight
		end
	end

	for key in pairs(Modules.espEntries) do
		if key == LocalPlayer or not activeKeys[key] then
			Funcs.removeESPEntry(key)
		end
	end
end

function Funcs.refreshESPAll()
	for key in pairs(Modules.espEntries) do
		Funcs.removeESPEntry(key)
	end
	if State.ESP then
		Funcs.rescanAllNPCs()
		Funcs.rescanAllInteractives()
		Funcs.refreshESPBillboards()
	end
end

function Funcs.setupPlayerTracker(plr)
	if plr == LocalPlayer then return end
	if Modules.espCharConns[plr] then Stealth.Disconnect(Modules.espCharConns[plr]) end
	Modules.espCharConns[plr] = plr.CharacterAdded:Connect(function(char)
		Funcs.rebuildXRayFilter()
		task.wait(0.15)
		if Runtime.spectatingPlayer == plr then
			local cam = Services.Workspace.CurrentCamera
			local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 3)
			if hum and cam then
				cam.CameraSubject = hum
			end
		end
		if State.ESP then
			local isMate = (Config.ESPIgnoreTeams ~= true) and Funcs.isPlayerTeammate(plr)
			if Funcs.shouldTrackPlayerESP(plr) then
				Funcs.applyESPToRig(plr, plr.DisplayName, char, isMate and "Team" or "Enemy")
			end
		end
		if State.HitboxExpander then Funcs.applyHitboxToPlayer(plr) end
	end)
	if State.ESP and Funcs.shouldTrackPlayerESP(plr) then
		local rig = Funcs.getPlayerRig(plr)
		if rig then
			local isMate = (Config.ESPIgnoreTeams ~= true) and Funcs.isPlayerTeammate(plr)
			Funcs.applyESPToRig(plr, plr.DisplayName, rig, isMate and "Team" or "Enemy")
		end
	end
	if State.HitboxExpander then Funcs.applyHitboxToPlayer(plr) end
end

for _, plr in ipairs(Services.Players:GetPlayers()) do
	Funcs.setupPlayerTracker(plr)
end

function Funcs.toggleESP(state)
	State.ESP = state
	Funcs.syncQuickBtnVisual("ESP", state)
	if state then
		local mode = Config.ESPMode or "Wallhack"
		if Controls.espWallhackModeToggle then
			Controls.espWallhackModeToggle.Set(mode == "Wallhack", true)
		end
		if Controls.espVisibleModeToggle then
			Controls.espVisibleModeToggle.Set(mode == "Visible", true)
		end
		Funcs.rescanAllNPCs()
		Funcs.rescanAllInteractives()
		for _, plr in ipairs(Services.Players:GetPlayers()) do
			Funcs.setupPlayerTracker(plr)
		end
		Funcs.refreshESPBillboards()
	else
		for key in pairs(Modules.espEntries) do
			Funcs.removeESPEntry(key)
		end
		table.clear(Modules.espEntries)
	end
end

task.spawn(function()
	while not Runtime.hubUnloaded do
		if State.ESP then
			pcall(Funcs.refreshESPBillboards)
		end
		if State.HitboxExpander then
			pcall(Funcs.refreshAllHitboxes)
		end
		if Runtime.spectatingPlayer then
			local cam = Services.Workspace.CurrentCamera
			local rig = Funcs.getPlayerRig(Runtime.spectatingPlayer)
			local hum = rig and rig:FindFirstChildOfClass("Humanoid")
			if cam and hum and cam.CameraSubject ~= hum then
				cam.CameraSubject = hum
			end
		end
		task.wait(0.18)
	end
end)

function Funcs.cacheCharacterParts(char)
	table.clear(Modules.cachedCharParts)
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and not part:FindFirstAncestorOfClass("Accessory") then
			table.insert(Modules.cachedCharParts, part)
			if Modules.originalPartCollide[part] == nil then
				Modules.originalPartCollide[part] = part.CanCollide
			end
		end
	end
	char.DescendantAdded:Connect(function(desc)
		if desc:IsA("BasePart") and not desc:FindFirstAncestorOfClass("Accessory") then
			table.insert(Modules.cachedCharParts, desc)
			if Modules.originalPartCollide[desc] == nil then
				Modules.originalPartCollide[desc] = desc.CanCollide
			end
		end
	end)
end

if LocalPlayer.Character then Funcs.cacheCharacterParts(LocalPlayer.Character) end

function Funcs.toggleNoclip(state)
	State.Noclip = state
	Funcs.syncQuickBtnVisual("Noclip", state)

	if state then
		Stealth.Disconnect(Modules.noclipConn)
		Modules.noclipConn = nil

		if #Modules.cachedCharParts == 0 and LocalPlayer.Character then
			Funcs.cacheCharacterParts(LocalPlayer.Character)
		end

		Modules.noclipConn = Services.RunService.Stepped:Connect(function()
			if not State.Noclip then return end
			for i = 1, #Modules.cachedCharParts do
				local part = Modules.cachedCharParts[i]
				if part and part.Parent and part.CanCollide then
					if Modules.originalPartCollide[part] == nil then
						Modules.originalPartCollide[part] = true
					end
					part.CanCollide = false
				end
			end
		end)
	else
		Stealth.Disconnect(Modules.noclipConn)
		Modules.noclipConn = nil

		for i = 1, #Modules.cachedCharParts do
			local part = Modules.cachedCharParts[i]
			if part and part.Parent and Modules.originalPartCollide[part] ~= nil then
				part.CanCollide = Modules.originalPartCollide[part]
			end
		end

		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
		end
	end
end

function Funcs.toggleInfJump(state)
	State.InfJump = state
	Funcs.syncQuickBtnVisual("InfJump", state)
end

function Funcs.toggleDeleteMode(state)
	State.DeleteMode = state
	Funcs.syncQuickBtnVisual("DeleteMode", state)
end

function Funcs.UndoLastDelete(btn)
	local last = table.remove(Modules.deletedPartsMemory)
	while last and (not last.part or not last.part.Parent) do
		last = table.remove(Modules.deletedPartsMemory)
	end
	if last and last.part and last.part.Parent then
		last.part.Transparency = last.trans
		last.part.CanCollide = last.collide
	elseif btn then
		local orig = btn.Text
		btn.Text = "⚠️ Nada que deshacer"
		task.delay(1.2, function()
			if btn and btn.Parent then btn.Text = orig end
		end)
	end
end

function Funcs.RestoreMap()
	for _, data in ipairs(Modules.deletedPartsMemory) do
		if data.part and data.part.Parent then
			data.part.Transparency = data.trans
			data.part.CanCollide = data.collide
		end
	end
	table.clear(Modules.deletedPartsMemory)
end

local function clearXRayParts()
	for part, origTrans in pairs(Modules.transparentParts) do
		if part and part.Parent then
			part.Transparency = origTrans
		end
	end
	table.clear(Modules.transparentParts)
end

function Funcs.toggleFPXRay(state)
	State.FPXRay = state
	Funcs.syncQuickBtnVisual("FPXRay", state)
	if state then
		Funcs.rebuildXRayFilter()
		Stealth.Disconnect(Modules.fpXRayConn)
		Modules.fpXRayConn = Services.RunService.RenderStepped:Connect(function()
			local cam = Services.Workspace.CurrentCamera
			if not State.FPXRay or not LocalPlayer.Character or not cam then return end
			clearXRayParts()

			local rayOrigin = cam.CFrame.Position
			local rayDirection = cam.CFrame.LookVector * 250
			local currentOrigin = rayOrigin

			for _ = 1, 5 do
				local result = Services.Workspace:Raycast(currentOrigin, rayDirection, Modules.xrayRayParams)
				if result and result.Instance then
					local hitPart = result.Instance
					if hitPart:IsA("BasePart")
						and not hitPart:FindFirstAncestorOfClass("Accessory")
						and not hitPart.Parent:FindFirstChildOfClass("Humanoid") then
						if hitPart.Transparency < 0.7 and not Modules.transparentParts[hitPart] then
							Modules.transparentParts[hitPart] = hitPart.Transparency
							hitPart.Transparency = 0.7
						end
					end
					currentOrigin = result.Position + rayDirection.Unit * 0.1
				else
					break
				end
			end
		end)
	else
		Stealth.Disconnect(Modules.fpXRayConn)
		Modules.fpXRayConn = nil
		clearXRayParts()
	end
end

-- ==========================================
-- 🌫️ ANTI-NIEBLA (NO FOG INDEPENDIENTE)
-- ==========================================
local function suppressAtmosphere(obj)
	if obj:IsA("Atmosphere") then
		if not Modules.savedAtmospheres[obj] then
			Modules.savedAtmospheres[obj] = {
				Density = obj.Density,
				Haze = obj.Haze,
				Glare = obj.Glare,
			}
		end
		obj.Density = 0
		obj.Haze = 0
		obj.Glare = 0
	end
end

function Funcs.toggleNoFog(state)
	State.NoFog = state
	Funcs.syncQuickBtnVisual("NoFog", state)

	if state then
		Modules.savedFogLighting = {
			FogStart = Services.Lighting.FogStart,
			FogEnd = Services.Lighting.FogEnd,
		}
		Services.Lighting.FogStart = 9e9
		Services.Lighting.FogEnd = 9e9

		for _, obj in ipairs(Services.Lighting:GetDescendants()) do
			suppressAtmosphere(obj)
		end

		Stealth.Disconnect(Modules.noFogConn)
		Modules.noFogConn = Services.RunService.RenderStepped:Connect(function()
			if not State.NoFog then return end
			if Services.Lighting.FogEnd < 9e8 then
				Services.Lighting.FogStart = 9e9
				Services.Lighting.FogEnd = 9e9
			end
			for _, obj in ipairs(Services.Lighting:GetChildren()) do
				if obj:IsA("Atmosphere") and (obj.Density > 0 or obj.Haze > 0) then
					suppressAtmosphere(obj)
				end
			end
		end)
	else
		Stealth.Disconnect(Modules.noFogConn)
		Modules.noFogConn = nil

		if not State.Fullbright and not Config.FPSBooster and Modules.savedFogLighting.FogEnd then
			Services.Lighting.FogStart = Modules.savedFogLighting.FogStart
			Services.Lighting.FogEnd = Modules.savedFogLighting.FogEnd
		end

		for atm, orig in pairs(Modules.savedAtmospheres) do
			if atm and atm.Parent then
				pcall(function()
					atm.Density = orig.Density
					atm.Haze = orig.Haze
					atm.Glare = orig.Glare
				end)
			end
		end
		Modules.savedAtmospheres = setmetatable({}, { __mode = "k" })
	end
end

-- ==========================================
-- ☀️ FULLBRIGHT PERSISTENTE (ANTI-CICLO DÍA/NOCHE)
-- ==========================================
local function applyFullbrightValues()
	Services.Lighting.Ambient = Color3.fromRGB(255, 255, 255)
	Services.Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
	Services.Lighting.Brightness = 2
	Services.Lighting.ClockTime = 12
	Services.Lighting.FogEnd = 1000000
	Services.Lighting.GlobalShadows = false
end

function Funcs.toggleFullbright(state)
	State.Fullbright = state
	Funcs.syncQuickBtnVisual("Fullbright", state)
	if state then
		Modules.savedLighting = {
			Ambient = Services.Lighting.Ambient,
			OutdoorAmbient = Services.Lighting.OutdoorAmbient,
			Brightness = Services.Lighting.Brightness,
			ClockTime = Services.Lighting.ClockTime,
			FogEnd = Services.Lighting.FogEnd,
			GlobalShadows = Services.Lighting.GlobalShadows,
		}
		applyFullbrightValues()

		Stealth.Disconnect(Modules.fullbrightConn)
		Modules.fullbrightConn = Services.RunService.RenderStepped:Connect(function()
			if not State.Fullbright or Runtime.hubUnloaded then return end
			applyFullbrightValues()
		end)
	else
		Stealth.Disconnect(Modules.fullbrightConn)
		Modules.fullbrightConn = nil

		if Modules.savedLighting.Ambient then
			Services.Lighting.Ambient = Modules.savedLighting.Ambient
			Services.Lighting.OutdoorAmbient = Modules.savedLighting.OutdoorAmbient
			Services.Lighting.Brightness = Modules.savedLighting.Brightness
			Services.Lighting.ClockTime = Modules.savedLighting.ClockTime
			Services.Lighting.FogEnd = (Config.FPSBooster or State.NoFog) and 9e9 or Modules.savedLighting.FogEnd
			Services.Lighting.GlobalShadows = Config.FPSBooster and false or Modules.savedLighting.GlobalShadows
		end
	end
end

local function getMoveDirection()
	local cam = Services.Workspace.CurrentCamera
	local c = LocalPlayer.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not hum or not cam or hum.MoveDirection.Magnitude == 0 then return Vector3.zero end
	local move = cam.CFrame:VectorToObjectSpace(hum.MoveDirection)
	return (cam.CFrame * CFrame.new(move.X, 0, move.Z)).Position - cam.CFrame.Position
end

local function cleanupFlyPhysics()
	Stealth.Disconnect(Modules.flyConn)
	Modules.flyConn = nil
	if Modules.flyLinearVel then Modules.flyLinearVel:Destroy(); Modules.flyLinearVel = nil end
	if Modules.flyAlignOri then Modules.flyAlignOri:Destroy(); Modules.flyAlignOri = nil end
	if Modules.flyAttachment then Modules.flyAttachment:Destroy(); Modules.flyAttachment = nil end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

function Funcs.toggleFly(state)
	State.Fly = state
	Funcs.syncQuickBtnVisual("Fly", state)
	if state then
		cleanupFlyPhysics()
		if State.FreeCam and Funcs.toggleFreeCam then Funcs.setFeatureState("FreeCam", false) end
		if Runtime.attachedPlayer and Funcs.detachPlayer then Funcs.detachPlayer(false) end

		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp then return end

		if hum then hum.PlatformStand = true end

		local att = Stealth.New("Attachment")
		att.Parent = hrp
		Modules.flyAttachment = att

		local lv = Stealth.New("LinearVelocity")
		lv.Attachment0 = att
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.MaxForce = math.huge
		lv.VectorVelocity = Vector3.zero
		lv.Parent = hrp
		Modules.flyLinearVel = lv

		local ao = Stealth.New("AlignOrientation")
		ao.Attachment0 = att
		ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
		ao.RigidityEnabled = true
		ao.CFrame = hrp.CFrame
		ao.Parent = hrp
		Modules.flyAlignOri = ao

		Modules.flyConn = Services.RunService.RenderStepped:Connect(function()
			if not State.Fly then return end
			local cam = Services.Workspace.CurrentCamera
			local c = LocalPlayer.Character
			if not cam or not c or not c:FindFirstChild("HumanoidRootPart") or not Modules.flyLinearVel or not Modules.flyAlignOri then return end

			local speed = Config.FlySpeed * (Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 2 or 1)
			local moveVector = Vector3.zero

			if Services.UserInputService.KeyboardEnabled then
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector += cam.CFrame.LookVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector -= cam.CFrame.LookVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector -= cam.CFrame.RightVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector += cam.CFrame.RightVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector += Vector3.yAxis end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVector -= Vector3.yAxis end
			else
				moveVector = getMoveDirection()
			end

			Modules.flyLinearVel.VectorVelocity = moveVector.Magnitude > 0 and (moveVector.Unit * speed) or Vector3.zero
			Modules.flyAlignOri.CFrame = cam.CFrame
		end)
	else
		cleanupFlyPhysics()
	end
end

function Funcs.toggleFreeCam(state)
	State.FreeCam = state
	Funcs.syncQuickBtnVisual("FreeCam", state)
	local cam = Services.Workspace.CurrentCamera
	if state and cam then
		if State.Fly then Funcs.setFeatureState("Fly", false) end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 0; hum.JumpPower = 0 end

		cam.CameraType = Enum.CameraType.Scriptable
		local look = cam.CFrame.LookVector
		Modules.camYaw = math.atan2(-look.X, -look.Z)
		Modules.camPitch = math.asin(look.Y)
		Modules.camPos = cam.CFrame.Position

		Stealth.Disconnect(Modules.freeCamConn)
		Modules.freeCamConn = Services.RunService.RenderStepped:Connect(function(dt)
			local activeCam = Services.Workspace.CurrentCamera
			if not State.FreeCam or not activeCam then return end
			local rot = CFrame.fromEulerAnglesYXZ(Modules.camPitch, Modules.camYaw, 0)
			local moveVector = Vector3.zero
			local speed = Config.FreeCamSpeed * (Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 2 or 1)

			if Services.UserInputService.KeyboardEnabled then
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector += rot.LookVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector -= rot.LookVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector -= rot.RightVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector += rot.RightVector end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector += Vector3.yAxis end
				if Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVector -= Vector3.yAxis end
			else
				local c = LocalPlayer.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if h and h.MoveDirection.Magnitude > 0.05 then
					local localMove = activeCam.CFrame:VectorToObjectSpace(h.MoveDirection)
					moveVector = (rot.LookVector * -localMove.Z) + (rot.RightVector * localMove.X)
				end
			end

			if moveVector.Magnitude > 0 then
				Modules.camPos += moveVector.Unit * speed * dt
			end
			activeCam.CFrame = CFrame.new(Modules.camPos, Modules.camPos + rot.LookVector)
		end)

		Stealth.Disconnect(Modules.freeCamRotateConn)
		Modules.freeCamRotateConn = Services.UserInputService.InputChanged:Connect(function(input, gameProcessed)
			if not State.FreeCam or gameProcessed then return end
			if input.UserInputType == Enum.UserInputType.Touch
				or (input.UserInputType == Enum.UserInputType.MouseMovement and Services.UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
				Modules.camYaw -= input.Delta.X * 0.005
				Modules.camPitch = math.clamp(Modules.camPitch - input.Delta.Y * 0.005, math.rad(-89), math.rad(89))
			end
		end)
	else
		Stealth.Disconnect(Modules.freeCamConn)
		Modules.freeCamConn = nil
		Stealth.Disconnect(Modules.freeCamRotateConn)
		Modules.freeCamRotateConn = nil
		if cam then cam.CameraType = Enum.CameraType.Custom end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
	end
end

