-- =====================================================================
-- Throwing Practice - main.lua
-- Removes leftover throwing practice items when crafting stops.
-- BN has no "crafting stopped" event, so preload.lua calls
-- mod.check_practice() once per turn. That function only checks whether
-- you're crafting. The heavier work runs only when crafting stops.
-- =====================================================================

-- This mod's runtime table. preload.lua uses the same table, so
-- functions defined here can be called from there.
local mod = game.mod_runtime[game.current_mod]

-- IDs used by the script
local TOKEN_ID  = ItypeId.new("throwing_practice")   -- placeholder item the recipe produces
local CRAFT_ID  = ItypeId.new("craft")               -- item type of every in-progress craft
local ACT_CRAFT = ActivityTypeId.new("ACT_CRAFT")    -- crafting activity (assumed ID)

-- Whether the player was crafting last turn.
-- Starts as true so one cleanup runs right after a save loads.
-- That catches a craft that was in progress when you saved.
mod.was_crafting = true

-- ---------------------------------------------------------------------
-- handle_tokens(you)
-- Deletes every finished "throwing_practice" item from the player's
-- inventory, wielded items and worn items. It filters by item type, so
-- no other item can be removed. It shows no message.
-- ---------------------------------------------------------------------
local function handle_tokens(you)
  you:remove_items_if({ type = TOKEN_ID })
end

-- ---------------------------------------------------------------------
-- handle_interrupted(you)
-- Finds in-progress craft items whose name contains "throwing practice"
-- and deletes them. Interrupted crafts from other recipes are left alone.
-- In-progress crafts are usually wielded, and remove_item() only works
-- on items in the inventory, so the item is unwielded first.
-- Note: the name match is English-only. Change the string if you play
-- in another language.
-- ---------------------------------------------------------------------
local function handle_interrupted(you)
  local crafts = you:get_items_if({ type = CRAFT_ID })
  for _, it in ipairs(crafts) do
    local name = it:tname(1, false, 0)
    if string.find(name, "throwing practice", 1, true) then  -- plain-text match
      if you:is_wielding(it) then
        you:unwield()
      end
      you:remove_item(it)
      gapi.add_msg("You abandon your throwing practice.")
    end
  end
end

-- ---------------------------------------------------------------------
-- on_crafting_stopped(you)
-- Runs once, on the turn crafting stops, whether the craft finished or
-- was interrupted. It runs both cleanups. Only the one that applies
-- will find anything to remove.
-- ---------------------------------------------------------------------
local function on_crafting_stopped(you)
  handle_tokens(you)       -- finished: remove the placeholder result
  handle_interrupted(you)  -- interrupted: remove the in-progress item
end

-- ---------------------------------------------------------------------
-- mod.check_practice()
-- Called every turn from preload.lua. It's cheap: it checks whether the
-- player is crafting and compares that with last turn. Cleanup runs only
-- when the state changes from "crafting" to "not crafting."
-- ---------------------------------------------------------------------
function mod.check_practice()
  local you = gapi.get_avatar()
  if not you then return end  -- no player loaded yet (e.g. main menu)

  local crafting = you:has_activity(ACT_CRAFT)
  if mod.was_crafting and not crafting then
    on_crafting_stopped(you)
  end
  mod.was_crafting = crafting  -- remember for next turn
end

-- Writes a line to config/debug.log so you can confirm the script loaded
gdebug.log_info("throwing_practice: main.lua loaded")
