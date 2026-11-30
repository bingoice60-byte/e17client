-- 64x Client | Operation 1 | Roblox
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/bingoice60-byte/e17client/main/64x.lua"))()

local CLIENT = {}
CLIENT.Name    = "64x Client"
CLIENT.Version = "1.0.0"

-- ══════════════════════════════════════════════════════════════
--  SERVICES
-- ══════════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Lighting         = game:GetService("Lighting")
local Camera           = workspace.CurrentCamera
local LP               = Players.LocalPlayer

-- ══════════════════════════════════════════════════════════════
--  KEY SYSTEM
-- ══════════════════════════════════════════════════════════════
local VALID_KEYS = {
    ["64X-L1FE-7K2M-9QBX"] = math.huge, -- Sam lifetime key
    -- timed key templates (uncomment and fill to add):
    -- ["64X-24HR-XXXX-XXXX"] = os.time() + 86400,
    -- ["64X-7DAY-XXXX-XXXX"] = os.time() + 604800,
    -- ["64X-1MON-XXXX-XXXX"] = os.time() + 2592000,
    -- ["64X-1YER-XXXX-XXXX"] = os.time() + 31536000,
}

local function validateKey(key)
    local expiry = VALID_KEYS[key]
    if not expiry then return false, "Invalid key." end
    if os.time() > expiry then return false, "Key expired." end
    return true, "Valid"
end

