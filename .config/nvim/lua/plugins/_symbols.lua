vim.api.nvim_create_autocmd("CmdUndefined", {
	pattern = "Symbols*",
	once = true,
	callback = function()
		vim.pack.add({ { src = "https://github.com/oskarrrrrrr/symbols.nvim.git" } })
		local recipes = require("symbols.recipes")
		require("symbols").setup(recipes.DefaultFilters, recipes.AsciiSymbols, {})
	end,
})

vim.keymap.set("n", "<leader>s", "<cmd>SymbolsToggle<CR>")
-- vim.keymap.set("n", ",S", "<cmd> SymbolsClose<CR>")
