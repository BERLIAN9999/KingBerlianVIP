-- 👑 KING BERLIAN 👑 - Manual Checkpoint Saver v6 (VIP Gold Shine Edition)
-- Fitur: Simpan titik, salin clipboard, hapus, dan buat script teleport otomatis
-- Efek Tambahan: Tulisan VIP berwarna emas 3D + highlight putih menyapu perlahan

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

local checkpoints = {}

-- === GUI SETUP ===
local gui = Instance.new("ScreenGui")
gui.Name = "KING_CHECKPOINT_GUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.new(0, 330, 0, 540)
frame.Position = UDim2.new(0.68, 0, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

-- === TULISAN VIP BERKILAU EMAS 3D ===
local vipShadow = Instance.new("TextLabel", frame)
vipShadow.Size = UDim2.new(1, 0, 0, 52)
vipShadow.Position = UDim2.new(0, 2, 0.0, 2)
vipShadow.BackgroundTransparency = 1
vipShadow.Font = Enum.Font.GothamBlack
vipShadow.TextSize = 34
vipShadow.Text = "💎 VIP 💎"
vipShadow.TextColor3 = Color3.fromRGB(80, 60, 0)
vipShadow.TextTransparency = 0.7

local vipLabel = Instance.new("TextLabel", frame)
vipLabel.Size = UDim2.new(1, 0, 0, 52)
vipLabel.Position = UDim2.new(0, 0, 0.0, 0)
vipLabel.BackgroundTransparency = 1
vipLabel.Font = Enum.Font.GothamBlack
vipLabel.TextSize = 34
vipLabel.Text = "💎 VIP 💎"
vipLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
vipLabel.TextStrokeTransparency = 0.1
vipLabel.TextStrokeColor3 = Color3.fromRGB(255, 255, 200)

-- === Efek kilau emas + highlight putih ===
local shine = Instance.new("Frame", vipLabel)
shine.Size = UDim2.new(0.4, 0, 1.2, 0)
shine.Position = UDim2.new(-0.4, 0, -0.1, 0)
shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
shine.BackgroundTransparency = 0.6

local gradient = Instance.new("UIGradient", shine)
gradient.Rotation = 20
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255,255,255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255,255,255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255,255,255))
})

-- Efek cahaya menyapu perlahan
task.spawn(function()
	while shine do
		for i = -0.5, 1.2, 0.005 do
			shine.Position = UDim2.new(i, 0, -0.1, 0)
			task.wait(0.03)
		end
		task.wait(1.5)
	end
end)

-- Efek berkilau pelan pada teks VIP
task.spawn(function()
	while vipLabel do
		for hue = 0, 1, 0.005 do
			local gold = Color3.fromHSV(0.12 + hue * 0.03, 0.7, 1)
			vipLabel.TextColor3 = gold
			task.wait(0.08)
		end
	end
end)

