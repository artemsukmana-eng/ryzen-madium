-- RYZEN MADIUM v6 - Ultra Stable
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local ESPData = {}
local DrawList = {}

-- Settings
local AimOn = false
local SAimOn = false
local AimSm = 3
local AimFov = 120
local AimPt = "Head"
local AutoSh = false
local TmChk = true
local SHC = 100
local ESPOn = true
local ESPHp = true
local ESPHd = true
local ESPSk = true
local ESPSn = true
local ESPNm = true
local ESPDs = true
local NRcl = false
local RFir = false
local WSpd = 16
local JPwr = 50
local TStr = false
local SDis = 5
local SSpd = 30
local AAim = false
local AAMd = "Down"

-- Find closest enemy (full character)
local function GetClosestEnemyFull()
    local best = nil
    local bestD = AimFov
    local cen = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local pls = Players:GetPlayers()
    for i = 1, #pls do
        local pl = pls[i]
        if pl ~= LocalPlayer and (not TmChk or pl.Team ~= LocalPlayer.Team) then
            local ch = pl.Character
            if ch then
                local hd = ch:FindFirstChild("Head")
                local hu = ch:FindFirstChild("Humanoid")
                if hd and hu and hu.Health > 0 then
                    local pos, on = Camera:WorldToViewportPoint(hd.Position)
                    if on then
                        local sp = Vector2.new(pos.X, pos.Y)
                        local d = (sp - cen).Magnitude
                        if d < bestD then
                            bestD = d
                            best = pl
                        end
                    end
                end
            end
        end
    end
    return best
end

-- Find aimbot target (screen pos)
local function GetAimTarget()
    local best = nil
    local bestD = AimFov
    local cen = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local pls = Players:GetPlayers()
    for i = 1, #pls do
        local pl = pls[i]
        if pl ~= LocalPlayer and (not TmChk or pl.Team ~= LocalPlayer.Team) then
            local ch = pl.Character
            if ch then
                local pt = ch:FindFirstChild(AimPt)
                local hu = ch:FindFirstChild("Humanoid")
                if pt and hu and hu.Health > 0 then
                    local pos, on = Camera:WorldToViewportPoint(pt.Position)
                    if on then
                        local sp = Vector2.new(pos.X, pos.Y)
                        local d = (sp - cen).Magnitude
                        if d < bestD then
                            bestD = d
                            best = sp
                        end
                    end
                end
            end
        end
    end
    return best
end

-- Target Strafe
local function DoTargetStrafe()
    if not TStr then return end
    local ch = LocalPlayer.Character
    if not ch then return end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    local hum = ch:FindFirstChild("Humanoid")
    if not hrp or not hum then return end

    local tgt = GetClosestEnemyFull()
    if not tgt or not tgt.Character then return end
    local tHd = tgt.Character:FindFirstChild("Head")
    local tRt = tgt.Character:FindFirstChild("HumanoidRootPart")
    if not tHd or not tRt then return end

    local dir = (hrp.Position - tHd.Position).Unit
    if dir.Magnitude < 0.01 then dir = Vector3.new(1,0,0) end
    local base = tHd.Position + dir * SDis
    local t = tick()
    local strafe = Vector3.new(math.sin(t * (SSpd/10)), 0, math.cos(t * (SSpd/10)))
    local fPos = base + strafe * SDis
    fPos = Vector3.new(fPos.X, tHd.Position.Y, fPos.Z)

    hrp.CFrame = CFrame.new(fPos)
    hrp.Velocity = Vector3.zero
    hum.AutoRotate = false
end

-- Anti Aim
local function DoAntiAim()
    if not AAim then return end
    local ch = LocalPlayer.Character
    if not ch then return end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    local hum = ch:FindFirstChild("Humanoid")
    if not hrp or not hum then return end

    hum.AutoRotate = false
    local t = tick()
    local cf = nil

    if AAMd == "Down" then
        cf = CFrame.new(hrp.Position) * CFrame.Angles(math.rad(90), 0, 0)
    elseif AAMd == "Up" then
        cf = CFrame.new(hrp.Position) * CFrame.Angles(math.rad(-90), 0, 0)
    elseif AAMd == "Spin" then
        cf = CFrame.new(hrp.Position) * CFrame.Angles(math.rad(-90), t * 10, 0)
    elseif AAMd == "Jitter" then
        local ang = math.sin(t * 30) > 0 and 90 or -90
        cf = CFrame.new(hrp.Position) * CFrame.Angles(math.rad(ang), 0, 0)
    elseif AAMd == "Random" then
        cf = CFrame.new(hrp.Position) * CFrame.Angles(math.rad(math.random(-90,90)), math.rad(math.random(0,360)), 0)
    end

    if cf then
        ch:PivotTo(cf)
    end
    hrp.Velocity = Vector3.zero
