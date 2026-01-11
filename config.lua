Config = {}

-- Locale
Config.Locale = 'fr'

-- Job Settings
Config.JobName = 'reporter'
Config.RequiredJobGrade = 0 -- Minimum grade to access features
Config.BossGrade = 4 -- Boss grade for management tablet

-- Weazel News Office (visible to everyone)
Config.WeazelOffice = {
    coords = vector3(-598.61, -929.83, 23.86), -- Weazel News Building
    blip = {
        enabled = true,
        sprite = 590, -- News building icon
        color = 5, -- Purple
        scale = 0.9,
        label = 'Weazel News'
    }
}

-- Discord Webhook
Config.DiscordWebhook = '' -- Add your Discord webhook URL here
Config.DiscordColor = 15158332 -- Red color for Weazel News
Config.DiscordFooter = 'Weazel News - Breaking News'
Config.DiscordLogo = 'https://i.imgur.com/YourLogoHere.png' -- Replace with your logo URL

-- Notification Settings
Config.NotificationDuration = 8000 -- Duration in ms
Config.NotificationPosition = 'top-right'

-- Harvest Settings
Config.HarvestLocations = {
    {
        name = 'paper_harvest',
        label = 'Récolte de Papier',
        coords = vector3(216.91, -810.15, 30.73), -- Near Burton (example)
        blip = {
            enabled = true,
            sprite = 478,
            color = 0,
            scale = 0.7,
            label = 'Récolte Papier - Weazel News'
        },
        item = 'paper',
        amount = {min = 1, max = 3},
        duration = 5000, -- 5 seconds
        cooldown = 2000 -- 2 seconds between harvests
    },
    {
        name = 'ink_harvest',
        label = 'Récolte d\'Encre',
        coords = vector3(206.91, -810.15, 30.73), -- Near Burton (example)
        blip = {
            enabled = true,
            sprite = 478,
            color = 1,
            scale = 0.7,
            label = 'Récolte Encre - Weazel News'
        },
        item = 'ink',
        amount = {min = 1, max = 2},
        duration = 5000,
        cooldown = 2000
    }
}

-- Crafting Settings
Config.CraftingLocation = {
    coords = vector3(-598.61, -929.83, 23.86), -- Weazel News Building
    blip = {
        enabled = true,
        sprite = 459,
        color = 5,
        scale = 0.8,
        label = 'Fabrication - Weazel News'
    }
}

Config.CraftingRecipes = {
    {
        name = 'newspaper',
        label = 'Journal Weazel News',
        duration = 8000, -- 8 seconds
        requires = {
            {item = 'paper', amount = 5},
            {item = 'ink', amount = 2}
        },
        produces = {
            item = 'newspaper',
            amount = 1
        }
    }
}

-- Selling Settings
Config.SellNewspaper = {
    enabled = true,
    price = {min = 50, max = 150}, -- Variable price
    cooldown = 60000, -- 1 minute cooldown per player
    globalCooldown = 5000, -- 5 seconds between any sales (anti-spam)
    maxDistance = 3.0, -- Max distance to interact with NPC
    acceptChance = 80, -- 80% chance NPC accepts to buy
    requiresNewspaper = 'newspaper' -- Item required
}

-- NPC Blacklist (ped models that shouldn't be targeted)
Config.NPCBlacklist = {
    [`s_m_y_cop_01`] = true,
    [`s_f_y_cop_01`] = true,
    [`s_m_y_sheriff_01`] = true,
    [`s_f_y_sheriff_01`] = true,
    [`s_m_y_swat_01`] = true,
    [`mp_m_freemode_01`] = true,
    [`mp_f_freemode_01`] = true
}

-- Reporter Props
Config.Props = {
    camera = {
        id = 'camera',
        model = 'prop_v_cam_01',
        bone = 28422, -- Right hand bone
        offset = vector3(0.0, 0.0, 0.0),
        rotation = vector3(0.0, 0.0, 0.0)
    },
    microphone = {
        id = 'microphone',
        model = 'p_ing_microphonel_01',
        bone = 28422,
        offset = vector3(0.08, 0.03, 0.0),
        rotation = vector3(-100.0, 0.0, 0.0)
    },
    notepad = {
        id = 'notepad',
        model = 'prop_notepad_01',
        bone = 28422,
        offset = vector3(0.0, 0.0, 0.05),
        rotation = vector3(10.0, 0.0, 0.0)
    }
}

-- Camera DUI Settings
Config.CameraDUI = {
    enabled = true,
    url = 'nui://zweazelnews/ui/index.html',
    resolution = {width = 1920, height = 1080},
    bannerText = 'WEAZEL NEWS - BREAKING NEWS',
    flashDuration = 500, -- Flash animation duration
    recordingIndicator = true
}

-- Article Publishing
Config.Articles = {
    cooldown = 300000, -- 5 minutes between publications
    maxTitleLength = 100,
    maxContentLength = 1000,
    notifyAllPlayers = true,
    sendToDiscord = true,
    requiresApproval = false -- Set true if you want boss approval system
}

-- Radial Menu Options
Config.RadialMenu = {
    {
        id = 'weazel_camera',
        label = 'Sortir Caméra',
        icon = 'video',
        onSelect = function()
            TriggerEvent('zweazelnews:client:toggleCamera')
        end
    },
    {
        id = 'weazel_microphone',
        label = 'Sortir Microphone',
        icon = 'microphone',
        onSelect = function()
            TriggerEvent('zweazelnews:client:toggleMicrophone')
        end
    },
    {
        id = 'weazel_notepad',
        label = 'Sortir Carnet',
        icon = 'book',
        onSelect = function()
            TriggerEvent('zweazelnews:client:toggleNotepad')
        end
    },
    {
        id = 'weazel_publish',
        label = 'Publier Article',
        icon = 'newspaper',
        onSelect = function()
            TriggerEvent('zweazelnews:client:openArticleEditor')
        end
    },
    {
        id = 'weazel_interview',
        label = 'Mode Interview',
        icon = 'comments',
        onSelect = function()
            TriggerEvent('zweazelnews:client:toggleInterviewMode')
        end
    }
}

-- Animation Settings
Config.Animations = {
    harvest = {
        dict = 'amb@prop_human_bum_bin@idle_b',
        anim = 'idle_d',
        flag = 1
    },
    crafting = {
        dict = 'anim@amb@business@coc@coc_unpack_cut@',
        anim = 'fullcut_cycle_v1_cokecutter',
        flag = 1
    },
    camera = {
        dict = 'missfinale_c2mcs_1',
        anim = 'fin_c2_mcs_1_camman',
        flag = 49
    },
    microphone = {
        dict = 'anim@mp_player_intcelebrationmale@mic_chug',
        anim = 'mic_chug',
        flag = 49
    },
    notepad = {
        dict = 'amb@world_human_clipboard@male@idle_a',
        anim = 'idle_a',
        flag = 49
    }
}

-- Performance Settings
Config.Performance = {
    targetRefreshRate = 1000, -- Refresh ox_target every 1 second
    maxNPCsToCheck = 50, -- Max NPCs to check at once
    maxRenderDistance = 100.0, -- Max distance to render DUI elements
    enableDebug = false -- Set true for debug prints
}

-- Blip Colors Reference:
-- 0 = White, 1 = Red, 2 = Green, 3 = Blue, 4 = Yellow, 5 = Purple
-- 6 = Orange, 7 = Brown, 8 = Pink, 25 = Dark Red, 26 = Dark Green
