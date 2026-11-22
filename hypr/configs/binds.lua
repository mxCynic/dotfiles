-- stylua: ignore start
local terminal = "kitty"
local fileManager = "pkill strata || strata"
local functions = require("configs.function")
-- local menu = "hyprlauncher"
local rofiMenu = "pkill rofi || rofi -show drun"
local fuzzelMenu = "pkill fuzzel || fuzzel"
local mainMod = "SUPER + " -- Sets "Windows" key as main modifier
local mxbin = "/home/mx/.mxbin/"
local mouse = "/home/mx/.mxbin/hypr-mouse"
local drag = "/home/mx/.mxbin/hypr-drag"
local hyprwarp = "/home/mx/.mxbin/hyprwarp-launch"

local function mouse_action(action)
  return hl.dsp.exec_cmd(mouse .. " " .. string.format("%q", action))
end

-- 新增普通键位使用 bind()，自动启用 submap_universal；submap 内部仍直接使用 hl.bind。
local function bind(key, dispatcher, opts)
  opts = opts or {}
  opts.submap_universal = true
  return hl.bind(key, dispatcher, opts)
end

-- StyLua: 本文件整体禁用手工排版以外的格式化，见文末 ignore end。

-- 一些太长的命令放在这里,尽量让bind不会过长,能在一行写完,(在启动格式化的情况下,太长会分成多行)
local cliphist_rofi = "pkill rofi || cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy"
local cliphist_fuzzel = "pkill fuzzel || cliphist list | fuzzel --dmenu --with-nth=2 --prompt='剪贴板 > ' | cliphist decode | wl-copy"
local hypr_shutdown = "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
-- local closeWindowBind = hl.bind(mainMod .. "D", hl.dsp.window.close())
-- closeWindowBind:set_enabled(true)

hl.bind(mainMod .. "Q", hl.dsp.exec_cmd(terminal), { description = "打开终端" })
bind(mainMod .. "D", hl.dsp.window.close(), { description = "关闭当前窗口" })
bind(mainMod .. "SHIFT + M", hl.dsp.exec_cmd(hypr_shutdown), { description = "退出 Hyprland" })
bind("ALT + SPACE", hl.dsp.exec_cmd(fuzzelMenu), { description = "打开应用菜单" })
bind(mainMod .. "E", hl.dsp.exec_cmd(fileManager), { description = "打开文件管理器" })
bind(mainMod .. "F", hl.dsp.window.float({ action = "toggle" }), { description = "切换浮动窗口" })
-- hl.bind(mainMod .. "P", hl.dsp.window.pseudo())
-- hl.bind(mainMod .. "J", hl.dsp.layout("togglesplit")) -- dwindle only

