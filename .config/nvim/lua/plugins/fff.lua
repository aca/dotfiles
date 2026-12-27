local vim = vim

-- -- vertico-style: full-width block at the bottom, prompt above candidates, preview on the right
-- vim.g.fff = {
-- 	prompt = "Find file: ",
-- 	layout = {
-- 		prompt_position = "top",
-- 		preview_position = "right",
-- 		border = "none",
-- 		show_scrollbar = false,
-- 		min_list_height = 0, -- never auto-hide the preview
-- 	},
-- }
--
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		if ev.data.spec.name == "fff" and (ev.data.kind == "install" or ev.data.kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("fff")
			end
			require("fff.download").download_or_build_binary()
		end
	end,
})

-- No default picker uses fff. Defer its directory index until the first query.
vim.g.fff = vim.tbl_extend("keep", vim.g.fff or {}, { lazy_sync = true })
vim.pack.add({ { src = "https://github.com/dmtrKovalenko/fff" } })

-- on a fresh install fff comes from the lockfile via an earlier vim.pack.add,
-- before the hook above exists, so build the binary here if it's missing
if not vim.uv.fs_stat(require("fff.download").get_binary_path()) then
	require("fff.download").download_or_build_binary()
end

-- { "fz",
--   function() require('fff').live_grep({ grep = { modes = { 'fuzzy', 'plain' } } }) end,
--   desc = 'Live fffuzy grep',
-- },

-- vim.keymap.set("n", "<c-f>", function()
-- 	require("fff").live_grep({ grep = { modes = { "fuzzy", "plain" } } })
-- end)

-- -- fff's layout math reserves rows for borders even with border = "none",
-- -- leaving see-through gaps. Pin the windows flush to the bottom instead.
-- local HEIGHT = 12
-- local PREVIEW_WIDTH = 0.5
-- local layout = require("fff.layout")
-- local compute = layout.compute
-- layout.compute = function(...)
-- 	local r = compute(...)
-- 	local l, w = r.layout, r.win_configs
-- 	-- with ui2 the cmdline is a window we can draw over; without it the row is reserved
-- 	local ui2 = require("vim._core.ui2")
-- 	local cmd = ui2.wins and ui2.wins.cmd
-- 	local over_cmd = cmd and vim.api.nvim_win_is_valid(cmd)
-- 	local top = vim.o.lines - (over_cmd and 0 or vim.o.cmdheight) - (vim.o.laststatus > 0 and 1 or 0) - HEIGHT
-- 	local pw = w.preview and math.floor(vim.o.columns * PREVIEW_WIDTH) or 0
-- 	local lw = vim.o.columns - pw
-- 	l.input_row, l.input_col, l.input_width = top, 0, lw
-- 	l.list_row, l.list_col, l.list_width, l.list_height = top + 1, 0, lw, HEIGHT - 1
-- 	w.input.row, w.input.col, w.input.width = l.input_row, 0, lw
-- 	w.list.row, w.list.col, w.list.width, w.list.height = l.list_row, 0, lw, l.list_height
-- 	if w.preview then
-- 		-- left edge only, as a separator from the list
-- 		l.preview = { row = top, col = lw + 1, width = pw - 1, height = HEIGHT }
-- 		w.preview.row, w.preview.col, w.preview.width, w.preview.height = top, lw, pw - 1, HEIGHT
-- 		w.preview.border = { "", "", "", "", "", "", "", "│" }
-- 	end
-- 	if over_cmd then
-- 		local z = vim.api.nvim_win_get_config(cmd).zindex + 1
-- 		w.input.zindex, w.list.zindex = z + 1, z
-- 		if w.preview then w.preview.zindex = z end
-- 	end
-- 	return r
-- end
--
-- -- fff refreshes the preview synchronously on every keystroke and cursor move.
-- -- Route all of it through one trailing debounce so typing never waits on it.
-- -- Own timer (not fff's S.preview_timer): fff deepcopies its state on close.
-- local PREVIEW_DELAY = 50
-- local pm = require("fff.picker_ui.preview_manager")
-- local pui = require("fff.picker_ui.picker_ui")
-- local update_preview = pm.update_preview
-- local preview_timer = vim.uv.new_timer()
-- local function update_preview_debounced()
-- 	preview_timer:stop()
-- 	preview_timer:start(PREVIEW_DELAY, 0, vim.schedule_wrap(function()
-- 		if pui.state.active then update_preview() end
-- 	end))
-- end
-- pm.update_preview, pm.update_preview_debounced = update_preview_debounced, update_preview_debounced
-- pui.update_preview, pui.update_preview_debounced = update_preview_debounced, update_preview_debounced
--
-- -- no "Last Match (combo)" header: it's sized for a bordered list and spills into the preview
-- require("fff.list_separator").update = function() end
--
-- -- no file icons: fff has no option, so make provider lookup fail
-- require("fff.file_picker.icons").setup_failed = true
--
-- --
--
-- -- vim.keymap.set("n", "<c-f>", function()
-- -- 	require("minibuffer.integrations.fff").file_search({})
-- -- end, { desc = "FFFind" })
-- --
-- -- vim.keymap.set(
-- --   "n",
-- --   "<c-f>",
-- --   require("minibuffer.builtin.live-grep"),
-- --   { desc = "Live grep" }
-- -- )
-- --
-- -- vim.keymap.set(
-- --   "n",
-- --   "<leader>ff",
-- --   require("minibuffer.builtin.files"),
-- --   { desc = "Find files" }
-- -- )
-- --
-- -- local picker_ui = require("fff.picker_ui")
-- -- picker_ui.open = require("minibuffer.integrations.fff")
-- --
-- -- vim.keymap.set("n", "<leader>ff", require("minibuffer.builtin.files"))
-- vim.keymap.set("n", "<leader>ff", function() require("fff").find_files() end, { desc = "FFFind files" })
