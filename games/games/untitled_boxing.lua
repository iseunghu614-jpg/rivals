--!nonstrict
print("[egen] boxing KR")
local Players=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local LP=Players.LocalPlayer

local Glass=loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()
local Window=Glass.new({
	Title="egen hub · 무제 복싱",
	KeyCode=Enum.KeyCode.LeftAlt,
	Width=640, Height=420,
})

local enabled=false
local lastPerfect
local con
local function getState()
	local states=workspace:FindFirstChild("States")
	return states and states:FindFirstChild(LP.Name)
end
local function dodge()
	if not enabled then return end
	local character=LP.Character
	if not character then return end
	local perfect=character:GetAttribute("Perfect")
	if perfect==nil or perfect==lastPerfect then return end
	local direction=character:GetAttribute("NeededDirection")
	if direction~="Left" and direction~="Right" and direction~="Backward" and direction~="Forward" then return end
	local state=getState(); if not state then return end
	local occupied=state:FindFirstChild("Occupied"); if not occupied then return end
	local locked=occupied:FindFirstChild("LockedOn")
	local dashing=occupied:FindFirstChild("Dashing")
	if not locked or not locked.Value then return end
	if dashing and dashing.Value then return end
	local enemy=locked.Value; if not enemy then return end
	local root=character:FindFirstChild("HumanoidRootPart")
	local eroot=enemy:FindFirstChild("HumanoidRootPart")
	if root and eroot and (root.Position-eroot.Position).Magnitude>14 then return end
	local events=game:GetService("ReplicatedStorage"):FindFirstChild("Events")
	local dash=events and events:FindFirstChild("ForceDash")
	if not dash then return end
	lastPerfect=perfect
	pcall(function() dash:Fire({Direction=direction}) end)
end
local function setDodge(on)
	enabled=on==true
	if con then con:Disconnect() con=nil end
	if not enabled then return end
	con=RS.Heartbeat:Connect(function() if LP.Character then dodge() end end)
end
LP.CharacterAdded:Connect(function() lastPerfect=nil end)

local function confirmClose()
	local sg=Instance.new("ScreenGui")
	sg.Name="EgenCloseAsk"; sg.DisplayOrder=100000
	pcall(function() if gethui then sg.Parent=gethui() else sg.Parent=game:GetService("CoreGui") end end)
	if not sg.Parent then sg.Parent=LP.PlayerGui end
	local dim=Instance.new("Frame"); dim.Size=UDim2.fromScale(1,1); dim.BackgroundColor3=Color3.new(0,0,0); dim.BackgroundTransparency=0.45; dim.Parent=sg
	local box=Instance.new("Frame"); box.AnchorPoint=Vector2.new(0.5,0.5); box.Position=UDim2.fromScale(0.5,0.5); box.Size=UDim2.fromOffset(320,140); box.BackgroundColor3=Color3.fromRGB(20,24,32); box.Parent=dim
	Instance.new("UICorner",box).CornerRadius=UDim.new(0,12)
	local t=Instance.new("TextLabel"); t.Size=UDim2.new(1,-20,0,50); t.Position=UDim2.fromOffset(10,16); t.BackgroundTransparency=1; t.Text="egen hub를 끌까요?"; t.Font=Enum.Font.GothamBold; t.TextSize=16; t.TextColor3=Color3.fromRGB(240,240,250); t.Parent=box
	local yes=Instance.new("TextButton"); yes.Size=UDim2.fromOffset(120,36); yes.Position=UDim2.fromOffset(24,86); yes.BackgroundColor3=Color3.fromRGB(200,70,70); yes.Text="끄기"; yes.Font=Enum.Font.GothamBold; yes.TextColor3=Color3.new(1,1,1); yes.Parent=box
	Instance.new("UICorner",yes).CornerRadius=UDim.new(0,8)
	local no=Instance.new("TextButton"); no.Size=UDim2.fromOffset(120,36); no.Position=UDim2.fromOffset(176,86); no.BackgroundColor3=Color3.fromRGB(50,56,70); no.Text="취소"; no.Font=Enum.Font.GothamBold; no.TextColor3=Color3.new(1,1,1); no.Parent=box
	Instance.new("UICorner",no).CornerRadius=UDim.new(0,8)
	yes.MouseButton1Click:Connect(function() setDodge(false); pcall(function() if Window.Destroy then Window:Destroy() end end); sg:Destroy() end)
	no.MouseButton1Click:Connect(function() sg:Destroy() end)
end

local Tab=Window:Tab("메인","Home","메뉴")
Tab:Section("전투")
Tab:Toggle({ Title="자동 회피", Default=false, Callback=function(v) setDodge(v) end })
Tab:Button({ Title="허브 종료 (확인)", Callback=confirmClose })
UIS.InputBegan:Connect(function(i,gp) if not gp and i.KeyCode==Enum.KeyCode.Delete then confirmClose() end end)
print("[egen] boxing KR ready")
