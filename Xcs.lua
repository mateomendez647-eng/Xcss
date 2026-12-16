-- ==========================================
-- HUB: xcs (Neon Glass v3.8.1 - Ultra Stealth & Modular)
-- Blindaje Total + ESP Contornos/Equipos/Items + Hitbox + Waypoints + Anti-Void + Anti-Sillas + Admin Detector + Head Sit/Emotes + InfJump PC/Android
-- ==========================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end
task.wait(0.4)

local env = (getgenv and getgenv()) or _G
local ENV_CLEANUP_KEY = "_xcs_rt_0x7f"
if type(env[ENV_CLEANUP_KEY]) == "function" then
    pcall(env[ENV_CLEANUP_KEY])
    task.wait(0.1)
end

local Services = {
    Players                = game:GetService("Players"),
    UserInputService       = game:GetService("UserInputService"),
    RunService             = game:GetService("RunService"),
    TweenService           = game:GetService("TweenService"),
    Workspace              = game:GetService("Workspace"),
    Lighting               = game:GetService("Lighting"),
    CoreGui                = game:GetService("CoreGui"),
    HttpService            = game:GetService("HttpService"),
    TeleportService        = game:GetService("TeleportService"),
    VirtualUser            = game:GetService("VirtualUser"),
    ProximityPromptService = game:GetService("ProximityPromptService"),
    GuiService             = game:GetService("GuiService"),
}

math.randomseed(tick() * 1000)

local LocalPlayer = Services.Players.LocalPlayer or Services.Players.PlayerAdded:Wait()
local Camera = Services.Workspace.CurrentCamera
local isTouchDevice = Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled

-- ==========================================
-- 🛡️ MÓDULO DE SIGILO Y ANTI-DETECCIÓN GLOBAL
-- ==========================================
local Stealth = { _seed = tick() % 1000 }

local STEALTH_PREFIXES = {
    "UIContainer", "NodeMesh", "CacheBuffer", "RenderState",
    "StreamSlot", "PixelMatrix", "LayoutGroup", "ViewPort", "AssetStream"
}