-- ══════════════════════════════════════════════════════════════
--  KEY SCREEN
-- ══════════════════════════════════════════════════════════════
local function showKeyScreen(callback)
    -- wait for PlayerGui
    local PGui = LP:WaitForChild("PlayerGui", 15)

    local sg = Instance.new("ScreenGui")
    sg.Name              = "64xKeySystem"
    sg.ResetOnSpawn      = false
    sg.IgnoreGuiInset    = true
    sg.ZIndexBehavior    = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder      = 999
    sg.Parent            = PGui

    -- background blur
    local blur = Instance.new("BlurEffect")
    blur.Size   = 20
    blur.Parent = Lighting

    -- dark overlay
    local overlay = Instance.new("Frame")
    overlay.Size                  = UDim2.fromScale(1,1)
    overlay.BackgroundColor3      = Color3.fromRGB(5,5,10)
    overlay.BackgroundTransparency= 0.3
    overlay.BorderSizePixel       = 0
    overlay.ZIndex                = 1
    overlay.Parent                = sg

    -- animated background gradient
    local bgGrad = Instance.new("UIGradient")
    bgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(8,6,20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(15,10,35)),
    })
    bgGrad.Rotation = 135
    bgGrad.Parent   = overlay

    -- card
    local card = Instance.new("Frame")
    card.Size                  = UDim2.fromOffset(500, 380)
    card.Position              = UDim2.new(0.5,0,0.6,0)
    card.AnchorPoint           = Vector2.new(0.5,0.5)
    card.BackgroundColor3      = Color3.fromRGB(10,8,22)
    card.BackgroundTransparency= 1
    card.BorderSizePixel       = 0
    card.ZIndex                = 2
    card.Parent                = sg
    Instance.new("UICorner",card).CornerRadius = UDim.new(0,16)

    -- card gradient
    local cardGrad = Instance.new("UIGradient")
    cardGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14,10,30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(8,6,18)),
    })
    cardGrad.Rotation = 45
    cardGrad.Parent   = card

    -- gold outer glow stroke
    local stroke = Instance.new("UIStroke")
    stroke.Color       = Color3.fromRGB(255,180,0)
    stroke.Thickness   = 1.5
    stroke.Transparency= 0.2
    stroke.Parent      = card

    -- top accent line
    local topAccent = Instance.new("Frame")
    topAccent.Size             = UDim2.new(0.6,0,0,2)
    topAccent.Position         = UDim2.new(0.2,0,0,0)
    topAccent.BackgroundColor3 = Color3.fromRGB(255,180,0)
    topAccent.BorderSizePixel  = 0
    topAccent.ZIndex           = 3
    topAccent.Parent           = card
    Instance.new("UICorner",topAccent).CornerRadius = UDim.new(1,0)

    -- bottom accent line
    local botAccent = Instance.new("Frame")
    botAccent.Size             = UDim2.new(0.4,0,0,2)
    botAccent.Position         = UDim2.new(0.3,0,1,-2)
    botAccent.BackgroundColor3 = Color3.fromRGB(255,140,0)
    botAccent.BorderSizePixel  = 0
    botAccent.ZIndex           = 3
    botAccent.Parent           = card
    Instance.new("UICorner",botAccent).CornerRadius = UDim.new(1,0)

    -- logo image
    local logoFrame = Instance.new("Frame")
    logoFrame.Size               = UDim2.fromOffset(72,72)
    logoFrame.Position           = UDim2.new(0.5,0,0,28)
    logoFrame.AnchorPoint        = Vector2.new(0.5,0)
    logoFrame.BackgroundColor3   = Color3.fromRGB(18,14,38)
    logoFrame.BorderSizePixel    = 0
    logoFrame.ZIndex             = 3
    logoFrame.Parent             = card
    Instance.new("UICorner",logoFrame).CornerRadius = UDim.new(0,12)

    local logoStroke = Instance.new("UIStroke")
    logoStroke.Color       = Color3.fromRGB(255,180,0)
    logoStroke.Thickness   = 1
    logoStroke.Transparency= 0.5
    logoStroke.Parent      = logoFrame

    local logoImg = Instance.new("ImageLabel")
    logoImg.Size               = UDim2.new(1,-12,1,-12)
    logoImg.Position           = UDim2.fromOffset(6,6)
    logoImg.BackgroundTransparency = 1
    -- wizard hat logo — upload logo.png to your repo as an asset and replace with decal id
    -- to get the id: go to roblox.com/develop -> decals -> upload -> copy the id
    -- then set: logoImg.Image = "rbxassetid://YOUR_ID_HERE"
    logoImg.Image              = "rbxassetid://0"
    logoImg.ScaleType          = Enum.ScaleType.Fit
    logoImg.ZIndex             = 4
    logoImg.Parent             = logoFrame

    -- fallback text if no image
    local logoTxt = Instance.new("TextLabel")
    logoTxt.Size               = UDim2.fromScale(1,1)
    logoTxt.BackgroundTransparency = 1
    logoTxt.Text               = "64x"
    logoTxt.TextColor3         = Color3.fromRGB(255,180,0)
    logoTxt.TextSize           = 20
    logoTxt.Font               = Enum.Font.GothamBold
    logoTxt.ZIndex             = 4
    logoTxt.Parent             = logoFrame

    -- title
    local title = Instance.new("TextLabel")
    title.Size               = UDim2.new(1,0,0,36)
    title.Position           = UDim2.fromOffset(0,110)
    title.BackgroundTransparency = 1
    title.Text               = "64x Client"
    title.TextColor3         = Color3.fromRGB(255,180,0)
    title.TextSize           = 28
    title.Font               = Enum.Font.GothamBold
    title.ZIndex             = 3
    title.Parent             = card

    -- title glow effect via second label
    local titleGlow = title:Clone()
    titleGlow.TextColor3     = Color3.fromRGB(255,220,100)
    titleGlow.TextTransparency = 0.7
    titleGlow.TextSize       = 30
    titleGlow.ZIndex         = 2
    titleGlow.Parent         = card

    -- subtitle
    local sub = Instance.new("TextLabel")
    sub.Size               = UDim2.new(1,0,0,20)
    sub.Position           = UDim2.fromOffset(0,148)
    sub.BackgroundTransparency = 1
    sub.Text               = "Operation 1   ·   Enter your key to continue"
    sub.TextColor3         = Color3.fromRGB(100,90,140)
    sub.TextSize           = 13
    sub.Font               = Enum.Font.Gotham
    sub.ZIndex             = 3
    sub.Parent             = card

    -- divider
    local divider = Instance.new("Frame")
    divider.Size             = UDim2.new(0.8,0,0,1)
    divider.Position         = UDim2.new(0.1,0,0,178)
    divider.BackgroundColor3 = Color3.fromRGB(50,40,80)
    divider.BorderSizePixel  = 0
    divider.ZIndex           = 3
    divider.Parent           = card

    -- input container
    local inputCont = Instance.new("Frame")
    inputCont.Size             = UDim2.new(1,-60,0,46)
    inputCont.Position         = UDim2.new(0,30,0,195)
    inputCont.BackgroundColor3 = Color3.fromRGB(18,14,36)
    inputCont.BorderSizePixel  = 0
    inputCont.ZIndex           = 3
    inputCont.Parent           = card
    Instance.new("UICorner",inputCont).CornerRadius = UDim.new(0,10)

    local inputStroke = Instance.new("UIStroke")
    inputStroke.Color       = Color3.fromRGB(80,60,120)
    inputStroke.Thickness   = 1
    inputStroke.Parent      = inputCont

    -- key icon label inside input
    local keyIcon = Instance.new("TextLabel")
    keyIcon.Size               = UDim2.fromOffset(30,46)
    keyIcon.Position           = UDim2.fromOffset(0,0)
    keyIcon.BackgroundTransparency = 1
    keyIcon.Text               = "⌨"
    keyIcon.TextColor3         = Color3.fromRGB(255,180,0)
    keyIcon.TextSize           = 16
    keyIcon.Font               = Enum.Font.Gotham
    keyIcon.ZIndex             = 4
    keyIcon.Parent             = inputCont

    local input = Instance.new("TextBox")
    input.Size               = UDim2.new(1,-40,1,-2)
    input.Position           = UDim2.fromOffset(32,1)
    input.BackgroundTransparency = 1
    input.PlaceholderText    = "Enter key here..."
    input.PlaceholderColor3  = Color3.fromRGB(80,70,110)
    input.Text               = ""
    input.TextColor3         = Color3.fromRGB(230,220,255)
    input.TextSize           = 15
    input.Font               = Enum.Font.GothamMono
    input.ClearTextOnFocus   = false
    input.MultiLine          = false
    input.ZIndex             = 4
    input.Parent             = inputCont

    -- status label
    local status = Instance.new("TextLabel")
    status.Size               = UDim2.new(1,-60,0,20)
    status.Position           = UDim2.new(0,30,0,248)
    status.BackgroundTransparency = 1
    status.Text               = ""
    status.TextSize           = 12
    status.Font               = Enum.Font.Gotham
    status.TextXAlignment     = Enum.TextXAlignment.Left
    status.ZIndex             = 3
    status.Parent             = card

    -- activate button
    local btn = Instance.new("TextButton")
    btn.Size               = UDim2.new(1,-60,0,46)
    btn.Position           = UDim2.new(0,30,0,276)
    btn.BackgroundColor3   = Color3.fromRGB(255,180,0)
    btn.BorderSizePixel    = 0
    btn.Text               = "Activate  →"
    btn.TextColor3         = Color3.fromRGB(10,8,20)
    btn.TextSize           = 15
    btn.Font               = Enum.Font.GothamBold
    btn.ZIndex             = 3
    btn.Parent             = card
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,10)

    -- button gradient
    local btnGrad = Instance.new("UIGradient")
    btnGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255,200,50)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(220,140,0)),
    })
    btnGrad.Rotation = 90
    btnGrad.Parent   = btn

    -- version
    local ver = Instance.new("TextLabel")
    ver.Size               = UDim2.new(1,0,0,16)
    ver.Position           = UDim2.new(0,0,1,-24)
    ver.BackgroundTransparency = 1
    ver.Text               = "v"..CLIENT.Version.."  ·  64x Client  ·  Operation 1"
    ver.TextColor3         = Color3.fromRGB(50,40,70)
    ver.TextSize           = 11
    ver.Font               = Enum.Font.Gotham
    ver.ZIndex             = 3
    ver.Parent             = card

    -- hover effects
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.15),{
            BackgroundColor3=Color3.fromRGB(255,210,80),
            Size=UDim2.new(1,-54,0,46),
            Position=UDim2.new(0,27,0,276),
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.15),{
            BackgroundColor3=Color3.fromRGB(255,180,0),
            Size=UDim2.new(1,-60,0,46),
            Position=UDim2.new(0,30,0,276),
        }):Play()
    end)

    -- input focus glow
    input.Focused:Connect(function()
        TweenService:Create(inputStroke,TweenInfo.new(0.2),{
            Color=Color3.fromRGB(255,180,0),
            Thickness=1.5,
        }):Play()
    end)
    input.FocusLost:Connect(function()
        TweenService:Create(inputStroke,TweenInfo.new(0.2),{
            Color=Color3.fromRGB(80,60,120),
            Thickness=1,
        }):Play()
    end)

    -- entrance animation
    TweenService:Create(card,TweenInfo.new(0.5,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
        Position=UDim2.fromScale(0.5,0.5),
        BackgroundTransparency=0,
    }):Play()
    TweenService:Create(overlay,TweenInfo.new(0.4),{BackgroundTransparency=0.15}):Play()

    -- force focus after a short delay (bypasses Roblox input lock on load)
    task.delay(0.6, function()
        pcall(function() input:CaptureFocus() end)
    end)

    -- also capture focus when card is clicked anywhere
    overlay.InputBegan:Connect(function()
        pcall(function() input:CaptureFocus() end)
    end)
    card.InputBegan:Connect(function()
        pcall(function() input:CaptureFocus() end)
    end)

    -- validate logic
    local function tryKey()
        local key = input.Text:gsub("%s+",""):upper()
        local ok, msg = validateKey(key)
        if ok then
            status.TextColor3 = Color3.fromRGB(0,230,120)
            status.Text       = "✓  Key accepted — loading..."
            TweenService:Create(btn,TweenInfo.new(0.2),{
                BackgroundColor3=Color3.fromRGB(0,200,100),
            }):Play()
            task.wait(0.9)
            -- exit animation
            TweenService:Create(card,TweenInfo.new(0.35,Enum.EasingStyle.Quint),{
                Position=UDim2.new(0.5,0,0.38,0),
                BackgroundTransparency=1,
            }):Play()
            TweenService:Create(overlay,TweenInfo.new(0.35),{BackgroundTransparency=1}):Play()
            task.wait(0.4)
            pcall(function() blur:Destroy() end)
            sg:Destroy()
            callback(true)
        else
            status.TextColor3 = Color3.fromRGB(255,70,70)
            status.Text       = "✗  "..msg
            -- shake animation
            local orig = inputCont.Position
            for i = 1, 4 do
                TweenService:Create(inputCont,TweenInfo.new(0.05),{
                    Position=UDim2.new(orig.X.Scale,orig.X.Offset+(i%2==0 and 6 or -6),orig.Y.Scale,orig.Y.Offset)
                }):Play()
                task.wait(0.055)
            end
            TweenService:Create(inputCont,TweenInfo.new(0.1),{Position=orig}):Play()
            TweenService:Create(inputStroke,TweenInfo.new(0.1),{Color=Color3.fromRGB(255,70,70),Thickness=2}):Play()
            task.wait(1.5)
            TweenService:Create(inputStroke,TweenInfo.new(0.3),{Color=Color3.fromRGB(80,60,120),Thickness=1}):Play()
        end
    end

    btn.MouseButton1Click:Connect(tryKey)
    input.FocusLost:Connect(function(enter)
        if enter then tryKey() end
    end)
