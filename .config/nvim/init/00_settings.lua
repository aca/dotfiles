-- settings that is required at start, if not put it in lazy/

local vim = vim
local opt = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.wrap = false
vim.opt.wrapscan = false
vim.opt.wrapmargin = 0
vim.opt.signcolumn = "no"
vim.opt.autoread = true

vim.opt.mmp = 50000
vim.opt.wildignore = { "/tmp/*", "*.so", "*.swp", "*.zip", "*.pyc", "*.db", "*.sqlite", "*.git/*" }
vim.o.conceallevel = 2
vim.o.shortmess = "aItcF"
-- clipboard is set in lazy/99_clipboard.lua: setting it here sources the
-- clipboard provider (~400ms on this machine) before the first screen update
vim.o.termguicolors = true
vim.o.background = "dark"
-- treesitter parses async by default: first frame can render unhighlighted,
-- then recolor when the parse finishes
vim.g._ts_force_sync_parsing = true
vim.opt.diffopt = {
	"internal",
	"filler",
	"closeoff",
	"hiddenoff",
	"algorithm:histogram",
	"vertical",
	"linematch:60",
	"indent-heuristic",
}

-- fold
opt.foldlevel = 99
opt.foldlevelstart = 99
-- opt.foldnestmax = 7

opt.swapfile = false
-- reading shada at startup costs ~3ms: real value + :rshada in lazy/01_settings.lua
opt.shada = ""
-- file args: read only buffer marks now (~1ms) so last-position-jump works
if vim.fn.argc() > 0 then
	vim.o.shada = "'1000,f0,:0,/0,@0,<0"
	pcall(vim.cmd.rshada)
	vim.o.shada = ""
end
opt.hidden = true -- zepl.vim

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

opt.modelineexpr = true
opt.showcmd = false
opt.showmode = false

-- disable default vim stuffs for faster startuptime
-- vim.g.loaded_clipboard_provider = 1
-- vim.g.loaded_2html_plugin = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
-- vim.g.loaded_syntax = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
-- vim.g.loaded_getscript = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
-- vim.g.loaded_getscriptPlugin = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
vim.g.loaded_gzip = 1
-- vim.g.loaded_logiPat = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
vim.g.loaded_remote_plugins = 1
-- vim.g.loaded_rrhelper = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
vim.g.loaded_spellfile_plugin = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
-- vim.g.loaded_zipPlugin = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
-- vim.g.loaded_ftplugin = 1 -- REVIEW: no runtime/plugin uses this guard (nvim 0.13), no-op
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_matchit = 1
vim.g.loaded_matchparen = 1
vim.g.loaded_nvim_zip_plugin = 1
vim.g.loaded_nvim_net_plugin = 1
vim.g.loaded_nvim_dir_plugin = 1
-- file watcher deferred: lazy/01_settings.lua calls require("nvim.autoread").enable()
vim.g.loaded_autoread = 1

-- skip the $VIMRUNTIME/plugin/* scan (~1ms, most are disabled by the guards above
-- anyway); source only the ones in use. dropped: osc52 (g:clipboard is set),
-- tutor, shada (editing .shada files)
vim.o.loadplugins = false
vim.cmd.source(vim.env.VIMRUNTIME .. "/plugin/man.lua") -- MANPAGER="nvim +Man!"
vim.cmd.source(vim.env.VIMRUNTIME .. "/plugin/editorconfig.lua")
