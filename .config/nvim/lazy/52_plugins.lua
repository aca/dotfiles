-- vim.pack.add({ { src = 'https://github.com/nvim-lua/plenary.nvim.git' } }) -- REVIEW: already added in 02_lib.lua
-- vim.pack.add({ { src = 'https://github.com/IndianBoy42/tree-sitter-just.git' } })
-- vim.pack.add({ { src = 'https://github.com/inkarkat/vim-ReplaceWithRegister.git' } })
later(function()
	vim.pack.add({ { src = "https://github.com/tpope/vim-eunuch.git" } })
end)

-- quickfix improvement
-- vim.pack.add({ { src = 'https://github.com/stefandtw/quickfix-reflector.vim.git' } })
later(function()
	vim.pack.add({ { src = "https://github.com/stevearc/quicker.nvim" } })
	require("quicker").setup()
end)

-- vim.cmd.packadd("vim-dirdiff") -- REVIEW: vim-dirdiff is not installed, :DirDiff does not exist

-- this cause slowdown on large file
-- vim.pack.add({ { src = 'https://github.com/mcauley-penney/visual-whitespace.nvim' } })
-- require("visual-whitespace")

-- vim.pack.add({ { src = 'https://github.com/catgoose/nvim-colorizer.lua.git' } })
-- require("colorizer").setup()

-- vim.cmd.packadd("nvim-luadev")
--
-- vim.cmd [[ 
-- nmap <leader>r <Plug>(Luadev-RunLine)
-- ]]



-- vim.pack.add({ { src = 'https://github.com/jake-stewart/auto-cmdheight.nvim' } })
-- require("auto-cmdheight").setup({
--     max_lines = 10,
--     duration = 2,
--     remove_on_key = true,
--     clear_always = false,
-- })

-- Keep insert-mode hooks and mapping providers available immediately.
-- Other plugins run in runtimepath order, sharing the queue's per-turn budget.
local immediate = {
	["autopairs.lua"] = true,
	["korean_fcitx5.lua"] = true,
	["dial.lua"] = true,
	["surround.lua"] = true,
	["_substitue.lua"] = true,
	["_treesj.lua"] = true,
	["_symbols.lua"] = true,
	["_tabout.lua"] = true,
}
for _, path in ipairs(vim.api.nvim_get_runtime_file("lua/plugins/*", true)) do
	if immediate[path:match("[^/]+$")] then
		vim.cmd.source(path)
	else
		later(function() vim.cmd.source(path) end)
	end
end

vim.cmd([[
        runtime! lua/command/*
        runtime! lua/autocmd/*
        runtime! local/*
        runtime! lua/dev/*
        runtime! lua/dev/gofix/*
]])

later(function()
	vim.g.swap_no_default_key_mappings = 1
	vim.pack.add({
		{ src = "https://github.com/machakann/vim-swap.git" },
		{ src = "https://github.com/lewis6991/fileline.nvim.git" },
	})
	vim.keymap.set("n", "g<", "<Plug>(swap-prev)")
	vim.keymap.set("n", "g>", "<Plug>(swap-next)")
end)

-- vim.cmd([[
-- let g:nf_map_next=']f'
-- let g:nf_map_previous='[f'
-- lua vim.pack.add({ { src = 'https://github.com/tyru/nextfile.vim.git' } })
-- ]])

-- etc
vim.cmd([[
imap <silent><c-d> <c-r>=strftime("## %Y-%m-%d %a %H:%M:%S %Z")<cr><cr>
]])