end

-- ══════════════════════════════════════════════════════════════
--  CONFIG
-- ══════════════════════════════════════════════════════════════
local CFG = {
    ESP = {
        Enabled         = true,
        Boxes           = true,
        BoxColor        = Color3.fromRGB(255,180,0),
        BoxThickness    = 1,
        Names           = true,
        NameColor       = Color3.fromRGB(255,255,255),
        Distance        = true,
        DistColor       = Color3.fromRGB(200,200,200),
        MaxDistance     = 1000,
        Health          = true,
        HealthBarSide   = "Left",
        Tracers         = true,
        TracerOrigin    = "Bottom",
        TracerColor     = Color3.fromRGB(255,180,0),
        TracerThickness = 1,
        Skeleton        = true,
        SkeletonColor   = Color3.fromRGB(255,255,255),
        HeadDot         = true,
        HeadDotColor    = Color3.fromRGB(255,80,80),
        HeadDotRadius   = 5,
        Chams           = false,
        ChamsColor      = Color3.fromRGB(255,180,0),
        ChamsTransparency = 0.5,
        TeamCheck       = true,
        TeamColor       = false,
        RainbowESP      = false,
        VisibilityCheck = true,
        VisibleColor    = Color3.fromRGB(0,255,100),
        HiddenColor     = Color3.fromRGB(255,80,80),
    },
    Aimbot = {
        Enabled         = false,
        Smoothness      = 0.25,
        FOV             = 120,
        FOVVisible      = true,
        FOVColor        = Color3.fromRGB(255,255,255),
        FOVThickness    = 1,
        FOVFilled       = false,
        Target          = "Closest",
        Hitbox          = "Head",
        TeamCheck       = true,
        VisCheck        = false,
        Prediction      = true,
        PredValue       = 0.14,
        TriggerBot      = false,
        TriggerDelay    = 0.08,
    },
    FOV = {
        Enabled = false,
        Value   = 90,
    },
    Misc = {
        Noclip      = false,
        FullBright  = false,
        NoFog       = false,
        ThirdPerson = false,
        TPDist      = 10,
        Crosshair   = false,
        CrossColor  = Color3.fromRGB(255,255,255),
        CrossSize   = 10,
        AntiAFK     = true,
        ShowFPS     = true,
        ShowPing    = true,
        SpecList    = true,
    },
}

-- ══════════════════════════════════════════════════════════════
--  UTILS
-- ══════════════════════════════════════════════════════════════
local function w2s(pos)
    local vp,vis = Camera:WorldToViewportPoint(pos)
    return Vector2.new(vp.X,vp.Y), vp.Z, vis