end

-- Silent Aim
local OldRay = Workspace.Raycast
pcall(function()
    Workspace.Raycast = function(orig, dir, par)
        if SAimOn then
            local il = par and par.FilterDescendantsInstances or {}
            local bt = nil
            local bd = 999999
            local pls = Players:GetPlayers()
            for i = 1, #pls do
                local pl = pls[i]
                if pl ~= LocalPlayer and pl.Team ~= LocalPlayer.Team then
                    local ch = pl.Character
                    if ch then
                        local hd = ch:FindFirstChild("Head")
                        local hu = ch:FindFirstChild("Humanoid")
                        if hd and hu and hu.Health > 0 then
                            local ign = false
                            for j = 1, #il do
                                if ch:IsAncestorOf(il[j]) then ign = true break end
                            end
                            if not ign then
                                local d = (orig - hd.Position).Magnitude
                                if d < bd then bd = d bt = hd end
                            end
                        end
                    end
                end
            end
            if bt and math.random(1,100) <= SHC then
                local nd = (bt.Position - orig).Unit
                return OldRay(Workspace, orig, nd * dir.Magnitude, par)
            end
        end
        return OldRay(Workspace, orig, dir, par)
    end
end)

-- ESP
local function UpESP()
    for pl, d in pairs(ESPData) do
        for i = 1, #d do pcall(function() d[i]:Remove() end) end
        ESPData[pl] = {}
    end
    if not ESPOn then return end

    local pls = Players:GetPlayers()
    for i = 1, #pls do
        local pl = pls[i]
        if pl ~= LocalPlayer and pl.Character then
            local ch = pl.Character
            local hu = ch:FindFirstChild("Humanoid")
            local hd = ch:FindFirstChild("Head")
            local rt = ch:FindFirstChild("HumanoidRootPart")
            if hu and hd and rt and hu.Health > 0 then
                local hp, on = Camera:WorldToViewportPoint(hd.Position)
                if on then
                    local rp = Camera:WorldToViewportPoint(rt.Position)
                    local bH = math.abs(hp.Y - rp.Y) * 2.2
                    local bW = bH * 0.55
                    local bX = hp.X - bW/2
                    local bY = hp.Y - bH * 0.15
                    local isT = pl.Team == LocalPlayer.Team
                    local cl = isT and Color3.new(0.4,1,0.4) or Color3.new(1,1,1)
                    local ds = math.floor((Camera.CFrame.Position - rt.Position).Magnitude)

                    -- Corner Box
                    local cds = {
                        {bX, bY+8, bX, bY}, {bX, bY, bX+8, bY},
                        {bX+bW-8, bY, bX+bW, bY}, {bX+bW, bY, bX+bW, bY+8},
                        {bX, bY+bH-8, bX, bY+bH}, {bX, bY+bH, bX+8, bY+bH},
                        {bX+bW-8, bY+bH, bX+bW, bY+bH}, {bX+bW, bY+bH, bX+bW, bY+bH-8},
                    }
                    for j = 1, #cds do
                        local c = cds[j]
                        local ln = Drawing.new("Line")
                        ln.From = Vector2.new(c[1], c[2])
                        ln.To = Vector2.new(c[3], c[4])
                        ln.Color = cl
                        ln.Thickness = 2
                        ln.Visible = true
                        table.insert(ESPData[pl], ln)
                    end

                    -- Health Bar
                    if ESPHp then
                        local hpp = hu.Health / hu.MaxHealth
                        local barH = bH * hpp
                        local bg = Drawing.new("Square")
                        bg.Position = Vector2.new(bX-6, bY)
                        bg.Size = Vector2.new(2, bH)
                        bg.Color = Color3.new(0.1,0.1,0.1)
                        bg.Filled = true
                        bg.Visible = true
                        table.insert(ESPData[pl], bg)
                        local br = Drawing.new("Square")
                        br.Position = Vector2.new(bX-6, bY+bH-barH)
                        br.Size = Vector2.new(2, barH)
                        br.Color = hpp > 0.6 and Color3.new(0,1,0.4) or hpp > 0.3 and Color3.new(1,1,0) or Color3.new(1,0.2,0.2)
                        br.Filled = true
                        br.Visible = true
                        table.insert(ESPData[pl], br)
                    end

                    -- Head Dot
                    if ESPHd then
                        local dt = Drawing.new("Circle")
                        dt.Position = Vector2.new(hp.X, hp.Y)
                        dt.Radius = 4
                        dt.Color = cl
                        dt.Filled = true
                        dt.NumSides = 32
                        dt.Visible = true
                        table.insert(ESPData[pl], dt)
                    end

                    -- Snaplines
                    if ESPSn then
                        local sl = Drawing.new("Line")
                        sl.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                        sl.To = Vector2.new(hp.X, hp.Y)
                        sl.Color = cl
                        sl.Thickness = 1
                        sl.Transparency = 0.6
                        sl.Visible = true
                        table.insert(ESPData[pl], sl)
                    end

                    -- Name
                    if ESPNm then
                        local tx = Drawing.new("Text")
                        tx.Text = pl.Name
                        tx.Position = Vector2.new(hp.X, bY-12)
                        tx.Color = Color3.new(1,1,1)
                        tx.Size = 12
                        tx.Center = true
                        tx.Outline = true
                        tx.Visible = true
                        table.insert(ESPData[pl], tx)
                    end

                    -- Distance
                    if ESPDs then
                        local dx = Drawing.new("Text")
                        dx.Text = ds .. "m"
                        dx.Position = Vector2.new(hp.X, bY+bH+2)
                        dx.Color = Color3.new(0.8,0.8,0.8)
                        dx.Size = 11
                        dx.Center = true
                        dx.Outline = true
                        dx.Visible = true
                        table.insert(ESPData[pl], dx)
                    end
                end
            end
        end
    end