-- === TITLE BAWAH ===
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 40)
title.Position = UDim2.new(0, 0, 0.10, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Text = "👑 KING BERLIAN 👑"
title.TextColor3 = Color3.fromRGB(0, 255, 255)

local info = Instance.new("TextLabel", frame)
info.Size = UDim2.new(1, 0, 0, 25)
info.Position = UDim2.new(0, 0, 0.17, 0)
info.BackgroundTransparency = 1
info.Font = Enum.Font.Gotham
info.TextSize = 14
info.Text = "🗺️ Simpan titik checkpoint secara manual"
info.TextColor3 = Color3.fromRGB(200, 200, 200)

-- === TOMBOL ===
local function createButton(text, color, yPos)
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(0.8, 0, 0, 40)
	btn.Position = UDim2.new(0.1, 0, yPos, 0)
	btn.BackgroundColor3 = color
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 18
	btn.Text = text
	btn.AutoButtonColor = false
	return btn
end

local saveBtn = createButton("💾 SIMPAN TITIK", Color3.fromRGB(0, 170, 255), 0.23)
local copyBtn = createButton("📋 SALIN KOORDINAT", Color3.fromRGB(255, 200, 0), 0.35)
local teleportBtn = createButton("⚡ BUAT SCRIPT TELEPORT", Color3.fromRGB(0, 255, 120), 0.47)
local printBtn = createButton("📜 PRINT HASIL", Color3.fromRGB(100, 180, 255), 0.59)
local clearBtn = createButton("🗑️ HAPUS SEMUA", Color3.fromRGB(255, 70, 70), 0.71)

-- === SCROLL DAFTAR CEKPOIN ===
local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(0.9, 0, 0.22, 0)
scroll.Position = UDim2.new(0.05, 0, 0.82, 0)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 6
scroll.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
scroll.BorderSizePixel = 0

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder

-- === FUNGSI ===
local function notify(title, text, dur)
	game.StarterGui:SetCore("SendNotification", {
		Title = title, Text = text, Duration = dur or 3
	})
end

local function saveCheckpoint()
	local pos = hrp.Position
	local index = #checkpoints + 1
	table.insert(checkpoints, pos)

	local item = Instance.new("TextLabel")
	item.Parent = scroll
	item.Size = UDim2.new(1, -10, 0, 25)
	item.Text = string.format("🏁 Checkpoint %d → (%.0f, %.0f, %.0f)", index, pos.X, pos.Y, pos.Z)
	item.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	item.TextColor3 = Color3.new(1, 1, 1)
	item.Font = Enum.Font.Gotham
	item.TextSize = 14
	item.BorderSizePixel = 0
	item.TextXAlignment = Enum.TextXAlignment.Left
	scroll.CanvasSize = UDim2.new(0, 0, 0, #checkpoints * 28)
end

local function printCheckpoints()
	print("\n===== HASIL CEKPOIN TERSIMPAN =====")
	for i, v in ipairs(checkpoints) do
		print(string.format("[%d] Vector3.new(%.0f, %.0f, %.0f),", i, v.X, v.Y, v.Z))
	end
	print("===================================\n")
end

local function copyToClipboard()
	if #checkpoints == 0 then
		return notify("⚠️ Gagal", "Belum ada titik yang disimpan!", 2)
	end
	local str = ""
	for i, v in ipairs(checkpoints) do
		str = str .. string.format("[%d] Vector3.new(%.0f, %.0f, %.0f),\n", i, v.X, v.Y, v.Z)
	end
	if setclipboard then
		setclipboard(str)
		notify("✅ Berhasil", "Titik berhasil disalin ke clipboard!")
	else
		notify("❌ Tidak Didukung", "Executor kamu tidak mendukung setclipboard.")
	end
end

local function clearCheckpoints()
	checkpoints = {}
	for _, v in ipairs(scroll:GetChildren()) do
		if v:IsA("TextLabel") then v:Destroy() end
	end
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	notify("🧹 Dihapus", "Semua checkpoint sudah dihapus.")
end

-- === GENERATE SCRIPT TELEPORT ===
local function generateTeleportScript()
	if #checkpoints == 0 then
		return notify("⚠️ Gagal", "Belum ada titik yang disimpan!", 2)
	end

	local teleportScript = [[
-- 👑 KING BERLIAN 👑 - Script Teleport Otomatis
-- Hasil generate dari Manual Saver

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

local points = {
]]

	for i, v in ipairs(checkpoints) do
		teleportScript = teleportScript .. string.format("\tVector3.new(%.0f, %.0f, %.0f),\n", v.X, v.Y, v.Z)
	end

	teleportScript = teleportScript .. [[}

local delayTime = 2 -- detik di tiap checkpoint

for i, pos in ipairs(points) do
	hrp.CFrame = CFrame.new(pos)
	task.wait(delayTime)
end

-- respawn otomatis setelah sampai puncak
player:LoadCharacter()
]]

	if setclipboard then
		setclipboard(teleportScript)
		notify("⚡ Script Dibuat", "Script teleport berhasil disalin ke clipboard!")
	else
		print(teleportScript)
		notify("📜 Script Siap", "Script sudah dicetak di console output.")
	end
end

-- === EVENT TOMBOL ===
saveBtn.MouseButton1Click:Connect(saveCheckpoint)
copyBtn.MouseButton1Click:Connect(copyToClipboard)
printBtn.MouseButton1Click:Connect(printCheckpoints)
clearBtn.MouseButton1Click:Connect(clearCheckpoints)
teleportBtn.MouseButton1Click:Connect(generateTeleportScript)
