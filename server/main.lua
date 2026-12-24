local Config <const> = require 'config.config'

local function addPlayerCommand(command, event)
    lib.addCommand(command.Name, { help = command.Description }, function(source)
        if source == 0 then return end -- server console
        TriggerClientEvent(event, source)
    end)
end

addPlayerCommand(Config.Commands.Menu, 'hype-fpsmenu:client:usedMenuCommand')
addPlayerCommand(Config.Commands.Counter, 'hype-fpsmenu:client:usedCounterCommand')

lib.callback.register('hype-fpsmenu:ping', function(source)
    return GetPlayerPing(source)
end)
