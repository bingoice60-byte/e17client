-- E17 Client | Operation 1 | Roblox
-- Inject via Synapse X, KRNL, Fluxus, or any getgenv() executor
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/bingoice60-byte/e17client/main/e17.lua"))()

local E17 = {}
E17.Version = "1.1.0"
E17.Game    = "Operation 1"

-- ══════════════════════════════════════════════════════════════
--  SERVICES
-- ══════════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera           = workspace.CurrentCamera
local LocalPlayer      = Players.LocalPlayer
local Mouse            = LocalPlayer:GetMouse()

-- ══════════════════════════════════════════════════════════════
--  CONFIG
-- ══════════════════════════════════════════════════════════════
local CFG = {
    ESP = {
        Enabled         = true,
        Boxes           = true,
        BoxColor        = Color3.fromRGB(255, 180, 0),
        BoxThickness    = 1,
        Names           = true,
        NameColor       = Color3.fromRGB(255, 255, 255),
        Distance        = true,
        DistColor       = Color3.fromRGB(200, 200, 200),
        MaxDistance     = 1000,
        Health          = true,
        HealthBarSide   = "Left",
        Tracers         = true,
        TracerOrigin    = "Bottom",
        TracerColor     = Color3.fromRGB(255, 180, 0),
        TracerThickness = 1,
        Skeleton        = true,
        SkeletonColor   = Color3.fromRGB(255, 255, 255),
        HeadDot         = true,
        HeadDotColor    = Color3.fromRGB(255, 80, 80),
        HeadDotRadius   = 5,
        Chams           = false,
        ChamsColor      = Color3.fromRGB(255, 180, 0),
        ChamsTransparency = 0.4,
        TeamCheck       = true,
        TeamColor       = false,
        RainbowESP      = false,
        VisibilityCheck = true,
        VisibleColor    = Color3.fromRGB(0, 255, 100),
        HiddenColor     = Color3.fromRGB(255, 80, 80),
    },

    Aimbot = {
        Enabled         = true,
        Key             = Enum.UserInputType.MouseButton2,
        Silent          = false,
        Prediction      = true,
        PredictionValue = 0.14,
        Smoothness      = 0.25,
        FOV             = 120,
        FOVVisible      = true,
        FOVColor        = Color3.fromRGB(255, 255, 255),
        FOVThickness    = 1,
        FOVCircleFilled = false,
        Target          = "Closest",
        Hitbox          = "Head",
        TeamCheck       = true,
        VisibilityCheck = false,
        TriggerBot      = false,
        TriggerDelay    = 0.08,
    },

    FOV = {
        Enabled = false,
        Value   = 90,
    },

    Misc = {
        NoclipEnabled = false,
        AutoReload    = false,
        NoRecoil      = false,
        NoSpread      = false,
        FullBright    = false,
        NoFog         = false,
        ThirdPerson   = false,
        ThirdPersonDist = 10,
        Crosshair     = false,
        CrosshairColor= Color3.fromRGB(255, 255, 255),
        CrosshairSize = 10,
        AntiAFK       = true,
        ShowFPS       = true,
        ShowPing      = true,
        SpectatorList = true,
    },

    Player = {
        WalkSpeed  = 16,
        JumpPower  = 50,
    },
}

-- ══════════════════════════════════════════════════════════════
--  LIBRARY (Rayfield)
-- ══════════════════════════════════════════════════════════════
local Library
local ok, result = pcall(function()
    return loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"
    ))()
end)
if ok then Library = result end

-- ══════════════════════════════════════════════════════════════
--  DRAWING UTILS
-- ══════════════════════════════════════════════════════════════
local function Draw(type, props)
    local d = Drawing.new(type)
    for k, v in pairs(props) do d[k] = v end
    return d
end

local function worldToViewport(pos)
    local vp, vis = Camera:WorldToViewportPoint(pos)
    return Vector2.new(vp.X, vp.Y), vp.Z, vis
end

-- ══════════════════════════════════════════════════════════════
--  RAINBOW
-- ══════════════════════════════════════════════════════════════
local rainbowHue = 0
RunService.Heartbeat:Connect(function(dt)
    rainbowHue = (rainbowHue + dt * 0.3) % 1
end)
local function rainbowColor()
    return Color3.fromHSV(rainbowHue, 1, 1)
end

