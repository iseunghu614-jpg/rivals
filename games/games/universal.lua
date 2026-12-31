--!nonstrict
print("[egen] universal KR")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()
local Window = Glass.new({
	Title = "egen hub · 유니버셜",
	KeyCode = Enum.KeyCode.LeftAlt,
	Width = 740,
	Height = 520,
})

local S = {
	Esp=false, Aimbot=false, AimFov=120,
	Speed=false, SpeedVal=16, BaseSpeed=16,
	Jump=false, JumpVal=50, BaseJump=50,
	Fly=false, Noclip=false,
}
local function char() return LP.Character end
local function hrp() local c=char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=char() return c and c:FindFirstChildOfClass("Humanoid") end
local function captureBase()
	local h=hum()
	if h then
		if not S.Speed then S.BaseSpeed=h.WalkSpeed end
		if not S.Jump then S.BaseJump=h.JumpPower end
	end
end
pcall(captureBase)
LP.CharacterAdded:Connect(function() task.wait(0.3) pcall(captureBase) end)

local folder=Instance.new("Folder")
folder.Name="EgenESP"
pcall(function() if gethui then folder.Parent=gethui() end end)
if not folder.Parent then pcall(function() folder.Parent=game:GetService("CoreGui") end) end
if not folder.Parent then folder.Parent=LP:WaitForChild("PlayerGui") end
local HL={}
local function clearEsp()
	for p,h in pairs(HL) do pcall(function() h:Destroy() end) HL[p]=nil end
end
local function tickEsp()
	if not S.Esp then clearEsp() return end
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local h=HL[p]
			if not h or not h.Parent then
				h=Instance.new("Highlight")
				h.FillColor=Color3.fromRGB(80,160,255)
				h.OutlineColor=Color3.fromRGB(255,255,255)
				h.FillTransparency=0.55
				h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
				h.Parent=folder
				HL[p]=h
			end
			h.Adornee=p.Character
		end
	end
	for p,h in pairs(HL) do
		if not p.Parent or not p.Character or not S.Esp then
			pcall(function() h:Destroy() end) HL[p]=nil
		end
	end
end
local function closestInFov()
	local center=Cam.ViewportSize/2
	local best,bestD=nil,S.AimFov
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local head=p.Character:FindFirstChild("Head")
			local hu=p.Character:FindFirstChildOfClass("Humanoid")
			if head and hu and hu.Health>0 then
				local sp,on=Cam:WorldToViewportPoint(head.Position)
				if on and sp.Z>0 then
					local d=(Vector2.new(sp.X,sp.Y)-center).Magnitude
					if d<bestD then bestD,best=d,head end
				end
			end
		end
	end
	return best
end
local flyBV
local function stopFly()
	if flyBV then pcall(function() flyBV:Destroy() end) flyBV=nil end
	local h=hum(); if h then h.PlatformStand=false end
end
local function setFly(on)
	S.Fly=on==true; stopFly()
	if not S.Fly then return end
	local r=hrp(); if not r then return end
	local h=hum(); if h then h.PlatformStand=true end
	flyBV=Instance.new("BodyVelocity")
	flyBV.MaxForce=Vector3.new(1e5,1e5,1e5)
	flyBV.Velocity=Vector3.zero
	flyBV.Parent=r
