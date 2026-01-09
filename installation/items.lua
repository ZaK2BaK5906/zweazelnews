-- ████████████████████████████████████████████████████████████████████████████████
-- █ ZWEAZELNEWS - ITEMS FOR OX_INVENTORY
-- █ Add these items to your ox_inventory/data/items.lua file
-- ████████████████████████████████████████████████████████████████████████████████

['paper'] = {
    label = 'Papier',
    weight = 10,
    stack = true,
    close = true,
    description = 'Papier pour fabriquer des journaux',
    client = {
        image = 'paper.png',
    }
},

['ink'] = {
    label = 'Encre',
    weight = 50,
    stack = true,
    close = true,
    description = 'Encre d\'imprimerie pour fabriquer des journaux',
    client = {
        image = 'ink.png',
    }
},

['newspaper'] = {
    label = 'Journal Weazel News',
    weight = 100,
    stack = true,
    close = true,
    description = 'Un journal Weazel News contenant les dernières actualités',
    client = {
        image = 'newspaper.png',
    }
},

-- ████████████████████████████████████████████████████████████████████████████████
-- █ NOTES:
-- █ - Make sure to add corresponding images to ox_inventory/web/images/
-- █ - Images should be named: paper.png, ink.png, newspaper.png
-- █ - Recommended image size: 512x512 pixels
-- ████████████████████████████████████████████████████████████████████████████████
