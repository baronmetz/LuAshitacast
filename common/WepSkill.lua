local wepSkill = {}

-- Ordered by typical skill-level unlock. Extend as needed.
-- Keys must match the Skill string returned by Ashita item resources.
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

local function getEquippedWeaponSkill()
    local main = gData.GetEquipment().Main
    if not main or not main.Id or main.Id == 0 then
        return nil
    end

    local item = AshitaCore:GetResourceManager():GetItemById(main.Id)
    if not item or not item.Skill then
        return nil
    end

    return item.Skill
end

function wepSkill.use(index)
    index = tonumber(index)
    if not index or index < 1 then
        print('Usage: /WepSkill <number>  (e.g. /WepSkill 1)')
        return
    end

    local skill = getEquippedWeaponSkill()
    if not skill then
        print('No weapon equipped or could not determine skill type.')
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

    print(string.format('Firing %s (%s #%d)', wsName, skill, index))
    AshitaCore:GetChatManager():QueueCommand(1, '/ws "' .. wsName .. '" <t>')
end

return wepSkill
