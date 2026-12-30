local lighting = game:GetService("Lighting")
local runService = game:GetService("RunService")

local duracionDiaMinutos = 10 -- Tiempo en minutos que durara el ciclo de un día completo en el juego
local horasPorSegundo = 24 / (duracionDiaMinutos * 60)

lighting.ClockTime = 6 -- Hora de inicio del juego

runService.Heartbeat:Connect(function(deltaTime)
    lighting.ClockTime = (lighting.ClockTime + horasPorSegundo * deltaTime) % 24
end)