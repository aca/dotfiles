-- Key mappings
local gopts = { silent = true }

vim.keymap.set("n", "<c-f>", ":Rg<CR>", gopts)
vim.keymap.set("n", "<leader>ff", ":Files<CR>", gopts)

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