function Stealth.Name()
    Stealth._seed += 1
    return STEALTH_PREFIXES[math.random(1, #STEALTH_PREFIXES)] .. "_" .. string.format("%08x", math.random(0, 0xFFFFFFFF))
end

function Stealth.RandomizeName(instance)
    if instance and typeof(instance) == "Instance" then
        pcall(function() instance.Name = Stealth.Name() end)
    end
end

function Stealth.New(className, parent)
    local inst = Instance.new(className)
    pcall(function() inst.Name = Stealth.Name() end)
    if parent then
        inst.Parent = parent
    end
    return inst
end

function Stealth.ProtectGui(gui)
    if not gui then return end
    Stealth.RandomizeName(gui)
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
        elseif protectgui then
            protectgui(gui)
        end
    end)
    local ok = pcall(function()
        if gethui then
            gui.Parent = gethui()
        else
            gui.Parent = Services.CoreGui
        end
    end)
    if not ok or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

function Stealth.Disconnect(connection)
    if connection then
        pcall(function() connection:Disconnect() end)
    end
end

-- ==========================================
-- 🧹 GESTOR DE LIMPIEZA CENTRALIZADO (MAID)
-- ==========================================
local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({ _tasks = {} }, Maid)
end

function Maid:GiveTask(taskObj)
    if not taskObj then return taskObj end
    table.insert(self._tasks, taskObj)
    return taskObj
end

function Maid:DoCleaning()
    for i = #self._tasks, 1, -1 do
        local taskObj = self._tasks[i]
        self._tasks[i] = nil
        local t = typeof(taskObj)
        if t == "RBXScriptConnection" then
            Stealth.Disconnect(taskObj)
        elseif t == "Instance" then
            pcall(function() taskObj:Destroy() end)
        elseif t == "function" then
            pcall(function() taskObj() end)
        elseif type(taskObj) == "table" and taskObj.Destroy then
            pcall(function() taskObj:Destroy() end)
        end
    end
end

local HubMaid = Maid.new()

-- ==========================================
-- 🎨 TEMAS NEON GLASS DINÁMICOS
-- ==========================================
local PRESET_THEMES = {
    ["Neon Cyan"] = {
        BgMain      = Color3.fromRGB(13, 17, 26),
        BgHeader    = Color3.fromRGB(18, 24, 36),
        BgCard      = Color3.fromRGB(22, 29, 43),
        BgCardOn    = Color3.fromRGB(16, 48, 38),
        Accent      = Color3.fromRGB(0, 210, 255),
        AccentGreen = Color3.fromRGB(0, 220, 120),
        AccentRed   = Color3.fromRGB(235, 65, 85),
        AccentAmber = Color3.fromRGB(240, 150, 30),
        SwitchOff   = Color3.fromRGB(45, 55, 72),
        TextMain    = Color3.fromRGB(240, 245, 255),
        TextMuted   = Color3.fromRGB(145, 160, 185),
    },
    ["Crimson"] = {
        BgMain      = Color3.fromRGB(22, 13, 18),
        BgHeader    = Color3.fromRGB(32, 18, 25),
        BgCard      = Color3.fromRGB(40, 22, 31),
        BgCardOn    = Color3.fromRGB(65, 22, 38),
        Accent      = Color3.fromRGB(255, 55, 95),
        AccentGreen = Color3.fromRGB(255, 75, 110),
        AccentRed   = Color3.fromRGB(235, 65, 85),
        AccentAmber = Color3.fromRGB(245, 165, 45),
        SwitchOff   = Color3.fromRGB(65, 42, 52),
        TextMain    = Color3.fromRGB(255, 240, 245),
        TextMuted   = Color3.fromRGB(185, 145, 160),
    },
    ["Emerald"] = {
        BgMain      = Color3.fromRGB(12, 22, 18),
        BgHeader    = Color3.fromRGB(17, 32, 26),
        BgCard      = Color3.fromRGB(21, 40, 33),
        BgCardOn    = Color3.fromRGB(18, 65, 48),
        Accent      = Color3.fromRGB(0, 230, 140),
        AccentGreen = Color3.fromRGB(0, 230, 140),
        AccentRed   = Color3.fromRGB(235, 65, 85),
        AccentAmber = Color3.fromRGB(240, 175, 40),
        SwitchOff   = Color3.fromRGB(40, 62, 54),
        TextMain    = Color3.fromRGB(240, 255, 248),
        TextMuted   = Color3.fromRGB(145, 185, 168),
    },
    ["Amethyst"] = {
        BgMain      = Color3.fromRGB(18, 14, 28),
        BgHeader    = Color3.fromRGB(26, 20, 40),
        BgCard      = Color3.fromRGB(33, 26, 50),
        BgCardOn    = Color3.fromRGB(52, 34, 82),
        Accent      = Color3.fromRGB(175, 95, 255),
        AccentGreen = Color3.fromRGB(155, 110, 255),
        AccentRed   = Color3.fromRGB(235, 65, 85),
        AccentAmber = Color3.fromRGB(240, 160, 45),
        SwitchOff   = Color3.fromRGB(55, 46, 76),
        TextMain    = Color3.fromRGB(245, 240, 255),
        TextMuted   = Color3.fromRGB(165, 150, 195),
    },
    ["Minimal Dark"] = {
        BgMain      = Color3.fromRGB(16, 16, 18),
        BgHeader    = Color3.fromRGB(24, 24, 27),
        BgCard      = Color3.fromRGB(30, 30, 34),
        BgCardOn    = Color3.fromRGB(48, 48, 54),
        Accent      = Color3.fromRGB(220, 220, 230),
        AccentGreen = Color3.fromRGB(90, 210, 130),
        AccentRed   = Color3.fromRGB(235, 65, 85),
        AccentAmber = Color3.fromRGB(235, 160, 50),
        SwitchOff   = Color3.fromRGB(55, 55, 62),
        TextMain    = Color3.fromRGB(245, 245, 248),
        TextMuted   = Color3.fromRGB(150, 150, 160),
    }
}

local THEME_ORDER = {"Neon Cyan", "Crimson", "Emerald", "Amethyst", "Minimal Dark"}
local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- ==========================================
-- 💾 SISTEMA UNIFICADO DE CONFIGURACIÓN (JSON)
-- ==========================================
local CONFIG_FILE = "xcs_config.json"

local function buildDefaultProfile()
    return {
        Theme = "Neon Cyan",
        GlassTransparency = 0.12,
        UiScale = 1.0,
        FlySpeed = 50,
        FreeCamSpeed = 50,
        HitboxSize = 8,
        HitboxTransparency = 0.70,
        AntiAFK = true,
        FPSBooster = false,
        LockButtons = false,
        AdminDetector = true,
        AdminAutoHop = false,
        ESPEnemies = true,
        ESPTeammates = true,
        ESPIgnoreTeams = false,
        ESPNPCs = false,
        ESPInteractives = false,
        ESPInteractiveRange = 200,
        ESPMode = "Wallhack",
        ESPBodyMarker = true,
        ESPInfo = true,
        ESPName = true,
        ESPHealth = true,
        ESPDistance = true,
        Keybinds = {
            Invisicam  = "V",
            Noclip     = "X",
            Fly        = "Z",
            FreeCam    = "C",
            Fullbright = "B",
            NoFog      = "N",
            Teleport   = "G",
            XRay       = "K",
            Delete     = "L",
            Restore    = "R",
            ESP        = "H",
            InfJump    = "J",
            AntiVoid   = "None",
            AntiSeats  = "None",
        },
        QuickVisible = {
            TPS = true, Invisicam = true, FPXRay = true, ESP = true,
            DeleteMode = true, Noclip = true, InfJump = true, Fly = true,
            FreeCam = true, Fullbright = true, NoFog = true, ThirdPerson = true,
            InstantInteract = true, AntiVoid = true, AntiSeats = false, Restore = true
        },
        Positions = {
            MainFrame             = {x = 20,  y = 90},
            MiniBtn               = {x = 15,  y = 200},
            Quick_TPS             = {x = 60,  y = 100},
            Quick_Invisicam       = {x = 100, y = 100},
            Quick_FPXRay          = {x = 140, y = 100},
            Quick_ESP             = {x = 180, y = 100},
            Quick_DeleteMode      = {x = 220, y = 100},
            Quick_Noclip          = {x = 60,  y = 145},
            Quick_InfJump         = {x = 100, y = 145},
            Quick_Fly             = {x = 140, y = 145},
            Quick_FreeCam         = {x = 180, y = 145},
            Quick_Fullbright      = {x = 220, y = 145},
            Quick_ThirdPerson     = {x = 260, y = 145},
            Quick_Restore         = {x = 60,  y = 190},
            Quick_InstantInteract = {x = 100, y = 190},
            Quick_AntiVoid        = {x = 140, y = 190},
            Quick_NoFog           = {x = 180, y = 190},
            Quick_AntiSeats       = {x = 220, y = 190},
        }
    }
end

local function deepCopy(tbl)
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = (type(v) == "table") and deepCopy(v) or v
    end
    return copy
end

local function mergeMissing(target, defaults)
    for k, v in pairs(defaults) do
        if target[k] == nil then
            target[k] = (type(v) == "table") and deepCopy(v) or v
        elseif type(v) == "table" and type(target[k]) == "table" then
            mergeMissing(target[k], v)
        end
    end
end

local Store = {
    ActiveProfile = "Default",
    Profiles = { Default = buildDefaultProfile() }
}

local function saveStore()
    pcall(function()
        if writefile then
            writefile(CONFIG_FILE, Services.HttpService:JSONEncode(Store))
        end
    end)
end

local function loadStore()
    pcall(function()
        if isfile and readfile and isfile(CONFIG_FILE) then
            local decoded = Services.HttpService:JSONDecode(readfile(CONFIG_FILE))
            if type(decoded) == "table" and type(decoded.Profiles) == "table" then
                Store = decoded
            end
        end
    end)
    if not Store.Profiles[Store.ActiveProfile] then
        Store.Profiles[Store.ActiveProfile] = buildDefaultProfile()
    end
    if not Store.Profiles.Default then
        Store.Profiles.Default = buildDefaultProfile()
    end
    mergeMissing(Store.Profiles[Store.ActiveProfile], buildDefaultProfile())
end

loadStore()
local Config = Store.Profiles[Store.ActiveProfile]
if Config.ESPTeammates == nil then
    Config.ESPTeammates = true
end
local THEME = PRESET_THEMES[Config.Theme] or PRESET_THEMES["Neon Cyan"]

local function getSavedUDim2(key)
    local pos = Config.Positions[key]
    if pos and pos.x and pos.y then
        return UDim2.new(0, pos.x, 0, pos.y)
    end
    return UDim2.new(0, 50, 0, 50)
end

local function setSavedUDim2(key, udim)
    Config.Positions[key] = {x = math.floor(udim.X.Offset), y = math.floor(udim.Y.Offset)}
    saveStore()
end

-- ==========================================
-- ⚙️ ESTADOS, CONTENEDORES Y CACHÉS GLOBALES
-- ==========================================
local State = {
    TPS = false, Invisicam = false, FPXRay = false, ESP = false,
    DeleteMode = false, Noclip = false, InfJump = false, Fly = false,
    FreeCam = false, Fullbright = false, NoFog = false, ThirdPerson = false,
    InstantInteract = false, HitboxExpander = false, AntiVoid = false,
    AntiSeats = false,
}

local Runtime = {
    isReady = false,
    quickButtonsMaster = true,
    hubUnloaded = false,
    listeningFor = nil,
    spectatingPlayer = nil,
    attachedPlayer = nil,
    attachOrbitMode = false,
    headPoseEnabled = true,
    filterQuery = "",
    playersSubView = "Server",
    ActiveTabName = nil,
    isHopping = false,
    activeTpBtn = nil,
    activeTpOrigText = nil,
    isRefreshingFriends = false,
    muteAllActive = false,
    adminAutoHopTriggered = false,
}

local QuickButtons = {}
local QuickButtonStrokes = {}
local ToggleUpdaters = {}
local ThemeCallbacks = {}

local function registerThemeCallback(fn)
    table.insert(ThemeCallbacks, fn)
    fn(THEME)
end

local Modules = {
    noclipConn = nil,
    cachedCharParts = {},
    originalPartCollide = setmetatable({}, { __mode = "k" }),
    flyConn = nil,
    flyAttachment = nil,
    flyLinearVel = nil,
    flyAlignOri = nil,
    antiVoidConn = nil,
    lastSafeCFrame = nil,
    lastDeathCFrame = nil,
    antiSeatsConn = nil,
    antiSeatsAddedConn = nil,
    savedSeats = setmetatable({}, { __mode = "k" }),
    fpXRayConn = nil,
    invisicamConn = nil,
    savedInvisicam = nil,
    thirdPersonConn = nil,
    transparentParts = {},
    deletedPartsMemory = {},
    espEntries = {},
    espCharConns = {},
    npcCache = setmetatable({}, { __mode = "k" }),
    npcScanInitialized = false,
    interactiveCache = {},
    interactiveScanInitialized = false,
    freeCamConn = nil,
    freeCamRotateConn = nil,
    freeCamInputBeganConn = nil,
    freeCamInputEndedConn = nil,
    camYaw = 0,
    camPitch = 0,
    camPos = Vector3.zero,
    savedLighting = {},
    fullbrightConn = nil,
    noFogConn = nil,
    savedFogLighting = {},
    savedAtmospheres = setmetatable({}, { __mode = "k" }),
    xrayFilterList = {Camera},
    xrayRayParams = RaycastParams.new(),
    gfxBackup = setmetatable({}, { __mode = "k" }),
    savedGfxLighting = {},
    fpsDescendantConn = nil,
    visitedStore = {},
    waypointsStore = {},
    originalPromptDurations = setmetatable({}, { __mode = "k" }),
    instantPromptShownConn = nil,
    instantPromptAddedConn = nil,
    mutedPlayers = {},
    originalSoundVolumes = setmetatable({}, { __mode = "k" }),
    muteCharConns = {},
    originalHitboxProps = setmetatable({}, { __mode = "k" }),
    attachSteppedConn = nil,
    attachHeartbeatConn = nil,
    attachRenderConn = nil,
    attachGravityForce = nil,
    attachGravityAtt = nil,
    attachOrigCollide = setmetatable({}, { __mode = "k" }),
    sitAnimInstance = nil,
    sitAnimTrack = nil,
    customAnimInstance = nil,
    customAnimTrack = nil,
    customAnimSpeed = 1.0,
    playerOrderCounter = 0,
    playerCards = {},
    friendCards = {},
    detectedAdmins = {},
    activeAdminBanner = nil,
}
Modules.xrayRayParams.FilterType = Enum.RaycastFilterType.Exclude

local Funcs = {}
local UI = {}
local Controls = { keybindRefreshers = {} }

-- ==========================================
-- 🛑 FUNCIÓN DE LIMPIEZA TOTAL (UNLOAD)
-- ==========================================
local function unloadHub()
    if Runtime.hubUnloaded then return end
    Runtime.hubUnloaded = true
    env[ENV_CLEANUP_KEY] = nil

    if Funcs.stopCustomAnimation then Funcs.stopCustomAnimation() end
    if Runtime.attachedPlayer and Funcs.detachPlayer then Funcs.detachPlayer(false) end
    if State.AntiVoid and Funcs.toggleAntiVoid then Funcs.toggleAntiVoid(false) end
    if State.AntiSeats and Funcs.toggleAntiSeats then Funcs.toggleAntiSeats(false) end
    if State.Invisicam and Funcs.toggleInvisicam then Funcs.toggleInvisicam(false) end
    if State.FPXRay and Funcs.toggleFPXRay then Funcs.toggleFPXRay(false) end
    if State.ESP and Funcs.toggleESP then Funcs.toggleESP(false) end
    if State.Noclip and Funcs.toggleNoclip then Funcs.toggleNoclip(false) end
    if State.Fly and Funcs.toggleFly then Funcs.toggleFly(false) end
    if State.FreeCam and Funcs.toggleFreeCam then Funcs.toggleFreeCam(false) end
    if State.NoFog and Funcs.toggleNoFog then Funcs.toggleNoFog(false) end
    if State.Fullbright and Funcs.toggleFullbright then Funcs.toggleFullbright(false) end
    if State.ThirdPerson and Funcs.toggleThirdPerson then Funcs.toggleThirdPerson(false) end
    if State.InstantInteract and Funcs.toggleInstantInteract then Funcs.toggleInstantInteract(false) end
    if State.HitboxExpander and Funcs.toggleHitboxExpander then Funcs.toggleHitboxExpander(false) end

    if Config.FPSBooster and Funcs.toggleFPSBooster then
        Funcs.toggleFPSBooster(false)
        Config.FPSBooster = true
        saveStore()
    end

    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr ~= LocalPlayer and Modules.mutedPlayers[plr.UserId] and Funcs.setPlayerMuted then
            Funcs.setPlayerMuted(plr, false)
        end
    end

    if Runtime.spectatingPlayer and Funcs.resetSpectate then
        Funcs.resetSpectate()
    end
    if Funcs.RestoreMap then
        Funcs.RestoreMap()
    end

    for _, conn in pairs(Modules.espCharConns) do Stealth.Disconnect(conn) end
    for _, conn in pairs(Modules.muteCharConns) do Stealth.Disconnect(conn) end
    HubMaid:DoCleaning()

    table.clear(Modules.espCharConns)
    table.clear(Modules.muteCharConns)
    table.clear(Modules.espEntries)
    table.clear(Modules.interactiveCache)
    table.clear(Modules.playerCards)
    table.clear(Modules.friendCards)
    table.clear(Modules.cachedCharParts)
    table.clear(Modules.transparentParts)
    table.clear(Modules.deletedPartsMemory)
    table.clear(Modules.detectedAdmins)
    table.clear(QuickButtons)
    table.clear(QuickButtonStrokes)
    table.clear(ToggleUpdaters)
    table.clear(ThemeCallbacks)
end

env[ENV_CLEANUP_KEY] = unloadHub

-- ==========================================
-- 🖼️ PASO 1 DE CARGA: SCREENGUI PROTEGIDA Y BOTÓN FLOTANTE
-- ==========================================
do
    local sg = Stealth.New("ScreenGui")
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    Stealth.ProtectGui(sg)
    HubMaid:GiveTask(sg)
    UI.ScreenGui = sg

    function UI.applyNeonStroke(parent, color, transparency, thickness)
        local stroke = Stealth.New("UIStroke", parent)
        stroke.Color = color or THEME.Accent
        stroke.Transparency = transparency or 0.45
        stroke.Thickness = thickness or 1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        return stroke
    end

    local mini = Stealth.New("TextButton", sg)
    mini.Size = UDim2.new(0, 44, 0, 44)
    mini.Position = getSavedUDim2("MiniBtn")
    mini.BackgroundColor3 = THEME.BgMain
    mini.BackgroundTransparency = Config.GlassTransparency
    mini.Text = "..."
    mini.TextColor3 = THEME.AccentAmber
    mini.TextSize = 13
    mini.Font = Enum.Font.GothamBold
    mini.Visible = true
    Stealth.New("UICorner", mini).CornerRadius = UDim.new(1, 0)
    local miniSt = UI.applyNeonStroke(mini, THEME.AccentAmber, 0.2, 1.5)

    UI.MiniBtn = mini
    UI.miniStroke = miniSt

    registerThemeCallback(function(t)
        mini.BackgroundColor3 = t.BgMain
        mini.BackgroundTransparency = Config.GlassTransparency
        if Runtime.isReady then
            mini.TextColor3 = t.Accent
            miniSt.Color = t.Accent
        end
    end)
end

task.wait()

-- ==========================================
-- ⚡ MÓDULO DE RENDIMIENTO, SESIÓN, SERVER HOP Y DETECTOR DE ADMINS
-- ==========================================
do
    local SERVERS_FILE = "xcs_servers.json"

    local function optimizeSingleInstance(obj)
        if obj:IsA("BasePart") then
            if not Modules.gfxBackup[obj] then
                Modules.gfxBackup[obj] = { Material = obj.Material, Reflectance = obj.Reflectance, CastShadow = obj.CastShadow }
            end
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
            obj.CastShadow = false
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            if not Modules.gfxBackup[obj] then
                Modules.gfxBackup[obj] = { Enabled = obj.Enabled }
            end
            obj.Enabled = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            if not Modules.gfxBackup[obj] then
                Modules.gfxBackup[obj] = { Transparency = obj.Transparency }
            end
            obj.Transparency = 1
        end
    end

    function Funcs.toggleFPSBooster(state)
        Config.FPSBooster = state
        saveStore()

        if state then
            Modules.savedGfxLighting = {
                GlobalShadows = Services.Lighting.GlobalShadows,
                FogEnd = Services.Lighting.FogEnd,
                EnvironmentDiffuseScale = Services.Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Services.Lighting.EnvironmentSpecularScale,
            }
            Services.Lighting.GlobalShadows = false
            Services.Lighting.FogEnd = 9e9
            pcall(function()
                Services.Lighting.EnvironmentDiffuseScale = 0
                Services.Lighting.EnvironmentSpecularScale = 0
            end)

            task.spawn(function()
                local descendants = Services.Workspace:GetDescendants()
                for i, obj in ipairs(descendants) do
                    if not Config.FPSBooster or Runtime.hubUnloaded then break end
                    optimizeSingleInstance(obj)
                    if i % 250 == 0 then
                        task.wait()
                    end
                end
            end)

            Stealth.Disconnect(Modules.fpsDescendantConn)
            Modules.fpsDescendantConn = Services.Workspace.DescendantAdded:Connect(function(obj)
                if Config.FPSBooster and not Runtime.hubUnloaded then
                    optimizeSingleInstance(obj)
                end
            end)
        else
            Stealth.Disconnect(Modules.fpsDescendantConn)
            Modules.fpsDescendantConn = nil

            if Modules.savedGfxLighting.GlobalShadows ~= nil and not State.Fullbright and not State.NoFog then
                Services.Lighting.GlobalShadows = Modules.savedGfxLighting.GlobalShadows
                Services.Lighting.FogEnd = Modules.savedGfxLighting.FogEnd
                pcall(function()
                    Services.Lighting.EnvironmentDiffuseScale = Modules.savedGfxLighting.EnvironmentDiffuseScale
                    Services.Lighting.EnvironmentSpecularScale = Modules.savedGfxLighting.EnvironmentSpecularScale
                end)
            end

            for obj, props in pairs(Modules.gfxBackup) do
                if obj and obj.Parent then
                    for propName, origVal in pairs(props) do
                        pcall(function() obj[propName] = origVal end)
                    end
                end
            end
            Modules.gfxBackup = setmetatable({}, { __mode = "k" })
        end
    end

    HubMaid:GiveTask(LocalPlayer.Idled:Connect(function()
        if Config.AntiAFK and not Runtime.hubUnloaded then
            pcall(function()
                Services.VirtualUser:CaptureController()
                Services.VirtualUser:ClickButton2(Vector2.zero)
            end)
        end
    end))

    function Funcs.performRejoin(btn)
        local origText = btn and btn.Text or ""
        if btn then btn.Text = "⏳ Reconectando..." end
        local ok = pcall(function()
            Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
        if not ok and btn then
            btn.Text = "❌ No se pudo reconectar"
            task.wait(1.5)
            if btn and btn.Parent then btn.Text = origText end
        end
    end

    local function loadVisitedServers()
        pcall(function()
            if isfile and readfile and isfile(SERVERS_FILE) then
                local decoded = Services.HttpService:JSONDecode(readfile(SERVERS_FILE))
                if type(decoded) == "table" then
                    Modules.visitedStore = decoded
                end
            end
        end)
        local placeKey = tostring(game.PlaceId)
        if type(Modules.visitedStore[placeKey]) ~= "table" then
            Modules.visitedStore[placeKey] = {}
        end
    end

    local function saveVisitedServers()
        pcall(function()
            if writefile then
                writefile(SERVERS_FILE, Services.HttpService:JSONEncode(Modules.visitedStore))
            end
        end)
    end

    local function markServerVisited(jobId)
        if not jobId or jobId == "" then return end
        local placeKey = tostring(game.PlaceId)
        if type(Modules.visitedStore[placeKey]) ~= "table" then
            Modules.visitedStore[placeKey] = {}
        end
        Modules.visitedStore[placeKey][jobId] = true
        saveVisitedServers()
    end

    loadVisitedServers()
    markServerVisited(game.JobId)

    HubMaid:GiveTask(Services.TeleportService.TeleportInitFailed:Connect(function(_, teleportResult)
        Runtime.isHopping = false
        if Runtime.activeTpBtn and Runtime.activeTpBtn.Parent then
            local msg = "⚠️ Error TP"
            if teleportResult == Enum.TeleportResult.GameFull then
                msg = "⚠️ Lleno (772)"
            elseif teleportResult == Enum.TeleportResult.Unauthorized then
                msg = "🔒 Privado"
            end
            Runtime.activeTpBtn.Text = msg
            local btnRef, origRef = Runtime.activeTpBtn, Runtime.activeTpOrigText
            Runtime.activeTpBtn = nil
            task.delay(1.8, function()
                if btnRef and btnRef.Parent and origRef then
                    btnRef.Text = origRef
                end
            end)
        end
    end))

    function Funcs.performServerHop(btn, mode)
        if Runtime.isHopping then return end
        Runtime.isHopping = true
        local origText = btn and btn.Text or ""
        Runtime.activeTpBtn = btn
        Runtime.activeTpOrigText = origText
        local hopMode = mode or "BestPing"
        local apiOrder = (hopMode == "Asc") and "Asc" or "Desc"
        if btn then btn.Text = "🔍 Buscando mejor ping..." end

        task.spawn(function()
            local placeKey = tostring(game.PlaceId)
            local visited = Modules.visitedStore[placeKey] or {}
            local collected = {}
            local cursor = nil

            for _ = 1, 2 do
                local ok, res = pcall(function()
                    local url = string.format(
                        "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100%s",
                        game.PlaceId,
                        apiOrder,
                        cursor and ("&cursor=" .. Services.HttpService:UrlEncode(cursor)) or ""
                    )
                    return Services.HttpService:JSONDecode(game:HttpGet(url))
                end)

                if ok and res and type(res.data) == "table" then
                    for _, srv in ipairs(res.data) do
                        table.insert(collected, srv)
                    end
                    cursor = res.nextPageCursor
                    if not cursor or cursor == "" then break end
                else
                    break
                end
            end

            if #collected > 0 then
                local validServers = {}
                for _, srv in ipairs(collected) do
                    local playing = tonumber(srv.playing)
                    local maxP = tonumber(srv.maxPlayers)
                    if srv.id and srv.id ~= game.JobId and playing and maxP then
                        local freeSlots = maxP - playing
                        local minFree = (hopMode == "BestPing") and 2
                            or ((maxP >= 15) and 6 or math.max(2, math.floor(maxP * 0.2)))

                        if freeSlots >= minFree and playing >= 1 then
                            local rawPing = tonumber(srv.ping)
                            srv._cleanPing = (rawPing and rawPing > 0) and rawPing or 9999
                            srv._cleanFps = tonumber(srv.fps) or 0
                            table.insert(validServers, srv)
                        end
                    end
                end

                local unvisited = {}
                for _, srv in ipairs(validServers) do
                    if not visited[srv.id] then
                        table.insert(unvisited, srv)
                    end
                end

                if #unvisited == 0 and #validServers > 0 then
                    Modules.visitedStore[placeKey] = { [game.JobId] = true }
                    saveVisitedServers()
                    unvisited = validServers
                    if btn then btn.Text = "🔄 Lista reiniciada..." end
                    task.wait(0.35)
                end

                if #unvisited > 0 then
                    table.sort(unvisited, function(a, b)
                        if a._cleanPing ~= b._cleanPing then
                            return a._cleanPing < b._cleanPing
                        end
                        return a._cleanFps > b._cleanFps
                    end)

                    local topPool = math.min(#unvisited, 3)
                    local chosen = unvisited[math.random(1, topPool)]
                    markServerVisited(chosen.id)

                    local pingTag = (chosen._cleanPing < 9999)
                        and (" • " .. math.floor(chosen._cleanPing) .. "ms")
                        or ""
                    if btn then
                        btn.Text = string.format("✅ Entrando (%d/%d%s)...", chosen.playing, chosen.maxPlayers, pingTag)
                    end

                    local tpOk = pcall(function()
                        Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.id, LocalPlayer)
                    end)
                    if tpOk then
                        task.delay(6, function()
                            if Runtime.isHopping then
                                Runtime.isHopping = false
                                if btn and btn.Parent then btn.Text = origText end
                            end
                        end)
                        return
                    end
                end
            end

            if btn then
                btn.Text = "⚠️ Sin servidores"
                task.wait(1.5)
                if btn and btn.Parent then btn.Text = origText end
            end
            Runtime.isHopping = false
        end)
    end

    -- ==========================================
    -- 🚨 DETECTOR DE ADMINS / STAFF + AUTO-HOP
    -- ==========================================
    local STAFF_KEYWORDS = {
        "admin", "mod", "staff", "dev", "owner", "creador",
        "fundador", "helper", "support", "gm", "game master", "manager"
    }
    local STAFF_ATTRS = {
        "IsAdmin", "Admin", "Moderator", "IsMod", "Staff", "IsStaff", "Developer", "IsDev"
    }

    local function isStaffRoleString(roleStr)
        if not roleStr or roleStr == "" then return false end
        local low = string.lower(tostring(roleStr))
        for _, kw in ipairs(STAFF_KEYWORDS) do
            if string.find(low, kw, 1, true) then
                return true
            end
        end
        return false
    end

    local function showAdminAlertBanner(plr, reasonText, autoHopping)
        if not UI.ScreenGui or not UI.ScreenGui.Parent then return end
        if Modules.activeAdminBanner and Modules.activeAdminBanner.Parent then
            Modules.activeAdminBanner:Destroy()
            Modules.activeAdminBanner = nil
        end

        local banner = Stealth.New("Frame", UI.ScreenGui)
        banner.AnchorPoint = Vector2.new(0.5, 0)
        banner.Position = UDim2.new(0.5, 0, 0, 14)
        banner.Size = UDim2.new(0, 290, 0, 44)
        banner.BackgroundColor3 = THEME.BgMain
        banner.BackgroundTransparency = 0.08
        banner.ZIndex = 50
        Stealth.New("UICorner", banner).CornerRadius = UDim.new(0, 9)
        UI.applyNeonStroke(banner, THEME.AccentRed, 0.1, 1.6)
        Modules.activeAdminBanner = banner

        local titleLbl = Stealth.New("TextLabel", banner)
        titleLbl.Size = UDim2.new(1, -34, 0, 18)
        titleLbl.Position = UDim2.new(0, 10, 0, 4)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "🚨 ADMIN DETECTADO: " .. plr.DisplayName
        titleLbl.TextColor3 = THEME.AccentRed
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 10
        titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left

        local subLbl = Stealth.New("TextLabel", banner)
        subLbl.Size = UDim2.new(1, -34, 0, 16)
        subLbl.Position = UDim2.new(0, 10, 0, 22)
        subLbl.BackgroundTransparency = 1
        subLbl.Text = autoHopping
            and (reasonText .. " • Cambiando de sala...")
            or (reasonText .. " (@" .. plr.Name .. ")")
        subLbl.TextColor3 = THEME.TextMain
        subLbl.Font = Enum.Font.GothamMedium
        subLbl.TextSize = 9
        subLbl.TextTruncate = Enum.TextTruncate.AtEnd
        subLbl.TextXAlignment = Enum.TextXAlignment.Left

        local closeBtn = Stealth.New("TextButton", banner)
        closeBtn.Size = UDim2.new(0, 20, 0, 20)
        closeBtn.Position = UDim2.new(1, -26, 0.5, -10)
        closeBtn.BackgroundColor3 = THEME.AccentRed
        closeBtn.Text = "✕"
        closeBtn.TextColor3 = THEME.TextMain
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 9
        Stealth.New("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
        closeBtn.MouseButton1Click:Connect(function()
            if banner and banner.Parent then banner:Destroy() end
        end)

        task.delay(9, function()
            if banner and banner.Parent then
                banner:Destroy()
            end
        end)
    end

    function Funcs.checkPlayerAdmin(plr)
        if not Config.AdminDetector or Runtime.hubUnloaded then return false end
        if not plr or plr == LocalPlayer then return false end

        task.spawn(function()
            local isAdmin = false
            local reason = ""

            if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
                isAdmin = true
                reason = "Creador del Juego"
            elseif game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
                local okRank, rank = pcall(function()
                    return plr:GetRankInGroup(game.CreatorId)
                end)
                local okRole, role = pcall(function()
                    return plr:GetRoleInGroup(game.CreatorId)
                end)
                local numRank = (okRank and tonumber(rank)) or 0
                local strRole = (okRole and tostring(role)) or ""

                if numRank >= 200 or isStaffRoleString(strRole) then
                    isAdmin = true
                    reason = (strRole ~= "" and strRole ~= "Guest")
                        and ("Rango: " .. strRole .. " (" .. numRank .. ")")
                        or ("Rango Grupo: " .. numRank)
                end
            end

            if not isAdmin then
                for _, attrName in ipairs(STAFF_ATTRS) do
                    local val = plr:GetAttribute(attrName)
                    if val == true or (type(val) == "string" and isStaffRoleString(val)) then
                        isAdmin = true
                        reason = "Atributo: " .. attrName
                        break
                    end
                end
            end

            if isAdmin and Config.AdminDetector and not Runtime.hubUnloaded then
                local alreadyNotified = Modules.detectedAdmins[plr.UserId]
                Modules.detectedAdmins[plr.UserId] = reason

                local shouldHop = (Config.AdminAutoHop == true) and not Runtime.adminAutoHopTriggered
                if not alreadyNotified or shouldHop then
                    showAdminAlertBanner(plr, reason, shouldHop)
                end

                if shouldHop then
                    Runtime.adminAutoHopTriggered = true
                    Funcs.performServerHop(nil, "BestPing")
                end
            end
        end)
    end

    function Funcs.scanAllAdmins()
        if not Config.AdminDetector then return end
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                Funcs.checkPlayerAdmin(plr)
            end
        end
    end
end

-- ==========================================
-- 🎮 MÓDULO DE FUNCIONES CORE (MOVIMIENTO, VISUALES, ESP, HITBOX, ANIMACIONES Y HEAD SIT)
-- ==========================================
do
    function Funcs.rebuildXRayFilter()
        table.clear(Modules.xrayFilterList)
        table.insert(Modules.xrayFilterList, Services.Workspace.CurrentCamera or Camera)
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

    local function getRigUniformSignature(rig)
        if not rig or typeof(rig) ~= "Instance" then return nil end

        local ok, result = pcall(function()
            for _, desc in ipairs(rig:GetDescendants()) do
                if desc:IsA("BasePart") then
                    local low = string.lower(desc.Name)
                    if string.find(low, "armband", 1, true)
                        or string.find(low, "team", 1, true)
                        or string.find(low, "chemlight", 1, true) then
                        return "part:" .. low .. ":" .. tostring(desc.BrickColor)
                    end
                end
            end
            return nil
        end)

        return ok and result or nil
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

        local myRig = Funcs.getPlayerRig and Funcs.getPlayerRig(LocalPlayer)
        local theirRig = Funcs.getPlayerRig and Funcs.getPlayerRig(plr)

        local myTag = getEntityTeamTag and getEntityTeamTag(LocalPlayer, myRig)
        local theirTag = getEntityTeamTag and getEntityTeamTag(plr, theirRig)
        if myTag ~= nil and theirTag ~= nil then
            return myTag == theirTag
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
                    local otherRig = Funcs.getPlayerRig and Funcs.getPlayerRig(other)
                    if getGameMarkerSignature(otherRig) == theirMarker then
                        sameMarkerCount += 1
                    end
                end
            end
            if totalOthers > 1 and sameMarkerCount < totalOthers then
                return true
            end
        end

        local mySig = getRigUniformSignature(myRig)
        local theirSig = getRigUniformSignature(theirRig)
        if mySig ~= nil and theirSig ~= nil then
            local distinct = {}
            local count = 0
            for _, other in ipairs(Services.Players:GetPlayers()) do
                local otherRig = Funcs.getPlayerRig and Funcs.getPlayerRig(other)
                local sig = getRigUniformSignature(otherRig)
                if sig and not distinct[sig] then
                    distinct[sig] = true
                    count += 1
                    if count >= 2 then break end
                end
            end
            if count >= 2 then
                return mySig == theirSig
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
    -- 🎯 SISTEMA ESP (WALLHACK + SOLO VISIBLES SELECCIONABLE)
    -- ==========================================
    local ENEMY_OUTLINE = Color3.fromRGB(255, 45, 85)
    local TEAM_OUTLINE  = Color3.fromRGB(0, 255, 115)
    local NPC_OUTLINE   = Color3.fromRGB(255, 185, 40)
    local OBJ_OUTLINE   = Color3.fromRGB(0, 210, 255)

    local function shouldShowESPBillboard()
        return State.ESP
            and (Config.ESPInfo ~= false)
            and (Config.ESPName ~= false or Config.ESPHealth ~= false or Config.ESPDistance ~= false)
    end

    local function getHealthHex(hum)
        if not hum or hum.MaxHealth <= 0 then return "#00DC78" end
        local pct = hum.Health / hum.MaxHealth
        if pct > 0.6 then return "#00DC78"
        elseif pct > 0.3 then return "#F0961E"
        else return "#EB4155" end
    end

    local function buildESPString(displayName, hum, dist, modeTag)
        local parts = {}
        if modeTag == "Object" then
            local safeName = string.gsub(tostring(displayName), "[<>&]", "")
            table.insert(parts, string.format('<font color="#00D2FF">📦 %s</font>', safeName))
            if dist then
                table.insert(parts, string.format('<font color="#91A0B9">%dm</font>', dist))
            end
            return table.concat(parts, ' <font color="#5A6982">•</font> ')
        end

        if Config.ESPName ~= false then
            local safeName = string.gsub(tostring(displayName), "[<>&]", "")
            local nameColor = (modeTag == "Team") and "#00FF73" or ((modeTag == "NPC") and "#FFD166" or "#F0F5FF")
            table.insert(parts, string.format('<font color="%s">%s</font>', nameColor, safeName))
        end
        if Config.ESPHealth ~= false then
            local hp = hum and math.max(0, math.floor(hum.Health + 0.5)) or 0
            table.insert(parts, string.format('<font color="%s">%d HP</font>', getHealthHex(hum), hp))
        end
        if Config.ESPDistance ~= false then
            local dText = dist and (dist .. "m") or "--m"
            table.insert(parts, string.format('<font color="#91A0B9">%s</font>', dText))
        end
        return table.concat(parts, ' <font color="#5A6982">•</font> ')
    end

    function Funcs.removeESPEntry(key)
        local entry = Modules.espEntries[key]
        if not entry then return end
        if entry.Highlight and entry.Highlight.Parent then entry.Highlight:Destroy() end
        if entry.InfoGui and entry.InfoGui.Parent then entry.InfoGui:Destroy() end
        if entry.BodyGui and entry.BodyGui.Parent then entry.BodyGui:Destroy() end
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
        if not State.ESP or not rig or not rig.Parent then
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

        local bodyGui = Stealth.New("BillboardGui", UI.ScreenGui)
        bodyGui.Adornee = torsoPart
        bodyGui.AlwaysOnTop = not isVisibleMode
        bodyGui.Size = UDim2.new(0, 14, 0, 14)
        bodyGui.MaxDistance = 3500
        bodyGui.Enabled = canSee and (not isObj) and (Config.ESPBodyMarker ~= false)

        local boxFrame = Stealth.New("Frame", bodyGui)
        boxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        boxFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        boxFrame.Size = UDim2.new(0, 10, 0, 10)
        boxFrame.BackgroundColor3 = borderCol
        boxFrame.BackgroundTransparency = 0.75
        boxFrame.BorderSizePixel = 0
        Stealth.New("UICorner", boxFrame).CornerRadius = UDim.new(0, 3)

        local boxStroke = Stealth.New("UIStroke", boxFrame)
        boxStroke.Color = borderCol
        boxStroke.Thickness = 1.4
        boxStroke.Transparency = 0

        local infoGui = Stealth.New("BillboardGui", UI.ScreenGui)
        infoGui.Adornee = headPart
        infoGui.AlwaysOnTop = isObj or (not isVisibleMode)
        infoGui.Size = UDim2.new(0, 220, 0, 22)
        infoGui.StudsOffset = isObj and Vector3.new(0, 1.5, 0) or ((headPart.Name == "Head") and Vector3.new(0, 2.1, 0) or Vector3.new(0, 3.2, 0))
        infoGui.MaxDistance = 3500
        infoGui.Enabled = canSee and (isObj or shouldShowESPBillboard())

        local pill = Stealth.New("Frame", infoGui)
        pill.AnchorPoint = Vector2.new(0.5, 0.5)
        pill.Position = UDim2.new(0.5, 0, 0.5, 0)
        pill.Size = UDim2.new(0, 0, 0, 18)
        pill.AutomaticSize = Enum.AutomaticSize.X
        pill.BackgroundColor3 = Color3.fromRGB(13, 17, 26)
        pill.BackgroundTransparency = 0.35
        pill.BorderSizePixel = 0
        Stealth.New("UICorner", pill).CornerRadius = UDim.new(1, 0)

        local pillStroke = Stealth.New("UIStroke", pill)
        pillStroke.Color = borderCol
        pillStroke.Transparency = 0.25
        pillStroke.Thickness = 1

        local pad = Stealth.New("UIPadding", pill)
        pad.PaddingLeft = UDim.new(0, 7)
        pad.PaddingRight = UDim.new(0, 7)

        local lbl = Stealth.New("TextLabel", pill)
        lbl.Size = UDim2.new(0, 0, 1, 0)
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.BackgroundTransparency = 1
        lbl.RichText = true
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
        lbl.TextStrokeTransparency = 0.65

        local hum = (not isObj) and rig:FindFirstChildOfClass("Humanoid") or nil
        local myRig = Funcs.getPlayerRig(LocalPlayer)
        local _, myTorso = getRigParts(myRig)
        local dist = (myTorso and torsoPart) and math.floor((myTorso.Position - torsoPart.Position).Magnitude) or nil
        lbl.Text = buildESPString(displayName, hum, dist, modeTag)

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

    local function ensureNPCCache()
        if Modules.npcScanInitialized then return end
        Modules.npcScanInitialized = true

        local function tryRegisterNPC(obj)
            if obj:IsA("Humanoid") then
                local model = obj.Parent
                if model and model:IsA("Model") and not Services.Players:GetPlayerFromCharacter(model) then
                    Modules.npcCache[model] = obj
                end
            end
        end

        for _, obj in ipairs(Services.Workspace:GetDescendants()) do
            tryRegisterNPC(obj)
        end

        HubMaid:GiveTask(Services.Workspace.DescendantAdded:Connect(tryRegisterNPC))
        HubMaid:GiveTask(Services.Workspace.DescendantRemoving:Connect(function(obj)
            if Modules.npcCache[obj] then
                Modules.npcCache[obj] = nil
            elseif obj:IsA("Humanoid") and obj.Parent and Modules.npcCache[obj.Parent] then
                Modules.npcCache[obj.Parent] = nil
            end
        end))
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
                            local label = ""
                            if interObj:IsA("ProximityPrompt") then
                                local objTxt = string.match(interObj.ObjectText or "", "^%s*(.-)%s*$")
                                local actTxt = string.match(interObj.ActionText or "", "^%s*(.-)%s*$")
                                if objTxt ~= "" and actTxt ~= "" then
                                    label = objTxt .. " (" .. actTxt .. ")"
                                elseif objTxt ~= "" then
                                    label = objTxt
                                elseif actTxt ~= "" then
                                    label = actTxt
                                end
                            end
                            if label == "" then
                                label = adornee.Name
                            end
                            table.insert(results, { Adornee = adornee, Label = label, Dist = math.floor(dist) })
                        end
                    end
                end
            end
        end

        table.sort(results, function(a, b) return a.Dist < b.Dist end)
        for i, item in ipairs(results) do
            item.UseHighlight = (i <= 22)
        end
        return results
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

        for model, hum in pairs(Modules.npcCache) do
            if model and model.Parent and hum and hum.Parent and hum.Health > 0 and not playerRigs[model] then
                table.insert(npcs, model)
            end
        end
        return npcs
    end

    function Funcs.refreshESPBillboards()
        if not State.ESP then return end
        local showInfo = shouldShowESPBillboard()
        local showBody = (Config.ESPBodyMarker ~= false)
        local isVisibleMode = (Config.ESPMode == "Visible")
        local myRig = Funcs.getPlayerRig(LocalPlayer)
        local _, myTorso = getRigParts(myRig)

        local activeKeys = {}

        for _, plr in ipairs(Services.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local rig = Funcs.getPlayerRig(plr)
                local shouldTrack = Funcs.shouldTrackPlayerESP(plr) and rig and rig.Parent ~= nil
                if shouldTrack then
                    activeKeys[plr] = true
                    local isMate = (Config.ESPIgnoreTeams ~= true) and Funcs.isPlayerTeammate(plr)
                    local modeTag = isMate and "Team" or "Enemy"
                    local entry = Modules.espEntries[plr]
                    local headPart, torsoPart = getRigParts(rig)

                    if not torsoPart then
                        Funcs.removeESPEntry(plr)
                    elseif not entry or entry.Rig ~= rig
                        or not entry.InfoGui or not entry.InfoGui.Parent or not entry.InfoGui.Adornee
                        or not entry.BodyGui or not entry.BodyGui.Parent or not entry.BodyGui.Adornee then
                        Funcs.applyESPToRig(plr, plr.DisplayName, rig, modeTag)
                    else
                        local borderCol = isMate and TEAM_OUTLINE or ENEMY_OUTLINE
                        local canSee = (not isVisibleMode) or isRigVisible(rig, headPart, torsoPart)

                        if entry.Highlight and entry.Highlight.Parent then
                            entry.Highlight.OutlineColor = borderCol
                            entry.Highlight.FillTransparency = 1
                            entry.Highlight.OutlineTransparency = 0
                            entry.Highlight.DepthMode = isVisibleMode and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
                            entry.Highlight.Enabled = canSee
                        end
                        if entry.BodyGui and entry.BodyGui.Parent then
                            entry.BodyGui.AlwaysOnTop = not isVisibleMode
                            entry.BodyGui.Enabled = canSee and showBody
                            entry.BoxFrame.BackgroundColor3 = borderCol
                            entry.BoxStroke.Color = borderCol
                        end
                        if entry.InfoGui and entry.InfoGui.Parent then
                            entry.InfoGui.AlwaysOnTop = not isVisibleMode
                            entry.InfoGui.Enabled = canSee and showInfo
                            entry.Stroke.Color = borderCol
                            if canSee and showInfo then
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
            local entry = Modules.espEntries[npcModel]
            local headPart, torsoPart = getRigParts(npcModel)
            if torsoPart then
                if not entry or not entry.InfoGui or not entry.InfoGui.Parent or not entry.InfoGui.Adornee then
                    Funcs.applyESPToRig(npcModel, npcModel.Name, npcModel, "NPC")
                else
                    local canSee = (not isVisibleMode) or isRigVisible(npcModel, headPart, torsoPart)
                    if entry.Highlight then
                        entry.Highlight.DepthMode = isVisibleMode and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
                        entry.Highlight.Enabled = canSee
                    end
                    entry.BodyGui.AlwaysOnTop = not isVisibleMode
                    entry.BodyGui.Enabled = canSee and showBody
                    entry.InfoGui.AlwaysOnTop = not isVisibleMode
                    entry.InfoGui.Enabled = canSee and showInfo
                    if canSee and showInfo then
                        local hum = npcModel:FindFirstChildOfClass("Humanoid")
                        local dist = (myTorso and torsoPart) and math.floor((myTorso.Position - torsoPart.Position).Magnitude) or nil
                        entry.Label.Text = buildESPString(npcModel.Name, hum, dist, "NPC")
                    end
                end
            end
        end

        for _, item in ipairs(getCachedInteractiveTargets(myTorso)) do
            local adornee = item.Adornee
            activeKeys[adornee] = true
            local entry = Modules.espEntries[adornee]
            if not entry or not entry.InfoGui or not entry.InfoGui.Parent or not entry.InfoGui.Adornee then
                Funcs.applyESPToRig(adornee, item.Label, adornee, "Object")
                entry = Modules.espEntries[adornee]
            else
                entry.InfoGui.Enabled = true
                entry.Label.Text = buildESPString(item.Label, nil, item.Dist, "Object")
            end
            if entry and entry.Highlight then
                entry.Highlight.Enabled = item.UseHighlight
            end
        end

        for key in pairs(Modules.espEntries) do
            if not activeKeys[key] then
                Funcs.removeESPEntry(key)
            end
        end
    end

    function Funcs.refreshESPAll()
        for key in pairs(Modules.espEntries) do
            Funcs.removeESPEntry(key)
        end
        if State.ESP then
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
                Funcs.refreshESPBillboards()
            end
            if State.HitboxExpander then
                Funcs.refreshAllHitboxes()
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

    -- ==========================================
    -- ⚡ SALTO INFINITO (PC + ANDROID)
    -- ==========================================
    local lastInfJumpTime = 0
    local infJumpStateConn = nil

    local function getDesiredJumpVelocity(hum)
        if not hum then return 50 end
        if hum.UseJumpPower then
            return math.max(50, hum.JumpPower or 50)
        end
        local jumpHeight = math.max(1, hum.JumpHeight or 7.2)
        return math.max(46, math.sqrt(2 * Services.Workspace.Gravity * jumpHeight))
    end

    local function triggerInfiniteJump()
        if not State.InfJump or Runtime.hubUnloaded then return end
        if Runtime.attachedPlayer or State.Fly or State.FreeCam then return end

        local now = os.clock()
        if (now - lastInfJumpTime) < 0.06 then return end
        lastInfJumpTime = now

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end
        if hum.PlatformStand or hum.Sit then return end

        pcall(function()
            hum.Sit = false
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end)

        local jumpVel = getDesiredJumpVelocity(hum)
        local curVel = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(curVel.X, jumpVel, curVel.Z)
    end

    function Funcs.bindInfJumpCharacter(char)
        Stealth.Disconnect(infJumpStateConn)
        infJumpStateConn = nil
        if not char then return end

        local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
        if not hum then return end

        infJumpStateConn = hum.StateChanged:Connect(function(oldState, newState)
            if not State.InfJump or Runtime.hubUnloaded then return end
            if Runtime.attachedPlayer or State.Fly or State.FreeCam then return end
            if (oldState == Enum.HumanoidStateType.Freefall or oldState == Enum.HumanoidStateType.Falling)
                and newState == Enum.HumanoidStateType.Jumping then
                triggerInfiniteJump()
            end
        end)
    end

    if LocalPlayer.Character then
        Funcs.bindInfJumpCharacter(LocalPlayer.Character)
    end

    function Funcs.toggleInfJump(state)
        State.InfJump = state
        Funcs.syncQuickBtnVisual("InfJump", state)
        if state and LocalPlayer.Character then
            Funcs.bindInfJumpCharacter(LocalPlayer.Character)
        end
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
            Modules.camPitch = math.asin(math.clamp(look.Y, -0.999, 0.999))
            Modules.camPos = cam.CFrame.Position

            local rightMouseDown = false

            Stealth.Disconnect(Modules.freeCamInputBeganConn)
            Modules.freeCamInputBeganConn = Services.UserInputService.InputBegan:Connect(function(input, gp)
                if not State.FreeCam or gp then return end
                if input.UserInputType == Enum.UserInputType.MouseButton2 then
                    rightMouseDown = true
                    Services.UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
                end
            end)

            Stealth.Disconnect(Modules.freeCamInputEndedConn)
            Modules.freeCamInputEndedConn = Services.UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton2 then
                    rightMouseDown = false
                    if State.FreeCam then
                        Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                    end
                end
            end)

            Stealth.Disconnect(Modules.freeCamConn)
            Modules.freeCamConn = Services.RunService.RenderStepped:Connect(function(dt)
                local activeCam = Services.Workspace.CurrentCamera
                if not State.FreeCam or not activeCam then return end

                if activeCam.CameraType ~= Enum.CameraType.Scriptable then
                    activeCam.CameraType = Enum.CameraType.Scriptable
                end

                if Services.UserInputService.KeyboardEnabled then
                    if rightMouseDown or Services.UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                        if Services.UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCurrentPosition then
                            Services.UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
                        end
                        local delta = Services.UserInputService:GetMouseDelta()
                        Modules.camYaw -= delta.X * 0.004
                        Modules.camPitch = math.clamp(Modules.camPitch - delta.Y * 0.004, math.rad(-89), math.rad(89))
                    elseif Services.UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
                        Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                    end
                end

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
                if input.UserInputType == Enum.UserInputType.Touch then
                    Modules.camYaw -= input.Delta.X * 0.005
                    Modules.camPitch = math.clamp(Modules.camPitch - input.Delta.Y * 0.005, math.rad(-89), math.rad(89))
                end
            end)
        else
            Stealth.Disconnect(Modules.freeCamConn)
            Modules.freeCamConn = nil
            Stealth.Disconnect(Modules.freeCamRotateConn)
            Modules.freeCamRotateConn = nil
            Stealth.Disconnect(Modules.freeCamInputBeganConn)
            Modules.freeCamInputBeganConn = nil
            Stealth.Disconnect(Modules.freeCamInputEndedConn)
            Modules.freeCamInputEndedConn = nil
            Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            if cam then cam.CameraType = Enum.CameraType.Custom end
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
        end
    end
end

-- ==========================================
-- 🖼️ PASO 2 DE CARGA: VENTANA Y LIBRERÍA DE COMPONENTES
-- ==========================================
do
    local mainFrame = Stealth.New("Frame", UI.ScreenGui)
    mainFrame.Size = UDim2.new(0, 275, 0, 355)
    mainFrame.Position = getSavedUDim2("MainFrame")
    mainFrame.BorderSizePixel = 0
    mainFrame.Visible = false
    Stealth.New("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
    local mainSt = UI.applyNeonStroke(mainFrame, THEME.Accent, 0.35, 1.3)

    local scaler = Stealth.New("UIScale", mainFrame)
    scaler.Scale = Config.UiScale

    local header = Stealth.New("TextButton", mainFrame)
    header.Size = UDim2.new(1, 0, 0, 32)
    header.Text = "   ◈ xcs Hub  v3.8.1"
    header.Font = Enum.Font.GothamBold
    header.TextSize = 11
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.AutoButtonColor = false
    Stealth.New("UICorner", header).CornerRadius = UDim.new(0, 12)

    local headerLine = Stealth.New("Frame", header)
    headerLine.Size = UDim2.new(1, 0, 0, 1)
    headerLine.Position = UDim2.new(0, 0, 1, -1)
    headerLine.BorderSizePixel = 0

    local function createHeaderIcon(text, offsetX, customColor)
        local btn = Stealth.New("TextButton", header)
        btn.Size = UDim2.new(0, 22, 0, 22)
        btn.Position = UDim2.new(1, offsetX, 0.5, -11)
        btn.BackgroundTransparency = 0.2
        btn.Text = text
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 10
        Stealth.New("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local st = UI.applyNeonStroke(btn, customColor or THEME.Accent, 0.4, 1)
        return btn, st
    end

    local masterBtn, masterSt = createHeaderIcon("👁️", -54)
    local minBtn, minSt       = createHeaderIcon("✕",  -28, THEME.AccentRed)

    local tabBar = Stealth.New("Frame", mainFrame)
    tabBar.Size = UDim2.new(1, -16, 0, 26)
    tabBar.Position = UDim2.new(0, 8, 0, 38)
    tabBar.BackgroundTransparency = 1

    local tabLayout = Stealth.New("UIListLayout", tabBar)
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local pagesFolder = Stealth.New("Frame", mainFrame)
    pagesFolder.Size = UDim2.new(1, 0, 1, -70)
    pagesFolder.Position = UDim2.new(0, 0, 0, 70)
    pagesFolder.BackgroundTransparency = 1

    UI.MainFrame = mainFrame
    UI.mainStroke = mainSt
    UI.UiScaler = scaler
    UI.Header = header
    UI.MasterQuickBtn = masterBtn
    UI.masterQuickStroke = masterSt
    UI.MinimizeBtn = minBtn
    UI.TabBar = tabBar
    UI.PagesFolder = pagesFolder
    UI.Tabs = {}

    registerThemeCallback(function(t)
        mainFrame.BackgroundColor3 = t.BgMain
        mainFrame.BackgroundTransparency = Config.GlassTransparency
        mainSt.Color = t.Accent
        header.BackgroundColor3 = t.BgHeader
        header.BackgroundTransparency = math.clamp(Config.GlassTransparency + 0.03, 0, 0.85)
        header.TextColor3 = t.TextMain
        headerLine.BackgroundColor3 = t.Accent
        headerLine.BackgroundTransparency = 0.65

        masterBtn.BackgroundColor3 = Runtime.quickButtonsMaster and t.AccentGreen or t.SwitchOff
        masterBtn.TextColor3 = t.TextMain
        masterSt.Color = Runtime.quickButtonsMaster and t.AccentGreen or t.Accent

        minBtn.BackgroundColor3 = t.AccentRed
        minBtn.TextColor3 = t.TextMain
        minSt.Color = t.AccentRed
    end)

    function UI.selectTab(name)
        Runtime.ActiveTabName = name
        for tabName, tabData in pairs(UI.Tabs) do
            local isSelected = (tabName == name)
            tabData.Page.Visible = isSelected
            Services.TweenService:Create(tabData.Button, TWEEN_FAST, {
                BackgroundColor3 = isSelected and THEME.Accent or THEME.BgCard,
                BackgroundTransparency = isSelected and 0.15 or 0.35,
                TextColor3 = isSelected and THEME.BgMain or THEME.TextMuted
            }):Play()
            tabData.Stroke.Color = THEME.Accent
            tabData.Stroke.Transparency = isSelected and 0.1 or 0.75
        end
    end

    function UI.CreateTab(name, icon)
        local tabBtn = Stealth.New("TextButton", tabBar)
        tabBtn.Size = UDim2.new(0.25, -3, 1, 0)
        tabBtn.Text = icon .. " " .. name
        tabBtn.Font = Enum.Font.GothamBold
        tabBtn.TextSize = 9
        tabBtn.AutoButtonColor = false
        Stealth.New("UICorner", tabBtn).CornerRadius = UDim.new(0, 7)
        local tabStroke = UI.applyNeonStroke(tabBtn, THEME.Accent, 0.75, 1)

        local page = Stealth.New("ScrollingFrame", pagesFolder)
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 2
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false

        local list = Stealth.New("UIListLayout", page)
        list.Padding = UDim.new(0, 5)
        list.SortOrder = Enum.SortOrder.LayoutOrder

        local pad = Stealth.New("UIPadding", page)
        pad.PaddingTop = UDim.new(0, 2)
        pad.PaddingBottom = UDim.new(0, 10)
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)

        local TabObj = { Page = page, Button = tabBtn, Stroke = tabStroke }
        UI.Tabs[name] = TabObj

        tabBtn.MouseButton1Click:Connect(function()
            UI.selectTab(name)
        end)

        registerThemeCallback(function(t)
            page.ScrollBarImageColor3 = t.Accent
            if Runtime.ActiveTabName == name then
                tabBtn.BackgroundColor3 = t.Accent
                tabBtn.TextColor3 = t.BgMain
            else
                tabBtn.BackgroundColor3 = t.BgCard
                tabBtn.TextColor3 = t.TextMuted
            end
            tabStroke.Color = t.Accent
        end)

        function TabObj:AddSection(titleText)
            local lbl = Stealth.New("TextLabel", page)
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "  " .. string.upper(titleText)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 8
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            registerThemeCallback(function(t) lbl.TextColor3 = t.Accent end)
            return lbl
        end

        function TabObj:AddToggle(opts)
            local card = Stealth.New("Frame", opts.Parent or page)
            card.Size = UDim2.new(1, 0, 0, 28)
            card.BackgroundTransparency = 0.25
            card.BorderSizePixel = 0
            Stealth.New("UICorner", card).CornerRadius = UDim.new(0, 8)
            local stroke = UI.applyNeonStroke(card, THEME.Accent, 0.78, 1)

            local label = Stealth.New("TextLabel", card)
            label.Size = UDim2.new(1, -52, 1, 0)
            label.Position = UDim2.new(0, 9, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = (opts.Icon and (opts.Icon .. "  ") or "") .. opts.Title
            label.Font = Enum.Font.GothamMedium
            label.TextSize = 10
            label.TextTruncate = Enum.TextTruncate.AtEnd
            label.TextXAlignment = Enum.TextXAlignment.Left

            local bg = Stealth.New("TextButton", card)
            bg.Size = UDim2.new(0, 32, 0, 16)
            bg.Position = UDim2.new(1, -40, 0.5, -8)
            bg.Text = ""
            bg.AutoButtonColor = false
            Stealth.New("UICorner", bg).CornerRadius = UDim.new(1, 0)

            local knob = Stealth.New("Frame", bg)
            knob.Size = UDim2.new(0, 12, 0, 12)
            knob.Position = UDim2.new(0, 2, 0.5, -6)
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            Stealth.New("UICorner", knob).CornerRadius = UDim.new(1, 0)

            local current = opts.Default or false

            local function updateVisual(val, skipCb)
                current = val
                Services.TweenService:Create(bg, TWEEN_FAST, {
                    BackgroundColor3 = val and THEME.AccentGreen or THEME.SwitchOff
                }):Play()
                Services.TweenService:Create(knob, TWEEN_FAST, {
                    Position = val and UDim2.new(0, 18, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
                }):Play()
                Services.TweenService:Create(card, TWEEN_FAST, {
                    BackgroundColor3 = val and THEME.BgCardOn or THEME.BgCard
                }):Play()
                Services.TweenService:Create(stroke, TWEEN_FAST, {
                    Color = val and THEME.AccentGreen or THEME.Accent,
                    Transparency = val and 0.35 or 0.78
                }):Play()

                if opts.Key then Funcs.syncQuickBtnVisual(opts.Key, val) end
                if not skipCb and opts.Callback then opts.Callback(val) end
            end

            if opts.Key then ToggleUpdaters[opts.Key] = updateVisual end

            registerThemeCallback(function(t)
                label.TextColor3 = t.TextMain
                bg.BackgroundColor3 = current and t.AccentGreen or t.SwitchOff
                card.BackgroundColor3 = current and t.BgCardOn or t.BgCard
                stroke.Color = current and t.AccentGreen or t.Accent
            end)

            bg.MouseButton1Click:Connect(function()
                local nextState = not current
                if opts.Key then State[opts.Key] = nextState end
                updateVisual(nextState, false)
            end)

            updateVisual(current, true)
            return { Set = updateVisual, Card = card, Label = label }
        end

        function TabObj:AddCollapsibleToggle(opts)
            local parentContainer = opts.Parent or page
            local mainToggle = TabObj:AddToggle(opts)
            local card = mainToggle.Card

            mainToggle.Label.Size = UDim2.new(1, -80, 1, 0)

            local arrowBtn = Stealth.New("TextButton", card)
            arrowBtn.Size = UDim2.new(0, 22, 0, 20)
            arrowBtn.Position = UDim2.new(1, -68, 0.5, -10)
            arrowBtn.BackgroundTransparency = 0.25
            arrowBtn.Text = "<"
            arrowBtn.Font = Enum.Font.GothamBold
            arrowBtn.TextSize = 11
            arrowBtn.AutoButtonColor = false
            Stealth.New("UICorner", arrowBtn).CornerRadius = UDim.new(0, 5)
            local arrowStroke = UI.applyNeonStroke(arrowBtn, THEME.Accent, 0.55, 1)

            local boxFrame = Stealth.New("Frame", parentContainer)
            boxFrame.Size = UDim2.new(1, 0, 0, 0)
            boxFrame.AutomaticSize = Enum.AutomaticSize.Y
            boxFrame.BackgroundTransparency = 0.18
            boxFrame.BorderSizePixel = 0
            boxFrame.Visible = false
            Stealth.New("UICorner", boxFrame).CornerRadius = UDim.new(0, 9)
            local boxStroke = UI.applyNeonStroke(boxFrame, THEME.Accent, 0.25, 1.3)

            local boxPad = Stealth.New("UIPadding", boxFrame)
            boxPad.PaddingTop = UDim.new(0, 6)
            boxPad.PaddingBottom = UDim.new(0, 6)
            boxPad.PaddingLeft = UDim.new(0, 6)
            boxPad.PaddingRight = UDim.new(0, 6)

            local boxLayout = Stealth.New("UIListLayout", boxFrame)
            boxLayout.Padding = UDim.new(0, 4)
            boxLayout.SortOrder = Enum.SortOrder.LayoutOrder

            local footerBtn = Stealth.New("TextButton", boxFrame)
            footerBtn.Size = UDim2.new(1, 0, 0, 18)
            footerBtn.LayoutOrder = 999
            footerBtn.BackgroundTransparency = 0.35
            footerBtn.Text = opts.CollapseText or "▲ Cerrar opciones"
            footerBtn.Font = Enum.Font.GothamBold
            footerBtn.TextSize = 8
            footerBtn.AutoButtonColor = false
            Stealth.New("UICorner", footerBtn).CornerRadius = UDim.new(0, 5)
            local footerStroke = UI.applyNeonStroke(footerBtn, THEME.Accent, 0.65, 1)

            local isExpanded = false

            local function setExpanded(state)
                isExpanded = state
                boxFrame.Visible = isExpanded and card.Visible
                Services.TweenService:Create(arrowBtn, TWEEN_FAST, {
                    Rotation = isExpanded and -90 or 0,
                    BackgroundColor3 = isExpanded and THEME.Accent or THEME.BgHeader,
                    TextColor3 = isExpanded and THEME.BgMain or THEME.Accent
                }):Play()
                arrowStroke.Transparency = isExpanded and 0.15 or 0.55
            end

            arrowBtn.MouseButton1Click:Connect(function()
                setExpanded(not isExpanded)
            end)
            footerBtn.MouseButton1Click:Connect(function()
                setExpanded(false)
            end)

            registerThemeCallback(function(t)
                arrowBtn.BackgroundColor3 = isExpanded and t.Accent or t.BgHeader
                arrowBtn.TextColor3 = isExpanded and t.BgMain or t.Accent
                arrowStroke.Color = t.Accent
                boxFrame.BackgroundColor3 = t.BgHeader
                boxStroke.Color = t.Accent
                footerBtn.BackgroundColor3 = t.BgCard
                footerBtn.TextColor3 = t.TextMuted
                footerStroke.Color = t.Accent
            end)

            return {
                Toggle = mainToggle,
                Container = boxFrame,
                SetExpanded = setExpanded,
                IsExpanded = function() return isExpanded end,
                SetVisible = function(vis)
                    card.Visible = vis
                    boxFrame.Visible = vis and isExpanded
                end
            }
        end

        function TabObj:AddSlider(opts)
            local card = Stealth.New("Frame", opts.Parent or page)
            card.Size = UDim2.new(1, 0, 0, 38)
            card.BackgroundTransparency = 0.25
            card.BorderSizePixel = 0
            Stealth.New("UICorner", card).CornerRadius = UDim.new(0, 8)
            local stroke = UI.applyNeonStroke(card, THEME.Accent, 0.78, 1)

            local minVal, maxVal = opts.Min, opts.Max
            local decimals = opts.Decimals or 0
            local currentVal = math.clamp(opts.Default or minVal, minVal, maxVal)

            local function formatVal(v)
                if decimals > 0 then
                    return string.format("%." .. decimals .. "f", v) .. (opts.Suffix or "")
                end
                return tostring(math.floor(v)) .. (opts.Suffix or "")
            end

            local label = Stealth.New("TextLabel", card)
            label.Size = UDim2.new(1, -18, 0, 14)
            label.Position = UDim2.new(0, 9, 0, 4)
            label.BackgroundTransparency = 1
            label.Text = opts.Title .. ": " .. formatVal(currentVal)
            label.Font = Enum.Font.GothamMedium
            label.TextSize = 9
            label.TextXAlignment = Enum.TextXAlignment.Left

            local barBg = Stealth.New("TextButton", card)
            barBg.Size = UDim2.new(1, -18, 0, 7)
            barBg.Position = UDim2.new(0, 9, 0, 23)
            barBg.Text = ""
            barBg.AutoButtonColor = false
            Stealth.New("UICorner", barBg).CornerRadius = UDim.new(1, 0)

            local fill = Stealth.New("Frame", barBg)
            fill.Size = UDim2.new((currentVal - minVal) / (maxVal - minVal), 0, 1, 0)
            Stealth.New("UICorner", fill).CornerRadius = UDim.new(1, 0)

            registerThemeCallback(function(t)
                card.BackgroundColor3 = t.BgCard
                stroke.Color = t.Accent
                label.TextColor3 = t.TextMain
                barBg.BackgroundColor3 = t.SwitchOff
                fill.BackgroundColor3 = t.Accent
            end)

            local function setSliderValue(v, triggerRelease)
                currentVal = math.clamp(v, minVal, maxVal)
                local ratio = (currentVal - minVal) / (maxVal - minVal)
                fill.Size = UDim2.new(ratio, 0, 1, 0)
                label.Text = opts.Title .. ": " .. formatVal(currentVal)
                if opts.OnChange then opts.OnChange(currentVal) end
                if triggerRelease and opts.OnRelease then opts.OnRelease(currentVal) end
            end

            local sliding = false
            local function applyInputX(screenX)
                local ratio = math.clamp((screenX - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X), 0, 1)
                local raw = minVal + (maxVal - minVal) * ratio
                local val = decimals > 0 and (math.floor(raw * (10 ^ decimals) + 0.5) / (10 ^ decimals)) or math.floor(raw + 0.5)
                setSliderValue(val, false)
            end

            barBg.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    applyInputX(input.Position.X)
                end
            end)

            HubMaid:GiveTask(Services.UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    applyInputX(input.Position.X)
                end
            end))

            HubMaid:GiveTask(Services.UserInputService.InputEnded:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                    sliding = false
                    if opts.OnRelease then opts.OnRelease(currentVal) end
                end
            end))

            return { Set = function(v) setSliderValue(v, false) end, Card = card }
        end

        function TabObj:AddKeybind(opts)
            local card = Stealth.New("Frame", page)
            card.Size = UDim2.new(1, 0, 0, 26)
            card.BackgroundTransparency = 0.25
            Stealth.New("UICorner", card).CornerRadius = UDim.new(0, 7)
            local stroke = UI.applyNeonStroke(card, THEME.Accent, 0.8, 1)

            local label = Stealth.New("TextLabel", card)
            label.Size = UDim2.new(0.58, 0, 1, 0)
            label.Position = UDim2.new(0, 9, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = opts.Title
            label.Font = Enum.Font.Gotham
            label.TextSize = 9
            label.TextTruncate = Enum.TextTruncate.AtEnd
            label.TextXAlignment = Enum.TextXAlignment.Left

            local box = Stealth.New("TextButton", card)
            box.Size = UDim2.new(0, 46, 0, 18)
            box.Position = UDim2.new(1, -76, 0.5, -9)
            box.Text = Config.Keybinds[opts.KeyName] or "None"
            box.Font = Enum.Font.GothamBold
            box.TextSize = 8
            Stealth.New("UICorner", box).CornerRadius = UDim.new(0, 5)
            local boxStroke = UI.applyNeonStroke(box, THEME.Accent, 0.5, 1)

            local clearBtn = Stealth.New("TextButton", card)
            clearBtn.Size = UDim2.new(0, 20, 0, 18)
            clearBtn.Position = UDim2.new(1, -26, 0.5, -9)
            clearBtn.Text = "✕"
            clearBtn.Font = Enum.Font.GothamBold
            clearBtn.TextSize = 8
            Stealth.New("UICorner", clearBtn).CornerRadius = UDim.new(0, 5)
            local clearStroke = UI.applyNeonStroke(clearBtn, THEME.AccentRed, 0.55, 1)

            local function refreshKeyVisual()
                local val = Config.Keybinds[opts.KeyName] or "None"
                box.Text = val
                if Runtime.listeningFor ~= opts.KeyName then
                    box.BackgroundColor3 = THEME.BgHeader
                    box.TextColor3 = (val == "None") and THEME.TextMuted or THEME.Accent
                    boxStroke.Color = THEME.Accent
                    boxStroke.Transparency = (val == "None") and 0.75 or 0.5
                end
            end

            registerThemeCallback(function(t)
                card.BackgroundColor3 = t.BgCard
                stroke.Color = t.Accent
                label.TextColor3 = t.TextMain
                clearBtn.BackgroundColor3 = t.BgHeader
                clearBtn.TextColor3 = t.AccentRed
                clearStroke.Color = t.AccentRed
                refreshKeyVisual()
            end)

            local activeConn = nil

            clearBtn.MouseButton1Click:Connect(function()
                if activeConn then activeConn:Disconnect(); activeConn = nil end
                if Runtime.listeningFor == opts.KeyName then Runtime.listeningFor = nil end
                Config.Keybinds[opts.KeyName] = "None"
                saveStore()
                refreshKeyVisual()
            end)

            box.MouseButton1Click:Connect(function()
                if Runtime.listeningFor then return end
                Runtime.listeningFor = opts.KeyName
                box.Text = "..."
                box.BackgroundColor3 = THEME.AccentAmber
                box.TextColor3 = THEME.TextMain

                activeConn = Services.UserInputService.InputBegan:Connect(function(input, gp)
                    if gp then return end
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        local kc = input.KeyCode
                        if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete or kc == Enum.KeyCode.Escape then
                            Config.Keybinds[opts.KeyName] = "None"
                        else
                            Config.Keybinds[opts.KeyName] = kc.Name
                        end
                        saveStore()
                        Runtime.listeningFor = nil
                        if activeConn then activeConn:Disconnect(); activeConn = nil end
                        refreshKeyVisual()
                    end
                end)
            end)

            return { Refresh = refreshKeyVisual }
        end

        function TabObj:AddButton(opts)
            local btn = Stealth.New("TextButton", opts.Parent or page)
            btn.Size = UDim2.new(1, 0, 0, 26)
            btn.BackgroundTransparency = 0.18
            btn.Text = opts.Title
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 9
            Stealth.New("UICorner", btn).CornerRadius = UDim.new(0, 7)
            local stroke = UI.applyNeonStroke(btn, opts.Danger and THEME.AccentRed or THEME.Accent, 0.35, 1)

            registerThemeCallback(function(t)
                btn.BackgroundColor3 = opts.Danger and t.AccentRed or t.BgCard
                btn.TextColor3 = opts.Danger and t.TextMain or t.Accent
                stroke.Color = opts.Danger and t.AccentRed or t.Accent
            end)

            btn.MouseButton1Click:Connect(function()
                if opts.Callback then opts.Callback(btn) end
            end)
            return btn
        end

        return TabObj
    end
end

task.wait()

-- ==========================================
-- 📑 PASO 3 DE CARGA: PESTAÑAS 1 Y 2 (MOV., WAYPOINTS Y VIS.)
-- ==========================================
local TabMove    = UI.CreateTab("Mov.", "🕊️")
local TabVisuals = UI.CreateTab("Vis.", "👁️")
local TabPlayers = UI.CreateTab("Jug.", "👥")
local TabConfig  = UI.CreateTab("Ajust.", "⚙️")

do
    TabMove:AddSection("Desplazamiento")

    local flyGroup = TabMove:AddCollapsibleToggle({
        Key = "Fly",
        Icon = "🕊️",
        Title = "Fly (Vuelo)",
        CollapseText = "▲ Cerrar opciones Fly",
        Callback = Funcs.toggleFly
    })
    Controls.flySlider = TabMove:AddSlider({
        Parent = flyGroup.Container,
        Title = "Velocidad Fly",
        Min = 10,
        Max = 300,
        Default = Config.FlySpeed,
        OnChange = function(v) Config.FlySpeed = v end,
        OnRelease = function() saveStore() end
    })

    TabMove:AddToggle({ Key = "Noclip",    Icon = "👻", Title = "Noclip (Atravesar)",       Callback = Funcs.toggleNoclip })
    TabMove:AddToggle({ Key = "InfJump",   Icon = "⚡", Title = "Infinite Jump",            Callback = Funcs.toggleInfJump })
    TabMove:AddToggle({ Key = "AntiVoid",  Icon = "🛡️", Title = "Anti-Void (Evitar Caída)", Callback = Funcs.toggleAntiVoid })
    TabMove:AddToggle({ Key = "AntiSeats", Icon = "🚫", Title = "Anti-Sillas del Mapa",     Callback = Funcs.toggleAntiSeats })
    if isTouchDevice then
        TabMove:AddToggle({ Key = "TPS", Icon = "📍", Title = "TPS (Toque en mapa)", Callback = function(v) State.TPS = v end })
    end
    TabMove:AddButton({ Title = "💀 Volver donde morí", Callback = Funcs.returnToDeathLocation })

    TabMove:AddSection("Waypoints del Juego")

    local WAYPOINTS_FILE = "xcs_waypoints.json"
    local placeKey = tostring(game.PlaceId)

    local function loadWaypoints()
        pcall(function()
            if isfile and readfile and isfile(WAYPOINTS_FILE) then
                local decoded = Services.HttpService:JSONDecode(readfile(WAYPOINTS_FILE))
                if type(decoded) == "table" then
                    Modules.waypointsStore = decoded
                end
            end
        end)
        if type(Modules.waypointsStore[placeKey]) ~= "table" then
            Modules.waypointsStore[placeKey] = {}
        end
    end

    local function saveWaypoints()
        pcall(function()
            if writefile then
                writefile(WAYPOINTS_FILE, Services.HttpService:JSONEncode(Modules.waypointsStore))
            end
        end)
    end

    loadWaypoints()

    local wpInputBar = Stealth.New("Frame", TabMove.Page)
    wpInputBar.Size = UDim2.new(1, 0, 0, 26)
    wpInputBar.BackgroundTransparency = 1

    local wpNameBox = Stealth.New("TextBox", wpInputBar)
    wpNameBox.Size = UDim2.new(1, -68, 1, 0)
    wpNameBox.BackgroundTransparency = 0.15
    wpNameBox.Text = ""
    wpNameBox.PlaceholderText = "Nombre (ej. Tienda)..."
    wpNameBox.Font = Enum.Font.Gotham
    wpNameBox.TextSize = 9
    wpNameBox.ClearTextOnFocus = false
    Stealth.New("UICorner", wpNameBox).CornerRadius = UDim.new(0, 6)
    local wpBoxStroke = UI.applyNeonStroke(wpNameBox, THEME.Accent, 0.65, 1)

    local wpSaveBtn = Stealth.New("TextButton", wpInputBar)
    wpSaveBtn.Size = UDim2.new(0, 64, 1, 0)
    wpSaveBtn.Position = UDim2.new(1, -64, 0, 0)
    wpSaveBtn.Text = "💾 Guardar"
    wpSaveBtn.Font = Enum.Font.GothamBold
    wpSaveBtn.TextSize = 8
    Stealth.New("UICorner", wpSaveBtn).CornerRadius = UDim.new(0, 6)
    local wpSaveStroke = UI.applyNeonStroke(wpSaveBtn, THEME.AccentGreen, 0.35, 1)

    local WaypointsListContainer = Stealth.New("Frame", TabMove.Page)
    WaypointsListContainer.Size = UDim2.new(1, 0, 0, 0)
    WaypointsListContainer.AutomaticSize = Enum.AutomaticSize.Y
    WaypointsListContainer.BackgroundTransparency = 1

    local WaypointsListLayout = Stealth.New("UIListLayout", WaypointsListContainer)
    WaypointsListLayout.Padding = UDim.new(0, 4)
    WaypointsListLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local function renderWaypointsList()
        for _, child in ipairs(WaypointsListContainer:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end

        local list = Modules.waypointsStore[placeKey] or {}
        if #list == 0 then
            local emptyLbl = Stealth.New("TextLabel", WaypointsListContainer)
            emptyLbl.Size = UDim2.new(1, 0, 0, 20)
            emptyLbl.BackgroundTransparency = 1
            emptyLbl.Text = "Sin waypoints guardados en este mapa."
            emptyLbl.TextColor3 = THEME.TextMuted
            emptyLbl.Font = Enum.Font.Gotham
            emptyLbl.TextSize = 8
            return
        end

        for idx, wp in ipairs(list) do
            local row = Stealth.New("Frame", WaypointsListContainer)
            row.Size = UDim2.new(1, 0, 0, 26)
            row.BackgroundColor3 = THEME.BgCard
            row.BackgroundTransparency = 0.25
            row.LayoutOrder = idx
            Stealth.New("UICorner", row).CornerRadius = UDim.new(0, 6)
            UI.applyNeonStroke(row, THEME.Accent, 0.78, 1)

            local titleLbl = Stealth.New("TextLabel", row)
            titleLbl.Size = UDim2.new(1, -66, 1, 0)
            titleLbl.Position = UDim2.new(0, 8, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Text = string.format("📍 %s (%d, %d, %d)", tostring(wp.name), math.floor(wp.x), math.floor(wp.y), math.floor(wp.z))
            titleLbl.TextColor3 = THEME.TextMain
            titleLbl.Font = Enum.Font.GothamMedium
            titleLbl.TextSize = 9
            titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left

            local tpBtn = Stealth.New("TextButton", row)
            tpBtn.Size = UDim2.new(0, 30, 0, 18)
            tpBtn.Position = UDim2.new(1, -56, 0.5, -9)
            tpBtn.BackgroundColor3 = THEME.Accent
            tpBtn.Text = "TP"
            tpBtn.TextColor3 = THEME.BgMain
            tpBtn.Font = Enum.Font.GothamBold
            tpBtn.TextSize = 8
            Stealth.New("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)
            tpBtn.MouseButton1Click:Connect(function()
                local cf = CFrame.new(wp.x, wp.y, wp.z)
                if wp.rx and wp.ry and wp.rz then
                    cf = cf * CFrame.fromEulerAnglesYXZ(wp.rx, wp.ry, wp.rz)
                end
                Funcs.SafeTeleport(cf)
            end)

            local delBtn = Stealth.New("TextButton", row)
            delBtn.Size = UDim2.new(0, 20, 0, 18)
            delBtn.Position = UDim2.new(1, -23, 0.5, -9)
            delBtn.BackgroundColor3 = THEME.BgHeader
            delBtn.Text = "✕"
            delBtn.TextColor3 = THEME.AccentRed
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 8
            Stealth.New("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
            UI.applyNeonStroke(delBtn, THEME.AccentRed, 0.55, 1)
            delBtn.MouseButton1Click:Connect(function()
                table.remove(Modules.waypointsStore[placeKey], idx)
                saveWaypoints()
                renderWaypointsList()
            end)
        end
    end

    wpSaveBtn.MouseButton1Click:Connect(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local list = Modules.waypointsStore[placeKey]
        local rawName = string.match(wpNameBox.Text or "", "^%s*(.-)%s*$")
        local wpName = (rawName ~= "") and rawName or ("Punto #" .. (#list + 1))

        local cf = hrp.CFrame
        local rx, ry, rz = cf:ToEulerAnglesYXZ()
        table.insert(list, {
            name = wpName,
            x = math.floor(cf.X * 10 + 0.5) / 10,
            y = math.floor(cf.Y * 10 + 0.5) / 10,
            z = math.floor(cf.Z * 10 + 0.5) / 10,
            rx = rx, ry = ry, rz = rz
        })
        wpNameBox.Text = ""
        saveWaypoints()
        renderWaypointsList()
    end)

    registerThemeCallback(function(t)
        wpNameBox.BackgroundColor3 = t.BgCard
        wpNameBox.PlaceholderColor3 = t.TextMuted
        wpNameBox.TextColor3 = t.TextMain
        wpBoxStroke.Color = t.Accent
        wpSaveBtn.BackgroundColor3 = t.BgCardOn
        wpSaveBtn.TextColor3 = t.AccentGreen
        wpSaveStroke.Color = t.AccentGreen
        renderWaypointsList()
    end)

    TabVisuals:AddSection("Cámara y Visión")
    local espGroup = TabVisuals:AddCollapsibleToggle({
        Key = "ESP",
        Icon = "🎯",
        Title = "ESP Contornos / Ítems",
        CollapseText = "▲ Cerrar opciones ESP",
        Callback = Funcs.toggleESP
    })

    Controls.espWallhackModeToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "🧱", Title = "ESP: A través de paredes", Default = (Config.ESPMode or "Wallhack") == "Wallhack",
        Callback = function(v)
            if v then
                Config.ESPMode = "Wallhack"
                saveStore()
                if Controls.espVisibleModeToggle then
                    Controls.espVisibleModeToggle.Set(false, true)
                end
                if not State.ESP then
                    Funcs.setFeatureState("ESP", true)
                else
                    Funcs.refreshESPBillboards()
                end
            elseif Config.ESPMode == "Wallhack" and State.ESP then
                Funcs.setFeatureState("ESP", false)
            end
        end
    })

    Controls.espVisibleModeToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "👀", Title = "ESP: Solo visibles (Sin paredes)", Default = Config.ESPMode == "Visible",
        Callback = function(v)
            if v then
                Config.ESPMode = "Visible"
                saveStore()
                if Controls.espWallhackModeToggle then
                    Controls.espWallhackModeToggle.Set(false, true)
                end
                if not State.ESP then
                    Funcs.setFeatureState("ESP", true)
                else
                    Funcs.refreshESPBillboards()
                end
            elseif Config.ESPMode == "Visible" and State.ESP then
                Funcs.setFeatureState("ESP", false)
            end
        end
    })

    Controls.espEnemiesToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "⚔️", Title = "ESP: Marcar Enemigos (Rojo)", Default = Config.ESPEnemies ~= false,
        Callback = function(v) Config.ESPEnemies = v; saveStore(); Funcs.refreshESPAll() end
    })
    Controls.espTeammatesToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "🛡️", Title = "ESP: Marcar Compañeros (Verde)", Default = Config.ESPTeammates ~= false,
        Callback = function(v) Config.ESPTeammates = v; saveStore(); Funcs.refreshESPAll() end
    })
    Controls.espIgnoreTeamsToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "🌐", Title = "ESP: Ignorar Equipos (Todos)", Default = Config.ESPIgnoreTeams == true,
        Callback = function(v) Config.ESPIgnoreTeams = v; saveStore(); Funcs.refreshESPAll() end
    })
    Controls.espNpcsToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "🤖", Title = "ESP: Incluir Bots / NPCs", Default = Config.ESPNPCs == true,
        Callback = function(v) Config.ESPNPCs = v; saveStore(); Funcs.refreshESPAll() end
    })
    Controls.espInteractivesToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "📦", Title = "ESP: Ítems / Interactivos", Default = Config.ESPInteractives == true,
        Callback = function(v) Config.ESPInteractives = v; saveStore(); Funcs.refreshESPAll() end
    })
    Controls.espInteractiveRangeSlider = TabVisuals:AddSlider({
        Parent = espGroup.Container,
        Title = "Rango Ítems ESP", Min = 30, Max = 500, Default = Config.ESPInteractiveRange or 200, Suffix = " st",
        OnChange = function(v) Config.ESPInteractiveRange = v end,
        OnRelease = function() saveStore(); Funcs.refreshESPBillboards() end
    })
    Controls.espBodyMarkerToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "💠", Title = "ESP: Marcador en Cuerpo", Default = Config.ESPBodyMarker ~= false,
        Callback = function(v) Config.ESPBodyMarker = v; saveStore(); Funcs.refreshESPBillboards() end
    })
    Controls.espInfoToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "🏷️", Title = "ESP: Etiqueta Flotante", Default = Config.ESPInfo ~= false,
        Callback = function(v) Config.ESPInfo = v; saveStore(); Funcs.refreshESPBillboards() end
    })
    Controls.espNameToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "🪪", Title = "ESP: Mostrar Nombre", Default = Config.ESPName ~= false,
        Callback = function(v) Config.ESPName = v; saveStore(); Funcs.refreshESPBillboards() end
    })
    Controls.espHealthToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "❤️", Title = "ESP: Mostrar Vida (HP)", Default = Config.ESPHealth ~= false,
        Callback = function(v) Config.ESPHealth = v; saveStore(); Funcs.refreshESPBillboards() end
    })
    Controls.espDistToggle = TabVisuals:AddToggle({
        Parent = espGroup.Container,
        Icon = "📏", Title = "ESP: Mostrar Distancia (m)", Default = Config.ESPDistance ~= false,
        Callback = function(v) Config.ESPDistance = v; saveStore(); Funcs.refreshESPBillboards() end
    })

    TabVisuals:AddToggle({ Key = "Invisicam",   Icon = "👁️", Title = "Invisicam + Zoom",     Callback = Funcs.toggleInvisicam })
    TabVisuals:AddToggle({ Key = "FPXRay",      Icon = "🧱", Title = "FP X-Ray (Paredes)",   Callback = Funcs.toggleFPXRay })
    TabVisuals:AddToggle({ Key = "Fullbright",  Icon = "☀️", Title = "Fullbright",           Callback = Funcs.toggleFullbright })
    TabVisuals:AddToggle({ Key = "NoFog",       Icon = "🌫️", Title = "Anti-Niebla (No Fog)", Callback = Funcs.toggleNoFog })
    TabVisuals:AddToggle({ Key = "ThirdPerson", Icon = "🧍", Title = "Third Person Forzado", Callback = Funcs.toggleThirdPerson })

    local freeCamGroup = TabVisuals:AddCollapsibleToggle({
        Key = "FreeCam",
        Icon = "🎥",
        Title = "Free Cam",
        CollapseText = "▲ Cerrar opciones Free Cam",
        Callback = Funcs.toggleFreeCam
    })
    Controls.freeCamSlider = TabVisuals:AddSlider({
        Parent = freeCamGroup.Container,
        Title = "Velocidad Free Cam",
        Min = 10,
        Max = 300,
        Default = Config.FreeCamSpeed,
        OnChange = function(v) Config.FreeCamSpeed = v end,
        OnRelease = function() saveStore() end
    })

    TabVisuals:AddSection("Interacción y Mapa")
    TabVisuals:AddToggle({ Key = "InstantInteract", Icon = "⚡", Title = "Interactuar sin Espera", Callback = Funcs.toggleInstantInteract })

    local deleteGroup = TabVisuals:AddCollapsibleToggle({
        Key = "DeleteMode",
        Icon = "🗑️",
        Title = "Borrador de Paredes",
        CollapseText = "▲ Cerrar opciones Borrador",
        Callback = Funcs.toggleDeleteMode
    })
    TabVisuals:AddButton({
        Parent = deleteGroup.Container,
        Title = "↩️ Deshacer último borrado",
        Callback = Funcs.UndoLastDelete
    })
    TabVisuals:AddButton({
        Parent = deleteGroup.Container,
        Title = "♻️ Restaurar Paredes Borradas",
        Callback = Funcs.RestoreMap
    })