end
local function getChar(p)  return p and p.Character end
local function getHum(p)   local c=getChar(p); return c and c:FindFirstChildOfClass("Humanoid") end
local function getHead(p)  local c=getChar(p); return c and c:FindFirstChild("Head") end
local function getRoot(p)
    local c=getChar(p)
    return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso"))
end
local function alive(p)   local h=getHum(p); return h and h.Health>0 end
local function enemy(p)
    if not CFG.ESP.TeamCheck then return true end
    return p.Team ~= LP.Team
end
local function hitPart(p)
    local c=getChar(p); if not c then return nil end
    local t={Head="Head",Neck="UpperTorso",Torso="HumanoidRootPart",
        Random=({"Head","UpperTorso","HumanoidRootPart"})[math.random(1,3)]}
    return c:FindFirstChild(t[CFG.Aimbot.Hitbox] or "Head")
end
local rainbowH=0
RunService.Heartbeat:Connect(function(dt) rainbowH=(rainbowH+dt*0.3)%1 end)
local function rainbow() return Color3.fromHSV(rainbowH,1,1) end
local function newDraw(type,props)
    local d=Drawing.new(type)
    for k,v in pairs(props) do d[k]=v end
    return d
end

-- ══════════════════════════════════════════════════════════════
--  SKELETON
-- ══════════════════════════════════════════════════════════════
local BONES={
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}

-- ══════════════════════════════════════════════════════════════
--  ESP
-- ══════════════════════════════════════════════════════════════
local ESPPool={}

local function makeESP(player)
    local o={}
    o.Box     =newDraw("Square",{Visible=false,Filled=false,Color=CFG.ESP.BoxColor,Thickness=1})
    o.BoxOut  =newDraw("Square",{Visible=false,Filled=false,Color=Color3.new(),Thickness=3})
    o.Name    =newDraw("Text",  {Visible=false,Center=true,Outline=true,Color=Color3.new(1,1,1),Size=14,Font=Drawing.Fonts.UI})
    o.Dist    =newDraw("Text",  {Visible=false,Center=true,Outline=true,Color=Color3.fromRGB(200,200,200),Size=12,Font=Drawing.Fonts.UI})
    o.HPBar   =newDraw("Square",{Visible=false,Filled=true,Color=Color3.fromRGB(0,200,0)})
    o.HPBg    =newDraw("Square",{Visible=false,Filled=true,Color=Color3.fromRGB(40,40,40)})
    o.Tracer  =newDraw("Line",  {Visible=false,Color=CFG.ESP.TracerColor,Thickness=1})
    o.HeadDot =newDraw("Circle",{Visible=false,Filled=true,Color=Color3.fromRGB(255,80,80),Thickness=1})
    o.Bones={}
    for i=1,#BONES do o.Bones[i]=newDraw("Line",{Visible=false,Color=Color3.new(1,1,1),Thickness=1}) end
    o.Chams=Instance.new("SelectionBox")
    o.Chams.LineThickness=0.05
    o.Chams.Color3=CFG.ESP.ChamsColor
    o.Chams.SurfaceColor3=CFG.ESP.ChamsColor
    o.Chams.SurfaceTransparency=CFG.ESP.ChamsTransparency
    o.Chams.Parent=workspace

    function o:hide()
        for _,d in pairs({self.Box,self.BoxOut,self.Name,self.Dist,
            self.HPBar,self.HPBg,self.Tracer,self.HeadDot}) do d.Visible=false end
        for _,b in pairs(self.Bones) do b.Visible=false end
        self.Chams.Adornee=nil
    end

    function o:update()
        if not CFG.ESP.Enabled or player==LP or not enemy(player) or not alive(player) then
            self:hide(); return
        end
        local char=getChar(player); local root=getRoot(player)
        local head=getHead(player); local hum=getHum(player)
        if not char or not root or not head or not hum then self:hide(); return end
        local rpos=root.Position
        local sp,depth,vis=w2s(rpos)
        if depth<=0 then self:hide(); return end
        local dist=(rpos-Camera.CFrame.Position).Magnitude
        if dist>CFG.ESP.MaxDistance then self:hide(); return end

        local col=CFG.ESP.RainbowESP and rainbow()
            or (CFG.ESP.VisibilityCheck and (vis and CFG.ESP.VisibleColor or CFG.ESP.HiddenColor))
            or (CFG.ESP.TeamColor and player.Team and player.TeamColor.Color)
            or CFG.ESP.BoxColor

        local topSP=w2s((head.CFrame*CFrame.new(0,head.Size.Y/2+0.1,0)).Position)
        local botSP=w2s((root.CFrame*CFrame.new(0,-3,0)).Position)
        local h=math.abs(topSP.Y-botSP.Y); local bw=h*0.65
        local bx=sp.X-bw/2; local by=topSP.Y
        local vp=Camera.ViewportSize

        if CFG.ESP.Boxes then
            self.BoxOut.Size=Vector2.new(bw+2,h+2); self.BoxOut.Position=Vector2.new(bx-1,by-1); self.BoxOut.Visible=true
            self.Box.Size=Vector2.new(bw,h); self.Box.Position=Vector2.new(bx,by)
            self.Box.Color=col; self.Box.Thickness=CFG.ESP.BoxThickness; self.Box.Visible=true
        else self.Box.Visible=false; self.BoxOut.Visible=false end

        if CFG.ESP.Names then
            self.Name.Text=player.DisplayName
            self.Name.Position=Vector2.new(sp.X,by-18)
            self.Name.Color=CFG.ESP.NameColor; self.Name.Visible=true
        else self.Name.Visible=false end

        if CFG.ESP.Distance then
            self.Dist.Text=string.format("[%dm]",math.floor(dist/3))
            self.Dist.Position=Vector2.new(sp.X,by+h+2)
            self.Dist.Color=CFG.ESP.DistColor; self.Dist.Visible=true
        else self.Dist.Visible=false end

        if CFG.ESP.Health then
            local ratio=math.clamp(hum.Health/hum.MaxHealth,0,1)
            local bX=CFG.ESP.HealthBarSide=="Left" and (bx-7) or (bx+bw+3)
            local hpH=h*ratio
            local hpC=Color3.fromRGB(math.floor(255*(1-ratio)),math.floor(255*ratio),0)
            self.HPBg.Size=Vector2.new(4,h); self.HPBg.Position=Vector2.new(bX,by); self.HPBg.Visible=true
            self.HPBar.Size=Vector2.new(4,hpH); self.HPBar.Position=Vector2.new(bX,by+h-hpH)
            self.HPBar.Color=hpC; self.HPBar.Visible=true
        else self.HPBar.Visible=false; self.HPBg.Visible=false end

        if CFG.ESP.Tracers then
            local oy=CFG.ESP.TracerOrigin=="Bottom" and vp.Y or CFG.ESP.TracerOrigin=="Top" and 0 or vp.Y/2
            self.Tracer.From=Vector2.new(vp.X/2,oy); self.Tracer.To=Vector2.new(sp.X,by+h)
            self.Tracer.Color=CFG.ESP.RainbowESP and rainbow() or CFG.ESP.TracerColor
            self.Tracer.Thickness=CFG.ESP.TracerThickness; self.Tracer.Visible=true
        else self.Tracer.Visible=false end

        if CFG.ESP.HeadDot then
            local hp=w2s(head.Position)
            self.HeadDot.Position=hp; self.HeadDot.Radius=CFG.ESP.HeadDotRadius
            self.HeadDot.Color=CFG.ESP.HeadDotColor; self.HeadDot.Visible=true
        else self.HeadDot.Visible=false end

        if CFG.ESP.Skeleton then
            for i,pair in ipairs(BONES) do
                local a=char:FindFirstChild(pair[1]); local b2=char:FindFirstChild(pair[2])
                local ln=self.Bones[i]
                if a and b2 then
                    local s1,d1=w2s(a.Position); local s2,d2=w2s(b2.Position)
                    if d1>0 and d2>0 then
                        ln.From=s1; ln.To=s2
                        ln.Color=CFG.ESP.RainbowESP and rainbow() or CFG.ESP.SkeletonColor
                        ln.Visible=true
                    else ln.Visible=false end
                else ln.Visible=false end
            end
        else for _,b in pairs(self.Bones) do b.Visible=false end end

        if CFG.ESP.Chams then
            self.Chams.Adornee=char
            self.Chams.Color3=CFG.ESP.ChamsColor
            self.Chams.SurfaceColor3=CFG.ESP.ChamsColor
            self.Chams.SurfaceTransparency=CFG.ESP.ChamsTransparency
        else self.Chams.Adornee=nil end
    end

    function o:remove()
        for _,d in pairs({self.Box,self.BoxOut,self.Name,self.Dist,
            self.HPBar,self.HPBg,self.Tracer,self.HeadDot}) do pcall(function() d:Remove() end) end
        for _,b in pairs(self.Bones) do pcall(function() b:Remove() end) end
        pcall(function() self.Chams:Destroy() end)
    end

    ESPPool[player]=o
    return o
