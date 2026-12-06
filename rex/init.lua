-- Rex configuration, migrated from iTerm2 (which had no custom key bindings).

-- cmd+k clears the terminal, as in Terminal.app, iTerm2 and Ghostty (user's choice);
-- the session picker moves to shift+cmd+k.
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

-- Display modes, mirroring the iTerm2 profiles "Default" (18pt) and "demo" (26pt).
-- Both use MesloLGS NF and Solarized Light; only the font size differs.
-- The last mode chosen is kept in a small state file, so the toggle survives
-- config reloads and restarts.
local mode_file = os.getenv("HOME") .. "/.config/rex/display_mode"
local sizes = { normal = 18, presentation = 26 }

local function read_mode()
  local f = io.open(mode_file, "r")
  if not f then return "normal" end
  local m = f:read("*l")
  f:close()
  return m == "presentation" and "presentation" or "normal"
end

local function set_mode(m)
  rex.client.queue("client.setting.terminal.typography.size", { value = sizes[m] })
  local f = io.open(mode_file, "w")
  if f then f:write(m, "\n"); f:close() end
end

rex.action{
  name = "normal_mode",
  title = "Normal Mode",
  description = "Terminal font at 18pt, as in the iTerm2 Default profile.",
  keywords = "font size profile normal default",
  run = function(ctx, args) set_mode("normal") end,
}

rex.action{
  name = "presentation_mode",
  title = "Presentation Mode",
  description = "Terminal font at 26pt, as in the iTerm2 demo profile.",
  keywords = "font size profile presentation demo big large",
  run = function(ctx, args) set_mode("presentation") end,
}

rex.action{
  name = "toggle_presentation_mode",
  title = "Toggle Presentation Mode",
  description = "Switch the terminal font between 18pt (normal) and 26pt (presentation).",
  keywords = "font size profile presentation demo normal toggle switch",
  run = function(ctx, args)
    set_mode(read_mode() == "presentation" and "normal" or "presentation")
  end,
}

rex.bind("alt+cmd+-", "normal_mode")
rex.bind("alt+cmd+=", "presentation_mode")
rex.bind("alt+cmd+p", "toggle_presentation_mode")
