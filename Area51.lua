-- Doublex | Road to Area 51 v1.0
-- Client-side features. No remotes, auto-fire, or stamina edits.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local me = Players.LocalPlayer
if not me then return end
local env = (getgenv and getgenv()) or _G
if type(env.DoublexArea51Stop) == "function" then pcall(env.DoublexArea51Stop) end
local live = true
local links, marks, candidates = {}, {}, {}
local cfg = {speedOn=false,speed=24,aim=false,fov=120,smooth=0.18,wall=true,head=true,enemy=false,items=false,players=false,day=false,ring=false,range=250}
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
local gui=make("ScreenGui",{Name="DoublexArea51",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=100},me:WaitForChild("PlayerGui"))
local pane=make("Frame",{Size=UDim2.fromOffset(300,294),Position=UDim2.new(0.05,0,0.24,0),BackgroundColor3=bg,BorderSizePixel=0},gui);corner(pane,12)
local scale=make("UIScale",{Scale=1},pane)
local function fit()
 local c=Workspace.CurrentCamera
 if c then scale.Scale=math.clamp(math.min(c.ViewportSize.X/550,c.ViewportSize.Y/370),0.65,1) end
end
fit()
local top=make("TextLabel",{Size=UDim2.new(1,-82,0,36),BackgroundTransparency=1,Text="  DOUBLEX | ÁREA 51",TextColor3=white,Font=Enum.Font.GothamBold,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left,Active=true},pane)
local function button(parent,text,size,pos)
 local b=make("TextButton",{Size=size,Position=pos or UDim2.new(),Text=text,TextColor3=white,BackgroundColor3=gray,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=true,BorderSizePixel=0},parent);corner(b);return b
end
local mini=button(pane,"−",UDim2.fromOffset(32,28),UDim2.new(1,-70,0,4))
local close=button(pane,"X",UDim2.fromOffset(32,28),UDim2.new(1,-34,0,4))
close.BackgroundColor3=Color3.fromRGB(143,55,72)
local orb=button(gui,"DX",UDim2.fromOffset(48,48),UDim2.new(0,12,0.5,-24)); orb.Visible=false;orb.BackgroundColor3=purple;corner(orb,24)
local tabbar=make("Frame",{Size=UDim2.new(1,-12,0,30),Position=UDim2.fromOffset(6,39),BackgroundTransparency=1},pane)
make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},tabbar)
local pages, tabs={},{}
for _,name in ipairs({"Movimento","Mira","ESP","Visual"}) do
 local b=button(tabbar,name,UDim2.new(0.25,-3,1,0))
 local p=make("ScrollingFrame",{Size=UDim2.new(1,-12,1,-104),Position=UDim2.fromOffset(6,75),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},pane)
 make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},p)
 pages[name]=p;tabs[name]=b
 connect(b.Activated,function() for n,v in pairs(pages) do v.Visible=n==name;tabs[n].BackgroundColor3=n==name and purple or gray end end)
end
pages.Movimento.Visible=true;tabs.Movimento.BackgroundColor3=purple
local status=make("TextLabel",{Size=UDim2.new(1,-12,0,23),Position=UDim2.new(0,6,1,-25),BackgroundTransparency=1,TextColor3=Color3.fromRGB(192,180,220),TextSize=10,Font=Enum.Font.Gotham,Text="V1 | Apenas recursos locais"},pane)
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
toggle("Movimento","Velocidade","speedOn");number("Movimento","Velocidade desejada","speed",8,80)
toggle("Mira","Mira assistida (NPC)","aim");toggle("Mira","Mirar na cabeça","head");toggle("Mira","Verificar paredes","wall");toggle("Mira","Mostrar círculo FOV","ring");number("Mira","FOV (pixels)","fov",30,400);number("Mira","Suavização (0.05 a 1)","smooth",0.05,1)
toggle("ESP","Monstros / NPCs","enemy");toggle("ESP","Itens no chão","items");toggle("ESP","Jogadores","players");number("ESP","Distância máxima","range",30,700)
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
local words={"ammo","munic","bullet","medkit","bandage","food","water","fuel","gascan","gun","pistol","rifle","shotgun","loot","scrap","coin","money","cash","weapon","battery","itemdrop","pickup","canister","gasoline","curativo","combust","dinheiro","comida"}
local function lootName(n)
 n=n:lower()
 for _,w in ipairs(words) do if n:find(w,1,true) then return true end end
 return false
end
local function consider(o)
 if not live then return end
 if o:IsA("Humanoid") then o=o.Parent;if not o then return end end
 if actor(o) then candidates[o]="actor";return end
 if o:IsA("ProximityPrompt") then
  local p=o.Parent;if p and p:IsA("Attachment") then p=p.Parent end
  if p then
   local m=p:FindFirstAncestorOfClass("Model")
   if lootName(o.ActionText.." "..o.ObjectText.." "..p.Name.." "..(m and m.Name or "")) or o.ActionText:lower():find("pick",1,true) or o.ActionText:lower():find("colet",1,true) or o.ActionText:lower():find("pegar",1,true) then candidates[(m and not actor(m)) and m or p]="item" end
  end
  return
 end
 if o:IsA("Tool") or ((o:IsA("Model") or o:IsA("BasePart")) and lootName(o.Name)) then candidates[o]="item" end
