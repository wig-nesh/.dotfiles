-- niri workspaces for this bar's monitor. Collapsed: numbered squares.
-- While the pointer is over the widget, each square also shows its windows' app icons.
-- Bar widgets get no frame ticks, so transitions are eased by hand: update() runs every
-- FRAME_MS while something is moving and drops back to IDLE_MS once everything settles.

local workspaces = {} -- this output's workspaces, sorted by idx
local windowsByWs = {} -- workspace id -> list of windows (scroll-layout order)
local hovered = {} -- node key -> true while the pointer is over it
local widgetHovered = false -- whole-widget hover, from the bar's own input area
local expanded = false
local idleMs = 0 -- time with nothing hovered while expanded
local dirty = true -- niri state changed; refetch
local fetching = false
local streaming = false
local myOutput = nil -- barWidget.outputName() only works inside update(), so cache it there

-- animated values, all 0..1
local reveal = 0 -- app icons shown
local activeAnim = {} -- workspace id -> active-ness (wider square, accent fill)
local hoverAnim = {} -- workspace id -> hover outline
local animating = false

local FRAME_MS = 16
local IDLE_MS = 50
local COLLAPSE_MS = 250 -- grace period before collapsing (avoids flicker between squares)
local EASE = 0.28 -- fraction of the remaining distance covered per frame (~150ms to settle)
local POLL_MS = 5000 -- fallback refetch in case an event-stream line is missed

local function cfg(key, fallback)
  return noctalia.getConfig(key) or fallback
end

local function anyHovered()
  return widgetHovered or next(hovered) ~= nil
end

local function kick()
  -- start animating right away instead of waiting for the next idle tick
  animating = true
  noctalia.setUpdateInterval(FRAME_MS)
end

local function onNodeHover(state, key)
  if key == nil or key == "" then
    return
  end
  if state == "true" then
    hovered[key] = true
  else
    hovered[key] = nil
  end
  if anyHovered() then
    expanded = true
    idleMs = 0
  end
  kick()
end

-- whole-widget enter/leave from the bar
function onHover(state)
  widgetHovered = state == true or state == "true"
  if widgetHovered then
    expanded = true
    idleMs = 0
  end
  kick()
end

local function sh(cmd)
  noctalia.runAsync(cmd)
end

local function focusWorkspace(ws)
  -- no focus-monitor: niri already focuses the clicked bar's output on click, and
  -- focus-monitor would warp the cursor to the middle of the screen
  sh("niri msg action focus-workspace " .. ws.idx)
end

local function focusWindow(win)
  sh("niri msg action focus-window --id " .. win.id)
end

local function windowOrder(a, b)
  local pa = a.layout and a.layout.pos_in_scrolling_layout
  local pb = b.layout and b.layout.pos_in_scrolling_layout
  if pa and pb then
    if pa[1] ~= pb[1] then
      return pa[1] < pb[1]
    end
    return pa[2] < pb[2]
  end
  return a.id < b.id
end

local function approach(v, target)
  local d = target - v
  if math.abs(d) < 0.01 then
    return target, false
  end
  return v + d * EASE, true
end

local function pillHovered(ws)
  if hovered["ws:" .. ws.id] then
    return true
  end
  for _, win in ipairs(windowsByWs[ws.id] or {}) do
    if hovered["win:" .. win.id] then
      return true
    end
  end
  return false
end

-- advance every animated value one frame; returns whether anything is still moving
local function step()
  local moving = false
  local m

  reveal, m = approach(reveal, expanded and 1 or 0)
  moving = moving or m

  for _, ws in ipairs(workspaces) do
    activeAnim[ws.id], m = approach(activeAnim[ws.id] or 0, ws.is_active and 1 or 0)
    moving = moving or m
    hoverAnim[ws.id], m = approach(hoverAnim[ws.id] or 0, pillHovered(ws) and 1 or 0)
    moving = moving or m
  end
  return moving
end

local function alpha(role, a)
  return string.format("%s/%.2f", role, math.clamp(a, 0, 1))
end

