# nvim 튜닝 기록 (2026-10-06 ~ 2026-10-07)

flicker / startuptime / 입력 지연을 잡은 과정. 각 케이스는 증상 → 측정 → 원인 → 수정 → 검증 순서.
원칙: **고치기 전에 반드시 측정으로 원인을 특정한다.** 측정은 전부 headless nvim으로 재현 가능.

## 측정 도구 모음

```sh
# 1. startuptime 프로파일: self-time 큰 순서로 정렬
nvim --headless --startuptime p.log <file> +'qa!'
awk '/^[0-9]/ {self=$2+0; if (NF>=3 && $3 ~ /^[0-9]/) self=$3+0; print self, $0}' p.log | sort -rn | head -20

# 2. 환경 격리 비교: 내 설정 문제인지 nvim 자체 문제인지
nvim --clean --headless --startuptime c.log +q

# 3. 특정 시점 상태 캡처: 기동 직후 vs N초 후 (lazy 로드 전/후 비교)
nvim --headless <file> +'lua io.write(<기동직후 상태>) vim.defer_fn(function()
  io.write(<N초후 상태>) vim.cmd("qa!") end, 3000)'

# 4. lazy 번들이 메인 스레드를 점유하는 시간 (vim.schedule은 FIFO이므로
#    +cmd에서 큐에 넣은 콜백은 번들 실행이 끝나야 돈다)
nvim --headless <file> +'lua local t0=vim.uv.hrtime()
  vim.schedule(function() print((vim.uv.hrtime()-t0)/1e6) vim.cmd("qa!") end)'

# 5. 개별 연산 비용
#    lua에서: local t=vim.uv.hrtime(); <연산>; print((vim.uv.hrtime()-t)/1e6)

# 6. 바이트코드 vs 소스 파싱 비용
luajit -e 'local t=os.clock() for i=1,200 do loadfile("f.lua") end print((os.clock()-t)/200*1000)'
```

상태 캡처에 쓴 조회들:
- LSP attach 여부: `vim.lsp.get_clients()`
- treesitter 하이라이트 동작 여부: `require("vim.treesitter.highlighter").active`
- semantic token 적용 여부: `nvim_get_namespaces()`에서 `semantic` 매칭 → `nvim_buf_get_extmarks()`
- bold 남은 그룹: `nvim_get_hl(0,{})` 전체 순회
- 진단 publish 패턴: `DiagnosticChanged` autocmd에서 `vim.diagnostic.get(0)` 로깅
- statusline/ruler 출력: `nvim_eval_statusline(fmt, {})`
- 에러 확인: `vim.fn.execute("messages")`

---

## 1. lazy에서 vim.lsp.enable이 안 먹는 것처럼 보임

- 증상: `lazy/02_lsp.lua`가 lazy 로드되는데 LSP가 안 붙음.
- 측정: headless로 go 파일 열고 6초 후 `get_clients()` + `vim.lsp._enabled_configs` 확인 → 실제로는 **붙었음**. 그런데 enabled 목록이 소스와 다름 (`nil` vs `nil_ls`).
- 원인 1: `"nil"`은 lspconfig에 없는 이름 (`lsp/nil_ls.lua`만 존재). 이 nightly에선 없는 이름은 조용히 스킵되므로 다른 서버는 영향 없음.
- 원인 2 (진짜): **스테일 빌드**. 최상위 `build.sh`가 lazy 번들을 `lua/init-lazy.lua`에 쓰는데 `require("lazy")`는 `lua/lazy.lua`를 로드함. 소스를 고쳐도 반영이 안 됐던 것.
- 참고: nightly의 `enable()`은 `vim_did_enter` 이후 호출되면 `doautoall nvim.lsp.enable FileType`으로 기존 버퍼에도 붙여주므로 `vim.schedule` 타이밍은 문제 없음 (runtime `lua/vim/lsp.lua` 소스로 확인).
- **미해결: 최상위 build.sh의 출력 경로는 아직 안 고침. `lazy/build.sh`/`init/build.sh`만 사용할 것.**

## 2. 기동 시 화면 flicker

- 증상: `vim -u NONE`은 안 그런데 내 설정은 첫 화면이 번쩍임.
- 접근: "첫 프레임이 그려진 **뒤에** 화면을 바꾸는 코드"를 전부 찾는다. init(eager)과 lazy에서 UI에 보이는 설정을 grep: `termguicolors|background|laststatus|statusline|cmdheight|number|fillchars|nvim_set_hl|clipboard`
- 원인 3개:
  1. `termguicolors`가 lazy에 있었음 → 첫 프레임은 256색 근사, ~100ms 후 트루컬러로 전체 재도색.
  2. `cmdheight` init=2, lazy=1 → 하단이 한 줄 출렁임.
  3. eager `vim.opt.clipboard` → provider 탐지(이 머신 ~430ms)가 **첫 화면 그리기 전에** 실행됨. startuptime에서 `provider/clipboard.vim` sourcing 431ms로 확인.