-- ══════════════════════════════════════════════════════════════
--  CHARACTER UTILS
-- ══════════════════════════════════════════════════════════════
local function getChar(p)   return p and p.Character end
local function getHum(p)    local c=getChar(p); return c and c:FindFirstChildOfClass("Humanoid") end
local function getHead(p)   local c=getChar(p); return c and c:FindFirstChild("Head") end
local function getRoot(p)
    local c=getChar(p)
    return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso"))
end
local function isAlive(p)   local h=getHum(p); return h and h.Health > 0 end
local function isEnemy(p)
    if not CFG.ESP.TeamCheck then return true end
    return p.Team ~= LocalPlayer.Team
end
local function getHitPart(p)
    local c=getChar(p); if not c then return nil end
    local map={Head="Head",Neck="UpperTorso",Torso="HumanoidRootPart",
        Random=({"Head","UpperTorso","HumanoidRootPart"})[math.random(1,3)]}
    return c:FindFirstChild(map[CFG.Aimbot.Hitbox] or "Head")
end

-- ══════════════════════════════════════════════════════════════
--  SKELETON PAIRS (R15)
-- ══════════════════════════════════════════════════════════════
local SKELETON_PAIRS = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}

-- ══════════════════════════════════════════════════════════════
--  ESP OBJECTS
-- ══════════════════════════════════════════════════════════════
local ESPObjects = {}

