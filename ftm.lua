-- press ctrl 2 unlock ur mouse if ur ever in first person. if ur moble js click the button on left corner
-- yes u can zoom out if ur forced into firstp, collect all is FUCKED btw 
-- check ts out if u want more games (find stickmen n find pandas), js didnt wanna make a vid ab it; https://pastefy.app/EM5zQN9l

local players = game:GetService("Players")
local uis = game:GetService("UserInputService")
local tweenservice = game:GetService("TweenService")
local runservice = game:GetService("RunService")
local guiservice = game:GetService("GuiService")
local player = players.LocalPlayer
local playergui = player:WaitForChild("PlayerGui")

if playergui:FindFirstChild("mainlandui") then
    playergui:FindFirstChild("mainlandui"):Destroy()
end

local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")
humanoid.MaxHealth = 999999999
humanoid.Health = 999999999
humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

runservice.Heartbeat:Connect(function()
    if humanoid then
        humanoid.MaxHealth = 999999999
        humanoid.Health = 999999999
        humanoid.Sit = false
    end
    if player then
        player.CameraMaxZoomDistance = 500
        if player.CameraMinZoomDistance > 5 then
            player.CameraMinZoomDistance = 5
        end
        if player.CameraMode == Enum.CameraMode.LockFirstPerson then
            player.CameraMode = Enum.CameraMode.Classic
        end
    end
end)

for _, obj in ipairs(workspace:GetDescendants()) do
    if obj:IsA("BasePart") and (obj.Name:lower():find("kill") or obj.Name:lower():find("lava") or obj.Name:lower():find("damage") or obj.Name:lower():find("death")) then
        obj.CanTouch = false
        obj.CanCollide = false
    end
end

local noclipconnection = runservice.Stepped:Connect(function()
    if character and character.Parent then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

local markersfound = {}
local starttime = tick()

for _, obj in ipairs(workspace:GetDescendants()) do
    local lowername = obj.Name:lower()
    local hastouch = obj:FindFirstChildWhichIsA("TouchTransmitter") or obj:FindFirstChild("touchinterest")
    local hascollect = lowername:find("marker") or lowername:find("baby") or lowername:find("collect") or lowername:find("token") or lowername:find("prize")
    
    if hastouch or hascollect or obj:IsA("ClickDetector") then
        local targetposition = nil
        local targetname = obj.Name
        
        if obj:IsA("BasePart") then
            targetposition = obj.Position
        elseif obj:IsA("Model") then
            local prim = obj.PrimaryPart
            if prim then
                targetposition = prim.Position
            else
                local cframe, size = obj:GetBoundingBox()
                targetposition = cframe.Position
            end
        elseif obj.Parent and obj.Parent:IsA("BasePart") then
            targetposition = obj.Parent.Position
            targetname = obj.Parent.Name
        end
        
        if targetposition then
            local alreadyexists = false
            for _, existing in ipairs(markersfound) do
                if (existing.position - targetposition).Magnitude < 0.1 then
                    alreadyexists = true
                    break
                end
            end
            
            if not alreadyexists then
                local data = {
                    name = targetname, 
                    position = targetposition, 
                    fullpath = obj:GetFullName(), 
                    hastouchinterest = hastouch ~= nil
                }
                table.insert(markersfound, data)
                
                local highlight = Instance.new("Highlight")
                highlight.Name = "markerdumperhighlight"
                highlight.FillColor = Color3.fromRGB(255, 0, 255)
                highlight.OutlineColor = Color3.fromRGB(0, 255, 255)
                highlight.FillTransparency = 0.4
                highlight.OutlineTransparency = 0
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    highlight.Adornee = obj
                    highlight.Parent = obj
                else
                    highlight.Adornee = obj.Parent
                    highlight.Parent = obj.Parent
                end
            end
        end
    end
end

getgenv().markerdump = markersfound

local gui = Instance.new("ScreenGui")
gui.Name = "mainlandui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.IgnoreGuiInset = true
gui.Parent = playergui

local mobiletoggle = Instance.new("TextButton")
mobiletoggle.Name = "MobileToggle"
mobiletoggle.Size = UDim2.new(0, 50, 0, 50)
mobiletoggle.Position = UDim2.new(0, 20, 0, 60)
mobiletoggle.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
mobiletoggle.Text = "Unlock"
mobiletoggle.Font = Enum.Font.GothamBold
mobiletoggle.TextSize = 11
mobiletoggle.TextColor3 = Color3.fromRGB(255, 255, 255)
mobiletoggle.Parent = gui
Instance.new("UICorner", mobiletoggle).CornerRadius = UDim.new(0, 10)
local mobilestroke = Instance.new("UIStroke")
mobilestroke.Color = Color3.fromRGB(45, 45, 45)
mobilestroke.Parent = mobiletoggle

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 620, 0, 380)
main.Position = UDim2.new(0.5, -310, 0.5, -190)
main.BackgroundColor3 = Color3.fromRGB(17,17,17)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(45,45,45)
stroke.Thickness = 1
stroke.Parent = main

