local wepSkill = {}

-- Ordered by skill-level unlock on HorizonXI. Includes common + quest/relic where relevant.
local skillMaps = {
    ['Axe'] = {
        'Raging Axe',
        'Smash Axe',
        'Gale Axe',
        'Avalanche Axe',
        'Spinning Axe',
        'Rampage',
        'Calamity',
        'Mistral Axe',
        'Decimation',
    },
    ['Scythe'] = {
        'Slice',
        'Dark Harvest',
        'Shadow of Death',
        'Nightmare Scythe',
        'Spinning Scythe',
        'Vorpal Scythe',
        'Guillotine',
        'Cross Reaper',
        'Spiral Hell',
    },
    ['Sword'] = {
        'Fast Blade',
        'Burning Blade',
        'Red Lotus Blade',
        'Flat Blade',
        'Shining Blade',
        'Seraph Blade',
        'Circle Blade',
        'Spirits Within',
        'Vorpal Blade',
        'Swift Blade',
        'Savage Blade',
    },
    ['Club'] = {
        'Shining Strike',
        'Starlight',
        'Brainshaker',
        'Seraph Strike',
        'Moonlight',
        'Skullbreaker',
        'True Strike',
        'Judgment',
        'Hexa Strike',
        'Black Halo',
    },
    ['Staff'] = {
        'Heavy Swing',
        'Rock Crusher',
        'Earth Crusher',
        'Starburst',
        'Sunburst',
        'Shell Crusher',
        'Full Swing',
        'Spirit Taker',
        'Retribution',
    },
    ['Dagger'] = {
        'Wasp Sting',
        'Gust Slash',
        'Shadowstitch',
        'Viper Bite',
        'Cyclone',
        'Energy Steal',
        'Energy Drain',
        'Dancing Edge',
        'Shark Bite',
        'Evisceration',
    },
    ['Hand-to-Hand'] = {
        'Combo',
        'Shoulder Tackle',
        'One Inch Punch',
        'Backhand Blow',
        'Raging Fists',
        'Spinning Attack',
        'Howling Fist',
        'Dragon Kick',
        'Asuran Fists',
    },
}

-- Explicit name -> skill type. Case-insensitive. Add more as needed.
local nameToSkill = {
    -- Daggers (examples from your sets + common)
    ['kingdom dagger'] = 'Dagger',
    ['federation knife'] = 'Dagger',
    ['federation kukri'] = 'Dagger',
    ['bone knife'] = 'Dagger',
    ['bone knife +1'] = 'Dagger',
    ['corrosive baselard'] = 'Dagger',
    ['decurion\'s dagger'] = 'Dagger',
    ['small sword'] = 'Dagger', -- some low-level "swords" are actually daggers
    ['bronze dagger'] = 'Dagger',
    ['brass dagger'] = 'Dagger',
    ['baselard'] = 'Dagger',
    ['kukri'] = 'Dagger',

    -- Staves
    ['earth staff'] = 'Staff',
    ['dragon staff'] = 'Staff',
    ['yew wand +1'] = 'Club', -- wands are clubs
    ['solid wand'] = 'Club',
    ['rose wand +1'] = 'Club',
    ['holly staff'] = 'Staff',
    ['ash staff'] = 'Staff',
    ['oak staff'] = 'Staff',
    ['elm staff'] = 'Staff',
    ['fire staff'] = 'Staff',
    ['water staff'] = 'Staff',
    ['wind staff'] = 'Staff',
    ['ice staff'] = 'Staff',
    ['thunder staff'] = 'Staff',
    ['light staff'] = 'Staff',
    ['dark staff'] = 'Staff',
    ['terra\'s staff'] = 'Staff',

    -- Clubs (wands, hammers, maces, etc.)
    ['club'] = 'Club',
    ['club hammer'] = 'Club',
    ['warhammer'] = 'Club',
    ['maul'] = 'Club',
    ['blessed hammer'] = 'Club',
    ['yew wand'] = 'Club',
    ['solid wand'] = 'Club',
    ['maple wand'] = 'Club',

    -- Axes
    ['brass axe'] = 'Axe',
    ['brass axe +1'] = 'Axe',
    ['bronze axe'] = 'Axe',
    ['orcish axe'] = 'Axe',
    ['tomahawk'] = 'Axe',
    ['tabar'] = 'Axe',
    ['tabarzin'] = 'Axe',

    -- Scythes
    ['scythe'] = 'Scythe',
    ['bone scythe'] = 'Scythe',
    ['falcastra'] = 'Scythe',
    ['plantreaper'] = 'Scythe',

    -- Swords
    ['fencing degen'] = 'Sword',
    ['centurion\'s sword'] = 'Sword',
    ['short sword'] = 'Sword',
    ['sword'] = 'Sword',

    -- Hand-to-Hand
    ['cesti'] = 'Hand-to-Hand',
    ['lizard cesti'] = 'Hand-to-Hand',
    ['san d\'orian cesti'] = 'Hand-to-Hand',
    ['republic cesti'] = 'Hand-to-Hand',
    ['federation cesti'] = 'Hand-to-Hand',
}

local function normalize(name)
    if not name then return '' end
    return name:lower():gsub('^%s+', ''):gsub('%s+$', '')
end

local function getSkillFromName(name)
    local key = normalize(name)
    if nameToSkill[key] then
        return nameToSkill[key]
    end

    -- Fallback partial matches (order matters — more specific first)
    if key:find('dagger') or key:find('knife') or key:find('baselard') or key:find('kukri') or key:find('kris') or key:find('jambiya') then
        return 'Dagger'
    end
    if key:find('staff') or key:find('pole') then
        return 'Staff'
    end
    if key:find('axe') then return 'Axe' end
    if key:find('scythe') then return 'Scythe' end
    if key:find('sword') or key:find('rapier') or key:find('degen') then return 'Sword' end
    if key:find('club') or key:find('hammer') or key:find('maul') or key:find('mace') or key:find('wand') or key:find('rod') or key:find('cudgel') then
        return 'Club'
    end
    if key:find('cesti') or key:find('knuckles') or key:find('caestus') then
        return 'Hand-to-Hand'
    end

    return nil
end

local function getEquippedWeaponSkill()
    local main = gData.GetEquipment().Main
    if not main or not main.Name or main.Name == '' then
        return nil, nil
    end

    local skill = getSkillFromName(main.Name)
    return skill, main.Name
end

function wepSkill.use(index)
    index = tonumber(index)
    if not index or index < 1 then
        print('Usage: /WepSkill <number>  (e.g. /WepSkill 1)')
        return
    end

    local skill, weaponName = getEquippedWeaponSkill()
    if not skill then
        print('Could not determine weapon type for: ' .. tostring(weaponName or 'none'))
        print('Add the exact name to the nameToSkill table in common/WepSkill.lua if needed.')
        return
    end

    local list = skillMaps[skill]
    if not list then
        print('No weaponskill map defined for skill: ' .. tostring(skill))
        return
    end

    local wsName = list[index]
    if not wsName then
        print(string.format('Only %d weaponskills defined for %s.', #list, skill))
        return
    end

    print(string.format('Firing %s (%s #%d) [weapon: %s]', wsName, skill, index, weaponName))
    AshitaCore:GetChatManager():QueueCommand(1, '/ws "' .. wsName .. '" <t>')
end

return wepSkill
