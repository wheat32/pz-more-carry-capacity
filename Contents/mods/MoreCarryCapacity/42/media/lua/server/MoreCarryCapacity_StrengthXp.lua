-- More Carry Capacity: Strength XP from carrying weight
--
-- Vanilla (server/XpSystem/XpUpdate.lua, xpUpdate.onPlayerMove) gives a chance of Strength XP
-- while you move carrying more than 50% of your carry capacity. With a bigger capacity that
-- point gets far away, so this lowers the threshold to 25 weight whenever 25 is the lower of
-- the two.
--
-- Vanilla still handles everything above 50%. This only covers the range between 25 and 50%,
-- so the two never both roll for Strength on the same step (isRandXp keeps one timer per skill).

local CARRY_XP_WEIGHT = 25

-- The same timing, chance and amount as vanilla.
local CHECK_INTERVAL_MS = 1000
local XP_CHANCE = 0.05
local XP_AMOUNT = 2.0

local function onPlayerMove(player)
	local vanillaThreshold = player:getMaxWeight() * 0.5
	if vanillaThreshold <= CARRY_XP_WEIGHT then return end

	local carried = player:getInventoryWeight()
	if carried > CARRY_XP_WEIGHT and carried <= vanillaThreshold then
		if player:isRandXp(CHECK_INTERVAL_MS, XP_CHANCE, Perks.Strength) then
			addXp(player, Perks.Strength, XP_AMOUNT)
		end
	end
end

Events.OnPlayerMove.Add(onPlayerMove)
