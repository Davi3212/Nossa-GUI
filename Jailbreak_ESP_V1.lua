-- Doublex Hub | Jailbreak ESP V1.1
-- Todos os recursos iniciam DESLIGADOS.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("DoublexJailbreakESPV1")
if old then
    local stop = old:FindFirstChild("Stop")
    if stop and stop:IsA("BindableEvent") then stop:Fire(); task.wait() end
    if old.Parent then old:Destroy() end
end

local opts = {
    highlight = false, name = false, distance = false,
    health = false, team = false, enemies = false
}
local running, closed, generation = false, false, 0
local marks, connections, buttons = {}, {}, {}
local purple = Color3.fromRGB(151, 91, 255)
local white = Color3.fromRGB(235, 231, 249)

local function new(class, parent, props)
    local o = Instance.new(class)
    for k,v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, n)
    new("UICorner", o, {CornerRadius = UDim.new(0,n)})
end
local function listen(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections,c)
    return c
end
local gui = new("ScreenGui", pg, {
    Name = "DoublexJailbreakESPV1", ResetOnSpawn = false,
    DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
local stop = new("BindableEvent", gui, {Name = "Stop"})
local frame = new("Frame", gui, {
    Size = UDim2.fromOffset(292, 339),
    Position = UDim2.new(0.5,-146,0.5,-169),
    BackgroundColor3 = Color3.fromRGB(24,19,36), BorderSizePixel = 0
})
corner(frame,12)
new("UIStroke",frame,{Color=purple,Transparency=0.3,Thickness=1})
local header = new("Frame",frame,{
    Size=UDim2.new(1,0,0,44), BackgroundColor3=Color3.fromRGB(51,33,83),
    BorderSizePixel=0, Active=true
})
corner(header,12)
local title = new("TextLabel",header,{
    Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-92,1,0),
    BackgroundTransparency=1,Text="DOUBLEX | Jailbreak",TextColor3=white,
    TextSize=14,Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left
})
local function button(parent,text,pos,size)
    local b = new("TextButton",parent,{
        Text=text,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(64,43,99),
        BorderSizePixel=0,TextColor3=white,TextSize=14,Font=Enum.Font.GothamBold
    })
    corner(b,8)
    return b
end
local mini=button(header,"−",UDim2.new(1,-76,0,7),UDim2.fromOffset(30,30))
local close=button(header,"X",UDim2.new(1,-38,0,7),UDim2.fromOffset(30,30))
close.BackgroundColor3=Color3.fromRGB(148,45,67)
local bubble=button(gui,"DX",UDim2.new(0,12,0.42,0),UDim2.fromOffset(52,52))
bubble.Visible=false
corner(bubble,26)
local subtitle=new("TextLabel",frame,{
    Position=UDim2.fromOffset(12,49),Size=UDim2.new(1,-24,0,22),
    BackgroundTransparency=1,Text="ESP V1.1  •  Jogadores",TextColor3=purple,
    Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left
})
local list={
    {"highlight","Contorno dos jogadores"},
    {"name","Nome"},
    {"distance","Distância"},
    {"health","Vida"},
    {"team","Cores dos times"},
    {"enemies","Somente outros times"}
}
local status=new("TextLabel",frame,{
    Position=UDim2.fromOffset(12,306),Size=UDim2.new(1,-24,0,22),
    BackgroundTransparency=1,Text="ESP desligado",TextColor3=Color3.fromRGB(169,160,186),
    Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left
})

local function destroyMark(p)
    local m=marks[p]
    if not m then return end
    if m.highlight then m.highlight:Destroy() end
    if m.bill then m.bill:Destroy() end
    marks[p]=nil
end
local function clearMarks()
    for p in pairs(marks) do destroyMark(p) end
end
local function hasVisual()
    return opts.highlight or opts.name or opts.distance or opts.health
end
local function teamColor(p)
    if not opts.team or not p.Team then return purple end
    local n=string.lower(p.Team.Name)
    if string.find(n,"police",1,true) then return Color3.fromRGB(63,139,255) end
    if string.find(n,"prisoner",1,true) then return Color3.fromRGB(255,158,48) end
    if string.find(n,"criminal",1,true) then return Color3.fromRGB(255,63,83) end
    return p.TeamColor.Color
end
local function update()
    local myChar=lp.Character
    local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
    local showText=opts.name or opts.distance or opts.health
    local current={}
    local count,total=0,0
    for _,p in ipairs(Players:GetPlayers()) do
        local c=p.Character
        local root=c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart or c:FindFirstChild("Head") or c:FindFirstChildWhichIsA("BasePart"))
        local hum=c and c:FindFirstChildOfClass("Humanoid")
        local sameTeam=lp.Team~=nil and p.Team==lp.Team
        if p~=lp and not (opts.enemies and sameTeam) then total=total+1 end
        if p~=lp and root and root:IsA("BasePart") and root:IsDescendantOf(workspace) and (not hum or hum.Health>0) and not (opts.enemies and sameTeam) then
            current[p]=true
            local m=marks[p]
            if m and m.character~=c then destroyMark(p); m=nil end
            if not m then m={character=c}; marks[p]=m end
            local color=teamColor(p)
            if opts.highlight then
                if not m.highlight then
                    m.highlight=new("Highlight",c,{
                        Adornee=c,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,
                        FillTransparency=0.82,OutlineTransparency=0
                    })
                end
                m.highlight.FillColor=color
                m.highlight.OutlineColor=color
            elseif m.highlight then m.highlight:Destroy(); m.highlight=nil end

            local d=myRoot and math.floor((myRoot.Position-root.Position).Magnitude+0.5)
            local farMarker=opts.highlight and d and d>1000
            if showText or farMarker then
                local head=c:FindFirstChild("Head") or root
                if not m.bill then
                    m.bill=new("BillboardGui",pg,{
                        Adornee=head,AlwaysOnTop=true,Size=UDim2.fromOffset(190,65),
                        StudsOffset=Vector3.new(0,2.4,0),MaxDistance=0
                    })
                    m.label=new("TextLabel",m.bill,{
                        Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
                        Font=Enum.Font.GothamBold,TextSize=13,TextStrokeTransparency=0.15,
                        TextYAlignment=Enum.TextYAlignment.Center
                    })
                end
                m.bill.Adornee=head
                local lines={}
                if farMarker and not showText then table.insert(lines,"●") end
                if opts.name then table.insert(lines,p.Name) end
                if opts.distance then
                    table.insert(lines,d and (tostring(d).." studs") or "Distância: —")
                end
                if opts.health then
                    table.insert(lines,hum and string.format("Vida: %d/%d",math.ceil(hum.Health),math.ceil(hum.MaxHealth)) or "Vida: —")
                end
                m.label.Text=table.concat(lines,"\n")
                m.label.TextColor3=color
            elseif m.bill then m.bill:Destroy(); m.bill=nil; m.label=nil end
            count=count+1
        end
    end
    for p in pairs(marks) do if not current[p] then destroyMark(p) end end
    status.Text="ESP ligado  •  "..count.."/"..total.." carregados"
