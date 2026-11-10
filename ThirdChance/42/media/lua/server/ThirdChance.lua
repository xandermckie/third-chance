-- Third Chance (Build 42): a killed zombie may rise again a few minutes later,
-- faster and hunting the nearest player. Runs on the server / single-player host.
-- Every engine call that may differ between builds is pcall-wrapped so a bad call
-- can never crash the game; the zombie just loses that one buff.

if isClient() then return end

local pending = {}                               -- { x, y, z, due }
local risen = setmetatable({}, { __mode = "k" }) -- zombie -> next re-aggro time (ms)
local tick = 0

local function opts()
    local o = SandboxVars.ThirdChance or {}
    local lo = o.MinDelay or 120
    local hi = math.max(o.MaxDelay or 300, lo)
    return o.Chance or 5, lo, hi
end

local function nearestPlayer(z)
    local best, bd
    local players = getOnlinePlayers()
    if players and players:size() > 0 then
        for i = 0, players:size() - 1 do
            local p = players:get(i)
            local d = z:DistTo(p)
            if not p:isDead() and (not bd or d < bd) then best, bd = p, d end
        end
    else
        for i = 0, getNumActivePlayers() - 1 do
            local p = getSpecificPlayer(i)
            if p and not p:isDead() then
                local d = z:DistTo(p)
                if not bd or d < bd then best, bd = p, d end
            end
        end
    end
    return best
end

local function hunt(z)
    local p = nearestPlayer(z)
    if not p then return end
    pcall(function() z:setTarget(p) end)
    pcall(function() z:spotted(p, true) end)
    pcall(function() z:pathToCharacter(p) end)
end

local function sprint(z)
    -- faster: sprinter walk type (try the setter, fall back to the animation variable)
    if not pcall(function() z:setWalkType("sprint1") end) then
        pcall(function() z:setVariable("zombieWalkType", "sprint1") end)
    end
end

local function buff(z)
    sprint(z)
    pcall(function() z:setUseless(false) end)
    risen[z] = 0
    hunt(z)
end

local function rise(x, y, z)
    local sq = getCell():getGridSquare(x, y, z)
    if not sq then return end
    local body = sq:getDeadBody()
    if not body then return end -- corpse was burned / moved / looted away: no rising
    local ok, list = pcall(addZombiesInOutfit, x + 0.5, y + 0.5, z, 1, nil, 50, false, false, false, false, 1.0)
    if not ok then return end
    local zed = list and list.get and list:get(0)
    if not zed then -- fallback: look for the zombie that appeared on the square
        local objs = sq:getMovingObjects()
        for i = objs:size() - 1, 0, -1 do
            if instanceof(objs:get(i), "IsoZombie") then zed = objs:get(i) break end
        end
    end
    if not zed then return end
    pcall(function() sq:removeCorpse(body, false) end)
    buff(zed)
end

Events.OnZombieDead.Add(function(zombie)
    if risen[zombie] then return end -- already used its extra life: stays dead
    local chance, lo, hi = opts()
    if ZombRand(100) >= chance then return end
    local sq = zombie:getCurrentSquare()
    if not sq then return end
    local delay = lo + ZombRand(hi - lo + 1)
    pending[#pending + 1] = { x = sq:getX(), y = sq:getY(), z = sq:getZ(), due = getTimestampMs() + delay * 1000 }
end)

Events.OnTick.Add(function()
    tick = tick + 1
    if tick % 30 ~= 0 or #pending == 0 then return end
    local now = getTimestampMs()
    for i = #pending, 1, -1 do
        local p = pending[i]
        if now >= p.due then
            table.remove(pending, i)
            pcall(rise, p.x, p.y, p.z)
        end
    end
end)

-- keep risen zombies fast and aggressive (the engine resets targets/walk type as they update)
Events.OnZombieUpdate.Add(function(z)
    local t = risen[z]
    if not t then return end
    local now = getTimestampMs()
    if now >= t then
        risen[z] = now + 2000
        if not z:getTarget() then hunt(z) end
        sprint(z)
    end
end)
