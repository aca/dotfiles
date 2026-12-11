-- print("not executed")

-- local hostname = vim.uv.os_gethostname()
--
-- if hostname ~= "root" and hostname ~= "sm-a556e" then
-- 	return
-- end

-- say hellop world

vim.g.copilot_enabled = false -- Enable suggestions manually with :Copilot enable.
vim.g.copilot_no_tab_map = true
vim.g.copilot_proxy_strict_ssl = false

vim.keymap.set("i", "<c-f>", function()
	if not vim.g.loaded_copilot then return "\r" end
	local keys = vim.fn["copilot#Accept"]("\r")
	-- ui2 keeps the expression-register command visible even with silent=true.
	-- Keep Copilot's deletion/cursor keys, but paste without opening a cmdline.
	local paste = vim.keycode("<Cmd>call nvim_paste(copilot#TextQueuedForInsertion(), v:false, -1)<CR>")
	for _, prefix in ipairs({ "<C-R><C-R>=", "<C-R><C-O>=" }) do
		local expression = vim.keycode(prefix) .. "copilot#TextQueuedForInsertion()\r"
		local first, last = keys:find(expression, 1, true)
		if first then
			return keys:sub(1, first - 1) .. paste .. keys:sub(last + 1)
		end
	end
	return keys
end, {
	expr = true,
	silent = true,
	replace_keycodes = false,
})

-- vim.keymap.set("i", "<c-f>", "<plug>(copilot-accept-line)")

-- Copilot is disabled until explicitly requested. Its VimEnter hook has
-- already passed when loaded here, so initialize on the first command.
vim.api.nvim_create_autocmd("CmdUndefined", {
	pattern = "Copilot",
	once = true,
	callback = function()
		vim.pack.add({ { src = "https://github.com/github/copilot.vim.git" } })
		vim.fn["copilot#Init"]()
	end,
})