local shadow = Instance.new("ImageLabel")
shadow.Name = "shadow"
shadow.AnchorPoint = Vector2.new(0.5,0.5)
shadow.Position = UDim2.new(0.5,0,0.5,0)
shadow.Size = UDim2.new(1,50,1,50)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://6014261993"
shadow.ImageTransparency = 0.5
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(49,49,450,450)
shadow.ZIndex = 0
shadow.Parent = main

local topbar = Instance.new("Frame")
topbar.Size = UDim2.new(1,0,0,45)
topbar.BackgroundColor3 = Color3.fromRGB(22,22,22)
topbar.BorderSizePixel = 0
topbar.Active = true
topbar.Parent = main
Instance.new("UICorner", topbar).CornerRadius = UDim.new(0,14)

local fix = Instance.new("Frame")
fix.Size = UDim2.new(1,0,0,14)
fix.Position = UDim2.new(0,0,1,-14)
fix.BackgroundColor3 = Color3.fromRGB(22,22,22)
fix.BorderSizePixel = 0
fix.Parent = topbar

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.new(0,15,0,0)
title.Size = UDim2.new(0,200,1,0)
title.Font = Enum.Font.GothamBold
title.Text = "ftm - yua 1.0"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topbar

local qtext = Instance.new("TextLabel")
qtext.BackgroundTransparency = 1
qtext.AnchorPoint = Vector2.new(1,0)
qtext.Position = UDim2.new(1,-15,0,0)
qtext.Size = UDim2.new(0,160,1,0)
qtext.Font = Enum.Font.Gotham
qtext.Text = "q to toggle menu"
qtext.TextColor3 = Color3.fromRGB(120,120,120)
qtext.TextSize = 13
qtext.TextXAlignment = Enum.TextXAlignment.Right
qtext.Parent = topbar

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0,150,1,-45)
sidebar.Position = UDim2.new(0,0,0,45)
sidebar.BackgroundColor3 = Color3.fromRGB(20,20,20)
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local sidelayout = Instance.new("UIListLayout")
sidelayout.Padding = UDim.new(0,10)
sidelayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sidelayout.Parent = sidebar

local sidepadding = Instance.new("UIPadding")
sidepadding.PaddingTop = UDim.new(0,15)
sidepadding.Parent = sidebar

local contentholder = Instance.new("Frame")
contentholder.Size = UDim2.new(1,-165,1,-60)
contentholder.Position = UDim2.new(0,160,0,52)
contentholder.BackgroundTransparency = 1
contentholder.Parent = main

local tabs = {}
local function createpage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = contentholder
    tabs[name] = page
    return page
end

local mainlandpage = createpage("markers found")

local function createtab(name)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1,-20,0,42)
    button.BackgroundColor3 = Color3.fromRGB(30,30,30)
    button.Text = name
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 15
    button.TextColor3 = Color3.fromRGB(235,235,235)
    button.AutoButtonColor = false
    button.Parent = sidebar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0,10)
    local tabstroke = Instance.new("UIStroke")
    tabstroke.Color = Color3.fromRGB(45,45,45)
    tabstroke.Parent = button
    button.MouseButton1Click:Connect(function() 
        for _,p in pairs(tabs) do p.Visible = false end
        tabs[name].Visible = true
    end)
    return button
end

createtab("markers found")
createtab("placeholder1")
createtab("placeholder2")
tabs["markers found"].Visible = true

local searchbox = Instance.new("TextBox")
searchbox.Size = UDim2.new(1,-20,0,30)
searchbox.Position = UDim2.new(0,10,0,5)
searchbox.BackgroundColor3 = Color3.fromRGB(30,30,30)
searchbox.PlaceholderText = "search markers..."
searchbox.Text = ""
searchbox.TextColor3 = Color3.fromRGB(255,255,255)
searchbox.Font = Enum.Font.Gotham
searchbox.TextSize = 14
searchbox.Parent = mainlandpage
Instance.new("UICorner", searchbox).CornerRadius = UDim.new(0,8)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1,0,1,-45)
scroll.Position = UDim2.new(0,0,0,40)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.Parent = mainlandpage

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0,6)
list.Parent = scroll

local filteredmarkers = {}
for _, entry in ipairs(markersfound) do
    local n = entry.name:lower()
    if (n:find("marker") or n:find("baby") or n:find("collect") or n:find("token")) and not n:find("color ") and not n:find("part") and not n:find("face") and not n:find("music") and not n:find("tp") and not n:find("button") and not n:find("exit") then
        table.insert(filteredmarkers, entry)
    end
end

local markerbuttons = {}