- 수정: termguicolors/`background=dark`를 init으로, cmdheight 1로 통일, clipboard는 lazy로. 첫 페인트 443ms → 15ms.
- 추가: `background`를 명시하면 터미널 OSC-11 배경 감지 응답으로 기동 후 'bg'가 뒤집히며 재도색되는 경로도 차단됨.

## 3. highlight flicker (treesitter 의심)

- 증상: 하이라이트가 늦게 바뀌는 느낌. treesitter lazy 탓인지 의심.
- 측정: 파일타입별로 기동 직후/3초 후 `highlighter.active` 개수 비교 → go/rust/gomod는 ts **아예 안 씀**(legacy syntax), lua만 코어 기본값으로 ts 사용(첫 페인트 전에 attach). 즉 treesitter lazy는 원인 아님.
- 진짜 원인 1: **gopls semantic tokens**. attach ~1초 후 토큰이 와서 식별자를 재도색. 3줄짜리 파일에서도 extmark 8개 확인. → 컬러링 외 용도가 없으므로 `vim.lsp.semantic_tokens.enable(false)` (02_lsp.lua). extmark 0 확인.
- 진짜 원인 2: nightly는 ts 파싱이 **비동기**라 큰 파일은 첫 프레임이 무색→유색 전환. → `vim.g._ts_force_sync_parsing = true` (runtime `languagetree.lua`에 있는 탈출구).
- 발견만 한 것: rust/js/zig용 `vim.treesitter.start()` autocmd가 `ftplugin/go.lua` 안에 있어서 go 파일을 연 적 있는 세션에서만 동작함. 세션마다 색이 달라지는 원인. **미수정.**

## 4. startuptime 깎기 (15.6ms → 7ms)

- 바이트코드 리빌드 효과 측정: `loadfile` 200회 평균 소스 0.164ms vs 바이트코드 0.020ms → **0.14ms 차이**. 유지할 가치는 취향 문제.
- startuptime 프로파일 상위부터 제거:
  | 항목 | 비용 | 수정 |
  |---|---|---|
  | reading ShaDa | 2.9ms | init에서 `shada=""`, lazy에서 복원+`:rshada` |
  | nvim-treesitter pack.add | 1.2ms | lazy로 이동 (`vim.treesitter` require 체인 포함) |
  | vim.pack 모듈 로드 | 0.95ms | init의 pack.add가 0개가 되면 자동 소멸 |
  | autoread 파일워처 | 0.9ms | `g:loaded_autoread=1` + lazy에서 `require("nvim.autoread").enable()` — enable()이 기존 버퍼에도 attach하는 걸 소스로 확인하고 이동 |
  | fzf/fzf.vim pack.add | 0.5ms | lazy/20_fzf.lua로 이동 (키맵은 실행 시점에만 플러그인 참조) |
  | zip/net/dir runtime 플러그인 | 0.6ms | `g:loaded_nvim_{zip,net,dir}_plugin = 1` (netrw를 이미 꺼둔 상태라 dir도 꺼도 일관성 맞음) |
- pack.add를 lazy로 옮길 때 확인한 것: 기동 시 여는 lua 파일의 ts는 코어 내장 파서로 여전히 동작, `:Files` 등 커맨드는 lazy 로드 후 사용 가능.

## 5. ruler의 "All" 제거

