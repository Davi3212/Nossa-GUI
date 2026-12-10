-- Doublex | Dead Rails v1.0 (experimental)
-- Client-side features; stamina/vehicle/collection are experimental. No remotes or auto-fire.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local me = Players.LocalPlayer
if not me then return end
local env = (getgenv and getgenv()) or _G
if type(env.DoublexDeadRailsStop) == "function" then pcall(env.DoublexDeadRailsStop) end
local live = true
local links, marks, candidates = {}, {}, {}
local cfg = {speedOn=false,speed=24,aim=false,fov=120,smooth=0.18,wall=true,head=true,enemy=false,items=false,players=false,day=false,ring=false,range=500,boss=false,ally=false,unknown=false,truck=false,places=false,fuel=true,ammo=true,weapons=true,medical=true,scrap=true,misc=true,health=true,alert=false,stamina=false,vehicleSpeed=false,vehicleMax=80,collect=false,collectRange=10,corpse=true,valuables=true,bonds=true,magnet=false,magnetRange=20,bag=false,sell=false,speedPhysics=false,vehiclePhysics=false}
local savedLighting, savedHum, originalSpeed
local function connect(signal,fn)
 local c=signal:Connect(fn); table.insert(links,c); return c
end
local function make(class,props,parent)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent; return o
end
local purple=Color3.fromRGB(142,91,255)
local bg=Color3.fromRGB(25,21,38)
local white=Color3.fromRGB(245,241,255)
local gray=Color3.fromRGB(49,42,68)
local function corner(o,n) make("UICorner",{CornerRadius=UDim.new(0,n or 8)},o) end
local gui=make("ScreenGui",{Name="DoublexDeadRails",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=100},me:WaitForChild("PlayerGui"))
local pane=make("Frame",{Size=UDim2.fromOffset(300,294),Position=UDim2.new(0.05,0,0.24,0),BackgroundColor3=bg,BorderSizePixel=0},gui);corner(pane,12)
local scale=make("UIScale",{Scale=1},pane)
local function fit()
 local c=Workspace.CurrentCamera
 if c then scale.Scale=math.clamp(math.min(c.ViewportSize.X/550,c.ViewportSize.Y/370),0.65,1) end
end
fit()
local top=make("TextLabel",{Size=UDim2.new(1,-82,0,36),BackgroundTransparency=1,Text="  DOUBLEX | DEAD RAILS",TextColor3=white,Font=Enum.Font.GothamBold,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left,Active=true},pane)
local function button(parent,text,size,pos)
 local b=make("TextButton",{Size=size,Position=pos or UDim2.new(),Text=text,TextColor3=white,BackgroundColor3=gray,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=true,BorderSizePixel=0},parent);corner(b);return b
end
local mini=button(pane,"−",UDim2.fromOffset(32,28),UDim2.new(1,-70,0,4))
local close=button(pane,"X",UDim2.fromOffset(32,28),UDim2.new(1,-34,0,4))
close.BackgroundColor3=Color3.fromRGB(143,55,72)
local orb=button(gui,"DX",UDim2.fromOffset(48,48),UDim2.new(0,12,0.5,-24)); orb.Visible=false;orb.BackgroundColor3=purple;corner(orb,24)
local tabbar=make("Frame",{Size=UDim2.new(1,-12,0,56),Position=UDim2.fromOffset(6,39),BackgroundTransparency=1},pane)
make("UIGridLayout",{CellSize=UDim2.new(1/3,-3,0,26),CellPadding=UDim2.fromOffset(4,3),FillDirectionMaxCells=3,SortOrder=Enum.SortOrder.LayoutOrder},tabbar)
local pages, tabs={},{}
for _,name in ipairs({"Movimento","Mira","ESP","Coleta","Trem","Visual"}) do
 local b=button(tabbar,name,UDim2.new(0.25,-3,1,0))
 local p=make("ScrollingFrame",{Size=UDim2.new(1,-12,1,-130),Position=UDim2.fromOffset(6,101),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},pane)
 make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},p)
 pages[name]=p;tabs[name]=b
 connect(b.Activated,function() for n,v in pairs(pages) do v.Visible=n==name;tabs[n].BackgroundColor3=n==name and purple or gray end end)
end
pages.Movimento.Visible=true;tabs.Movimento.BackgroundColor3=purple
local status=make("TextLabel",{Size=UDim2.new(1,-12,0,23),Position=UDim2.new(0,6,1,-25),BackgroundTransparency=1,TextColor3=Color3.fromRGB(192,180,220),TextSize=10,Font=Enum.Font.Gotham,Text="V1.0 | Recursos locais / testes"},pane)
local function toggle(page,label,key)
 local b=button(pages[page],"",UDim2.new(1,-5,0,31))
 local function update() b.Text=label.."  :  "..(cfg[key] and "ON" or "OFF");b.BackgroundColor3=cfg[key] and purple or gray end
 update()
 connect(b.Activated,function() cfg[key]=not cfg[key];update() end)
