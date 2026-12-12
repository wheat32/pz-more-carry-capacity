-- More Carry Capacity
--
-- Vanilla carry capacity (BodyDamage.UpdateStrength, Build 42.22):
--   floor( floor(maxWeightBase x StrengthMultiplier) - condition penalties ) x StrengthTraitMultiplier
-- with maxWeightBase = 8. This mod only swaps the 8 for the sandbox value, so Strength, the
-- Strength traits, hunger, thirst, illness and injuries all still apply.
--
-- The hard limit (the most the inventory will accept) is a flat 50 in vanilla. Here it is the
-- healthy carry capacity times a sandbox multiplier, so being encumbered is always reachable.

MoreCarryCapacity = MoreCarryCapacity or {}
local MCC = MoreCarryCapacity

MCC.DEFAULT_BASE_CARRY_WEIGHT = 25
MCC.MIN_BASE_CARRY_WEIGHT = 10
MCC.MAX_BASE_CARRY_WEIGHT = 40

MCC.DEFAULT_HARD_LIMIT_MULTIPLIER = 2.0
MCC.MIN_HARD_LIMIT_MULTIPLIER = 1.0
MCC.MAX_HARD_LIMIT_MULTIPLIER = 2.5

-- ItemContainer.getCapacity() never reports more than 100 for a character's inventory, and
-- setCapacity() logs a warning for anything above it, so the hard limit stops here.
MCC.GAME_INVENTORY_CAP = 100

-- The game multiplies in 32-bit floats, so 25 x 1.92 is exactly 48 there but 47.99999... in Lua.
-- Every product here is a whole number or at least 0.01 away from one, so a small nudge before
-- flooring gives the same result as the game.
local FLOAT_NUDGE = 0.0001

local function floorLikeGame(value)
	return math.floor(value + FLOAT_NUDGE)
end

local function clamp(value, low, high)
	if value < low then return low end
	if value > high then return high end
	return value
end

local function sandboxNumber(name, default, low, high)
	local vars = SandboxVars and SandboxVars.MoreCarryCapacity
	local value = vars and tonumber(vars[name]) or default
	return clamp(value, low, high)
end

function MCC.getBaseCarryWeight()
	return math.floor(sandboxNumber("BaseCarryWeight", MCC.DEFAULT_BASE_CARRY_WEIGHT,
		MCC.MIN_BASE_CARRY_WEIGHT, MCC.MAX_BASE_CARRY_WEIGHT))
end

function MCC.getHardLimitMultiplier()
	return sandboxNumber("HardLimitMultiplier", MCC.DEFAULT_HARD_LIMIT_MULTIPLIER,
		MCC.MIN_HARD_LIMIT_MULTIPLIER, MCC.MAX_HARD_LIMIT_MULTIPLIER)
end

-- The same traits, order and values the IsoPlayer constructor uses for maxWeightDelta.
function MCC.getStrengthTraitMultiplier(player)
	if player:hasTrait(CharacterTrait.STRONG) then return 1.5 end
	if player:hasTrait(CharacterTrait.WEAK) then return 0.75 end
	if player:hasTrait(CharacterTrait.FEEBLE) then return 0.9 end
	if player:hasTrait(CharacterTrait.STOUT) then return 1.25 end
	return 1.0
end

-- Carry capacity as the game works it out, minus the condition penalties.
function MCC.getHealthyCarryCapacity(player, baseCarryWeight, traitMultiplier)
	local strengthCapacity = floorLikeGame(baseCarryWeight * player:getWeightMod())
	return floorLikeGame(strengthCapacity * traitMultiplier)
end

function MCC.getHardLimit(healthyCarryCapacity)
	local hardLimit = floorLikeGame(healthyCarryCapacity * MCC.getHardLimitMultiplier())
	return clamp(hardLimit, 1, MCC.GAME_INVENTORY_CAP)
end

-- Safe to call often: it only changes what is out of date.
function MCC.apply(player)
	if not player or player:isDead() then return end

	local baseCarryWeight = MCC.getBaseCarryWeight()
	if player:getMaxWeightBase() ~= baseCarryWeight then
		player:setMaxWeightBase(baseCarryWeight)
	end

	-- Vanilla sets the Strength trait multiplier only when the character loads, so a Strength
	-- level-up that swaps Feeble for Stout (say) waits for a reload. Keeping it current means the
	-- capacity the game shows and the hard limit below always use the same multiplier.
	local traitMultiplier = MCC.getStrengthTraitMultiplier(player)
	if math.abs(player:getMaxWeightDelta() - traitMultiplier) > 0.001 then
		player:setMaxWeightDelta(traitMultiplier)
	end

	local healthy = MCC.getHealthyCarryCapacity(player, baseCarryWeight, traitMultiplier)
	local hardLimit = MCC.getHardLimit(healthy)
	local inventory = player:getInventory()
	if inventory and inventory:getCapacity() ~= hardLimit then
		inventory:setCapacity(hardLimit)
	end
end

local function onCreatePlayer(_playerIndex, player)
	MCC.apply(player)
end

-- Players on this machine: every update, so Strength level-ups and sandbox changes apply at once.
local function onPlayerUpdate(player)
	MCC.apply(player)
end

-- A dedicated server checks item transfers against its own copy of each player's inventory, so it
-- needs the same hard limit as the client.
local function applyToOnlinePlayers()
	if not isServer() then return end
	local players = getOnlinePlayers()
	if not players then return end
	for i = 0, players:size() - 1 do
		MCC.apply(players:get(i))
	end
end

Events.OnCreatePlayer.Add(onCreatePlayer)
Events.OnPlayerUpdate.Add(onPlayerUpdate)
Events.EveryOneMinute.Add(applyToOnlinePlayers)
