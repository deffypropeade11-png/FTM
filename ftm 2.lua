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

-- ============ gui: certified ugly edition ============
local C = {
    pink = Color3.fromRGB(255, 62, 165), lime = Color3.fromRGB(190, 255, 40),
    mustard = Color3.fromRGB(226, 172, 0), purple = Color3.fromRGB(86, 28, 120),
    swamp = Color3.fromRGB(92, 104, 38), orange = Color3.fromRGB(255, 118, 0),
    cyan = Color3.fromRGB(0, 230, 230), cream = Color3.fromRGB(255, 250, 205),
    ink = Color3.fromRGB(25, 8, 35), white = Color3.fromRGB(255, 255, 255),
}

local function new(class, props)
    local obj = Instance.new(class)
    local parent = props.Parent
    props.Parent = nil
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, r)
    new("UICorner", {CornerRadius = UDim.new(0, r), Parent = obj})
end

local function outline(obj, color, thickness)
    return new("UIStroke", {Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = obj})
end

local function tween(obj, t, goal, style, direction)
    local tw = tweenservice:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Back, direction or Enum.EasingDirection.Out), goal)
    tw:Play()
    return tw
end

-- squish on hover and click. tilt = 0 for things inside scroll lists (rotation breaks clipping)
local function juice(button, grow, tilt)
    local scale = new("UIScale", {Parent = button})
    local base = button.Rotation
    local function rest()
        tween(scale, 0.2, {Scale = 1})
        tween(button, 0.2, {Rotation = base})
    end
    button.MouseEnter:Connect(function()
        tween(scale, 0.18, {Scale = grow})
        tween(button, 0.18, {Rotation = base + tilt})
    end)
    button.MouseLeave:Connect(rest)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            tween(scale, 0.08, {Scale = 0.88})
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            tween(scale, 0.35, {Scale = 1}, Enum.EasingStyle.Elastic)
        end
    end)
end

local function makebutton(parent, text, color, textcolor, size, position)
    local b = new("TextButton", {
        Size = size, Position = position or UDim2.new(), BackgroundColor3 = color,
        BorderSizePixel = 0, AutoButtonColor = false, Text = text, TextColor3 = textcolor,
        Font = Enum.Font.FredokaOne, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = parent,
    })
    round(b, 12)
    outline(b, C.ink, 3)
    return b
end

local gui = new("ScreenGui", {
    Name = "mainlandui", ResetOnSpawn = false, DisplayOrder = 10,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playergui,
})

local mobiletoggle = makebutton(gui, "Unlock", C.cyan, C.ink, UDim2.fromOffset(62, 50), UDim2.fromOffset(16, 60))
mobiletoggle.Name = "MobileToggle"
mobiletoggle.ZIndex = 20
juice(mobiletoggle, 1.15, -8)

local main = new("Frame", {
    Size = UDim2.fromOffset(620, 380), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.mustard, BorderSizePixel = 0, Active = true, Parent = gui,
})
round(main, 26)
local border = outline(main, C.pink, 7)
local mainscale = new("UIScale", {Scale = 0, Parent = main})

local topbar = new("Frame", {
    Size = UDim2.new(1, -16, 0, 50), Position = UDim2.fromOffset(8, 8),
    BackgroundColor3 = C.purple, BorderSizePixel = 0, Active = true, Parent = main,
})
round(topbar, 20)
outline(topbar, C.lime, 3)

-- googly eyes
local pupils = {}
for i = 0, 1 do
    local eye = new("Frame", {Size = UDim2.fromOffset(28 + i * 5, 28 + i * 5), Position = UDim2.fromOffset(10 + i * 29, 11 - i * 3), BackgroundColor3 = C.white, Parent = topbar})
    round(eye, 99)
    outline(eye, C.ink, 2)
    local pupil = new("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.65), BackgroundColor3 = C.ink, Parent = eye})
    round(pupil, 99)
    table.insert(pupils, {eye = eye, pupil = pupil})
end

new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(82, 0), Size = UDim2.new(0, 200, 1, 0),
    Font = Enum.Font.Bangers, Text = "ftm - yua 1.0", TextColor3 = C.lime, TextStrokeTransparency = 0,
    TextStrokeColor3 = C.ink, TextSize = 28, TextXAlignment = Enum.TextXAlignment.Left, Parent = topbar,
})

new("TextLabel", {
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -58, 0, 0),
    Size = UDim2.new(0, 160, 1, 0), Font = Enum.Font.Cartoon, Text = "q to toggle menu",
    TextColor3 = C.cream, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right, Parent = topbar,
})

local minimize = makebutton(topbar, "_", C.orange, C.ink, UDim2.fromOffset(40, 36), UDim2.new(1, -48, 0, 7))
minimize.TextSize = 24
juice(minimize, 1.18, 14)

local sidebar = new("Frame", {Size = UDim2.new(0, 144, 1, -138), Position = UDim2.fromOffset(10, 68), BackgroundTransparency = 1, Parent = main})
new("UIListLayout", {Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = sidebar})
new("UIPadding", {PaddingTop = UDim.new(0, 6), Parent = sidebar})

