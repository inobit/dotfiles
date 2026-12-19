local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- max fps, adapt your monitor
config.max_fps = 120
config.animation_fps = 120

config.prefer_egl = true

config.adjust_window_size_when_changing_font_size = false

config.force_reverse_video_cursor = true

-- appearance
config.window_decorations = "RESIZE"
config.window_padding = {
	left = 0.,
	right = 0.,
	top = 0, -- config with font size and line height
	bottom = 0,
}

-- font（字体只在这一处定义，下方 font_rules 自动跟随，改字体无需同步修改）
-- 字体安装：scoop install nerd-fonts/JetBrainsMono-NF nerd-fonts/Maple-Mono-NF-CN
local font_list = { "JetBrainsMonoNL Nerd Font", "Maple Mono NF CN" }
config.font = wezterm.font_with_fallback(font_list)
config.font_size = 12.5
config.line_height = 1.1

-- 弱化 nightly #8097 的默认字重步进：bold 用 Bold(700)（默认 +400 已到 ExtraBold 800，过重），dim 用 Light
local function styled_font(weight, italic)
	return wezterm.font_with_fallback(font_list, {
		weight = weight,
		style = italic and "Italic" or "Normal",
	})
end

config.font_rules = {
	{ intensity = "Bold", italic = false, font = styled_font("Bold", false) },
	{ intensity = "Bold", italic = true, font = styled_font("Bold", true) },
	{ intensity = "Half", italic = false, font = styled_font("Light", false) },
	{ intensity = "Half", italic = true, font = styled_font("Light", true) },
}

-- init size
config.initial_cols = 160
config.initial_rows = 38

-- tab bar
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.use_fancy_tab_bar = false
config.tab_and_split_indices_are_zero_based = false

-- inactive pane style
config.inactive_pane_hsb = {
	saturation = 0.9,
	brightness = 0.8,
}

-- quit confirmation
config.window_close_confirmation = "NeverPrompt"

local is_windows = wezterm.target_triple:find("windows") ~= nil

-- default super key
local mod = {}
mod.SUPER = "ALT"
mod.SUPER_CTRL = mod.SUPER .. "|CTRL"
mod.SUPER_SHIFT = mod.SUPER .. "|SHIFT"

if is_windows then
	config.default_prog = { "pwsh.exe" }
end

-- colors
config.color_scheme = "Tokyo Night"
config.colors = {
	selection_bg = "#151B54",
	selection_fg = "white",
}

-- ssh
config.mux_enable_ssh_agent = false
config.ssh_backend = "LibSsh"

-- 关活动标签页时回到上一个访问过的标签页（scp 临时标签页关闭后落回发起页）
config.switch_to_last_active_tab_when_closing_tab = true

