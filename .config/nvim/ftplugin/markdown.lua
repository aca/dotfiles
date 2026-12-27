local vim = vim
-- vim.opt.rtp:prepend("/home/rok/src/github.com/aca/preview.nvim")
-- vim.cmd("runtime plugin/preview.lua")
-- require("preview").setup({
-- 	browser = vim.env.BROWSER or "vivaldi",
-- 	theme = "reader",
--
--     head = [[<style>
--       li > p { margin: 0; }          /* loose list도 tight처럼 */
--       li > p + p { margin-top: 0.4em; } /* 한 항목 안에 문단이 여러 개면 살짝만 띄움 */
--       li > ul, li > ol { margin-bottom: 0; } /* 중첩 리스트 뒤 여백 제거 */
--     </style>]],
-- })
if not vim.g.loaded_livepreview then
	vim.api.nvim_create_autocmd("CmdUndefined", {
		group = vim.api.nvim_create_augroup("LoadLivePreview", {}),
		pattern = "LivePreview",
		once = true,
		callback = function()
			vim.pack.add({ { src = "https://github.com/brianhuster/live-preview.nvim.git" } })
			require("livepreview.config").set({ browser = vim.env.BROWSER or "vivaldi" })
		end,
	})
end

vim.o.conceallevel = 0

-- vim.pack.add({ { src = 'https://github.com/NFrid/due.nvim.git' } })
