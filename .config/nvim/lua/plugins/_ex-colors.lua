-- REVIEW: only needed to regenerate init/99_colors.lua (~7ms of the lazy bundle);
-- now loaded on first :ExColors
-- if vim.uv.available_parallelism() > 4 then
--     vim.pack.add({ { src = 'https://github.com/aileot/ex-colors.nvim.git' } })
--     require("ex-colors").setup()
-- end
vim.api.nvim_create_autocmd("CmdUndefined", {
	pattern = "ExColors",
	once = true,
	callback = function()
		vim.pack.add({ { src = 'https://github.com/aileot/ex-colors.nvim.git' } })
		require("ex-colors").setup()
	end,
})
