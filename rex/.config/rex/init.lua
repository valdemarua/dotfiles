-- Rex configuration: https://www.superlogical.com/rex/docs/customize/config
-- Rex doesn't watch this file. Apply changes with `rex config check && rex config reload`.

local terminal = "com.superlogical.terminal"

-- True when Neovim or Vim is the foreground program of the focused pane.
local function is_vim(ctx)
  local proc = rex.block.call(terminal, "process", { block_id = ctx.block_id })
  local fg = proc and proc.foreground
  if not fg then
    return false
  end
  -- `name` is not always the executable's name, so check `argv0` too.
  for _, s in ipairs({ fg.name or "", (fg.argv0 or ""):match("[^/]*$") }) do
    if s:match("^n?vim") then
      return true
    end
  end
  return false
end

-- Move between panes with Ctrl+h/j/k/l, like the Ghostty config.
--
-- While Neovim owns the pane the key goes to it: smart-splits.nvim moves
-- between Neovim windows and, at the edge, hands off to Rex through
-- smart-splits-backend-rex.
--
-- Elsewhere focus moves to the neighbouring pane. When there is none, the key
-- goes to the program, so Ctrl+L still clears the screen in a single pane.
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if is_vim(ctx) then
      return false
    end
    local view = rex.session.view({})
    local result = rex.session.focus_direction({ direction = direction })
    return view ~= nil and result ~= nil and result.revision ~= view.revision
  end)
end
