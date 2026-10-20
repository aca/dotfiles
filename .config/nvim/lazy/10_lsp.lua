-- vim.lsp.set_log_level("debug")
-- require("vim.lsp.log").set_format_func(vim.inspect)

vim.pack.add({ { src = "https://github.com/neovim/nvim-lspconfig.git" } })

-- only used for coloring: recolors the buffer when the server attaches
vim.lsp.semantic_tokens.enable(false)

vim.lsp.config("nil_ls", {
	settings = {
		["nil"] = {
			diagnostics = {
				ignored = { "unused_binding" },
			},
			nix = {
				flake = {
					autoArchive = false,
				},
			},
		},
	},
})

vim.lsp.enable({
	"gopls",
	"jsonls",
	-- "zuban",
	"lua_ls",
    "nil_ls",
	"vtsls",
	"teal_ls",
	-- "agl",
	"ols",
	"racket_langserver",
	"zls",
	"bashls",
	"rust_analyzer",
	-- "json",
	"clangd",
	-- "ty",
	-- "basedpyright",
})

-- -- https://www.reddit.com/r/neovim/comments/180fmw5/add_this_to_make_nvmcmp_docs_look_way_better_in/
-- -- vim.lsp.util.stylize_markdown = function(bufnr, contents, opts)
-- -- 	contents = vim.lsp.util._normalize_markdown(contents, {
-- -- 		width = vim.lsp.util._make_floating_popup_size(contents, opts),
-- -- 	})
-- --
-- -- 	vim.bo[bufnr].filetype = "markdown"
-- -- 	vim.treesitter.start(bufnr)
-- -- 	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, contents)
-- --
-- -- 	return contents
-- -- end

-- gopls publishes diagnostics for a file in multiple passes and the first pass
-- can momentarily drop diagnostics, flickering the display. Keep the previous
-- rendering until the set has been stable for 200ms, then redraw once.
local function debounce_handler(name, delay)
	local orig = vim.diagnostic.handlers[name]
	local timers = {}
	local function schedule(ns, bufnr, cb)
		local key = ns .. ":" .. bufnr
		timers[key] = timers[key] or vim.uv.new_timer()
		timers[key]:start(delay, 0, vim.schedule_wrap(function()
			if vim.api.nvim_buf_is_valid(bufnr) then
				cb()
			end
		end))
	end
	vim.diagnostic.handlers[name] = {
		show = function(ns, bufnr, _, opts)
			schedule(ns, bufnr, function()
				orig.hide(ns, bufnr)
				orig.show(ns, bufnr, vim.diagnostic.get(bufnr, { namespace = ns }), opts)
			end)
		end,
		hide = function(ns, bufnr)
			schedule(ns, bufnr, function()
				orig.hide(ns, bufnr)
			end)
		end,
	}
end
debounce_handler("virtual_text", 200)
debounce_handler("underline", 200)

vim.diagnostic.config({
	-- virtual_text = { prefix = "", format = rightAlignFormatFunction, spacing = 0, update_in_insert = true },
	-- virtual_lines = true,
	virtual_text = {
		-- format = rightAlignFormatFunction,
		spacing = 0,
		prefix = "",
		suffix = "",
        -- format = function(diagnostic)
        --     return "» " .. truncate(diagnostic.message, 20)
        -- end,
		severity = vim.diagnostic.severity.ERROR,
		hl_mode = "blend",
		-- virt_text_pos = "right_align",
		-- virt_text_pos = "eol_right_align",
		virt_text_pos = "eol_right_align",
	},
    signs = false;
	-- signs = {
	-- 	text = {
	-- 		-- do not use signcolumn
	-- 		[vim.diagnostic.severity.ERROR] = "",
	-- 		[vim.diagnostic.severity.INFO] = "",
	-- 		[vim.diagnostic.severity.WARN] = "",
	-- 		[vim.diagnostic.severity.HINT] = "",
	-- 	},
	-- 	linehl = {
	-- 		-- [vim.diagnostic.severity.ERROR] = "ErrorMsg",
	-- 	},
	-- 	numhl = {
	-- 		[vim.diagnostic.severity.WARN] = "WarningMsg",
	-- 	},
	-- },
	-- virtual_text = false,
	-- float = {
	-- 	source = "always", -- Or "if_many"
	-- },
	-- float = { border = "rounded" },
})

vim.api.nvim_create_autocmd("VimResized", {
	callback = function()
		vim.diagnostic.hide()
		vim.diagnostic.show()
	end,
})

-- if vim.fn.executable("gopls") == 1 then
--     vim.lsp.config['gopls'] = {
--         cmd = { "gopls"}
--     }
-- 	-- vim.lsp.config.gopls = {
-- 	-- 	cmd = { "gopls", "-remote=auto" },
-- 	-- 	-- on_attach = on_attach,
-- 	-- 	capabilities = capabilities,
-- 	-- 	settings = {
-- 	-- 		gopls = {
-- 	-- 			hints = {
-- 	-- 				rangeVariableTypes = true,
-- 	-- 				parameterNames = true,
-- 	-- 				constantValues = true,
-- 	-- 				assignVariableTypes = true,
-- 	-- 				compositeLiteralFields = true,
-- 	-- 				compositeLiteralTypes = true,
-- 	-- 				functionTypeParameters = true,
-- 	-- 			},
-- 	-- 		},
-- 	-- 	},
-- 	-- }
--
