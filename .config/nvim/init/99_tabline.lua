-- Reserve the row immediately, but load the renderer only on the first draw.
vim.o.showtabline = 2
vim.o.tabline = "%!v:lua.require'ui.tabline'()"