- 원인: `laststatus=0`이라 우하단 ruler가 보이는데, 기본 `%P`가 파일 전체가 보이면 "All"을 출력.
- 수정: vim 내부 `%P` 계산(above/below 비율)을 lua로 재현하되 All일 때만 "" 반환. line,col은 커스텀 `Ruler` 그룹(#5a5a5a)으로 흐리게. `rulerformat = "%#Ruler#%-13.(%l,%c%V%)%* %{v:lua.RulerScroll()}"` (98_ui.lua)
- 검증: `nvim_eval_statusline`으로 All/Top/Bot/50% 네 케이스 확인.

## 6. bold 전부 끄기

- `init/99_colors.lua`(ex-colors 생성물)에서 sed로 일괄 제거:
  ```sh
  sed -i -e 's/bold = true, //g' -e 's/{ bold = true }/{}/g' \
         -e 's/cterm = {}, //g' -e 's/{ cterm = {} }/{}/g' 99_colors.lua
  ```
- 검증: `nvim_get_hl(0,{})` 전체 순회로 bold 그룹 카운트 → 기본 테마의 `PmenuMatch`/`PmenuMatchSel` 2개 잔존 → `Pmenu`/`PmenuSel` 링크로 교체 → 기동 직후·lazy 로드 후 모두 0개.
- **주의: 99_colors.lua를 ex-colors로 재생성하면 bold가 되살아남. 위 sed 다시 실행.**

## 7. diagnostic error flicker

- 측정: `DiagnosticChanged`마다 진단의 source:code를 로깅하면서 400ms 간격으로 버퍼 편집:
  ```
  4505ms [compiler:DuplicateDecl]                                  ← 일부가 잠깐 사라짐
  4506ms [compiler:DuplicateDecl;compiler:IncompatibleAssign]      ← 복원
  ```
- 원인: gopls가 편집마다 publish를 두 번 보내고 첫 번째가 일부 진단을 드랍. 작은 파일은 1ms 간격이라 안 보이지만 실제 프로젝트에선 분석 시간만큼 벌어져 깜빡임.
- 수정 (10_lsp.lua): `vim.diagnostic.handlers`의 `virtual_text`/`underline`을 디바운스 래퍼로 교체. publish가 와도 **이전 렌더를 유지**하다가 200ms 안정되면 hide+show를 같은 틱에 1회 실행. 중간 상태는 화면에 안 나감.
- 검증: 편집 4회 후 extmark 수 == 진단 수 (중복 누적 없음).

## 8. 처음 열고 hhh 네비게이션 딜레이

- 가설 세우고 각각 측정:
  | 용의자 | 측정값 | 판정 |
  |---|---|---|
  | lazy 번들 메인스레드 점유 | 57~65ms | 소소한 기여 (키가 큐에 대기) |
  | helptags ALL (기동+300ms 타이머) | 29ms | 기여 |
  | 첫 yank/delete의 clipboard provider 탐지 | **363ms** | 주범 (`clipboard=unnamed`라 첫 x/dd/yy/p 전부 해당) |
- clipboard 탐지가 기동 전(케이스 2)에서 lazy로 옮겨지며 "옵션 설정 시"가 아닌 "첫 레지스터 사용 시"로 밀렸던 것. `g:clipboard` 명시로 탐지 자체를 제거:
  ```lua
  vim.g.clipboard = { name = "pbcopy",
    copy = { ["+"] = "pbcopy", ["*"] = "pbcopy" },
    paste = { ["+"] = "pbpaste", ["*"] = "pbpaste" }, cache_enabled = 1 }
  ```
  pbcopy/pbpaste는 내 nix 쉼(wayland→wl-copy, 아니면 xsel)이라 어떤 세션에서도 맞음. 363ms → 2ms.
- helptags는 매 세션 타이머 대신 `PackChanged` autocmd로 (플러그인 설치/업데이트 때만). pack.add보다 먼저 등록되도록 00_init.lua에 배치.

## 9. SBC 대응: 런타임 플러그인 스캔 제거 + 온디맨드 로드 (2026-10-12)

- pre-paint: `--noplugin`과 비교 → 3.8ms vs 2.8ms. `$VIMRUNTIME/plugin/*`는 대부분 `g:loaded_*`로 꺼져 있는데도 스캔·source 비용이 남음.
  → init에서 `loadplugins=false` + `plugin/man.lua`(MANPAGER=`nvim +Man!`), `plugin/editorconfig.lua`만 직접 source. start 패키지 0개 확인, `vim.pack.add`(packadd)의 plugin/ 로드는 영향 없음 확인. 잃은 것: `:Tutor`, osc52(g:clipboard 지정이라 무의미), .shada 편집.
- lazy 번들: 파일별 `dofile` 타이밍 (`package.preload.lazy`로 번들 비활성 후 수동 실행) → 52_plugins 33ms 중 `runtime! lua/plugins/*`의 treesj 8.4 / ex-colors 7.3 / surround 6.4ms, 10_tmux 4.6ms(tmux 안에서 `tmux -V` io.popen).
  → `_G.on_keys`(lazy/02_lib.lua): 첫 키 입력 시 로드 후 키 재생. treesj, mini.surround, tmux.nvim에 적용. ex-colors/neogit/fugitive는 `CmdUndefined`.
  → 주의: `:G`/`:Git`은 `:Gitsigns`와 접두어가 겹쳐 ambiguous라 CmdUndefined가 안 뜸 → 스텁 커맨드로 처리.
- 결과: pre-paint 3.64 → 2.85ms, lazy 번들 블록 55 → 28ms.

---

## 남은 것

- 최상위 `build.sh`의 lazy 출력 경로 버그 (`lua/init-lazy.lua` → `lua/lazy.lua`로 고쳐야 함)
- lazy 번들 65ms 블록: 거슬리면 청크별 `vim.schedule` 분할 (build.sh 수정 필요)
- `ftplugin/go.lua` 안의 rust/js/zig treesitter autocmd 위치
- 수정 후엔 반드시 `init/build.sh` 또는 `lazy/build.sh` 실행 + nvim 재시작
