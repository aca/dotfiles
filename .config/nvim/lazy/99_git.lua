-- REVIEW: command-only plugins, loaded on first use of one of their commands
-- vim.pack.add({ { src = 'https://github.com/tpope/vim-fugitive.git' } })
-- vim.pack.add({ { src = 'https://github.com/TimUntersberger/neogit.git' } })
local function load_fugitive()
	pcall(vim.api.nvim_del_user_command, "G")
	pcall(vim.api.nvim_del_user_command, "Git")
	vim.pack.add({ { src = 'https://github.com/tpope/vim-fugitive.git' } })
end
-- :G/:Git are ambiguous with :Gitsigns, so CmdUndefined never fires for them
for _, name in ipairs({ "G", "Git" }) do
	vim.api.nvim_create_user_command(name, function(o)
		load_fugitive()
		local range = o.range > 0 and (o.line1 .. "," .. o.line2) or ""
		vim.cmd(o.mods .. " " .. range .. name .. (o.bang and "!" or "") .. " " .. o.args)
	end, { nargs = "*", bang = true, range = true })
end
-- the rest (:Gdiffsplit, :Gread, :GBrowse, ...)
vim.api.nvim_create_autocmd("CmdUndefined", {
	pattern = "G*",
	once = true,
	callback = load_fugitive,
})
vim.api.nvim_create_autocmd("CmdUndefined", {
	pattern = "Neogit*",
	once = true,
	callback = function()
		vim.pack.add({ { src = 'https://github.com/TimUntersberger/neogit.git' } })
	end,
})

later(function()
	vim.pack.add({ { src = 'https://github.com/lewis6991/gitsigns.nvim.git' } })

	require("gitsigns").setup()
end)
