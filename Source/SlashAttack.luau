-- [[ Novel LLC Softwork, @8itcode ]]

pcall(run_on_actor, getactors()[1], (function()
    return [=[
local _ENV = (getgenv or getrenv or getfenv)()

local Module, Settings = {}, {}

local Players = game:GetService('Players')
local Workspace = game:GetService('Workspace')

local Player = Players.LocalPlayer

local GameContext = filtergc('table', {
    Keys = { 'Prefix', 'Invoked', 'Loadout', 'Cache', 'Modules' }
}, true)

local Cache = GameContext.Cache
local Variables = Cache.Variables
local Slash = Variables.Slash

Module.Utilities = (function()
    local Sources = {
        NVL_ODMG = { Name = 'M1', Source = 'Core.ODMG' },
        NVL_RELOAD = { Name = 'Reload', Source = 'Core.ODMG' },
        NVL_BLADE_CHECK = { Name = 'Blade_Check', Source = 'Core.ODMG' },
        NVL_SHIFT = { Name = 'M2', Source = 'Core.Shift' },
        NVL_SLASH = { Name = 'Slash', Source = 'Core.Input' },
    }

    local function Validate(Function)
        if type(Function) ~= 'function' then return end

        local Source = debug.info(Function, 's')
        local Name = debug.info(Function, 'n')

        for Key, Entry in Sources do
            if _ENV[ Key ] then continue end
            if Name == Entry.Name and Source:find(Entry.Source, 1, true) then
                _ENV[ Key ] = Function
            end
        end
    end

    function Sources:Retry()
        GameContext = filtergc('table', {
            Keys = { 'Prefix', 'Invoked', 'Loadout', 'Cache', 'Modules' }
        }, true)
        
        for _, Function in getgc(true) do
            Validate(Function)
        end
    end
    
    return Sources
end)()

_ENV.SLASH_ATTACK = function()
    if not _ENV.NVL_BLADE_CHECK then return Module.Utilities:Retry() end
    if not _ENV.NVL_RELOAD then return Module.Utilities:Retry() end
    if not _ENV.NVL_SHIFT then return Module.Utilities:Retry() end
    if not _ENV.NVL_SLASH then return Module.Utilities:Retry() end
    if not _ENV.NVL_ODMG then return Module.Utilities:Retry() end

    local Character = Player.Character
    if not Character then return end

    local RootPart = Character.PrimaryPart
    if not RootPart then return end

    local Hitbox = Character:FindFirstChild('Hitbox')
    if not Hitbox then return end

    local Humanoid = Character:FindFirstChildOfClass('Humanoid')
    if not Humanoid then return end

    local Stats = GameContext.Loadout and GameContext.Loadout.Stats
    local BladesOk = _ENV.NVL_BLADE_CHECK(GameContext)
    local BladeDurability = Stats and (Stats.Blade_Durability or 0) or 0

    if not Variables.Reload and not Variables.Full_Reload and (not BladesOk or BladeDurability <= 0) then
        _ENV.NVL_RELOAD(GameContext)
        return task.wait(0.2)
    end

    local Heavy = Variables.Heavy
    if Heavy and not Heavy.Hitting and Heavy.Transition == nil and not Variables.Full_Reload then
        _ENV.NVL_SHIFT(GameContext);task.wait(0.05)
    end

    if Heavy then
        Heavy.Hitting = false
        Heavy.Transition = nil
    end

    local Titans = workspace:FindFirstChild('Titans')
    if not Titans then return end

    local Targets = {} do
        for _, Titan in Titans:GetChildren() do
            local Nape = Titan.Hitboxes and Titan.Hitboxes.Hit and Titan.Hitboxes.Hit.Nape
            local TitanHum = Titan:FindFirstChildOfClass('Humanoid')
            if not (Nape and TitanHum and TitanHum.Health > 0) then continue end

            table.insert(Targets, Nape)
        end
    end

    if #Targets ~= 0 then
        Settings.Guard = 0

        while (Slash.Slashing or Variables.Reload or Variables.Full_Reload) and Settings.Guard < 200 do
            Settings.Guard += 1;task.wait(0.02)
        end

        if Slash.Slashing then Slash.Slashing = false end

        Slash.Released = false
        Slash.Holding = false

        _ENV.NVL_ODMG(GameContext, false)
        _ENV.NVL_SLASH(GameContext, RootPart, Humanoid)

        for _, Nape in Targets do
            GameContext:Send('Hitboxes', 'Register', Nape, math.random(700, 900))
        end;task.wait(0.2)

        GameContext:Send('Attacks', 'Slash', true) 
    end
end

while task.wait(1) do
    if not GameContext then
        Module.Utilities:Retry()
        task.wait(1) continue;
    end
    
    pcall(_ENV.SLASH_ATTACK)
end
    ]=]
end)())
