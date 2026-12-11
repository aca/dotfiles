vim.o.completeopt = "menu,menuone,noselect"

local function setup_completion()
	add_blink()
	local cmp = require("blink.cmp")
	if not cmp.library_available() then
		vim.defer_fn(function()
			cmp.download({ match = "v*" })
		end, 100)
	end

	cmp.setup({
		-- fuzzy = { implementation = "prefer_rust" },
		fuzzy = {
			implementation = "prefer_rust",
		},

		-- completion = {
		-- 	-- 'prefix' will fuzzy match on the text before the cursor
		-- 	-- 'full' will fuzzy match on the text before *and* after the cursor
		-- 	-- example: 'foo_|_bar' will match 'foo_' for 'prefix' and 'foo__bar' for 'full'
		-- 	keyword = { range = "full" },
		--
		-- 	-- Disable auto brackets
		-- 	-- NOTE: some LSPs may add auto brackets themselves anyway
		-- 	accept = { auto_brackets = { enabled = false } },
		--
		-- 	-- Don't select by default, auto insert on selection
		-- 	list = { selection = { preselect = false, auto_insert = true } },
		-- },
		completion = {
			-- 아무것도 선택하지 않은 상태로 시작 -> <CR>이 바로 개행됨
			list = { selection = { preselect = false } },
		},

		keymap = {
			["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
			["<C-e>"] = { "hide", "fallback" },
			["<CR>"] = { "accept", "fallback" },

			["<Tab>"] = { "snippet_forward", "select_next", "fallback" },
			["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },

			["<Up>"] = { "select_prev", "fallback" },
			["<Down>"] = { "select_next", "fallback" },
			["<C-p>"] = { "select_prev", "fallback" },
			["<C-n>"] = { "select_next", "fallback" },

			["<C-b>"] = { "scroll_documentation_up", "fallback" },
			["<C-f>"] = { "scroll_documentation_down", "fallback" },
		},

		-- cmdline = {
		-- 	enabled = false,
		-- },

		sources = {
			-- default = { "lsp", "path", "snippets", "buffer" },
			-- default = { "lsp", "path", "snippets" },
			-- default = { "lsp", "path", "snippets" },
			default = { "lsp" },
		},
	})
end

-- Also handle :startinsert and terminals already active at startup.
if vim.fn.mode():match("^[icRt]") then
	setup_completion()
else
	vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter", "TermEnter" }, {
		callback = function(ev)
			vim.api.nvim_del_autocmd(ev.id)
			setup_completion()
		end,
	})
end