end

-- Misc
local function DoMisc()
    if NRcl or RFir then
        for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if t:IsA("Tool") then
                if NRcl and t:FindFirstChild("Recoil") then t.Recoil:Destroy() end
                if RFir and t:FindFirstChild("FireRate") then t.FireRate.Value = 0.001 end
            end
        end
        if LocalPlayer.Character then
            local t = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if t then
                if NRcl and t:FindFirstChild("Recoil") then t.Recoil:Destroy() end
                if RFir and t:FindFirstChild("FireRate") then t.FireRate.Value = 0.001 end
            end
        end
    end
    if WSpd ~= 16 and LocalPlayer.Character then
        local hu = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hu then hu.WalkSpeed = WSpd end
    end
    if JPwr ~= 50 and LocalPlayer.Character then
        local hu = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hu then hu.JumpPower = JPwr end
    end
end

-- Init ESP
local pls = Players:GetPlayers()
for i = 1, #pls do
    if pls[i] ~= LocalPlayer then ESPData[pls[i]] = {} end
end
Players.PlayerAdded:Connect(function(pl)
    if pl ~= LocalPlayer then wait(1) ESPData[pl] = {} end
end)
Players.PlayerRemoving:Connect(function(pl)
    if ESPData[pl] then
        for i = 1, #ESPData[pl] do pcall(function() ESPData[pl][i]:Remove() end) end
        ESPData[pl] = nil
    end
end)

-- Main Loop
RunService.RenderStepped:Connect(function()
    if AimOn then
        local t = GetAimTarget()
        if t then
            local c = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            local d = t - c
            mousemoverel(d.X/(AimSm*8), d.Y/(AimSm*8))
            if AutoSh then mouse1press() end
        else
            if AutoSh then mouse1release() end
        end
    end
    UpESP()
    DoMisc()
    DoTargetStrafe()
    DoAntiAim()
end)

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "RyzenMad"
pcall(function() sg.Parent = game:GetService("CoreGui") end)
if not sg.Parent then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local mf = Instance.new("Frame")
mf.Size = UDim2.new(0,300,0,520)
mf.Position = UDim2.new(0.5,-150,0.5,-260)
mf.BackgroundColor3 = Color3.fromRGB(10,10,16)
mf.BorderSizePixel = 0
mf.Parent = sg
Instance.new("UICorner").CornerRadius = UDim.new(0,6).Parent = mf

local hd = Instance.new("Frame")
hd.Size = UDim2.new(1,0,0,36)
hd.BackgroundColor3 = Color3.fromRGB(15,15,24)
hd.BorderSizePixel = 0
hd.Parent = mf
Instance.new("UICorner").CornerRadius = UDim.new(0,6).Parent = hd

