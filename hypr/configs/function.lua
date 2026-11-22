-- 配置中可复用的函数与共享状态,统一放在这里,按功能分组:
--   touchpad   : 内置触控板开关(SUPER + X)
--                enabled(bool) 由 device.lua 读取做启动设备配置
--                toggle()      由 binds.lua 绑定
--   layout     : Hyprland 默认/滚动布局切换(SUPER + G)
--                SHIFT + H/L 按布局交换当前列或窗口
--   pin_nofocus: 悬浮窗固定并禁止自动聚焦(SUPER + A),主要用于浮动歌词不抢聚焦
--   focus      : 焦点在悬浮/平铺窗口间切换(SUPER + TAB,不含 pin_nofocus 浮层)
--                左右窗口切换(SUPER + H/L)在 dwindle 中按窗口循环,在 scrolling 中按方向聚焦
--   workspace  : 空工作区/上一工作区切换(SUPER + Z)
--
-- 每个函数都写成 `(function() ... end)()`:私有辅助函数、常量与捕获的状态都收在闭包
-- 里,文件级作用域只剩 functions 一张表;binds.lua 里因此统一写成不带括号的函数引用。

local functions = {
  touchpad = {
    enabled = true, -- 默认开启
  },
  layout = {},
  pin_nofocus = {},
  focus = {},
  workspace = {},
}

-- 翻转 bool 后直接调用 hl.device() 运行时启停,不需要 bash/状态文件/reload。
functions.touchpad.toggle = (function()
  -- enabled 是跨文件共享状态:device.lua 启动时读它做初始设备配置。
  local touchpad = functions.touchpad
  local TOUCHPAD_NAME = "dell0a6e:00-04f3:317e-touchpad"
  local TOUCHPAD_MOUSE_NAME = "dell0a6e:00-04f3:317e-mouse"

  return function()
    touchpad.enabled = not touchpad.enabled

    hl.device({
      name = TOUCHPAD_NAME,
      enabled = touchpad.enabled,
    })
    -- The companion -mouse node belongs to the same ELAN I2C controller; keep it
    -- in sync so both halves of the device follow the same state.
    hl.device({
      name = TOUCHPAD_MOUSE_NAME,
      enabled = touchpad.enabled,
    })

    hl.notification.create({
      text = touchpad.enabled and "触控板已开启" or "触控板已关闭",
      timeout = 1500,
      icon = "ok",
    })
  end
end)()

-- MOD+G:仅在当前 workspace 的 Hyprland 默认 dwindle 与 scrolling 布局之间切换。
functions.layout.toggle_scrolling = (function()
  local DEFAULT_LAYOUT = "dwindle"
  local SCROLLING_LAYOUT = "scrolling"

  return function()
    local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not workspace then
      return
    end

    local target = workspace.tiled_layout == SCROLLING_LAYOUT and DEFAULT_LAYOUT or SCROLLING_LAYOUT
    local workspace_matcher = tostring(workspace.name)
    if not workspace.special and not workspace_matcher:match("^%d+$") then
      workspace_matcher = "name:" .. workspace_matcher
    end

    hl.workspace_rule({ workspace = workspace_matcher, layout = target })
  end
end)()

-- MOD+SHIFT+H/L:scrolling 保持列交换,dwindle 按方向交换窗口。
functions.layout.swap_direction = (function()
  return function(direction)
    local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not workspace then
      return
    end

    if workspace.tiled_layout == "scrolling" then
      local message = direction == "left" and "swapcol l" or "swapcol r"
      hl.dispatch(hl.dsp.layout(message))
    elseif workspace.tiled_layout == "dwindle" then
      hl.dispatch(hl.dsp.window.swap({ direction = direction }))
    end
  end
end)()

functions.layout.swap_left = (function()
  return function()
    functions.layout.swap_direction("left")
  end
end)()

functions.layout.swap_right = (function()
  return function()
    functions.layout.swap_direction("right")
  end
end)()