function render()
  local iconSize = cfg("icon_size", 16)
  local w = cfg("pill_width", 26)
  local h = cfg("pill_height", 24)
  local activeExtra = 10 -- the active square is this much wider

  local pills = {}
  for _, ws in ipairs(workspaces) do
    local wins = windowsByWs[ws.id] or {}
    local act = activeAnim[ws.id] or 0
    local hov = hoverAnim[ws.id] or 0

    -- inactive base, with the accent fading in over it as the square becomes active
    local fill, fg
    if act > 0.02 then
      fill = alpha("primary", 0.3 + 0.7 * act)
      fg = act > 0.5 and "on_primary" or "on_surface"
    elseif #wins > 0 then
      fill, fg = "surface_container_highest", "on_surface"
    else
      fill, fg = "surface_container", "on_surface_variant"
    end
    if ws.is_urgent then
      fill, fg = "error", "on_error"
    end

    -- named via Mod+Comma (niri set-workspace-name): "2 web"
    local label = type(ws.name) == "string" and (ws.idx .. " " .. ws.name) or tostring(ws.idx)
    local children = {
      ui.label({ key = "n", text = label, color = fg, textAlign = "center" }),
    }
    if reveal > 0.02 then
      for _, win in ipairs(wins) do
        local icon = win.app_id and noctalia.appIconPath(win.app_id, iconSize * 2)
        local key = "win:" .. win.id
        if icon then
          table.insert(children, ui.image({
            key = key,
            path = icon,
            width = iconSize * reveal, -- slides open with the reveal
            height = iconSize,
            fit = "contain",
            opacity = reveal,
            tooltip = win.title,
            onHover = onNodeHover,
            onClick = function() focusWindow(win) end,
          }))
        else
          table.insert(children, ui.glyph({
            key = key,
            name = "app-window",
            size = iconSize,
            color = fg,
            opacity = reveal,
          }))
        end
      end
    end

    table.insert(pills, ui.row({
      key = "ws:" .. ws.id,
      align = "center",
      justify = "center",
      gap = 6 * reveal,
      paddingH = 8,
      minWidth = w + activeExtra * act,
      height = h,
      fill = fill,
      radius = 0,
      border = alpha(act > 0.5 and "on_primary" or "primary", 0.7 * hov),
      borderWidth = 1,
      onHover = onNodeHover,
      onClick = function() focusWorkspace(ws) end,
    }, children))
  end

  barWidget.render(ui.row({
    key = "root",
    align = "center",
    gap = 4,
    onHover = onNodeHover,
  }, pills))
end

local function parse(raw)
  local ok, value = pcall(noctalia.json.decode, raw)
  if ok then
    return value
  end
  return nil
end

local function fetch()
  if fetching then
    return
  end
  fetching = true
  dirty = false
  noctalia.runAsync("niri msg -j workspaces; echo '\n--8<--'; niri msg -j windows", function(result)
    fetching = false
    local out = result.stdout or ""
    local a, b = out:match("^(.-)\n%-%-8<%-%-\n(.*)$")
    local wsList = a and parse(a)
    local winList = b and parse(b)
    if not wsList or not winList then
      return
    end

    local output = myOutput
    local list = {}
    for _, ws in ipairs(wsList) do
      if output == nil or ws.output == output then
        table.insert(list, ws)
        -- first sighting: start settled instead of animating in
        if activeAnim[ws.id] == nil then
          activeAnim[ws.id] = ws.is_active and 1 or 0
        end
      end
    end
    table.sort(list, function(x, y) return x.idx < y.idx end)

    local byWs = {}
    for _, win in ipairs(winList) do
      if win.workspace_id then
        byWs[win.workspace_id] = byWs[win.workspace_id] or {}
        table.insert(byWs[win.workspace_id], win)
      end
    end
    for _, wins in pairs(byWs) do
      table.sort(wins, windowOrder)
    end

    workspaces = list
    windowsByWs = byWs
    animating = true -- update() picks this up on its next tick
    render()
  end)
end

local function startStream()
  if streaming then
    return
  end
  streaming = noctalia.runStream("niri msg -j event-stream", function(_line)
    dirty = true
  end)
end

local sincePoll = 0
function update()
  myOutput = barWidget.outputName() or myOutput
  startStream()

  local dt = animating and FRAME_MS or IDLE_MS

  -- expand while anything is hovered; collapse once nothing has been for a moment
  if anyHovered() then
    expanded = true
  end
  if expanded and not anyHovered() then
    idleMs += dt
    if idleMs >= COLLAPSE_MS then
      expanded = false
    end
  else
    idleMs = 0
  end

  local moving = step()
  if moving or animating then
    render()
  end
  -- keep ticking fast while moving, or while a collapse is pending
  animating = moving or (expanded and not anyHovered())
  noctalia.setUpdateInterval(animating and FRAME_MS or IDLE_MS)

  -- refetch on niri events, plus a slow fallback poll
  sincePoll += dt
  if sincePoll >= POLL_MS then
    sincePoll = 0
    dirty = true
  end
  if dirty then
    fetch()
  end
end