local tl = Instance.new("TextLabel")
tl.Text = "RYZEN v6"
tl.Size = UDim2.new(0,150,0,26)
tl.Position = UDim2.new(0,12,0,5)
tl.BackgroundTransparency = 1
tl.TextColor3 = Color3.fromRGB(60,140,255)
tl.TextSize = 14
tl.Font = Enum.Font.GothamBold
tl.TextXAlignment = Enum.TextXAlignment.Left
tl.Parent = hd

local cb = Instance.new("TextButton")
cb.Text = "X"
cb.Size = UDim2.new(0,26,0,26)
cb.Position = UDim2.new(1,-34,0,5)
cb.BackgroundColor3 = Color3.fromRGB(40,40,55)
cb.TextColor3 = Color3.fromRGB(200,200,200)
cb.TextSize = 13
cb.Font = Enum.Font.GothamBold
cb.BorderSizePixel = 0
cb.Parent = hd
Instance.new("UICorner").CornerRadius = UDim.new(0,4).Parent = cb

-- Drag
local dg = false
local ds = nil
local sp = nil
hd.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dg = true
        ds = inp.Position
        sp = mf.Position
    end
end)
hd.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then dg = false end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dg and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local dl = inp.Position - ds
        mf.Position = UDim2.new(sp.X.Scale, sp.X.Offset + dl.X, sp.Y.Scale, sp.Y.Offset + dl.Y)
    end
end)

cb.MouseButton1Click:Connect(function() mf.Visible = false end)

local sf = Instance.new("ScrollingFrame")
sf.Size = UDim2.new(1,-10,1,-46)
sf.Position = UDim2.new(0,5,0,41)
sf.BackgroundTransparency = 1
sf.BorderSizePixel = 0
sf.ScrollBarThickness = 3
sf.ScrollBarImageColor3 = Color3.fromRGB(60,140,255)
sf.CanvasSize = UDim2.new(0,0,0,1100)
sf.Parent = mf

local ul = Instance.new("UIListLayout")
ul.Padding = UDim.new(0,4)
ul.SortOrder = Enum.SortOrder.LayoutOrder
ul.Parent = sf

function AddSec(n)
    local s = Instance.new("Frame")
    s.Size = UDim2.new(1,0,0,22)
    s.BackgroundColor3 = Color3.fromRGB(15,15,28)
    s.BorderSizePixel = 0
    s.Parent = sf
    Instance.new("UICorner").CornerRadius = UDim.new(0,3).Parent = s
    local l = Instance.new("TextLabel")
    l.Text = n
    l.Size = UDim2.new(1,0,1,0)
    l.Position = UDim2.new(0,8,0,0)
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.fromRGB(60,140,255)
    l.TextSize = 10
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = s
end

function AddTog(n,df,cbf)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1,0,0,30)
    f.BackgroundColor3 = Color3.fromRGB(18,18,26)
    f.BorderSizePixel = 0
    f.Parent = sf
    Instance.new("UICorner").CornerRadius = UDim.new(0,4).Parent = f
    local lb = Instance.new("TextLabel")
    lb.Text = n
    lb.Size = UDim2.new(0,180,1,0)
    lb.Position = UDim2.new(0,10,0,0)
    lb.BackgroundTransparency = 1
    lb.TextColor3 = Color3.fromRGB(210,210,220)
    lb.TextSize = 10
    lb.Font = Enum.Font.Gotham
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = f
    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0,32,0,14)
    sw.Position = UDim2.new(1,-42,0.5,-7)
    sw.BackgroundColor3 = df and Color3.fromRGB(60,140,255) or Color3.fromRGB(35,35,45)
    sw.BorderSizePixel = 0
    sw.Parent = f
    Instance.new("UICorner").CornerRadius = UDim.new(0,7).Parent = sw
    local dt = Instance.new("Frame")
    dt.Size = UDim2.new(0,10,0,10)
    dt.Position = df and UDim2.new(0,20,0.5,-5) or UDim2.new(0,2,0.5,-5)
    dt.BackgroundColor3 = df and Color3.fromRGB(255,255,255) or Color3.fromRGB(60,140,255)
    dt.BorderSizePixel = 0
    dt.Parent = sw
    Instance.new("UICorner").CornerRadius = UDim.new(1,0).Parent = dt
    local en = df
    f.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            en = not en
            sw.BackgroundColor3 = en and Color3.fromRGB(60,140,255) or Color3.fromRGB(35,35,45)
            dt:TweenPosition(en and UDim2.new(0,20,0.5,-5) or UDim2.new(0,2,0.5,-5),"Out","Quad",0.12,true)
            dt.BackgroundColor3 = en and Color3.fromRGB(255,255,255) or Color3.fromRGB(60,140,255)
            if cbf then cbf(en) end
        end
    end)