local function newESP(player)
    local obj = {}

    obj.Box        = Draw("Square",{Visible=false,Filled=false,Color=CFG.ESP.BoxColor,Thickness=CFG.ESP.BoxThickness})
    obj.BoxOutline = Draw("Square",{Visible=false,Filled=false,Color=Color3.new(0,0,0),Thickness=CFG.ESP.BoxThickness+2})
    obj.Name       = Draw("Text",  {Visible=false,Center=true,Outline=true,Color=CFG.ESP.NameColor,Size=14,Font=Drawing.Fonts.UI})
    obj.Distance   = Draw("Text",  {Visible=false,Center=true,Outline=true,Color=CFG.ESP.DistColor,Size=12,Font=Drawing.Fonts.UI})
    obj.HealthBar  = Draw("Square",{Visible=false,Filled=true,Color=Color3.fromRGB(0,200,0)})
    obj.HealthBg   = Draw("Square",{Visible=false,Filled=true,Color=Color3.fromRGB(50,50,50)})
    obj.Tracer     = Draw("Line",  {Visible=false,Color=CFG.ESP.TracerColor,Thickness=CFG.ESP.TracerThickness})
    obj.HeadDot    = Draw("Circle",{Visible=false,Filled=true,Color=CFG.ESP.HeadDotColor,Thickness=1})
    obj.SkeletonLines = {}
    for i = 1, #SKELETON_PAIRS do
        obj.SkeletonLines[i] = Draw("Line",{Visible=false,Color=CFG.ESP.SkeletonColor,Thickness=1})
    end
    obj.Chams = Instance.new("SelectionBox")
    obj.Chams.LineThickness       = 0.05
    obj.Chams.Color3              = CFG.ESP.ChamsColor
    obj.Chams.SurfaceColor3       = CFG.ESP.ChamsColor
    obj.Chams.SurfaceTransparency = CFG.ESP.ChamsTransparency
    obj.Chams.Parent              = workspace

    function obj:remove()
        for _, d in pairs({self.Box,self.BoxOutline,self.Name,self.Distance,
            self.HealthBar,self.HealthBg,self.Tracer,self.HeadDot}) do
            d:Remove()
        end
        for _, l in pairs(self.SkeletonLines) do l:Remove() end
        self.Chams:Destroy()
    end

    function obj:update()
        local function hide()
            for _, d in pairs({self.Box,self.BoxOutline,self.Name,self.Distance,
                self.HealthBar,self.HealthBg,self.Tracer,self.HeadDot}) do
                d.Visible = false
            end
            for _, l in pairs(self.SkeletonLines) do l.Visible=false end
            self.Chams.Adornee = nil
        end

        if not CFG.ESP.Enabled or player == LocalPlayer
            or not isEnemy(player) or not isAlive(player) then
            hide(); return
        end

        local char = getChar(player)
        local root = getRoot(player)
        local head = getHead(player)
        local hum  = getHum(player)
        if not char or not root or not head or not hum then hide(); return end

        local rootPos            = root.Position
        local screenPos, depth, vis = worldToViewport(rootPos)
        local dist               = (rootPos - Camera.CFrame.Position).Magnitude

        if dist > CFG.ESP.MaxDistance or depth <= 0 then hide(); return end

        local espCol = CFG.ESP.RainbowESP    and rainbowColor()
                    or CFG.ESP.VisibilityCheck and (vis and CFG.ESP.VisibleColor or CFG.ESP.HiddenColor)
                    or (CFG.ESP.TeamColor and player.Team and player.TeamColor.Color)
                    or CFG.ESP.BoxColor

        local topSP,_,_ = worldToViewport((head.CFrame*CFrame.new(0,head.Size.Y/2+0.1,0)).Position)
        local botSP,_,_ = worldToViewport((root.CFrame*CFrame.new(0,-3,0)).Position)
        local h = math.abs(topSP.Y - botSP.Y)
        local w = h * 0.65
        local x = screenPos.X - w/2
        local y = topSP.Y
        local vp = Camera.ViewportSize

        -- Box
        if CFG.ESP.Boxes then
            self.BoxOutline.Size=Vector2.new(w+2,h+2); self.BoxOutline.Position=Vector2.new(x-1,y-1); self.BoxOutline.Visible=true
            self.Box.Size=Vector2.new(w,h); self.Box.Position=Vector2.new(x,y); self.Box.Color=espCol; self.Box.Visible=true
        else self.Box.Visible=false; self.BoxOutline.Visible=false end

        -- Name
        if CFG.ESP.Names then
            self.Name.Text=player.DisplayName; self.Name.Position=Vector2.new(screenPos.X,y-18)
            self.Name.Color=CFG.ESP.NameColor; self.Name.Visible=true
        else self.Name.Visible=false end

        -- Distance
        if CFG.ESP.Distance then
            self.Distance.Text=string.format("[%dm]",math.floor(dist/3))
            self.Distance.Position=Vector2.new(screenPos.X,y+h+2)
            self.Distance.Color=CFG.ESP.DistColor; self.Distance.Visible=true
        else self.Distance.Visible=false end

        -- Health bar
        if CFG.ESP.Health then
            local ratio = math.clamp(hum.Health/hum.MaxHealth,0,1)
            local barX  = CFG.ESP.HealthBarSide=="Left" and (x-7) or (x+w+3)
            local hpH   = h*ratio
            local hpCol = Color3.fromRGB(math.floor(255*(1-ratio)),math.floor(255*ratio),0)
            self.HealthBg.Size=Vector2.new(4,h);   self.HealthBg.Position=Vector2.new(barX,y);       self.HealthBg.Visible=true
            self.HealthBar.Size=Vector2.new(4,hpH); self.HealthBar.Position=Vector2.new(barX,y+h-hpH)
            self.HealthBar.Color=hpCol;             self.HealthBar.Visible=true
        else self.HealthBar.Visible=false; self.HealthBg.Visible=false end

        -- Tracer
        if CFG.ESP.Tracers then
            local oy = CFG.ESP.TracerOrigin=="Bottom" and vp.Y or CFG.ESP.TracerOrigin=="Top" and 0 or vp.Y/2
            self.Tracer.From=Vector2.new(vp.X/2,oy); self.Tracer.To=Vector2.new(screenPos.X,y+h)
            self.Tracer.Color=CFG.ESP.RainbowESP and rainbowColor() or CFG.ESP.TracerColor
            self.Tracer.Thickness=CFG.ESP.TracerThickness; self.Tracer.Visible=true
        else self.Tracer.Visible=false end

        -- Head dot
        if CFG.ESP.HeadDot then
            local hp,_,_=worldToViewport(head.Position)
            self.HeadDot.Position=hp; self.HeadDot.Radius=CFG.ESP.HeadDotRadius
            self.HeadDot.Color=CFG.ESP.HeadDotColor; self.HeadDot.Visible=true
        else self.HeadDot.Visible=false end

        -- Skeleton
        if CFG.ESP.Skeleton then
            for i, pair in ipairs(SKELETON_PAIRS) do
                local a=char:FindFirstChild(pair[1]); local b=char:FindFirstChild(pair[2])
                local line=self.SkeletonLines[i]
                if a and b then
                    local sp1,d1,_=worldToViewport(a.Position)
                    local sp2,d2,_=worldToViewport(b.Position)
                    if d1>0 and d2>0 then
                        line.From=sp1; line.To=sp2
                        line.Color=CFG.ESP.RainbowESP and rainbowColor() or CFG.ESP.SkeletonColor
                        line.Visible=true
                    else line.Visible=false end
                else line.Visible=false end
            end
        else for _,l in pairs(self.SkeletonLines) do l.Visible=false end end

        -- Chams
        if CFG.ESP.Chams then
            self.Chams.Adornee=char
            self.Chams.Color3=CFG.ESP.ChamsColor
            self.Chams.SurfaceColor3=CFG.ESP.ChamsColor
            self.Chams.SurfaceTransparency=CFG.ESP.ChamsTransparency
        else self.Chams.Adornee=nil end
    end

    ESPObjects[player] = obj
    return obj
