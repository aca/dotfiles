-- start
-- https://github.com/neovim/neovim/pull/27855/files

-- vim.o.wrap = false -- REVIEW: already set in 00_settings.lua
vim.o.showtabline = 1
-- REVIEW: stale, lazy/30_tabline.lua and mini.tabline no longer exist
-- Placeholder until lazy/30_tabline.lua loads: empty tabline would render the
-- built-in default (bright TabLineSel tab), flickering when mini.tabline takes
-- over. Draw a blank row in the same style instead (hl mirrored from there).
-- vim.api.nvim_set_hl(0, "MiniTablineFill", { bg = "none", underline = true, sp = "#2a2a2a" })
-- vim.o.tabline = "%#MiniTablineFill#"

-- vim.o.relativenumber = true -- REVIEW: overridden to false below
-- vim.o.signcolumn = "yes:1"
-- vim.o.signcolumn = "yes:1"
-- vim.o.formatoptions = "jncroql" -- REVIEW: lazy/01_settings.lua overrode this with "jnql"; set once here
vim.o.formatoptions = "jnql"
vim.o.fillchars = "eob: ,fold: ,foldclose:▸,foldopen:▾,stl: "

vim.o.number = false
vim.o.relativenumber = false
-- vim.o.numberwidth = 3
-- vim.o.statusline = "%=%f"
vim.o.statusline = ""
vim.o.laststatus = 0
vim.o.cmdheight = 1

-- ruler: default %P prints "All" when the whole file fits on screen; print nothing instead
function RulerScroll()
	local above = vim.fn.line("w0") - 1
	local below = vim.fn.line("$") - vim.fn.line("w$")
	if above == 0 and below == 0 then
		return ""
	elseif above == 0 then
		return "Top"
	elseif below == 0 then
		return "Bot"
	end
	return math.floor((above * 100 + (above + below) / 2) / (above + below)) .. "%"
end
-- dim the line,col numbers; Ruler is a custom group (no builtin with that name)
vim.api.nvim_set_hl(0, "Ruler", { fg = "#5a5a5a" })
vim.o.rulerformat = "%#Ruler#%-13.(%l,%c%V%) %{v:lua.RulerScroll()}"

-- https://github.com/neovim/neovim/issues/28801
-- vim.api.nvim_create_autocmd({ "ModeChanged" }, {
-- 	callback = function()
--         -- vim.o.laststatus = vim.o.laststatus
--         vim.cmd.redraw()
-- 	end,
-- })

-- autocmd ModeChanged * lua vim.schedule(function() vim.cmd('redraw') end)

