local opt = vim.opt
-- local o = vim.o -- REVIEW: unused
vim.o.scrolloffpad = 1

-- deferred from init/00_settings.lua (empty shada at startup for faster first paint)
vim.opt.shada = { "!", "'1000", "<50", "s10", "h" }
-- vim.cmd("rshada") -- REVIEW: E886 when no shada file exists yet (fresh machine)
pcall(vim.cmd.rshada)

-- autoread watcher, skipped at startup via g:loaded_autoread; attaches to
-- already-loaded buffers
require("nvim.autoread").enable()

vim.o.splitkeep = "screen"

vim.opt.inccommand = "split"

vim.opt.ignorecase = true -- Ignore case when searching...
vim.opt.smartcase = true -- ... unless there is a capital letter in the query
-- REVIEW: showmatch jumps the cursor to the matching bracket on every typed bracket (flicker);
-- it is not the "highlight pair under cursor" feature the comment describes (that is matchparen)
-- vim.opt.showmatch = true -- show matching brackets when text indicator is over them
vim.opt.updatetime = 500 -- Make updates happen faster
vim.opt.hlsearch = true -- I wouldn't use this without my DoNoHL function
vim.opt.scrolloff = 10 -- Make it so there are always ten lines below my cursor

-- opt.wildmenu = true
-- opt.wildmode = "longest:full"
-- opt.wildoptions = "pum"
-- Cool floating window popup menu for completion on command line
vim.opt.pumblend = 17

vim.opt.isfname = vim.opt.isfname - "=" -- fix gf for file_path=path/to/file.txt

vim.opt.nrformats = { "bin", "hex", "alpha", "octal" }

opt.indentkeys = opt.indentkeys + "!^Y"
opt.cinkeys = opt.cinkeys - "0#" -- https://vim.fandom.com/wiki/Restoring_indent_after_typing_hash

opt.incsearch = true -- Makes search act like search in modern browsers
opt.equalalways = false -- I don't like my windows changing all the time
opt.splitright = true -- Prefer windows splitting to the right
opt.splitbelow = true -- Prefer windows splitting to the bottom

opt.joinspaces = false
opt.belloff = "all"

-- vim.o.formatoptions = "jnql" -- REVIEW: moved to init/98_ui.lua (this also clobbered the first buffer's ftplugin value)

-- vim.wo.foldexpr = vim.treesitter.foldexpr
-- vim.wo.foldexpr = function() return vim.v.lnum == 1 and '>1' or '1' end
