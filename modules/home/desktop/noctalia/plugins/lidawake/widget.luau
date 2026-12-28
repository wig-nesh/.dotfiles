local SERVICE = "lid-awake.service"
local POLL_MS = 5000 -- the other monitor's bar, or a terminal, can change the service too

local active = false
local busy = false

local function show()
  barWidget.setGlyph(active and "robot" or "robot-off")
  barWidget.setGlyphColor(active and "primary" or "on_surface_variant")
  barWidget.setTooltip(active and "Stays on with the lid closed" or "Sleeps when the lid closes")
end

local function refresh()
  noctalia.runAsync("systemctl --user is-active " .. SERVICE, function(result)
    active = (result.stdout or ""):gsub("%s+$", "") == "active"
    busy = false
    show()
  end)
end

function update()
  noctalia.setUpdateInterval(POLL_MS)
  if not busy then
    busy = true
    refresh()
  end
end

function onClick()
  local action = active and "stop" or "start"
  busy = true
  noctalia.runAsync("systemctl --user " .. action .. " " .. SERVICE, function(result)
    if result.exitCode ~= 0 then
      noctalia.runAsync("noctalia msg notification-show 'Lid button' 'Could not " .. action .. " " .. SERVICE .. "'")
    end
    refresh()
  end)
end