end

-- ══════════════════════════════════════════════════════════════
--  AIMBOT
-- ══════════════════════════════════════════════════════════════
local FOVCircle=newDraw("Circle",{Visible=false,Filled=false,Color=Color3.new(1,1,1),Thickness=1,NumSides=64})

local function bestTarget()
    local best,score=nil,math.huge
    local vp=Camera.ViewportSize
    local ctr=Vector2.new(vp.X/2,vp.Y/2)
    for _,p in ipairs(Players:GetPlayers()) do
        if p==LP then continue end
        if CFG.Aimbot.TeamCheck and not enemy(p) then continue end
        if not alive(p) then continue end
        local part=hitPart(p); if not part then continue end
        local sp,d,vis=w2s(part.Position)
        if d<=0 then continue end
        if CFG.Aimbot.VisCheck and not vis then continue end
        local sd=(sp-ctr).Magnitude
        if sd>CFG.Aimbot.FOV then continue end
        local hum=getHum(p)
        local s=CFG.Aimbot.Target=="LowestHP" and (hum and hum.Health or math.huge) or sd
        if s<score then score=s; best=p end
    end
    return best
end

-- ══════════════════════════════════════════════════════════════
--  MISC DRAWING
-- ══════════════════════════════════════════════════════════════
local CrossH  =newDraw("Line",{Visible=false,Color=Color3.new(1,1,1),Thickness=1})
local CrossV  =newDraw("Line",{Visible=false,Color=Color3.new(1,1,1),Thickness=1})
local SpecLbl =newDraw("Text",{Visible=false,Color=Color3.fromRGB(255,180,0),Size=13,Font=Drawing.Fonts.UI,Outline=true})
local FPSLbl  =newDraw("Text",{Visible=false,Color=Color3.fromRGB(200,200,200),Size=13,Font=Drawing.Fonts.UI,Outline=true})
local PingLbl =newDraw("Text",{Visible=false,Color=Color3.fromRGB(200,200,200),Size=13,Font=Drawing.Fonts.UI,Outline=true})
local WaterMrk=newDraw("Text",{Visible=true,Color=Color3.fromRGB(255,180,0),Size=15,Font=Drawing.Fonts.UI,Outline=true,
    Text="64x Client  v"..CLIENT.Version,Position=Vector2.new(8,8)})