end

function AddSld(n,mn,mx,df,sfx,cbf)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1,0,0,44)
    f.BackgroundColor3 = Color3.fromRGB(18,18,26)
    f.BorderSizePixel = 0
    f.Parent = sf
    Instance.new("UICorner").CornerRadius = UDim.new(0,4).Parent = f
    local lb = Instance.new("TextLabel")
    lb.Text = n
    lb.Size = UDim2.new(0,140,0,16)
    lb.Position = UDim2.new(0,10,0,3)
    lb.BackgroundTransparency = 1
    lb.TextColor3 = Color3.fromRGB(210,210,220)
    lb.TextSize = 10
    lb.Font = Enum.Font.Gotham
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = f
    local vl = Instance.new("TextLabel")
    vl.Text = tostring(df)..(sfx or "")
    vl.Size = UDim2.new(0,50,0,16)
    vl.Position = UDim2.new(1,-60,0,3)
    vl.BackgroundTransparency = 1
    vl.TextColor3 = Color3.fromRGB(60,140,255)
    vl.TextSize = 10
    vl.Font = Enum.Font.GothamBold
    vl.TextXAlignment = Enum.TextXAlignment.Right
    vl.Parent = f
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1,-20,0,4)
    bg.Position = UDim2.new(0,10,0,26)
    bg.BackgroundColor3 = Color3.fromRGB(35,35,45)
    bg.BorderSizePixel = 0
    bg.Parent = f
    Instance.new("UICorner").CornerRadius = UDim.new(0,2).Parent = bg
    local fl = Instance.new("Frame")
    fl.Size = UDim2.new((df-mn)/(mx-mn),0,1,0)
    fl.BackgroundColor3 = Color3.fromRGB(60,140,255)
    fl.BorderSizePixel = 0
    fl.Parent = bg
    Instance.new("UICorner").CornerRadius = UDim.new(0,2).Parent = fl
    local sd = Instance.new("Frame")
    sd.Size = UDim2.new(0,8,0,8)
    sd.Position = UDim2.new((df-mn)/(mx-mn),-4,0.5,-4)
    sd.BackgroundColor3 = Color3.fromRGB(255,255,255)
    sd.BorderSizePixel = 0
    sd.Parent = bg
    Instance.new("UICorner").CornerRadius = UDim.new(1,0).Parent = sd
    local cv = df
    local drg = false
    local function up()
        local mp = UserInputService:GetMouseLocation()
        local bp = bg.AbsolutePosition
        local bs = bg.AbsoluteSize
        local rx = math.clamp((mp.X-bp.X)/bs.X,0,1)
        local nv = mn + (mx-mn)*rx
        nv = math.floor(nv*10)/10
        if nv ~= cv then
            cv = nv
            fl.Size = UDim2.new(rx,0,1,0)
            sd.Position = UDim2.new(rx,-4,0.5,-4)
            vl.Text = tostring(math.floor(nv*10)/10)..(sfx or "")
            if cbf then cbf(nv) end
        end
    end
    bg.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 then drg = true up() end end)
    UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 then drg = false end end)
    UserInputService.InputChanged:Connect(function(inp) if drg and inp.UserInputType == Enum.UserInputType.MouseMovement then up() end end)
end