end
local function number(page,label,key,lo,hi)
 local row=make("Frame",{Size=UDim2.new(1,-5,0,32),BackgroundColor3=gray,BorderSizePixel=0},pages[page]);corner(row)
 make("TextLabel",{Size=UDim2.new(0.68,0,1,0),BackgroundTransparency=1,Text=label,TextColor3=white,TextSize=12,Font=Enum.Font.Gotham},row)
 local box=make("TextBox",{Size=UDim2.new(0.29,0,0,24),Position=UDim2.new(0.69,0,0,4),Text=tostring(cfg[key]),TextColor3=white,TextSize=13,BackgroundColor3=bg,ClearTextOnFocus=false,Font=Enum.Font.Gotham},row);corner(box)
 connect(box.FocusLost,function() local n=tonumber((box.Text:gsub(",",".")));if n then cfg[key]=math.clamp(n,lo,hi) end;box.Text=tostring(cfg[key]) end)
end
toggle("Movimento","Velocidade","speedOn");toggle("Movimento","Velocidade física (teste)","speedPhysics");number("Movimento","Velocidade desejada","speed",8,80);toggle("Movimento","Stamina local (teste)","stamina")
toggle("Mira","Mira assistida (inimigos)","aim");toggle("Mira","Incluir NPC desconhecido","unknown");toggle("Mira","Mirar na cabeça","head");toggle("Mira","Verificar paredes","wall");toggle("Mira","Mostrar círculo FOV","ring");number("Mira","FOV (pixels)","fov",30,400);number("Mira","Suavização (0.05 a 1)","smooth",0.05,1)
toggle("ESP","Monstros","enemy");toggle("ESP","Chefões","boss");toggle("ESP","Sobreviventes / aliados","ally");toggle("ESP","Jogadores","players");toggle("ESP","Mostrar vida dos NPCs","health");toggle("ESP","Alerta de inimigos","alert");number("ESP","Distância máxima","range",30,2000)
toggle("Coleta","ESP de itens","items");toggle("Coleta","Combustível","fuel");toggle("Coleta","Munições","ammo");toggle("Coleta","Armas","weapons");toggle("Coleta","Cura","medical");toggle("Coleta","Sucata","scrap");toggle("Coleta","Outros itens","misc");toggle("Coleta","Ouro / prata / valiosos","valuables");toggle("Coleta","Bonds / títulos","bonds");toggle("Coleta","Corpos para combustível","corpse");toggle("Coleta","Auto coleta (teste)","collect");number("Coleta","Raio de coleta","collectRange",4,15);toggle("Coleta","Guardar na mochila (teste)","bag");toggle("Coleta","Vender no balcão (teste)","sell");toggle("Coleta","Puxar loot próximo (teste)","magnet");number("Coleta","Distância para puxar","magnetRange",5,30)
toggle("Trem","Localizar trem","truck");toggle("Trem","Lojas / bancos / fortes","places");toggle("Trem","Velocidade do veículo (teste)","vehicleSpeed");number("Trem","Velocidade desejada","vehicleMax",20,150);toggle("Trem","Aceleração física (teste)","vehiclePhysics")
toggle("Visual","Dia permanente (local)","day")
local dragStart,dragPos,dragInput
connect(top.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragInput=i;dragStart=i.Position;dragPos=pane.Position end
end)
connect(UIS.InputChanged,function(i)
 if dragInput and (i==dragInput or i.UserInputType==Enum.UserInputType.MouseMovement) then
  local d=i.Position-dragStart;pane.Position=UDim2.new(dragPos.X.Scale,dragPos.X.Offset+d.X,dragPos.Y.Scale,dragPos.Y.Offset+d.Y)
 end
end)
connect(UIS.InputEnded,function(i) if i==dragInput then dragInput=nil end end)
connect(mini.Activated,function() pane.Visible=false;orb.Visible=true end)
connect(orb.Activated,function() pane.Visible=true;orb.Visible=false end)
local ring=make("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),BackgroundTransparency=1,Visible=false},gui);corner(ring,999);make("UIStroke",{Color=purple,Thickness=1,Transparency=.25},ring)
local function humanoid()
 return me.Character and me.Character:FindFirstChildOfClass("Humanoid")
end
local function restoreSpeed()
 if savedHum and savedHum.Parent and originalSpeed then pcall(function() savedHum.WalkSpeed=originalSpeed end) end
 savedHum=nil;originalSpeed=nil
end
local lightKeys={"ClockTime","Brightness","Ambient","OutdoorAmbient","FogEnd"}
local function restoreDay()
 if savedLighting then for k,v in pairs(savedLighting) do pcall(function() Lighting[k]=v end) end;savedLighting=nil end
end
local function anchor(o)
 if o:IsA("BasePart") then return o end
 if o:IsA("Model") then return o:FindFirstChild("HumanoidRootPart") or o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) end
 if o:IsA("Tool") then return o:FindFirstChild("Handle") end
