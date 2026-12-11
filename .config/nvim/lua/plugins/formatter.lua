vim.pack.add({ { src = "https://github.com/stevearc/conform.nvim" } })

require("conform").setup({
	-- use the attached lsp formatter when there is one, the list below is the fallback
	default_format_opts = { lsp_format = "prefer" },
	formatters_by_ft = {
		lua = { "stylua", lsp_format = "never" }, -- lua_ls formatter differs from stylua
		-- pyrefly has no formatter
		python = { "ruff_organize_imports", "ruff_format" },
		javascript = { "oxfmt", "biome", "prettierd", "prettier", stop_after_first = true },
		typescript = { "oxfmt", "biome", "prettierd", "prettier", stop_after_first = true },
		javascriptreact = { "oxfmt", "biome", "prettierd", "prettier", stop_after_first = true },
		typescriptreact = { "oxfmt", "biome", "prettierd", "prettier", stop_after_first = true },
		html = { "prettierd", "prettier", stop_after_first = true },
		nix = { "nixfmt" },
		jsonc = { "biome", "prettierd", "prettier", stop_after_first = true },
		json = { "biome", "prettierd", "prettier", stop_after_first = true },
		sql = { "sqruff" },
		zig = { "zigfmt" },
	},
})
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

-- vim.lsp.set_log_level(vim.lsp.log.levels.OFF) doesn't work
function silent_notify(msg, level, opts) -- luacheck: no unused args
	if level == vim.log.levels.ERROR or level == vim.log.levels.WARN then
		vim.api.nvim_err_writeln(msg)
	end
end

local ts_filetypes = { javascript = true, typescript = true, javascriptreact = true, typescriptreact = true }

-- sync, so edits are applied in order before formatting
local function apply_source_action(client, kind)
	local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
	params.context = { diagnostics = {}, only = { kind } }
	-- real bufnr: client:request flushes pending didChange only for a resolved bufnr, not 0
	local res = client:request_sync("textDocument/codeAction", params, 1000, vim.api.nvim_get_current_buf())
	for _, action in ipairs(res and res.result or {}) do
		if action.kind == kind and action.edit then
			vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
		end
	end
end

vim.keymap.set("n", ";f", function()
	local filetype = vim.bo.filetype
	if ts_filetypes[filetype] then
		local client = vim.lsp.get_clients({ bufnr = 0, name = "tsc" })[1]
		if client then
			apply_source_action(client, "source.fixAll") -- adds missing imports
			apply_source_action(client, "source.organizeImports") -- removes unused, sorts
		end
		require("conform").format()
	elseif filetype == "go" then
		-- local prev = vim.lsp.log.get_level()
		-- local notify = vim.notify
		-- vim.notify = silent_notify
		vim.lsp.buf.format({ async = false })
		vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" } }, apply = true })
		-- vim.defer_fn(function()
		--     vim.notify = notify
		-- end, 50)
	else
		require("conform").format()
	end
	-- vim.cmd([[ normal! zX ]]) -- update fold
end, { silent = true })
