local lighting = game:GetService("Lighting")
local tweenService = game:GetService("TweenService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local terrain = workspace:WaitForChild("Terrain")

local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", lighting)
local clouds = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds", terrain)

local climaActual = replicatedStorage:FindFirstChild("ClimaActual") or Instance.new("StringValue")
climaActual.Name = "ClimaActual"
climaActual.Value = "despejado"
climaActual.Parent = replicatedStorage

local climas = {
    despejado = {
        density = 0.15,
        haze = 0.2,
        cloudCover = 0,
        cloudDensity = 0,
        duracion = 180,
    },

    nubes = {
        density = 0.25, -- Densidad del aire
        haze = 1.0, -- Difuminación horizonte
        cloudCover = 0.65, -- Porcentaje del cielo con nubes
        cloudDensity = 0.5, -- Especidad de las nubes
        duracion = 210, -- Duración en segundos
    },
    
    neblina = {
        density = 0.62,
        haze = 2.5,
        cloudCover = 0.8,
        cloudDensity = 0.7,
        duracion = 120,        
    },

    lluvia = {
        density = 0.5,
        haze = 2.0,
        cloudCover = 0.95,
        cloudDensity = 0.9,
        duracion = 150,             
    }
}

local orden = {"despejado", "nubes", "neblina", "lluvia"}
local ultimoClima = "despejado"
local tweenInfo = TweenInfo.new(8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local function elegirSiguienteClima()
    local candidato
    repeat
        candidato = orden[math.random(1, #orden)]
    until candidato ~= ultimoClima
    ultimoClima = candidato
    return candidato
end

local inicial = climas.despejado
atmosphere.Density = inicial.density
atmosphere.Haze = inicial.haze
clouds.Cover = inicial.cloudCover
clouds.Density = inicial.cloudDensity

task.wait(inicial.duracion)

while true do
    local nombre = elegirSiguienteClima()
    local datos = climas[nombre]
    climaActual.Value = nombre

    tweenService:Create(atmosphere, tweenInfo, {
        Density = datos.density,
        Haze = datos.haze,
    }):Play()

    tweenService:Create(clouds, tweenInfo, {
        Cover = datos.cloudCover,
        Density = datos.cloudDensity,
    }):Play()

    task.wait(datos.duracion)
end