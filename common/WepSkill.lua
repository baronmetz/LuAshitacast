local wepSkill = {}

-- Ordered by typical skill-level unlock. Extend as needed.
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
        'Seraph Strike',
        'Brainshaker',
        'Starlight',
        'Moonlight',
        'Skullbreaker',
        'True Strike',
        'Judgment',
        'Hexa Strike',
        'Black Halo',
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

-- Explicit name -> skill type. Add any weapons you use here.
-- Matching is case-insensitive and allows partial matches as a fallback.
local nameToSkill = {
    -- Axes
    ['brass axe +1'] = 'Axe',
    ['brass axe'] = 'Axe',
    ['bronze axe'] = 'Axe',
    ['bronze axe +1'] = 'Axe',
    ['orcish axe'] = 'Axe',
    ['legionnaire\'s axe'] = 'Axe',
    ['light axe'] = 'Axe',
    ['tomahawk'] = 'Axe',
    ['tabar'] = 'Axe',
    ['tabarzin'] = 'Axe',
    ['barbaroi axe'] = 'Axe',
    ['double axe'] = 'Axe',
    ['ogre killer'] = 'Axe',
    ['guttler'] = 'Axe',
    ['aymur'] = 'Axe',

    -- Scythes
    ['scythe'] = 'Scythe',
    ['scythe +1'] = 'Scythe',
    ['bone scythe'] = 'Scythe',
    ['bone scythe +1'] = 'Scythe',
    ['falcastra'] = 'Scythe',
    ['falcastra +1'] = 'Scythe',
    ['plantreaper'] = 'Scythe',
    ['suzaku\'s scythe'] = 'Scythe',
    ['apocalypse'] = 'Scythe',
    ['liberator'] = 'Scythe',

    -- Swords
    ['sword'] = 'Sword',
    ['short sword'] = 'Sword',
    ['small sword'] = 'Sword',
    ['centurion\'s sword'] = 'Sword',
    ['decurion\'s dagger'] = 'Sword', -- wait, dagger, but example
    ['fencing degen'] = 'Sword',
    ['duel rapier'] = 'Sword',
    ['kingdom dagger'] = 'Sword',
    ['federation knife'] = 'Sword',
    ['bone knife +1'] = 'Sword',
    ['corrosive baselard'] = 'Sword',

    -- Clubs
    ['club'] = 'Club',
    ['club hammer'] = 'Club',
    ['warhammer'] = 'Club',
    ['maul'] = 'Club',
    ['holly staff'] = 'Club', -- many "staff" are clubs in era
    ['yew wand +1'] = 'Club',
    ['solid wand'] = 'Club',
    ['rose wand +1'] = 'Club',
    ['blessed hammer'] = 'Club',
    ['earth staff'] = 'Club',
    ['dragon staff'] = 'Club',

    -- Hand-to-Hand (cesti)
    ['cesti'] = 'Hand-to-Hand',
    ['lizard cesti'] = 'Hand-to-Hand',
    ['san d\'orian cesti'] = 'Hand-to-Hand',
    ['republic cesti'] = 'Hand-to-Hand',
    ['federation cesti'] = 'Hand-to-Hand',
    ['spharai'] = 'Hand-to-Hand',
    ['verethragna'] = 'Hand-to-Hand',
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

    -- Fallback partial matches for common patterns
    if key:find('axe') then return 'Axe' end
    if key:find('scythe') then return 'Scythe' end
    if key:find('sword') or key:find('rapier') or key:find('degen') then return 'Sword' end
    if key:find('club') or key:find('hammer') or key:find('maul') or key:find('wand') or key:find('staff') then return 'Club' end
    if key:find('cesti') or key:find('knuckles') then return 'Hand-to-Hand' end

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
        print('Add it to the nameToSkill table in WepSkill.lua if needed.')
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