local function smoothcollect(pos, name)
    local rng = Random.new()
    
    local jitterx = rng:NextNumber(-0.5, 0.5)
    local jitterz = rng:NextNumber(-0.5, 0.5)
    local adjustedpos = Vector3.new(pos.X + jitterx, pos.Y, pos.Z + jitterz)
    
    local highcframe = CFrame.new(adjustedpos.X, adjustedpos.Y + 150, adjustedpos.Z)
    local targetcframe = CFrame.new(adjustedpos)
    local startcframe = root.CFrame
    
    for i = 0, 1, 0.028 do
        local microjitter = Vector3.new(rng:NextNumber(-0.08, 0.08), 0, rng:NextNumber(-0.08, 0.08))
        root.CFrame = startcframe:Lerp(highcframe, i) * CFrame.new(microjitter)
        task.wait()
    end
    
    for i = 0, 1, 0.022 do
        local microjitter = Vector3.new(rng:NextNumber(-0.08, 0.08), rng:NextNumber(-0.04, 0.04), rng:NextNumber(-0.08, 0.08))
        root.CFrame = highcframe:Lerp(targetcframe, i) * CFrame.new(microjitter)
        task.wait()
    end
    
    root.CFrame = targetcframe
    
    local targetpart = workspace:FindFirstChild(name, true)
    if targetpart and targetpart:IsA("BasePart") then
        for i = 1, 8 do
            local loopjitter = Vector3.new(rng:NextNumber(-0.15, 0.15), 0, rng:NextNumber(-0.15, 0.15))
            root.CFrame = targetcframe * CFrame.new(loopjitter)
            
            firetouchinterest(root, targetpart, 0)
            task.wait(0.07)
            firetouchinterest(root, targetpart, 1)
            task.wait(0.07)
        end
    end
    print("collected: " .. name)
end

local function updatelist(searchterm)
    for _, btn in pairs(markerbuttons) do btn:Destroy() end
    markerbuttons = {}
    local term = searchterm:lower()
    for _, m in ipairs(filteredmarkers) do
        if term == "" or m.name:lower():find(term) then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1,-20,0,38)
            btn.BackgroundColor3 = Color3.fromRGB(30,30,30)
            btn.Text = m.name
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 14
            btn.TextColor3 = Color3.fromRGB(255,255,255)
            btn.Parent = scroll
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
            btn.MouseButton1Click:Connect(function()
                smoothcollect(m.position, m.name)
            end)
            table.insert(markerbuttons, btn)
        end
    end
    scroll.CanvasSize = UDim2.new(0,0,0,list.AbsoluteContentSize.Y + 20)
end

searchbox:GetPropertyChangedSignal("Text"):Connect(function()
    updatelist(searchbox.Text)
end)

updatelist("")

local collectall = Instance.new("TextButton")
collectall.Size = UDim2.new(0,140,0,42)
collectall.Position = UDim2.new(1,-155,1,-55)
collectall.BackgroundColor3 = Color3.fromRGB(255,255,255)
collectall.Text = "collect all"
collectall.TextColor3 = Color3.fromRGB(20,20,20)
collectall.Font = Enum.Font.GothamBold
collectall.TextSize = 15
collectall.Parent = main
Instance.new("UICorner", collectall).CornerRadius = UDim.new(0,12)

collectall.MouseButton1Click:Connect(function()
    collectall.Text = "collecting..."
    for _, m in ipairs(filteredmarkers) do
        smoothcollect(m.position, m.name)
        task.wait(0.85)
    end
    collectall.Text = "collect all"
end)

local dragging = false
local draginput, dragstart, startpos

topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragstart = input.Position
        startpos = main.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

topbar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        draginput = input
    end
end)

uis.InputChanged:Connect(function(input)
    if input == draginput and dragging then
        local delta = input.Position - dragstart
        main.Position = UDim2.new(startpos.X.Scale, startpos.X.Offset + delta.X, startpos.Y.Scale, startpos.Y.Offset + delta.Y)
    end
end)

local mouseLocked = false
local function toggleMouseUnlock()
    mouseLocked = not mouseLocked
    if mouseLocked then
        uis.MouseBehavior = Enum.MouseBehavior.Default
        mobiletoggle.Text = "Lock"
    else
        uis.MouseBehavior = Enum.MouseBehavior.LockCenter
        mobiletoggle.Text = "Unlock"
    end
end

mobiletoggle.MouseButton1Click:Connect(toggleMouseUnlock)

local open = true
uis.InputBegan:Connect(function(input, gp)
    if input.KeyCode == Enum.KeyCode.LeftControl then
        toggleMouseUnlock()
        return
    end
    if gp and input.KeyCode ~= Enum.KeyCode.Q then return end
    if input.KeyCode == Enum.KeyCode.Q then
        open = not open
        main.Visible = open
    end
end)

print("enjoy, also sub 2 yua")