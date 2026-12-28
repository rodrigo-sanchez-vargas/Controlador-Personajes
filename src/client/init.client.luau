local players = game:GetService("Players")
local starterGui = game:GetService("StarterGui") -- Variable contenedora de mis interfaces en Roblox

starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false) -- Apagar barra de vida predeterminada por Roblox

local player = players.LocalPlayer -- Identificador personal de cada jugador por separado
local playerGui = player:WaitForChild("PlayerGui") -- Interfaces de cada jugador
local hud = playerGui:WaitForChild("HUD")
local fondoVida = hud:WaitForChild("FondoVida")
local barraVida = fondoVida:WaitForChild("Barra vida")
local tamanoOriginal = barraVida.Size

local function conectarVida(character)
    local humanoid = character:WaitForChild("Humanoid")

    local function actualizarBarraVida()
        local porcentaje = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1) -- Porcentaje de la barra de vida jugador
        barraVida.Size = UDim2.new(
            tamanoOriginal.X.Scale * porcentaje,
            tamanoOriginal.X.Offset * porcentaje,
            tamanoOriginal.Y.Scale,
            tamanoOriginal.Y.Offset
        ) -- Modificar la cantidad de vida del jugador
    end

    humanoid.HealthChanged:Connect(actualizarBarraVida) -- Al cambiar la vida del jugador, cambiar el total de vida visual
    humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(actualizarBarraVida) -- Verificar cambios en la vida maxima
    actualizarBarraVida() -- Registrar la vida del jugador apenas ingrese
end

if player.Character then
    conectarVida(player.Character)
end

player.CharacterAdded:Connect(conectarVida)