end
local function actor(o)
 if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then return o end
end
local function has(n,words)
 n=string.lower(n or "")
 for _,w in ipairs(words) do if n:find(w,1,true) then return true end end
 return false
end
local bossWords={"nikola tesla","nikolatesla","captain prescott","captainprescott","goliath","boss"}
local allyWords={"survivor","crewmate","friendly","civilian","sheriff","shopkeeper","merchant","tamed","tamewolf","horse","unicorn"}
local enemyWords={"zombie","werewolf","vampire","outlaw","bandit","enemy","hostile","infected","skeleton","mutant","crawler","zumbi","lobisomem","vampiro","inimigo"}
local function itemType(n)
 if has(n,{"corpse","deadbody","dead body","cadaver","corpo"}) then return "corpse" end
 if has(n,{"bond","war bond","warbond"}) then return "bonds" end
 if has(n,{"gold bar","goldbar","silver bar","silverbar","gold statue","goldstatue","silver statue","silverstatue","gold cup","goldcup","silver cup","silvercup","gold plate","goldplate","silver plate","silverplate","gold vase","goldvase","silver vase","silvervase","gold watch","goldwatch","silver watch","silverwatch","valuable","diamond","jewelry","painting"}) then return "valuables" end
 if has(n,{"coal","charcoal","fuel","firewood","wooden chair","woodenchair","barrel","carvao","carvão","combust"}) then return "fuel" end
 if has(n,{"ammo","munic","bullet","shells","cartridge","rounds"}) then return "ammo" end
 if has(n,{"bandage","snake oil","snakeoil","curativo","medkit","first aid","medical"}) then return "medical" end
 if has(n,{"metal sheet","metalsheet","barbed wire","barbedwire","scrap","sucata"}) then return "scrap" end
 if has(n,{"gun","revolver","pistol","rifle","shotgun","weapon","sword","shovel","axe","tomahawk","crucifix","holy water","holywater","vampire knife","vampireknife","mauser","maxim","arma","pistola","espingarda","spear"}) then return "weapons" end
 if has(n,{"loot","coin","money","cash","itemdrop","pickupitem","dynamite","rope","book","newspaper","wheel","chair","bank note","banknote","key","tablet","brain in jar","braininjar","wanted poster","wantedposter","dinheiro"}) then return "misc" end
end
local function runtimeLoot(o)
 local p=o.Parent
 while p and p~=Workspace do
  local n=p.Name:lower():gsub("[%s_%-]","")
  if n=="runtimeitems" or n=="droppeditems" or n=="worlditems" or n=="lootitems" then return true end
  p=p.Parent
 end
 return false
end
local prompts, itemPrompts, itemLabels, hiddenUntil, requiresPrompt={},{},{},{},{}
local knownPrompts={}
local lastPromptScan=0
local function isCorpse(o) return has(o.Name,{"corpse","deadbody","dead body","cadaver","corpo"}) end
local function excludedPart(o) return has(o.Name,{"ammobeltround","ammobelt","fuelcap","muzzle","barrelmesh","cartridgevisual","bulletmesh","viewmodel","shellcasing","trainwheel","wheelmesh"}) end
local function unavailable(o)
 if o:GetAttribute("Collected")==true or o:GetAttribute("PickedUp")==true or o:GetAttribute("InBackpack")==true or o:GetAttribute("Stored")==true or o:GetAttribute("Taken")==true or o:GetAttribute("IsHeld")==true or o:GetAttribute("Equipped")==true then return true end
 local p=o
 while p and p~=Workspace do
  if p:IsA("Tool") and p.Parent and p.Parent:IsA("Model") and actor(p.Parent) then return true end
  if has(p.Name,{"viewmodel","inventory","backpack","helditem","equippeditem"}) then return true end
  p=p.Parent
 end
 return false
end
local function contextName(o)
 local n=o.Name
 local p=o.Parent
 for _=1,3 do if not p or p==Workspace then break end;n=n.." "..p.Name;p=p.Parent end
 return n
end
local function classifyActor(o)
 if o==me.Character or isCorpse(o) then return end
 if Players:GetPlayerFromCharacter(o) then return "player" end
 local n=contextName(o)
 if o:GetAttribute("Friendly")==true or o:GetAttribute("IsFriendly")==true or o:GetAttribute("Tamed")==true then return "ally" end
 if has(o.Name,bossWords) then return "boss" end
 if has(o.Name,enemyWords) then return "enemy" end
 if has(o.Name,allyWords) then return "ally" end
 if has(n,bossWords) then return "boss" end
 if has(n,enemyWords) or o:GetAttribute("Hostile")==true or o:GetAttribute("IsEnemy")==true then return "enemy" end
 return "unknown"
