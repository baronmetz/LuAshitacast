local synthFunc = gFunc.LoadFile('common/synth.lua');
local resistFunc = gFunc.LoadFile('common/resist.lua');
local setLeveller = gFunc.LoadFile('common/setLeveller.lua');
local delayCalculator = gFunc.LoadFile('common/delayCalculator.lua');
local weatherFunc = gFunc.LoadFile('common/weather.lua');
local spellInfo = gFunc.LoadFile('common/spellinfo.lua');
local canCast = gFunc.LoadFile('common/canCast.lua');
local aketon = gFunc.LoadFile('common/aketoncheck.lua');
local staffTable = gFunc.LoadFile('common/staffTable.lua');
local quoter = gFunc.LoadFile('common/quoter.lua');
local wepSkill = gFunc.LoadFile('common/WepSkill.lua');

local idleSets      = gFunc.LoadFile('Metzengerstein_107020/sets/bst/idle.lua');
local restSets      = gFunc.LoadFile('Metzengerstein_107020/sets/bst/rest.lua');
local engagedSets   = gFunc.LoadFile('Metzengerstein_107020/sets/bst/engaged.lua');
local rewardSets    = gFunc.LoadFile('Metzengerstein_107020/sets/bst/reward.lua');
local petSets       = gFunc.LoadFile('Metzengerstein_107020/sets/bst/pet.lua');
local charmSets     = gFunc.LoadFile('Metzengerstein_107020/sets/bst/charm.lua');

local resistWaterSets = gFunc.LoadFile('Metzengerstein_107020/sets/resists/water.lua')
local resistIceSets = gFunc.LoadFile('Metzengerstein_107020/sets/resists/ice.lua')

local commonSets = gFunc.LoadFile('common/sets/commonSets.lua');

local profile = {};

local sets = {
};

local function merge(t1, t2)
    for k, v in pairs(t2) do
        t1[k] = v;
    end
end

merge(sets, idleSets);
merge(sets, engagedSets);
merge(sets, restSets);
merge(sets, rewardSets);
merge(sets, petSets);
merge(sets, charmSets);

merge(sets, resistWaterSets);
merge(sets, resistIceSets);

merge(sets, commonSets);

local fastCast = 0;
profile.Sets = sets;

profile.Packer = {
};

function protect(cmd)
    local tier = 1;
    local player = gData.GetPlayer();
    local playerLevel = player.MainJobSync;

    if (playerLevel >= 75 and cmd == 'protectra') then tier = 5;
    elseif (playerLevel >= 63) then tier = 4;
    elseif (playerLevel >= 47) then tier = 3;
    elseif (playerLevel >= 27) then tier = 2;
    end

    local spellName = cmd ..  tier;
    AshitaCore:GetChatManager():QueueCommand(1, '/ma ' .. spellName);
end

function shell(cmd)
    local tier = 1;
    local player = gData.GetPlayer();
    local playerLevel = player.MainJobSync;

    if (playerLevel >= 75 and cmd == 'shellra') then tier = 5;
    elseif (playerLevel >= 68) then tier = 4;
    elseif (playerLevel >= 57) then tier = 3;
    elseif (playerLevel >= 37) then tier = 2;
    end

    local spellName = cmd ..  tier;
    AshitaCore:GetChatManager():QueueCommand(1, '/ma ' .. spellName);
end

function raise(cmd)
    local tier = 1;
    local player = gData.GetPlayer();
    local playerLevel = player.MainJobSync;

    if (playerLevel >= 70) then tier = 3;
    elseif (playerLevel >= 56) then tier = 2;
    end

    local spellName = cmd ..  tier;
    AshitaCore:GetChatManager():QueueCommand(1, '/ma ' .. spellName);
end

profile.OnLoad = function()
    math.randomseed(os.time());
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
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /harvest /lac fwd harvest');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /feesh /lac fwd feesh');
    AshitaCore:GetChatManager():QueueCommand(-1, '/alias /WepSkill /lac fwd wepskill');

    AshitaCore:GetChatManager():QueueCommand(-1, '/bind H /harvest');
    AshitaCore:GetChatManager():QueueCommand(-1, '/bind G /feesh');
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
        return;
    end

    if (string.match(cmd, 'shell')) then
        shell(cmd);
        return;
    end

    if (string.match(cmd, 'raise')) then
        raise(cmd);
        return;
    end

    if (cmd == 'synth') then
        synthFunc.synth(args);
        return;
    end

    if (cmd == 'resist') then
        resistFunc.resist(args);
        return;
    end

    if (cmd == 'weather') then
        weatherFunc.Show();
        return;
    end

    if (cmd == 'harvest') then
        setLeveller.harvest(sets);
    end

    if (cmd == 'feesh') then
        setLeveller.fish(sets);
    end

    if (cmd == 'wepskill') then
        wepSkill.use(args[2]);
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
    local action = gData.GetAction()
    if action and action.Name then
        quoter.sayFor(action.Name)
    end
end

profile.HandleItem = function()
end

profile.HandlePrecast = function()
    local player = gData.GetPlayer();
    local action = gData.GetAction();

    fastCast = 0;
end

profile.HandleMidcast = function()
    local action = gData.GetAction();
    local player = gData.GetPlayer();

    spellInfo.printSpellInfo(action);

    local delay = delayCalculator.calculateDelay(action, fastCast);
    setLeveller.equipInterimLevelSet(player, 'Interrupt', sets, delay);

    -- Stub: add BST-specific midcast logic (e.g. Reward, Charm, pet skills) later
end

profile.HandlePreshot = function()
end

profile.HandleMidshot = function()
end

profile.HandleWeaponskill = function()
    local action = gData.GetAction()
    if action and action.Name then
        quoter.sayFor(action.Name)
    end
end

return profile;
