_G.P = vim.print

vim.pack.add({ { src = 'https://github.com/nvim-lua/plenary.nvim.git' } })
-- _G.log = require("plenary.log") -- REVIEW: only referenced in commented-out code (~1ms)

-- load a plugin on the first press of one of its keys, then replay the key.
-- global: lua/plugins/* are sourced by `runtime!`, outside this bundle
function _G.on_keys(keys, load)
	for _, k in ipairs(keys) do
		vim.keymap.set(k[1], k[2], function()
			for _, d in ipairs(keys) do
				pcall(vim.keymap.del, d[1], d[2])
			end
			load()
			local count = vim.v.count > 0 and vim.v.count or ""
			vim.api.nvim_feedkeys(count .. vim.keycode(k[2]), "mi", false)
		end)
	end
end