end

-- ══════════════════════════════════════════════════════════════
--  AIMBOT
-- ══════════════════════════════════════════════════════════════
local AimbotTarget = nil
local FOVCircle = Draw("Circle",{
    Visible=false, Filled=false,
    Color=CFG.Aimbot.FOVColor,
    Thickness=CFG.Aimbot.FOVThickness,
    NumSides=64,
})

local function getBestTarget()
    local best, bestScore = nil, math.huge
    local vp     = Camera.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        if CFG.Aimbot.TeamCheck and not isEnemy(p) then continue end
        if not isAlive(p) then continue end
        local part = getHitPart(p); if not part then continue end
        local sp, depth, vis = worldToViewport(part.Position)
        if depth <= 0 then continue end
        if CFG.Aimbot.VisibilityCheck and not vis then continue end
        local sd = (sp - center).Magnitude
        if sd > CFG.Aimbot.FOV then continue end
        local hum   = getHum(p)
        local score = CFG.Aimbot.Target=="LowestHP" and (hum and hum.Health or math.huge) or sd
        if score < bestScore then bestScore=score; best=p end
    end
    return best
end

local triggerCooldown = 0

RunService.Heartbeat:Connect(function(dt)
    -- FOV circle
    local vp = Camera.ViewportSize
    FOVCircle.Position  = Vector2.new(vp.X/2, vp.Y/2)
    FOVCircle.Radius    = CFG.Aimbot.FOV
    FOVCircle.Visible   = CFG.Aimbot.Enabled and CFG.Aimbot.FOVVisible
    FOVCircle.Color     = CFG.Aimbot.FOVColor
    FOVCircle.Filled    = CFG.Aimbot.FOVCircleFilled

    -- FOV override
    if CFG.FOV.Enabled then
        Camera.FieldOfView = CFG.FOV.Value
    end

    if not CFG.Aimbot.Enabled then return end

    local held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

    if not held and not CFG.Aimbot.TriggerBot then return end

    AimbotTarget = getBestTarget()
    if not AimbotTarget then return end

    local part = getHitPart(AimbotTarget); if not part then return end
    local targetPos = part.Position

    if CFG.Aimbot.Prediction then
        local root = getRoot(AimbotTarget)
        if root and root:IsA("BasePart") then
            targetPos = targetPos + root.AssemblyLinearVelocity * CFG.Aimbot.PredictionValue
        end
    end

    local targetCF = CFrame.new(Camera.CFrame.Position, targetPos)
    local smooth   = math.clamp(CFG.Aimbot.Smoothness, 0, 0.99)
    Camera.CFrame  = Camera.CFrame:Lerp(targetCF, 1 - smooth)

    -- triggerbot
    if CFG.Aimbot.TriggerBot then
        triggerCooldown = triggerCooldown - dt
        if triggerCooldown <= 0 then
            local sp,_,_ = worldToViewport(targetPos)
            local c2 = Vector2.new(vp.X/2, vp.Y/2)
            if (sp-c2).Magnitude < 20 then
                triggerCooldown = CFG.Aimbot.TriggerDelay
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════
--  MISC
-- ══════════════════════════════════════════════════════════════

-- Noclip
RunService.Stepped:Connect(function()
    if not CFG.Misc.NoclipEnabled then return end
    local c = getChar(LocalPlayer); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- Fullbright
RunService.Heartbeat:Connect(function()
    if not CFG.Misc.FullBright then return end
    local l = game:GetService("Lighting")
    l.Brightness=2; l.ClockTime=14; l.FogEnd=100000
    l.GlobalShadows=false; l.Ambient=Color3.new(1,1,1)
end)

-- No fog
RunService.Heartbeat:Connect(function()
    if CFG.Misc.NoFog then
        game:GetService("Lighting").FogEnd = 100000
    end
end)

-- Third person
RunService.Heartbeat:Connect(function()
    if CFG.Misc.ThirdPerson then
        local c = getChar(LocalPlayer)
        if c then
            local root = c:FindFirstChild("HumanoidRootPart")
            if root then
                Camera.CameraType = Enum.CameraType.Attach
                Camera.CFrame = CFrame.new(
                    root.Position + Vector3.new(0,2,CFG.Misc.ThirdPersonDist),
                    root.Position)
            end
        end
    else
        if Camera.CameraType == Enum.CameraType.Attach then
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
end)

-- Anti-AFK
local vrs = game:GetService("VirtualInputManager")
if vrs and CFG.Misc.AntiAFK then
    spawn(function()
        while task.wait(60) do
            vrs:SendKeyEvent(true,  Enum.KeyCode.A, false, game)
            task.wait(0.1)
            vrs:SendKeyEvent(false, Enum.KeyCode.A, false, game)
        end
    end)
end

-- Crosshair
local CrossH = Draw("Line",{Visible=false,Color=Color3.new(1,1,1),Thickness=1})
local CrossV = Draw("Line",{Visible=false,Color=Color3.new(1,1,1),Thickness=1})
RunService.Heartbeat:Connect(function()
    local vp=Camera.ViewportSize; local cx,cy=vp.X/2,vp.Y/2; local s=CFG.Misc.CrosshairSize
    CrossH.Visible=CFG.Misc.Crosshair; CrossV.Visible=CFG.Misc.Crosshair
    CrossH.From=Vector2.new(cx-s,cy); CrossH.To=Vector2.new(cx+s,cy); CrossH.Color=CFG.Misc.CrosshairColor
    CrossV.From=Vector2.new(cx,cy-s); CrossV.To=Vector2.new(cx,cy+s); CrossV.Color=CFG.Misc.CrosshairColor
end)

-- Spectator list
local specLabel = Draw("Text",{Visible=false,Color=Color3.fromRGB(255,180,0),Size=13,Font=Drawing.Fonts.UI,Outline=true})
RunService.Heartbeat:Connect(function()
    if not CFG.Misc.SpectatorList then specLabel.Visible=false; return end
    local specs={}
    for _, p in ipairs(Players:GetPlayers()) do
        if p~=LocalPlayer then
            local subj=p.CameraSubject; local lc=getChar(LocalPlayer)
            if subj and lc and lc:IsAncestorOf(subj) then
                table.insert(specs, p.DisplayName)
            end
        end
    end
    if #specs>0 then
        specLabel.Text=("Spectators: "..table.concat(specs,", "))
        specLabel.Position=Vector2.new(10,Camera.ViewportSize.Y-30)
        specLabel.Visible=true
    else specLabel.Visible=false end
end)

-- FPS / Ping
local fpsLabel  = Draw("Text",{Visible=false,Color=Color3.fromRGB(200,200,200),Size=13,Font=Drawing.Fonts.UI,Outline=true})
local pingLabel = Draw("Text",{Visible=false,Color=Color3.fromRGB(200,200,200),Size=13,Font=Drawing.Fonts.UI,Outline=true})
local frameCount,frameTimer,lastFPS=0,0,0
RunService.Heartbeat:Connect(function(dt)
    frameCount=frameCount+1; frameTimer=frameTimer+dt
    if frameTimer>=1 then lastFPS=frameCount; frameCount=0; frameTimer=0 end
    local vp=Camera.ViewportSize
    fpsLabel.Visible=CFG.Misc.ShowFPS; fpsLabel.Text="FPS: "..lastFPS
    fpsLabel.Position=Vector2.new(vp.X-80,8)
    local ok2,ping=pcall(function()
        return math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
    end)
    pingLabel.Visible=CFG.Misc.ShowPing
    pingLabel.Text="Ping: "..(ok2 and ping or "?").."ms"
    pingLabel.Position=Vector2.new(vp.X-80,24)
end)

-- ══════════════════════════════════════════════════════════════
--  ESP LIFECYCLE
-- ══════════════════════════════════════════════════════════════
local function onPlayerAdded(p)
    if p==LocalPlayer then return end
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        if not ESPObjects[p] then newESP(p) end
    end)
    if p.Character then task.wait(0.5); newESP(p) end
end

for _, p in ipairs(Players:GetPlayers()) do onPlayerAdded(p) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(p)
    if ESPObjects[p] then ESPObjects[p]:remove(); ESPObjects[p]=nil end
end)

