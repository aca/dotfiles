
-- vim.api.nvim_create_autocmd('LspDetach', { command = 'setl foldexpr<' })

-- print("set foldmethod")
-- -- Default to treesitter folding
-- vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

-- vim.wo.foldmethod = 'expr'
-- vim.wo.foldexpr = vim.treesitter.foldexpr

-- Prefer LSP folding if client supports it
