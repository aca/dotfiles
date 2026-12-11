-- Copy the current file path and line number as filename:linenr.
local vim = vim
vim.api.nvim_create_user_command("YankPath", function()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		vim.notify("YankPath: current buffer has no file path", vim.log.levels.WARN)
		return
	end

	local loc = vim.fn.fnamemodify(path, ":~") .. ":" .. vim.api.nvim_win_get_cursor(0)[1]
	vim.fn.setreg("+", loc, "v")
	vim.fn.setreg("*", loc, "v")
	print(loc)
end, { desc = "Copy the current file path and line number" })

vim.keymap.set("n", "yp", "<Cmd>YankPath<CR>", { desc = "Copy file path and line number" })