RunService.Heartbeat:Connect(function()
    for _, obj in pairs(ESPObjects) do obj:update() end
end)

-- ══════════════════════════════════════════════════════════════
--  GUI (Rayfield)
-- ══════════════════════════════════════════════════════════════
if Library then
    local Window = Library:CreateWindow({
        Name             = "E17 Client",
        LoadingTitle     = "E17 Client",
        LoadingSubtitle  = "Operation 1  |  v"..E17.Version,
        ConfigurationSaving = {Enabled=true,FolderName="E17Client",FileName="config"},
        KeySystem        = false,
    })

    -- ESP tab
    local ESPTab = Window:CreateTab("ESP", 4483362458)
    ESPTab:CreateSection("General")
    ESPTab:CreateToggle({Name="Master ESP",CurrentValue=CFG.ESP.Enabled,Flag="ESP_Master",Callback=function(v) CFG.ESP.Enabled=v end})
    ESPTab:CreateToggle({Name="Boxes",CurrentValue=CFG.ESP.Boxes,Flag="ESP_Boxes",Callback=function(v) CFG.ESP.Boxes=v end})
    ESPTab:CreateToggle({Name="Names",CurrentValue=CFG.ESP.Names,Flag="ESP_Names",Callback=function(v) CFG.ESP.Names=v end})
    ESPTab:CreateToggle({Name="Distance",CurrentValue=CFG.ESP.Distance,Flag="ESP_Dist",Callback=function(v) CFG.ESP.Distance=v end})
    ESPTab:CreateToggle({Name="Health Bar",CurrentValue=CFG.ESP.Health,Flag="ESP_HP",Callback=function(v) CFG.ESP.Health=v end})
    ESPTab:CreateToggle({Name="Tracers",CurrentValue=CFG.ESP.Tracers,Flag="ESP_Tracers",Callback=function(v) CFG.ESP.Tracers=v end})
    ESPTab:CreateToggle({Name="Skeleton",CurrentValue=CFG.ESP.Skeleton,Flag="ESP_Skel",Callback=function(v) CFG.ESP.Skeleton=v end})
    ESPTab:CreateToggle({Name="Head Dot",CurrentValue=CFG.ESP.HeadDot,Flag="ESP_HeadDot",Callback=function(v) CFG.ESP.HeadDot=v end})
    ESPTab:CreateToggle({Name="Chams",CurrentValue=CFG.ESP.Chams,Flag="ESP_Chams",Callback=function(v) CFG.ESP.Chams=v end})
    ESPTab:CreateToggle({Name="Rainbow ESP",CurrentValue=CFG.ESP.RainbowESP,Flag="ESP_Rainbow",Callback=function(v) CFG.ESP.RainbowESP=v end})
    ESPTab:CreateToggle({Name="Visibility Check",CurrentValue=CFG.ESP.VisibilityCheck,Flag="ESP_VisCheck",Callback=function(v) CFG.ESP.VisibilityCheck=v end})
    ESPTab:CreateToggle({Name="Team Check",CurrentValue=CFG.ESP.TeamCheck,Flag="ESP_TeamCheck",Callback=function(v) CFG.ESP.TeamCheck=v end})
    ESPTab:CreateToggle({Name="Use Team Colour",CurrentValue=CFG.ESP.TeamColor,Flag="ESP_TeamColor",Callback=function(v) CFG.ESP.TeamColor=v end})
    ESPTab:CreateSection("Colours & Range")
    ESPTab:CreateColorPicker({Name="Box Colour",Color=CFG.ESP.BoxColor,Flag="ESP_BoxCol",Callback=function(v) CFG.ESP.BoxColor=v end})
    ESPTab:CreateColorPicker({Name="Tracer Colour",Color=CFG.ESP.TracerColor,Flag="ESP_TracerCol",Callback=function(v) CFG.ESP.TracerColor=v end})
    ESPTab:CreateColorPicker({Name="Skeleton Colour",Color=CFG.ESP.SkeletonColor,Flag="ESP_SkelCol",Callback=function(v) CFG.ESP.SkeletonColor=v end})
    ESPTab:CreateColorPicker({Name="Head Dot Colour",Color=CFG.ESP.HeadDotColor,Flag="ESP_HeadDotCol",Callback=function(v) CFG.ESP.HeadDotColor=v end})
    ESPTab:CreateColorPicker({Name="Chams Colour",Color=CFG.ESP.ChamsColor,Flag="ESP_ChamsCol",Callback=function(v) CFG.ESP.ChamsColor=v end})
    ESPTab:CreateColorPicker({Name="Visible Colour",Color=CFG.ESP.VisibleColor,Flag="ESP_VisCol",Callback=function(v) CFG.ESP.VisibleColor=v end})
    ESPTab:CreateColorPicker({Name="Hidden Colour",Color=CFG.ESP.HiddenColor,Flag="ESP_HidCol",Callback=function(v) CFG.ESP.HiddenColor=v end})
    ESPTab:CreateSlider({Name="Max Distance",Range={100,2000},Increment=50,CurrentValue=CFG.ESP.MaxDistance,Flag="ESP_MaxDist",Callback=function(v) CFG.ESP.MaxDistance=v end})
    ESPTab:CreateSlider({Name="Box Thickness",Range={1,4},Increment=1,CurrentValue=CFG.ESP.BoxThickness,Flag="ESP_BoxThick",Callback=function(v) CFG.ESP.BoxThickness=v end})
    ESPTab:CreateSlider({Name="Tracer Thickness",Range={1,4},Increment=1,CurrentValue=CFG.ESP.TracerThickness,Flag="ESP_TracerThick",Callback=function(v) CFG.ESP.TracerThickness=v end})
    ESPTab:CreateSlider({Name="Head Dot Radius",Range={2,12},Increment=1,CurrentValue=CFG.ESP.HeadDotRadius,Flag="ESP_HeadDotR",Callback=function(v) CFG.ESP.HeadDotRadius=v end})
    ESPTab:CreateDropdown({Name="Tracer Origin",Options={"Bottom","Center","Top"},CurrentOption=CFG.ESP.TracerOrigin,Flag="ESP_TracerOrigin",Callback=function(v) CFG.ESP.TracerOrigin=v end})
    ESPTab:CreateDropdown({Name="Health Bar Side",Options={"Left","Right"},CurrentOption=CFG.ESP.HealthBarSide,Flag="ESP_HPSide",Callback=function(v) CFG.ESP.HealthBarSide=v end})

    -- Aimbot tab
    local AimTab = Window:CreateTab("Aimbot", 4483362458)
    AimTab:CreateSection("Settings")
    AimTab:CreateToggle({Name="Aimbot",CurrentValue=CFG.Aimbot.Enabled,Flag="Aim_On",Callback=function(v) CFG.Aimbot.Enabled=v end})
    AimTab:CreateToggle({Name="Prediction",CurrentValue=CFG.Aimbot.Prediction,Flag="Aim_Pred",Callback=function(v) CFG.Aimbot.Prediction=v end})
    AimTab:CreateToggle({Name="Visibility Check",CurrentValue=CFG.Aimbot.VisibilityCheck,Flag="Aim_VisCheck",Callback=function(v) CFG.Aimbot.VisibilityCheck=v end})
    AimTab:CreateToggle({Name="Team Check",CurrentValue=CFG.Aimbot.TeamCheck,Flag="Aim_TeamCheck",Callback=function(v) CFG.Aimbot.TeamCheck=v end})
    AimTab:CreateToggle({Name="FOV Circle",CurrentValue=CFG.Aimbot.FOVVisible,Flag="Aim_FOVVis",Callback=function(v) CFG.Aimbot.FOVVisible=v end})
    AimTab:CreateToggle({Name="Filled FOV Circle",CurrentValue=CFG.Aimbot.FOVCircleFilled,Flag="Aim_FOVFill",Callback=function(v) CFG.Aimbot.FOVCircleFilled=v end})
    AimTab:CreateToggle({Name="TriggerBot",CurrentValue=CFG.Aimbot.TriggerBot,Flag="Aim_Trigger",Callback=function(v) CFG.Aimbot.TriggerBot=v end})
    AimTab:CreateSection("Values")
    AimTab:CreateSlider({Name="Smoothness",Range={0,99},Increment=1,CurrentValue=CFG.Aimbot.Smoothness*100,Flag="Aim_Smooth",Callback=function(v) CFG.Aimbot.Smoothness=v/100 end})
    AimTab:CreateSlider({Name="FOV Radius",Range={10,500},Increment=5,CurrentValue=CFG.Aimbot.FOV,Flag="Aim_FOV",Callback=function(v) CFG.Aimbot.FOV=v end})
    AimTab:CreateSlider({Name="Prediction Value",Range={1,50},Increment=1,CurrentValue=CFG.Aimbot.PredictionValue*100,Flag="Aim_PredVal",Callback=function(v) CFG.Aimbot.PredictionValue=v/100 end})
    AimTab:CreateSlider({Name="Trigger Delay (ms)",Range={10,500},Increment=10,CurrentValue=CFG.Aimbot.TriggerDelay*1000,Flag="Aim_TrigDelay",Callback=function(v) CFG.Aimbot.TriggerDelay=v/1000 end})
    AimTab:CreateColorPicker({Name="FOV Colour",Color=CFG.Aimbot.FOVColor,Flag="Aim_FOVCol",Callback=function(v) CFG.Aimbot.FOVColor=v end})
    AimTab:CreateDropdown({Name="Target Priority",Options={"Closest","LowestHP","LookingAt"},CurrentOption=CFG.Aimbot.Target,Flag="Aim_Target",Callback=function(v) CFG.Aimbot.Target=v end})
    AimTab:CreateDropdown({Name="Hitbox",Options={"Head","Neck","Torso","Random"},CurrentOption=CFG.Aimbot.Hitbox,Flag="Aim_Hitbox",Callback=function(v) CFG.Aimbot.Hitbox=v end})

    -- FOV tab
    local FOVTab = Window:CreateTab("FOV", 4483362458)
    FOVTab:CreateSection("Field of View")
    FOVTab:CreateToggle({Name="FOV Override",CurrentValue=CFG.FOV.Enabled,Flag="FOV_On",Callback=function(v) CFG.FOV.Enabled=v end})
    FOVTab:CreateSlider({Name="FOV Value",Range={60,120},Increment=1,CurrentValue=CFG.FOV.Value,Flag="FOV_Val",Callback=function(v) CFG.FOV.Value=v end})

    -- Misc tab
    local MiscTab = Window:CreateTab("Misc", 4483362458)
    MiscTab:CreateSection("Movement")
    MiscTab:CreateToggle({Name="Noclip",CurrentValue=CFG.Misc.NoclipEnabled,Flag="M_Noclip",Callback=function(v) CFG.Misc.NoclipEnabled=v end})
    MiscTab:CreateSection("Visual")
    MiscTab:CreateToggle({Name="Fullbright",CurrentValue=CFG.Misc.FullBright,Flag="M_FB",Callback=function(v) CFG.Misc.FullBright=v end})
    MiscTab:CreateToggle({Name="No Fog",CurrentValue=CFG.Misc.NoFog,Flag="M_NoFog",Callback=function(v) CFG.Misc.NoFog=v end})
    MiscTab:CreateToggle({Name="Third Person",CurrentValue=CFG.Misc.ThirdPerson,Flag="M_TP",Callback=function(v) CFG.Misc.ThirdPerson=v end})
    MiscTab:CreateSlider({Name="Third Person Distance",Range={5,30},Increment=1,CurrentValue=CFG.Misc.ThirdPersonDist,Flag="M_TPDist",Callback=function(v) CFG.Misc.ThirdPersonDist=v end})
    MiscTab:CreateToggle({Name="Crosshair",CurrentValue=CFG.Misc.Crosshair,Flag="M_Cross",Callback=function(v) CFG.Misc.Crosshair=v end})
    MiscTab:CreateColorPicker({Name="Crosshair Colour",Color=CFG.Misc.CrosshairColor,Flag="M_CrossCol",Callback=function(v) CFG.Misc.CrosshairColor=v end})
    MiscTab:CreateSlider({Name="Crosshair Size",Range={4,30},Increment=1,CurrentValue=CFG.Misc.CrosshairSize,Flag="M_CrossSize",Callback=function(v) CFG.Misc.CrosshairSize=v end})
    MiscTab:CreateSection("Utility")
    MiscTab:CreateToggle({Name="Anti AFK",CurrentValue=CFG.Misc.AntiAFK,Flag="M_AFK",Callback=function(v) CFG.Misc.AntiAFK=v end})
    MiscTab:CreateToggle({Name="Show FPS",CurrentValue=CFG.Misc.ShowFPS,Flag="M_FPS",Callback=function(v) CFG.Misc.ShowFPS=v end})
    MiscTab:CreateToggle({Name="Show Ping",CurrentValue=CFG.Misc.ShowPing,Flag="M_Ping",Callback=function(v) CFG.Misc.ShowPing=v end})
    MiscTab:CreateToggle({Name="Spectator List",CurrentValue=CFG.Misc.SpectatorList,Flag="M_SpecList",Callback=function(v) CFG.Misc.SpectatorList=v end})

    Library:Notify({Title="E17 Client",Content="Loaded  |  Operation 1  |  v"..E17.Version,Duration=5})
end

-- watermark (always visible)
Draw("Text",{
    Visible=true, Center=false, Outline=true,
    Color=Color3.fromRGB(255,180,0), Size=15,
    Font=Drawing.Fonts.UI,
    Text="E17 Client  v"..E17.Version,
    Position=Vector2.new(8,8),
})

print("[E17 Client] loaded — v"..E17.Version)