end
connect(Workspace.DescendantAdded,consider)
local function clearMark(o)
 local m=marks[o];if m then m.h:Destroy();m.b:Destroy();marks[o]=nil end
end
connect(Workspace.DescendantRemoving,function(o) if candidates[o] then candidates[o]=nil;clearMark(o) end end)
task.spawn(function()
 local all=Workspace:GetDescendants()
 for i,o in ipairs(all) do if not live then return end;consider(o);if i%500==0 then task.wait() end end
end)
local function kind(o,k)
 if k=="actor" then
  local h=o:FindFirstChildOfClass("Humanoid")
  if not h or h.Health<=0 or o==me.Character then return end
  return Players:GetPlayerFromCharacter(o) and "player" or "enemy"
 end
 local ancestor=o:FindFirstAncestorOfClass("Model")
 while ancestor do if actor(ancestor) then return end;ancestor=ancestor:FindFirstAncestorOfClass("Model") end
 if actor(o) or (o:IsA("BasePart") and o:FindFirstAncestorOfClass("Tool")) then return end
 return "item"
end
local colors={enemy=Color3.fromRGB(255,82,82),item=Color3.fromRGB(255,217,74),player=Color3.fromRGB(87,205,255)}
local function mark(o,p,k,d)
 local m=marks[o];local c=colors[k]
 if not m then
  local h=make("Highlight",{Adornee=o,FillTransparency=.8,OutlineTransparency=.1,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillColor=c,OutlineColor=c},Workspace)
  local b=make("BillboardGui",{Adornee=p,Size=UDim2.fromOffset(170,32),StudsOffset=Vector3.new(0,2,0),AlwaysOnTop=true,MaxDistance=750},gui)
  local t=make("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextColor3=c,TextStrokeTransparency=.2,TextSize=12,Font=Enum.Font.GothamBold},b)
  m={h=h,b=b,t=t};marks[o]=m
 end
 m.b.Adornee=p;m.h.FillColor=c;m.h.OutlineColor=c;m.t.TextColor3=c
 m.t.Text=o.Name.." ["..math.floor(d).."]"
end
local targets={}
local frameTime=0
local function refresh()
 local cam=Workspace.CurrentCamera;if not cam then return end
 local origin=cam.CFrame.Position
 local shown,found={},{}
 targets={}
 for o,k in pairs(candidates) do
  if not o:IsDescendantOf(Workspace) then candidates[o]=nil;clearMark(o) else
   local t=kind(o,k)
   local p=t and anchor(o)
   if p and p:IsA("BasePart") then
    local d=(p.Position-origin).Magnitude
    if t=="enemy" and d<=cfg.range then table.insert(targets,o) end
    if d<=cfg.range and ((t=="enemy" and cfg.enemy) or (t=="player" and cfg.players) or (t=="item" and cfg.items)) then table.insert(found,{o=o,p=p,k=t,d=d}) end
   end
  end
 end
 table.sort(found,function(a,b) return a.d<b.d end)
 for i=1,math.min(28,#found) do local v=found[i];shown[v.o]=true;mark(v.o,v.p,v.k,v.d) end
 for o in pairs(marks) do if not shown[o] then clearMark(o) end end
 status.Text="NPCs próximos: "..#targets.." | Marcações: "..math.min(28,#found)
end
connect(Run.Heartbeat,function(dt)
 if cfg.speedOn then
  local h=humanoid()
  if h then
   if savedHum~=h then restoreSpeed();savedHum=h;originalSpeed=h.WalkSpeed end
   if h.WalkSpeed~=cfg.speed then h.WalkSpeed=cfg.speed end
  end
 else restoreSpeed() end
 if cfg.day then
  if not savedLighting then savedLighting={};for _,k in ipairs(lightKeys) do savedLighting[k]=Lighting[k] end end
  Lighting.ClockTime=12;Lighting.Brightness=2;Lighting.Ambient=Color3.fromRGB(160,160,160);Lighting.OutdoorAmbient=Color3.fromRGB(170,170,170);Lighting.FogEnd=100000
 else restoreDay() end
 frameTime=frameTime+dt
 if frameTime>.35 then frameTime=0;refresh();fit() end
end)
local BIND="DoublexArea51Aim"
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
  if h and h.Health>0 and p and p:IsA("BasePart") then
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
 restoreSpeed();restoreDay()
 for o in pairs(marks) do clearMark(o) end
 gui:Destroy();env.DoublexArea51Stop=nil
end
env.DoublexArea51Stop=shutdown
connect(close.Activated,shutdown)
