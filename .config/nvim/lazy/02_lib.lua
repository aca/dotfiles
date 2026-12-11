_G.P = vim.print

-- Install fzf before the slower LSP work. A command or :Rg can arrive
-- before the timer, so load on the first command/function lookup as well.
local fzf_group = vim.api.nvim_create_augroup("LoadFzf", {})
local function load_fzf()
	if not fzf_group then return end
	vim.api.nvim_del_augroup_by_id(fzf_group)
	fzf_group = nil
	vim.pack.add({
		{ src = "https://github.com/junegunn/fzf.git" },
		{ src = "https://github.com/junegunn/fzf.vim.git" },
	})
	-- fzf.vim missed the initial BufWinEnter. Seed its buffer history.
	vim.api.nvim_exec_autocmds("BufWinEnter", { group = "fzf_buffers", modeline = false })
end
vim.api.nvim_create_autocmd("CmdUndefined", {
	group = fzf_group,
	pattern = { "Files", "Buffers", "History", "BLines", "Marks", "Commits", "FZF" },
	callback = load_fzf,
})
vim.api.nvim_create_autocmd("FuncUndefined", { group = fzf_group, pattern = "fzf#*", callback = load_fzf })
later(load_fzf)

later(function()
	vim.pack.add({ { src = "https://github.com/nvim-lua/plenary.nvim.git" } })
end)
-- _G.log = require("plenary.log") -- REVIEW: only referenced in commented-out code (~1ms)

-- load a plugin on the first press of one of its keys, then replay the key.
-- global: lua/plugins/* are sourced individually, outside this bundle
function _G.on_keys(keys, load)
	for _, k in ipairs(keys) do
		vim.keymap.set(k[1], k[2], function()
			for _, d in ipairs(keys) do
				pcall(vim.keymap.del, d[1], d[2])
			end
			load()
			local count = vim.v.count > 0 and vim.v.count or ""
			vim.api.nvim_feedkeys(count .. vim.keycode(k[2]), "mi", false)
		end)
	end
end
