-- pack.add moved to lazy/20_fzf.lua: keymaps/commands here only reference the
-- plugin at execution time, so it does not need to be on rtp before first paint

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

-- REVIEW: laststatus is always 0 (init/98_ui.lua), so this save/restore is a no-op
-- -- Autocommands for FZF
-- vim.api.nvim_create_autocmd("FileType", {
-- 	pattern = "fzf",
-- 	callback = function()
-- 		-- Store laststatus and set to 0
-- 		local laststatus = vim.opt.laststatus:get()
-- 		vim.opt.laststatus = 0
--
-- 		-- Restore laststatus when leaving buffer
-- 		vim.api.nvim_create_autocmd("BufLeave", {
-- 			buffer = 0,
-- 			callback = function()
-- 				vim.opt.laststatus = laststatus
-- 			end,
-- 		})
-- 	end,
-- })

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

-- FZF settings
vim.g.fzf_preview_window = { "right:50%:noborder", "ctrl-w" }
vim.g.fzf_buffers_jump = 1 -- [Buffers] Jump to the existing window if possible

-- Key mappings
local opts = { silent = true }

vim.keymap.set("n", "<m-f>", ":RgWithFile<CR>", opts)
vim.keymap.set("v", "<c-f>", 'y:Rg <C-R>"<CR>', opts)
vim.keymap.set("n", "<c-f>", ":Rg<CR>", opts)
vim.keymap.set("n", "<leader>fw", ":Rg <C-R><C-W><CR>", opts)
vim.keymap.set("n", "<leader>fW", ":Rg <C-R><C-A><CR>", opts)
vim.keymap.set("v", "<leader>fw", 'y:Rg <C-R>"<CR>', opts)
-- vim.keymap.set("n", "<leader>fm", ":FZFMarks<CR>", opts) -- REVIEW: :FZFMarks does not exist (no fzf_command_prefix)
vim.keymap.set("n", "<leader>fm", ":Marks<CR>", opts)
vim.keymap.set("n", "<leader>fl", ":BLines<CR>", opts)
vim.keymap.set("n", "<leader>ff", ":Files<CR>", opts)
vim.keymap.set("n", "<leader>fh", ":History<CR>", opts)
-- vim.keymap.set("n", "<leader>'", ":FZFMarks<CR>", opts) -- REVIEW: :FZFMarks does not exist (no fzf_command_prefix)
vim.keymap.set("n", "<leader>'", ":Marks<CR>", opts)
vim.keymap.set("n", "<leader>b", ":Buffers<CR>", opts)
vim.keymap.set("n", "<leader>fc", ":Commits<CR>", opts)

-- Rg: rg in dir
-- Rg!: rg in dir with path
-- ctrl-f: pick a file (fuzzy), then search only inside it
vim.api.nvim_create_user_command("Rg", function(opts)
	local query = opts.args
	local nth = opts.bang and "1,3.." or "3.."
	-- file picked with ctrl-f (empty = whole dir); every rg run reads it
	local state = vim.fn.tempname()
	vim.fn.writefile({}, state)
	-- -H: keep "file:line:text" format even when searching a single file
	local function rg(q)
		return "read -r f < " .. state .. "; rg -L --hidden --no-messages --line-number -H --color=always --no-heading --smart-case -- " .. q .. ' ${f:+"$f"} 2>/dev/null'
	end

	local initial_cmd = rg(vim.fn.shellescape(query))

	local preview_opts = {
		options = {
			"--info=inline-right",
			"--prompt",
			"λ ",
			"--nth",
			nth,
			"--delimiter",
			":",
			"--bind",
			"change:reload:" .. rg("{q}") .. " || true",
			"--bind",
			"start:unbind(change)",
			"--bind",
			"ctrl-r:transform:[[ $FZF_PROMPT =~ regex ]] && echo 'unbind(change)+change-prompt(λ )+enable-search+reload("
				.. rg('""')
				.. " || true)' || echo 'rebind(change)+change-prompt(λ [regex] )+disable-search+reload("
				.. rg("{q}")
				.. " || true)'",
			-- ctrl-f: pick a file in a nested fzf, write it to state, then reload so
			-- search is scoped to that file. Enter is left as fzf.vim's default accept
			-- — the nested picker owns its own Enter. fd is piped explicitly because
			-- fzf.vim exports FZF_DEFAULT_COMMAND as the rg grep command.
			"--bind",
			"ctrl-f:execute(f=$(fd -L --hidden --type f --type symlink -E .git | fzf --prompt 'file> ') && printf '%s' \"$f\" > "
				.. state
				.. ")+change-prompt(λ )+change-nth("
				.. nth
				.. ")+unbind(change)+enable-search+reload("
				.. rg('""')
				.. " || true)",
			"--border-label-pos",
			"bottom",
			"--border-label",
			" ctrl-r: fuzzy/regex | ctrl-f: file | ctrl-w: preview ",
		},
	}

	local preview = vim.fn["fzf#vim#with_preview"](preview_opts)
	vim.fn["fzf#vim#grep"](initial_cmd, 1, preview, 0)
end, { bang = true, nargs = "*" })
