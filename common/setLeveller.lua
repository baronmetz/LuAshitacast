local setLeveller = {};

function setLeveller.getLevelledSet(player, set)
    if (player.MainJobLevel == player.MainJobSync) then
        return set
    elseif (player.MainJobSync >= 70) then
        return set .. 70;
    elseif (player.MainJobSync >= 60) then
        return set .. 60;
    elseif (player.MainJobSync >= 50) then
        return set .. 50;
    elseif (player.MainJobSync >= 40) then
        return set .. 40;
    elseif (player.MainJobSync >= 30) then
        return set .. 30;
    elseif (player.MainJobSync >= 20) then
        return set .. 20;
    elseif (player.MainJobSync >= 10) then
        return set .. 10;
    else
        return set;
    end
end

local function debugPrint(...)
    if gSettings.Debug then
        print(...)
    end
end

local warnedMissing = {}

local function warnMissingOnce(setName)
    if warnedMissing[setName] then return end
    warnedMissing[setName] = true
    print(chat.header('SetLeveller: ') .. chat.message('Set not found: ') .. chat.message(setName))
end

local TP_LOCK = 300

function setLeveller.shouldLockWeapons(player)
    player = player or gData.GetPlayer()
    if not player then return false end
    return (player.TP or 0) >= TP_LOCK
end

local weaponSlots = {
    main = true,
    sub = true,
    range = true,
}

local displacingAmmo = {
    ['Sweet Sachet'] = true,
    ['Hedgehog Bomb'] = true,
    ['Holy Ampulla'] = true,
    ['Imperial Egg'] = true,
}

function hasRangeWeapon()
    local currentRange = gData.GetEquipment().Range
    local hasRangeWeapon = currentRange and currentRange.Name and currentRange.Name ~= '';
    return hasRangeWeapon;
end

-- Copy a set without Main/Sub/Range (or displacing ammo) so EquipSet cannot wipe TP
function setLeveller.withoutWeapons(set)
    if not set then return set end
    local copy = {}
    for k, v in pairs(set) do
        local key = k:lower();
        --skip swapping main sub or range weapons
        if (weaponSlots[key]) then
            -- skip
        -- skip swapping ammo if it would displace a ranged weapon
        elseif (hasRangeWeapon() and key == 'ammo' and displacingAmmo[v]) then
            -- skip
        else
            copy[k] = v
        end
    end
    return copy
end

function setLeveller.equipLevelSet(player, set, sets)
    local levelledSet = setLeveller.getLevelledSet(player, set);

    local gear = sets[levelledSet]
    if not gear then
        warnMissingOnce(levelledSet)
        gear = sets[set];
        if not gear then
            warnMissingOnce(set)
            return
        end
    end

    if setLeveller.shouldLockWeapons(player) then
        gear = setLeveller.withoutWeapons(gear)
    end

    if (levelledSet ~= currentSet) then
        debugPrint(chat.header('Equipment Change:') .. chat.message(levelledSet));
        currentSet = levelledSet;
    end
    gFunc.EquipSet(gear);
end

function setLeveller.equipInterimLevelSet(player, set, sets, delay)
    local levelledSet = setLeveller.getLevelledSet(player, set);
    
    local gear = sets[levelledSet]
    if not gear then return end

    if setLeveller.shouldLockWeapons(player) then
        gear = setLeveller.withoutWeapons(gear)
    end

    debugPrint(chat.header('Interim Equipment Change:') .. chat.message(levelledSet) .. chat.message(' for ' .. delay .. 's.'));
    gFunc.SetMidDelay(delay);
    gFunc.InterimEquipSet(gear);
end

function setLeveller.equipItem(location, item)
    if (setLeveller.shouldLockWeapons()) then
        local l = location:lower();
        if (weaponSlots[l] or (hasRangeWeapon() and l == 'ammo' and displacingAmmo[item])) then
            return;
        end;
    end

    local slot = gData.GetEquipment()[location]
    local current = slot and slot.Name or nil
    if current ~= item then
        debugPrint(chat.header('Equipment Change:') .. chat.message(item));
        gFunc.Equip(location, item);
    end
end

function setLeveller.equipInterimItem(location, item, delay)
    if (setLeveller.shouldLockWeapons()) then
        local l = location:lower();
        if (weaponSlots[l] or (hasRangeWeapon() and l == 'ammo' and displacingAmmo[item])) then
            return;
        end;
    end
    debugPrint(chat.header('Interim Equipment Change:') .. chat.message(item) .. chat.message(' for ' .. delay .. 's.'));
    gFunc.SetMidDelay(delay);
    gFunc.InterimEquip(location, item);
end

function setLeveller.tempEquipSet(args, sets)
    if not args or not args[2] then
        print("Usage: /tempEquipSet <SetName> [seconds]");
        return;
    end

    local player = gData.GetPlayer();
    if not player then return; end

    local setName = args[2];
    local seconds = tonumber(args[3]) or 10;

    if not args[3] then
        print("No time entered, defaulting to 10s");
    end

    local levelledSet = setLeveller.getLevelledSet(player, setName);
    local gear = sets[levelledSet];
    if not gear then
        gear = sets[setName];
    end
    gFunc.LockSet(gear, seconds);
end

function setLeveller.harvest(sets)
    local target = gData.GetTarget()
    if not target or not target.Name then
        print("No target.")
        return
    end

    local name = target.Name
    local tool

    if name == "Harvesting Point" then
        tool = "Sickle"
    elseif name == "Logging Point" then
        tool = "Hatchet"
    elseif name == "Mining Point" or name == "Excavation Point" then
        tool = "Pickaxe"
    else
        print("Not a gathering point: " .. name)
        return
    end

    -- Equip Harvesting set (level-synced) and lock it briefly
    local player = gData.GetPlayer();
    local gear = sets['Harvest'];
    gFunc.LockSet(gear, 30);

    -- Use the tool on the current target
    AshitaCore:GetChatManager():QueueCommand(500, '/item "' .. tool .. '" <t>')
end

function setLeveller.fish(sets)
    -- Equip Harvesting set (level-synced) and lock it briefly
    local player = gData.GetPlayer();
    local gear = sets['Fish'];
    gFunc.LockSet(gear, 300);

    -- Use the tool on the current target
    AshitaCore:GetChatManager():QueueCommand(1000, '/fish');
end

function setLeveller.bigFish(sets)
    -- Equip Harvesting set (level-synced) and lock it briefly
    local player = gData.GetPlayer();
    local gear = sets['BigFish'];
    gFunc.LockSet(gear, 300);

    -- Use the tool on the current target
    AshitaCore:GetChatManager():QueueCommand(1000, '/fish');
end

return setLeveller;