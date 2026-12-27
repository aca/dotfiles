vim.schedule(function()
	-- A +qa invocation drains the queue during shutdown, before VimEnter.
	if vim.v.exiting == vim.NIL then
		require("lazy")
	end
end)