end
local function itemRoot(p)
 local o=p
 if p:IsA("Attachment") then o=p.Parent end
 if not o then return end
 if o:IsA("Model") or o:IsA("Tool") then return o end
 local t=o:FindFirstAncestorOfClass("Tool");if t then return t end
 local m=o:FindFirstAncestorOfClass("Model")
 if m and (isCorpse(m) or itemType(m.Name)) and not (actor(m) and not isCorpse(m)) then return m end
 return o
end
local function actionType(prompt)
 local a=prompt.ActionText:lower()
 if a=="sell" or a=="vender" or has(a,{"sell all","sell loot","sell valuables","vender tudo","vender itens","vender saque"}) then return "sell" end
 if has(a,{"store item","put in backpack","bag item","put in bag","put in sack","guardar","mochila","armazenar"}) then return "bag" end
 if has(a,{"pick up","pickup","collect","take","grab","colet","pegar","recolher","salvage"}) then return "collect" end
end
local function consider(o)
 if not live or not o.Parent then return end
 if o:IsA("Humanoid") then o=o.Parent;if not o then return end end
 if excludedPart(o) then return end
 if isCorpse(o) and (o:IsA("Model") or o:IsA("BasePart")) then candidates[o]="corpse";return end
 if actor(o) then candidates[o]="actor";return end
 if o:IsA("Model") and has(o.Name,bossWords) then candidates[o]="boss";return end
 if o:IsA("ProximityPrompt") then
  knownPrompts[o]=o.ActionText.."\n"..o.ObjectText
  local p=o.Parent;local act=actionType(o)
  if p and act then
   local item=itemRoot(p)
   if item and not excludedPart(item) then
    local cat=isCorpse(item) and "corpse" or itemType(o.ObjectText.." "..item.Name) or "misc"
    if act~="sell" then
     if not actor(item) or isCorpse(item) then
      candidates[item]=cat;itemPrompts[item]=o;requiresPrompt[item]=true
      if o.ObjectText~="" then itemLabels[item]=o.ObjectText end
     else return end
    end
    prompts[o]={item=item,act=act}
   end
  end
  return
 end
 if o:IsA("Model") then
  local nn=o.Name:lower():gsub("[%s_%-]","")
  if nn=="train" or nn=="playertrain" or nn=="locomotive" or nn=="trainmodel" or nn=="enginecar" or nn=="trem" then candidates[o]="truck";return end
  if has(o.Name,{"safezone","safe zone","tradingpost","trading post","generalstore","general store","gunstore","gunsmith","doctor","sheriff","bank","banco","fortconstitution","fort constitution","tesla lab","teslalab","castle","outpost"}) then candidates[o]="place";return end
 end
 if o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart") then
  local t=itemType(o.Name)
  if not t and runtimeLoot(o) and (o:IsA("Model") or o.Parent:IsA("Folder")) then t="misc" end
  if o:IsA("Tool") or (t and o:IsA("Model")) or (t and o:IsA("BasePart") and (o.Parent:IsA("Folder") or o.Parent==Workspace)) then candidates[o]=t or "misc" end
 end
end
connect(Workspace.DescendantAdded,consider)
local function clearMark(o)
 local m=marks[o];if m then m.h:Destroy();m.b:Destroy();marks[o]=nil end
