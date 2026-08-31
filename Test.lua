-- Delta Executor Uyumlu - Pallet / Stick Lock Script
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local currentWeld = nil
local lockedPart = nil

local function unlock()
    if currentWeld then
        currentWeld:Destroy()
        currentWeld = nil
    end
    lockedPart = nil
end

local function lockToPart(part)
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local hrp = character.HumanoidRootPart
    unlock() -- Eski kilidi temizle
    
    -- Karakteri nesneye bağla
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = hrp
    weld.Part1 = part
    weld.Parent = hrp
    
    currentWeld = weld
    lockedPart = part
end

-- Zemin Kontrol Döngüsü
RunService.Heartbeat:Connect(function()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then 
        unlock()
        return 
    end

    -- Havada veya zıplıyorken kilidi kaldır
    if humanoid.Jump or humanoid:GetState() == Enum.HumanoidStateType.Jumping then
        unlock()
        return
    end

    -- Altındaki nesneyi algıla (Raycast)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterAncestorsTypes = Enum.RaycastFilterType.Exclude
    raycastParams.FilterObjects = {character}

    local rayResult = workspace:Raycast(character.HumanoidRootPart.Position, Vector3.new(0, -6, 0), raycastParams)

    if rayResult and rayResult.Instance then
        local hitPart = rayResult.Instance
        
        -- Nesne haritanın sabit zemini değilse (tahta/çubuk gibi hareketli parçalar)
        if not hitPart.Anchored and hitPart ~= lockedPart then
            lockToPart(hitPart)
        end
    end
end)

-- Delta için Zıplama / Ekran Dokunma Desteği (Kilit Kaldırma)
UserInputService.JumpRequest:Connect(function()
    unlock()
end)
