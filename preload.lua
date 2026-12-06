-- Same runtime table that main.lua uses
local mod = game.mod_runtime[game.current_mod]

-- Calls mod.check_practice() once per in-game turn.
-- It's looked up by name each time, so hot-reloading main.lua uses the
-- new version without re-registering the hook.
gapi.add_on_every_x_hook(TimeDuration.from_turns(1), function()
  mod.check_practice()
end)