-- keybindings
config.leader = { key = "Space", mods = mod.SUPER, timeout_milliseconds = 1000 }
config.keys = {
	-- quit
	{ key = "q", mods = mod.SUPER_CTRL, action = act.QuitApplication },
	-- detach
	{
		key = "d",
		mods = "LEADER",
		action = act.DetachDomain("CurrentPaneDomain"),
	},
	-- debug
	{ key = "F12", mods = "NONE", action = act.ShowDebugOverlay },
	-- reload config
	{ key = "R", mods = "LEADER", action = act.ReloadConfiguration },
	-- copy mode
	{ key = "Enter", mods = "LEADER", action = "ActivateCopyMode" },
	-- command palette
	{ key = ":", mods = "LEADER|SHIFT", action = act.ActivateCommandPalette },
	-- search
	{ key = "/", mods = "LEADER", action = act.Search({ CaseInSensitiveString = "" }) },
	-- launcher
	{ key = "s", mods = "LEADER", action = act.ShowLauncher },
	{ key = "t", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "FUZZY|TABS" }) },
	{ key = "w", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES" }) },

	-- workspaces
	{
		key = "W",
		mods = "LEADER|SHIFT",
		action = wezterm.action.PromptInputLine({
			description = "Enter name for new workspace",
			action = wezterm.action_callback(function(window, pane, line)
				if line then
					window:perform_action(wezterm.action.SwitchToWorkspace({ name = line }), pane)
				end
			end),
		}),
	},

	-- fullscreen
	{ key = "F11", mods = "NONE", action = act.ToggleFullScreen },
	-- copy and paste
	{
		key = "c",
		mods = "CTRL",
		action = wezterm.action_callback(function(window, pane)
			local has_selection = window:get_selection_text_for_pane(pane) ~= ""
			if has_selection then
				window:perform_action(act.CopyTo("ClipboardAndPrimarySelection"), pane)
				window:perform_action(act.ClearSelection, pane)
			else
				window:perform_action(act.SendKey({ key = "c", mods = "CTRL" }), pane)
			end
		end),
	},
	{ key = "v", mods = "CTRL", action = act.PasteFrom("Clipboard") },
	-- tabs navigation
	{
		key = "[",
		mods = mod.SUPER,
		action = act.ActivateTabRelative(-1),
	},
	{
		key = "]",
		mods = mod.SUPER,
		action = act.ActivateTabRelative(1),
	},
	{
		key = "Tab",
		mods = "LEADER",
		action = act.ActivateLastTab,
	},
	{
		key = "[",
		mods = mod.SUPER_CTRL,
		action = act.MoveTabRelative(-1),
	},
	{
		key = "]",
		mods = mod.SUPER_CTRL,
		action = act.MoveTabRelative(1),
	},
	-- create new tab
	{
		key = "c",
		mods = "LEADER",
		action = act.SpawnTab("CurrentPaneDomain"),
	},
	-- kill pane
	{
		key = "x",
		mods = "LEADER",
		action = act.CloseCurrentPane({ confirm = true }),
	},
	-- kill tab
	{
		key = "X",
		mods = "LEADER",
		action = act.CloseCurrentTab({ confirm = false }),
	},
	-- split pane
	{
		key = "V",
		mods = "LEADER",
		action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "S",
		mods = "LEADER",
		action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	-- pane zoom
	{
		key = "z",
		mods = "LEADER",
		action = act.TogglePaneZoomState,
	},
	-- pane navigation
	{
		key = "h",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Left"),
	},
	{
		key = "j",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Down"),
	},
	{
		key = "k",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Up"),
	},
	{
		key = "l",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Right"),
	},
	{
		key = "n",
		mods = "LEADER",
		action = act.PaneSelect({ alphabet = "1234567890", mode = "Activate" }),
	},
	{
		key = "n",
		mods = "LEADER|" .. mod.SUPER,
		action = act.PaneSelect({ alphabet = "1234567890", mode = "MoveToNewTab" }),
	},
	{
		key = "n",
		mods = "LEADER|CTRL",
		action = act.PaneSelect({ alphabet = "1234567890", mode = "MoveToNewWindow" }),
	},
	-- swap panes
	{
		key = ">",
		mods = "LEADER|SHIFT",
		action = wezterm.action_callback(function(window, _)
			local tab = window:active_tab()
			tab:rotate_clockwise()
		end),
	},
	{
		key = "<",
		mods = "LEADER|SHIFT",
		action = wezterm.action_callback(function(window, _)
			local tab = window:active_tab()
			tab:rotate_counter_clockwise()
		end),
	},
	-- pane scroll
	{ key = "u", mods = mod.SUPER_CTRL, action = act.ScrollByLine(-5) },
	{ key = "d", mods = mod.SUPER_CTRL, action = act.ScrollByLine(5) },
	{ key = "g", mods = "LEADER", action = act.ScrollToTop },
	{ key = "G", mods = "LEADER", action = act.ScrollToBottom },
	-- pane size adjustment
	{
		key = "H",
		mods = "LEADER",
		action = act.AdjustPaneSize({ "Left", 5 }),
	},
	{
		key = "L",
		mods = "LEADER",
		action = act.AdjustPaneSize({ "Right", 5 }),
	},
	{
		key = "J",
		mods = "LEADER",
		action = act.AdjustPaneSize({ "Down", 5 }),
	},
	{
		key = "K",
		mods = "LEADER",
		action = act.AdjustPaneSize({ "Up", 5 }),
	},
	-- windows zoom
	-- {
	-- 	key = "0",
	-- 	mods = mod.SUPER_CTRL,
	-- 	action = wezterm.action_callback(function(window, _)
	-- 		window:restore()
	-- 	end),
	-- },
	{
		key = "-",
		mods = mod.SUPER_CTRL,
		action = wezterm.action_callback(function(window, _)
			local dimensions = window:get_dimensions()
			if dimensions.is_full_screen then
				return
			end
			local new_width = dimensions.pixel_width - 50
			local new_height = dimensions.pixel_height - 50
			window:set_inner_size(new_width, new_height)
		end),
	},
	{
		key = "=",
		mods = mod.SUPER_CTRL,
		action = wezterm.action_callback(function(window, _)
			local dimensions = window:get_dimensions()
			if dimensions.is_full_screen then
				return
			end
			local new_width = dimensions.pixel_width + 50
			local new_height = dimensions.pixel_height + 50
			window:set_inner_size(new_width, new_height)
		end),
	},
	-- toggle maximize
	{
		key = "Enter",
		mods = mod.SUPER_CTRL,
		action = wezterm.action_callback(function(window, _)
			local dimensions = window:get_dimensions()
			if dimensions.pixel_width == wezterm.gui.screens().active.width then
				window:restore()
			else
				window:maximize()
			end
		end),
	},
	{
		key = "p", -- pick
		mods = "LEADER",
		action = act.QuickSelect,
	},
	{
		key = "f", -- follow
		mods = "LEADER",
		action = act.QuickSelectArgs({
			label = "open url",
			patterns = {
				"\\((https?://\\S+)\\)",
				"\\[(https?://\\S+)\\]",
				"\\{(https?://\\S+)\\}",
				"<(https?://\\S+)>",
				"\\bhttps?://\\S+[)/a-zA-Z0-9-]+",
			},
			action = wezterm.action_callback(function(window, pane)
				local url = window:get_selection_text_for_pane(pane)
				wezterm.log_info("opening: " .. url)
				wezterm.open_with(url)
			end),
		}),
	},
}

for i = 1, 9 do
	table.insert(config.keys, {
		key = tostring(i),
		mods = "LEADER",
		action = act.ActivateTab(i - 1),
	})
end

-- tab bar
local meta_colors = {
	rosewater = "#f4dbd6",
	flamingo = "#f0c6c6",
	pink = "#eb8497",
	mauve = "#c6a0f6",
	red = "#f38ba8",
	peach = "#fab387",
	peach2 = "#f5a97f",
	maroon = "#eba0ac",
	yellow = "#f9e2af",
	orange = "#fd8c6a",
	green = "#a6e3a1",
	teal = "#8bd5ca",
	sky = "#91d7e3",
	sapphire = "#7dc4e4",
	blue = "#8aadf4",
	lavender = "#b7bdf8",
	white = "#fff",
	crust = "#11111b",
	surface0 = "#313244",
	subtext1 = "#bac2de",
	surface2 = "#585b70",
	text = "#cdd6f4",
}

local std_colors = {
	tab_bar_active_tab_bg = meta_colors.pink,
	tab_bar_inactive_tab_bg = meta_colors.surface0,
	tab_bar_text = meta_colors.white,
	leader_active = meta_colors.yellow,
	leader_inactive = meta_colors.green,
	workspace_bg = meta_colors.teal,
	leader_text = meta_colors.crust,
	date_fg = meta_colors.crust,
	date_bg = meta_colors.lavender,
	bat_fg = meta_colors.crust,
	bat_bg = meta_colors.pink,
	cpu_bg = meta_colors.peach,
	ram_bg = meta_colors.teal,
	net_bg = meta_colors.sapphire,
	metrics_fg = meta_colors.crust,
}

local function basename(s)
	return string.gsub(s, "(.*[/\\])(.*)", "%2")
end

---@param title string
---@return boolean, string, integer?
local function split_copy_mode(title)
	local pattern = "^Copy%smode:%s+"
	local copy_mode = title:match(pattern)
	if copy_mode then
		return true, title:gsub(pattern, "")
	end
	return false, title
end

---@param tab_info table
---@return boolean, string
local function tab_title(tab_info)
	local title = tab_info.tab_title
	-- if the tab title is explicitly set, take that
	if title and #title > 0 then
		return split_copy_mode(title)
	end
	-- Otherwise, use the title from the active pane
	-- in that tab
	local copy_mode, pane_title = split_copy_mode(tab_info.active_pane.title)
	pane_title = basename(pane_title)
	return copy_mode, pane_title
end

---@param panes table[]
local function check_unseen_output(panes)
	local unseen_output = false
	for _, pane in ipairs(panes) do
		if pane.has_unseen_output then
			unseen_output = true
			break
		end
	end
	return unseen_output
end

---@diagnostic disable-next-line: unused-local
wezterm.on("format-tab-title", function(tab, tabs, panes, _config, hover, max_width)
	local copy_mode, title = tab_title(tab)
	title = " " .. tab.tab_index + 1 .. " " .. title .. " "

	if tab.active_pane.is_zoomed then
		title = " " .. wezterm.nerdfonts.cod_zoom_in .. title
	end

	if copy_mode then
		title = " " .. wezterm.nerdfonts.md_content_copy .. title
	end

	if tab.is_active then
		return {
			{ Background = { Color = std_colors.tab_bar_active_tab_bg } },
			{ Foreground = { Color = std_colors.tab_bar_text } },
			{ Text = title },
		}
	else
		local unseen_output = check_unseen_output(tab.panes)
		if unseen_output then
			title = " " .. wezterm.nerdfonts.md_message_alert_outline .. title
		end
		return {
			{ Background = { Color = std_colors.tab_bar_inactive_tab_bg } },
			{ Foreground = { Color = std_colors.tab_bar_text } },
			{ Text = title },
		}
	end
end)

wezterm.on("update-status", function(window, pane)
	local workspace = window:active_workspace()
	local domain = pane:get_domain_name()
	local bg_color = std_colors.leader_inactive
	if window:leader_is_active() then
		bg_color = std_colors.leader_active
	end
	window:set_left_status(wezterm.format({
		{ Background = { Color = bg_color } },
		{ Foreground = { Color = std_colors.leader_text } },
		{ Text = "  " .. domain .. " " },
		{ Background = { Color = std_colors.workspace_bg } },
		{ Foreground = { Color = std_colors.leader_text } },
		{ Text = " 󰖲 " .. workspace .. " " },
	}))
end)

-- system metrics via cross-platform go daemon (sys-metrics on PATH)
-- install: scoop install inosoft/sys-metrics
---@param name string
---@return string|nil full path of the executable found in PATH
local function find_in_path(name)
	local path = os.getenv("PATH") or ""
	local sep = is_windows and ";" or ":"
	for dir in path:gmatch("[^" .. sep .. "]+") do
		if #dir > 0 then
			dir = dir:gsub("[/\\]+$", "")
			local f = io.open(dir .. "/" .. name, "r")
			if f then
				f:close()
				return dir .. "/" .. name
			end
		end
	end
	return nil
end

local sys_metrics_bin = find_in_path(is_windows and "sys-metrics.exe" or "sys-metrics")

local function sys_metrics_cache()
	if is_windows then
		return os.getenv("TEMP") .. "\\wezterm-sys-metrics.json"
	end
	return "/tmp/wezterm-sys-metrics.json"
end

---@param bps integer|nil bytes per second
---@return string human readable rate, always 7 cells wide
local function fmt_rate(bps)
	bps = bps or 0
	local s
	if bps >= 104857600 then -- >= 100M
		s = string.format("%.0fM", bps / 1048576)
	elseif bps >= 1048576 then -- >= 1M
		s = string.format("%.1fM", bps / 1048576)
	elseif bps >= 102400 then -- >= 100K
		s = string.format("%.0fK", bps / 1024)
	elseif bps >= 1024 then -- >= 1K
		s = string.format("%.1fK", bps / 1024)
	else
		s = string.format("%dB", bps)
	end
	return string.format("%7s", s .. "/s")
end

---@return table[] status segments; empty when the daemon binary is missing or data unavailable
local function update_sys_metrics()
	local m = nil
	local f = io.open(sys_metrics_cache(), "r")
	if f then
		local raw = f:read("*a")
		f:close()
		local ok, parsed = pcall(wezterm.json_parse, raw)
		if ok and type(parsed) == "table" then
			m = parsed
		end
	end

	local now = os.time()
	local fresh = m ~= nil and m.ts ~= nil and (now - m.ts) < 3
	if not fresh and sys_metrics_bin then
		-- spawn the daemon at most once per 3s; it self-exits on duplicate
		local last_spawn = wezterm.GLOBAL.sys_metrics_spawned_at or 0
		if now - last_spawn >= 3 then
			wezterm.GLOBAL.sys_metrics_spawned_at = now
			pcall(wezterm.background_child_process, {
				sys_metrics_bin,
				"-parent-pid",
				tostring(wezterm.procinfo.pid()),
			})
		end
	end

	if not m then
		return {}
	end

	return {
		{ Foreground = { Color = std_colors.metrics_fg } },
		{ Background = { Color = std_colors.cpu_bg } },
		{
			Text = " " .. wezterm.nerdfonts.fa_microchip .. " " .. string.format("%2d%%", m.cpu) .. " ",
		},
		{ Foreground = { Color = std_colors.metrics_fg } },
		{ Background = { Color = std_colors.ram_bg } },
		{
			Text = " "
				.. wezterm.nerdfonts.fa_memory
				.. " "
				.. string.format("%4.1fG/%.1fG", m.mem_used_kb / 1048576, m.mem_total_kb / 1048576)
				.. " ",
		},
		{ Foreground = { Color = std_colors.metrics_fg } },
		{ Background = { Color = std_colors.net_bg } },
		{
			Text = " "
				.. wezterm.nerdfonts.fa_arrow_down
				.. " "
				.. fmt_rate(m.net_rx_bps)
				.. "  "
				.. wezterm.nerdfonts.fa_arrow_up
				.. " "
				.. fmt_rate(m.net_tx_bps)
				.. " ",
		},
	}
end

wezterm.on("update-right-status", function(window, _)
	local date = wezterm.strftime("%Y-%m-%d %H:%M")
	local battery_info = wezterm.battery_info()

	local segments = {}
	if #battery_info > 0 then
		local bat = ""
		for _, b in ipairs(battery_info) do
			local icon = ""
			local state = b.state_of_charge
			if state < 0.3 then
				icon = " 󰁻 "
			elseif state < 0.5 then
				icon = " 󰁾 "
			elseif state < 0.9 then
				icon = " 󰂂 "
			else
				icon = " 󰁹 "
			end
			bat = icon .. string.format("%.0f%%", state * 100)
		end
		table.insert(segments, { Foreground = { Color = std_colors.bat_fg } })
		table.insert(segments, { Background = { Color = std_colors.bat_bg } })
		table.insert(segments, { Text = bat .. " " })
	end
	-- cpu / ram on windows only
	for _, status in ipairs(update_sys_metrics()) do
		table.insert(segments, status)
	end
	table.insert(segments, { Foreground = { Color = std_colors.date_fg } })
	table.insert(segments, { Background = { Color = std_colors.date_bg } })
	table.insert(segments, { Text = " " .. date .. " " })

	window:set_right_status(wezterm.format(segments))
end)

table.insert(config.keys, { key = "T", mods = "LEADER", action = act.EmitEvent("tabs.toggle-tab-bar") })

-- custom event
wezterm.on("tabs.toggle-tab-bar", function(window, _)
	local effective_config = window:effective_config()
	window:set_config_overrides({
		enable_tab_bar = not effective_config.enable_tab_bar,
		background = effective_config.background,
	})
end)

-- ssh domains
config.ssh_domains = wezterm.default_ssh_domains()

---@param unique_key string
---@param list table[]
---@return table<string, table>
local function list_to_dict(unique_key, list)
	local d = {}
	for _, v in ipairs(list) do
		if v[unique_key] then
			d[v[unique_key]] = v
		end
	end
	return d
end

---@param domains table[]
local function merge_ssh_domains(domains)
	if not domains or #domains == 0 then
		return
	end
	if config.ssh_domains and #config.ssh_domains > 0 then
		local parsed_domains = list_to_dict("name", config.ssh_domains)
		local individual_domains = list_to_dict("name", domains)
		for k, v in pairs(individual_domains) do
			if parsed_domains[k] then
				for k2, v2 in pairs(v) do
					parsed_domains[k][k2] = v2
				end
			else
				table.insert(config.ssh_domains, v)
			end
		end
	else
		config.ssh_domains = domains
	end
end

-- merge local options
local status, local_options = pcall(require, "local-options")
if status then
	for k, v in pairs(local_options) do
		if k == "font" then
			config[k] = wezterm.font(v)
		elseif k == "ssh_domains" then
			merge_ssh_domains(v)
		else
			config[k] = v
		end
	end
end

-- dect colorscheme mode

---@return "light" | "dark"
local function detect_mode()
	-- 1) config.colors.background
	if config.colors and config.colors.background then
		local c = wezterm.color.parse(config.colors.background)
		if c then
			local r, g, b = c:linear_rgba()
			local lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
			return lum > 0.5 and "light" or "dark"
		end
	end

	-- 2) colorscheme
	if config.color_scheme then
		local schemes = wezterm.color.get_builtin_schemes()
		local scheme = schemes[config.color_scheme]
		if scheme and scheme.background then
			local c = wezterm.color.parse(scheme.background)
			if c then
				local r, g, b = c:linear_rgba()
				local lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
				return lum > 0.5 and "light" or "dark"
			end
		end
	end

	-- 3) OS
	local app = wezterm.gui.get_appearance()
	return (app and app:find("Light")) and "light" or "dark"
