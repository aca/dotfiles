-- https://github.com/neovim/neovim/pull/16591
-- nvim_set_keymap('n', ' <NL>', '', {'nowait': v:true})

-- TODO: cleanup api, use vim.keymap.set? or nvim_set_keymap?

local nvim_set_keymap = vim.api.nvim_set_keymap
local set = vim.keymap.set
local vim = vim

-- general
set("n", ";;", ":")
set("v", ";;", ":")

-- zen, close all other windows
-- set("n", "<c-z>", ":cclose | :lclose<cr>")
--
-- vim.keymap.set("n", "<c-z>", ":restart<cr>")
vim.keymap.set("n", "<c-z>", function()
	-- local file = vim.api.nvim_buf_get_name(0)
	-- if file ~= "" then
	-- 	vim.cmd("restart " .. vim.fn.fnameescape(file))
	-- else
	vim.cmd("restart")
	-- end
end)

-- refresh when fold
-- set("n", "zc", "zxzc", {})

-- switcher
set("n", "]q", ":cnext<cr>zz")
set("n", "[q", ":cprev<cr>zz")
set("n", "]l", ":lnext<cr>zz")
set("n", "[l", ":lprev<cr>zz")
set("n", "]b", ":bnext<cr>")
set("n", "[b", ":bprev<cr>")
set("n", "]t", ":tabn<cr>")
set("n", "[t", ":tabp<cr>")
set("n", "]w", "<c-w>w")
set("n", "[w", "<c-w>W")
-- move window to far left/bottom/top/right, keeping its size ratio (navigation is <c-hjkl>)
local function parent_type(node, win)
	if node[1] == "leaf" then return nil end
	for _, c in ipairs(node[2]) do
		if c[1] == "leaf" and c[2] == win then return node[1] end
		local t = parent_type(c, win)
		if t then return t end
	end
end
for _, k in ipairs({ "h", "j", "k", "l" }) do
	set("n", "<c-w>" .. k, function()
		local win = vim.api.nvim_get_current_win()
		local tabline = vim.o.showtabline == 2 or (vim.o.showtabline == 1 and vim.fn.tabpagenr("$") > 1)
		local rows = vim.o.lines - vim.o.cmdheight - (tabline and 1 or 0)
		local p = parent_type(vim.fn.winlayout(), win)
		local f = p == "row" and (vim.fn.winwidth(win) + 1) / vim.o.columns
			or p == "col" and (vim.fn.winheight(win) + 1) / rows
		vim.cmd("wincmd " .. k:upper())
		if not f then return end
		if k == "j" or k == "k" then
			vim.api.nvim_win_set_height(win, math.floor(f * rows + 0.5) - 1)
		else
			vim.api.nvim_win_set_width(win, math.floor(f * vim.o.columns + 0.5) - 1)
		end
	end)
end
set("n", "[j", "g;")
set("n", "]j", "g,")

set("n", ";n", ":set number!<CR>", { silent = true, noremap = true })

-- toggle
nvim_set_keymap("n", ";w", ":set wrap!<CR>", { silent = true, noremap = true })
-- nvim_set_keymap("n", ";n", ":set relativenumber! | set number!<CR>", { silent = true, noremap = true })
-- nvim_set_keymap("n", ";m", ":Messages<cr><c-w><c-w>", { silent = true, noremap = true })
-- nvim_set_keymap("n", ";m", ":Messages<cr><c-w><c-w>", { silent = true, noremap = true })
nvim_set_keymap("n", ";m", ":messages<cr>", { noremap = true })
nvim_set_keymap("n", "<leader>r", ":source<cr>", { noremap = true })
-- nvim_set_keymap("n", ";m", ":Redir messages<cr>", { noremap = true })

-- LSP
set("n", "gd", function() vim.lsp.buf.definition() end, { silent = true })
set("n", "gD", function()
	vim.cmd.vsplit()
	vim.lsp.buf.definition()
end, { silent = true })
-- set("n", "gv", function() vim.cmd.vsplit(); vim.lsp.buf.definition() end , { silent = true })

set("n", "gt", function() vim.lsp.buf.type_definition() end, { silent = true })
-- REVIEW: jump({ float = true }) is deprecated (removed in 0.14), use on_jump
local function diagnostic_float(_, bufnr)
	vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
