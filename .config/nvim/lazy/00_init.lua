
-- regenerate helptags only when a plugin is installed/updated, instead of
-- "helptags ALL" (~30ms) on a timer every session (was in 99_last.lua).
-- Registered first so pack.add calls later in this bundle are covered.
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function()
		vim.cmd([[ silent! helptags ALL ]])
	end,
})