-- pin_nofocus:把当前悬浮窗口固定并禁止自动聚焦,再按一次恢复。
functions.pin_nofocus.toggle = (function()
  local tag = "pin_nofocus"

  local function has_tag(window)
    for _, t in ipairs(window.tags or {}) do
      if t == tag then
        return true
      end
    end
    return false
  end

  return function()
    local window = hl.get_active_window()
    if not window then return end

    if window.floating and window.fullscreen == 0 and not window.pinned and not has_tag(window) then
      -- Tag the window and mark it as pinned with no_focus
      hl.dispatch(hl.dsp.window.tag({ tag = "+" .. tag, window = window }))
      hl.dispatch(hl.dsp.window.pin({ window = window }))
      hl.dispatch(hl.dsp.window.set_prop({ prop = "no_focus", value = "1", window = window }))
    else
      -- Restore all windows that were marked this way
      for _, marked_window in ipairs(hl.get_windows({ tag = tag })) do
        hl.dispatch(hl.dsp.window.set_prop({ prop = "no_focus", value = "unset", window = marked_window }))
        -- no_focus can move focus away, so the marked window may not be active.
        if marked_window.pinned then
          hl.dispatch(hl.dsp.window.pin({ window = marked_window }))
        end
        hl.dispatch(hl.dsp.window.tag({ tag = "-" .. tag, window = marked_window }))
      end
    end
  end
end)()

-- MOD+H/L:dwindle 中按窗口循环,避免复杂分屏树下方向聚焦找不到目标;
-- scrolling 中继续按左右方向聚焦。
functions.focus.window = (function()
  local function is_dwindle()
    local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
    return workspace and workspace.tiled_layout == "dwindle"
  end

  return function(direction)
    if is_dwindle() then
      hl.dispatch(hl.dsp.window.cycle_next({
        tiled = true,
        next = direction == "right",
      }))
      return
    end

    hl.dispatch(hl.dsp.focus({ direction = direction }))
  end
end)()

functions.focus.left = (function()
  return function()
    functions.focus.window("left")
  end
end)()

functions.focus.right = (function()
  return function()
    functions.focus.window("right")
  end
end)()

-- 焦点在悬浮窗口与平铺窗口之间切换(仅限当前工作区)。
-- cycle_next 内部用 isWorkspaceMatches(anyWorkspace = false) 限定同一工作区,不会跳到别的
-- workspace;floating / tiled 互斥地传一个,只挑“对面那一类”窗口,否则会在同类窗口之间打转。
-- cycle 只考虑可聚焦窗口,带 no_focus 规则的 pin_nofocus 浮层因此不会被选中。
-- 这是预期行为:浮层只做展示,不参与 SUPER + TAB 的焦点循环。
functions.focus.toggle_floating_tiled = (function()
  return function()
    local window = hl.get_active_window()
    if not window then
      return
    end

    hl.dispatch(hl.dsp.window.cycle_next({
      floating = not window.floating,
      tiled = window.floating,
    }))
  end
end)()

-- MOD+Z:当前工作区非空 → 切到空工作区;当前已是空工作区 → 回到上一个工作区。
functions.workspace.toggle_empty = (function()
  local PREVIOUS = "previous"
  local EMPTY = "empty"
  local previous_by_monitor = {}

  local function monitor_key(workspace)
    return workspace.monitor and workspace.monitor.name or ""
  end

  return function()
    local ws = hl.get_active_workspace()
    if ws == nil then
      return
    end

    local key = monitor_key(ws)
    if ws.is_empty then
      -- Remember the workspace explicitly instead of relying on Hyprland's
      -- cross-monitor "previous" target after switching to an empty workspace.
      local previous = previous_by_monitor[key]
      previous_by_monitor[key] = nil
      hl.dispatch(hl.dsp.focus({ workspace = previous or PREVIOUS }))
    else
      previous_by_monitor[key] = ws.name
      hl.dispatch(hl.dsp.focus({ workspace = EMPTY }))
    end
  end
end)()

return functions
