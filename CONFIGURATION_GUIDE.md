# ⚙️ Weazel News - Configuration Guide

## 📍 Step-by-Step Configuration

### 1. Basic Setup

#### Set Your Server Locale
Open `config.lua` and set your language:
```lua
Config.Locale = 'fr' -- or 'en'
```

#### Configure Job Name
If you want to use a different job name:
```lua
Config.JobName = 'reporter' -- Change if needed
Config.RequiredJobGrade = 0 -- Minimum grade to access features
```

---

### 2. Discord Integration

#### Setup Webhook
1. Go to your Discord server
2. Edit channel > Integrations > Webhooks > New Webhook
3. Copy the webhook URL
4. Paste in `config.lua`:

```lua
Config.DiscordWebhook = 'https://discord.com/api/webhooks/YOUR_WEBHOOK_HERE'
```

#### Customize Discord Messages
```lua
Config.DiscordColor = 15158332 -- Decimal color code (red = 15158332)
Config.DiscordFooter = 'Weazel News - Breaking News'
Config.DiscordLogo = 'https://i.imgur.com/YourLogo.png' -- Upload logo to imgur
```

**Color Reference:**
- Red: `15158332`
- Blue: `3447003`
- Green: `3066993`
- Yellow: `16776960`
- Purple: `10181046`

---

### 3. Harvest Locations

#### Find Coordinates
1. Go in-game to your desired location
2. Type `/getcoords` or use a coords script
3. Update `config.lua`:

```lua
Config.HarvestLocations = {
    {
        name = 'paper_harvest',
        coords = vector3(X, Y, Z), -- Your coordinates here
        -- ... rest of config
    }
}
```

#### Recommended Locations

**Paper Harvest** (Office/Shop):
- Legion Square Office: `vector3(216.91, -810.15, 30.73)`
- City Hall: `vector3(-545.23, -204.75, 38.22)`
- Post OP: `vector3(78.90, 112.45, 81.17)`

**Ink Harvest** (Industrial):
- Textile City: `vector3(206.91, -810.15, 30.73)`
- La Mesa Factory: `vector3(716.84, -962.05, 30.40)`
- El Burro Heights: `vector3(1275.38, -1710.28, 54.77)`

**Crafting** (Weazel News HQ):
- Main Building: `vector3(-598.61, -929.83, 23.86)`
- Parking Entrance: `vector3(-589.93, -930.02, 23.86)`

#### Customize Harvest Settings

```lua
{
    item = 'paper',
    amount = {min = 1, max = 3}, -- Random amount per harvest
    duration = 5000, -- Time in milliseconds (5000 = 5 seconds)
    cooldown = 2000 -- Wait time between harvests (2000 = 2 seconds)
}
```

---

### 4. Crafting Configuration

#### Adjust Recipes

```lua
Config.CraftingRecipes = {
    {
        name = 'newspaper',
        label = 'Journal Weazel News',
        duration = 8000, -- Crafting time
        requires = {
            {item = 'paper', amount = 5}, -- Materials needed
            {item = 'ink', amount = 2}
        },
        produces = {
            item = 'newspaper',
            amount = 1 -- How many newspapers per craft
        }
    }
}
```

**Economy Tips:**
- More materials = higher value newspapers
- Longer duration = more realistic RP
- Consider your server's economy

---

### 5. Selling Configuration

#### Price Settings

```lua
Config.SellNewspaper = {
    price = {min = 50, max = 150}, -- Random price range
    cooldown = 60000, -- Player cooldown (1 minute)
    globalCooldown = 5000, -- Server cooldown (5 seconds)
    maxDistance = 3.0, -- Interaction distance
    acceptChance = 80, -- 80% chance NPC buys (100 = always)
}
```

**Balance Tips:**
- Higher prices = more profit but harder to balance
- Cooldowns prevent farming
- Lower acceptChance = more RP interaction

#### NPC Blacklist

Add peds that shouldn't buy newspapers:
```lua
Config.NPCBlacklist = {
    [`s_m_y_cop_01`] = true, -- Police
    [`s_f_y_cop_01`] = true,
    [`your_custom_ped`] = true,
}
```

---

### 6. Props Configuration

#### Adjust Prop Placement

If props don't attach correctly:

```lua
Config.Props = {
    camera = {
        model = 'prop_v_cam_01',
        bone = 28422, -- Right hand bone
        offset = vector3(0.0, 0.0, 0.0), -- X, Y, Z offset
        rotation = vector3(0.0, 0.0, 0.0) -- Pitch, Roll, Yaw
    }
}
```

**Common Bones:**
- Right Hand: `28422`
- Left Hand: `60309`
- Head: `31086`

**Adjustment Tips:**
- Increase X = move right
- Increase Y = move forward
- Increase Z = move up
- Adjust rotation for proper angle

---

### 7. Camera DUI Settings

#### Basic Configuration

```lua
Config.CameraDUI = {
    enabled = true,
    bannerText = 'WEAZEL NEWS - BREAKING NEWS',
    flashDuration = 500, -- Animation speed
    recordingIndicator = true -- Show REC indicator
}
```

#### Disable Features

To disable camera overlay:
```lua
Config.CameraDUI.enabled = false
```

---

### 8. Article Publishing

#### Settings

```lua
Config.Articles = {
    cooldown = 300000, -- 5 minutes between articles
    maxTitleLength = 100,
    maxContentLength = 1000,
    notifyAllPlayers = true, -- All players get notification
    sendToDiscord = true, -- Send to Discord
    requiresApproval = false -- Boss approval (future feature)
}
```

