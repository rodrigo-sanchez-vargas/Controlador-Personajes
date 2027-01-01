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

local userInputService = game:GetService("UserInputService") -- Deteccion de acciones del jugador en teclado y raton

local distanciaDetecction = 3.5 -- Que tan pegado debo estar a la pared para clavar el Piolet
local impulsoEscalada = 18 -- Que tan alto sube en cada escalada
local anguloMaximo = 70 -- Angulo maximo que soporta el Piolet predeterminado
local tiempoEntreGolpes = 0.45 -- Tiempo de espera entre golpes
local ultimoGolpe = 0
local enganchado = false
local duracionImpulso = 0.25 -- Segundos antes de volver a engancharse a la montaña 

local function tienePioletEquipado(character: Model): boolean -- Verificar si el usuario esta apto para la escalada
    return character:FindFirstChild("Piolet") ~= nil
end

local function detectarPared(hrp: BasePart): RaycastResult?
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { hrp.Parent }

    local origen = hrp.Position
    local direccion = hrp.CFrame.LookVector * distanciaDetecction
    return workspace:Raycast(origen, direccion, params)
end

userInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if tick() - ultimoGolpe < tiempoEntreGolpes then return end     

    local character = player.Character
    if not character then return end -- Si el jugador aun no aparece o muere, evita errores de ejecución
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not humanoid or not hrp or humanoid.Health <= 0 then return end

    if tienePioletEquipado(character) then
        ultimoGolpe = tick()

        local piolet = character:FindFirstChild("Piolet")
            if piolet then -- Animación del Piolet
                local animValue = Instance.new("StringValue")
                animValue.Name = "toolanim"
                animValue.Value = "Slash"
                animValue.Parent = piolet
            end

        local resultado = detectarPared(hrp)
        if resultado then
            local anguloPared = math.deg(math.acos(math.clamp(resultado.Normal.Y, -1, 1))) -- Cálcula el angulo de la pared en grados        
            
            if anguloPared <= anguloMaximo then -- Verifica que el ultimo golpe no tenga mayor angulo que el maximo soportado por el Piolet
                enganchado = false
                hrp.Anchored = false

                local empujeHaciaPared = hrp.CFrame.LookVector * 6
                hrp.AssemblyLinearVelocity = Vector3.new(
                    empujeHaciaPared.X,
                    impulsoEscalada,
                    empujeHaciaPared.Z
                )

                local golpeActual = ultimoGolpe
                task.delay(duracionImpulso, function()
                    if ultimoGolpe ~= golpeActual then return end
                    if humanoid.Health <= 0 or not tienePioletEquipado(character) then return end
                    
                    local paredCerca = detectarPared(hrp)
                    if paredCerca then
                        local anguloNuevo = math.deg(math.acos(math.clamp(paredCerca.Normal.Y, -1, 1)))
                        if anguloNuevo <= anguloMaximo then
                            enganchado = true
                            hrp.Anchored = true
                            hrp.AssemblyLinearVelocity = Vector3.zero
                        else
                            enganchado = false
                            hrp.Anchored = false
                        end
                    else 
                        enganchado = false
                        hrp.Anchored = false
                    end
                end)
            else -- Pared con angulo mayor al maximo permitido
                enganchado = false
                hrp.Anchored = false    
            end
        else 
            enganchado = false
            hrp.Anchored = false    
        end
    end
end)
    
userInputService.JumpRequest:Connect(function()
    if enganchado then  -- Permitir desengancharse al jugador en caso de apretar barra espaciadora
        enganchado = false
        local character = player.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if hrp then 
            hrp.Anchored = false
        end
    end
end)