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

-- Only shortcut the first argument, and only for simple, unambiguous names.
-- Restore the runtime detector before FileType so nested reads still use it.
local function startup_type(path)
	local name = path:match("[^/]+$")
	if not name or name:match("^[mM]akefile") or path:find("://", 1, true) then
		return
	end
	if name == "go.mod" and not vim.g.filetype_mod then
		return "gomod"
	end
	if name == "go.sum" or name == "go.work.sum" then
		return "gosum"
	end
	if name == "go.work" then
		return "gowork"
	end
	local ext = name:match("%.([%w]+)$")
	if ext == "md" then
		return vim.g.filetype_md or "markdown"
	end
	return ({
		go = "go",
		lua = "lua",
		rs = "rust",
		nix = "nix",
		py = "python",
		zig = "zig",
		js = "javascript",
		jsx = "javascriptreact",
		tsx = "typescriptreact",
		kt = "kotlin",
		toml = "toml",
		vim = "vim",
	})[ext]
end

local function add_shebang()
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
end

local function register_shebang()
	vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "StdinReadPre" }, {
		callback = function(ev)
			vim.api.nvim_del_autocmd(ev.id)
			add_shebang()
		end,
	})
end

local first = vim.fn.argc() == 1 and vim.fn.argv(0)
local ft = first and startup_type(first)
if ft and not vim.g.did_load_filetypes and not package.loaded["vim.filetype"] then
	vim.g.did_load_filetypes = 1
	vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile", "StdinReadPost" }, {
		callback = function(ev)
			-- once=true would run once per event, duplicating filetypedetect.
			vim.api.nvim_del_autocmd(ev.id)
			local fast = ev.event ~= "StdinReadPost" and startup_type(ev.file) == ft
			if fast then
				register_shebang()
			else
				add_shebang()
			end
			vim.g.did_load_filetypes = nil
			vim.cmd("filetype on")
			if fast then
				vim.cmd.setfiletype(ft)
			else
				vim.api.nvim_exec_autocmds(ev.event, { group = "filetypedetect", buffer = ev.buf, modeline = false })
			end
		end,
	})
else
	register_shebang()
end
