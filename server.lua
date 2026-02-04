local spawnedVehicles = {}
local isSpawning = false
local spawnComplete = false
local hasOneSyncInfinity = false

-- Prüfe OneSync Status beim Start
CreateThread(function()
    local onesyncStatus = GetConvar('onesync', 'off')
    hasOneSyncInfinity = onesyncStatus == 'on' or onesyncStatus == 'legacy'
    
    if hasOneSyncInfinity then
        print('[LERO Spawn Vehicles] OneSync erkannt - Server-Fahrzeuge möglich')
    else
        print('[LERO Spawn Vehicles] WARNUNG: OneSync nicht aktiv!')
        print('[LERO Spawn Vehicles] Fahrzeuge können nur mit verbundenen Spielern gespawnt werden')
    end
end)

-- Funktion zum Löschen aller gespawnten Fahrzeuge
local function deleteAllSpawnedVehicles()
    for i = #spawnedVehicles, 1, -1 do
        local vehicle = spawnedVehicles[i]
        if DoesEntityExist(vehicle) then
            DeleteEntity(vehicle)
        end
    end
    spawnedVehicles = {}
    print('[LERO Spawn Vehicles] Alle Fahrzeuge gelöscht')
end

-- Funktion zum Spawnen eines einzelnen Fahrzeugs mit Retry (SERVER-OWNED)
local function spawnVehicleWithRetry(model, spot, maxRetries)
    local modelHash = GetHashKey(model)
    local retries = 0
    
    while retries < maxRetries do
        -- Kleine zufällige Offset-Anpassung bei Retries
        local offsetX = retries > 0 and (math.random(-20, 20) / 100) or 0.0
        local offsetY = retries > 0 and (math.random(-20, 20) / 100) or 0.0
        local offsetZ = retries > 0 and 0.5 or 0.0
        
        -- WICHTIG: Nutze CreateVehicleServerSetter für Server-Ownership
        local vehicle = CreateVehicleServerSetter(
            modelHash, 
            'automobile',
            spot.x + offsetX, 
            spot.y + offsetY, 
            spot.z + offsetZ, 
            spot.w
        )
        
        -- Warte bis Fahrzeug existiert
        local timeout = 0
        while not DoesEntityExist(vehicle) and timeout < 100 do
            Wait(10)
            timeout = timeout + 1
        end
        
        if DoesEntityExist(vehicle) then
            -- KRITISCH: Setze Entity als Server-Population (nur server-seitige Natives!)
            -- SetEntityOrphanMode ist verfügbar server-seitig
            -- SetVehicleHasBeenOwnedByPlayer existiert NICHT server-seitig!
            -- SetEntityAsMissionEntity existiert NICHT server-seitig!
            
            return vehicle
        end
        
        retries = retries + 1
        Wait(100)
    end
    
    return nil
end

-- Funktion zum Prüfen ob Position frei ist
local function isSpotFree(spot, radius)
    radius = radius or 2.5 -- Standard Radius 2.5 Meter
    
    -- Hole alle Fahrzeuge in der Nähe
    local vehicles = GetAllVehicles()
    
    for _, vehicle in ipairs(vehicles) do
        if DoesEntityExist(vehicle) then
            local vehCoords = GetEntityCoords(vehicle)
            local distance = #(vector3(spot.x, spot.y, spot.z) - vehCoords)
            
            if distance < radius then
                return false -- Position ist besetzt
            end
        end
    end
    
    return true -- Position ist frei
end