**Server Rules:**
- Shorter cooldown = more news but potential spam
- Longer content = better RP but more time to write
- notifyAllPlayers = great for RP but can be annoying if spammed

---

### 9. Radial Menu

#### Default Key Binding

```lua
-- In client/radial.lua
RegisterKeyMapping('weazelnews', _L('open_menu'), 'keyboard', 'F6')
```

Change `'F6'` to any key:
- `'F5'`, `'F7'`, `'F8'`, etc.
- `'E'`, `'X'`, etc. (not recommended - conflicts)

#### Customize Menu Items

In `config.lua`, modify:
```lua
Config.RadialMenu = {
    {
        id = 'weazel_camera',
        label = 'Sortir Caméra',
        icon = 'video', -- Font Awesome icon name
        onSelect = function()
            TriggerEvent('zweazelnews:client:toggleCamera')
        end
    },
    -- Add more items here
}
```

---

### 10. Performance Optimization

#### Settings

```lua
Config.Performance = {
    targetRefreshRate = 1000, -- ox_target refresh (ms)
    maxNPCsToCheck = 50, -- Max NPCs to scan
    maxRenderDistance = 100.0, -- Max distance for DUI
    enableDebug = false -- Set true for debug logs
}
```

**For Low-End Servers:**
- Increase `targetRefreshRate` to 2000
- Decrease `maxNPCsToCheck` to 25
- Decrease `maxRenderDistance` to 50.0

**For High-End Servers:**
- Keep defaults or decrease for better responsiveness

---

### 11. Animations

#### Customize Animations

```lua
Config.Animations = {
    harvest = {
        dict = 'amb@prop_human_bum_bin@idle_b',
        anim = 'idle_d',
        flag = 1
    }
}
```

Find animations:
- Use DurtyFree's animation list
- Test in-game: `/anim [dict] [anim]`

---

### 12. Notifications

#### Settings

```lua
Config.NotificationDuration = 8000 -- 8 seconds
Config.NotificationPosition = 'top-right'
```

**Positions:**
- `'top'`
- `'top-right'`
- `'top-left'`
- `'bottom'`
- `'bottom-right'`
- `'bottom-left'`

---

## 🧪 Testing Your Configuration

### Test Checklist

1. ✅ Restart server/resource
2. ✅ Give yourself reporter job: `/setjob [your_id] reporter 0`
3. ✅ Check if blips appear on map
4. ✅ Test harvest at locations
5. ✅ Test crafting
6. ✅ Test selling to NPCs
7. ✅ Test camera overlay (F6 > Sortir Caméra)
8. ✅ Test article publishing (F6 > Publier Article)
9. ✅ Check Discord webhook receives messages
10. ✅ Test all props (camera, mic, carnet)

### Debug Mode

Enable debugging:
```lua
Config.Performance.enableDebug = true
```

Check console (F8) for:
- `[Weazel News] Client started`
- `[Weazel News] Server started`
- `[Weazel News] Job updated`
- Harvest/craft/sell logs

---

## 🔧 Common Configuration Issues

### Blips Not Showing
```lua
-- Make sure enabled = true
blip = {
    enabled = true, -- This must be true
    sprite = 478,
    color = 0,
    scale = 0.7
}
```

### Items Not Being Added
1. Check ox_inventory is started before zweazelnews
2. Verify items are in `ox_inventory/data/items.lua`
3. Restart ox_inventory: `/restart ox_inventory`

### Props Not Attaching
1. Adjust offset and rotation in Config.Props
2. Test different bone IDs
3. Make sure model exists in game

### Discord Not Working
1. Verify webhook URL is correct
2. Check webhook isn't deleted in Discord
3. Test webhook with Postman/Insomnia
4. Check server console for errors

---

## 📝 Recommended Server Settings

### Economy Balanced

```lua
-- Harvest
amount = {min = 1, max = 3}

-- Crafting
requires = {
    {item = 'paper', amount = 5},
    {item = 'ink', amount = 2}
}

-- Selling
price = {min = 50, max = 150}
acceptChance = 80
```

### High Economy

```lua
-- Harvest
amount = {min = 2, max = 5}

-- Crafting
requires = {
    {item = 'paper', amount = 3},
    {item = 'ink', amount = 1}
}

-- Selling
price = {min = 100, max = 300}
acceptChance = 90
```

### Strict RP

```lua
-- Harvest
amount = {min = 1, max = 2}
duration = 10000 -- 10 seconds
cooldown = 5000 -- 5 seconds

-- Crafting
requires = {
    {item = 'paper', amount = 10},
    {item = 'ink', amount = 5}
}
duration = 15000 -- 15 seconds

-- Selling
price = {min = 30, max = 80}
acceptChance = 60 -- More rejections = more RP
cooldown = 120000 -- 2 minutes
```

---

## 🎯 Quick Config Templates

Copy and paste these into your `config.lua` for quick setup:

### Template 1: Fast-Paced Server
```lua
Config.SellNewspaper.cooldown = 30000 -- 30 seconds
Config.Articles.cooldown = 180000 -- 3 minutes
Config.SellNewspaper.acceptChance = 90
```

### Template 2: Realistic RP Server
```lua
Config.SellNewspaper.cooldown = 300000 -- 5 minutes
Config.Articles.cooldown = 600000 -- 10 minutes
Config.SellNewspaper.acceptChance = 70
```

---

Need more help? Check the main README.md or server console logs!
