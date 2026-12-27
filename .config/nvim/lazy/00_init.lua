-- Cache required modules after the first frame. The two entry bundles are
-- already bytecode and should not pass through the loader cache.
vim.loader.enable()

-- Share a short time budget between the jobs in this compiled bundle. Yield
-- through a timer (not a chain of schedule callbacks) so input gets a turn.
local pending = {}
local function run_next()
	if vim.v.exiting ~= vim.NIL then
		return
	end
	local deadline = vim.uv.hrtime() + 2000000
	repeat
		local ok, err = pcall(pending[1])
		table.remove(pending, 1)
		if not ok then
			vim.notify(tostring(err), vim.log.levels.ERROR)
		end
	until #pending == 0 or vim.uv.hrtime() >= deadline
	if #pending > 0 then
		vim.defer_fn(run_next, 1)
	end
end

local function later(job)
	pending[#pending + 1] = job
	if #pending == 1 then
		vim.defer_fn(run_next, 1)
	end
end

-- regenerate helptags only when a plugin is installed/updated, instead of
-- "helptags ALL" (~30ms) on a timer every session (was in 99_last.lua).
-- Registered first so pack.add calls later in this bundle are covered.
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function()
		vim.cmd([[ silent! helptags ALL ]])
	end,
})
