local gopts = { silent = true }

-- FZF settings
vim.g.fzf_preview_window = { "right:50%:noborder", "ctrl-w" }
vim.g.fzf_buffers_jump = 1 -- [Buffers] Jump to the existing window if possible

if vim.env.TMUX then
	vim.g.fzf_layout = { tmux = "90%,80%" }
else
	vim.g.fzf_layout = {
		window = {
			width = 0.99,
			height = 0.8,
			relative = true,
		},
	}
end

-- FZF actions
vim.g.fzf_action = {
	["ctrl-h"] = "abort",
	["ctrl-l"] = "abort",
	["ctrl-t"] = "tab split",
	["ctrl-s"] = "split",
	["ctrl-v"] = "vsplit",
}


vim.keymap.set("v", "<c-f>", 'y:Rg <C-R>"<CR>', gopts)
vim.keymap.set("n", "<m-f>", ":RgWithFile<CR>", gopts)
vim.keymap.set("n", "<leader>fw", ":Rg <C-R><C-W><CR>", gopts)
vim.keymap.set("n", "<leader>fW", ":Rg <C-R><C-A><CR>", gopts)
vim.keymap.set("v", "<leader>fw", 'y:Rg <C-R>"<CR>', gopts)
-- vim.keymap.set("n", "<leader>fm", ":FZFMarks<CR>", opts) -- REVIEW: :FZFMarks does not exist (no fzf_command_prefix)
vim.keymap.set("n", "<leader>fm", ":Marks<CR>", gopts)
vim.keymap.set("n", "<leader>fl", ":BLines<CR>", gopts)
vim.keymap.set("n", "<leader>fh", ":History<CR>", gopts)
-- vim.keymap.set("n", "<leader>'", ":FZFMarks<CR>", opts) -- REVIEW: :FZFMarks does not exist (no fzf_command_prefix)
vim.keymap.set("n", "<leader>'", ":Marks<CR>", gopts)
vim.keymap.set("n", "<leader>b", ":Buffers<CR>", gopts)
vim.keymap.set("n", "<leader>fc", ":Commits<CR>", gopts)



-- Terminal mappings for FZF
vim.api.nvim_create_autocmd("FileType", {
	pattern = "fzf",
	callback = function()
		vim.keymap.set("t", "<c-j>", "<c-j>", { buffer = true })
		vim.keymap.set("t", "<c-k>", "<c-k>", { buffer = true })
		-- REVIEW: TermOpen maps in lazy/51_keymap.lua took these over, so <Esc> did not
		-- close fzf and fzf_action ctrl-h/ctrl-l never fired (outside tmux)
		vim.keymap.set("t", "<esc>", "<esc>", { buffer = true })
		vim.keymap.set("t", "<c-h>", "<c-h>", { buffer = true })
		vim.keymap.set("t", "<c-l>", "<c-l>", { buffer = true })
	end,
})
