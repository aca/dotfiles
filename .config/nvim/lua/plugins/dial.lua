on_keys({
	{ "n", "<C-a>" },
	{ "n", "<C-x>" },
	{ "n", "g<C-a>" },
	{ "n", "g<C-x>" },
	{ "x", "<C-a>" },
	{ "x", "<C-x>" },
	{ "x", "g<C-a>" },
	{ "x", "g<C-x>" },
}, function()
	vim.pack.add({ { src = "https://github.com/monaqa/dial.nvim.git" } })
	local augend = require("dial.augend")
	require("dial.config").augends:register_group({
		default = {
			augend.decimal_fraction.new({ signed = true }),
			augend.integer.alias.decimal_int,
			augend.date.alias["%Y-%m-%d"],
			augend.date.alias["%Y/%m/%d"],
			augend.constant.alias.bool,
		},
	})

	local m = require("dial.map")
	local map = function(mode, lhs, dir, dmode)
		vim.keymap.set(mode, lhs, function()
			m.manipulate(dir, dmode)
		end)
	end
	map("n", "<C-a>", "increment", "normal")
	map("n", "<C-x>", "decrement", "normal")
	map("n", "g<C-a>", "increment", "gnormal")
	map("n", "g<C-x>", "decrement", "gnormal")
	-- visual <C-a> is progressive (was `vnoremap <C-a> g<C-a>` in 51_keymap)
	map("x", "<C-a>", "increment", "gvisual")
	map("x", "<C-x>", "decrement", "gvisual")
	map("x", "g<C-a>", "increment", "visual")
	map("x", "g<C-x>", "decrement", "visual")
end)
