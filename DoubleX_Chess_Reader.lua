-- DoubleX Chess Reader - study board (standalone; does not read or control RoChess)
-- Load with:
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/Davi3212/Nossa-GUI/main/DoubleX_Chess_Reader.lua"))()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("DoubleXChessReader")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DoubleXChessReader"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local main = make("Frame", {
    Name="Main", Size=UDim2.fromOffset(390, 500), Position=UDim2.new(0.5,-195,0.5,-250),
    BackgroundColor3=Color3.fromRGB(25,29,39), BorderSizePixel=0
}, gui)
make("UICorner",{CornerRadius=UDim.new(0,12)},main)
make("UIStroke",{Color=Color3.fromRGB(75,105,150),Thickness=1.5},main)

local top = make("Frame",{Size=UDim2.new(1,0,0,42),BackgroundColor3=Color3.fromRGB(38,48,67),BorderSizePixel=0},main)
make("UICorner",{CornerRadius=UDim.new(0,12)},top)
make("TextLabel",{Size=UDim2.new(1,-48,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Text="DOUBLEX  •  CHESS READER",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},top)
local close = make("TextButton",{Size=UDim2.fromOffset(36,30),Position=UDim2.new(1,-40,0,6),Text="×",TextSize=24,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(150,55,60),BorderSizePixel=0},top)
make("UICorner",{CornerRadius=UDim.new(0,7)},close)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=main.Position
        input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local d=input.Position-dragStart
        main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)

local symbols={K="♔",Q="♕",R="♖",B="♗",N="♘",P="♙",k="♚",q="♛",r="♜",b="♝",n="♞",p="♟"}
local initial={
 {"r","n","b","q","k","b","n","r"},
 {"p","p","p","p","p","p","p","p"},
 {".",".",".",".",".",".",".","."},
 {".",".",".",".",".",".",".","."},
 {".",".",".",".",".",".",".","."},
 {".",".",".",".",".",".",".","."},
 {"P","P","P","P","P","P","P","P"},
 {"R","N","B","Q","K","B","N","R"}
}
local board, selected, history = {}, nil, {}
local whiteTurn=true
for r=1,8 do board[r]={}; for c=1,8 do board[r][c]=initial[r][c] end end

local boardFrame=make("Frame",{Size=UDim2.fromOffset(352,352),Position=UDim2.fromOffset(19,55),BackgroundColor3=Color3.fromRGB(20,20,20),BorderSizePixel=0},main)
local cells={}
local function isWhite(p) return p~="." and p==string.upper(p) end
local function inside(r,c) return r>=1 and r<=8 and c>=1 and c<=8 end
local function pseudo(r,c,tr,tc)
    local p=board[r][c]; if p=="." or not inside(tr,tc) then return false end
    local target=board[tr][tc]; if target~="." and isWhite(target)==isWhite(p) then return false end
    local dr,dc=tr-r,tc-c; local kind=string.lower(p)
    if kind=="p" then
        local dir=isWhite(p) and -1 or 1
        if dc==0 and target=="." and dr==dir then return true end
        if dc==0 and target=="." and dr==2*dir and r==(isWhite(p) and 7 or 2) and board[r+dir][c]=="." then return true end
        if math.abs(dc)==1 and dr==dir and target~="." then return true end
        return false
    elseif kind=="n" then return (math.abs(dr)==2 and math.abs(dc)==1) or (math.abs(dr)==1 and math.abs(dc)==2)
    elseif kind=="k" then return math.max(math.abs(dr),math.abs(dc))==1
    end
    local diagonal=math.abs(dr)==math.abs(dc)
    local straight=(dr==0 or dc==0)
    if kind=="b" and not diagonal then return false end
    if kind=="r" and not straight then return false end
    if kind=="q" and not (diagonal or straight) then return false end
    local sr=dr==0 and 0 or (dr>0 and 1 or -1)
    local sc=dc==0 and 0 or (dc>0 and 1 or -1)
    local rr,cc=r+sr,c+sc
    while rr~=tr or cc~=tc do if board[rr][cc]~="." then return false end; rr=rr+sr; cc=cc+sc end
    return true
end
local status
local function render()
    for r=1,8 do for c=1,8 do
        local b=cells[r][c]; local p=board[r][c]
        b.Text=p=="." and "" or symbols[p]
        b.TextColor3=(p~="." and isWhite(p)) and Color3.fromRGB(255,255,245) or Color3.fromRGB(20,22,28)
        b.BackgroundColor3=((r+c)%2==0) and Color3.fromRGB(224,231,239) or Color3.fromRGB(83,119,151)
        if selected and selected[1]==r and selected[2]==c then b.BackgroundColor3=Color3.fromRGB(224,190,72) end
        if selected and pseudo(selected[1],selected[2],r,c) then b.BackgroundColor3=Color3.fromRGB(102,166,112) end
    end end
    status.Text=(whiteTurn and "Brancas" or "Pretas").." jogam  •  "..#history.." lance(s)"
end
for r=1,8 do for c=1,8 do
    local btn=make("TextButton",{Size=UDim2.new(0,44,0,44),Position=UDim2.fromOffset((c-1)*44,(r-1)*44),Text="",TextSize=32,Font=Enum.Font.Gotham,BorderSizePixel=0,AutoButtonColor=false},boardFrame)
    cells[r][c]=btn
    btn.MouseButton1Click:Connect(function()
        local p=board[r][c]
        if selected then
            local sr,sc=selected[1],selected[2]
            if pseudo(sr,sc,r,c) and isWhite(board[sr][sc])==whiteTurn then
                table.insert(history,{from={sr,sc},to={r,c},piece=board[sr][sc],captured=board[r][c],turn=whiteTurn})
                board[r][c]=board[sr][sc]; board[sr][sc]="."
                if string.lower(board[r][c])=="p" and (r==1 or r==8) then board[r][c]=isWhite(board[r][c]) and "Q" or "q" end
                whiteTurn=not whiteTurn; selected=nil
            elseif p~="." and isWhite(p)==whiteTurn then selected={r,c} else selected=nil end
        elseif p~="." and isWhite(p)==whiteTurn then selected={r,c} end
        render()
    end)
end end

status=make("TextLabel",{Size=UDim2.new(1,-24,0,24),Position=UDim2.fromOffset(12,414),BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,240,248),Font=Enum.Font.GothamBold,TextSize=13,Text="Brancas jogam"},main)
local function actionButton(label,x,callback)
    local b=make("TextButton",{Size=UDim2.fromOffset(108,34),Position=UDim2.fromOffset(x,444),Text=label,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(55,78,111),Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},main)
    make("UICorner",{CornerRadius=UDim.new(0,7)},b); b.MouseButton1Click:Connect(callback)
end
actionButton("VOLTAR",12,function()
    local last=table.remove(history); if last then board[last.from[1]][last.from[2]]=last.piece; board[last.to[1]][last.to[2]]=last.captured; whiteTurn=last.turn; selected=nil; render() end
end)
actionButton("REINICIAR",132,function()
    history={}; selected=nil; whiteTurn=true
    for r=1,8 do for c=1,8 do board[r][c]=initial[r][c] end end
    render()
end)
actionButton("FECHAR",252,function() gui:Destroy() end)
local note=make("TextLabel",{Size=UDim2.new(1,-24,0,16),Position=UDim2.fromOffset(12,482),BackgroundTransparency=1,Text="Tabuleiro de estudo independente • não lê partidas ao vivo",TextColor3=Color3.fromRGB(170,183,201),Font=Enum.Font.Gotham,TextSize=9},main)
render()
