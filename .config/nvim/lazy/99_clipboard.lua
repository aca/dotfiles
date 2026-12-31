local vim = vim

-- explicit provider: autodetection in provider#clipboard# costs ~400ms on the
-- first yank/delete. pbcopy/pbpaste are the nix shims (wl-copy or xsel inside)
-- and exist on darwin natively.
if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
	vim.g.clipboard = "osc52"
	vim.opt.clipboard = { "unnamedplus" }
	return
end

vim.g.clipboard = {
	name = "pbcopy",
	copy = { ["+"] = "pbcopy", ["*"] = "pbcopy" },
	paste = { ["+"] = "pbpaste", ["*"] = "pbpaste" },
	cache_enabled = 1,
}

-- if vim.loop.os_uname().sysname == "Darwin" then -- REVIEW: vim.loop is deprecated
if vim.uv.os_uname().sysname == "Darwin" then
	vim.opt.clipboard = { "unnamed" }
else
	vim.opt.clipboard = { "unnamed", "unnamedplus" }
end
