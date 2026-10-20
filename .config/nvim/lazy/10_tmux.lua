-- REVIEW: setup runs `tmux -V` (blocking io.popen) inside tmux, ~4.6ms of the
-- lazy bundle; now loaded on the first press of one of its keys
-- vim.pack.add({ { src = 'https://github.com/aca/tmux.nvim' } })
-- require("tmux").setup({
--     copy_sync = {
--         enable = false,
--     },
-- })
local tmux_keys = {}
for _, k in ipairs({ "h", "j", "k", "l" }) do
	for _, mod in ipairs({ "C-", "A-", "C-A-" }) do
		tmux_keys[#tmux_keys + 1] = { "n", "<" .. mod .. k .. ">" }
	end
end
on_keys(tmux_keys, function()
	vim.pack.add({ { src = 'https://github.com/aca/tmux.nvim' } })
	require("tmux").setup({
		copy_sync = {
			enable = false,
		},
	})
end)