end

config.set_environment_variables = {
	TTY_COLOR_MODE = detect_mode(),
}

-- ===== scp 上传/下载（本地 WezTerm，纯 Lua；传输由本地 scp 在新标签页交互完成）=====
-- 自动解析只信任别名样式（无 @、无冒号、非 IPv4 字面量），端口/用户/密钥/跳板走 ~/.ssh/config；
-- IP、user@IP、解析失败一律弹窗手输。手动格式：别名 / user@IP / user@IP:端口 / [IPv6]:端口。
-- 密码不经本片段收集：scp 在新标签页里提示（密码 / 指纹确认 / 2FA）。
-- 普通上传/下载用 LEADER+u / LEADER+D（小写 d 已绑 DetachDomain），强制手输用 Ctrl+Alt+Shift+U/D，诊断 Ctrl+Alt+I。
local scp_act = wezterm.action
local DOWNLOAD_DIR = wezterm.home_dir .. '\\Downloads'
local MANUAL_SERVER_HINT = '格式：别名 / user@IP / user@IP:端口 / [IPv6]:端口，例：myalias、ubuntu@1.2.3.4:2222'

-- 执行 scp 的 shell：pwsh 优先，PATH 里没有才回退 powershell.exe(5.1)；取剪贴板那段仍固定 powershell.exe
local function scp_find_on_path(name)
	local path = os.getenv('PATH') or ''
	for dir in path:gmatch('[^;]+') do
		local f = io.open(dir:gsub('[/\\]+$', '') .. '\\' .. name, 'r')
		if f then
			f:close()
			return true
		end
	end
	return false
