-- Doublex Hub | Jailbreak V1.6 - ESP, Player e Combate
-- Todos os recursos iniciam DESLIGADOS.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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
    health = false, team = false, enemies = false, offscreen = false,
    vAll=false, vName=false, vDistance=false, vStatus=false,
    vHighlight=false, vFree=false, vOffscreen=false,
    speed=false, jump=false, infiniteJump=false,
    aim=false, aimFov=false, aimTeam=false, aimWall=false
}
local running, closed, generation = false, false, 0
local renderConn
local marks, vehicleMarks, connections, buttons = {}, {}, {}, {}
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
if pg:FindFirstChild("DoublexESPOverlay") then pg.DoublexESPOverlay:Destroy() end
local overlay = new("ScreenGui",pg,{
    Name="DoublexESPOverlay",ResetOnSpawn=false,IgnoreGuiInset=true,
    DisplayOrder=99,ZIndexBehavior=Enum.ZIndexBehavior.Sibling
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
    BackgroundTransparency=1,Text="DOUBLEX | Jailbreak 1.6",TextColor3=white,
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
local espTab=button(frame,"ESP",UDim2.fromOffset(12,49),UDim2.fromOffset(86,25))
local movementTab=button(frame,"Player",UDim2.fromOffset(103,49),UDim2.fromOffset(86,25))
local combatTab=button(frame,"Combate",UDim2.fromOffset(194,49),UDim2.fromOffset(86,25))
local combatStatusText="Combate desligado"
local playerTab=button(frame,"Jogadores",UDim2.fromOffset(12,78),UDim2.fromOffset(132,23))
local vehicleTab=button(frame,"Veículos",UDim2.fromOffset(148,78),UDim2.fromOffset(132,23))
local lastESP="players"
local movementStatusText="Movimento desligado"
local activeTab="players"
local playerStatusText,vehicleStatusText="ESP desligado","Veículos desligado"
local list={
    {"highlight","Contorno dos jogadores"},
    {"name","Nome"},
    {"distance","Distância"},
    {"health","Vida"},
    {"team","Cores dos times"},
    {"enemies","Somente outros times"},
    {"offscreen","Marcadores fora da tela"}
}
local vehicleList={
    {"vAll","Marcadores de veículos"},
    {"vName","Nome e tipo"},
    {"vDistance","Distância"},
    {"vStatus","Status de ocupação"},
    {"vHighlight","Contorno de veículos"},
    {"vFree","Somente desocupados"},
    {"vOffscreen","Marcadores fora da tela"}
}
local status=new("TextLabel",frame,{
    Position=UDim2.fromOffset(12,306),Size=UDim2.new(1,-24,0,22),
    BackgroundTransparency=1,Text="ESP desligado",TextColor3=Color3.fromRGB(169,160,186),
    Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left
})

local function showStatus()
    status.Text=activeTab=="players" and playerStatusText or (activeTab=="vehicles" and vehicleStatusText or (activeTab=="movement" and movementStatusText or combatStatusText))
end
local function destroyMark(p)
    local m=marks[p]
    if not m then return end
    if m.highlight then m.highlight:Destroy() end
    if m.label then m.label:Destroy() end
    marks[p]=nil
end
local function clearMarks()
    for p in pairs(marks) do destroyMark(p) end
end
local function hasPlayerVisual()
    return opts.highlight or opts.name or opts.distance or opts.health or opts.offscreen
end
local function teamColor(p)
    if not opts.team or not p.Team then return purple end
    local n=string.lower(p.Team.Name)
    if string.find(n,"police",1,true) then return Color3.fromRGB(63,139,255) end
    if string.find(n,"prisoner",1,true) then return Color3.fromRGB(255,158,48) end
    if string.find(n,"criminal",1,true) then return Color3.fromRGB(255,63,83) end
    return p.TeamColor.Color
end
local function validPart(part)
    return part and part:IsA("BasePart") and part:IsDescendantOf(workspace)
end
local function anchorFor(c,hum)
    if not c then return nil end
    local seat=hum and hum.SeatPart
    if validPart(seat) then return seat,4.5 end
    local parts={c:FindFirstChild("Head"),c:FindFirstChild("HumanoidRootPart"),c.PrimaryPart,c:FindFirstChildWhichIsA("BasePart")}
    for i=1,4 do
        if validPart(parts[i]) then return parts[i],i==1 and 2.2 or 4 end
    end
    return nil
end
local function update()
    local myChar=lp.Character
    local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
    local current={}
    local count,total=0,0
    for _,p in ipairs(Players:GetPlayers()) do
        local c=p.Character
        local hum=c and c:FindFirstChildOfClass("Humanoid")
        local anchor,offset=anchorFor(c,hum)
        local sameTeam=lp.Team~=nil and p.Team==lp.Team
        if p~=lp and not (opts.enemies and sameTeam) then total=total+1 end
        if p~=lp and anchor and (not hum or hum.Health>0) and not (opts.enemies and sameTeam) then
            current[p]=true
            local m=marks[p]
            if m and m.character~=c then destroyMark(p); m=nil end
            if not m then m={character=c}; marks[p]=m end
            m.anchor=anchor
            m.offset=offset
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

            if not m.label then
                m.label=new("TextLabel",overlay,{
                    Name="DXPlayer_"..p.UserId,
                    AnchorPoint=Vector2.new(0.5,0.5),
                    Size=UDim2.fromOffset(162,48),BackgroundColor3=Color3.fromRGB(18,13,26),
                    BackgroundTransparency=0.4,BorderSizePixel=0,
                    Font=Enum.Font.GothamBold,TextSize=13,TextStrokeTransparency=0.1,
                    Visible=false,TextYAlignment=Enum.TextYAlignment.Center
                })
                corner(m.label,5)
            end
            local lines={}
            if opts.name then table.insert(lines,p.Name) end
            if opts.distance then
                local d=validPart(myRoot) and math.floor((myRoot.Position-anchor.Position).Magnitude+0.5)
                table.insert(lines,d and (tostring(d).." studs") or "Distância: —")
            end
            if opts.health then
                table.insert(lines,hum and string.format("Vida: %d/%d",math.ceil(hum.Health),math.ceil(hum.MaxHealth)) or "Vida: —")
            end
            m.dotOnly=#lines==0
            if m.dotOnly then table.insert(lines,"●") end
            m.label.Text=table.concat(lines,"\n")
            m.label.TextColor3=color
            m.label.Size=UDim2.fromOffset(m.dotOnly and 24 or 162,math.max(22,#lines*16+4))
            count=count+1
        end
    end
    for p in pairs(marks) do if not current[p] then destroyMark(p) end end
    playerStatusText="ESP ligado  •  "..count.."/"..total.." carregados"
    showStatus()
end
local function render()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local v=camera.ViewportSize
    if v.X<10 or v.Y<10 then return end
    for _,m in pairs(marks) do
        local label=m.label
        if label then
            if not validPart(m.anchor) then
                label.Visible=false
            else
                local worldPos=m.anchor.Position+Vector3.new(0,m.offset,0)
                local point,onScreen=camera:WorldToViewportPoint(worldPos)
                local marginX=math.min(v.X*0.45,m.dotOnly and 16 or 84)
                local marginY=math.min(v.Y*0.45,math.max(16,label.AbsoluteSize.Y*0.5+6))
                local x,y=point.X,point.Y
                if onScreen and point.Z>0 and (not m.dotOnly or opts.highlight) then
                    label.Position=UDim2.fromOffset(math.clamp(x,marginX,v.X-marginX),math.clamp(y,marginY,v.Y-marginY))
                    label.Visible=true
                elseif opts.offscreen and (not onScreen or point.Z<=0) then
                    local dx,dy=x-v.X*0.5,y-v.Y*0.5
                    if point.Z<=0 then
                        local localPos=camera.CFrame:PointToObjectSpace(worldPos)
                        dx,dy=localPos.X,-localPos.Y
                    end
                    if math.abs(dx)+math.abs(dy)<0.01 then dy=1 end
                    local scale=math.min((v.X*0.5-marginX)/math.max(math.abs(dx),0.001),(v.Y*0.5-marginY)/math.max(math.abs(dy),0.001))
                    label.Position=UDim2.fromOffset(v.X*0.5+dx*scale,v.Y*0.5+dy*scale)
                    label.Visible=true
                else
                    label.Visible=false
                end
            end
        end
    end
end
-- Vehicles: use only locally replicated models, no remotes or movement changes.
local vehicleColor=Color3.fromRGB(74,216,255)
local vehicleFolder
local function findVehicleFolder()
    if vehicleFolder and vehicleFolder:IsDescendantOf(workspace) then return vehicleFolder end
    for _,name in ipairs({"Vehicles","SpawnedVehicles","Cars"}) do
        local f=workspace:FindFirstChild(name)
        if f and (f:IsA("Folder") or f:IsA("Model")) then vehicleFolder=f; return f end
    end
    local nested=workspace:FindFirstChild("Vehicles",true)
    if nested and (nested:IsA("Folder") or nested:IsA("Model")) then vehicleFolder=nested; return nested end
    return nil
end
local function vehicleName(model)
    for _,key in ipairs({"Make","VehicleName","DisplayName"}) do
        local attr=model:GetAttribute(key)
        if type(attr)=="string" and attr~="" then return attr end
        local value=model:FindFirstChild(key)
        if value and value:IsA("StringValue") and value.Value~="" then return value.Value end
    end
    return model.Name
end
local function vehicleType(model,name)
    local attr=model:GetAttribute("VehicleType") or model:GetAttribute("Type")
    local n=string.lower(name.." "..(type(attr)=="string" and attr or "")):gsub("[^%w]","")
    local function matches(words)
        for _,word in ipairs(words) do if n:find(word,1,true) then return true end end
        return false
    end
    if matches({"helicopter","heli","blackhawk","littlebird","ufo","drone","jet","plane","stunt","napkin","crew capsule","crewcapsule"}) and not matches({"jetski"}) then return "Aéreo" end
    if matches({"boat","jetski","sloop","cruiser","speedboat","ship","watercraft","patrolboat"}) then return "Barco" end
    if matches({"bike","motorcycle","dirtbike","patrol","voltbike","volt","atv"}) then return "Moto/ATV" end
    if matches({"car","camaro","model3","pickup","truck","roadster","lambo","bugatti","brulee","torpedo","beignet","concept","ambulance","jeep","suv","challenger"}) or model:FindFirstChild("Wheel",true) or model:FindFirstChild("Wheels") then return "Terrestre" end
    return "Veículo"
end
local function vehicleAnchor(model)
    if validPart(model.PrimaryPart) then return model.PrimaryPart end
    for _,key in ipairs({"Engine","Chassis","Seat","VehicleSeat","Body"}) do
        local a=model:FindFirstChild(key,true)
        if validPart(a) then return a end
    end
    local a=model:FindFirstChildWhichIsA("BasePart",true)
    if validPart(a) then return a end
end
local function occupancy(model)
    local found=false
    for _,obj in ipairs(model:GetDescendants()) do
        if obj:IsA("Seat") or obj:IsA("VehicleSeat") then
            found=true
            if obj.Occupant then return "occupied" end
        end
        if obj.Name=="Player" or obj.Name=="PlayerName" then
            local parent=obj.Parent
            if parent and (parent.Name:lower():find("seat",1,true) or parent:IsA("Seat") or parent:IsA("VehicleSeat")) then
                if obj:IsA("BoolValue") then
                    found=true
                    if obj.Value then return "occupied" end
                elseif obj:IsA("StringValue") then
                    found=true
                    if obj.Value~="" and obj.Value~="None" then return "occupied" end
                elseif obj:IsA("ObjectValue") then
                    found=true
                    if obj.Value then return "occupied" end
                end
            end
        end
    end
    return found and "free" or "unknown"
end
local function destroyVehicle(model)
    local m=vehicleMarks[model]
    if not m then return end
    if m.label then m.label:Destroy() end
    if m.highlight then m.highlight:Destroy() end
    vehicleMarks[model]=nil
end
local function clearVehicles()
    for model in pairs(vehicleMarks) do destroyVehicle(model) end
end
local function hasVehicleVisual()
    return opts.vAll or opts.vName or opts.vDistance or opts.vStatus or opts.vHighlight or opts.vFree or opts.vOffscreen
end
local function updateVehicles()
    local f=findVehicleFolder()
    if not f then
        clearVehicles()
        vehicleStatusText="Pasta de veículos não localizada"
        showStatus()
        return
    end
    local myRoot=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local current={}
    local count=0
    local candidates={}
    for _,obj in ipairs(f:GetChildren()) do
        if obj:IsA("Model") then table.insert(candidates,obj)
        elseif obj:IsA("Folder") then
            for _,child in ipairs(obj:GetChildren()) do
                if child:IsA("Model") then table.insert(candidates,child) end
            end
        end
    end
    for _,model in ipairs(candidates) do
        local anchor=vehicleAnchor(model)
        local occ=(opts.vStatus or opts.vFree) and occupancy(model) or "unknown"
        if anchor and (not opts.vFree or occ=="free") then
            current[model]=true
            local m=vehicleMarks[model]
            if not m then m={}; vehicleMarks[model]=m end
            m.anchor=anchor
            m.offset=math.clamp(anchor.Size.Y*0.5+3,3,12)
            if opts.vHighlight then
                if not m.highlight then
                    m.highlight=new("Highlight",model,{
                        Adornee=model,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,
                        FillColor=vehicleColor,OutlineColor=vehicleColor,FillTransparency=0.9,OutlineTransparency=0
                    })
                end
            elseif m.highlight then m.highlight:Destroy(); m.highlight=nil end
            if not m.label then
                m.label=new("TextLabel",overlay,{
                    Name="DXVehicle",AnchorPoint=Vector2.new(0.5,0.5),
                    Size=UDim2.fromOffset(162,48),BackgroundColor3=Color3.fromRGB(13,27,35),
                    BackgroundTransparency=0.3,BorderSizePixel=0,Font=Enum.Font.GothamBold,
                    TextSize=13,TextStrokeTransparency=0.1,Visible=false,
                    TextYAlignment=Enum.TextYAlignment.Center
                })
                corner(m.label,5)
            end
            local lines={}
            if opts.vName then
                local name=vehicleName(model)
                table.insert(lines,name.." ["..vehicleType(model,name).."]")
            end
            if opts.vDistance then
                local d=validPart(myRoot) and math.floor((myRoot.Position-anchor.Position).Magnitude+0.5)
                table.insert(lines,d and (d.." studs") or "Distância: —")
            end
            if opts.vStatus or opts.vFree then
                local state=occ=="occupied" and "Ocupado" or (occ=="free" and "Sem ocupante detectado" or "Ocupação desconhecida")
                table.insert(lines,state)
            end
            m.dotOnly=#lines==0
            if m.dotOnly then table.insert(lines,"◆") end
            m.label.Text=table.concat(lines,"\n")
            m.label.TextColor3=vehicleColor
            m.label.Size=UDim2.fromOffset(m.dotOnly and 24 or 190,math.max(22,#lines*16+4))
            count=count+1
        end
    end
    for model in pairs(vehicleMarks) do if not current[model] then destroyVehicle(model) end end
    vehicleStatusText="Veículos detectados: "..count
    showStatus()
end
local function renderVehicles()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local v=camera.ViewportSize
    if v.X<10 or v.Y<10 then return end
    for _,m in pairs(vehicleMarks) do
        local label=m.label
        if not validPart(m.anchor) then
            label.Visible=false
        else
            local worldPos=m.anchor.Position+Vector3.new(0,m.offset,0)
            local point,onScreen=camera:WorldToViewportPoint(worldPos)
            local marginX=math.min(v.X*0.45,m.dotOnly and 16 or 99)
            local marginY=math.min(v.Y*0.45,math.max(16,label.AbsoluteSize.Y*0.5+6))
            local x,y=point.X,point.Y
            if onScreen and point.Z>0 and (not m.dotOnly or opts.vAll or opts.vHighlight) then
                label.Position=UDim2.fromOffset(math.clamp(x,marginX,v.X-marginX),math.clamp(y,marginY,v.Y-marginY))
                label.Visible=true
            elseif opts.vOffscreen and (not onScreen or point.Z<=0) then
                local dx,dy=x-v.X*0.5,y-v.Y*0.5
                if point.Z<=0 then
                    local localPos=camera.CFrame:PointToObjectSpace(worldPos)
                    dx,dy=localPos.X,-localPos.Y
                end
                if math.abs(dx)+math.abs(dy)<0.01 then dy=1 end
                local scale=math.min((v.X*0.5-marginX)/math.max(math.abs(dx),0.001),(v.Y*0.5-marginY)/math.max(math.abs(dy),0.001))
                label.Position=UDim2.fromOffset(v.X*0.5+dx*scale,v.Y*0.5+dy*scale)
                label.Visible=true
            else
                label.Visible=false
            end
        end
    end
end
local function refresh()
    if closed then return end
    local playersOn,vehiclesOn=hasPlayerVisual(),hasVehicleVisual()
    if not playersOn then clearMarks(); playerStatusText="ESP desligado" else update() end
    if not vehiclesOn then clearVehicles(); vehicleStatusText="Veículos desligado" else updateVehicles() end
    showStatus()
    if not playersOn and not vehiclesOn then
        generation=generation+1
        running=false
        if renderConn then renderConn:Disconnect(); renderConn=nil end
        return
    end
    if running then return end
    running=true
    renderConn=RunService.RenderStepped:Connect(function()
        if hasPlayerVisual() then render() end
        if hasVehicleVisual() then renderVehicles() end
    end)
    generation=generation+1
    local token=generation
    local ticks=0
    task.spawn(function()
        while not closed and running and generation==token do
            task.wait(0.25)
            if closed or not running or generation~=token then break end
            if hasPlayerVisual() then update() end
            ticks=ticks+1
            if ticks%4==0 and hasVehicleVisual() then updateVehicles() end
        end
    end)
end
local function buildRows(entries,tab)
    for i,entry in ipairs(entries) do
        local key,label=entry[1],entry[2]
        local row=button(frame,label.."  [OFF]",UDim2.fromOffset(12,105+(i-1)*28),UDim2.new(1,-24,0,25))
        row.TextXAlignment=Enum.TextXAlignment.Left
        new("UIPadding",row,{PaddingLeft=UDim.new(0,11)})
        row.BackgroundColor3=Color3.fromRGB(43,36,59)
        row.Visible=tab==activeTab
        buttons[key]=row
        listen(row.Activated,function()
            opts[key]=not opts[key]
            row.Text=label..(opts[key] and "  [ON]" or "  [OFF]")
            row.BackgroundColor3=opts[key] and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
            refresh()
        end)
    end
end
buildRows(list,"players")
buildRows(vehicleList,"vehicles")
local movementControls={}
local moveButtons={}
local speedValue,jumpValue=16,50
local movementHum
local originalSpeed,originalPower,originalHeight
local jumpConn
local function currentHum()
    return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
end
local function restoreMovement()
    if movementHum and movementHum.Parent then
        if originalSpeed~=nil then movementHum.WalkSpeed=originalSpeed end
        if originalPower~=nil then movementHum.JumpPower=originalPower end
        if originalHeight~=nil then movementHum.JumpHeight=originalHeight end
    end
    movementHum=nil
    originalSpeed,originalPower,originalHeight=nil,nil,nil
end
local function applyMovement()
    if closed then return end
    local hum=currentHum()
    if movementHum~=hum then restoreMovement(); movementHum=hum end
    if hum then
        if opts.speed then
            if originalSpeed==nil then originalSpeed=hum.WalkSpeed end
            hum.WalkSpeed=speedValue
        elseif originalSpeed~=nil then
            hum.WalkSpeed=originalSpeed
            originalSpeed=nil
        end
        if opts.jump then
            if originalPower==nil then
                originalPower=hum.JumpPower
                originalHeight=hum.JumpHeight
            end
            if hum.UseJumpPower then
                hum.JumpPower=jumpValue
            else
                hum.JumpHeight=jumpValue*jumpValue/(2*math.max(workspace.Gravity,1))
            end
        elseif originalPower~=nil then
            hum.JumpPower=originalPower
            hum.JumpHeight=originalHeight
            originalPower,originalHeight=nil,nil
        end
    end
    if opts.infiniteJump and not jumpConn then
        jumpConn=UIS.JumpRequest:Connect(function()
            if closed or not opts.infiniteJump then return end
            local h=currentHum()
            if h and h.Health>0 and not h.Sit and not h.SeatPart then
                h:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    elseif not opts.infiniteJump and jumpConn then
        jumpConn:Disconnect()
        jumpConn=nil
    end
    local n=(opts.speed and 1 or 0)+(opts.jump and 1 or 0)+(opts.infiniteJump and 1 or 0)
    movementStatusText=n==0 and "Movimento desligado" or ("Movimento: "..n.." ativo(s)")
    showStatus()
end
local function moveControl(o)
    o.Visible=false
    table.insert(movementControls,o)
    return o
end
local function paintMove(key,label)
    local b=moveButtons[key]
    b.Text=label..(opts[key] and "  [ON]" or "  [OFF]")
    b.BackgroundColor3=opts[key] and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
end
local function moveToggle(key,label,y)
    local b=moveControl(button(frame,label.."  [OFF]",UDim2.fromOffset(12,y),UDim2.new(1,-24,0,29)))
    b.TextXAlignment=Enum.TextXAlignment.Left
    new("UIPadding",b,{PaddingLeft=UDim.new(0,11)})
    moveButtons[key]=b
    paintMove(key,label)
    listen(b.Activated,function()
        opts[key]=not opts[key]
        paintMove(key,label)
        applyMovement()
    end)
end
local function valueField(label,default,y,min,max,callback)
    moveControl(new("TextLabel",frame,{
        Position=UDim2.fromOffset(18,y),Size=UDim2.fromOffset(165,29),BackgroundTransparency=1,
        Text=label,TextColor3=white,TextSize=13,Font=Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left
    }))
    local b=moveControl(new("TextBox",frame,{
        Position=UDim2.fromOffset(193,y),Size=UDim2.fromOffset(85,29),
        BackgroundColor3=Color3.fromRGB(45,35,65),TextColor3=white,
        Text=tostring(default),ClearTextOnFocus=false,TextSize=14,Font=Enum.Font.GothamBold,
        BorderSizePixel=0,PlaceholderText=tostring(default)
    }))
    corner(b,7)
    local last=default
    listen(b.FocusLost,function()
        local n=tonumber(b.Text)
        if n and n==n and n~=math.huge and n~=-math.huge then last=math.clamp(math.floor(n+0.5),min,max) end
        b.Text=tostring(last)
        callback(last)
    end)
    return b
end
moveToggle("speed","Velocidade",77)
valueField("Valor da velocidade:",16,110,1,150,function(n) speedValue=n; if opts.speed then applyMovement() end end)
moveToggle("jump","Força do pulo",144)
valueField("Valor do pulo:",50,177,1,200,function(n) jumpValue=n; if opts.jump then applyMovement() end end)
moveToggle("infiniteJump","Pulo infinito",211)
local resetMove=moveControl(button(frame,"Desativar movimento",UDim2.fromOffset(12,254),UDim2.new(1,-24,0,31)))
listen(resetMove.Activated,function()
    opts.speed=false; opts.jump=false; opts.infiniteJump=false
    paintMove("speed","Velocidade"); paintMove("jump","Força do pulo"); paintMove("infiniteJump","Pulo infinito")
    applyMovement()
end)
listen(lp.CharacterAdded,function(c)
    if not (opts.speed or opts.jump or opts.infiniteJump) then return end
    task.spawn(function()
        local h=c:WaitForChild("Humanoid",8)
        if not closed and h and lp.Character==c then applyMovement() end
    end)
end)
-- Combat: camera aim assistance only; no automatic firing.
local combatControls={}
local combatButtons={}
local aimRadius,aimSmooth,aimPart=150,25,"Head"
local combatBound=false
local aimTarget=nil
local scanElapsed=0
local combatBinding="DoublexJailbreakCombat"
local circle=new("Frame",overlay,{
    Name="DXFOV",AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(300,300),
    BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=2
})
new("UICorner",circle,{CornerRadius=UDim.new(0.5,0)})
new("UIStroke",circle,{Color=purple,Thickness=1.5,Transparency=0.05})
local function setCombatStatus(text)
    if combatStatusText~=text then combatStatusText=text; showStatus() end
end
local function aimCandidate(p,cam,center)
    if not p or p==lp or p.Parent~=Players then return nil end
    if opts.aimTeam and lp.Team and lp.Team==p.Team then return nil end
    local c=p.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health<=0 then return nil end
    local part=c:FindFirstChild(aimPart) or c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart
    if not validPart(part) then return nil end
    local pt,visible=cam:WorldToViewportPoint(part.Position)
    if not visible or pt.Z<=0 then return nil end
    local distance=(Vector2.new(pt.X,pt.Y)-center).Magnitude
    if distance>aimRadius then return nil end
    if opts.aimWall then
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances=lp.Character and {lp.Character} or {}
        params.IgnoreWater=true
        local hit=workspace:Raycast(cam.CFrame.Position,part.Position-cam.CFrame.Position,params)
        if hit and not hit.Instance:IsDescendantOf(c) then return nil end
    end
    return part,distance
end
local function chooseAim(cam,center)
    local bestPlayer,bestDistance=nil,math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        local part,distance=aimCandidate(p,cam,center)
        if part and distance<bestDistance then bestPlayer,bestDistance=p,distance end
    end
    return bestPlayer
end
local function combatRender(dt)
    local cam=workspace.CurrentCamera
    circle.Visible=opts.aimFov
    circle.Size=UDim2.fromOffset(aimRadius*2,aimRadius*2)
    if not cam or not opts.aim or UIS:GetFocusedTextBox() then
        aimTarget=nil
        setCombatStatus(opts.aimFov and "FOV visível" or (opts.aim and "Mira aguardando" or "Combate desligado"))
        return
    end
    local myHum=currentHum()
    if not myHum or myHum.Health<=0 or cam.CameraType==Enum.CameraType.Scriptable then
        aimTarget=nil
        setCombatStatus("Mira aguardando")
        return
    end
    local center=cam.ViewportSize*0.5
    scanElapsed=scanElapsed+dt
    if not aimTarget or scanElapsed>=0.10 then
        aimTarget=chooseAim(cam,center)
        scanElapsed=0
    end
    local part=aimCandidate(aimTarget,cam,center)
    if not part then
        aimTarget=nil
        setCombatStatus("Mira: sem alvo no FOV")
        return
    end
    local pos=cam.CFrame.Position
    if (part.Position-pos).Magnitude>0.01 then
        local desired=CFrame.lookAt(pos,part.Position)
        local rate=2+(100-aimSmooth)*0.18
        local alpha=aimSmooth==0 and 1 or 1-math.exp(-math.min(dt,0.1)*rate)
        cam.CFrame=cam.CFrame:Lerp(desired,alpha)
    end
    setCombatStatus("Alvo: "..aimTarget.Name)
end
local function refreshCombat()
    if closed then return end
    aimTarget=nil
    scanElapsed=0
    circle.Visible=opts.aimFov
    circle.Size=UDim2.fromOffset(aimRadius*2,aimRadius*2)
    if (opts.aim or opts.aimFov) and not combatBound then
        RunService:BindToRenderStep(combatBinding,Enum.RenderPriority.Camera.Value+1,combatRender)
        combatBound=true
    elseif not opts.aim and not opts.aimFov and combatBound then
        RunService:UnbindFromRenderStep(combatBinding)
        combatBound=false
    end
    setCombatStatus(opts.aim and "Mira: aguardando alvo" or (opts.aimFov and "FOV visível" or "Combate desligado"))
end
local function combatControl(o)
    o.Visible=false
    table.insert(combatControls,o)
    return o
end
local function combatToggle(key,label,y)
    local b=combatControl(button(frame,label.."  [OFF]",UDim2.fromOffset(12,y),UDim2.new(1,-24,0,26)))
    b.TextXAlignment=Enum.TextXAlignment.Left
    new("UIPadding",b,{PaddingLeft=UDim.new(0,11)})
    b.BackgroundColor3=Color3.fromRGB(43,36,59)
    combatButtons[key]=b
    listen(b.Activated,function()
        opts[key]=not opts[key]
        b.Text=label..(opts[key] and "  [ON]" or "  [OFF]")
        b.BackgroundColor3=opts[key] and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
        refreshCombat()
    end)
end
local function combatValue(label,default,y,min,max,callback)
    combatControl(new("TextLabel",frame,{
        Position=UDim2.fromOffset(18,y),Size=UDim2.fromOffset(170,26),BackgroundTransparency=1,
        Text=label,TextColor3=white,TextSize=13,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left
    }))
    local field=combatControl(new("TextBox",frame,{
        Position=UDim2.fromOffset(193,y),Size=UDim2.fromOffset(85,26),
        BackgroundColor3=Color3.fromRGB(45,35,65),TextColor3=white,Text=tostring(default),
        ClearTextOnFocus=false,TextSize=14,Font=Enum.Font.GothamBold,BorderSizePixel=0
    }))
    corner(field,7)
    local last=default
    listen(field.FocusLost,function()
        local n=tonumber(field.Text)
        if n and n==n and n~=math.huge and n~=-math.huge then last=math.clamp(math.floor(n+0.5),min,max) end
        field.Text=tostring(last)
        callback(last)
        refreshCombat()
    end)
end
combatToggle("aim","Mira assistida",77)
combatToggle("aimFov","Círculo FOV",106)
combatValue("Raio FOV (pixels):",150,135,25,500,function(n) aimRadius=n end)
combatValue("Suavização (0–100):",25,164,0,100,function(n) aimSmooth=n end)
local targetButton=combatControl(button(frame,"Alvo: Cabeça",UDim2.fromOffset(12,193),UDim2.new(1,-24,0,26)))
listen(targetButton.Activated,function()
    aimPart=aimPart=="Head" and "HumanoidRootPart" or "Head"
    targetButton.Text=aimPart=="Head" and "Alvo: Cabeça" or "Alvo: Corpo"
    refreshCombat()
end)
combatToggle("aimTeam","Filtro de equipes",222)
combatToggle("aimWall","Verificar obstáculos",251)
local function switchTab(tab)
    activeTab=tab
    local isESP=tab=="players" or tab=="vehicles"
    if isESP then lastESP=tab end
    playerTab.Visible=isESP
    vehicleTab.Visible=isESP
    espTab.BackgroundColor3=isESP and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
    for _,entry in ipairs(list) do buttons[entry[1]].Visible=tab=="players" end
    for _,entry in ipairs(vehicleList) do buttons[entry[1]].Visible=tab=="vehicles" end
    for _,control in ipairs(movementControls) do control.Visible=tab=="movement" end
    for _,control in ipairs(combatControls) do control.Visible=tab=="combat" end
    playerTab.BackgroundColor3=tab=="players" and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
    vehicleTab.BackgroundColor3=tab=="vehicles" and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
    movementTab.BackgroundColor3=tab=="movement" and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
    combatTab.BackgroundColor3=tab=="combat" and Color3.fromRGB(112,67,200) or Color3.fromRGB(43,36,59)
    showStatus()
end
listen(espTab.Activated,function() switchTab(lastESP) end)
listen(playerTab.Activated,function() switchTab("players") end)
listen(vehicleTab.Activated,function() switchTab("vehicles") end)
listen(movementTab.Activated,function() switchTab("movement") end)
listen(combatTab.Activated,function() switchTab("combat") end)
switchTab("players")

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
    if renderConn then renderConn:Disconnect(); renderConn=nil end
    clearMarks()
    clearVehicles()
    if jumpConn then jumpConn:Disconnect(); jumpConn=nil end
    restoreMovement()
    if combatBound then RunService:UnbindFromRenderStep(combatBinding); combatBound=false end
    if overlay.Parent then overlay:Destroy() end
    for _,c in ipairs(connections) do c:Disconnect() end
    if gui.Parent then gui:Destroy() end
end
listen(close.Activated,cleanup)
listen(stop.Event,cleanup)
