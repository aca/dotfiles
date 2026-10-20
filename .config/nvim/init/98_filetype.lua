local vim = vim

-- vim.filetype.add({
-- 	extension = {
-- 		pc = "c",
-- 		tyson = "typescript",
-- 		-- agl = "agl",
--         smd = "markdown",
-- 	},
-- 	filename = {
-- 		["justfile"] = "just",
-- 	},
-- })

-- vim.api.nvim_create_autocmd("FileType", {
-- 	pattern = "go",
-- 	callback = function()
-- 		vim.bo.expandtab = false
-- 	end,
-- })
--
-- vim.api.nvim_create_autocmd("FileType", {
-- 	pattern = "markdown",
-- 	callback = function()
-- 		vim.o.textwidth = 80
-- 		vim.o.signcolumn = "no"
-- 	end,
-- })


-- shebang handler
local shebang_filetypes = {
	deno = "typescript",
	bun = "typescript",
	python = "python",
	elvish = "elvish",
	fish = "fish",
}

-- vim.filetype.add forces require("vim.filetype") (~0.9ms), so defer it until
-- just before the first file is read; detection itself runs on BufRead, after
-- BufReadPre, so registration here is still in time for the first file.
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "StdinReadPre" }, {
	callback = function()
		vim.filetype.add({
			pattern = {
				[".*"] = {
					function(_, bufnr)
						if not bufnr then
							return
						end
						local line = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
						if line:sub(1, 2) ~= "#!" then
							return
						end
						for word in line:gmatch("%S+") do
							local name = word:match("[^/]+$") or ""
							-- exact match, or letter-prefix so python3/python3.12 also match
							local ft = shebang_filetypes[name] or shebang_filetypes[name:match("^%a+")]
							if ft then
								return ft
							end
						end
					end,
					{ priority = -math.huge },
				},
			},
		})
		return true -- delete this autocmd after the first run
	end,
})