end
set("n", "[d", function()
	-- vim.diagnostic.goto_prev({ wrap = false })
	-- vim.diagnostic.jump({ count = -1, float = true })
	vim.diagnostic.jump({ count = -1, on_jump = diagnostic_float })
end, { silent = true })
set("n", "]d", function()
	-- vim.diagnostic.jump({ count = 1, float = true })
	vim.diagnostic.jump({ count = 1, on_jump = diagnostic_float })
end, { silent = true })
-- NOTES: this is set by neovim, lsprestart fails if it's set here
-- set("n", "K", vim.lsp.buf.hover, { silent = true })
set("n", "<leader>gd", function()
	vim.cmd([[ vsplit ]])
	vim.lsp.buf.definition()
end, { silent = true })
set("n", "gi", function() vim.lsp.buf.implementation() end, { silent = true })
set({ "n", "v" }, ";aa", function()
	vim.lsp.buf.code_action()
end)
set({ "n", "v" }, "<leader>q", function()
	vim.lsp.buf.code_action({ context = { only = { "quickfix", "refactor" } } })
end, { silent = true })

-- nvim_set_keymap("n", ";ff", "<cmd>Neoformat<CR>", { noremap = true, silent = true })
set("n", ";rn", function() vim.lsp.buf.rename() end, { silent = true })
-- set("n", ";rn", function()
-- 	local saved = vim.o.cmdheight
-- 	vim.o.cmdheight = 1
-- 	vim.api.nvim_create_autocmd("CmdlineLeave", {
-- 		once = true,
-- 		callback = function()
-- 			vim.schedule(function()
-- 				vim.o.cmdheight = saved
-- 			end)
-- 		end,
-- 	})
-- 	vim.lsp.buf.rename()
-- end, { silent = false })
set("n", ";rf", function() vim.lsp.buf.references() end, { silent = true })

-- https://github.com/yuki-yano/zero.nvim/blob/main/lua/zero.lua
nvim_set_keymap(
	"n",
	"0",
	"getline('.')[0 : col('.') - 2] =~# '^\\s\\+$' ? '0' : '^'",
	{ silent = true, noremap = true, expr = true }
)
nvim_set_keymap(
	"x",
	"0",
	"getline('.')[0 : col('.') - 2] =~# '^\\s\\+$' ? '0' : '^'",
	{ silent = true, noremap = true, expr = true }
)
nvim_set_keymap(
	"o",
	"0",
	"getline('.')[0 : col('.') - 2] =~# '^\\s\\+$' ? '0' : '^'",
	{ silent = true, noremap = true, expr = true }
)