function AddDrp(n,opts,df,cbf)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1,0,0,28)
    f.BackgroundColor3 = Color3.fromRGB(18,18,26)
    f.BorderSizePixel = 0
    f.ClipsDescendants = false
    f.Parent = sf
    Instance.new("UICorner").CornerRadius = UDim.new(0,4).Parent = f
    local lb = Instance.new("TextLabel")
    lb.Text = n..": "..df
    lb.Size = UDim2.new(1,-16,1,0)
    lb.Position = UDim2.new(0,8,0,0)
    lb.BackgroundTransparency = 1
    lb.TextColor3 = Color3.fromRGB(210,210,220)
    lb.TextSize = 10
    lb.Font = Enum.Font.Gotham
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = f
    local open = false
    local of = Instance.new("Frame")
    of.Size = UDim2.new(1,-12,0,#opts*22)
    of.Position = UDim2.new(0,6,0,28)
    of.BackgroundColor3 = Color3.fromRGB(22,22,32)
    of.BorderSizePixel = 0
    of.Visible = false
    of.ZIndex = 5
    of.Parent = f
    Instance.new("UICorner").CornerRadius = UDim.new(0,4).Parent = of
    for i = 1, #opts do
        local o = opts[i]
        local b = Instance.new("TextButton")
        b.Text = o
        b.Size = UDim2.new(1,0,0,21)
        b.Position = UDim2.new(0,0,0,(i-1)*21)
        b.BackgroundColor3 = Color3.fromRGB(28,28,38)
        b.TextColor3 = Color3.fromRGB(190,190,200)
        b.TextSize = 10
        b.Font = Enum.Font.Gotham
        b.BorderSizePixel = 0
        b.Parent = of
        Instance.new("UICorner").CornerRadius = UDim.new(0,3).Parent = b
        b.MouseButton1Click:Connect(function()
            lb.Text = n..": "..o
            of.Visible = false
            open = false
            f.Size = UDim2.new(1,0,0,28)
            if cbf then cbf(o) end
        end)
    end
    f.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            open = not open
            of.Visible = open
            f.Size = open and UDim2.new(1,0,0,28+#opts*22+6) or UDim2.new(1,0,0,28)
        end
    end)
end

function AddBtn(n,cbf)
    local b = Instance.new("TextButton")
    b.Text = n
    b.Size = UDim2.new(1,0,0,32)
    b.BackgroundColor3 = Color3.fromRGB(60,140,255)
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.Parent = sf
    Instance.new("UICorner").CornerRadius = UDim.new(0,4).Parent = b
    b.MouseButton1Click:Connect(function() if cbf then cbf() end end)
end

-- Sections
AddSec("AIMBOT")
AddTog("Aimbot",false,function(v) AimOn = v end)
AddSld("Smoothness",1,20,3,"",function(v) AimSm = v end)
AddSld("FOV",10,500,120,"",function(v) AimFov = v end)
AddTog("Auto Shoot",false,function(v) AutoSh = v end)
AddTog("Team Check",true,function(v) TmChk = v end)
AddTog("Silent Aim",false,function(v) SAimOn = v end)
AddSld("Hit Chance",1,100,100,"%",function(v) SHC = v end)

AddSec("TARGET STRAFE")
AddTog("Target Strafe",false,function(v) TStr = v end)
AddSld("Distance",1,15,5,"",function(v) SDis = v end)
AddSld("Speed",10,60,30,"",function(v) SSpd = v end)

AddSec("ANTI AIM")
AddTog("Anti Aim",false,function(v) AAim = v end)
AddDrp("Mode",{"Down","Up","Spin","Jitter","Random"},"Down",function(v) AAMd = v end)

AddSec("VISUALS")
AddTog("ESP",true,function(v) ESPOn = v end)
AddTog("Health Bar",true,function(v) ESPHp = v end)
AddTog("Head Dot",true,function(v) ESPHd = v end)
AddTog("Skeleton",true,function(v) ESPSk = v end)
AddTog("Snaplines",true,function(v) ESPSn = v end)
AddTog("Names",true,function(v) ESPNm = v end)
AddTog("Distance",true,function(v) ESPDs = v end)

AddSec("MISC")
AddTog("No Recoil",false,function(v) NRcl = v end)
AddTog("Rapid Fire",false,function(v) RFir = v end)
AddSld("WalkSpeed",16,150,16,"",function(v) WSpd = v end)
AddSld("JumpPower",50,200,50,"",function(v) JPwr = v end)

AddBtn("UNLOAD",function()
    sg:Destroy()
    for i = 1, #DrawList do pcall(function() DrawList[i]:Remove() end) end
    for pl, d in pairs(ESPData) do
        for i = 1, #d do pcall(function() d[i]:Remove() end) end
    end
    pcall(function() Workspace.Raycast = OldRay end)
    if LocalPlayer.Character then
        local hu = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hu then hu.WalkSpeed = 16 hu.JumpPower = 50 hu.AutoRotate = true end
    end
    ESPData = {}
    DrawList = {}
end)

ul:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    sf.CanvasSize = UDim2.new(0,0,0,ul.AbsoluteContentSize.Y+10)
end)

print("Ryzen Madium v6 Ready!")