end

task.wait()

-- ==========================================
-- 👥 PASO 4 DE CARGA: PESTAÑA 3 (JUGADORES, ANIMACIONES PROPIAS, HITBOX, MUTE, HEAD SIT Y AMIGOS)
-- ==========================================
do
    local SubTabBar = Stealth.New("Frame", TabPlayers.Page)
    SubTabBar.Size = UDim2.new(1, 0, 0, 22)
    SubTabBar.BackgroundTransparency = 1

    local function makeSubTabBtn(text, posX)
        local b = Stealth.New("TextButton", SubTabBar)
        b.Size = UDim2.new(0.5, -2, 1, 0)
        b.Position = posX
        b.Text = text
        b.Font = Enum.Font.GothamBold
        b.TextSize = 8
        b.AutoButtonColor = false
        Stealth.New("UICorner", b).CornerRadius = UDim.new(0, 6)
        local st = UI.applyNeonStroke(b, THEME.Accent, 0.5, 1)
        return b, st
    end

    local SubServerBtn, subServerStroke   = makeSubTabBtn("🌐 En Servidor", UDim2.new(0, 0, 0, 0))
    local SubFriendsBtn, subFriendsStroke = makeSubTabBtn("⭐ Amigos",      UDim2.new(0.5, 2, 0, 0))

    local searchBox = Stealth.New("TextBox", TabPlayers.Page)
    searchBox.Size = UDim2.new(1, 0, 0, 24)
    searchBox.BackgroundTransparency = 0.15
    searchBox.Text = ""
    searchBox.PlaceholderText = "🔍 Buscar jugador..."
    searchBox.Font = Enum.Font.Gotham
    searchBox.TextSize = 10
    searchBox.ClearTextOnFocus = false
    Stealth.New("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
    local searchStroke = UI.applyNeonStroke(searchBox, THEME.Accent, 0.65, 1)

    local SpectateBar = Stealth.New("Frame", TabPlayers.Page)
    SpectateBar.Size = UDim2.new(1, 0, 0, 24)
    SpectateBar.BackgroundTransparency = 1

    local function makeSpecNavBtn(text, pos, size)
        local b = Stealth.New("TextButton", SpectateBar)
        b.Size = size
        b.Position = pos
        b.Text = text
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        Stealth.New("UICorner", b).CornerRadius = UDim.new(0, 6)
        local st = UI.applyNeonStroke(b, THEME.Accent, 0.5, 1)
        return b, st
    end

    local PrevSpecBtn, prevSpecStroke = makeSpecNavBtn("◀", UDim2.new(0, 0, 0, 0),      UDim2.new(0, 28, 1, 0))
    local SelfSpecBtn, selfSpecStroke = makeSpecNavBtn("🏠 Mi Cámara", UDim2.new(0, 32, 0, 0), UDim2.new(1, -64, 1, 0))
    local NextSpecBtn, nextSpecStroke = makeSpecNavBtn("▶", UDim2.new(1, -28, 0, 0),    UDim2.new(0, 28, 1, 0))

    local AttachBar = Stealth.New("Frame", TabPlayers.Page)
    AttachBar.Size = UDim2.new(1, 0, 0, 24)
    AttachBar.BackgroundTransparency = 1

    local DetachBtn = Stealth.New("TextButton", AttachBar)
    DetachBtn.Size = UDim2.new(0.40, -2, 1, 0)
    DetachBtn.Position = UDim2.new(0, 0, 0, 0)
    DetachBtn.Text = "🪑 Cabeza: Libre"
    DetachBtn.Font = Enum.Font.GothamBold
    DetachBtn.TextSize = 7
    DetachBtn.TextTruncate = Enum.TextTruncate.AtEnd
    Stealth.New("UICorner", DetachBtn).CornerRadius = UDim.new(0, 6)
    local detachStroke = UI.applyNeonStroke(DetachBtn, THEME.Accent, 0.5, 1)

    local AttachModeBtn = Stealth.New("TextButton", AttachBar)
    AttachModeBtn.Size = UDim2.new(0.30, -2, 1, 0)
    AttachModeBtn.Position = UDim2.new(0.40, 1, 0, 0)
    AttachModeBtn.Text = "🪑 Sentado"
    AttachModeBtn.Font = Enum.Font.GothamBold
    AttachModeBtn.TextSize = 7
    Stealth.New("UICorner", AttachModeBtn).CornerRadius = UDim.new(0, 6)
    local attachModeStroke = UI.applyNeonStroke(AttachModeBtn, THEME.Accent, 0.5, 1)

    local HeadPoseBtn = Stealth.New("TextButton", AttachBar)
    HeadPoseBtn.Size = UDim2.new(0.30, -1, 1, 0)
    HeadPoseBtn.Position = UDim2.new(0.70, 2, 0, 0)
    HeadPoseBtn.Text = "🧘 Pose: ON"
    HeadPoseBtn.Font = Enum.Font.GothamBold
    HeadPoseBtn.TextSize = 7
    Stealth.New("UICorner", HeadPoseBtn).CornerRadius = UDim.new(0, 6)
    local headPoseStroke = UI.applyNeonStroke(HeadPoseBtn, THEME.AccentGreen, 0.5, 1)

    local AnimBar = Stealth.New("Frame", TabPlayers.Page)
    AnimBar.Size = UDim2.new(1, 0, 0, 24)
    AnimBar.BackgroundTransparency = 1

    local AnimIdBox = Stealth.New("TextBox", AnimBar)
    AnimIdBox.Size = UDim2.new(1, -84, 1, 0)
    AnimIdBox.Position = UDim2.new(0, 0, 0, 0)
    AnimIdBox.BackgroundTransparency = 0.15
    AnimIdBox.Text = ""
    AnimIdBox.PlaceholderText = "🎭 ID Animación..."
    AnimIdBox.Font = Enum.Font.Gotham
    AnimIdBox.TextSize = 8
    AnimIdBox.ClearTextOnFocus = false
    Stealth.New("UICorner", AnimIdBox).CornerRadius = UDim.new(0, 6)
    local animBoxStroke = UI.applyNeonStroke(AnimIdBox, THEME.Accent, 0.65, 1)

    local AnimPlayBtn = Stealth.New("TextButton", AnimBar)
    AnimPlayBtn.Size = UDim2.new(0, 24, 1, 0)
    AnimPlayBtn.Position = UDim2.new(1, -81, 0, 0)
    AnimPlayBtn.Text = "▶"
    AnimPlayBtn.Font = Enum.Font.GothamBold
    AnimPlayBtn.TextSize = 8
    Stealth.New("UICorner", AnimPlayBtn).CornerRadius = UDim.new(0, 5)
    local animPlayStroke = UI.applyNeonStroke(AnimPlayBtn, THEME.AccentGreen, 0.4, 1)

    local AnimStopBtn = Stealth.New("TextButton", AnimBar)
    AnimStopBtn.Size = UDim2.new(0, 24, 1, 0)
    AnimStopBtn.Position = UDim2.new(1, -54, 0, 0)
    AnimStopBtn.Text = "⏹"
    AnimStopBtn.Font = Enum.Font.GothamBold
    AnimStopBtn.TextSize = 8
    Stealth.New("UICorner", AnimStopBtn).CornerRadius = UDim.new(0, 5)
    local animStopStroke = UI.applyNeonStroke(AnimStopBtn, THEME.AccentRed, 0.45, 1)

    local ANIM_SPEEDS = {1.0, 1.5, 2.0, 0.5}
    local animSpeedIdx = 1
    local AnimSpeedBtn = Stealth.New("TextButton", AnimBar)
    AnimSpeedBtn.Size = UDim2.new(0, 27, 1, 0)
    AnimSpeedBtn.Position = UDim2.new(1, -27, 0, 0)
    AnimSpeedBtn.Text = "1x"
    AnimSpeedBtn.Font = Enum.Font.GothamBold
    AnimSpeedBtn.TextSize = 8
    Stealth.New("UICorner", AnimSpeedBtn).CornerRadius = UDim.new(0, 5)
    local animSpeedStroke = UI.applyNeonStroke(AnimSpeedBtn, THEME.Accent, 0.5, 1)

    AnimPlayBtn.MouseButton1Click:Connect(function()
        local ok = Funcs.playCustomAnimation(AnimIdBox.Text, Modules.customAnimSpeed)
        if not ok then
            local orig = AnimIdBox.PlaceholderText
            AnimIdBox.Text = ""
            AnimIdBox.PlaceholderText = "⚠️ ID inválido"
            task.delay(1.3, function()
                if AnimIdBox and AnimIdBox.Parent then
                    AnimIdBox.PlaceholderText = orig
                end
            end)
        end
    end)

    AnimStopBtn.MouseButton1Click:Connect(function()
        Funcs.stopCustomAnimation()
    end)

    AnimSpeedBtn.MouseButton1Click:Connect(function()
        animSpeedIdx = (animSpeedIdx % #ANIM_SPEEDS) + 1
        local spd = ANIM_SPEEDS[animSpeedIdx]
        Modules.customAnimSpeed = spd
        AnimSpeedBtn.Text = tostring(spd) .. "x"
        if Modules.customAnimTrack and Modules.customAnimTrack.IsPlaying then
            pcall(function() Modules.customAnimTrack:AdjustSpeed(spd) end)
        end
    end)

    local MuteAllBtn = Stealth.New("TextButton", TabPlayers.Page)
    MuteAllBtn.Size = UDim2.new(1, 0, 0, 22)
    MuteAllBtn.BackgroundTransparency = 0.15
    MuteAllBtn.Text = "🔇 Silenciar a Todos"
    MuteAllBtn.Font = Enum.Font.GothamBold
    MuteAllBtn.TextSize = 8
    Stealth.New("UICorner", MuteAllBtn).CornerRadius = UDim.new(0, 6)
    local muteAllStroke = UI.applyNeonStroke(MuteAllBtn, THEME.Accent, 0.5, 1)

    local hitboxGroup = TabPlayers:AddCollapsibleToggle({
        Key = "HitboxExpander",
        Icon = "📦",
        Title = "Hitbox Expander",
        CollapseText = "▲ Cerrar opciones Hitbox",
        Default = false,
        Callback = Funcs.toggleHitboxExpander
    })

    Controls.hitboxSizeSlider = TabPlayers:AddSlider({
        Parent = hitboxGroup.Container,
        Title = "Tamaño Hitbox",
        Min = 2,
        Max = 25,
        Default = Config.HitboxSize or 8,
        Suffix = " st",
        OnChange = function(v)
            Config.HitboxSize = v
            Funcs.refreshAllHitboxes()
        end,
        OnRelease = function()
            saveStore()
        end
    })

    Controls.hitboxTransSlider = TabPlayers:AddSlider({
        Parent = hitboxGroup.Container,
        Title = "Transparencia Hitbox",
        Min = 0.20,
        Max = 0.95,
        Decimals = 2,
        Default = Config.HitboxTransparency or 0.70,
        OnChange = function(v)
            Config.HitboxTransparency = v
            Funcs.refreshAllHitboxes()
        end,
        OnRelease = function()
            saveStore()
        end
    })

    local RefreshFriendsBtn = Stealth.New("TextButton", TabPlayers.Page)
    RefreshFriendsBtn.Size = UDim2.new(1, 0, 0, 24)
    RefreshFriendsBtn.BackgroundTransparency = 0.15
    RefreshFriendsBtn.Text = "🔄 Actualizar Amigos Conectados"
    RefreshFriendsBtn.Font = Enum.Font.GothamBold
    RefreshFriendsBtn.TextSize = 9
    RefreshFriendsBtn.Visible = false
    Stealth.New("UICorner", RefreshFriendsBtn).CornerRadius = UDim.new(0, 6)
    local refreshFriendsStroke = UI.applyNeonStroke(RefreshFriendsBtn, THEME.Accent, 0.4, 1)

    local PlayerListContainer = Stealth.New("Frame", TabPlayers.Page)
    PlayerListContainer.Size = UDim2.new(1, 0, 0, 0)
    PlayerListContainer.AutomaticSize = Enum.AutomaticSize.Y
    PlayerListContainer.BackgroundTransparency = 1

    local PlayerListLayout = Stealth.New("UIListLayout", PlayerListContainer)
    PlayerListLayout.Padding = UDim.new(0, 4)
    PlayerListLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local FriendsListContainer = Stealth.New("Frame", TabPlayers.Page)
    FriendsListContainer.Size = UDim2.new(1, 0, 0, 0)
    FriendsListContainer.AutomaticSize = Enum.AutomaticSize.Y
    FriendsListContainer.BackgroundTransparency = 1
    FriendsListContainer.Visible = false

    local FriendsListLayout = Stealth.New("UIListLayout", FriendsListContainer)
    FriendsListLayout.Padding = UDim.new(0, 4)
    FriendsListLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local function applyAudioMuteState(plr, isMuted)
        if not plr or plr == LocalPlayer then return end
        for _, inst in ipairs(plr:GetDescendants()) do
            if inst:IsA("AudioDeviceInput") then
                pcall(function() inst.Muted = isMuted end)
            end
        end
        for _, inst in ipairs(Services.Workspace:GetDescendants()) do
            if inst:IsA("AudioDeviceInput") and inst.Player == plr then
                pcall(function() inst.Muted = isMuted end)
            end
        end
        pcall(function()
            local vci = game:GetService("VoiceChatInternal")
            if vci and vci.SubscribePause then
                vci:SubscribePause(plr.UserId, isMuted)
            end
        end)

        local function handleSound(snd)
            if snd:IsA("Sound") then
                if isMuted then
                    if Modules.originalSoundVolumes[snd] == nil then
                        Modules.originalSoundVolumes[snd] = snd.Volume
                    end
                    snd.Volume = 0
                elseif Modules.originalSoundVolumes[snd] ~= nil then
                    snd.Volume = Modules.originalSoundVolumes[snd]
                    Modules.originalSoundVolumes[snd] = nil
                end
            end
        end

        if plr.Character then
            for _, desc in ipairs(plr.Character:GetDescendants()) do
                handleSound(desc)
            end
        end
    end

    function Funcs.updateMuteVisuals()
        MuteAllBtn.BackgroundColor3 = Runtime.muteAllActive and THEME.AccentRed or THEME.BgCard
        MuteAllBtn.TextColor3 = Runtime.muteAllActive and THEME.TextMain or THEME.TextMuted
        MuteAllBtn.Text = Runtime.muteAllActive and "🔊 Quitar Silencio a Todos" or "🔇 Silenciar a Todos"
        muteAllStroke.Color = Runtime.muteAllActive and THEME.AccentRed or THEME.Accent

        for plr, data in pairs(Modules.playerCards) do
            local isMuted = Modules.mutedPlayers[plr.UserId] == true
            if data.MuteBtn then
                data.MuteBtn.BackgroundColor3 = isMuted and THEME.AccentRed or THEME.SwitchOff
                data.MuteBtn.Text = isMuted and "🔇" or "🔊"
            end
        end
    end

    function Funcs.setPlayerMuted(plr, isMuted)
        if not plr or plr == LocalPlayer then return end
        Modules.mutedPlayers[plr.UserId] = isMuted or nil

        if Modules.muteCharConns[plr] then
            Stealth.Disconnect(Modules.muteCharConns[plr])
            Modules.muteCharConns[plr] = nil
        end

        if isMuted then
            Modules.muteCharConns[plr] = plr.DescendantAdded:Connect(function(desc)
                if Modules.mutedPlayers[plr.UserId] then
                    if desc:IsA("AudioDeviceInput") then
                        pcall(function() desc.Muted = true end)
                    elseif desc:IsA("Sound") then
                        if Modules.originalSoundVolumes[desc] == nil then
                            Modules.originalSoundVolumes[desc] = desc.Volume
                        end
                        desc.Volume = 0
                    end
                end
            end)
        end

        applyAudioMuteState(plr, isMuted)
        Funcs.updateMuteVisuals()
    end

    HubMaid:GiveTask(Services.Workspace.DescendantAdded:Connect(function(desc)
        if Runtime.hubUnloaded then return end
        if desc:IsA("AudioDeviceInput") then
            task.defer(function()
                local owner = desc.Player
                if owner and (Modules.mutedPlayers[owner.UserId] or Runtime.muteAllActive) then
                    pcall(function() desc.Muted = true end)
                end
            end)
        end
    end))

    MuteAllBtn.MouseButton1Click:Connect(function()
        Runtime.muteAllActive = not Runtime.muteAllActive
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                Funcs.setPlayerMuted(plr, Runtime.muteAllActive)
            end
        end
        Funcs.updateMuteVisuals()
    end)

    function Funcs.updateAttachVisuals()
        local isAttached = (Runtime.attachedPlayer ~= nil)
        DetachBtn.BackgroundColor3 = isAttached and THEME.AccentRed or THEME.BgCard
        DetachBtn.TextColor3 = isAttached and THEME.TextMain or THEME.TextMuted
        DetachBtn.Text = isAttached and ("❌ Bajar (" .. Runtime.attachedPlayer.DisplayName .. ")") or "🪑 Cabeza: Libre"
        detachStroke.Color = isAttached and THEME.AccentRed or THEME.Accent

        AttachModeBtn.BackgroundColor3 = Runtime.attachOrbitMode and THEME.BgCardOn or THEME.BgCard
        AttachModeBtn.TextColor3 = Runtime.attachOrbitMode and THEME.AccentGreen or THEME.Accent
        AttachModeBtn.Text = Runtime.attachOrbitMode and "🪐 Orbitar" or "🪑 Sentado"
        attachModeStroke.Color = Runtime.attachOrbitMode and THEME.AccentGreen or THEME.Accent

        HeadPoseBtn.BackgroundColor3 = Runtime.headPoseEnabled and THEME.BgCardOn or THEME.BgCard
        HeadPoseBtn.TextColor3 = Runtime.headPoseEnabled and THEME.AccentGreen or THEME.AccentAmber
        HeadPoseBtn.Text = Runtime.headPoseEnabled and "🧘 Pose: ON" or "💃 Pose: OFF"
        headPoseStroke.Color = Runtime.headPoseEnabled and THEME.AccentGreen or THEME.AccentAmber

        for plr, data in pairs(Modules.playerCards) do
            local isTarget = (Runtime.attachedPlayer == plr)
            if data.HeadBtn then
                data.HeadBtn.BackgroundColor3 = isTarget and THEME.AccentGreen or THEME.SwitchOff
                data.HeadBtn.TextColor3 = isTarget and THEME.BgMain or THEME.TextMain
            end
        end
    end

    DetachBtn.MouseButton1Click:Connect(function()
        if Runtime.attachedPlayer then
            Funcs.detachPlayer(false)
        end
    end)

    AttachModeBtn.MouseButton1Click:Connect(function()
        Runtime.attachOrbitMode = not Runtime.attachOrbitMode
        Funcs.updateAttachVisuals()
    end)

    HeadPoseBtn.MouseButton1Click:Connect(function()
        Runtime.headPoseEnabled = not Runtime.headPoseEnabled
        if not Runtime.headPoseEnabled then
            cleanupSitAnimation()
        end
        Funcs.updateAttachVisuals()
    end)

    function Funcs.updatePlayersSubTabVisuals()
        local isServer = (Runtime.playersSubView == "Server")
        SubServerBtn.BackgroundColor3 = isServer and THEME.Accent or THEME.BgCard
        SubServerBtn.TextColor3 = isServer and THEME.BgMain or THEME.TextMuted
        subServerStroke.Transparency = isServer and 0.1 or 0.7

        SubFriendsBtn.BackgroundColor3 = (not isServer) and THEME.Accent or THEME.BgCard
        SubFriendsBtn.TextColor3 = (not isServer) and THEME.BgMain or THEME.TextMuted
        subFriendsStroke.Transparency = (not isServer) and 0.1 or 0.7

        SpectateBar.Visible = isServer
        AttachBar.Visible = isServer
        AnimBar.Visible = isServer
        MuteAllBtn.Visible = isServer
        hitboxGroup.SetVisible(isServer)
        PlayerListContainer.Visible = isServer
        RefreshFriendsBtn.Visible = not isServer
        FriendsListContainer.Visible = not isServer
        searchBox.PlaceholderText = isServer and "🔍 Buscar jugador en sala..." or "🔍 Buscar amigo conectado..."
    end

    function Funcs.updateSpectateVisuals()
        SelfSpecBtn.BackgroundColor3 = Runtime.spectatingPlayer and THEME.BgCardOn or THEME.BgCard
        SelfSpecBtn.TextColor3 = Runtime.spectatingPlayer and THEME.AccentGreen or THEME.TextMuted
        selfSpecStroke.Color = Runtime.spectatingPlayer and THEME.AccentGreen or THEME.Accent

        for plr, data in pairs(Modules.playerCards) do
            local isSpec = (Runtime.spectatingPlayer == plr)
            data.ViewBtn.BackgroundColor3 = isSpec and THEME.AccentGreen or THEME.SwitchOff
            data.Row.BackgroundColor3 = isSpec and THEME.BgCardOn or THEME.BgCard
            data.Stroke.Color = isSpec and THEME.AccentGreen or (data.IsFriend and Color3.fromRGB(255, 215, 0) or THEME.Accent)
            data.Stroke.Transparency = isSpec and 0.2 or 0.78
        end
    end

    function Funcs.resetSpectate()
        Runtime.spectatingPlayer = nil
        local cam = Services.Workspace.CurrentCamera
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and cam then cam.CameraSubject = hum end
        Funcs.updateSpectateVisuals()
    end

    function Funcs.spectatePlayer(targetPlayer)
        if not targetPlayer or Runtime.spectatingPlayer == targetPlayer then
            Funcs.resetSpectate()
            return
        end
        Runtime.spectatingPlayer = targetPlayer
        local cam = Services.Workspace.CurrentCamera
        local rig = Funcs.getPlayerRig(targetPlayer)
        local hum = rig and rig:FindFirstChildOfClass("Humanoid")
        if hum and cam then cam.CameraSubject = hum end
        Funcs.updateSpectateVisuals()
    end

    local function cycleSpectate(step)
        local list = {}
        for _, p in ipairs(Services.Players:GetPlayers()) do
            if p ~= LocalPlayer and Modules.playerCards[p] and Modules.playerCards[p].Row.Visible then
                table.insert(list, p)
            end
        end
        if #list == 0 then return end
        table.sort(list, function(a, b)
            return Modules.playerCards[a].Row.LayoutOrder < Modules.playerCards[b].Row.LayoutOrder
        end)

        local idx = 1
        for i, p in ipairs(list) do
            if p == Runtime.spectatingPlayer then
                idx = ((i - 1 + step) % #list) + 1
                break
            end
        end
        Funcs.spectatePlayer(list[idx])
    end

    SelfSpecBtn.MouseButton1Click:Connect(Funcs.resetSpectate)
    PrevSpecBtn.MouseButton1Click:Connect(function() cycleSpectate(-1) end)
    NextSpecBtn.MouseButton1Click:Connect(function() cycleSpectate(1) end)

    registerThemeCallback(function(t)
        searchBox.BackgroundColor3 = t.BgCard
        searchBox.PlaceholderColor3 = t.TextMuted
        searchBox.TextColor3 = t.TextMain
        searchStroke.Color = t.Accent

        AnimIdBox.BackgroundColor3 = t.BgCard
        AnimIdBox.PlaceholderColor3 = t.TextMuted
        AnimIdBox.TextColor3 = t.TextMain
        animBoxStroke.Color = t.Accent

        AnimPlayBtn.BackgroundColor3 = t.BgCardOn
        AnimPlayBtn.TextColor3 = t.AccentGreen
        animPlayStroke.Color = t.AccentGreen

        AnimStopBtn.BackgroundColor3 = t.BgCard
        AnimStopBtn.TextColor3 = t.AccentRed
        animStopStroke.Color = t.AccentRed

        AnimSpeedBtn.BackgroundColor3 = t.BgCard
        AnimSpeedBtn.TextColor3 = t.Accent
        animSpeedStroke.Color = t.Accent

        subServerStroke.Color = t.Accent
        subFriendsStroke.Color = t.Accent
        Funcs.updatePlayersSubTabVisuals()
        Funcs.updateMuteVisuals()
        Funcs.updateAttachVisuals()

        RefreshFriendsBtn.BackgroundColor3 = t.BgCard
        RefreshFriendsBtn.TextColor3 = t.Accent
        refreshFriendsStroke.Color = t.Accent

        for _, pair in ipairs({{PrevSpecBtn, prevSpecStroke}, {NextSpecBtn, nextSpecStroke}}) do
            pair[1].BackgroundColor3 = t.BgCard
            pair[1].TextColor3 = t.Accent
            pair[2].Color = t.Accent
        end
        Funcs.updateSpectateVisuals()
    end)

    local function applyPlayerFilter()
        local q = string.lower(Runtime.filterQuery)
        for plr, data in pairs(Modules.playerCards) do
            local match = (q == "")
                or string.find(string.lower(plr.DisplayName), q, 1, true)
                or string.find(string.lower(plr.Name), q, 1, true)
            data.Row.Visible = match ~= nil
        end
        for _, data in ipairs(Modules.friendCards) do
            local match = (q == "")
                or string.find(string.lower(data.DisplayName), q, 1, true)
                or string.find(string.lower(data.UserName), q, 1, true)
                or string.find(string.lower(data.Location), q, 1, true)
            data.Row.Visible = match ~= nil
        end
    end

    local function joinExperienceOrServer(btn, origLabel, placeId, gameId)
        if Runtime.isHopping then return end
        Runtime.isHopping = true
        Runtime.activeTpBtn = btn
        Runtime.activeTpOrigText = origLabel
        btn.Text = "⏳..."

        if placeId == game.PlaceId then
            task.delay(4.5, function()
                if Runtime.isHopping and Runtime.activeTpBtn == btn then
                    Runtime.isHopping = false
                    Runtime.activeTpBtn = nil
                    if btn and btn.Parent then
                        btn.Text = "⚠️ Falló"
                        task.delay(1.2, function()
                            if btn and btn.Parent then btn.Text = origLabel end
                        end)
                    end
                end
            end)

            local tpOk = pcall(function()
                if gameId and gameId ~= "" then
                    Services.TeleportService:TeleportToPlaceInstance(placeId, gameId, LocalPlayer)
                else
                    Services.TeleportService:Teleport(placeId, LocalPlayer)
                end
            end)
            if not tpOk then
                Runtime.isHopping = false
                Runtime.activeTpBtn = nil
                btn.Text = "Error"
                task.delay(1.2, function()
                    if btn and btn.Parent then btn.Text = origLabel end
                end)
            end
            return
        end

        local deepLink = (gameId and gameId ~= "")
            and string.format("roblox://experiences/start?placeId=%d&gameInstanceId=%s", placeId, gameId)
            or string.format("roblox://experiences/start?placeId=%d", placeId)

        local opened = pcall(function()
            game:GetService("LinkingService"):OpenUrl(deepLink)
        end)
        if not opened then
            opened = pcall(function()
                game:GetService("GuiService"):OpenBrowserWindow(deepLink)
            end)
        end

        if opened then
            btn.Text = "✅ Abriendo"
            task.delay(2.5, function()
                Runtime.isHopping = false
                Runtime.activeTpBtn = nil
                if btn and btn.Parent then btn.Text = origLabel end
            end)
        else
            local webUrl = string.format("https://www.roblox.com/games/%d", placeId)
            pcall(function() if setclipboard then setclipboard(webUrl) end end)
            pcall(function()
                if gameId and gameId ~= "" then
                    Services.TeleportService:TeleportToPlaceInstance(placeId, gameId, LocalPlayer)
                else
                    Services.TeleportService:Teleport(placeId, LocalPlayer)
                end
            end)
            btn.Text = "📋 Link"
            task.delay(2.0, function()
                Runtime.isHopping = false
                Runtime.activeTpBtn = nil
                if btn and btn.Parent then btn.Text = origLabel end
            end)
        end
    end

    local function refreshOnlineFriends()
        if Runtime.isRefreshingFriends then return end
        Runtime.isRefreshingFriends = true
        RefreshFriendsBtn.Text = "⏳ Cargando amigos..."

        task.spawn(function()
            for _, child in ipairs(FriendsListContainer:GetChildren()) do
                if child:IsA("GuiObject") then child:Destroy() end
            end
            table.clear(Modules.friendCards)

            local ok, onlineList = pcall(function()
                return LocalPlayer:GetFriendsOnline(200)
            end)

            if ok and type(onlineList) == "table" and #onlineList > 0 then
                table.sort(onlineList, function(a, b)
                    local pA = tonumber(a.PlaceId) or 0
                    local pB = tonumber(b.PlaceId) or 0
                    local gA = tostring(a.GameId or "")
                    local gB = tostring(b.GameId or "")
                    local scoreA = (pA > 0 and gA ~= "") and 1 or ((pA > 0) and 2 or 3)
                    local scoreB = (pB > 0 and gB ~= "") and 1 or ((pB > 0) and 2 or 3)
                    if scoreA ~= scoreB then return scoreA < scoreB end
                    return tostring(a.DisplayName or a.UserName) < tostring(b.DisplayName or b.UserName)
                end)

                for idx, f in ipairs(onlineList) do
                    local userId = tonumber(f.VisitorId) or 0
                    local dName = tostring(f.DisplayName or f.UserName or "Amigo")
                    local uName = tostring(f.UserName or "")
                    local placeId = tonumber(f.PlaceId) or 0
                    local gameId = tostring(f.GameId or "")
                    local inSameServer = (gameId ~= "" and gameId == game.JobId)
                    local canJoinInstance = (placeId > 0 and gameId ~= "" and not inSameServer)
                    local canJoinPlace = (placeId > 0 and not inSameServer)

                    local locText = tostring(f.LastLocation or "")
                    if locText == "" or locText == "Website" then
                        locText = (placeId > 0) and "En experiencia" or "En línea"
                    end

                    local row = Stealth.New("Frame", FriendsListContainer)
                    row.Size = UDim2.new(1, 0, 0, 32)
                    row.BackgroundColor3 = THEME.BgCard
                    row.BackgroundTransparency = 0.28
                    row.LayoutOrder = idx
                    Stealth.New("UICorner", row).CornerRadius = UDim.new(0, 6)
                    UI.applyNeonStroke(row, canJoinInstance and THEME.AccentGreen or THEME.Accent, 0.72, 1)

                    local thumbImg = Stealth.New("ImageLabel", row)
                    thumbImg.Size = UDim2.new(0, 22, 0, 22)
                    thumbImg.Position = UDim2.new(0, 4, 0.5, -11)
                    thumbImg.BackgroundColor3 = THEME.BgHeader
                    thumbImg.BorderSizePixel = 0
                    thumbImg.Image = ""
                    Stealth.New("UICorner", thumbImg).CornerRadius = UDim.new(1, 0)

                    if userId > 0 then
                        task.spawn(function()
                            local tOk, url = pcall(function()
                                return Services.Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                            end)
                            if thumbImg and thumbImg.Parent then
                                thumbImg.Image = (tOk and url and url ~= "") and url
                                    or ("https://www.roblox.com/headshot-thumbnail/image?userId=" .. userId .. "&width=150&height=150&format=png")
                            end
                        end)
                    end

                    local nameLbl = Stealth.New("TextLabel", row)
                    nameLbl.Size = UDim2.new(0.46, 0, 0, 14)
                    nameLbl.Position = UDim2.new(0, 30, 0, 3)
                    nameLbl.BackgroundTransparency = 1
                    nameLbl.Text = "⭐ " .. dName
                    nameLbl.TextColor3 = Color3.fromRGB(255, 215, 0)
                    nameLbl.Font = Enum.Font.GothamMedium
                    nameLbl.TextSize = 9
                    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
                    nameLbl.TextXAlignment = Enum.TextXAlignment.Left

                    local gameLbl = Stealth.New("TextLabel", row)
                    gameLbl.Size = UDim2.new(0.46, 0, 0, 11)
                    gameLbl.Position = UDim2.new(0, 30, 0, 17)
                    gameLbl.BackgroundTransparency = 1
                    gameLbl.Text = inSameServer and "✅ En tu mismo servidor" or ("🎮 " .. locText)
                    gameLbl.TextColor3 = inSameServer and THEME.AccentGreen or THEME.TextMuted
                    gameLbl.Font = Enum.Font.Gotham
                    gameLbl.TextSize = 8
                    gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
                    gameLbl.TextXAlignment = Enum.TextXAlignment.Left

                    if canJoinInstance and placeId ~= game.PlaceId then
                        local salaBtn = Stealth.New("TextButton", row)
                        salaBtn.Size = UDim2.new(0, 34, 0, 18)
                        salaBtn.Position = UDim2.new(1, -74, 0.5, -9)
                        salaBtn.BackgroundColor3 = THEME.AccentGreen
                        salaBtn.TextColor3 = THEME.BgMain
                        salaBtn.Text = "SALA"
                        salaBtn.Font = Enum.Font.GothamBold
                        salaBtn.TextSize = 7
                        Stealth.New("UICorner", salaBtn).CornerRadius = UDim.new(0, 4)
                        salaBtn.MouseButton1Click:Connect(function()
                            joinExperienceOrServer(salaBtn, "SALA", placeId, gameId)
                        end)

                        local juegoBtn = Stealth.New("TextButton", row)
                        juegoBtn.Size = UDim2.new(0, 34, 0, 18)
                        juegoBtn.Position = UDim2.new(1, -37, 0.5, -9)
                        juegoBtn.BackgroundColor3 = THEME.Accent
                        juegoBtn.TextColor3 = THEME.BgMain
                        juegoBtn.Text = "JUEGO"
                        juegoBtn.Font = Enum.Font.GothamBold
                        juegoBtn.TextSize = 7
                        Stealth.New("UICorner", juegoBtn).CornerRadius = UDim.new(0, 4)
                        juegoBtn.MouseButton1Click:Connect(function()
                            joinExperienceOrServer(juegoBtn, "JUEGO", placeId, nil)
                        end)
                    else
                        local joinBtn = Stealth.New("TextButton", row)
                        joinBtn.Size = UDim2.new(0, 52, 0, 18)
                        joinBtn.Position = UDim2.new(1, -56, 0.5, -9)
                        joinBtn.Font = Enum.Font.GothamBold
                        joinBtn.TextSize = 7
                        Stealth.New("UICorner", joinBtn).CornerRadius = UDim.new(0, 4)

                        if canJoinInstance then
                            joinBtn.BackgroundColor3 = THEME.AccentGreen
                            joinBtn.TextColor3 = THEME.BgMain
                            joinBtn.Text = "UNIRSE"
                            joinBtn.MouseButton1Click:Connect(function()
                                joinExperienceOrServer(joinBtn, "UNIRSE", placeId, gameId)
                            end)
                        elseif canJoinPlace then
                            joinBtn.BackgroundColor3 = THEME.Accent
                            joinBtn.TextColor3 = THEME.BgMain
                            joinBtn.Text = "JUEGO"
                            joinBtn.MouseButton1Click:Connect(function()
                                joinExperienceOrServer(joinBtn, "JUEGO", placeId, nil)
                            end)
                        else
                            joinBtn.BackgroundColor3 = THEME.SwitchOff
                            joinBtn.TextColor3 = THEME.TextMuted
                            joinBtn.AutoButtonColor = false
                            joinBtn.Text = inSameServer and "AQUÍ" or "ONLINE"
                        end
                    end

                    table.insert(Modules.friendCards, {
                        Row = row, DisplayName = dName, UserName = uName, Location = locText
                    })
                end
            else
                local emptyLbl = Stealth.New("TextLabel", FriendsListContainer)
                emptyLbl.Size = UDim2.new(1, 0, 0, 28)
                emptyLbl.BackgroundTransparency = 1
                emptyLbl.Text = "No hay amigos conectados en este momento."
                emptyLbl.TextColor3 = THEME.TextMuted
                emptyLbl.Font = Enum.Font.Gotham
                emptyLbl.TextSize = 9
            end

            applyPlayerFilter()
            RefreshFriendsBtn.Text = "🔄 Actualizar Amigos Conectados"
            Runtime.isRefreshingFriends = false
        end)
    end

    SubServerBtn.MouseButton1Click:Connect(function()
        Runtime.playersSubView = "Server"
        Funcs.updatePlayersSubTabVisuals()
        applyPlayerFilter()
    end)

    SubFriendsBtn.MouseButton1Click:Connect(function()
        Runtime.playersSubView = "Friends"
        Funcs.updatePlayersSubTabVisuals()
        refreshOnlineFriends()
    end)

    RefreshFriendsBtn.MouseButton1Click:Connect(refreshOnlineFriends)

    local function getRigTorso(rig)
        if not rig then return nil end
        return rig:FindFirstChild("UpperTorso")
            or rig:FindFirstChild("Torso")
            or rig:FindFirstChild("HumanoidRootPart")
            or rig.PrimaryPart
            or rig:FindFirstChildWhichIsA("BasePart", true)
    end

    function Funcs.createPlayerRow(p)
        if p == LocalPlayer or Modules.playerCards[p] then return end

        local isFriend = false
        pcall(function() isFriend = LocalPlayer:IsFriendsWith(p.UserId) end)

        Modules.playerOrderCounter += 1
        local fixedOrder = (isFriend and -100000 or 0) + Modules.playerOrderCounter

        local row = Stealth.New("Frame", PlayerListContainer)
        row.Size = UDim2.new(1, 0, 0, 30)
        row.BackgroundColor3 = THEME.BgCard
        row.BackgroundTransparency = 0.28
        row.LayoutOrder = fixedOrder
        Stealth.New("UICorner", row).CornerRadius = UDim.new(0, 6)
        local stroke = UI.applyNeonStroke(row, isFriend and Color3.fromRGB(255, 215, 0) or THEME.Accent, 0.78, 1)

        local thumbImg = Stealth.New("ImageLabel", row)
        thumbImg.Size = UDim2.new(0, 22, 0, 22)
        thumbImg.Position = UDim2.new(0, 4, 0.5, -11)
        thumbImg.BackgroundColor3 = THEME.BgHeader
        thumbImg.BorderSizePixel = 0
        thumbImg.Image = ""
        Stealth.New("UICorner", thumbImg).CornerRadius = UDim.new(1, 0)

        task.spawn(function()
            local ok, url = pcall(function()
                return Services.Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if thumbImg and thumbImg.Parent then
                thumbImg.Image = (ok and url and url ~= "") and url
                    or ("https://www.roblox.com/headshot-thumbnail/image?userId=" .. p.UserId .. "&width=150&height=150&format=png")
            end
        end)

        local nameLbl = Stealth.New("TextLabel", row)
        nameLbl.Size = UDim2.new(1, -148, 0, 14)
        nameLbl.Position = UDim2.new(0, 30, 0, 2)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = (isFriend and "⭐ " or "") .. p.DisplayName
        nameLbl.TextColor3 = isFriend and Color3.fromRGB(255, 215, 0) or THEME.TextMain
        nameLbl.Font = Enum.Font.GothamMedium
        nameLbl.TextSize = 9
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left

        local distLbl = Stealth.New("TextLabel", row)
        distLbl.Size = UDim2.new(1, -148, 0, 11)
        distLbl.Position = UDim2.new(0, 30, 0, 16)
        distLbl.BackgroundTransparency = 1
        distLbl.Text = "--- m"
        distLbl.TextColor3 = THEME.TextMuted
        distLbl.Font = Enum.Font.Gotham
        distLbl.TextSize = 8
        distLbl.TextXAlignment = Enum.TextXAlignment.Left

        local isMutedInit = (Modules.mutedPlayers[p.UserId] == true) or Runtime.muteAllActive
        local muteBtn = Stealth.New("TextButton", row)
        muteBtn.Size = UDim2.new(0, 20, 0, 18)
        muteBtn.Position = UDim2.new(1, -112, 0.5, -9)
        muteBtn.BackgroundColor3 = isMutedInit and THEME.AccentRed or THEME.SwitchOff
        muteBtn.Text = isMutedInit and "🔇" or "🔊"
        muteBtn.TextColor3 = THEME.TextMain
        muteBtn.Font = Enum.Font.GothamBold
        muteBtn.TextSize = 8
        Stealth.New("UICorner", muteBtn).CornerRadius = UDim.new(0, 4)
        muteBtn.MouseButton1Click:Connect(function()
            Funcs.setPlayerMuted(p, not (Modules.mutedPlayers[p.UserId] == true))
        end)

        local headBtn = Stealth.New("TextButton", row)
        headBtn.Size = UDim2.new(0, 26, 0, 18)
        headBtn.Position = UDim2.new(1, -89, 0.5, -9)
        headBtn.BackgroundColor3 = (Runtime.attachedPlayer == p) and THEME.AccentGreen or THEME.SwitchOff
        headBtn.Text = "HEAD"
        headBtn.TextColor3 = (Runtime.attachedPlayer == p) and THEME.BgMain or THEME.TextMain
        headBtn.Font = Enum.Font.GothamBold
        headBtn.TextSize = 7
        Stealth.New("UICorner", headBtn).CornerRadius = UDim.new(0, 4)
        headBtn.MouseButton1Click:Connect(function()
            Funcs.attachToPlayer(p)
        end)

        local tpBtn = Stealth.New("TextButton", row)
        tpBtn.Size = UDim2.new(0, 26, 0, 18)
        tpBtn.Position = UDim2.new(1, -60, 0.5, -9)
        tpBtn.BackgroundColor3 = THEME.Accent
        tpBtn.Text = "TP"
        tpBtn.TextColor3 = THEME.BgMain
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextSize = 8
        Stealth.New("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)
        tpBtn.MouseButton1Click:Connect(function()
            local rig = Funcs.getPlayerRig(p)
            local torso = getRigTorso(rig)
            if torso then Funcs.SafeTeleport(torso.CFrame + Vector3.new(0, 3.5, 0)) end
        end)

        local viewBtn = Stealth.New("TextButton", row)
        viewBtn.Size = UDim2.new(0, 30, 0, 18)
        viewBtn.Position = UDim2.new(1, -32, 0.5, -9)
        viewBtn.BackgroundColor3 = THEME.SwitchOff
        viewBtn.Text = "VIEW"
        viewBtn.TextColor3 = THEME.TextMain
        viewBtn.Font = Enum.Font.GothamBold
        viewBtn.TextSize = 7
        Stealth.New("UICorner", viewBtn).CornerRadius = UDim.new(0, 4)
        viewBtn.MouseButton1Click:Connect(function()
            Funcs.spectatePlayer(p)
        end)

        Modules.playerCards[p] = {
            Row = row, DistLabel = distLbl, MuteBtn = muteBtn, HeadBtn = headBtn,
            ViewBtn = viewBtn, Stroke = stroke, IsFriend = isFriend
        }
        if isMutedInit then Funcs.setPlayerMuted(p, true) end
        applyPlayerFilter()
    end

    for _, p in ipairs(Services.Players:GetPlayers()) do Funcs.createPlayerRow(p) end

    HubMaid:GiveTask(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Runtime.filterQuery = searchBox.Text
        applyPlayerFilter()
    end))

    task.spawn(function()
        while not Runtime.hubUnloaded do
            if UI.MainFrame.Visible and Runtime.ActiveTabName == "Jug." and Runtime.playersSubView == "Server" then
                local myRig = Funcs.getPlayerRig(LocalPlayer)
                local myTorso = getRigTorso(myRig)
                for plr, data in pairs(Modules.playerCards) do
                    local rig = Funcs.getPlayerRig(plr)
                    local tTorso = getRigTorso(rig)
                    if myTorso and tTorso then
                        local dist = math.floor((myTorso.Position - tTorso.Position).Magnitude)
                        data.DistLabel.Text = dist .. " m"
                    else
                        data.DistLabel.Text = "Fuera de rango"
                    end
                end
            end
            task.wait(0.3)
        end
    end)
end

task.wait()

-- ==========================================
-- ⚙️ PASO 5 DE CARGA: PESTAÑA 4 (AJUSTES, ADMIN DETECTOR, PERFILES Y KEYBINDS)
-- ==========================================
do
    TabConfig:AddSection("Sesión y Seguridad")

    Controls.antiAfkToggle = TabConfig:AddToggle({
        Icon = "🛡️", Title = "Anti-AFK (Evitar Kick)", Default = Config.AntiAFK ~= false,
        Callback = function(v) Config.AntiAFK = v; saveStore() end
    })

    local adminGroup = TabConfig:AddCollapsibleToggle({
        Icon = "🚨",
        Title = "Detector de Admins / Staff",
        CollapseText = "▲ Cerrar opciones Detector",
        Default = Config.AdminDetector ~= false,
        Callback = function(v)
            Config.AdminDetector = v
            saveStore()
            if v then
                Runtime.adminAutoHopTriggered = false
                Funcs.scanAllAdmins()
            end
        end
    })
    Controls.adminDetectorToggle = adminGroup.Toggle

    Controls.adminAutoHopToggle = TabConfig:AddToggle({
        Parent = adminGroup.Container,
        Icon = "⚡",
        Title = "Auto-Hop si entra Admin",
        Default = Config.AdminAutoHop == true,
        Callback = function(v)
            Config.AdminAutoHop = v
            saveStore()
            if v and Config.AdminDetector then
                Runtime.adminAutoHopTriggered = false
                Funcs.scanAllAdmins()
            end
        end
    })

    Controls.fpsBoosterToggle = TabConfig:AddToggle({
        Icon = "🚀", Title = "FPS Booster (Optimizar Gráficos)", Default = Config.FPSBooster == true,
        Callback = Funcs.toggleFPSBooster
    })

    TabConfig:AddButton({ Title = "🔁 Rejoin (Reconectar Servidor)", Callback = Funcs.performRejoin })
    TabConfig:AddButton({ Title = "⚡ Server Hop (Mejor Ping)", Callback = function(btn) Funcs.performServerHop(btn, "BestPing") end })
    TabConfig:AddButton({ Title = "🔥 Server Hop (Con Gente + Buen Ping)", Callback = function(btn) Funcs.performServerHop(btn, "Desc") end })
    TabConfig:AddButton({ Title = "🌐 Server Hop (Tranquilo + Buen Ping)", Callback = function(btn) Funcs.performServerHop(btn, "Asc") end })

    TabConfig:AddSection("Apariencia y Escala")

    local function applyThemeByName(themeName)
        if not PRESET_THEMES[themeName] then return end
        Config.Theme = themeName
        THEME = PRESET_THEMES[themeName]
        for _, fn in ipairs(ThemeCallbacks) do pcall(fn, THEME) end
        for k, v in pairs(State) do Funcs.syncQuickBtnVisual(k, v) end
        if Funcs.updateSpectateVisuals then Funcs.updateSpectateVisuals() end
        if Funcs.updateMuteVisuals then Funcs.updateMuteVisuals() end
        if Funcs.updateAttachVisuals then Funcs.updateAttachVisuals() end
        if State.HitboxExpander then Funcs.refreshAllHitboxes() end
        saveStore()
    end

    Controls.themeBtn = TabConfig:AddButton({
        Title = "🎨 Tema: " .. Config.Theme .. " (Click para cambiar)",
        Callback = function(btn)
            local idx = table.find(THEME_ORDER, Config.Theme) or 1
            local nextTheme = THEME_ORDER[(idx % #THEME_ORDER) + 1]
            applyThemeByName(nextTheme)
            btn.Text = "🎨 Tema: " .. nextTheme .. " (Click para cambiar)"
        end
    })

    Controls.scaleSlider = TabConfig:AddSlider({
        Title = "Escala de Interfaz", Min = 0.75, Max = 1.40, Decimals = 2, Suffix = "x", Default = Config.UiScale,
        OnChange = function(v) Config.UiScale = v; UI.UiScaler.Scale = v end,
        OnRelease = function() saveStore() end
    })

    Controls.glassSlider = TabConfig:AddSlider({
        Title = "Transparencia Cristal", Min = 0.0, Max = 0.55, Decimals = 2, Default = Config.GlassTransparency,
        OnChange = function(v)
            Config.GlassTransparency = v
            UI.MainFrame.BackgroundTransparency = v
            UI.MiniBtn.BackgroundTransparency = v
            UI.Header.BackgroundTransparency = math.clamp(v + 0.03, 0, 0.85)
        end,
        OnRelease = function() saveStore() end
    })

    TabConfig:AddSection("Perfiles JSON")

    local PROFILE_NAMES = {"Default", "PC", "Movil"}

    function Controls.applyAllPositionsFromConfig()
        UI.MainFrame.Position = getSavedUDim2("MainFrame")
        UI.MiniBtn.Position = getSavedUDim2("MiniBtn")
        for qName, qBtn in pairs(QuickButtons) do
            qBtn.Position = getSavedUDim2("Quick_" .. qName)
            if qName == "TPS" and not isTouchDevice then
                qBtn.Visible = false
            else
                qBtn.Visible = Runtime.quickButtonsMaster and (Config.QuickVisible[qName] ~= false)
            end
        end
    end

    local function switchProfile(profileName)
        Store.ActiveProfile = profileName
        if not Store.Profiles[profileName] then
            Store.Profiles[profileName] = buildDefaultProfile()
        end
        mergeMissing(Store.Profiles[profileName], buildDefaultProfile())
        Config = Store.Profiles[profileName]
        saveStore()

        applyThemeByName(Config.Theme)
        Controls.themeBtn.Text = "🎨 Tema: " .. Config.Theme .. " (Click para cambiar)"
        UI.UiScaler.Scale = Config.UiScale
        Controls.scaleSlider.Set(Config.UiScale)
        Controls.glassSlider.Set(Config.GlassTransparency)
        Controls.flySlider.Set(Config.FlySpeed)
        Controls.freeCamSlider.Set(Config.FreeCamSpeed)
        Controls.hitboxSizeSlider.Set(Config.HitboxSize or 8)
        Controls.hitboxTransSlider.Set(Config.HitboxTransparency or 0.70)
        Controls.antiAfkToggle.Set(Config.AntiAFK ~= false, true)
        Controls.adminDetectorToggle.Set(Config.AdminDetector ~= false, true)
        Controls.adminAutoHopToggle.Set(Config.AdminAutoHop == true, true)
        Controls.fpsBoosterToggle.Set(Config.FPSBooster == true, false)
        Controls.lockButtonsToggle.Set(Config.LockButtons == true, true)
        Controls.espWallhackModeToggle.Set((Config.ESPMode or "Wallhack") == "Wallhack", true)
        Controls.espVisibleModeToggle.Set(Config.ESPMode == "Visible", true)
        Controls.espEnemiesToggle.Set(Config.ESPEnemies ~= false, true)
        Controls.espTeammatesToggle.Set(Config.ESPTeammates ~= false, true)
        Controls.espIgnoreTeamsToggle.Set(Config.ESPIgnoreTeams == true, true)
        Controls.espNpcsToggle.Set(Config.ESPNPCs == true, true)
        Controls.espInteractivesToggle.Set(Config.ESPInteractives == true, true)
        Controls.espInteractiveRangeSlider.Set(Config.ESPInteractiveRange or 200)
        Controls.espBodyMarkerToggle.Set(Config.ESPBodyMarker ~= false, true)
        Controls.espInfoToggle.Set(Config.ESPInfo ~= false, true)
        Controls.espNameToggle.Set(Config.ESPName ~= false, true)
        Controls.espHealthToggle.Set(Config.ESPHealth ~= false, true)
        Controls.espDistToggle.Set(Config.ESPDistance ~= false, true)
        Funcs.refreshESPAll()
        Funcs.refreshAllHitboxes()
        Controls.applyAllPositionsFromConfig()
        for _, refreshFn in ipairs(Controls.keybindRefreshers) do refreshFn() end
    end

    TabConfig:AddButton({
        Title = "📁 Perfil Activo: " .. Store.ActiveProfile .. " (Cambiar)",
        Callback = function(btn)
            local idx = table.find(PROFILE_NAMES, Store.ActiveProfile) or 1
            local nextProf = PROFILE_NAMES[(idx % #PROFILE_NAMES) + 1]
            switchProfile(nextProf)
            btn.Text = "📁 Perfil Activo: " .. nextProf .. " (Cambiar)"
        end
    })

    TabConfig:AddButton({
        Title = "🔄 Resetear Posiciones del Perfil",
        Callback = function()
            Config.Positions = buildDefaultProfile().Positions
            saveStore()
            Controls.applyAllPositionsFromConfig()
        end
    })

    TabConfig:AddSection("Botones Flotantes Rápidos")

    Controls.lockButtonsToggle = TabConfig:AddToggle({
        Icon = "🔒",
        Title = "Bloquear Posición de Botones",
        Default = Config.LockButtons == true,
        Callback = function(val)
            Config.LockButtons = val
            saveStore()
        end
    })

    local quickSpecs = {
        {Key = "TPS",             Label = "Botón TPS (Toque)",     TouchOnly = true},
        {Key = "Invisicam",       Label = "Botón Invisicam (INV)"},
        {Key = "FPXRay",          Label = "Botón FP X-Ray (XRY)"},
        {Key = "ESP",             Label = "Botón ESP (ESP)"},
        {Key = "InstantInteract", Label = "Botón Sin Espera (INT)"},
        {Key = "DeleteMode",      Label = "Botón Borrador (DEL)"},
        {Key = "Noclip",          Label = "Botón Noclip (NOC)"},
        {Key = "InfJump",         Label = "Botón Inf Jump (JMP)"},
        {Key = "AntiVoid",        Label = "Botón Anti-Void (AVD)"},
        {Key = "AntiSeats",       Label = "Botón Anti-Sillas (SIT)"},
        {Key = "Fly",             Label = "Botón Fly (FLY)"},
        {Key = "FreeCam",         Label = "Botón Free Cam (CAM)"},
        {Key = "Fullbright",      Label = "Botón Fullbright (LGT)"},
        {Key = "NoFog",           Label = "Botón Anti-Niebla (FOG)"},
        {Key = "ThirdPerson",     Label = "Botón Third Person (3PS)"},
        {Key = "Restore",         Label = "Botón Restaurar (RST)"},
    }

    for _, item in ipairs(quickSpecs) do
        if not item.TouchOnly or isTouchDevice then
            TabConfig:AddToggle({
                Icon = "🔘", Title = item.Label, Default = Config.QuickVisible[item.Key] ~= false,
                Callback = function(val)
                    Config.QuickVisible[item.Key] = val
                    saveStore()
                    if QuickButtons[item.Key] then
                        QuickButtons[item.Key].Visible = val and Runtime.quickButtonsMaster
                    end
                end
            })
        end
    end

    TabConfig:AddSection("Atajos de Teclado (PC) — ✕ para quitar")
    local keybindSpecs = {
        {Title = "Tecla TP (PC)",      KeyName = "Teleport", DesktopOnly = true},
        {Title = "Tecla Invisicam",    KeyName = "Invisicam"},
        {Title = "Tecla Noclip",       KeyName = "Noclip"},
        {Title = "Tecla Anti-Void",    KeyName = "AntiVoid"},
        {Title = "Tecla Anti-Sillas",  KeyName = "AntiSeats"},
        {Title = "Tecla Fly",          KeyName = "Fly"},
        {Title = "Tecla Free Cam",     KeyName = "FreeCam"},
        {Title = "Tecla Fullbright",   KeyName = "Fullbright"},
        {Title = "Tecla Anti-Niebla",  KeyName = "NoFog"},
        {Title = "Tecla X-Ray",        KeyName = "XRay"},
        {Title = "Tecla ESP",          KeyName = "ESP"},
        {Title = "Tecla Inf Jump",     KeyName = "InfJump"},
        {Title = "Tecla Borrador",     KeyName = "Delete"},
        {Title = "Tecla Restaurar",    KeyName = "Restore"},
    }

    for _, kb in ipairs(keybindSpecs) do
        if not kb.DesktopOnly or not isTouchDevice then
            local created = TabConfig:AddKeybind(kb)
            table.insert(Controls.keybindRefreshers, created.Refresh)
        end
    end

    TabConfig:AddSection("Sistema")
    TabConfig:AddButton({
        Title = "🛑 Cerrar y Limpiar Hub (Unload)",
        Danger = true,
        Callback = unloadHub
    })
end

task.wait()

-- ==========================================
-- 🖱️ PASO 6 DE CARGA: BOTONES RÁPIDOS Y EVENTOS GLOBALES
-- ==========================================
do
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
        for name, btn in pairs(QuickButtons) do
            if name == "TPS" and not isTouchDevice then
                btn.Visible = false
            else
                btn.Visible = Runtime.quickButtonsMaster and (Config.QuickVisible[name] ~= false)
            end
        end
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

    -- 🎯 Raycast e Inputs de Alta Precisión (PC + Táctil)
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
            if not result then return nil, params end

            local hit = result.Instance
            if hit and hit:IsA("BasePart") and not hit.CanCollide and hit.Transparency >= 0.85 then
                table.insert(filter, hit)
                params.FilterDescendantsInstances = filter
                local traveled = (result.Position - currentOrigin).Magnitude
                remainingDist -= (traveled + 0.05)
                if remainingDist <= 0 then return nil, params end
                currentOrigin = result.Position + unitDir * 0.05
            else
                return result, params
            end
        end
        return nil, params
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

    local function findCeilingTop(hitPos, hitNormal, halfHeight, rayParams)
        local dirNormal = (hitNormal.Magnitude > 0.001) and hitNormal.Unit or Vector3.new(0, -1, 0)
        local probeOrigin = hitPos + (dirNormal * 0.25) + Vector3.new(0, 0.2, 0)
        local maxRoofThickness = 45

        local upHit = Services.Workspace:Raycast(probeOrigin, Vector3.new(0, maxRoofThickness, 0), rayParams)
        if upHit and upHit.Normal.Y >= 0.5 then
            return upHit.Position + Vector3.new(0, halfHeight + 0.08, 0)
        end

        local topScanStart = hitPos + Vector3.new(0, 12, 0)
        local downHit = Services.Workspace:Raycast(topScanStart, Vector3.new(0, -12.5, 0), rayParams)
        if downHit and downHit.Normal.Y >= 0.5 then
            return downHit.Position + Vector3.new(0, halfHeight + 0.08, 0)
        end

        return nil
    end

    local function findWallTopLedge(hitPos, hitNormal, halfHeight, rayParams)
        local flatNormal = Vector3.new(hitNormal.X, 0, hitNormal.Z)
        local pushDir = (flatNormal.Magnitude > 0.001) and (-flatNormal.Unit) or Vector3.zero

        local stepOffsets = { 0.8, 1.8, 3.2 }
        local scanHeights = { 10, 22, 40 }

        for _, maxUp in ipairs(scanHeights) do
            local clearProbe = Services.Workspace:Raycast(hitPos + Vector3.new(0, 0.5, 0), Vector3.new(0, maxUp, 0), rayParams)
            local allowedUp = clearProbe and math.max(1.5, clearProbe.Distance - 0.5) or maxUp

            for _, stepDist in ipairs(stepOffsets) do
                local topOrigin = hitPos + Vector3.new(0, allowedUp, 0) + (pushDir * stepDist)
                local downResult = Services.Workspace:Raycast(topOrigin, Vector3.new(0, -(allowedUp + 2.0), 0), rayParams)

                if downResult and downResult.Normal.Y >= 0.5 then
                    local candidatePos = downResult.Position + Vector3.new(0, halfHeight + 0.08, 0)

                    local headClear = Services.Workspace:Raycast(
                        candidatePos - Vector3.new(0, halfHeight * 0.5, 0),
                        Vector3.new(0, halfHeight + 1.5, 0),
                        rayParams
                    )
                    if not headClear then
                        return candidatePos
                    end
                end
            end
        end

        return nil
    end

    local function TeleportAt(screenPos, isViewportSpace)
        local ray = buildCameraRay(screenPos, isViewportSpace)
        if not ray then return end
        local result, rayParams = raycastIgnoringDeleted(ray.Origin, ray.Direction * 1500)
        if not result then return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp then return end

        local halfHeight = (hum and hum.RigType == Enum.HumanoidRigType.R6)
            and (2 + hrp.Size.Y * 0.5)
            or ((hum and hum.HipHeight or 2) + hrp.Size.Y * 0.5)

        local targetPos = nil

        if result.Normal.Y <= -0.5 or (ray.Direction.Y > 0.55 and result.Normal.Y < 0.5) then
            targetPos = findCeilingTop(result.Position, result.Normal, halfHeight, rayParams)
        end

        if not targetPos and result.Normal.Y < 0.5 then
            targetPos = findWallTopLedge(result.Position, result.Normal, halfHeight, rayParams)
        end

        if not targetPos then
            if result.Normal.Y >= 0.5 then
                targetPos = result.Position + Vector3.new(0, halfHeight + 0.05, 0)
            else
                targetPos = result.Position + (result.Normal * 1.6) + Vector3.new(0, halfHeight * 0.5, 0)
            end
        end

        Funcs.SafeTeleport(CFrame.new(targetPos) * hrp.CFrame.Rotation)
    end

    HubMaid:GiveTask(Services.UserInputService.JumpRequest:Connect(function()
        if Runtime.attachedPlayer then
            Funcs.detachPlayer(true)
            return
        end
        if State.InfJump then
            triggerInfiniteJump()
        end
    end))

    local function isKeyMatch(codeName, bindName)
        return bindName and bindName ~= "" and bindName ~= "None" and codeName == bindName
    end

    HubMaid:GiveTask(Services.UserInputService.InputBegan:Connect(function(input, gp)
        if gp or Runtime.listeningFor or Runtime.hubUnloaded then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local codeName = input.KeyCode.Name
            local kb = Config.Keybinds
            if State.InfJump and input.KeyCode == Enum.KeyCode.Space then
                triggerInfiniteJump()
            end
            if isKeyMatch(codeName, kb.Invisicam)  then Funcs.setFeatureState("Invisicam",  not State.Invisicam) end
            if isKeyMatch(codeName, kb.Noclip)     then Funcs.setFeatureState("Noclip",     not State.Noclip) end
            if isKeyMatch(codeName, kb.AntiVoid)   then Funcs.setFeatureState("AntiVoid",   not State.AntiVoid) end
            if isKeyMatch(codeName, kb.AntiSeats)  then Funcs.setFeatureState("AntiSeats",  not State.AntiSeats) end
            if isKeyMatch(codeName, kb.Fly)        then Funcs.setFeatureState("Fly",        not State.Fly) end
            if isKeyMatch(codeName, kb.FreeCam)    then Funcs.setFeatureState("FreeCam",    not State.FreeCam) end
            if isKeyMatch(codeName, kb.Fullbright) then Funcs.setFeatureState("Fullbright", not State.Fullbright) end
            if isKeyMatch(codeName, kb.NoFog)      then Funcs.setFeatureState("NoFog",      not State.NoFog) end
            if isKeyMatch(codeName, kb.XRay)       then Funcs.setFeatureState("FPXRay",     not State.FPXRay) end
            if isKeyMatch(codeName, kb.ESP)        then Funcs.setFeatureState("ESP",        not State.ESP) end
            if isKeyMatch(codeName, kb.InfJump)    then Funcs.setFeatureState("InfJump",    not State.InfJump) end
            if isKeyMatch(codeName, kb.Restore)    then Funcs.RestoreMap() end
            if isKeyMatch(codeName, kb.Teleport)   then TeleportAt(Services.UserInputService:GetMouseLocation(), true) end
            if isKeyMatch(codeName, kb.Delete)     then DeletePartAt(Services.UserInputService:GetMouseLocation(), true) end
        end
    end))

    local function isOverGui(guiSpacePos)
        if not UI.ScreenGui or not UI.ScreenGui.Parent then return false end
        local inset = Services.GuiService:GetGuiInset()
        local vx, vy = guiSpacePos.X + inset.X, guiSpacePos.Y + inset.Y

        local function isPointInside(guiObj)
            if not guiObj or not guiObj.Visible then return false end
            local absPos = guiObj.AbsolutePosition
            local absSize = guiObj.AbsoluteSize
            return vx >= absPos.X and vx <= (absPos.X + absSize.X)
               and vy >= absPos.Y and vy <= (absPos.Y + absSize.Y)
        end

        if isPointInside(UI.MainFrame) or isPointInside(UI.MiniBtn) then
            return true
        end
        for _, qBtn in pairs(QuickButtons) do
            if isPointInside(qBtn) then
                return true
            end
        end
        return false
    end

    local touchState = { active = false, startTime = 0, isCameraDrag = false, startPos = Vector2.zero }
    HubMaid:GiveTask(Services.UserInputService.InputBegan:Connect(function(input, gp)
        if gp or Runtime.hubUnloaded then return end
        if input.UserInputType == Enum.UserInputType.Touch then
            local pos = Vector2.new(input.Position.X, input.Position.Y)
            if isOverGui(pos) then return end
            touchState.active = true
            touchState.startTime = os.clock()
            touchState.isCameraDrag = false
            touchState.startPos = pos
        end
    end))

    HubMaid:GiveTask(Services.UserInputService.InputChanged:Connect(function(input, gp)
        if gp or Runtime.hubUnloaded then return end
        if input.UserInputType == Enum.UserInputType.Touch and touchState.active then
            local currentPos = Vector2.new(input.Position.X, input.Position.Y)
            if (currentPos - touchState.startPos).Magnitude > 14 then
                touchState.isCameraDrag = true
            end
        end
    end))

    HubMaid:GiveTask(Services.UserInputService.InputEnded:Connect(function(input, gp)
        if gp or Runtime.hubUnloaded then return end
        if input.UserInputType == Enum.UserInputType.Touch and touchState.active then
            touchState.active = false
            if (os.clock() - touchState.startTime) < 0.4 and not touchState.isCameraDrag then
                if State.DeleteMode then
                    DeletePartAt(touchState.startPos, false)
                elseif State.TPS then
                    TeleportAt(touchState.startPos, false)
                end
            end
        end
    end))

    HubMaid:GiveTask(Services.Players.PlayerAdded:Connect(function(plr)
        Funcs.setupPlayerTracker(plr)
        Funcs.createPlayerRow(plr)
        Funcs.rebuildXRayFilter()
        Funcs.checkPlayerAdmin(plr)
    end))

    HubMaid:GiveTask(Services.Players.PlayerRemoving:Connect(function(plr)
        if Runtime.spectatingPlayer == plr then Funcs.resetSpectate() end
        if Runtime.attachedPlayer == plr then Funcs.detachPlayer(false) end
        if Modules.espCharConns[plr] then Stealth.Disconnect(Modules.espCharConns[plr]); Modules.espCharConns[plr] = nil end
        if Modules.muteCharConns[plr] then Stealth.Disconnect(Modules.muteCharConns[plr]); Modules.muteCharConns[plr] = nil end
        Funcs.removeESPEntry(plr)
        if Modules.playerCards[plr] then
            Modules.playerCards[plr].Row:Destroy()
            Modules.playerCards[plr] = nil
        end
        Funcs.rebuildXRayFilter()
    end))

    HubMaid:GiveTask(LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.3)
        Modules.customAnimTrack = nil
        Modules.customAnimInstance = nil
        Funcs.cacheCharacterParts(char)
        Funcs.bindCharacterDeathTracker(char)
        Funcs.bindInfJumpCharacter(char)
        Funcs.rebuildXRayFilter()
        if State.Noclip      then Funcs.toggleNoclip(true) end
        if State.AntiVoid    then Funcs.toggleAntiVoid(true) end
        if State.AntiSeats   then Funcs.toggleAntiSeats(true) end
        if State.Invisicam   then Funcs.toggleInvisicam(true) end
        if State.FPXRay      then Funcs.toggleFPXRay(true) end
        if State.Fullbright  then Funcs.toggleFullbright(true) end
        if State.NoFog       then Funcs.toggleNoFog(true) end
        if State.ThirdPerson then Funcs.toggleThirdPerson(true) end
        if State.Fly         then Funcs.toggleFly(true) end
    end))
end

if Config.FPSBooster then
    Funcs.toggleFPSBooster(true)
end

if Config.AdminDetector ~= false then
    Funcs.scanAllAdmins()
end

UI.selectTab("Mov.")
Runtime.isReady = true
UI.MiniBtn.Text = "xcs"
UI.MiniBtn.TextColor3 = THEME.Accent
UI.miniStroke.Color = THEME.Accent
