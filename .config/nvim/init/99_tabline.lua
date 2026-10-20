vim.pack.add({ { src = "https://github.com/echasnovski/mini.nvim.git" } })

-- Muted grays on black: everything faint, current buffer only slightly brighter.
-- underline + sp draws a full-width line under the tabline row, separating it
-- from the buffer (tabline is fixed at 1 row, so a real extra line isn't possible).
local sep = "#2a2a2a"
vim.api.nvim_set_hl(
	0,
	"MiniTablineCurrent",
	{ bold = false, fg = "#7a7a7a", bg = "none", italic = true, underline = false, sp = sep }
)
vim.api.nvim_set_hl(
	0,
	"MiniTablineVisible",
	{ bold = false, fg = "#555555", bg = "none", italic = true, underline = false, sp = sep }
)
vim.api.nvim_set_hl(
	0,
	"MiniTablineHidden",
	{ bold = false, fg = "#3a3a3a", bg = "none", italic = true, underline = false, sp = sep }
)
vim.api.nvim_set_hl(
	0,
	"MiniTablineModifiedCurrent",
	{ bold = false, fg = "#7a7a7a", bg = "none", italic = true, underline = false, sp = sep }
)
vim.api.nvim_set_hl(
	0,
	"MiniTablineModifiedVisible",
	{ bold = false, fg = "#555555", bg = "none", italic = true, underline = false, sp = sep }
)
vim.api.nvim_set_hl(
	0,
	"MiniTablineModifiedHidden",
	{ bold = false, fg = "#3a3a3a", bg = "none", italic = true, underline = false, sp = sep }
)
vim.api.nvim_set_hl(
	0,
	"MiniTablineTabpagesection",
	{ bold = false, fg = "#3a3a3a", bg = "none", underline = false, sp = sep }
)
vim.api.nvim_set_hl(0, "MiniTablineTrunc", { fg = "#3a3a3a", bg = "none", underline = false, sp = sep })
vim.api.nvim_set_hl(0, "MiniTablineFill", { bg = "none", underline = false, sp = sep })

local mini_tabline = require("mini.tabline")
mini_tabline.setup({
	show_icons = false,
	tabpage_section = "right",
	-- always show a shortened parent dir: "aaa/main.go" -> "a/main.go".
	-- Dedup (which may have already prefixed dirs) runs before format, so only
	-- add a parent when the label has none to keep clashing buffers distinct.
	format = function(buf_id, label)
		local path = vim.api.nvim_buf_get_name(buf_id)
		if path ~= "" and not label:find("/") then
			local parent = vim.fn.fnamemodify(path, ":h:t")
			if parent ~= "" then
				label = parent .. "/" .. label
			end
		end
		return mini_tabline.default_format(buf_id, vim.fn.pathshorten(label))
	end,
})

-- mini.tabline doesn't support this layout: put tabpage section on the left,
-- buffers on the right. Reuses its output ("<buffers>%=<tab section>" when
-- tabpage_section = "right") and swaps the two parts around "%=".
_G.MyTabline = function()
	local s = require("mini.tabline").make_tabline_string()
	local buffers, tabs = s:match("^(.*)%%=(.*)$")
	if buffers then
		return tabs .. "%#MiniTablineFill#%=" .. buffers
	end
	-- single tabpage: no tab section, just right-align buffers
	return "%#MiniTablineFill#%=" .. s
end

vim.schedule(function()
	vim.o.tabline = "%!v:lua.MyTabline()"
end)
