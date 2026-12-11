local vim = vim

-- restore cursor position on start (:h last-position-jump)
vim.api.nvim_create_autocmd("BufRead", {
	group = vim.api.nvim_create_augroup("RestoreCursor", {}),
	callback = function(args)
		vim.api.nvim_create_autocmd("BufWinEnter", {
			once = true,
			buffer = args.buf,
			callback = function()
				local ft = vim.bo[args.buf].filetype
				if ft:match("commit") or ft == "gitrebase" or ft == "xxd" or vim.wo.diff then
					return
				end
				local line = vim.api.nvim_buf_get_mark(args.buf, '"')[1]
				if line > 0 and line <= vim.api.nvim_buf_line_count(args.buf) then
					vim.cmd([[normal! g`"]])
				end
			end,
		})
	end,
})

-- if vim.fn.isdirectory(vim.api.nvim_buf_get_name(0)) == 1 then
-- 	vim.pack.add({ { src = "https://github.com/justinmk/vim-dirvish.git" } })
-- 	-- vim.cmd("execute 'Dirvish %'")
-- end