local contentholder = new("Frame", {Size = UDim2.new(1, -172, 1, -76), Position = UDim2.fromOffset(162, 66), BackgroundColor3 = C.swamp, BorderSizePixel = 0, Parent = main})
round(contentholder, 16)
outline(contentholder, C.purple, 4)

local tabs, tabbuttons = {}, {}
local function createpage(name)
    local page = new("Frame", {Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ClipsDescendants = true, Parent = contentholder})
    tabs[name] = page
    return page
end

local mainlandpage = createpage("markers found")
createpage("placeholder1")
createpage("placeholder2")

local function selecttab(name)
    for n, page in pairs(tabs) do
        page.Visible = n == name
        tabbuttons[n].BackgroundColor3 = n == name and C.lime or C.pink
    end
    tabs[name].Position = UDim2.fromOffset(0, 40)
    tween(tabs[name], 0.3, {Position = UDim2.new()})
end

local function createtab(name, order, angle)
    local button = makebutton(sidebar, name, C.pink, C.ink, UDim2.new(1, -12, 0, 42))
    button.LayoutOrder = order
    button.Rotation = angle
    juice(button, 1.07, -angle * 2)
    tabbuttons[name] = button
    button.MouseButton1Click:Connect(function() selecttab(name) end)
    return button
end

createtab("markers found", 1, -2)
createtab("placeholder1", 2, 2)
createtab("placeholder2", 3, -1)
selecttab("markers found")

local function note(parent, text)
    return new("TextLabel", {Size = UDim2.new(1, -30, 1, -60), Position = UDim2.fromOffset(15, 45), BackgroundTransparency = 1, Font = Enum.Font.Cartoon, Text = text, TextColor3 = C.cream, TextSize = 20, TextWrapped = true, Parent = parent})
end
note(tabs["placeholder1"], "🦆\n\nnothing here yet. the duck is guarding the space.")
note(tabs["placeholder2"], "🥔\n\nalso nothing. but with a potato.")

local searchbox = new("TextBox", {
    Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 8), BackgroundColor3 = C.cream,
    PlaceholderText = "search markers...", PlaceholderColor3 = C.swamp, Text = "", TextColor3 = C.ink,
    Font = Enum.Font.Cartoon, TextSize = 18, ClearTextOnFocus = false, Parent = mainlandpage,
})
round(searchbox, 17)
local searchstroke = outline(searchbox, C.purple, 3)
searchbox.Focused:Connect(function() tween(searchstroke, 0.2, {Color = C.pink, Thickness = 5}) end)
searchbox.FocusLost:Connect(function() tween(searchstroke, 0.2, {Color = C.purple, Thickness = 3}) end)

local scroll = new("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -56), Position = UDim2.fromOffset(6, 50), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 10, ScrollBarImageColor3 = C.pink,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y, Parent = mainlandpage,
})
new("UIListLayout", {Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = scroll})
new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6), PaddingRight = UDim.new(0, 8), Parent = scroll})

local emptynote = note(mainlandpage, "no markers here. the goblin ate them.")
local collectall
local busy = false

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

-- one teleport at a time, so two collects can't fight over your character
local function runcollect(job)
    if busy then return end
    busy = true
    collectall.Text = "collecting..."
    collectall.BackgroundColor3 = C.orange
    local ok, err = pcall(job)
    if not ok then warn("collect failed: " .. tostring(err)) end
    busy = false
    collectall.Text = ok and "collect all" or "oops. retry?"
    collectall.BackgroundColor3 = C.lime
end

