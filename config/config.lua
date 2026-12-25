return {
    -- Chat commands. Description is shown while the player types the command.
    Commands = {
        Menu = {
            Name = 'fps',
            Description = 'Open the FPS menu',
            -- Default key, e.g. 'F7'. Leave empty for no key.
            -- Players can change it in Settings > Key Bindings > FiveM.
            Key = 'F7',
        },
        Counter = {
            Name = 'fpscounter',
            Description = 'Show or hide the FPS and ping counter',
        },
    },

    -- Is the counter visible for players who never used the command?
    CounterDefault = false,

    -- Main color of the menu (hex). Text on top of it turns dark or white on its own.
    PrimaryColor = '#FFD65C',

    -- Preset for new players: 'best' | 'balanced' | 'most' | 'potato'
    -- 'best' leaves the game exactly as the server made it.
    DefaultPreset = 'best',

    -- "Clean up by itself": minutes between two cleanups of broken glass.
    CleanupMinutes = 10,

    -- Message that offers the "Most FPS" preset.
    Warning = {
        Enabled = true,
        Fps = 50,      -- below this is low, also turns the counter red
        Seconds = 15,  -- how long it has to stay low
        AcceptKey = 'O',
        DismissKey = 'U',
    },

    -- viewDistance, lights, traffic, pedestrians: 0-100, 100 = the server's normal amount
    -- shadows: 'off' | 'low' | 'high'
    Presets = {
        best = {
            viewDistance = 100, lights = 100, shadows = 'high', traffic = 100, pedestrians = 100,
            vehicleDetail = true, characterDetail = true, cleanup = false,
        },
        balanced = {
            viewDistance = 60, lights = 70, shadows = 'low', traffic = 50, pedestrians = 50,
            vehicleDetail = true, characterDetail = true, cleanup = true,
        },
        most = {
            viewDistance = 20, lights = 40, shadows = 'off', traffic = 20, pedestrians = 20,
            vehicleDetail = false, characterDetail = true, cleanup = true,
        },
        potato = {
            viewDistance = 0, lights = 0, shadows = 'off', traffic = 0, pedestrians = 0,
            vehicleDetail = false, characterDetail = false, cleanup = true,
        },
    },
}
