local function substitute()
	vim.pack.add({ { src = "https://github.com/gbprod/substitute.nvim" } })
	local plugin = require("substitute")
	plugin.setup()
	vim.keymap.set("n", "s", plugin.operator)
	vim.keymap.set("n", "ss", plugin.line)
	vim.keymap.set("x", "s", plugin.visual)
	return plugin
end

vim.keymap.set("n", "s", function()
	substitute().operator()
end)
vim.keymap.set("n", "ss", function()
	substitute().line()
end)
vim.keymap.set("x", "s", function()
	substitute().visual()
end)