-- Move focus with mainMod + arrow keys
bind(mainMod .. "H", functions.focus.left, { description = "切换到左侧或上一个窗口" })
bind(mainMod .. "L", functions.focus.right, { description = "切换到右侧或下一个窗口" })
bind(mainMod .. "J", hl.dsp.focus({ workspace = "+1" }), { description = "切换到下一工作区" })
bind(mainMod .. "K", hl.dsp.focus({ workspace = "-1" }), { description = "切换到上一工作区" })
bind(mainMod .. "ALT + J", hl.dsp.exec_cmd(mxbin .. "hypr-swap-workspace +1"), { description = "当前工作区与下一工作区对调" })
bind(mainMod .. "ALT + K", hl.dsp.exec_cmd(mxbin .. "hypr-swap-workspace -1"), { description = "当前工作区与上一工作区对调" })
bind(mainMod .. "SHIFT + H", functions.layout.swap_left, { description = "当前列或窗口左移" })
bind(mainMod .. "SHIFT + L", functions.layout.swap_right, { description = "当前列或窗口右移" })
bind(mainMod .. "SHIFT + J", hl.dsp.window.move({ workspace = "+1" }), { description = "当前窗口移至下一工作区" })
bind(mainMod .. "SHIFT + K", hl.dsp.window.move({ workspace = "-1" }), { description = "当前窗口移至上一工作区" })
bind("ALT + TAB", hl.dsp.focus({ workspace = "e+1" }), { description = "切换到下一个非空工作区" })
bind("ALT + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }), { description = "切换到上一个非空工作区" })


-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  bind(mainMod .. "" .. key, hl.dsp.focus({ workspace = i }), { description = ("切换到工作区 %d"):format(i) })
  bind(mainMod .. "SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = ("当前窗口移至工作区 %d"):format(i) })
end

-- Example special workspace (scratchpad)
bind(mainMod .. "W", hl.dsp.workspace.toggle_special("magic"), { description = "切换 magic 特殊工作区" })
bind(mainMod .. "SHIFT + W", hl.dsp.window.move({ workspace = "special:magic" }), { description = "当前窗口移至 magic 特殊工作区" })

-- Scroll through existing workspaces with mainMod + scroll
bind(mainMod .. "mouse_down", hl.dsp.focus({ workspace = "+1" }), { description = "滚轮向下：切换到下一工作区" })
bind(mainMod .. "mouse_up", hl.dsp.focus({ workspace = "-1" }), { description = "滚轮向上：切换到上一工作区" })
bind(mainMod .. "SHIFT + mouse_down", hl.dsp.window.move({ workspace = "+1" }), { description = "滚轮向下：当前窗口移至下一工作区" })
bind(mainMod .. "SHIFT + mouse_up", hl.dsp.window.move({ workspace = "-1" }), { description = "滚轮向上：当前窗口移至上一工作区" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind(mainMod .. "mouse:272", hl.dsp.window.drag(), { mouse = true, description = "按住 Super 拖动窗口" })
bind(mainMod .. "mouse:273", hl.dsp.window.resize(), { mouse = true, description = "按住 Super 调整窗口大小" })

-- Laptop multimedia keys for volume and LCD brightness
bind("XF86AudioMute", hl.dsp.exec_cmd(mxbin .. "volume-notify mute"), { locked = true, repeating = true, description = "切换音频静音" })
bind("F1", hl.dsp.exec_cmd(mxbin .. "volume-notify mute"), { locked = true, repeating = true, description = "切换音频静音" })
bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(mxbin .. "volume-notify down"), { locked = true, repeating = true, description = "降低音量" })
bind("F2", hl.dsp.exec_cmd(mxbin .. "volume-notify down"), { locked = true, repeating = true, description = "降低音量" })
bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(mxbin .. "volume-notify up"), { locked = true, repeating = true, description = "提高音量" })
bind("F3", hl.dsp.exec_cmd(mxbin .. "volume-notify up"), { locked = true, repeating = true, description = "提高音量" })

bind(mainMod .. "F9", hl.dsp.exec_cmd(mxbin .. "hyprsunsetctl identity"), { repeating = true, description = "重置 hyprsunset" })
bind("F7", hl.dsp.exec_cmd(mxbin .. "hyprsunsetctl gamma -10"), { repeating = true, description = "降低 gamma" })
bind("F8", hl.dsp.exec_cmd(mxbin .. "hyprsunsetctl gamma +10"), { repeating = true, description = "提高 gamma" })
bind(mainMod .. "F7", hl.dsp.exec_cmd(mxbin .. "hyprsunsetctl temperature -2500"), { repeating = true, description = "降低色温" })
bind(mainMod .. "F8", hl.dsp.exec_cmd(mxbin .. "hyprsunsetctl temperature +2500"), { repeating = true, description = "提高色温" })

bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { description = "切换麦克风静音" })
bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true, description = "提高屏幕亮度" })
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true, description = "降低屏幕亮度" })

-- Requires playerctl
bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "下一首" })
bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "暂停或继续播放" })
bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "暂停或继续播放" })
bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "上一首" })

-- 截图
bind("CTRL + ALT + A", hl.dsp.exec_cmd("omasnap" .. " --editor overlay"), { description = "打开截图编辑器" })
bind("PRINT", hl.dsp.exec_cmd("omasnap" .. " --capture-fullscreen"), { description = "全屏截图" })


bind(mainMod .. "O", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle", layout_aware = true }), { description = "切换真全屏" })
bind(mainMod .. "SHIFT + O", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), { description = "切换伪全屏" })
bind(mainMod .. "G", functions.layout.toggle_scrolling, { description = "切换 Dwindle/Scrolling 布局" })
bind(mainMod .. "S", hl.dsp.window.tag({ tag = "opacity" }), { description = "切换窗口透明标签" })
bind(mainMod .. "A", functions.pin_nofocus.toggle, { description = "固定悬浮窗并禁止自动聚焦" })
bind(mainMod .. "Z", functions.workspace.toggle_empty, { description = "切换空工作区或返回上一工作区" })
bind(mainMod .. "C", hl.dsp.window.center(), { description = "窗口居中" })
bind(mainMod .. "B", hl.dsp.exec_cmd("noctalia msg bar-toggle"), { description = "切换 Noctalia 状态栏" })
bind(mainMod .. "T", hl.dsp.exec_cmd("pkill pavucontrol || pavucontrol"), { description = "打开音量控制面板" })
bind(mainMod .. "X", functions.touchpad.toggle, { description = "切换内置触摸板" })
bind(mainMod .. "TAB", functions.focus.toggle_floating_tiled, { description = "在浮动与平铺窗口间切换焦点" })
bind(mainMod .. "F1", hl.dsp.exec_cmd(mxbin .. "gamemode.sh"), { description = "切换游戏模式" })
bind(mainMod .. "U", hl.dsp.exec_cmd("noctalia msg wallpaper-random"), { description = "随机更换壁纸" })
bind(mainMod .. "I", hl.dsp.exec_cmd(mxbin .. "clipimg"), { description = "剪贴板图片贴图" })
bind(mainMod .. "P", hl.dsp.exec_cmd("skwd-wall-v2"), { description = "打开壁纸选择器" })
bind("CTRL + code:47", hl.dsp.exec_cmd(cliphist_fuzzel), { description = "打开剪贴板历史" })
bind("CTRL + ALT + R", hl.dsp.exec_cmd(mxbin .. "obs-toggle"), { description = "切换 OBS 录制" })

