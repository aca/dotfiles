local directions = {
	h = { name = "left", flag = "-L", edge = "left", step = -1 },
	j = { name = "down", flag = "-D", edge = "bottom", step = 1 },
	k = { name = "up", flag = "-U", edge = "top", step = -1 },
	l = { name = "right", flag = "-R", edge = "right", step = 1 },
}

local function pane(dir, resize)
	if vim.env.TMUX then
		local target = vim.env.TMUX_PANE or ""
		if resize then
			vim.system({ "tmux", "resize-pane", "-t", target, dir.flag })
		else
			-- Match the tmux bindings: stop at the edge instead of wrapping.
			local edge = "#{pane_at_" .. dir.edge .. "}"
			vim.system({ "tmux", "if-shell", "-F", "-t", target, edge, "", "select-pane " .. dir.flag })
		end
	elseif vim.env.REX_BLOCK then
		local bin = vim.env.REX_BIN_DIR
		local rex = bin and (bin .. "/rex") or "rex"
		if resize then
			vim.system({ rex, "do", "pane.resize", "direction=" .. dir.name })
		else
			vim.system({ rex, "focus", dir.name })
		end
	end
end

for key, dir in pairs(directions) do
	vim.keymap.set("n", "<C-" .. key .. ">", function()
		if vim.fn.winnr(key) ~= vim.fn.winnr() then
			vim.cmd.wincmd(key)
		else
			pane(dir, false)
		end
	end)

	vim.keymap.set("n", "<A-" .. key .. ">", function()
		-- Move the right/bottom divider, or the opposite one at the edge.
		local horizontal = key == "h" or key == "l"
		local move = horizontal and vim.fn.win_move_separator or vim.fn.win_move_statusline
		local win = vim.fn.winnr()
		if vim.fn.winnr(horizontal and "l" or "j") == win then
			local prev = vim.fn.winnr(horizontal and "h" or "k")
			if prev == win then
				return pane(dir, true)
			end
			win = prev
		end
		move(win, dir.step)
	end)
end

-- Tell tmux that this pane is running nvim, so its bindings can pass on
-- C-hjkl and M-hjkl without running ps. Skip nvim inside :terminal.
if vim.env.TMUX_PANE and not vim.env.NVIM then
	local function mark(...)
		return vim.system({ "tmux", "set-option", "-p", "-t", vim.env.TMUX_PANE, ... })
	end
	local function set()
		mark("@is_vim", "1")
	end
	local group = vim.api.nvim_create_augroup("tmux_is_vim", {})
	vim.api.nvim_create_autocmd("VimResume", { group = group, callback = set })
	vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
		group = group,
		callback = function()
			mark("-u", "@is_vim"):wait(500)
		end,
	})
	set() -- this file is loaded at startup, around VimEnter
end
