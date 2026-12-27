--[[
Neovim에서 tmux의 AI 에이전트로 파일 위치 보내기

아래 agent에 'codex', 'claude', 'pi' 중 하나를 지정한다. Neovim은 tmux 안에서
실행해야 하며, 선택한 CLI는 PATH에 있어야 한다.

일반 모드에서 ;c 또는 :AI를 실행하면 현재 줄을, Visual 모드에서 ;c를 누르거나
:13,15AI를 실행하면 줄 범위를 보낸다. 예를 들어 /src/main.lua@13-15 뒤에 공백이
붙으므로 에이전트 입력창에서 요청을 이어 쓰고 직접 Enter를 누를 수 있다.

start_agent는 첫 호출 파일의 Git 루트(없으면 파일의 디렉터리)에서 CLI를 실행한다.
첫 파일 경로는 Codex의 instructions 설정, Claude와 Pi의 --append-system-prompt로
세션 지침에 넣는다. send_pending은 CLI가 bracketed paste를 활성화할 때까지
위치를 모아 두었다가 tmux의 paste-buffer로 입력한다.

에이전트는 Neovim 프로세스마다 별도 tmux 서버에서 실행된다. show_pane은 기존
tmux 창을 분할해 그 서버에 접속한다. 이 pane을 닫아도 다음 호출에서 같은 세션에
다시 접속한다. Neovim이 종료되면 control client 연결이 끊기고, client-detached
훅이 전용 서버와 에이전트를 종료한다.
]]
local agent = 'codex'
local session

local function tmux(args)
  local result = vim.system(vim.list_extend({ 'tmux' }, args), { text = true }):wait()
  if result.code == 0 then return vim.trim(result.stdout) end
  return nil, vim.trim(result.stderr)
end

local function show_pane(s)
  if s.pane and tmux({ 'select-pane', '-t', s.pane }) then return end
  local pane, err = tmux({
    'split-window', '-h', '-t', vim.env.TMUX_PANE, '-P', '-F', '#{pane_id}',
    'env', '-u', 'TMUX', 'tmux', '-S', s.socket, 'attach-session', '-t', 'agent',
  })
  if not pane then
    vim.notify(err, vim.log.levels.ERROR)
    return
  end
  s.pane = pane
  -- Close the split when attach-session exits, even with remain-on-exit enabled.
  tmux({ 'set-option', '-p', '-t', pane, 'remain-on-exit', 'off' })
end

local function send_pending(s)
  if not s.ready or #s.pending == 0 then return end
  local text = table.concat(s.pending, ' ') .. ' '
  local ok, err = tmux({
    '-S', s.socket, 'set-buffer', '-b', 'location', '--', text, ';',
    'paste-buffer', '-d', '-p', '-b', 'location', '-t', 'agent:',
  })
  if ok then s.pending = {} else vim.notify(err, vim.log.levels.ERROR) end
end

local function start_agent(cwd, path, ref)
  local exe = vim.fn.exepath(agent)
  if exe == '' then
    vim.notify('Cannot find ' .. agent .. ' on PATH.', vim.log.levels.ERROR)
    return
  end

  local context = "I'm editing " .. vim.json.encode(path) .. " in Neovim."
  local flag, value = '--append-system-prompt', context
  if agent == 'codex' then
    flag, value = '-c', 'instructions=' .. vim.json.encode(context)
  end

  local s = { socket = vim.fn.tempname(), pending = { ref } }
  session = s
  -- The control client reads from a pipe owned by Neovim. Its detach hook
  -- also fires on EOF if Neovim is killed before VimLeavePre can run.
  local cmd = {
    'tmux', '-S', s.socket, '-f', '/dev/null', '-C',
    'new-session', '-s', 'agent', '-f', 'ignore-size,no-output', '-c', cwd, 'env', exe, flag, value, ';',
    'set-option', '-g', 'status', 'off', ';',
    'set-option', '-g', 'prefix', 'None', ';',
    'set-option', '-gF', '@nvim_owner', '#{client_name}', ';',
    'set-hook', '-g', 'client-detached',
      'if-shell -F "#{==:#{hook_client},#{@nvim_owner}}" kill-server', ';',
    'refresh-client', '-B', 'paste:%*:#{bracket_paste_flag}', ';',
    'display-message', '-p', 'nvim-ai-ready',
  }
  local partial = ''
  local job = vim.fn.jobstart(cmd, {
    on_stdout = function(_, lines)
      if session ~= s then return end
      lines[1] = partial .. lines[1]
      partial = table.remove(lines)
      for _, line in ipairs(lines) do
        if line == 'nvim-ai-ready' then
          s.started = true
          show_pane(s)
        elseif line:match('^%%subscription%-changed paste ') then
          s.ready = line:match(' : 1$') ~= nil
          send_pending(s)
        end
      end
    end,
    on_exit = function()
      if session == s then
        session = nil
        if not s.started then vim.notify('Failed to start ' .. agent .. ' in tmux.', vim.log.levels.ERROR) end
      end
    end,
  })
  if job <= 0 then
    session = nil
    vim.notify('Could not start tmux.', vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command('AI', function(opts)
  if not vim.env.TMUX_PANE then
    vim.notify('Run Neovim inside tmux to open the agent pane.', vim.log.levels.WARN)
    return
  end
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= '' or path == '' then
    vim.notify('Open a named file to send its location.', vim.log.levels.WARN)
    return
  end
  local ref = path .. '@' .. opts.line1
  if opts.line1 ~= opts.line2 then ref = ref .. '-' .. opts.line2 end

  if session then
    table.insert(session.pending, ref)
    if session.started then show_pane(session) end
    send_pending(session)
    return
  end

  local cwd = vim.fs.root(path, '.git') or vim.fs.dirname(path)
  start_agent(cwd, path, ref)
end, { range = true, desc = 'Insert file and line range into the agent prompt' })

vim.keymap.set('n', ';c', '<Cmd>AI<CR>', { desc = 'Send file and line to agent' })
vim.keymap.set('x', ';c', ':AI<CR>', { silent = true, desc = 'Send selected lines to agent as a location' })