end
local SCP_SHELL = scp_find_on_path('pwsh.exe') and 'pwsh.exe' or 'powershell.exe'

-- 提示框取消用法：Esc 在输入非空时只清空当前行、再按一次才取消；Ctrl+C 直接取消
local CANCEL_HINT = 'Ctrl+C 取消（Esc 需在输入为空时再按一次）'

-- 从本地 ssh 前台进程的命令行里挑出目标，如 ssh -p 2222 myserver -> myserver
local function ssh_destination(pane)
	local info = pane:get_foreground_process_info()
	if not info or not info.argv or #info.argv == 0 then
		return nil
	end
	local exe = (info.executable or ''):lower():gsub('.*[/\\]', '')
	-- executable 查询失败时不要靠 argv[0] 猜，前台可能根本不是 ssh
	if exe ~= 'ssh' and exe ~= 'ssh.exe' then
		return nil
	end
	local first = (info.argv[1] or ''):lower():gsub('.*[/\\]', '')
	if first ~= 'ssh' and first ~= 'ssh.exe' then
		return nil
	end
	local OPTS_WITH_ARG = 'BbcDEeFIiJLlmOoPpQRSWw'
	local i = 2
	while i <= #info.argv do
		local a = info.argv[i]
		if a == '--' then
			return info.argv[i + 1]
		end
		if a:sub(1, 1) ~= '-' or a == '-' then
			if a == '-' then
				return nil
			end
			return a
		end
		local consumed = false
		for j = 2, #a do
			if OPTS_WITH_ARG:find(a:sub(j, j), 1, true) then
				consumed = (j == #a) -- 选项参数是下一个 argv，如 -p 2222
				break
			end
		end
		i = i + (consumed and 2 or 1)
	end
	return nil
end

-- 只信任“别名样式”：无 @、无冒号、不是 IPv4 字面量；别名之外的信息（端口等）一律走手动输入
local function is_alias_like(d)
	if d == nil or d == '' or d:sub(1, 1) == '-' then
		return false
	end
	if d:find('@', 1, true) or d:find(':', 1, true) then
		return false
	end
	if d:match('^%d+%.%d+%.%d+%.%d+$') then
		return false
	end
	return d:match('^[A-Za-z0-9][%w%._%-]*$') ~= nil
end

local function valid_port(p)
	local n = tonumber(p)
	return n ~= nil and n >= 1 and n <= 65535
end

-- 手动服务器规格 -> host（IPv6 带方括号）, port|nil；非法返回 nil
local function parse_manual_server(line)
	if not line then
		return nil
	end
	line = line:match('^%s*(.-)%s*$')
	if line == '' or line:find('%s') or line:sub(1, 1) == '-' then
		return nil
	end
	local inside, v6port = line:match('^%[(.-)%]:(%d+)$')
	if not inside then
		inside = line:match('^%[(.-)%]$')
	end
	if inside then
		if inside == '' or not inside:match('^[0-9A-Fa-f:%.]+$') then
			return nil
		end
		if v6port and not valid_port(v6port) then
			return nil
		end
		return '[' .. inside .. ']', v6port
	end
	local host, port = line:match('^(.+):(%d+)$')
	if host and host:find(':', 1, true) then
		return nil -- 未加方括号的 IPv6 请按提示格式写 [IPv6]:端口
	end
	if not host then
		host = line
	end
	if port and not valid_port(port) then
		return nil
	end
	if host == '' or host:sub(1, 1) == '-' or host:sub(1, 1) == '@' then
		return nil
	end
	if not host:match('^[%w%._%-%@]+$') then
		return nil
	end
	return host, port
end

local function server_display(host, port)
	if port then
		return host .. ':' .. port
	end
	return host
end

-- 解析出别名直接用；其余情况弹窗手输，格式见 MANUAL_SERVER_HINT
local function with_host(window, pane, force_manual, fn)
	local dest = (not force_manual) and ssh_destination(pane) or nil
	if is_alias_like(dest) then
		fn(dest, nil)
		return
	end
	window:perform_action(scp_act.PromptInputLine {
		description = '输入服务器：' .. MANUAL_SERVER_HINT .. '\n回车确认，' .. CANCEL_HINT .. '：',
		initial_value = '',
		action = wezterm.action_callback(function(_, _, line)
			if not line or line:match('^%s*$') then
				return
			end
			local host, port = parse_manual_server(line)
			if not host then
				window:toast_notification('scp', '服务器格式不正确：' .. MANUAL_SERVER_HINT, nil, 4000)
				return
			end
			fn(host, port)
		end),
	}, pane)
end

-- 远程当前目录：靠远程 shell 的 OSC 7（tmux 里可能收不到）；拿不到统一回退家目录 ~
local function remote_dir(pane)
	local cwd = pane:get_current_working_dir()
	if cwd and type(cwd) == 'userdata' and cwd.host and cwd.host ~= ''
		and cwd.host ~= wezterm.hostname()
		and cwd.file_path and cwd.file_path:match('^/')
		and not cwd.file_path:match('^/[A-Za-z]:/') then
		return cwd.file_path
	end
	return '~'
end

local function with_slash(p)
	if p:sub(-1) ~= '/' then p = p .. '/' end
	return p
end

-- 本地目录输入规范化：去首尾空白与成对双引号，~ 展开为当前用户家目录，/ 统一为 \
local function expand_local_dir(s)
	if not s then return nil end
	s = s:match('^%s*(.-)%s*$')
	if #s >= 2 and s:sub(1, 1) == '"' and s:sub(-1) == '"' then s = s:sub(2, -2) end
	if s == '' then return nil end
	if s == '~' then return wezterm.home_dir end
	if s:sub(1, 2) == '~/' or s:sub(1, 2) == '~\\' then
		s = wezterm.home_dir .. '\\' .. s:sub(3)
	elseif s:sub(1, 1) == '~' then
		return nil -- 只支持 ~（当前用户家目录），不支持 ~用户名
	end
	return (s:gsub('/', '\\'))
end

-- 先取资源管理器里 Ctrl+C 复制的文件/文件夹；没有则看剪贴板里是否有图片（如 Snipaste 截图），有就存临时 PNG 当文件上传；都没有再弹文件选择框
-- 注意必须用 powershell.exe(5.1)，pwsh 7 的 Get-Clipboard 没有 -Format
local PICK_PS = [[
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$files = @(Get-Clipboard -Format FileDropList -ErrorAction SilentlyContinue | Where-Object { $_ -and $_.FullName })
if ($files.Count -gt 0) { $files | ForEach-Object { $_.FullName }; exit 0 }
try {
  $img = Get-Clipboard -Format Image -ErrorAction Stop
  if ($img) {
    $p = Join-Path $env:TEMP ('clip-{0}.png' -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
    $img.Save($p, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Output $p
    exit 0
  }
} catch { }
Add-Type -AssemblyName System.Windows.Forms
$owner = New-Object System.Windows.Forms.Form
$owner.TopMost = $true; $owner.ShowInTaskbar = $false
$d = New-Object System.Windows.Forms.OpenFileDialog
$d.Multiselect = $true; $d.Title = 'Select files to upload'
if ($d.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) { $d.FileNames }
$owner.Dispose()
]]

local function pick_files()
	local ok, stdout = wezterm.run_child_process {
		'powershell.exe', '-NoProfile', '-STA', '-Command', PICK_PS,
	}
	local files = {}
	if ok and stdout then
		for line in stdout:gmatch('[^\r\n]+') do
			if line ~= '' then table.insert(files, line) end
		end
	end
	return files
end

local function ps_quote(s)
	return "'" .. s:gsub("'", "''") .. "'"
end

local function ensure_local_dir(dir)
	local q = ps_quote(dir)
	local cmd = "New-Item -ItemType Directory -Force -Path " .. q .. " | Out-Null; if (-not (Test-Path -LiteralPath " .. q .. " -PathType Container)) { exit 1 }"
	local ok = wezterm.run_child_process { SCP_SHELL, '-NoProfile', '-Command', cmd }
	return ok == true
end

local function base_name(p)
	p = p:gsub('[/\\]+$', '')
	return (p:gsub('.*[/\\]', ''))
end

local function is_clip_temp(p)
	if not p then return false end
	local b = base_name(p)
	return b:match('^clip%-') ~= nil or b:match('^wezterm%-clipboard%-') ~= nil
end

-- 只删本次取文件生成的那一份临时图，不扫描目录、不动其它文件
local function remove_this_clip_temp(p)
	if is_clip_temp(p) then
		local ok = wezterm.run_child_process { SCP_SHELL, '-NoProfile', '-Command', 'Remove-Item -LiteralPath ' .. ps_quote(p) .. ' -Force -ErrorAction SilentlyContinue' }
		return ok == true
	end
	return false
end

-- 在本地新标签页用 SCP_SHELL(pwsh 优先) 跑 scp（密码/指纹确认/2FA 在该标签页里交互输入）；成功自动关标签页（并把目的地路径写进剪贴板），失败停留看报错
-- pre_args 非空时先在同一标签页执行前置命令（如 ssh mkdir -p 建远程目录），失败停留看报错、不跑 scp
local function spawn_scp(window, pane, scp_args, dests, pre_args, clip_temp_path)
	local quoted = {}
	for _, a in ipairs(scp_args) do table.insert(quoted, ps_quote(a)) end
	local cleanup_cmd = ''
	if clip_temp_path and is_clip_temp(clip_temp_path) then
		cleanup_cmd = '; Remove-Item -LiteralPath ' .. ps_quote(clip_temp_path) .. ' -Force -ErrorAction SilentlyContinue'
	end
	local on_success = 'exit' .. cleanup_cmd
	if dests and #dests > 0 then
		local q = {}
		for _, d in ipairs(dests) do table.insert(q, ps_quote(d)) end
		on_success = 'try { Set-Clipboard -Value (@(' .. table.concat(q, ',') .. ') -join "`n") } catch {}' .. cleanup_cmd .. '; exit'
	end
	local cmd = ''
	if pre_args and #pre_args > 0 then
		local pq = {}
		for _, a in ipairs(pre_args) do table.insert(pq, ps_quote(a)) end
		cmd = '& ' .. table.concat(pq, ' ') .. '; $mcode = $LASTEXITCODE; if ($mcode -ne 0) { Write-Host "[mkdir exit code: $mcode]"' .. cleanup_cmd .. '; Read-Host "远程建目录失败，按回车关闭此标签页"; exit }; '
	end
	cmd = cmd .. '& ' .. table.concat(quoted, ' ')
		.. '; $code = $LASTEXITCODE; Write-Host "[scp exit code: $code]"'
		.. '; if ($code -eq 0) { ' .. on_success .. ' } else { Read-Host "传输失败，按回车关闭此标签页" }'
	window:perform_action(scp_act.SpawnCommandInNewTab {
		args = { SCP_SHELL, '-NoProfile', '-Command', cmd },
		domain = 'DefaultDomain', -- 必须在本地跑，不能进 SSH pane 的 domain
	}, pane)
end

local function scp_port_args(port)
	local args = { 'scp' }
	if port then
		table.insert(args, '-P')
		table.insert(args, port)
	end
	return args
end

local function remote_mkdir_args(host, port, remote_dir)
	local args = { 'ssh' }
	if port then
		table.insert(args, '-p')
		table.insert(args, port)
	end
	table.insert(args, host)
	-- ~ 开头时不能整体加引号（会挡住远端 shell 的 ~ 展开），只引 ~ 后面的部分
	local tilde, rest = remote_dir:match('^(~[^/]*)(.*)$')
	local quoted_dir
	if tilde and rest ~= '' then
		quoted_dir = tilde .. '/' .. "'" .. rest:sub(2):gsub("'", "'\\''") .. "'"
	elseif tilde then
		quoted_dir = tilde
	else
		quoted_dir = "'" .. remote_dir:gsub("'", "'\\''") .. "'"
	end
	table.insert(args, 'mkdir -p ' .. quoted_dir)
	return args
end

local function do_upload(window, pane, force_manual)
	with_host(window, pane, force_manual, function(host, port)
		local files = pick_files()
		if #files == 0 then
			window:toast_notification('scp 上传', '未选择文件', nil, 3000)
			return
		end
		window:perform_action(scp_act.PromptInputLine {
			description = '上传以下文件到 ' .. server_display(host, port) .. '（回车确认，' .. CANCEL_HINT .. '，可改目标目录）：\n'
				.. table.concat(files, '\n'),
			initial_value = with_slash(remote_dir(pane)),
			action = wezterm.action_callback(function(win, p, line)
				if not line or line == '' then
					for _, one in ipairs(files) do
						remove_this_clip_temp(one)
					end
					return
				end
				local args = scp_port_args(port)
				table.insert(args, '-r')
				for _, f in ipairs(files) do table.insert(args, f) end
				local dest_dir = with_slash(line)
				table.insert(args, host .. ':' .. dest_dir)
				local dests = {}
				for _, f in ipairs(files) do
					table.insert(dests, dest_dir .. base_name(f))
				end
				local clip_temp_path = nil
				for _, one in ipairs(files) do
					if is_clip_temp(one) then clip_temp_path = one; break end
				end
				spawn_scp(win, p, args, dests, remote_mkdir_args(host, port, dest_dir), clip_temp_path)
			end),
		}, pane)
	end)
end

local function do_download(window, pane, force_manual)
	with_host(window, pane, force_manual, function(host, port)
		window:perform_action(scp_act.PromptInputLine {
			description = '从 ' .. server_display(host, port) .. ' 下载，输入远程路径（例：~/file.txt）：',
			initial_value = with_slash(remote_dir(pane)),
			action = wezterm.action_callback(function(win, p, line)
				local path = line and line:match('^%s*(.-)%s*$')
				if not path or path == '' then return end
				if path == '~' or path == '~/' then
					win:toast_notification('scp 下载', '远程目录未检测到、已回退家目录，请补上文件名/相对路径', nil, 4000)
					return
				end
				win:perform_action(scp_act.PromptInputLine {
					description = '下载到本地目录（支持 ~，不存在将自动创建；回车确认，' .. CANCEL_HINT .. '）：',
					initial_value = DOWNLOAD_DIR,
					action = wezterm.action_callback(function(win2, p2, local_line)
						if not local_line or local_line:match('^%s*$') then return end
						local local_dir = expand_local_dir(local_line)
						if not local_dir then
							win2:toast_notification('scp 下载', '本地目录格式不正确（~用户名 不支持）', nil, 4000)
							return
						end
						if not ensure_local_dir(local_dir) then
							win2:toast_notification('scp 下载', '无法创建本地目录：' .. local_dir, nil, 4000)
							return
						end
						local args = scp_port_args(port)
						table.insert(args, '-r')
						table.insert(args, host .. ':' .. path)
						table.insert(args, local_dir .. '\\')
						local dests = {}
						local b = base_name(path)
						if b ~= '' and b ~= '.' and b ~= '..' then
							local clean_dir = local_dir:gsub('\\+$', '')
							table.insert(dests, clean_dir .. '\\' .. b)
						end
						spawn_scp(win2, p2, args, dests)
					end),
				}, p)
			end),
		}, pane)
	end)
end

config.keys = config.keys or {}
-- 普通上传/下载走 LEADER（Alt+Space 后按键）：小写 u 上传、小写 e 下载(extract)；大写 D 亦可（小写 d 已绑 DetachDomain）
-- Ctrl+Alt+U/D 已绑 ScrollByLine，Ctrl+Alt+Shift+U/D 改作强制手输服务器
table.insert(config.keys, {
	key = 'u', mods = 'LEADER',
	action = wezterm.action_callback(function(w, p) do_upload(w, p, false) end),
})
table.insert(config.keys, {
	key = 'U', mods = 'CTRL|ALT|SHIFT',
	action = wezterm.action_callback(function(w, p) do_upload(w, p, true) end),
})
table.insert(config.keys, {
	key = 'D', mods = 'LEADER|SHIFT',
	action = wezterm.action_callback(function(w, p) do_download(w, p, false) end),
})
table.insert(config.keys, {
	key = 'e', mods = 'LEADER',
	action = wezterm.action_callback(function(w, p) do_download(w, p, false) end),
})
table.insert(config.keys, {
	key = 'D', mods = 'CTRL|ALT|SHIFT',
	action = wezterm.action_callback(function(w, p) do_download(w, p, true) end),
})

-- 诊断（可选）：Ctrl+Alt+I 弹 toast 看当前 pane 能拿到什么，确认后可删
table.insert(config.keys, {
	key = 'i', mods = 'CTRL|ALT',
	action = wezterm.action_callback(function(window, pane)
		local info = pane:get_foreground_process_info()
		window:toast_notification('pane 信息',
			'解析结果=' .. (ssh_destination(pane) or '-')
			.. ' argv=' .. (info and table.concat(info.argv or {}, ' ') or '-'),
			nil, 8000)
	end),
})
-- ===== scp 上传/下载结束 =====

return config
