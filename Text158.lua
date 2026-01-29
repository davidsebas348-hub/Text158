--// TELETRANSPORTE ORDENADO 1-10 + TOGGLE + RESTORE
--// LocalScript

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- =====================
-- CONFIG
-- =====================
local namesOrder = {"1","2","3","4","5","6","7","8","9","10"}
local playerFinalPos = Vector3.new(-1799, 907, 245)

-- =====================
-- TOGGLE GLOBAL
-- =====================
if _G.TeleportOrderedActive == nil then
	_G.TeleportOrderedActive = false
end

-- Guardar estados originales
_G.TeleportSavedParts = _G.TeleportSavedParts or {}

-- =====================
-- FUNCIONES
-- =====================
local function getHRP()
	local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	return char:WaitForChild("HumanoidRootPart")
end

local function findPart(name)
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart")
		and obj.Name == name
		and obj.Parent
		and obj.Parent.Name == name then
			return obj
		end
	end
end

-- =====================
-- DESACTIVAR (RESTORE)
-- =====================
local function deactivate()
	_G.TeleportOrderedActive = false

	-- Restaurar objetos
	for part, data in pairs(_G.TeleportSavedParts) do
		if part and part.Parent then
			part.CFrame = data.CFrame
			part.Anchored = data.Anchored
			part.CanCollide = data.CanCollide
			part.Transparency = data.Transparency
		end
	end

	_G.TeleportSavedParts = {}

	print("❌ Teleport ordenado DESACTIVADO")
end

-- =====================
-- ACTIVAR
-- =====================
local function activate()
	_G.TeleportOrderedActive = true
	print("✅ Teleport ordenado ACTIVADO")

	-- Loop objetos
	task.spawn(function()
		while _G.TeleportOrderedActive do
			local hrp = getHRP()

			for _, name in ipairs(namesOrder) do
				if not _G.TeleportOrderedActive then break end

				local part = findPart(name)
				if part then
					-- Guardar estado original una sola vez
					if not _G.TeleportSavedParts[part] then
						_G.TeleportSavedParts[part] = {
							CFrame = part.CFrame,
							Anchored = part.Anchored,
							CanCollide = part.CanCollide,
							Transparency = part.Transparency
						}
					end

					part.Anchored = false
					part.CanCollide = false
					part.Transparency = 0
					part.CFrame = hrp.CFrame + Vector3.new(0,3,0)
				end

				task.wait(0.5)
			end
		end
	end)

	-- Loop jugador
	task.spawn(function()
		while _G.TeleportOrderedActive do
			local hrp = getHRP()
			if hrp then
				hrp.CFrame = CFrame.new(playerFinalPos)
			end
			task.wait(20)
		end
	end)
end

-- =====================
-- TOGGLE POR EJECUCIÓN
-- =====================
if _G.TeleportOrderedActive then
	deactivate()
else
	activate()
end
