local esxDensity = GlobalState['esx:populationDensity']

-- Scripts that set the amount of traffic and pedestrians. The first running one is used.
-- With none of them the menu sets the amount itself.
--
-- set: gets vehicle, randomvehicles, parked, peds and scenario (0.0 - 1.0).
--      isNormal is true when the player is back at 100%.
-- everyFrame: also write the amount every frame, for scripts that may ignore set.
-- isReady: wait for this before the server's amount is read.
return {
    {
        resource = 'qbx_density',
        set = function(amounts)
            for kind, amount in pairs(amounts) do exports.qbx_density:SetDensity(kind, amount) end
        end,
    },
    {
        resource = 'qb-smallresources',
        set = function(amounts)
            for kind, amount in pairs(amounts) do
                exports['qb-smallresources']:DecorSet(kind == 'randomvehicles' and 'multiplier' or kind, amount)
            end
        end,
    },
    {
        -- Older ESX versions don't know this state, that's why everyFrame is on.
        resource = 'es_extended',
        everyFrame = true,
        isReady = function() return exports.es_extended:getSharedObject().IsPlayerLoaded() end,
        set = function(amounts, isNormal)
            GlobalState:set('esx:populationDensity', isNormal and esxDensity or {
                pedDensity = amounts.peds,
                vehicleDensity = amounts.vehicle,
                randomVehicleDensity = amounts.randomvehicles,
            }, false)
        end,
    },
}