end
local function refresh()
    if closed then return end
    if not hasVisual() then
        generation=generation+1
        running=false
        clearMarks()
        status.Text="ESP desligado"
        return
    end
    update()
    if running then return end
    running=true
    generation=generation+1
    local token=generation
    task.spawn(function()
        while not closed and running and generation==token do
            task.wait(0.25)
            if closed or not running or generation~=token then break end
            update()
        end
    end)
end
for i,entry in ipairs(list) do
    local key,label=entry[1],entry[2]
    local row=button(frame,label.."  [OFF]",UDim2.fromOffset(12,78+(i-1)*37),UDim2.new(1,-24,0,32))
    row.TextXAlignment=Enum.TextXAlignment.Left
    new("UIPadding",row,{PaddingLeft=UDim.new(0,11)})
    row.BackgroundColor3=Color3.fromRGB(43,36,59)
    buttons[key]=row
    listen(row.Activated,function()
        opts[key]=not opts[key]
        row.Text=label..(opts[key] and "  [ON]" or "  [OFF]")
        row.BackgroundColor3=opts[key] and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
        refresh()
    end)
end

local dragInput,dragStart,startPos,dragTarget
local function makeDrag(handle,target)
    listen(handle.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragInput=input; dragStart=input.Position; startPos=target.Position; dragTarget=target
        end
    end)
end
makeDrag(header,frame)
makeDrag(bubble,bubble)
listen(UIS.InputChanged,function(input)
    if not dragInput or not dragTarget then return end
    if input==dragInput or (dragInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=input.Position-dragStart
        dragTarget.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)
listen(UIS.InputEnded,function(input)
    if input==dragInput then dragInput=nil; dragTarget=nil end
end)
listen(mini.Activated,function() frame.Visible=false; bubble.Visible=true end)
listen(bubble.Activated,function() frame.Visible=true; bubble.Visible=false end)
local function cleanup()
    if closed then return end
    closed=true; running=false; generation=generation+1
    for k in pairs(opts) do opts[k]=false end
    clearMarks()
    for _,c in ipairs(connections) do c:Disconnect() end
    if gui.Parent then gui:Destroy() end
end
listen(close.Activated,cleanup)
listen(stop.Event,cleanup)
