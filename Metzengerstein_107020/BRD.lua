local synthFunc = gFunc.LoadFile('common/synth.lua');
local resistFunc = gFunc.LoadFile('common/resist.lua');
local setLeveller = gFunc.LoadFile('common/setLeveller.lua');
local delayCalculator = gFunc.LoadFile('common/delayCalculator.lua');
local weatherFunc = gFunc.LoadFile('common/weather.lua');
local spellInfo = gFunc.LoadFile('common/spellinfo.lua');
local canCast = gFunc.LoadFile('common/canCast.lua');
local aketon = gFunc.LoadFile('common/aketoncheck.lua');
local practiceBRD = gFunc.LoadFile('common/brd/practiceBRD.lua');
local staffTable = gFunc.LoadFile('common/staffTable.lua');
local quoter = gFunc.LoadFile('common/quoter.lua');

local idleSets      = gFunc.LoadFile('Metzengerstein_107020/sets/brd/idle.lua');
local restSets      = gFunc.LoadFile('Metzengerstein_107020/sets/brd/rest.lua');
local engagedSets   = gFunc.LoadFile('Metzengerstein_107020/sets/brd/engaged.lua');
local interruptSets = gFunc.LoadFile('Metzengerstein_107020/sets/brd/interrupt.lua');
local instrumentSets = gFunc.LoadFile('Metzengerstein_107020/sets/brd/instruments.lua');

local intEnfeebleSets = gFunc.LoadFile('Metzengerstein_107020/sets/brd/INTEnfeeble.lua');
local mndEnfeebleSets = gFunc.LoadFile('Metzengerstein_107020/sets/brd/MNDEnfeeble.lua');
local cureSets        = gFunc.LoadFile('Metzengerstein_107020/sets/brd/cure.lua');
local divineSets      = gFunc.LoadFile('Metzengerstein_107020/sets/brd/divine.lua');
local stoneskinSets   = gFunc.LoadFile('Metzengerstein_107020/sets/brd/stoneskin.lua');
local fastCastSets    = gFunc.LoadFile('Metzengerstein_107020/sets/brd/fastCast.lua');

local resistWaterSets = gFunc.LoadFile('Metzengerstein_107020/sets/resists/water.lua');

local commonSets = gFunc.LoadFile('common/sets/commonSets.lua');

local profile = {};
local sets = {
};

local function merge(target, source)
    for k, v in pairs(source) do
        target[k] = v;
    end
end

merge(sets, idleSets);
merge(sets, restSets);
merge(sets, engagedSets);
merge(sets, interruptSets);
merge(sets, instrumentSets);

merge(sets, intEnfeebleSets);
merge(sets, mndEnfeebleSets);
merge(sets, cureSets);
merge(sets, divineSets);
merge(sets, stoneskinSets);
merge(sets, fastCastSets);

merge(sets, resistWaterSets);
merge(sets, commonSets);

local fastCast = 0;
profile.Sets = sets;

profile.Packer = {
};

function protect(cmd)
    local tier = 1;
    local player = gData.GetPlayer();
    local playerLevel = player.MainJobSync;
    if (cmd == 'protectra') then
        playerLevel = playerLevel / 2;
    end

    if (playerLevel >= 63) then tier = 4;
    elseif (playerLevel >= 47) then tier = 3;
    elseif (playerLevel >= 27) then tier = 2;
    end

    local spellName = cmd ..  tier;
    AshitaCore:GetChatManager():QueueCommand(1, '/ma ' .. spellName);  -- Or <me> / <stpt> etc.
end

function shell(cmd)
    local tier = 1;
    local player = gData.GetPlayer();
    local playerLevel = player.MainJobSync;
    if (cmd == 'shellra') then
        playerLevel = playerLevel / 2;
    end

    if (playerLevel >= 68) then tier = 4;
    elseif (playerLevel >= 57) then tier = 3;
    elseif (playerLevel >= 37) then tier = 2;
    end

    local spellName = cmd ..  tier;
    AshitaCore:GetChatManager():QueueCommand(1, '/ma ' .. spellName);  -- Or <me> / <stpt> etc.