end
connect(Workspace.DescendantRemoving,function(o) knownPrompts[o]=nil;local data=prompts[o];if data then if itemPrompts[data.item]==o then itemPrompts[data.item]=nil;hiddenUntil[data.item]=os.clock()+3;clearMark(data.item) end;prompts[o]=nil end;if candidates[o] then candidates[o]=nil;itemPrompts[o]=nil;itemLabels[o]=nil;hiddenUntil[o]=nil;requiresPrompt[o]=nil;clearMark(o) end end)
task.spawn(function()
 local all=Workspace:GetDescendants()
 for i,o in ipairs(all) do if not live then return end;consider(o);if i%500==0 then task.wait() end end
end)
local function kind(o,k)
 if excludedPart(o) or unavailable(o) or (hiddenUntil[o] and hiddenUntil[o]>os.clock()) then return end
 if isCorpse(o) then
  local ancestor=o:FindFirstAncestorOfClass("Model");if ancestor and isCorpse(ancestor) then return end
  local pr=itemPrompts[o];if requiresPrompt[o] and (not pr or not pr.Parent or not pr.Enabled) then return end
  return "corpse"
 end
 if k=="actor" or actor(o) then
  local h=o:FindFirstChildOfClass("Humanoid")
  if not h then return end
  if h.Health<=0 or o:GetAttribute("Dead")==true or o:GetAttribute("IsDead")==true or h:GetState()==Enum.HumanoidStateType.Dead then
   if not Players:GetPlayerFromCharacter(o) and o~=me.Character and (runtimeLoot(o) or has(o.Name,enemyWords)) then return "corpse" end
   return
  end
  return classifyActor(o)
 end
 if k=="boss" or k=="truck" or k=="place" then return k end
 local ancestor=o:FindFirstAncestorOfClass("Model")
 while ancestor do
  if isCorpse(ancestor) or actor(ancestor) or candidates[ancestor] then return end
  ancestor=ancestor:FindFirstAncestorOfClass("Model")
 end
 if o:IsA("BasePart") and o:FindFirstAncestorOfClass("Tool") then return end
 local pr=itemPrompts[o]
 if requiresPrompt[o] and (not pr or not pr.Parent or not pr.Enabled) then return end
 local p=anchor(o)
 if p and p:IsA("BasePart") and p.Transparency>=1 and not pr then return end
 return k
end
local colors={enemy=Color3.fromRGB(255,82,82),boss=Color3.fromRGB(255,60,220),ally=Color3.fromRGB(89,255,130),unknown=Color3.fromRGB(220,220,220),player=Color3.fromRGB(87,205,255),fuel=Color3.fromRGB(255,145,45),ammo=Color3.fromRGB(255,230,65),weapons=Color3.fromRGB(180,100,255),medical=Color3.fromRGB(80,255,120),scrap=Color3.fromRGB(185,190,200),misc=Color3.fromRGB(255,217,74),corpse=Color3.fromRGB(255,163,80),valuables=Color3.fromRGB(255,215,0),bonds=Color3.fromRGB(100,255,95),truck=Color3.fromRGB(80,230,255),place=Color3.fromRGB(110,255,175)}
local itemCategories={fuel=true,ammo=true,weapons=true,medical=true,scrap=true,misc=true,corpse=true,valuables=true,bonds=true}
local function visibleKind(k)
 if itemCategories[k] then return cfg.items and cfg[k] end
 if k=="player" then return cfg.players end
 if k=="enemy" then return cfg.enemy end
 if k=="boss" then return cfg.boss end
 if k=="ally" then return cfg.ally end
 if k=="unknown" then return cfg.unknown and cfg.enemy end
 if k=="truck" then return cfg.truck end
 if k=="place" then return cfg.places end
 return false
end
local function numeric(o,names)
 for _,name in ipairs(names) do
  local v=o:GetAttribute(name)
  if type(v)=="number" then return v end
  local child=o:FindFirstChild(name)
  if child and (child:IsA("NumberValue") or child:IsA("IntValue")) then return child.Value end
 end
end
local function fuelReading(o)
 local f=numeric(o,{"Fuel","Gasoline","CurrentFuel","FuelAmount"})
 local cap=numeric(o,{"MaxFuel","FuelCapacity","TankCapacity"})
 if f and cap and cap>0 then return math.floor(f/cap*100) end
 local percent=numeric(o,{"FuelPercent","FuelPercentage"})
 if percent then return math.floor(percent) end
