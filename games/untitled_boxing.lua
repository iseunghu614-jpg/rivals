--!nonstrict
print("[egen] boxing KR")
local Players=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local LP=Players.LocalPlayer

local Glass=loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()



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
