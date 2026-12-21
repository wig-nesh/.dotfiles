-- Rename the focused niri workspace. Enter saves, an empty name clears it, Esc cancels.

local opens = 0 -- bumped per open so the input is recreated (and refocused) each time

local function render(ws)
  if ws == nil then
    -- no input until the current name is known: an input only takes its value once
    panel.render(ui.column({ gap = 8, padding = 12 }, {
      ui.label({ text = "Rename workspace", fontWeight = "bold", color = "primary" }),
    }))
    return
  end
  local title = "Rename workspace " .. ws.idx
  panel.render(ui.column({ gap = 8, padding = 12 }, {
    ui.label({ text = title, fontWeight = "bold", color = "primary" }),
    ui.input({
      key = "name-" .. opens,
      value = type(ws.name) == "string" and ws.name or "",
      placeholder = "name (empty clears it)",
      focus = true,
      onSubmit = function(text)
        local name = (text or ""):match("^%s*(.-)%s*$")
        if name == "" then
          noctalia.runAsync({ "niri", "msg", "action", "unset-workspace-name" })
        else
          noctalia.runAsync({ "niri", "msg", "action", "set-workspace-name", name })
        end
        panel.close()
      end,
    }),
    ui.label({ text = "Enter to save · Esc to cancel", color = "on_surface_variant", fontSize = 11 }),
  }))
end

function onOpen(_context)
  opens += 1
  render(nil)
  noctalia.runAsync("niri msg -j workspaces", function(result)
    local ok, list = pcall(noctalia.json.decode, result.stdout or "")
    if not ok or type(list) ~= "table" then
      return
    end
    for _, ws in ipairs(list) do
      if ws.is_focused then
        render(ws)
        return
      end
    end
  end)
end
