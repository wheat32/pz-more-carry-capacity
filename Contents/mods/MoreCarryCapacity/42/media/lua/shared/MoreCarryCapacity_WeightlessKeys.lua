-- More Carry Capacity: Weightless Keys (sandbox option, off by default)
--
-- An item's weight isn't saved with it unless something gave it a custom weight. Every key is
-- created, or loaded from the save, with the weight from its item script. Setting the script
-- weight of keys and key rings to 0 before any items load therefore makes every key weightless:
-- in your inventory, in bags, in storage, on the floor, saved or new.
--
-- Nothing is undone when the option is off. Leaving a game reloads every item script
-- (IngameState.exit), so the next save always starts from the real weights.

local function isWeightlessKeysEnabled()
	local vars = SandboxVars and SandboxVars.MoreCarryCapacity
	return vars ~= nil and vars.WeightlessKeys == true
end

-- Key rings: identified the way vanilla's inventory UI does it. Keys: anything of item type key
-- except padlocks, which the game files under the key item type too.
local function isKeyOrKeyRing(scriptItem)
	if scriptItem:isItemType(ItemType.KEY_RING) or scriptItem:hasTag(ItemTag.KEY_RING) then
		return true
	end
	return scriptItem:isItemType(ItemType.KEY) and not scriptItem:hasTag(ItemTag.LOCK)
end

-- Runs from OnLoadMapZones: after a loaded save's sandbox options are read (OnInitWorld is too
-- early for that) and before the player or any map chunk, and so any item, is loaded.
local function makeKeysWeightless()
	if not isWeightlessKeysEnabled() then return end

	local scriptItems = getScriptManager():getAllItems()
	local count = 0
	for i = 0, scriptItems:size() - 1 do
		local scriptItem = scriptItems:get(i)
		if isKeyOrKeyRing(scriptItem) then
			scriptItem:setActualWeight(0)
			count = count + 1
		end
	end
	print("[MoreCarryCapacity] Weightless Keys: " .. count .. " key and key ring items now weigh 0.")
end

Events.OnLoadMapZones.Add(makeKeysWeightless)