-- Funktion zum Spawnen aller Fahrzeuge
local function spawnAllVehicles()
    if isSpawning then
        print('[LERO Spawn Vehicles] Spawn bereits in Bearbeitung - abgebrochen')
        return
    end
    
    -- Prüfe ob OneSync aktiv ist oder mindestens 1 Spieler online
    local playerCount = GetNumPlayerIndices()
    if not hasOneSyncInfinity and playerCount == 0 then
        print('[LERO Spawn Vehicles] FEHLER: Keine Spieler online und OneSync nicht aktiv!')
        print('[LERO Spawn Vehicles] Fahrzeuge können nicht gespawnt werden.')
        return
    end
    
    isSpawning = true
    spawnComplete = false
    deleteAllSpawnedVehicles()
    Wait(2000)
    
    local spawnCount = 0
    local failCount = 0
    local blockedCount = 0
    
    for i, spot in ipairs(Config.ParkingSpots) do
        local randomIndex, model, vehicle
        
        -- Prüfe ob Position frei ist
        if not isSpotFree(spot) then
            blockedCount = blockedCount + 1
            print('[LERO Spawn Vehicles] ⊗ Position ' .. i .. ' blockiert - überspringe')
            goto continue
        end
        
        randomIndex = math.random(1, #Config.VehiclePool)
        model = Config.VehiclePool[randomIndex]
        
        -- Versuche Fahrzeug zu spawnen (mit bis zu 3 Versuchen)
        vehicle = spawnVehicleWithRetry(model, spot, 3)
        
        if vehicle and DoesEntityExist(vehicle) then
            -- Fahrzeug als Server-Population markieren
            SetEntityRoutingBucket(vehicle, 0)
            
            -- Zufällige Farben
            local primaryColor = math.random(0, 159)
            local secondaryColor = math.random(0, 159)
            SetVehicleColours(vehicle, primaryColor, secondaryColor)
            
            -- Fahrzeug abschließen
            SetVehicleDoorsLocked(vehicle, 2) -- 2 = locked
            
            -- Position und Rotation final setzen
            SetEntityCoords(vehicle, spot.x, spot.y, spot.z, false, false, false, false)
            SetEntityHeading(vehicle, spot.w)
            
            -- Fuel setzen
            Entity(vehicle).state.fuel = 100.0
            
            -- Markiere als LERO-Script-Fahrzeug
            Entity(vehicle).state.leroSpawned = true
            Entity(vehicle).state.isServerVehicle = true
            Entity(vehicle).state.locked = true -- Zusätzliche State-Variable
            
            table.insert(spawnedVehicles, vehicle)
            spawnCount = spawnCount + 1
            
            print('[LERO Spawn Vehicles] ✓ Fahrzeug ' .. spawnCount .. '/' .. #Config.ParkingSpots .. ': ' .. model)
        else
            failCount = failCount + 1
            print('[LERO Spawn Vehicles] ✗ FEHLER: Fahrzeug ' .. i .. ' (' .. model .. ') konnte nicht gespawnt werden!')
        end
        
        ::continue::
        Wait(500)
    end
    
    isSpawning = false
    spawnComplete = true
    
    print('[LERO Spawn Vehicles] ===========================================')
    print('[LERO Spawn Vehicles] SPAWN ABGESCHLOSSEN!')
    print('[LERO Spawn Vehicles] ' .. spawnCount .. ' erfolgreich, ' .. failCount .. ' fehlgeschlagen, ' .. blockedCount .. ' blockiert')
    print('[LERO Spawn Vehicles] ===========================================')
end

-- Beim Start: Warte auf OneSyncReady oder ersten Spieler
AddEventHandler('onServerResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    print('[LERO Spawn Vehicles] ========================================')
    print('[LERO Spawn Vehicles] SERVER STARTET')
    print('[LERO Spawn Vehicles] ========================================')
    
    CreateThread(function()
        Wait(3000)
        
        -- Prüfe ob OneSync aktiv ist
        if hasOneSyncInfinity then
            print('[LERO Spawn Vehicles] OneSync aktiv - spawne unabhängig von Spielern')
            spawnAllVehicles()
        else
            print('[LERO Spawn Vehicles] Warte auf ersten Spieler...')
            -- Warte auf ersten Spieler
            while GetNumPlayerIndices() == 0 do
                Wait(1000)
            end
            print('[LERO Spawn Vehicles] Erster Spieler erkannt - spawne Fahrzeuge')
            spawnAllVehicles()
        end
    end)
end)

-- Fallback für normale Resource Starts
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Nur wenn nicht schon über onServerResourceStart gespawned
    if not spawnComplete then
        Wait(5000)
        print('[LERO Spawn Vehicles] Starte Spawn-Prozess (Fallback)...')
        spawnAllVehicles()
    end
end)

-- Beim Stoppen des Scripts
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    deleteAllSpawnedVehicles()
end)

-- Optional: Command zum manuellen Respawn
RegisterCommand('respawnvehicles', function(source, args, rawCommand)
    if source == 0 then -- Nur von Server Console
        spawnAllVehicles()
    end
end, true)

-- Blockiere Spieler-Verbindungen während Spawn-Prozess
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    deferrals.defer()
    
    -- Wenn OneSync nicht aktiv und noch kein Spawn, starte jetzt
    if not hasOneSyncInfinity and not spawnComplete and not isSpawning then
        deferrals.update('[LERO Spawn Vehicles] Initialisiere Fahrzeuge...')
        CreateThread(function()
            spawnAllVehicles()
        end)
    end
    
    -- Warte bis Spawn komplett ist
    local wait = 0
    while isSpawning and wait < 60 do
        deferrals.update('[LERO Spawn Vehicles] Server lädt Fahrzeuge... Bitte warten (' .. wait .. 's)')
        Wait(1000)
        wait = wait + 1
    end
    
    if spawnComplete then
        deferrals.done()
    else
        deferrals.done('[LERO Spawn Vehicles] Server konnte nicht vollständig laden. Bitte später erneut versuchen.')
    end
end)

-- Verhindere Anti-Cheat Bans für Server-Fahrzeuge
AddEventHandler('entityCreating', function(entity)
    if GetEntityType(entity) == 2 then -- Fahrzeug
        -- Warte kurz und prüfe ob Entity noch existiert
        Wait(50)
        if not DoesEntityExist(entity) then
            return
        end
        
        -- Prüfe ob es ein LERO-Fahrzeug ist
        local state = Entity(entity).state
        if state.leroSpawned or state.isServerVehicle then
            -- Akzeptiere das Entity
            return
        end
    end
end)

-- Zusätzlicher Schutz: Markiere Fahrzeuge direkt nach Erstellung
AddEventHandler('entityCreated', function(entity)
    -- Prüfe zuerst ob Entity existiert
    if not DoesEntityExist(entity) then
        return
    end
    
    if GetEntityType(entity) == 2 then
        -- Warte kurz bis State verfügbar ist
        Wait(100)
        
        -- Prüfe nochmal ob Entity noch existiert
        if not DoesEntityExist(entity) then
            return
        end
        
        local state = Entity(entity).state
        if state.leroSpawned or state.isServerVehicle then
            -- Fahrzeug ist von uns - alles ok
            print('[LERO Spawn Vehicles] Server-Fahrzeug erstellt: ' .. entity)
        end
    end
end)
