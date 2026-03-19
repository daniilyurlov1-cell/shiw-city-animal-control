Config = {}

Config.Debug = false

-- How often to run city animal cleanup.
Config.CleanupIntervalMs = 3000

-- Extra distance outside zone radius before scanning starts.
Config.ScanPadding = 100.0

-- Only these models are removed in city zones.
-- Keep this list strict so cats/dogs/other peaceful animals stay alive.
Config.AggressiveAnimalModels = {
    -- Alligators
    'a_c_alligator_01',
    'a_c_alligator_02',
    'a_c_alligator_03',
    'mp_a_c_alligator_01',

    -- Bears
    'a_c_bear_01',
    'a_c_bearblack_01',

    -- Big predators
    'a_c_cougar_01',
    'a_c_lionmangy_01',
    'a_c_panther_01',
    'mp_a_c_panther_01',
    'mp_a_c_cougar_01',

    -- Wolves / coyotes
    'a_c_wolf_small',
    'a_c_wolf_medium',
    'mp_a_c_wolf_01',
    'a_c_coyote_01',
    'mp_a_c_coyote_01',

    -- Hostile snakes
    'a_c_snake_01',
    'a_c_snakeblacktailrattle_01',
}

-- Protect player-owned horses/pets when possible.
Config.SkipPlayerMounts = true
Config.SkipOwnedEntities = true

-- Bank-based city centers provided by server owner.
Config.CityZones = {
    { name = 'Valentine', center = vector3(-308.4189, 775.8842, 118.7017), radius = 260.0 },
    { name = 'Rhodes', center = vector3(1292.3070, -1301.5390, 77.04012), radius = 250.0 },
    { name = 'Saint Denis', center = vector3(2644.10, -1292.59, 52.25), radius = 420.0 },
    { name = 'Blackwater', center = vector3(-849.49, -1234.85, 44.44), radius = 290.0 },
    { name = 'Tumbleweed', center = vector3(-5533.18, -2951.46, -0.69), radius = 260.0 },
    { name = 'Armadillo', center = vector3(-3666.25, -2626.57, -13.59), radius = 260.0 },
    { name = 'Chuparosa', center = vector3(-4095.04, -4368.50, 1.86), radius = 250.0 },
    { name = 'Annesburg', center = vector3(2931.55, 1282.92, 44.65), radius = 240.0 },
}
