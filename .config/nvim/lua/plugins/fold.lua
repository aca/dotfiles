-- MAYBE?
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()" -- default to treesitter fold
vim.o.foldlevel = 99 -- open all folds by default
vim.o.foldtext = "" -- 
-- vim.opt.fillchars:append({ fold = " " }) -- 접힌 줄 뒤 ····· 제거

-- -- LSP가 folding range를 지원하면 해당 버퍼는 LSP 폴드 사용
-- vim.api.nvim_create_autocmd("LspAttach", {
-- 	callback = function(args)
-- 		local client = vim.lsp.get_client_by_id(args.data.client_id)
-- 		if client:supports_method("textDocument/foldingRange") then
-- 			local win = vim.api.nvim_get_current_win()
-- 			vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
-- 		end
-- 	end,
-- })

-- vim.o.fillchars = 'eob: ,fold: ,foldopen:,foldsep: ,foldinner: ,foldclose:'

-- vim.cmd([[
-- lua vim.pack.add({ { src = 'https://github.com/kevinhwang91/promise-async.git' } })
-- lua vim.pack.add({ { src = 'https://github.com/kevinhwang91/nvim-ufo.git' } })
-- ]])
--
--
-- require("ufo").setup({
-- 	provider_selector = function(bufnr, filetype, buftype)
-- 		return { "treesitter", "indent" }
-- 	end,
-- })

--
-- vim.o.foldmethod = 'expr'
--
-- vim.keymap.set("n", "zO", require("ufo").openAllFolds)
-- vim.keymap.set("n", "zC", require("ufo").closeAllFolds)
--
-- require("ufo").setup({
-- -- provider_selector = function(bufnr, filetype, buftype)
-- --     return { "treesitter", "indent" }
-- -- end,
-- })
--

-- vim.pack.add({ { src = 'https://github.com/jghauser/fold-cycle.nvim.git' } })
-- require("fold-cycle").setup()
--
-- local function isfolded(line)
--    return vim.fn.foldclosed(line) == -1
-- end

-- -- toggle fold on current cursor
-- vim.keymap.set("n", "<tab>", function()
--     local lineNum = vim.api.nvim_win_get_cursor(0)[1]
--
--     if vim.fn.foldlevel(lineNum) == 0 then
--         -- vim.notify("no fold")
--         return
--     end
--     require('fold-cycle').toggle_all()
--
--     -- if isfolded(lineNum) then
--     --     -- print("is folded", lineNum)
--     --     -- vim.cmd("normal! zo")
--     -- else
--     --     -- print("is not folded", lineNum)
--     --     -- vim.cmd("normal! zc")
--     -- end
-- end, {
--     silent = true,
--     desc = "Fold-cycle",
-- })