vim.cmd([[
inoremap <c-c> <esc>
vnoremap <c-c> <esc>
vnoremap <expr> i mode()=~'\cv' ? 'i' : 'I'

" REVIEW: already set at the top of this file
" nnoremap ;; :
" vnoremap ;; :

" this makes p slow
" nnoremap <silent> pd            <cmd>lua vim.lsp.buf.peek_definition()<CR>

" imap <expr><C-j>                vsnip#expandable()  ? '<Plug>(vsnip-expand)' : '<C-j>'
" REVIEW: LuaSnip is never loaded, <c-j> in insert mode raised E117
" imap <silent><expr>             <c-j> luasnip#expand_or_jumpable() ? '<Plug>luasnip-expand-or-jump' : '<c-j>'


function! Togglesigncolumn()
  if &signcolumn == 'yes'
    let &signcolumn='no'
  else
    let &signcolumn='yes'
  endif
endfunction
" nnoremap <silent>;g :call Togglesigncolumn()\|Gitsigns toggle_signs<cr>
nnoremap <silent>;g :call Togglesigncolumn()<cr>

" nnoremap <silent>;s
"              \ : if exists("syntax_on") <BAR>
"              \    syntax off <BAR>
"              \ else <BAR>
"              \    syntax enable <BAR>
"              \ endif<CR>

" REVIEW: aerial.nvim is not installed, :AerialToggle does not exist
" function AerialToggle()
"       AerialToggle
"       wincmd p
" endfunction
" nnoremap <silent> ;s :call AerialToggle()<cr> 
" nnoremap <silent> ;t :AerialToggle <bar> wincmd p<cr>


" visual block increment
vnoremap <C-a> g<C-a>
vnoremap <C-x> g<C-x>
vnoremap g<C-a> <C-a>
vnoremap g<C-x> <C-x>
nnoremap <c-g> 2<c-g>

" mistakes
" REVIEW: cnoreabbrev also expands in / ? searches and mid-command; replaced by Lua below
" cnoreabbrev W! w!
" cnoreabbrev Q! q!
" cnoreabbrev Q1 q!
" cnoreabbrev q1 q!
" cnoreabbrev qq q!
" cnoreabbrev ww w!
" cnoreabbrev E e
" cnoreabbrev Wq wq
" cnoreabbrev Echo echo
" cnoreabbrev Wa wa
" cnoreabbrev wQ wq
" cnoreabbrev WQ wq
" cnoreabbrev W w
" cnoreabbrev Wq wq
" cnoreabbrev Q q
" cnoreabbrev Qa qa
" cnoreabbrev Qall qall
" cnoreabbrev QA qa
" cnoreabbrev Vs vs
" cnoreabbrev VS vs
" cnoreabbrev l lua
" cnoreabbrev l= lua=

" cnoreabbrev Source source
" cnoreabbrev src source
" cnoreabbrev SOurce source

" REVIEW: duplicated in 51_keymap-macro.lua
" " qq to record, Q to replay
" nnoremap Q @q
" vnoremap Q :norm @q<cr>

" Split
nnoremap <leader>o :only<cr>

" Opens an edit command with the path of the currently edited file filled in
noremap <Leader>e :e <C-R>=expand("%:p:h") . "/" <CR>

"" Clean search (highlight) -> replaced with no-hlsearch
" nnoremap <silent> <ESC> :<C-u>nohlsearch<CR> | echo
" nnoremap <silent><space><space> :noh <CR>

" vv, instead of V (which includes new line) + copy
nnoremap vv g^vg_"+ygv

"" Vmap for maintain Visual Mode after shifting > and <
vmap < <gv
vmap > >gv

" Save
" REVIEW: <c-r>: pasted the last command line instead of saving
" inoremap <silent><C-s>     <c-r>:write<cr>
inoremap <silent><C-s>     <cmd>write<cr>
nnoremap <silent><C-s>     :write<cr>

" https://github.com/mhinz/vim-galore/blob/master/README.md#saner-command-line-history
cnoremap <expr> <c-n> wildmenumode() ? "\<c-n>" : "\<down>"
cnoremap <expr> <c-p> wildmenumode() ? "\<c-p>" : "\<up>"
]])

-- mistakes: expand only when the whole `:` command line is the abbreviation
for lhs, rhs in pairs({
	["W!"] = "w!", ["Q!"] = "q!", Q1 = "q!", q1 = "q!", qq = "q!", ww = "w!",
	E = "e", Wq = "wq", Echo = "echo", Wa = "wa", wQ = "wq", WQ = "wq", W = "w",
	Q = "q", Qa = "qa", Qall = "qall", QA = "qa", Vs = "vs", VS = "vs",
	l = "lua", ["l="] = "lua=", Source = "source", SOurce = "source",
}) do
	vim.keymap.set("ca", lhs, function()
		return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == lhs) and rhs or lhs
	end, { expr = true })
end

-- vim.keymap.set("i", "<c-s>", function()
-- 	if require("luasnip").expandable() then
-- 		require("luasnip").expand()
-- 	else
-- 		vim.api.nvim_command("silent write")
-- 	end
-- end, { remap = true, silent = true })

vim.api.nvim_create_autocmd("TermOpen", {
	callback = function()
		vim.bo.filetype = "terminal"
	end,
})

-- Then: configure settings for that filetype
vim.api.nvim_create_autocmd("FileType", {
	pattern = "terminal",
	callback = function()
		vim.wo.relativenumber = false
		vim.wo.number = false
		vim.wo.signcolumn = "no"
		vim.wo.statuscolumn = ""
	end,
})

vim.keymap.set("n", "gf", [[gF]])
vim.api.nvim_create_autocmd("TermOpen", {
	pattern = "*",
	callback = function()
		vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { buffer = true })
		vim.keymap.set("t", "<c-h>", [[<C-\><C-n><c-w>h]], { buffer = true })
		vim.keymap.set("t", "<c-l>", [[<C-\><C-n><c-w>l]], { buffer = true })
		vim.cmd("startinsert")
		-- vim.keymap.set('t', '<c-l>', '<C-\\><C-n><c-l><c-h>', { buffer = true })
		-- vim.keymap.set('t', '<c-h>', '<C-\\><C-n><c-h><c-h>', { buffer = true })
	end,
})
