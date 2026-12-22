local wepSkill = {}

-- Ordered by skill-level unlock on HorizonXI.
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
    ['Great Axe'] = {
        'Shield Break',
        'Iron Tempest',
        'Sturmwind',
        'Armor Break',
        'Keen Edge',
        'Weapon Break',
        'Raging Rush',
        'Full Break',
        'Steel Cyclone',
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
    ['Great Sword'] = {
        'Hard Slash',
        'Power Slash',
        'Frostbite',
        'Freezebite',
        'Shockwave',
        'Crescent Moon',
        'Sickle Moon',
        'Spinning Slash',
        'Ground Strike',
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
    ['Polearm'] = {
        'Double Thrust',
        'Thunder Thrust',
        'Raiden Thrust',
        'Leg Sweep',
        'Penta Thrust',
        'Vorpal Thrust',
        'Skewer',
        'Wheeling Thrust',
        'Impulse Drive',
    },
    ['Katana'] = {
        'Blade: Rin',
        'Blade: Retsu',
        'Blade: Teki',
        'Blade: To',
        'Blade: Chi',
        'Blade: Ei',
        'Blade: Jin',
        'Blade: Ten',
        'Blade: Ku',
    },
    ['Great Katana'] = {
        'Tachi: Enpi',
        'Tachi: Hobaku',
        'Tachi: Goten',
        'Tachi: Kagero',
        'Tachi: Jinpu',
        'Tachi: Koki',
        'Tachi: Yukikaze',
        'Tachi: Gekko',
        'Tachi: Kasha',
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

-- Explicit name -> skill type. Case-insensitive. Partial matching is used as fallback.
local nameToSkill = {
    -- (Previous explicit entries can stay; partial matching covers most cases.)
    -- Add highly ambiguous ones here if needed.
    ['kingdom dagger'] = 'Dagger',
    ['federation knife'] = 'Dagger',
    ['bone knife +1'] = 'Dagger',
    ['corrosive baselard'] = 'Dagger',
    ['earth staff'] = 'Staff',
    ['dragon staff'] = 'Staff',
    ['yew wand +1'] = 'Club',
    ['brass axe +1'] = 'Axe',
    ['fencing degen'] = 'Sword',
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

    -- Fallback partial matches (more specific patterns first)
    if key:find('dagger') or key:find('knife') or key:find('baselard') or key:find('kukri') or key:find('kris') or key:find('jambiya') then
        return 'Dagger'
    end
    if key:find('great sword') or key:find('greatsword') or key:find('claymore') or key:find('falx') or key:find('zweihander') or key:find('flamberge') or key:find('nagan') then
        return 'Great Sword'
    end
    if key:find('great axe') or key:find('greataxe') or key:find('voulge') or key:find('bhuj') or key:find('bravura') then
        return 'Great Axe'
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
    if key:find('lance') or key:find('halberd') or key:find('spear') or key:find('trident') or key:find('partisan') or key:find('yari') or key:find('polearm') then
        return 'Polearm'
    end
    if key:find('katana') or key:find('kodachi') or key:find('kunai') or key:find('shinobi') then
        return 'Katana'
    end
    if key:find('tachi') or key:find('great katana') or key:find('nodachi') or key:find('uchigatana') then
        return 'Great Katana'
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