-- ══════════════════════════════════════════════════════════════
--  MAIN CLIENT — starts after key validated
-- ══════════════════════════════════════════════════════════════
local function startClient()
    local trigCD=0
    local fCount,fTimer,lastFPS=0,0,0

    -- noclip
    RunService.Stepped:Connect(function()
        if not CFG.Misc.Noclip then return end
        local c=getChar(LP); if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end)

    -- fullbright / fog
    RunService.Heartbeat:Connect(function()
        if CFG.Misc.FullBright then
            Lighting.Brightness=2; Lighting.ClockTime=14
            Lighting.FogEnd=100000; Lighting.GlobalShadows=false
            Lighting.Ambient=Color3.new(1,1,1)
        end
        if CFG.Misc.NoFog then Lighting.FogEnd=100000 end
    end)

    -- third person
    RunService.Heartbeat:Connect(function()
        if CFG.Misc.ThirdPerson then
            local c=getChar(LP)
            if c then
                local r=c:FindFirstChild("HumanoidRootPart")
                if r then
                    Camera.CameraType=Enum.CameraType.Attach
                    Camera.CFrame=CFrame.new(r.Position+Vector3.new(0,2,CFG.Misc.TPDist),r.Position)
                end
            end
        else
            if Camera.CameraType==Enum.CameraType.Attach then
                Camera.CameraType=Enum.CameraType.Custom
            end
        end
    end)

    -- anti-afk
    if CFG.Misc.AntiAFK then
        task.spawn(function()
            while task.wait(55) do
                pcall(function()
                    local vrs=game:GetService("VirtualInputManager")
                    vrs:SendKeyEvent(true,Enum.KeyCode.A,false,game)
                    task.wait(0.1)
                    vrs:SendKeyEvent(false,Enum.KeyCode.A,false,game)
                end)
            end
        end)
    end

    -- main render loop
    RunService.Heartbeat:Connect(function(dt)
        local vp=Camera.ViewportSize

        -- fov override
        if CFG.FOV.Enabled then
            pcall(function() Camera.FieldOfView=CFG.FOV.Value end)
        end

        -- fov circle
        FOVCircle.Position=Vector2.new(vp.X/2,vp.Y/2)
        FOVCircle.Radius=CFG.Aimbot.FOV
        FOVCircle.Visible=CFG.Aimbot.Enabled and CFG.Aimbot.FOVVisible
        FOVCircle.Color=CFG.Aimbot.FOVColor
        FOVCircle.Filled=CFG.Aimbot.FOVFilled

        -- aimbot
        if CFG.Aimbot.Enabled then
            local held=UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            if held or CFG.Aimbot.TriggerBot then
                local tgt=bestTarget()
                if tgt then
                    local part=hitPart(tgt)
                    if part then
                        local tpos=part.Position
                        if CFG.Aimbot.Prediction then
                            local r=getRoot(tgt)
                            if r and r:IsA("BasePart") then
                                tpos=tpos+r.AssemblyLinearVelocity*CFG.Aimbot.PredValue
                            end
                        end
                        if held then
                            local tcf=CFrame.new(Camera.CFrame.Position,tpos)
                            Camera.CFrame=Camera.CFrame:Lerp(tcf,1-math.clamp(CFG.Aimbot.Smoothness,0,0.99))
                        end
                        if CFG.Aimbot.TriggerBot then
                            trigCD=trigCD-dt
                            if trigCD<=0 then
                                local sp2=w2s(tpos)
                                if (sp2-Vector2.new(vp.X/2,vp.Y/2)).Magnitude<20 then
                                    trigCD=CFG.Aimbot.TriggerDelay
                                end
                            end
                        end
                    end
                end
            end
        end

        -- crosshair
        local cx,cy=vp.X/2,vp.Y/2; local cs=CFG.Misc.CrossSize
        CrossH.Visible=CFG.Misc.Crosshair; CrossV.Visible=CFG.Misc.Crosshair
        if CFG.Misc.Crosshair then
            CrossH.From=Vector2.new(cx-cs,cy); CrossH.To=Vector2.new(cx+cs,cy); CrossH.Color=CFG.Misc.CrossColor
            CrossV.From=Vector2.new(cx,cy-cs); CrossV.To=Vector2.new(cx,cy+cs); CrossV.Color=CFG.Misc.CrossColor
        end

        -- spectator list
        if CFG.Misc.SpecList then
            local specs={}
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LP then
                    local subj=p.CameraSubject; local lc=getChar(LP)
                    if subj and lc and lc:IsAncestorOf(subj) then
                        table.insert(specs,p.DisplayName)
                    end
                end
            end
            if #specs>0 then
                SpecLbl.Text="Spectators: "..table.concat(specs,", ")
                SpecLbl.Position=Vector2.new(10,vp.Y-30)
                SpecLbl.Visible=true
            else SpecLbl.Visible=false end
        else SpecLbl.Visible=false end

        -- fps/ping
        fCount=fCount+1; fTimer=fTimer+dt
        if fTimer>=1 then lastFPS=fCount; fCount=0; fTimer=0 end
        FPSLbl.Visible=CFG.Misc.ShowFPS
        FPSLbl.Text="FPS: "..lastFPS
        FPSLbl.Position=Vector2.new(vp.X-90,8)
        local ok2,ping=pcall(function()
            return math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        PingLbl.Visible=CFG.Misc.ShowPing
        PingLbl.Text="Ping: "..(ok2 and ping or "?").."ms"
        PingLbl.Position=Vector2.new(vp.X-90,24)

        -- esp update
        for _,obj in pairs(ESPPool) do obj:update() end
    end)

    -- ESP lifecycle
    local function onAdded(p)
        if p==LP then return end
        p.CharacterAdded:Connect(function()
            task.wait(0.5)
            if not ESPPool[p] then makeESP(p) end
        end)
        if p.Character then task.wait(0.3); makeESP(p) end
    end
    for _,p in ipairs(Players:GetPlayers()) do task.spawn(onAdded,p) end
    Players.PlayerAdded:Connect(onAdded)
    Players.PlayerRemoving:Connect(function(p)
        if ESPPool[p] then ESPPool[p]:remove(); ESPPool[p]=nil end
    end)

    -- Rayfield GUI
    local Library
    local ok2,res=pcall(function()
        return loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"
        ))()
    end)
    if ok2 then Library=res end

    if Library then
        local Win=Library:CreateWindow({
            Name="64x Client",
            LoadingTitle="64x Client",
            LoadingSubtitle="Operation 1  ·  v"..CLIENT.Version,
            ConfigurationSaving={Enabled=true,FolderName="64xClient",FileName="cfg"},
            KeySystem=false,
        })

        local ET=Win:CreateTab("ESP",4483362458)
        ET:CreateSection("General")
        ET:CreateToggle({Name="Master ESP",CurrentValue=CFG.ESP.Enabled,Flag="ESPEnabled",Callback=function(v) CFG.ESP.Enabled=v end})
        ET:CreateToggle({Name="Boxes",CurrentValue=CFG.ESP.Boxes,Flag="ESPBoxes",Callback=function(v) CFG.ESP.Boxes=v end})
        ET:CreateToggle({Name="Names",CurrentValue=CFG.ESP.Names,Flag="ESPNames",Callback=function(v) CFG.ESP.Names=v end})
        ET:CreateToggle({Name="Distance",CurrentValue=CFG.ESP.Distance,Flag="ESPDist",Callback=function(v) CFG.ESP.Distance=v end})
        ET:CreateToggle({Name="Health Bar",CurrentValue=CFG.ESP.Health,Flag="ESPHealth",Callback=function(v) CFG.ESP.Health=v end})
        ET:CreateToggle({Name="Tracers",CurrentValue=CFG.ESP.Tracers,Flag="ESPTracers",Callback=function(v) CFG.ESP.Tracers=v end})
        ET:CreateToggle({Name="Skeleton",CurrentValue=CFG.ESP.Skeleton,Flag="ESPSkeleton",Callback=function(v) CFG.ESP.Skeleton=v end})
        ET:CreateToggle({Name="Head Dot",CurrentValue=CFG.ESP.HeadDot,Flag="ESPHeadDot",Callback=function(v) CFG.ESP.HeadDot=v end})
        ET:CreateToggle({Name="Chams",CurrentValue=CFG.ESP.Chams,Flag="ESPChams",Callback=function(v) CFG.ESP.Chams=v end})
        ET:CreateToggle({Name="Rainbow",CurrentValue=CFG.ESP.RainbowESP,Flag="ESPRainbow",Callback=function(v) CFG.ESP.RainbowESP=v end})
        ET:CreateToggle({Name="Visibility Check",CurrentValue=CFG.ESP.VisibilityCheck,Flag="ESPVisCheck",Callback=function(v) CFG.ESP.VisibilityCheck=v end})
        ET:CreateToggle({Name="Team Check",CurrentValue=CFG.ESP.TeamCheck,Flag="ESPTeamCheck",Callback=function(v) CFG.ESP.TeamCheck=v end})
        ET:CreateSection("Colours & Range")
        ET:CreateColorPicker({Name="Box Colour",Color=CFG.ESP.BoxColor,Flag="ESPBoxCol",Callback=function(v) CFG.ESP.BoxColor=v end})
        ET:CreateColorPicker({Name="Tracer Colour",Color=CFG.ESP.TracerColor,Flag="ESPTracerCol",Callback=function(v) CFG.ESP.TracerColor=v end})
        ET:CreateColorPicker({Name="Skeleton Colour",Color=CFG.ESP.SkeletonColor,Flag="ESPSkelCol",Callback=function(v) CFG.ESP.SkeletonColor=v end})
        ET:CreateColorPicker({Name="Head Dot Colour",Color=CFG.ESP.HeadDotColor,Flag="ESPHDCol",Callback=function(v) CFG.ESP.HeadDotColor=v end})
        ET:CreateColorPicker({Name="Chams Colour",Color=CFG.ESP.ChamsColor,Flag="ESPChamsCol",Callback=function(v) CFG.ESP.ChamsColor=v end})
        ET:CreateColorPicker({Name="Visible Colour",Color=CFG.ESP.VisibleColor,Flag="ESPVisCol",Callback=function(v) CFG.ESP.VisibleColor=v end})
        ET:CreateColorPicker({Name="Hidden Colour",Color=CFG.ESP.HiddenColor,Flag="ESPHidCol",Callback=function(v) CFG.ESP.HiddenColor=v end})
        ET:CreateSlider({Name="Max Distance",Range={100,2000},Increment=50,CurrentValue=CFG.ESP.MaxDistance,Flag="ESPMaxDist",Callback=function(v) CFG.ESP.MaxDistance=v end})
        ET:CreateSlider({Name="Box Thickness",Range={1,4},Increment=1,CurrentValue=CFG.ESP.BoxThickness,Flag="ESPBoxThick",Callback=function(v) CFG.ESP.BoxThickness=v end})
        ET:CreateSlider({Name="Tracer Thickness",Range={1,4},Increment=1,CurrentValue=CFG.ESP.TracerThickness,Flag="ESPTracerThick",Callback=function(v) CFG.ESP.TracerThickness=v end})
        ET:CreateSlider({Name="Head Dot Radius",Range={2,14},Increment=1,CurrentValue=CFG.ESP.HeadDotRadius,Flag="ESPHDRad",Callback=function(v) CFG.ESP.HeadDotRadius=v end})
        ET:CreateDropdown({Name="Tracer Origin",Options={"Bottom","Center","Top"},CurrentOption=CFG.ESP.TracerOrigin,Flag="ESPTracerOr",Callback=function(v) CFG.ESP.TracerOrigin=v end})
        ET:CreateDropdown({Name="Health Bar Side",Options={"Left","Right"},CurrentOption=CFG.ESP.HealthBarSide,Flag="ESPHPSide",Callback=function(v) CFG.ESP.HealthBarSide=v end})

        local AT=Win:CreateTab("Aimbot",4483362458)
        AT:CreateSection("Settings")
        AT:CreateToggle({Name="Aimbot",CurrentValue=CFG.Aimbot.Enabled,Flag="AimEnabled",Callback=function(v) CFG.Aimbot.Enabled=v end})
        AT:CreateToggle({Name="Prediction",CurrentValue=CFG.Aimbot.Prediction,Flag="AimPred",Callback=function(v) CFG.Aimbot.Prediction=v end})
        AT:CreateToggle({Name="Visibility Check",CurrentValue=CFG.Aimbot.VisCheck,Flag="AimVisCheck",Callback=function(v) CFG.Aimbot.VisCheck=v end})
        AT:CreateToggle({Name="Team Check",CurrentValue=CFG.Aimbot.TeamCheck,Flag="AimTeamCheck",Callback=function(v) CFG.Aimbot.TeamCheck=v end})
        AT:CreateToggle({Name="FOV Circle",CurrentValue=CFG.Aimbot.FOVVisible,Flag="AimFOVVis",Callback=function(v) CFG.Aimbot.FOVVisible=v end})
        AT:CreateToggle({Name="Filled FOV",CurrentValue=CFG.Aimbot.FOVFilled,Flag="AimFOVFill",Callback=function(v) CFG.Aimbot.FOVFilled=v end})
        AT:CreateToggle({Name="TriggerBot",CurrentValue=CFG.Aimbot.TriggerBot,Flag="AimTrigger",Callback=function(v) CFG.Aimbot.TriggerBot=v end})
        AT:CreateSection("Values")
        AT:CreateSlider({Name="Smoothness",Range={0,99},Increment=1,CurrentValue=CFG.Aimbot.Smoothness*100,Flag="AimSmooth",Callback=function(v) CFG.Aimbot.Smoothness=v/100 end})
        AT:CreateSlider({Name="FOV Radius",Range={10,500},Increment=5,CurrentValue=CFG.Aimbot.FOV,Flag="AimFOV",Callback=function(v) CFG.Aimbot.FOV=v end})
        AT:CreateSlider({Name="Prediction",Range={1,50},Increment=1,CurrentValue=CFG.Aimbot.PredValue*100,Flag="AimPredVal",Callback=function(v) CFG.Aimbot.PredValue=v/100 end})
        AT:CreateSlider({Name="Trigger Delay (ms)",Range={10,500},Increment=10,CurrentValue=CFG.Aimbot.TriggerDelay*1000,Flag="AimTrigDelay",Callback=function(v) CFG.Aimbot.TriggerDelay=v/1000 end})
        AT:CreateColorPicker({Name="FOV Colour",Color=CFG.Aimbot.FOVColor,Flag="AimFOVCol",Callback=function(v) CFG.Aimbot.FOVColor=v end})
        AT:CreateDropdown({Name="Target Priority",Options={"Closest","LowestHP"},CurrentOption=CFG.Aimbot.Target,Flag="AimTarget",Callback=function(v) CFG.Aimbot.Target=v end})
        AT:CreateDropdown({Name="Hitbox",Options={"Head","Neck","Torso","Random"},CurrentOption=CFG.Aimbot.Hitbox,Flag="AimHitbox",Callback=function(v) CFG.Aimbot.Hitbox=v end})

        local FT=Win:CreateTab("FOV",4483362458)
        FT:CreateSection("Field of View")
        FT:CreateToggle({Name="FOV Override",CurrentValue=CFG.FOV.Enabled,Flag="FOVEnabled",Callback=function(v) CFG.FOV.Enabled=v end})
        FT:CreateSlider({Name="FOV Value",Range={60,120},Increment=1,CurrentValue=CFG.FOV.Value,Flag="FOVValue",Callback=function(v) CFG.FOV.Value=v end})

        local MT=Win:CreateTab("Misc",4483362458)
        MT:CreateSection("Visual")
        MT:CreateToggle({Name="Noclip",CurrentValue=CFG.Misc.Noclip,Flag="MiscNoclip",Callback=function(v) CFG.Misc.Noclip=v end})
        MT:CreateToggle({Name="Fullbright",CurrentValue=CFG.Misc.FullBright,Flag="MiscFB",Callback=function(v) CFG.Misc.FullBright=v end})
        MT:CreateToggle({Name="No Fog",CurrentValue=CFG.Misc.NoFog,Flag="MiscNoFog",Callback=function(v) CFG.Misc.NoFog=v end})
        MT:CreateToggle({Name="Third Person",CurrentValue=CFG.Misc.ThirdPerson,Flag="MiscTP",Callback=function(v) CFG.Misc.ThirdPerson=v end})
        MT:CreateSlider({Name="Third Person Dist",Range={5,30},Increment=1,CurrentValue=CFG.Misc.TPDist,Flag="MiscTPDist",Callback=function(v) CFG.Misc.TPDist=v end})
        MT:CreateToggle({Name="Crosshair",CurrentValue=CFG.Misc.Crosshair,Flag="MiscCross",Callback=function(v) CFG.Misc.Crosshair=v end})
        MT:CreateColorPicker({Name="Crosshair Colour",Color=CFG.Misc.CrossColor,Flag="MiscCrossCol",Callback=function(v) CFG.Misc.CrossColor=v end})
        MT:CreateSlider({Name="Crosshair Size",Range={4,30},Increment=1,CurrentValue=CFG.Misc.CrossSize,Flag="MiscCrossSize",Callback=function(v) CFG.Misc.CrossSize=v end})
        MT:CreateSection("Utility")
        MT:CreateToggle({Name="Anti AFK",CurrentValue=CFG.Misc.AntiAFK,Flag="MiscAFK",Callback=function(v) CFG.Misc.AntiAFK=v end})
        MT:CreateToggle({Name="Show FPS",CurrentValue=CFG.Misc.ShowFPS,Flag="MiscFPS",Callback=function(v) CFG.Misc.ShowFPS=v end})
        MT:CreateToggle({Name="Show Ping",CurrentValue=CFG.Misc.ShowPing,Flag="MiscPing",Callback=function(v) CFG.Misc.ShowPing=v end})
        MT:CreateToggle({Name="Spectator List",CurrentValue=CFG.Misc.SpecList,Flag="MiscSpec",Callback=function(v) CFG.Misc.SpecList=v end})

        Library:Notify({Title="64x Client",Content="Loaded  ·  Operation 1  ·  v"..CLIENT.Version,Duration=5})
    else
        warn("[64x] Rayfield failed — Drawing-only mode")
    end
end

-- ══════════════════════════════════════════════════════════════
--  BOOT
-- ══════════════════════════════════════════════════════════════
showKeyScreen(function(valid)
    if valid then startClient() end
end)