local function updatelist(searchterm)
    for _, btn in pairs(markerbuttons) do btn:Destroy() end
    markerbuttons = {}
    local term = searchterm:lower()
    for _, m in ipairs(filteredmarkers) do
        if term == "" or m.name:lower():find(term, 1, true) then
            local color = (#markerbuttons % 2 == 0) and C.cyan or C.pink
            local btn = makebutton(scroll, m.name, color, C.ink, UDim2.new(1, -16, 0, 38))
            juice(btn, 1.025, 0)
            btn.MouseButton1Click:Connect(function()
                runcollect(function() smoothcollect(m.position, m.name) end)
            end)
            table.insert(markerbuttons, btn)
        end
    end
    emptynote.Visible = #markerbuttons == 0
end

searchbox:GetPropertyChangedSignal("Text"):Connect(function()
    updatelist(searchbox.Text)
end)

collectall = makebutton(main, "collect all", C.lime, C.ink, UDim2.fromOffset(136, 52), UDim2.new(0, 14, 1, -64))
collectall.Rotation = 3
juice(collectall, 1.08, -7)
updatelist("")

collectall.MouseButton1Click:Connect(function()
    runcollect(function()
        for _, m in ipairs(filteredmarkers) do
            smoothcollect(m.position, m.name)
            task.wait(0.85)
        end
    end)
end)

-- ---------- window: sizing, dragging, open / close / minimize ----------
local icon = makebutton(gui, "🐸", C.lime, C.ink, UDim2.fromOffset(64, 64))
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.TextSize = 36
icon.ZIndex = 15
icon.Visible = false
round(icon, 99)
juice(icon, 1.18, 18)

local state = "open" -- "open", "mini", "hidden"
local animid = 0
local mainpos, iconpos

local function fit()
    local s = gui.AbsoluteSize
    return math.max(0.3, math.min(1, (s.X - 24) / 634, (s.Y - 24) / 394))
end

local function clamp(pos, halfw, halfh)
    local s = gui.AbsoluteSize
    return Vector2.new(
        math.clamp(pos.X, halfw, math.max(halfw, s.X - halfw)),
        math.clamp(pos.Y, halfh, math.max(halfh, s.Y - halfh)))
end

local function layout()
    local s = gui.AbsoluteSize
    mainpos = clamp(mainpos or s / 2, 317 * fit(), 197 * fit())
    iconpos = clamp(iconpos or Vector2.new(48, 160), 36, 36)
    icon.Position = UDim2.fromOffset(iconpos.X, iconpos.Y)
    if state == "open" then
        animid += 1
        main.Visible = true
        main.Position = UDim2.fromOffset(mainpos.X, mainpos.Y)
        mainscale.Scale = fit()
    end
end

local function setstate(newstate)
    if state == newstate then return end
    state = newstate
    animid += 1
    local id = animid
    searchbox:ReleaseFocus()
    icon.Visible = newstate == "mini"
    if newstate == "open" then
        main.Visible = true
        tween(mainscale, 0.4, {Scale = fit()})
        tween(main, 0.4, {Position = UDim2.fromOffset(mainpos.X, mainpos.Y)})
    else
        local target = newstate == "mini" and iconpos or mainpos
        tween(main, 0.28, {Position = UDim2.fromOffset(target.X, target.Y)}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(mainscale, 0.28, {Scale = 0}, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Connect(function()
            if id == animid then main.Visible = false end
        end)
        if newstate == "mini" then
            icon.Rotation = -180
            tween(icon, 0.5, {Rotation = 0})
        end
    end
end

local function isclick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local drag -- {input, start, origin, move}
local dragmoved = false
local function draggable(handle, getpos, move)
    handle.InputBegan:Connect(function(input)
        if isclick(input) then
            dragmoved = false
            drag = {input = input, start = input.Position, origin = getpos(), move = move}
        end
    end)
end

draggable(topbar, function() return mainpos end, function(p)
    if state ~= "open" then return end
    mainpos = clamp(p, 317 * fit(), 197 * fit())
    main.Position = UDim2.fromOffset(mainpos.X, mainpos.Y)
end)
draggable(icon, function() return iconpos end, function(p)
    iconpos = clamp(p, 36, 36)
    icon.Position = UDim2.fromOffset(iconpos.X, iconpos.Y)
end)

uis.InputChanged:Connect(function(input)
    local mouse = input.UserInputType == Enum.UserInputType.MouseMovement
    if drag and (input == drag.input or (mouse and drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
        local delta = input.Position - drag.start
        if delta.Magnitude > 8 then dragmoved = true end
        if dragmoved then
            drag.move(drag.origin + Vector2.new(delta.X, delta.Y))
        end
    end
    if state == "open" and (mouse or input.UserInputType == Enum.UserInputType.Touch) then
        local at = Vector2.new(input.Position.X, input.Position.Y)
        for _, e in ipairs(pupils) do
            local dir = at - (e.eye.AbsolutePosition + e.eye.AbsoluteSize / 2)
            if dir.Magnitude > 0 then
                dir = dir.Unit * 7
                e.pupil.Position = UDim2.new(0.5, dir.X, 0.5, dir.Y)
            end
        end
    end
end)

uis.InputEnded:Connect(function(input)
    if drag and (input == drag.input or (input.UserInputType == Enum.UserInputType.MouseButton1 and drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
        drag = nil
    end
end)

minimize.MouseButton1Click:Connect(function() setstate("mini") end)
icon.MouseButton1Click:Connect(function()
    if not dragmoved then setstate("open") end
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

uis.InputBegan:Connect(function(input, gp)
    if input.KeyCode == Enum.KeyCode.LeftControl then
        toggleMouseUnlock()
        return
    end
    -- q still works when the game eats the input, but not while you're typing
    if input.KeyCode == Enum.KeyCode.Q and not uis:GetFocusedTextBox() then
        setstate(state == "open" and "hidden" or "open")
    end
end)

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

-- opening boing + slow border colour wobble
while gui.AbsoluteSize.X == 0 do task.wait() end
mainpos = clamp(gui.AbsoluteSize / 2, 317 * fit(), 197 * fit())
iconpos = Vector2.new(48, 160)
main.Position = UDim2.fromOffset(mainpos.X, mainpos.Y)
tween(mainscale, 0.7, {Scale = fit()}, Enum.EasingStyle.Elastic)
tweenservice:Create(border, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Color = C.lime}):Play()

print("enjoy, also sub 2 yua")