end
local noclipConn
local function setNoclip(on)
	S.Noclip=on==true
	if noclipConn then noclipConn:Disconnect() noclipConn=nil end
	local c=char()
	if c and not S.Noclip then
		for _,part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then part.CanCollide=true end
		end
	end
	if not S.Noclip then return end
	noclipConn=RunService.Stepped:Connect(function()
		if not S.Noclip then return end
		local ch=char(); if not ch then return end
		for _,part in ipairs(ch:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide=false end
		end
	end)
end
local function setSpeed(on)
	S.Speed=on==true
	local h=hum(); if not h then return end
	h.WalkSpeed=S.Speed and S.SpeedVal or (S.BaseSpeed or 16)
end
local function setJump(on)
	S.Jump=on==true
	local h=hum(); if not h then return end
	pcall(function() h.UseJumpPower=true end)
	h.JumpPower=S.Jump and S.JumpVal or (S.BaseJump or 50)
end
RunService.RenderStepped:Connect(function()
	if S.Esp then tickEsp() end
	if S.Aimbot and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local t=closestInFov()
		if t then Cam.CFrame=CFrame.new(Cam.CFrame.Position,t.Position) end
	end
	local h=hum()
	if h and S.Speed then h.WalkSpeed=S.SpeedVal end
	if h and S.Jump then h.JumpPower=S.JumpVal end
end)
RunService.Heartbeat:Connect(function()
	if S.Fly and flyBV and flyBV.Parent then
		local dir=Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=Cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=Cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=Cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=Cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir+=Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir-=Vector3.yAxis end
		flyBV.Velocity=dir.Magnitude>0 and dir.Unit*60 or Vector3.zero
	end
end)

local function killAll()
	S.Esp=false; S.Aimbot=false
	setFly(false); setNoclip(false); setSpeed(false); setJump(false); clearEsp()
end
local function confirmClose()
	local ok=true
	pcall(function()
		if Window.Confirm then
			ok = Window:Confirm({ Title="종료", Content="egen hub를 끌까요?", Confirm="끄기", Cancel="취소" })
		end
	end)
	-- always close on X path: use modal fallback
	local sg=Instance.new("ScreenGui")
	sg.Name="EgenCloseAsk"
	sg.DisplayOrder=100000
	pcall(function() if gethui then sg.Parent=gethui() else sg.Parent=game:GetService("CoreGui") end end)
	if not sg.Parent then sg.Parent=LP.PlayerGui end
	local dim=Instance.new("Frame")
	dim.Size=UDim2.fromScale(1,1)
	dim.BackgroundColor3=Color3.new(0,0,0)
	dim.BackgroundTransparency=0.45
	dim.BorderSizePixel=0
	dim.Parent=sg
	local box=Instance.new("Frame")
	box.AnchorPoint=Vector2.new(0.5,0.5)
	box.Position=UDim2.fromScale(0.5,0.5)
	box.Size=UDim2.fromOffset(320,140)
	box.BackgroundColor3=Color3.fromRGB(20,24,32)
	box.Parent=dim
	Instance.new("UICorner",box).CornerRadius=UDim.new(0,12)
	local t=Instance.new("TextLabel")
	t.Size=UDim2.new(1,-20,0,50)
	t.Position=UDim2.fromOffset(10,16)
	t.BackgroundTransparency=1
	t.Text="egen hub를 끌까요?"
	t.Font=Enum.Font.GothamBold
	t.TextSize=16
	t.TextColor3=Color3.fromRGB(240,240,250)
	t.Parent=box
	local yes=Instance.new("TextButton")
	yes.Size=UDim2.fromOffset(120,36)
	yes.Position=UDim2.fromOffset(24,86)
	yes.BackgroundColor3=Color3.fromRGB(200,70,70)
	yes.Text="끄기"
	yes.Font=Enum.Font.GothamBold
	yes.TextSize=14
	yes.TextColor3=Color3.new(1,1,1)
	yes.Parent=box
	Instance.new("UICorner",yes).CornerRadius=UDim.new(0,8)
	local no=Instance.new("TextButton")
	no.Size=UDim2.fromOffset(120,36)
	no.Position=UDim2.fromOffset(176,86)
	no.BackgroundColor3=Color3.fromRGB(50,56,70)
	no.Text="취소"
	no.Font=Enum.Font.GothamBold
	no.TextSize=14
	no.TextColor3=Color3.new(1,1,1)
	no.Parent=box
	Instance.new("UICorner",no).CornerRadius=UDim.new(0,8)
	yes.MouseButton1Click:Connect(function()
		killAll()
		pcall(function() if Window.Destroy then Window:Destroy() elseif Window.Close then Window:Close() end end)
		sg:Destroy()
	end)
	no.MouseButton1Click:Connect(function() sg:Destroy() end)
end

-- Extra X overlay button
task.defer(function()
	task.wait(0.8)
	local host=nil
	pcall(function()
		if gethui then host=gethui() end
	end)
	if not host then pcall(function() host=game:GetService("CoreGui") end) end
	if not host then host=LP.PlayerGui end
	local btn=Instance.new("TextButton")
	btn.Name="EgenForceX"
	btn.Size=UDim2.fromOffset(28,28)
	btn.Position=UDim2.new(1,-40,0,12)
	btn.BackgroundColor3=Color3.fromRGB(180,60,60)
	btn.Text="X"
	btn.Font=Enum.Font.GothamBold
	btn.TextSize=14
	btn.TextColor3=Color3.new(1,1,1)
	btn.ZIndex=1000
	btn.Parent=host
	-- try parent to glass window if found
	for _,g in ipairs(host:GetDescendants()) do
		if g:IsA("TextLabel") and tostring(g.Text):find("egen hub") then
			local win=g.Parent
			if win and win:IsA("GuiObject") then
				btn.Parent=win
				btn.Position=UDim2.new(1,-36,0,8)
				break
			end
		end
	end
	Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)
	btn.MouseButton1Click:Connect(confirmClose)
end)

UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode==Enum.KeyCode.Delete then confirmClose() end
end)

local Tab=Window:Tab("전투", "Home", "메뉴")
Tab:Section("조준 / ESP")
Tab:Toggle({ Title="에임봇 (우클릭)", Default=false, Callback=function(v) S.Aimbot=v end })
Tab:Slider({ Title="에임 FOV", Min=20, Max=400, Default=120, Step=1, Callback=function(v) S.AimFov=v end })
Tab:Toggle({ Title="ESP", Default=false, Callback=function(v) S.Esp=v if not v then clearEsp() end end })

local Move=Window:Tab("이동", "Move", "메뉴")
Move:Section("이동")
Move:Toggle({ Title="속도 증가", Default=false, Callback=function(v) setSpeed(v) end })
Move:Slider({ Title="걷기 속도", Min=16, Max=200, Default=24, Step=1, Callback=function(v)
	S.SpeedVal=v; if S.Speed then local h=hum() if h then h.WalkSpeed=v end end
end })
Move:Toggle({ Title="점프력 증가", Default=false, Callback=function(v) setJump(v) end })
Move:Slider({ Title="점프력", Min=50, Max=200, Default=50, Step=1, Callback=function(v)
	S.JumpVal=v; if S.Jump then local h=hum() if h then h.JumpPower=v end end
end })
Move:Toggle({ Title="비행", Default=false, Callback=function(v) setFly(v) end })
Move:Toggle({ Title="노클립", Default=false, Callback=function(v) setNoclip(v) end })

local Misc=Window:Tab("기타", "Misc", "메뉴")
Misc:Section("제어")
Misc:Button({ Title="기능 전부 끄기", Callback=killAll })
Misc:Button({ Title="허브 종료 (확인)", Callback=confirmClose })

print("[egen] universal KR ready")
