-- REVIEW: treesj setup was ~8ms of the lazy bundle; now loaded on first use of
-- its keys (<leader>j is ours, <leader>m/<leader>s are treesj defaults)
-- vim.pack.add({ { src = "https://github.com/wansmer/treesj.git" } })
--
-- require("treesj").setup()
-- vim.keymap.set('n', '<leader>j', require('treesj').toggle)
on_keys({ { "n", "<leader>j" }, { "n", "<leader>m" }, { "n", "<leader>s" } }, function()
	vim.pack.add({ { src = "https://github.com/wansmer/treesj.git" } })
	require("treesj").setup()
	vim.keymap.set('n', '<leader>j', require('treesj').toggle)
end)
