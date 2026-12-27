local Players = game:GetService("Players")
local baseCamp = workspace:WaitForChild("BaseCamp1")

local velocidadNormal = 16
local velocidadFrio = 13
local saltoNormal = 50
local saltoFrio = 40

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)

        local rootPart = character:WaitForChild("HumanoidRootPart") -- GPS del jugador dentro del juego
        local humanoid = character:WaitForChild("Humanoid") -- Control del personaje dentro del juego
        local heatlhScript = character:WaitForChild("Health", 2)

        if heatlhScript then
            heatlhScript:Destroy() -- Evitar curación automatica de roblox
        end

        humanoid.MaxHealth = 100
        humanoid.Health = 100
    
        while humanoid.Health > 0 do
            task.wait(3)

            local distancia = (rootPart.Position - baseCamp:getPivot().Position).Magnitude

            if distancia <= 30 then
                humanoid.Health += 1
                humanoid.WalkSpeed = velocidadNormal
                humanoid.UseJumpPower = true
                humanoid.JumpPower = saltoNormal

            elseif distancia > 30 then
                if humanoid.Health >= 80 then
                    humanoid.Health -= 1
                    humanoid.WalkSpeed = velocidadFrio
                    humanoid.UseJumpPower = true
                    humanoid.JumpPower = saltoFrio
                end   
            end 
        end
    end)
end)