-- Keyboard-driven pointer: hyprwarp selects a screen position, dotool emits mouse events.
bind(mainMod .. "semicolon", hl.dsp.exec_cmd(hyprwarp), { release = true, description = "打开 Hyprwarp 鼠标定位" })
hl.define_submap("cursor", function()
  hl.bind("H", mouse_action("mousemove -30 0"), { repeating = true, description = "鼠标向左移动" })
  hl.bind("J", mouse_action("mousemove 0 30"), { repeating = true, description = "鼠标向下移动" })
  hl.bind("K", mouse_action("mousemove 0 -30"), { repeating = true, description = "鼠标向上移动" })
  hl.bind("L", mouse_action("mousemove 30 0"), { repeating = true, description = "鼠标向右移动" })
  hl.bind("SHIFT + H", mouse_action("mousemove -10 0"), { repeating = true, description = "鼠标向左微调" })
  hl.bind("SHIFT + J", mouse_action("mousemove 0 10"), { repeating = true, description = "鼠标向下微调" })
  hl.bind("SHIFT + K", mouse_action("mousemove 0 -10"), { repeating = true, description = "鼠标向上微调" })
  hl.bind("SHIFT + L", mouse_action("mousemove 10 0"), { repeating = true, description = "鼠标向右微调" })

  hl.bind("ALT + H", hl.dsp.exec_cmd(drag .. " start; " .. mouse .. " 'mousemove -30 0'"), { repeating = true, description = "按住左键向左拖动" })
  hl.bind("ALT + J", hl.dsp.exec_cmd(drag .. " start; " .. mouse .. " 'mousemove 0 30'"), { repeating = true, description = "按住左键向下拖动" })
  hl.bind("ALT + K", hl.dsp.exec_cmd(drag .. " start; " .. mouse .. " 'mousemove 0 -30'"), { repeating = true, description = "按住左键向上拖动" })
  hl.bind("ALT + L", hl.dsp.exec_cmd(drag .. " start; " .. mouse .. " 'mousemove 30 0'"), { repeating = true, description = "按住左键向右拖动" })
  hl.bind("ALT + H", hl.dsp.exec_cmd(drag .. " stop"), { release = true, description = "结束向左拖动" })
  hl.bind("ALT + J", hl.dsp.exec_cmd(drag .. " stop"), { release = true, description = "结束向下拖动" })
  hl.bind("ALT + K", hl.dsp.exec_cmd(drag .. " stop"), { release = true, description = "结束向上拖动" })
  hl.bind("ALT + L", hl.dsp.exec_cmd(drag .. " stop"), { release = true, description = "结束向右拖动" })

  hl.bind("U", mouse_action("click left"), { description = "鼠标左键" })
  hl.bind("I", mouse_action("click middle"), { description = "鼠标中键" })
  hl.bind("O", mouse_action("click right"), { description = "鼠标右键" })
  hl.bind("V", mouse_action("buttondown left"), { description = "按住鼠标左键" })
  hl.bind("bracketleft", mouse_action("wheel 6"), { description = "鼠标滚轮向上" })
  hl.bind("bracketright", mouse_action("wheel -6"), { description = "鼠标滚轮向下" })

  local leaveCursorMode = table.concat({
    drag .. " reset",
    mouse .. " 'buttonup left'",
    "hyprctl eval 'hl.config({ cursor = { inactive_timeout = 3, hide_on_key_press = true }})'",
    "hyprctl dispatch 'hl.dsp.submap(\"reset\")'",
    "hyprctl dismissnotify",
  }, "; ")
  hl.bind(mainMod .. "Q", hl.dsp.exec_cmd(leaveCursorMode), { description = "退出鼠标模式" })
  hl.bind(mainMod .. "semicolon", hl.dsp.exec_cmd(leaveCursorMode .. "; " .. hyprwarp), { release = true, description = "重新打开 Hyprwarp 鼠标定位" })
end)

-- Resize mode: SUPER+R toggles the submap; HJKL adjusts the active window.
bind(mainMod .. "R", hl.dsp.submap("resize"), { description = "进入窗口调整模式" })
hl.define_submap("resize", function()
  hl.bind("H", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { repeating = true, description = "向左调整窗口宽度" })
  hl.bind("L", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { repeating = true, description = "向右调整窗口宽度" })
  hl.bind("K", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true, description = "向上调整窗口高度" })
  hl.bind("J", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true, description = "向下调整窗口高度" })
  hl.bind(mainMod .. "R", hl.dsp.submap("reset"), { description = "退出窗口调整模式" })
end)

-- stylua: ignore end