end
local function mark(o,p,k,d)
 local m=marks[o];local c=colors[k]
 if not m then
  local h=make("Highlight",{Adornee=o,FillTransparency=.8,OutlineTransparency=.1,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillColor=c,OutlineColor=c},Workspace)
  local b=make("BillboardGui",{Adornee=p,Size=UDim2.fromOffset(170,32),StudsOffset=Vector3.new(0,2,0),AlwaysOnTop=true,MaxDistance=2000},gui)
  local t=make("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextColor3=c,TextStrokeTransparency=.2,TextSize=12,Font=Enum.Font.GothamBold},b)
  m={h=h,b=b,t=t};marks[o]=m
 end
 m.b.Adornee=p;m.h.FillColor=c;m.h.OutlineColor=c;m.t.TextColor3=c
 local h=o:FindFirstChildOfClass("Humanoid")
 local hp=cfg.health and h and (k=="enemy" or k=="boss" or k=="ally" or k=="player") and (" | HP "..math.floor(h.Health)) or ""
 local fuel=k=="truck" and fuelReading(o)
 local labels={corpse="Corpo / combustível",fuel="Combustível",ammo="Munição",weapons="Arma",medical="Cura",scrap="Material",misc="Item",valuables="Valioso",bonds="Bond",truck="Trem"}
 local label=labels[k] or o.Name
 local display=o:GetAttribute("DisplayName") or o:GetAttribute("ItemName") or itemLabels[o]
 if k~="corpse" and type(display)=="string" and display~="" and display:lower()~="loot" then label=display
 elseif k=="enemy" and has(o.Name,{"zombie","zumbi"}) then label="Zumbi"
 elseif k=="enemy" and has(o.Name,{"werewolf"}) then label="Lobisomem"
 elseif k=="enemy" and has(o.Name,{"vampire"}) then label="Vampiro"
 elseif k=="enemy" and has(o.Name,{"outlaw","bandit"}) then label="Bandido"
 elseif itemCategories[k] and k~="corpse" and o.Name:lower()~="loot" then label=o.Name end
 m.t.Text=label.." ["..math.floor(d).."]"..hp..(fuel and (" | "..fuel.."%") or "")
end
local targets={}
local frameTime=0
local staminaState="OFF"
local vehicleState="OFF"
local activeSeat,savedMaxSpeed
local lastCollect=0
local collectState="OFF"
local bagUsed,bagCap=nil,nil
local lastMagnet=0
local pendingPrompt=nil
local function refresh()
 if os.clock()-lastPromptScan>1 then
  lastPromptScan=os.clock()
  for p,signature in pairs(knownPrompts) do
   if not p.Parent then knownPrompts[p]=nil
   elseif signature~=p.ActionText.."\n"..p.ObjectText then consider(p) end
  end
 end
 local cam=Workspace.CurrentCamera;if not cam then return end
 local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
 local origin=root and root.Position or cam.CFrame.Position
 local shown,found={},{}
 local nearEnemy=math.huge;local fuel=nil
 targets={}
 for o,k in pairs(candidates) do
  if not o:IsDescendantOf(Workspace) then candidates[o]=nil;clearMark(o) else
   local t=kind(o,k)
   local p=t and anchor(o)
   if p and p:IsA("BasePart") then
    local d=(p.Position-origin).Magnitude
    if (t=="enemy" or t=="boss" or (t=="unknown" and cfg.unknown)) and d<=cfg.range then table.insert(targets,o);nearEnemy=math.min(nearEnemy,d) end
    if t=="truck" and d<40 then fuel=fuelReading(o) or fuel end
    if d<=cfg.range and visibleKind(t) then table.insert(found,{o=o,p=p,k=t,d=d}) end
   end
  end
 end
 table.sort(found,function(a,b) return a.d<b.d end)
 local shownCount=0;local count={actors=0,items=0,places=0}
 for _,v in ipairs(found) do
  local group=itemCategories[v.k] and "items" or ((v.k=="truck" or v.k=="place") and "places" or "actors")
  local cap=group=="items" and 15 or (group=="actors" and 12 or 4)
  if count[group]<cap then shown[v.o]=true;mark(v.o,v.p,v.k,v.d);count[group]=count[group]+1;shownCount=shownCount+1 end
 end
 for o in pairs(marks) do if not shown[o] then clearMark(o) end end
 status.Text="Alvos: "..#targets.." | ESP: "..shownCount..(bagCap and (" | Mochila: "..bagUsed.."/"..bagCap) or "")
 if cfg.collect or cfg.bag or cfg.sell or cfg.magnet then status.Text=status.Text.." | "..collectState elseif cfg.stamina then status.Text=status.Text.." | Stamina: "..staminaState end
 if cfg.alert and nearEnemy<35 then status.Text="PERIGO: inimigo a "..math.floor(nearEnemy).." studs";status.TextColor3=colors.enemy
 elseif cfg.truck and fuel and fuel<20 then status.Text="COMBUSTÍVEL BAIXO: "..fuel.."%";status.TextColor3=colors.fuel
 elseif cfg.vehicleSpeed then status.Text=status.Text.." | Veículo: "..vehicleState;status.TextColor3=white
 else status.TextColor3=white end
end
local function restoreSeat()
 if activeSeat and activeSeat.Parent and savedMaxSpeed then pcall(function() activeSeat.MaxSpeed=savedMaxSpeed end) end
 activeSeat=nil;savedMaxSpeed=nil
end
local function updateExperimental()
 local h=humanoid()
 local char=me.Character
 local seat=h and h.SeatPart
 if cfg.vehicleSpeed and seat and seat:IsA("VehicleSeat") then
  if activeSeat~=seat then restoreSeat();activeSeat=seat;savedMaxSpeed=seat.MaxSpeed end
  pcall(function() seat.MaxSpeed=cfg.vehicleMax end);vehicleState="assento"
 else restoreSeat();vehicleState=cfg.vehicleSpeed and "sem assento" or "OFF" end
 staminaState=cfg.stamina and "n/d" or "OFF"
 if cfg.stamina and char then
  local scopes={char,me}
  if h then table.insert(scopes,h) end
  for _,o in ipairs(scopes) do
   local max=numeric(o,{"MaxStamina","StaminaMax","MaximumStamina"})
   if max and max>0 then
    for _,n in ipairs({"Stamina","CurrentStamina"}) do
     if type(o:GetAttribute(n))=="number" then
      pcall(function() o:SetAttribute(n,max) end);staminaState="local"
     end
     local v=o:FindFirstChild(n)
     if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then
      pcall(function() v.Value=max end);staminaState="local"
     end
    end
   end
  end
 end
 bagUsed=numeric(me,{"BackpackCount","BagCount","SackCount","InventoryCount"}) or (char and numeric(char,{"BackpackCount","BagCount","SackCount","InventoryCount"}))
 bagCap=numeric(me,{"BackpackCapacity","BagCapacity","SackCapacity","MaxBackpackSlots"}) or (char and numeric(char,{"BackpackCapacity","BagCapacity","SackCapacity","MaxBackpackSlots"}))
 if not bagUsed or not bagCap then bagUsed=nil;bagCap=nil end
 collectState=(cfg.collect or cfg.bag or cfg.sell or cfg.magnet) and "buscando" or "OFF"
 if (cfg.collect or cfg.bag or cfg.sell) and char and not seat and not pendingPrompt and os.clock()-lastCollect>1 then
  local root=char:FindFirstChild("HumanoidRootPart")
  local best,dist=nil,cfg.collectRange
  if root then
   for prompt,data in pairs(prompts) do
    local item,act=data.item,actionType(prompt)
    if not prompt.Parent or not item.Parent then prompts[prompt]=nil
    elseif prompt.Enabled and act and
      ((act=="collect" and cfg.collect and itemCategories[kind(item,candidates[item] or "misc")] and cfg[kind(item,candidates[item] or "misc")]) or
       (act=="bag" and cfg.bag and (not bagCap or bagUsed<bagCap) and itemCategories[kind(item,candidates[item] or "misc")] and cfg[kind(item,candidates[item] or "misc")]) or
       (act=="sell" and cfg.sell)) then
     local p=prompt.Parent
     if p:IsA("Attachment") then p=p.Parent end
     if p and p:IsA("BasePart") then
      local d=(p.Position-root.Position).Magnitude
      if d<=prompt.MaxActivationDistance and d<dist then
       local params=RaycastParams.new()
       params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char}
       local hit=prompt.RequiresLineOfSight and Workspace:Raycast(root.Position,p.Position-root.Position,params)
       if not hit or hit.Instance==p or hit.Instance==item or hit.Instance:IsDescendantOf(item) then best=prompt;dist=d end
      end
     end
    end
   end
  end
  if best then
   lastCollect=os.clock();pendingPrompt=best;collectState="interagindo"
   pcall(function() best:InputHoldBegin() end)
   task.delay(math.clamp(best.HoldDuration+.1,.1,5),function()
    if pendingPrompt==best then pcall(function() best:InputHoldEnd() end);pendingPrompt=nil end
   end)
  elseif cfg.bag and bagCap and bagUsed>=bagCap then collectState="mochila cheia" end
 end
 if not (cfg.collect or cfg.bag or cfg.sell) and pendingPrompt then pcall(function() pendingPrompt:InputHoldEnd() end);pendingPrompt=nil end
 if cfg.magnet and char and not seat and os.clock()-lastMagnet>1 then
  lastMagnet=os.clock()
  local root=char:FindFirstChild("HumanoidRootPart")
  local best,dist=nil,cfg.magnetRange
  if root and (not bagCap or bagUsed<bagCap) then
   for item,_ in pairs(candidates) do
    local pr=itemPrompts[item]
    if item.Parent and ((pr and pr.Parent and pr.Enabled and actionType(pr)~="sell") or runtimeLoot(item)) then
     local k=kind(item,candidates[item] or "misc")
     local p=k and itemCategories[k] and cfg[k] and anchor(item)
     if p and p:IsA("BasePart") and not p.Anchored and not p:IsDescendantOf(char) then
      local d=(p.Position-root.Position).Magnitude
      if d>4 and d<dist then
       local rr=RaycastParams.new();rr.FilterType=Enum.RaycastFilterType.Exclude;rr.FilterDescendantsInstances={char,item}
       if not Workspace:Raycast(p.Position,root.Position-p.Position,rr) then best=p;dist=d end
      end
     end
    end
   end
   if best then
    local delta=root.Position-best.Position
    local flat=Vector3.new(delta.X,0,delta.Z)
    if flat.Magnitude>1 then
     pcall(function() best.AssemblyLinearVelocity=flat.Unit*math.min(18,flat.Magnitude*2)+Vector3.new(0,1,0) end)
     collectState="puxando local"
    end
   end
  end
 end