end

function raise(cmd)
    local tier = 1;
    local player = gData.GetPlayer();
    local playerLevel = player.MainJobSync / 2;

    if (playerLevel >= 70) then tier = 3;
    elseif (playerLevel >= 56) then tier = 2;
    end

    local spellName = cmd ..  tier;
    AshitaCore:GetChatManager():QueueCommand(1, '/ma ' .. spellName);  -- Or <me> / <stpt> etc.
end

profile.OnLoad = function()
    gSettings.AllowAddSet = true;

    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /protect /lac fwd protect');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /protectra /lac fwd protectra');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /shell /lac fwd shell');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /shellra /lac fwd shellra');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /raise /lac fwd raise');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /reraise /lac fwd reraise');

    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /synth /lac fwd synth');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /resist /lac fwd resist');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /weather /lac fwd weather');

    AshitaCore:GetChatManager():QueueCommand(-1, '/bind H /harvest');
    AshitaCore:GetChatManager():QueueCommand(-1, '/bind G /feesh');

    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /practice /lac fwd practice')
end

profile.OnUnload = function()
    AshitaCore:GetChatManager():QueueCommand(-1, '/unbind H');
    AshitaCore:GetChatManager():QueueCommand(-1, '/unbind G');
end

profile.HandleCommand = function(args)
    if (#args == 0) then return; end

    local cmd = args[1]:lower();
    if (string.match(cmd, 'protect')) then
        protect(cmd);
    end

    if (string.match(cmd, 'shell')) then
        shell(cmd);
    end

    if (string.match(cmd, 'raise')) then
        raise(cmd);
    end

    if (cmd == 'synth') then
        synthFunc.synth(args);
    end

    if (cmd == 'resist') then
        resistFunc.resist(args);
    end

    if (cmd == 'weather') then
        weatherFunc.Show();
    end

    if (cmd == 'harvest') then
        setLeveller.harvest(sets);
    end

    if (cmd == 'feesh') then
        setLeveller.fish(sets);
    end

    if (cmd == 'practice') then
        practiceBRD.handleCommand(args);
    end
end

profile.HandleDefault = function()
    local player = gData.GetPlayer();
    if (player.Status == 'Engaged') then
        setLeveller.equipLevelSet(player, 'Engaged', sets);
    elseif (player.Status == 'Resting') then
        setLeveller.equipLevelSet(player, 'Rest', sets);
    else
        if aketon.isInWindy() then
            setLeveller.equipItem('Body', 'Federation Aketon');
        elseif aketon.isInSandy() then
            setLeveller.equipItem('Body', 'Kingdom Aketon');
        else
            setLeveller.equipLevelSet(player, resistFunc.idleSet, sets);
        end
    end
end

profile.HandleAbility = function()
end

profile.HandleItem = function()
end

profile.HandlePrecast = function()
    local player = gData.GetPlayer();
    local action = gData.GetAction();

    fastCast = 0;
end

profile.HandleMidcast = function()
    local MndDebuffs = T{ 'Slow', 'Paralyze', 'Slow II', 'Paralyze II', 'Addle', 'Addle II' };
    local ElementalDebuffs = T{ 'Burn', 'Rasp', 'Drown', 'Choke', 'Frost', 'Shock' };
    local statusCleaners = T{ 'Erase', 'Paralyna', 'Silena', 'Blindna', 'Poisona', 'Cursna', 'Stona', 'Viruna' };

    local action = gData.GetAction();
    local player = gData.GetPlayer();

    spellInfo.printSpellInfo(action);

    local delay = delayCalculator.calculateDelay(action, fastCast);
    setLeveller.equipInterimLevelSet(player, 'Interrupt', sets, delay);

    if (action.Skill == 'Enfeebling Magic') then
        setLeveller.equipItem('Main', staffTable[action.Element]);
        setLeveller.equipItem('Sub', 'Raptor Strap +1');
        if (MndDebuffs:contains(action.Name)) then
            setLeveller.equipLevelSet(player, 'MNDEnfeeble', sets);
        else
            setLeveller.equipLevelSet(player, 'INTEnfeeble', sets);
        end
    elseif (action.Skill == 'Elemental Magic' or action.Skill == 'Ninjutsu') then
        setLeveller.equipItem('Main', staffTable[action.Element]);
        setLeveller.equipItem('Sub', 'Raptor Strap +1');
        if (action.Element == 'Light') then
            setLeveller.equipLevelSet(player, 'Divine', sets);
        else
            setLeveller.equipLevelSet(player, 'ELM', sets);
        end
    elseif (action.Skill == 'Dark Magic') then
        setLeveller.equipItem('Main', staffTable['Dark']);
        setLeveller.equipItem('Sub', 'Raptor Strap +1');
        setLeveller.equipLevelSet(player, 'Dark', sets);
    elseif (action.Skill == 'Healing Magic') then
        setLeveller.equipItem('Main', staffTable['Light']);
        setLeveller.equipItem('Sub', 'Raptor Strap +1');
        setLeveller.equipLevelSet(player, 'Cure', sets);

        if (statusCleaners:contains(action.Name)) then
            setLeveller.equipItem('Ring2', 'Virology Ring');

            if action.Name == 'Cursna' then
                setLeveller.equipItem('Legs', 'Cleric\'s Pantaln.');
                setLeveller.equipItem('Feet', 'Healer\'s Mitts');
            end
        end
    elseif (action.Skill == 'Divine Magic') then
        setLeveller.equipItem('Main', staffTable['Light']);
        setLeveller.equipItem('Sub', 'Raptor Strap +1');
        setLeveller.equipLevelSet(player, 'Divine', sets);
    end

    if (action.Skill == 'Singing') then
        setLeveller.equipLevelSet(player, 'Singing', sets);
        setLeveller.equipItem('Main', staffTable[action.Element]);
        setLeveller.equipItem('Sub', 'Raptor Strap +1');
    end
    if (action.Type == 'Bard Song') then
        if (string.match(action.Name, 'Minuet')) then
            setLeveller.equipLevelSet(player, 'Minuet', sets);
        elseif (string.match(action.Name, 'Mambo')) then
            setLeveller.equipLevelSet(player, 'Mambo', sets);
        elseif (string.match(action.Name, 'March')) then
            setLeveller.equipLevelSet(player, 'March', sets);
        elseif (string.match(action.Name, 'Minne')) then
            setLeveller.equipLevelSet(player, 'Minne', sets);
        elseif (string.match(action.Name, 'Threnody')) then
            setLeveller.equipLevelSet(player, 'Threnody', sets);
        elseif (string.match(action.Name, 'Lullaby')) then
            setLeveller.equipLevelSet(player, 'Lullaby', sets);
        elseif (string.match(action.Name, 'Ballad')) then
            setLeveller.equipLevelSet(player, 'Ballad', sets);
        elseif (string.match(action.Name, 'Requiem')) then
            setLeveller.equipLevelSet(player, 'Requiem', sets);
        elseif (string.match(action.Name, 'Paeon')) then
            setLeveller.equipLevelSet(player, 'Paeon', sets);
        elseif (string.match(action.Name, 'Carol')) then
            setLeveller.equipLevelSet(player, 'Carol', sets);
        elseif (string.match(action.Name, 'Madrigal')) then
            setLeveller.equipLevelSet(player, 'Madrigal', sets);
        elseif (string.match(action.Name, 'Elegy')) then
            setLeveller.equipLevelSet(player, 'Elegy', sets);
        elseif (string.match(action.Name, 'Etude')) then
            setLeveller.equipLevelSet(player, 'Etude', sets);
        end
    end

    if action.Name == "Sneak" then
        setLeveller.equipItem("Feet", "Dream Boots +1");
        setLeveller.equipItem('Back', 'Skulker\'s Cape');
    end
    if action.Name == "Invisible" then
        setLeveller.equipItem("Hands", "Dream Mittens +1");
        setLeveller.equipItem('Back', 'Skulker\'s Cape');
    end
end

profile.HandlePreshot = function()
end

profile.HandleMidshot = function()
end

profile.HandleWeaponskill = function()
end

return profile;
