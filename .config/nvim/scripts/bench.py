"""Measure Neovim's first screen update on a 120x32 pseudo-terminal (Python 3.11+)."""

import errno
import os
import pty
import re
import select
import shutil
import statistics
import subprocess
import tempfile
import termios
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUNS = int(os.environ.get("RUNS", "30"))
FILES = [None, "lua/dev/gofix/test/main.go", "init/00_settings.lua", "Makefile", "PERF.md"]


def first_screen(tmp, filename):
    log = tmp / "startup.log"
    log.unlink(missing_ok=True)
    # Isolate the first draw from post-startup plugins, servers and indexers.
    argv = [
        "nvim", "-i", str(tmp / "bench.shada"), "--startuptime", str(log),
        "--cmd", "lua package.loaded.lazy = true",
        "+autocmd VimEnter * lua vim.schedule(function() vim.o.shada='' vim.cmd('qa!') end)",
    ]
    if filename:
        argv.append(filename)
    pid, fd = pty.fork()
    if pid == 0:
        termios.tcsetwinsize(0, (32, 120))
        os.execvp("nvim", argv)

    # Answer terminal identification, background color and device status queries.
    replies = {
        b"\033[c": b"\033[?1;2c",
        b"\033]11;?\007": b"\033]11;rgb:0000/0000/0000\007",
        b"\033[5n": b"\033[0n",
    }
    output = bytearray()
    deadline = time.monotonic() + 5
    try:
        while select.select([fd], [], [], max(0, deadline - time.monotonic()))[0]:
            try:
                packet = os.read(fd, 16384)
            except OSError as exc:
                if exc.errno == errno.EIO:
                    break
                raise
            if not packet:
                break
            start = len(output)
            output.extend(packet)
            for query, reply in replies.items():
                if query in output[max(0, start - len(query) + 1):]:
                    os.write(fd, reply)
        else:
            os.kill(pid, 9)
            raise TimeoutError(filename)
    finally:
        os.close(fd)
        _, status = os.waitpid(pid, 0)
    if status or re.search(rb"\bE\d{2,}:|Error detected", output):
        raise RuntimeError(output[-1500:])
    # The TUI client prints its own, earlier NVIM STARTED marker.
    line = next(x for x in log.read_text().splitlines() if "first screen update" in x)
    return float(line.split()[0])


if __name__ == "__main__":
    if RUNS < 2:
        raise SystemExit("RUNS must be at least 2")
    os.chdir(ROOT)
    os.environ.update(TERM="xterm-256color", XDG_CONFIG_HOME=str(ROOT.parent), NVIM_APPNAME=ROOT.name)
    state = subprocess.check_output([
        "nvim", "--headless", "-u", "NONE", "-i", "NONE",
        "+lua io.write(vim.fn.stdpath('state'))", "+qa!",
    ]).decode()
    shada = Path(state) / "shada/main.shada"
    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        if shada.exists():
            shutil.copyfile(shada, tmp / "bench.shada")
        print(f"First screen (ms), {RUNS} runs, 3 warmups, {ROOT}")
        print(f"{'file':30} {'p50':>8} {'p90':>8}")
        for name in FILES:
            times = [first_screen(tmp, name) for _ in range(RUNS + 3)][3:]
            p90 = statistics.quantiles(times, n=10, method="inclusive")[8]
            print(f"{name or '(empty)':30} {statistics.median(times):8.3f} {p90:8.3f}", flush=True)