end
connect(Run.Heartbeat,function(dt)
 if cfg.speedOn then
  local h=humanoid()
  if h then
   if savedHum~=h then restoreSpeed();savedHum=h;originalSpeed=h.WalkSpeed end
   if h.WalkSpeed~=cfg.speed then h.WalkSpeed=cfg.speed end
  end
 else restoreSpeed() end
 local h=humanoid()
 local char=me.Character
 if cfg.speedPhysics and h and char and not h.SeatPart and h.Health>0 then
  local root=char:FindFirstChild("HumanoidRootPart")
  local dir=h.MoveDirection
  if root and dir.Magnitude>.05 and not root.Anchored then
   local flat=Vector3.new(dir.X,0,dir.Z)
   local v=root.AssemblyLinearVelocity
   if flat.Magnitude>.05 then
    local wish=flat.Unit*cfg.speed
    local rr=RaycastParams.new();rr.FilterType=Enum.RaycastFilterType.Exclude;rr.FilterDescendantsInstances={char}
    if not Workspace:Raycast(root.Position,wish.Unit*3,rr) then
     pcall(function() root.AssemblyLinearVelocity=Vector3.new(wish.X,v.Y,wish.Z) end)
    end
   end
  end
 end
 if cfg.vehiclePhysics and h and h.SeatPart and h.SeatPart:IsA("VehicleSeat") then
  local seat=h.SeatPart
  local throttle=seat.ThrottleFloat
  if throttle>.1 and not seat.Anchored then
   local v=seat.AssemblyLinearVelocity
   local flat=Vector3.new(v.X,0,v.Z)
   if flat.Magnitude>4 and flat.Magnitude<cfg.vehicleMax then
    local nextSpeed=math.min(cfg.vehicleMax,flat.Magnitude+math.min(dt,.05)*12)
    pcall(function() seat.AssemblyLinearVelocity=flat.Unit*nextSpeed+Vector3.new(0,v.Y,0) end)
   end
  end
 end
 if cfg.day then
  if not savedLighting then savedLighting={};for _,k in ipairs(lightKeys) do savedLighting[k]=Lighting[k] end end
  Lighting.ClockTime=12;Lighting.Brightness=2;Lighting.Ambient=Color3.fromRGB(160,160,160);Lighting.OutdoorAmbient=Color3.fromRGB(170,170,170);Lighting.FogEnd=100000
 else restoreDay() end
 frameTime=frameTime+dt
 if frameTime>.35 then frameTime=0;updateExperimental();refresh();fit() end
end)
local BIND="DoublexDeadRailsAim"
Run:BindToRenderStep(BIND,Enum.RenderPriority.Camera.Value+1,function(dt)
 local cam=Workspace.CurrentCamera
 ring.Visible=cfg.ring;ring.Size=UDim2.fromOffset(cfg.fov*2,cfg.fov*2)
 if not cfg.aim or not cam or UIS:GetFocusedTextBox() then return end
 local center=cam.ViewportSize/2
 local nearest,best=cfg.fov,nil
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances=me.Character and {me.Character} or {};rp.IgnoreWater=true
 for _,o in ipairs(targets) do
  local h=o:FindFirstChildOfClass("Humanoid")
  local p=(cfg.head and o:FindFirstChild("Head")) or anchor(o)
  local k=kind(o,candidates[o] or "actor")
  if (k=="enemy" or k=="boss" or (k=="unknown" and cfg.unknown)) and (not h or h.Health>0) and p and p:IsA("BasePart") and o:IsDescendantOf(Workspace) then
   local v,on=cam:WorldToViewportPoint(p.Position)
   if on and v.Z>0 then
    local d=(Vector2.new(v.X,v.Y)-center).Magnitude
    if d<nearest then
     local hit=cfg.wall and Workspace:Raycast(cam.CFrame.Position,p.Position-cam.CFrame.Position,rp)
     if not hit or hit.Instance:IsDescendantOf(o) then nearest=d;best=p end
    end
   end
  end
 end
 if best then
  local cf=cam.CFrame
  local alpha=1-(1-cfg.smooth)^math.max(dt*60,0.1)
  cam.CFrame=cf:Lerp(CFrame.lookAt(cf.Position,best.Position),alpha)
 end
end)
local function shutdown()
 if not live then return end;live=false
 Run:UnbindFromRenderStep(BIND)
 for _,c in ipairs(links) do c:Disconnect() end
 restoreSpeed();restoreDay();restoreSeat()
 if pendingPrompt then pcall(function() pendingPrompt:InputHoldEnd() end);pendingPrompt=nil end
 for o in pairs(marks) do clearMark(o) end
 gui:Destroy();env.DoublexDeadRailsStop=nil
end
env.DoublexDeadRailsStop=shutdown
connect(close.Activated,shutdown)
