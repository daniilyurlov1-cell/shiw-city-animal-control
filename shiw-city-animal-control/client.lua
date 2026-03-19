local blockedAnimalHashes = {}

local function debugPrint(msg)
    if Config.Debug then
        print(('[shiw-city-animal-control] %s'):format(msg))
    end
end

local function collectAnimalHashes()
    local hashes = {}
    local models = Config.AggressiveAnimalModels or {}

    if type(models) ~= 'table' or #models == 0 then
        print('[shiw-city-animal-control] WARN: Config.AggressiveAnimalModels is empty, script is idle')
        return hashes
    end

    for i = 1, #models do
        local model = models[i]
        if type(model) == 'string' and model ~= '' then
            hashes[joaat(model)] = true
        end
    end

    debugPrint(('loaded %d aggressive animal models from local config'):format(#models))
    return hashes
end

local function isInsideZone(coords, zone)
    return #(coords - zone.center) <= zone.radius
end

local function getNearbyZones(playerCoords)
    local nearby = {}
    for _, zone in ipairs(Config.CityZones) do
        if #(playerCoords - zone.center) <= (zone.radius + (Config.ScanPadding or 100.0)) then
            nearby[#nearby + 1] = zone
        end
    end
    return nearby
end

local function isInsideAnyZone(coords, zones)
    for i = 1, #zones do
        if isInsideZone(coords, zones[i]) then
            return true
        end
    end
    return false
end

local function getPlayerMountSet()
    local mounts = {}
    if not Config.SkipPlayerMounts then
        return mounts
    end

    for _, playerId in ipairs(GetActivePlayers()) do
        local playerPed = GetPlayerPed(playerId)
        if playerPed and playerPed ~= 0 then
            local mount = GetMount(playerPed)
            if mount and mount ~= 0 and DoesEntityExist(mount) then
                mounts[mount] = true
            end
        end
    end
    return mounts
end

local function isProtectedOwnedEntity(ped)
    if not Config.SkipOwnedEntities then
        return false
    end

    local state = Entity(ped).state
    if not state then
        return false
    end

    return state.horseOwnerServerId ~= nil
        or state.horseOwnerCid ~= nil
        or state.horseId ~= nil
end

local function tryDeleteAnimal(ped)
    if not NetworkHasControlOfEntity(ped) then
        NetworkRequestControlOfEntity(ped)
        Wait(0)
    end

    if not NetworkHasControlOfEntity(ped) then
        return false
    end

    SetEntityAsMissionEntity(ped, true, true)
    DeletePed(ped)
    DeleteEntity(ped)
    SetEntityAsNoLongerNeeded(ped)
    return true
end

CreateThread(function()
    blockedAnimalHashes = collectAnimalHashes()

    if not next(blockedAnimalHashes) then
        print('[shiw-city-animal-control] WARN: no animal models loaded, script is idle')
        return
    end

    while true do
        Wait(Config.CleanupIntervalMs or 3000)

        local playerPed = PlayerPedId()
        if not playerPed or playerPed == 0 then
            goto continue
        end

        local playerCoords = GetEntityCoords(playerPed)
        local zones = getNearbyZones(playerCoords)
        if #zones == 0 then
            goto continue
        end

        local playerMounts = getPlayerMountSet()
        local peds = GetGamePool('CPed')
        local removed = 0

        for i = 1, #peds do
            local ped = peds[i]
            if ped and ped ~= playerPed and DoesEntityExist(ped) then
                local model = GetEntityModel(ped)
                if blockedAnimalHashes[model] and not IsPedHuman(ped) and not IsPedAPlayer(ped) then
                    if not playerMounts[ped] and not isProtectedOwnedEntity(ped) then
                        local pedCoords = GetEntityCoords(ped)
                        if isInsideAnyZone(pedCoords, zones) then
                            if tryDeleteAnimal(ped) then
                                removed = removed + 1
                            end
                        end
                    end
                end
            end
        end

        if removed > 0 then
            debugPrint(('removed animals: %d'):format(removed))
        end

        ::continue::
    end
end)
