--!nonstrict
print("[egen] universal KR")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()



local function egenAttachClose(Window, onKill)
	task.spawn(function()
		local UIS = game:GetService("UserInputService")
		local TS = game:GetService("TweenService")

		-- + shows, Delete asks close
		pcall(function()
			UIS.InputBegan:Connect(function(input, gp)
				if gp then return end
				if input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
					pcall(function()
						if Window.SetOpen then Window:SetOpen(true) end
					end)
				elseif input.KeyCode == Enum.KeyCode.Delete then
					-- fire same as X
					local host = (Window.Gui and Window.Gui.Parent) or (gethui and gethui()) or game:GetService("CoreGui")
					if host and host:FindFirstChild("EgenCloseAsk") then return end
					-- reuse by simulating click if button exists
					local btn = Window.Gui and Window.Gui:FindFirstChild("EgenCloseX", true)
					if btn then
						pcall(function() btn:Activate() end)
					end
				end
			end)
		end)

		local minBtn, rootFrm, gui
		for _ = 1, 40 do
			gui = Window and Window.Gui
			if not gui then
				pcall(function()
					local host = (gethui and gethui()) or game:GetService("CoreGui")
					for _, g in ipairs(host:GetChildren()) do
						if g:IsA("ScreenGui") then
							local m = g:FindFirstChild("Minimize", true)
							if m then gui = g break end
						end
					end
				end)
			end
			if gui then
				minBtn = gui:FindFirstChild("Minimize", true)
				rootFrm = Window.Root or gui:FindFirstChild("Root", true) or (minBtn and minBtn.Parent)
				if minBtn and rootFrm then break end
			end
			task.wait(0.1)
		end
		if not minBtn or not rootFrm then
			warn("[egen] minimize not found · fallback X top-right")
			gui = gui or Window.Gui
			if not gui then return end
			rootFrm = Window.Root or gui
			minBtn = nil
		end
		if rootFrm:FindFirstChild("EgenCloseX") then return end

		local accent = Color3.fromRGB(120, 190, 255)
		pcall(function()
			if Window._color then accent = Window._color end
		end)

		local x = Instance.new("TextButton")
		x.Name = "EgenCloseX"
		x.Size = UDim2.fromOffset(34, 34)
		x.AnchorPoint = Vector2.new(0.5, 0.5)
		if minBtn then
			x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset - 42, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
			x.ZIndex = (minBtn.ZIndex or 10) + 5
			minBtn:GetPropertyChangedSignal("Position"):Connect(function()
				x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset - 42, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
			end)
		else
			x.Position = UDim2.new(1, -80, 0, 38)
			x.ZIndex = 50
		end
		x.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		x.BackgroundTransparency = 0.86
		x.Text = ""
		x.AutoButtonColor = false
		x.Parent = rootFrm
		Instance.new("UICorner", x).CornerRadius = UDim.new(1, 0)

		local function arm(rot)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromOffset(14, 2)
			f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			f.BorderSizePixel = 0
			f.Rotation = rot
			f.Parent = x
			Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		end
		arm(45)
		arm(-45)

		local function ask()
			local host = (gui and gui.Parent) or (gethui and gethui()) or game:GetService("CoreGui")
			if host:FindFirstChild("EgenCloseAsk") then return end
			local sg = Instance.new("ScreenGui")
			sg.Name = "EgenCloseAsk"
			sg.DisplayOrder = 100000
			sg.ResetOnSpawn = false
			sg.Parent = host

			local dim = Instance.new("Frame")
			dim.Size = UDim2.fromScale(1, 1)
			dim.BackgroundColor3 = Color3.fromRGB(0, 2, 25)
			dim.BackgroundTransparency = 0.35
			dim.BorderSizePixel = 0
			dim.Parent = sg

			local card = Instance.new("Frame")
			card.AnchorPoint = Vector2.new(0.5, 0.5)
			card.Position = UDim2.fromScale(0.5, 0.5)
			card.Size = UDim2.fromOffset(0, 0)
			card.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
			card.BackgroundTransparency = 0.06
			card.BorderSizePixel = 0
			card.Parent = dim
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)
			local stroke = Instance.new("UIStroke", card)
			stroke.Color = accent
			stroke.Thickness = 1.2
			stroke.Transparency = 0.55

			local title = Instance.new("TextLabel")
			title.BackgroundTransparency = 1
			title.Position = UDim2.fromOffset(22, 22)
			title.Size = UDim2.new(1, -44, 0, 28)
			title.Font = Enum.Font.GothamBold
			title.TextSize = 18
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.TextColor3 = Color3.fromRGB(245, 248, 255)
			title.Text = "종료할까요?"
			title.Parent = card

			local desc = Instance.new("TextLabel")
			desc.BackgroundTransparency = 1
			desc.Position = UDim2.fromOffset(22, 54)
			desc.Size = UDim2.new(1, -44, 0, 40)
			desc.Font = Enum.Font.Gotham
			desc.TextSize = 13
			desc.TextXAlignment = Enum.TextXAlignment.Left
			desc.TextYAlignment = Enum.TextYAlignment.Top
			desc.TextWrapped = true
			desc.TextColor3 = Color3.fromRGB(180, 195, 220)
			desc.Text = "egen hub를 완전히 종료합니다. 숨기려면 − 버튼을 사용하세요."
			desc.Parent = card

			local yes = Instance.new("TextButton")
			yes.Size = UDim2.fromOffset(130, 40)
			yes.Position = UDim2.fromOffset(22, 112)
			yes.BackgroundColor3 = accent
			yes.BackgroundTransparency = 0.15
			yes.Text = "종료"
			yes.Font = Enum.Font.GothamBold
			yes.TextSize = 14
			yes.TextColor3 = Color3.fromRGB(10, 16, 28)
			yes.Parent = card
			Instance.new("UICorner", yes).CornerRadius = UDim.new(0, 12)

			local no = Instance.new("TextButton")
			no.Size = UDim2.fromOffset(130, 40)
			no.Position = UDim2.fromOffset(168, 112)
			no.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			no.BackgroundTransparency = 0.88
			no.Text = "취소"
			no.Font = Enum.Font.GothamBold
			no.TextSize = 14
			no.TextColor3 = Color3.fromRGB(230, 238, 255)
			no.Parent = card
			Instance.new("UICorner", no).CornerRadius = UDim.new(0, 12)

			TS:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(320, 170),
				BackgroundTransparency = 0.04,
			}):Play()

			yes.MouseButton1Click:Connect(function()
				pcall(onKill)
				pcall(function()
					if Window.Destroy then Window:Destroy() end
				end)
				sg:Destroy()
			end)
			no.MouseButton1Click:Connect(function()
				TS:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
				}):Play()
				task.delay(0.22, function()
					sg:Destroy()
				end)
			end)
		end

		x.MouseButton1Click:Connect(ask)
		print("[egen] X button attached")
	end)
end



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
