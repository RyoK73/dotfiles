-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
	o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
	o.bind_hold(
		"F9",
		"Start dictation (push-to-talk)",
		"omarchy-dictation start",
		"Stop dictation (push-to-talk)",
		"omarchy-dictation stop"
	)
end

-- アプリ起動のバインドです。
-- ターミナルは、kitty のヘルパープロセスを誤検出しない terminal-cwd.sh で作業ディレクトリを決めます。
o.rebind(
	"SUPER + RETURN",
	"Terminal",
	o.launch([[xdg-terminal-exec --dir="$(~/.config/hypr/scripts/terminal-cwd.sh)"]])
)
o.rebind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai/new" })
o.rebind("SUPER + SHIFT + G", "Github", { webapp = "https://github.com/RyoK73" })

-- ウィンドウの上下分割と左右分割を切り替えます。
o.bind("SUPER + Y", "Toggle window split", hl.dsp.layout("togglesplit"))

-- ワークスペースのレイアウトを順に切り替えます。
-- SUPER + SHIFT + Y は Omarchy の既定では YouTube を開くため、上書きします。
o.rebind("SUPER + SHIFT + Y", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")

-- 他のアプリやハードウェア側で割り当てるキーを、Hyprland 側ではすべて解除します。
-- Omarchy の既定に存在しないキーも、既定が増えたときに備えて解除します。
-- このブロックは、下の新しいバインドを追加する前に実行する必要があります。
for _, letter in ipairs({ "H", "J", "K", "L" }) do
	hl.unbind("SUPER + " .. letter)
	hl.unbind("SUPER + SHIFT + " .. letter)
	hl.unbind("SUPER + CTRL + " .. letter)
end
hl.unbind("SUPER + N")
hl.unbind("SUPER + SHIFT + N")
hl.unbind("SUPER + SHIFT + S")
hl.unbind("SUPER + SHIFT + T")
hl.unbind("SUPER + SHIFT + X")
hl.unbind("SUPER + SHIFT + RETURN")
hl.unbind("SUPER + TAB")
hl.unbind("SUPER + SHIFT + TAB")
hl.unbind("SUPER + SHIFT + UP")
hl.unbind("SUPER + SHIFT + DOWN")
hl.unbind("SUPER + CTRL + N")
hl.unbind("SUPER + CTRL + M")
hl.unbind("SUPER + SHIFT + W")
hl.unbind("SUPER + CTRL + W")
hl.unbind("SUPER + SHIFT + CTRL + R")
for workspace = 1, 9 do
	local key = "code:" .. tostring(workspace + 9)
	hl.unbind("SUPER + SHIFT + " .. key)
	hl.unbind("SUPER + CTRL + " .. key)
end

-- SUPER + H/J/K/L でフォーカスを移動します。
o.bind("SUPER + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.rebind("SUPER + J", "Focus on below window", hl.dsp.focus({ direction = "d" }))
o.rebind("SUPER + K", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.rebind("SUPER + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))

-- SUPER + CTRL + H/J/K/L でウィンドウの位置を入れ替えます。
o.rebind("SUPER + CTRL + H", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.rebind("SUPER + CTRL + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))
o.rebind("SUPER + CTRL + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.rebind("SUPER + CTRL + L", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))

-- SUPER + CTRL + 数字キーでウィンドウをワークスペース1〜9へ移動します。
for workspace = 1, 9 do
	local key = "code:" .. tostring(workspace + 9)
	o.bind("SUPER + CTRL + " .. key, "Move window to workspace " .. workspace, o.workspaces.move_window(workspace))
end

-- キーバインドの一覧を表示します。
o.rebind("SUPER + ALT + K", "Keybindings", "omarchy-menu-keybindings")

-- 画面をロックします。
o.bind("SUPER + F12", "Lock system", "omarchy-system-lock")
