-- <leader>x / :RecentFiles 로 최근 열거나 저장한 파일을 다시 연다.
-- 시작 화면은 건드리지 않고, 목록을 요청할 때만 파일 존재 여부를 확인한다.
local api, fn = vim.api, vim.fn
local session = {}

-- v:oldfiles는 ShaDa에서 읽은 이전 세션 기록이다. 이번 세션에서 버퍼를
-- 닫은 뒤에도 찾을 수 있도록 파일 경로만 최신순으로 따로 보관한다.
local function remember(buf)
	local path = api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype ~= "" or path == "" or path:find("://", 1, true) then
		return
	end
	for i, old in ipairs(session) do
		if old == path then
			table.remove(session, i)
			break
		end
	end
	table.insert(session, 1, path)
end

api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
	group = api.nvim_create_augroup("RecentFiles", { clear = true }),
	callback = function(ev)
		remember(ev.buf)
	end,
})
remember(0) -- lazy 로딩 시점에는 첫 파일의 BufEnter가 이미 끝났을 수 있다.

-- 현재 디렉터리 아래의 파일을 10개까지 먼저 보여 주고, 나머지 최근
-- 파일을 30개까지 채운다. 두 목록에 같은 파일을 중복해서 표시하지 않는다.
local function collect(cwd)
	local project, recent, seen = {}, {}, {}
	-- 디렉터리 경계까지 비교해 /src/app과 /src/app-old를 구분한다.
	local prefix = vim.endswith(cwd, "/") and cwd or cwd .. "/"
	local function add(path)
		-- 커밋 메시지 파일은 다음 커밋 때 덮어쓰므로 기록에서 제외한다.
		if seen[path] or path:find("COMMIT_EDITMSG", 1, true) or path:match("%.gitcommit$") then
			return
		end
		seen[path] = true
		local list
		if #project < 10 and vim.startswith(path, prefix) then
			list = project
		elseif #recent < 30 then
			list = recent
		end
		if list and fn.filereadable(path) == 1 then
			list[#list + 1] = path
		end
	end

	for _, paths in ipairs({ session, vim.v.oldfiles }) do
		for _, path in ipairs(paths) do
			add(path)
			if #project == 10 and #recent == 30 then
				return project, recent
			end
		end
	end
	return project, recent
end

local function show()
	local cwd = fn.getcwd()
	local project, recent = collect(cwd)
	if #project + #recent == 0 then
		vim.notify("No recent files")
		return
	end

	-- 표시용 경로와 실제 경로를 분리해 공백이나 특수 문자가 있는 파일도
	-- 줄 번호로 바로 열 수 있게 한다. 제목 줄에는 경로를 배정하지 않는다.
	local lines, paths, shortcuts, headings = {}, {}, {}, {}
	local function section(title, files, modifier)
		if #files == 0 then
			return
		end
		headings[#headings + 1] = #lines
		lines[#lines + 1] = "  " .. fn.strtrans(title)
		for _, path in ipairs(files) do
			local prefix = "      "
			if #shortcuts < 10 then
				shortcuts[#shortcuts + 1] = path
				prefix = ("  [%d] "):format(#shortcuts % 10)
			end
			lines[#lines + 1] = prefix .. fn.strtrans(fn.fnamemodify(path, modifier))
			paths[#lines] = path
		end
	end
	section(fn.fnamemodify(cwd, ":~"), project, ":.")
	section("Recent files", recent, ":~")

	-- 임시 창으로 열어 편집 중인 버퍼와 커서 위치를 유지한다.
	local buf = api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false
	local ns = api.nvim_create_namespace("RecentFiles")
	for _, row in ipairs(headings) do
		api.nvim_buf_set_extmark(buf, ns, row, 0, { line_hl_group = "Title" })
	end
	local width = math.min(100, math.floor(vim.o.columns * 0.9))
	local height = math.min(#lines, math.floor(vim.o.lines * 0.8))
	local win = api.nvim_open_win(buf, true, {
		relative = "editor",
		row = math.floor((vim.o.lines - height) / 2) - 1,
		col = math.floor((vim.o.columns - width) / 2) - 1,
		width = width,
		height = height,
		style = "minimal",
		border = "rounded",
		footer = " Enter open   / search   q close ",
	})
	vim.wo[win].cursorline = true
	api.nvim_win_set_cursor(win, { 2, 2 })

	local function close()
		api.nvim_win_close(win, true)
	end
	local function open(path)
		if not path then
			return
		end
		close()
		-- 편집 중인 파일을 다시 선택하면 :edit로 다시 읽지 않고 그대로 돌아간다.
		if path ~= api.nvim_buf_get_name(0) then
			vim.cmd.edit(fn.fnameescape(path))
		end
	end
	local opts = { buffer = buf, nowait = true }
	for _, key in ipairs({ "q", "<Esc>", "<leader>x" }) do
		vim.keymap.set("n", key, close, opts)
	end
	vim.keymap.set("n", "<CR>", function()
		open(paths[fn.line(".")])
	end, opts)
	for i, path in ipairs(shortcuts) do
		vim.keymap.set("n", tostring(i % 10), function()
			open(path)
		end, opts)
	end
end

api.nvim_create_user_command("RecentFiles", show, { desc = "최근 열거나 저장한 파일 목록" })
vim.keymap.set("n", "<leader>x", show, { desc = "최근 열거나 저장한 파일 목록" })
