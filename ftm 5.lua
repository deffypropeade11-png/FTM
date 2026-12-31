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

-- ============ sort by difficulty (lives in the game's own FilterOptions) ============
do
    local generation = (getgenv().diffgeneration or 0) + 1
    getgenv().diffgeneration = generation

    local selected = nil        -- nil = off, "#grouped", "#unsorted" or a difficulty name
    local hidden = {}           -- entries WE hid, so reset never un-hides the game's own stuff
    local oldorder, oldsort = {}, {}
    local button, dropdown, container
    local generic = {[""] = true, frame = true, textlabel = true, textbutton = true, imagelabel = true, imagebutton = true, template = true, title = true, icon = true, name = true}
    local ranks = {effortless = 1, easy = 2, medium = 3, hard = 4, difficult = 5, challenging = 6, intense = 7, insane = 8, extreme = 9, impossible = 10}

    local function norm(text)
        return (tostring(text):lower():gsub("<[^>]->", ""):gsub("marker", ""):gsub("[^%w]", ""))
    end

    local function self_and_descendants(obj)
        local all = obj:GetDescendants()
        table.insert(all, 1, obj)
        return all
    end

    local function getcategories(folder)
        local cats = {}
        for _, child in ipairs(folder:GetChildren()) do
            if not (child:IsA("UIBase") or child:IsA("LuaSourceContainer")) then
                table.insert(cats, child)
            end
        end
        local function key(c)
            return c:IsA("GuiObject") and c.LayoutOrder or 0
        end
        table.sort(cats, function(a, b)
            if key(a) ~= key(b) then return key(a) < key(b) end
            local ra, rb = ranks[norm(a.Name)] or 99, ranks[norm(b.Name)] or 99
            if ra ~= rb then return ra < rb end
            return a.Name < b.Name
        end)
        return cats
    end

    -- the list with the most items is where the marker entries live
    local function getcontainer(allmarkers)
        local best, bestcount = allmarkers, 0
        for _, obj in ipairs(self_and_descendants(allmarkers)) do
            if obj:FindFirstChildWhichIsA("UIGridStyleLayout") then
                local count = 0
                for _, child in ipairs(obj:GetChildren()) do
                    if child:IsA("GuiObject") then count += 1 end
                end
                if count > bestcount then best, bestcount = obj, count end
            end
        end
        return best
    end

    -- lookup tables built from whatever is inside Difficulties
    local function buildindex(cats)
        local names, images, valid = {}, {}, {}
        local function add(map, key, cat)
            if map[key] == nil then map[key] = cat elseif map[key] ~= cat then map[key] = false end
        end
        for _, cat in ipairs(cats) do
            valid[norm(cat.Name)] = cat.Name
            for _, obj in ipairs(self_and_descendants(cat)) do
                if obj ~= cat then
                    if not generic[norm(obj.Name)] then add(names, norm(obj.Name), cat.Name) end
                    if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and not generic[norm(obj.Text)] then
                        add(names, norm(obj.Text), cat.Name)
                    end
                end
                if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.Image ~= "" then
                    add(images, obj.Image, cat.Name)
                end
            end
        end
        return names, images, valid
    end

    local function difficultyof(entry, names, images, valid)
        local parts = self_and_descendants(entry)
        -- 1) real difficulty data on the entry
        for _, obj in ipairs(parts) do
            local value = obj:GetAttribute("Difficulty")
            if value == nil and norm(obj.Name) == "difficulty" then
                if obj:IsA("StringValue") or obj:IsA("IntValue") then value = obj.Value
                elseif obj:IsA("ObjectValue") and obj.Value then value = obj.Value.Name
                elseif obj:IsA("TextLabel") then value = obj.Text end
            end
            if value ~= nil and valid[norm(value)] then return valid[norm(value)] end
        end
        -- 2) listed under a difficulty, 3) shares a difficulty icon
        if names[norm(entry.Name)] then return names[norm(entry.Name)] end
        for _, obj in ipairs(parts) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and names[norm(obj.Text)] then
                return names[norm(obj.Text)]
            end
        end
        for _, obj in ipairs(parts) do
            if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and images[obj.Image] then
                return images[obj.Image]
            end
        end
        return nil
    end

    local function reset()
        for entry in pairs(hidden) do entry.Visible = true end
        for entry, order in pairs(oldorder) do entry.LayoutOrder = order end
        for layout, sort in pairs(oldsort) do layout.SortOrder = sort end
        hidden, oldorder, oldsort = {}, {}, {}
    end

    local function scan(menu)
        local allmarkers, folder = menu:FindFirstChild("AllMarkers", true), menu:FindFirstChild("Difficulties", true)
        if not (allmarkers and folder) then return {}, {}, {} end
        container = getcontainer(allmarkers)
        local cats = getcategories(folder)
        local names, images, valid = buildindex(cats)
        local entries, found = {}, {}
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("GuiObject") then
                table.insert(entries, child)
                found[child] = difficultyof(child, names, images, valid)
            end
        end
        return cats, entries, found
    end

    local function apply(menu)
        if not selected then return end
        local cats, entries, found = scan(menu)
        local rank = {}
        for i, cat in ipairs(cats) do rank[cat.Name] = i end

        for _, entry in ipairs(entries) do
            local show = selected == "#grouped" or found[entry] == selected
                or (selected == "#unsorted" and not found[entry])
            if show and hidden[entry] then
                entry.Visible, hidden[entry] = true, nil
            elseif not show and entry.Visible then
                entry.Visible, hidden[entry] = false, true
            end
            if selected == "#grouped" then
                if oldorder[entry] == nil then oldorder[entry] = entry.LayoutOrder end
                entry.LayoutOrder = (rank[found[entry]] or #cats + 1) * 10000 + oldorder[entry]
            end
        end

        local layout = container and container:FindFirstChildWhichIsA("UIGridStyleLayout")
        if selected == "#grouped" and layout then
            if oldsort[layout] == nil then oldsort[layout] = layout.SortOrder end
            layout.SortOrder = Enum.SortOrder.LayoutOrder
        end
    end

    local function closedropdown()
        if dropdown then dropdown:Destroy() dropdown = nil end
    end

    local function choose(menu, value, label)
        reset()
        selected = value
        apply(menu)
        if button then button.Text = value and ("Difficulty: " .. label) or "Sort by Difficulty" end
        closedropdown()
    end

    local function opendropdown(menu)
        if dropdown then closedropdown() return end
        local layer = button:FindFirstAncestorWhichIsA("LayerCollector")
        if not layer then return end
        local cats, entries, found = scan(menu)
        local counts, unsorted = {}, 0
        for _, entry in ipairs(entries) do
            if found[entry] then counts[found[entry]] = (counts[found[entry]] or 0) + 1
            else unsorted += 1 end
        end

        local options = {{nil, "All Difficulties"}, {"#grouped", "All, grouped"}}
        for _, cat in ipairs(cats) do
            table.insert(options, {cat.Name, cat.Name, counts[cat.Name] or 0})
        end
        if unsorted > 0 then table.insert(options, {"#unsorted", "Unsorted", unsorted}) end

        local screen = layer:IsA("ScreenGui") and layer.AbsoluteSize or Vector2.new(800, 600)
        local height = math.min(#options * 38 + 8, 240, screen.Y - 16)
        local at = button.AbsolutePosition - layer.AbsolutePosition
        local x = math.clamp(at.X, 8, math.max(8, screen.X - 208))
        local y = at.Y + button.AbsoluteSize.Y + 4
        if y + height > screen.Y - 8 then y = math.max(8, at.Y - height - 4) end

        dropdown = new("ScrollingFrame", {
            Name = "DifficultyDropdown", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(200, height),
            BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 100, ScrollBarThickness = 8,
            CanvasSize = UDim2.fromOffset(0, #options * 38 + 8), Parent = layer,
        })
        round(dropdown, 10)
        for i, option in ipairs(options) do
            local text = option[3] and (option[2] .. " (" .. option[3] .. ")") or option[2]
            local row = makebutton(dropdown, text, option[1] == selected and C.lime or C.cream, C.ink,
                UDim2.new(1, -16, 0, 32), UDim2.fromOffset(6, (i - 1) * 38 + 6))
            row.ZIndex = 101
            juice(row, 1.03, 0)
            row.MouseButton1Click:Connect(function() choose(menu, option[1], option[2]) end)
        end
    end

    -- copy the look of the game's own filter buttons when there is one
    local function matchstyle(model)
        button.Size = model.Size
        button.BackgroundColor3 = model.BackgroundColor3
        button.BackgroundTransparency = model.BackgroundTransparency
        local label = model:IsA("TextButton") and model.Text ~= "" and model or model:FindFirstChildWhichIsA("TextLabel", true)
        if label then
            button.FontFace = label.FontFace
            button.TextColor3 = label.TextColor3
            button.TextSize = label.TextSize
            button.TextScaled = label.TextScaled
        end
        for _, class in ipairs({"UICorner", "UIStroke"}) do
            local theirs = model:FindFirstChildWhichIsA(class)
            if theirs then
                local ours = button:FindFirstChildWhichIsA(class)
                if ours then ours:Destroy() end
                theirs:Clone().Parent = button
            end
        end
    end

    local function addbutton(menu, filters)
        for _, child in ipairs(filters:GetChildren()) do
            if child.Name == "SortByDifficulty" then child:Destroy() end
        end
        local model, top = nil, 1
        for _, other in ipairs(filters:GetChildren()) do
            if other:IsA("GuiObject") then
                top = math.max(top, other.ZIndex)
                if not model and other:IsA("GuiButton") then model = other end
            end
        end
        button = makebutton(filters, "Sort by Difficulty", C.lime, C.ink, UDim2.new(1, -12, 0, 34))
        button.Name = "SortByDifficulty"
        button.TextScaled = true
        if model then matchstyle(model) end
        button.ZIndex = top + 1
        button.LayoutOrder = -1 -- first in the list, so it can't get pushed out of view

        if not filters:FindFirstChildWhichIsA("UIGridStyleLayout") then
            -- no auto layout: sit just under the lowest existing item
            local bottom = 0
            for _, other in ipairs(filters:GetChildren()) do
                if other ~= button and other:IsA("GuiButton") and other.Visible then
                    bottom = math.max(bottom, other.AbsolutePosition.Y + other.AbsoluteSize.Y - filters.AbsolutePosition.Y)
                end
            end
            local room = filters.AbsoluteSize.Y
            local height = math.max(button.AbsoluteSize.Y, 24)
            button.AnchorPoint = Vector2.new(0.5, 0)
            button.Position = UDim2.new(0.5, 0, 0, bottom + 6)
            if filters:IsA("ScrollingFrame") then
                filters.AutomaticCanvasSize = Enum.AutomaticSize.Y
            elseif bottom + 6 + height > room then
                filters.ClipsDescendants = false -- let it hang below instead of being cut off
            end
        end
        juice(button, 1.04, 0)
        button.MouseButton1Click:Connect(function() opendropdown(menu) end)
        if selected then button.Text = "Difficulty: " .. (selected:gsub("#", "")) end
        print("difficulty button added to " .. filters:GetFullName())
    end

    -- finds the menu even if it's nested differently than expected
    local function findmenu()
        for _, obj in ipairs(playergui:GetDescendants()) do
            if obj.Name == "FilterOptions" and obj:IsA("GuiObject") then
                local menu = obj.Parent
                while menu and menu ~= playergui do
                    if menu:FindFirstChild("Difficulties", true) and menu:FindFirstChild("AllMarkers", true) then
                        return menu, obj
                    end
                    menu = menu.Parent
                end
            end
        end
    end

    local function isshown(obj)
        while obj and obj:IsA("GuiObject") do
            if not obj.Visible then return false end
            obj = obj.Parent
        end
        return obj ~= nil and (not obj:IsA("ScreenGui") or obj.Enabled)
    end

    -- ---------- difficulty button in THIS menu, next to the search bar ----------
    searchbox.Size = UDim2.new(1, -184, 0, 34)
    local pick = makebutton(mainlandpage, "All Difficulties", C.lime, C.ink, UDim2.fromOffset(156, 34), UDim2.new(1, -166, 0, 8))
    pick.TextSize = 14
    juice(pick, 1.06, 3)

    local mine, menulist = nil, nil -- chosen difficulty, open dropdown

    local function markerdifficulties()
        local folder = playergui:FindFirstChild("Difficulties", true)
        if not folder then return {}, {} end
        local cats = getcategories(folder)
        local names, images, valid = buildindex(cats)

        -- learn from the game's AllMarkers entries too
        local known = {}
        local all = folder.Parent:FindFirstChild("AllMarkers", true)
        if all then
            for _, entry in ipairs(getcontainer(all):GetChildren()) do
                local diff = entry:IsA("GuiObject") and difficultyof(entry, names, images, valid)
                if diff then
                    known[norm(entry.Name)] = diff
                    for _, obj in ipairs(self_and_descendants(entry)) do
                        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and not generic[norm(obj.Text)] then
                            known[norm(obj.Text)] = diff
                        end
                    end
                end
            end
        end

        local result = {}
        for _, m in ipairs(filteredmarkers) do
            local object = workspace:FindFirstChild(m.name, true)
            local value = object and object:GetAttribute("Difficulty")
            result[m.name] = (value ~= nil and valid[norm(value)]) or known[norm(m.name)] or names[norm(m.name)] or nil
        end
        return cats, result
    end

    local function filtermine()
        local result = {}
        if mine then
            local _, found = markerdifficulties()
            result = found
        end
        local shown = 0
        for _, b in ipairs(markerbuttons) do
            b.Visible = not mine or result[b.Text] == mine
            if b.Visible then shown += 1 end
        end
        emptynote.Visible = shown == 0
    end

    local function closelist()
        if menulist then menulist:Destroy() menulist = nil end
    end

    pick.MouseButton1Click:Connect(function()
        if menulist then closelist() return end
        local cats, found = markerdifficulties()
        local options = {"All Difficulties"}
        for _, cat in ipairs(cats) do table.insert(options, cat.Name) end

        menulist = new("ScrollingFrame", {
            Size = UDim2.fromOffset(186, math.min(#options * 38 + 40, 240)), Position = UDim2.new(1, -196, 0, 46),
            BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 30, ScrollBarThickness = 8,
            CanvasSize = UDim2.fromOffset(0, #options * 38 + 40), Parent = mainlandpage,
        })
        round(menulist, 10)

        for i, name in ipairs(options) do
            local count = 0
            for _, diff in pairs(found) do
                if diff == name then count += 1 end
            end
            local text = i == 1 and name or (name .. " (" .. count .. ")")
            local row = makebutton(menulist, text, C.cream, C.ink, UDim2.new(1, -16, 0, 32), UDim2.fromOffset(6, (i - 1) * 38 + 6))
            juice(row, 1.03, 0)
            row.MouseButton1Click:Connect(function()
                mine = i > 1 and name or nil
                pick.Text = name
                closelist()
                filtermine()
            end)
        end

        if #cats == 0 then
            new("TextLabel", {Size = UDim2.new(1, -12, 0, 34), Position = UDim2.fromOffset(6, 44), BackgroundTransparency = 1,
                Font = Enum.Font.Cartoon, Text = "no Difficulties folder found", TextColor3 = C.cream, TextSize = 14, TextWrapped = true, Parent = menulist})
        end
    end)

    -- reapply after searching
    searchbox:GetPropertyChangedSignal("Text"):Connect(function()
        closelist()
        task.defer(filtermine)
    end)

    -- and when the game's marker data loads or changes
    task.spawn(function()
        while getgenv().diffgeneration == generation and gui.Parent do
            if mine then pcall(filtermine) end
            task.wait(1)
        end
    end)

    -- keeps everything current: new difficulties, new markers, rebuilt menus
    task.spawn(function()
        local menu, filters
        local waited = 0
        while getgenv().diffgeneration == generation and gui.Parent do
            if not (filters and filters:IsDescendantOf(playergui)) then
                menu, filters = findmenu()
            end
            if not filters then
                waited += 1
                if waited == 40 then warn("difficulty sort: couldn't find FilterOptions + AllMarkers + Difficulties in PlayerGui") end
            else
                local ok, err = pcall(function()
                    if not button or button.Parent ~= filters then
                        closedropdown()
                        addbutton(menu, filters)
                    end
                    if dropdown and not isshown(button) then closedropdown() end
                    apply(menu)
                end)
                if not ok then warn("difficulty sort: " .. tostring(err)) end
            end
            task.wait(0.25)
        end
        reset()
        closedropdown()
        if button then button:Destroy() end
    end)
end
