#!/usr/bin/env python3
"""Key-press tests for lib/keys.zsh.

Starts an interactive zsh with dotcom.os in a pseudo-terminal, types into
it, presses Enter, and checks the line that ran and what went to the
clipboard. Run by tests/run.zsh:

    python3 tests/keys.py <repo folder> <scratch folder>
"""
import os, pty, select, shutil, signal, sys, time

ROOT, TMP = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
shutil.rmtree(TMP, ignore_errors=True)
for d in ("home", "zdot", "config", "bin"):
    os.makedirs(os.path.join(TMP, d))

LINE, CLIP = os.path.join(TMP, "line"), os.path.join(TMP, "clip")
with open(os.path.join(TMP, "zdot", ".zshrc"), "w") as f:
    f.write(f'source "{ROOT}/dotcom-os.zsh"\n'
            f'_keys_log() {{ [[ $1 == *"#END" ]] && print -r -- "$1" > "{LINE}" }}\n'
            'add-zsh-hook preexec _keys_log\n')
# a stand-in pbcopy, so the real clipboard is never touched
pbcopy = os.path.join(TMP, "bin", "pbcopy")
with open(pbcopy, "w") as f:
    # every copy is added, so a test sees if something was copied twice
    f.write(f'#!/bin/sh\ncat >> "{CLIP}"\n')
os.chmod(pbcopy, 0o755)

# your own environment stays out: settings, SSH, virtualenvs
BASE = {k: v for k, v in os.environ.items()
        if not k.startswith(("DOTCOM_", "SSH_", "XDG_")) and k not in ("ZDOTDIR", "VIRTUAL_ENV", "CONDA_DEFAULT_ENV")}
# skip_global_compinit: Ubuntu's /etc/zsh/zshrc would start completion and
# may ask about insecure folders, eating the first key
ENV = dict(BASE, skip_global_compinit="1", HOME=f"{TMP}/home", ZDOTDIR=f"{TMP}/zdot",
           XDG_CONFIG_HOME=f"{TMP}/config", PATH=f"{TMP}/bin:" + os.environ["PATH"],
           TERM="xterm-256color", TERM_PROGRAM="dotcom-tests", DOTCOM_BANNER="off", DOTCOM_SCREENSAVER="off",
           DOTCOM_GIT_ASYNC="off")


def wait_for_prompt(fd, seconds=20):
    """Reads until the prompt's arrow shows up: only then is the shell
    ready for keys (a fixed wait lost the first key on slow CI machines)."""
    seen, end = b"", time.time() + seconds
    while time.time() < end and "➜".encode() not in seen:
        ready, _, _ = select.select([fd], [], [], 0.05)
        if ready:
            try:
                seen += os.read(fd, 65536)
            except OSError:
                return
    # then make sure the line editor is really reading: type a probe key,
    # wait to see it echoed, and wipe it with Ctrl+U
    os.write(fd, b"%")
    seen, end = b"", time.time() + 10
    while time.time() < end and b"%" not in seen:
        ready, _, _ = select.select([fd], [], [], 0.05)
        if ready:
            try:
                seen += os.read(fd, 65536)
            except OSError:
                return
    os.write(fd, b"\x15")
    drain(fd, 0.3)


def drain(fd, seconds):
    end = time.time() + seconds
    while time.time() < end:
        ready, _, _ = select.select([fd], [], [], 0.05)
        if ready:
            try:
                os.read(fd, 65536)
            except OSError:
                return


class Stuck(Exception):
    pass


def on_alarm(*_):
    raise Stuck()


signal.signal(signal.SIGALRM, on_alarm)


def press(name, expect_line, expect_clip, *keys, finish=True):
    # a test that takes over 30 seconds is stuck: it fails, the rest run
    signal.alarm(30)
    try:
        run_press(name, expect_line, expect_clip, *keys, finish=finish)
    except Stuck:
        global FAILED
        FAILED += 1
        try:
            os.kill(CHILD, 9)
        except (OSError, NameError):
            pass
        print(f"  ✖ {name}\n      stuck for 30 seconds")
    finally:
        signal.alarm(0)


def run_press(name, expect_line, expect_clip, *keys, finish=True):
    for path in (LINE, CLIP):
        if os.path.exists(path):
            os.remove(path)
    global CHILD
    pid, fd = pty.fork()
    CHILD = pid
    if pid == 0:
        os.chdir(f"{TMP}/home")
        os.execvpe("zsh", ["zsh", "-i"], ENV)
    wait_for_prompt(fd)
    for key in keys:
        if key == "PAUSE":
            drain(fd, 1.0)
            continue
        os.write(fd, key.encode())
        drain(fd, 0.15)
    if finish:
        os.write(fd, b"\x05 #END\r")    # Ctrl+E, mark the end, Enter
    drain(fd, 0.4)
    os.write(fd, b"exit\r")
    drain(fd, 0.3)
    # never wait forever on a shell that's stuck
    deadline = time.time() + 5
    while time.time() < deadline:
        try:
            done, _ = os.waitpid(pid, os.WNOHANG)
        except ChildProcessError:
            break
        if done:
            break
        time.sleep(0.05)
    else:
        os.kill(pid, 9)
        os.waitpid(pid, 0)
    os.close(fd)
    line = open(LINE).read().rstrip("\n") if os.path.exists(LINE) else ""
    clip = open(CLIP).read() if os.path.exists(CLIP) else ""
    want = expect_line + " #END" if finish else expect_line
    global FAILED
    if line == want and clip == expect_clip:
        print(f"  ✔ {name}")
    else:
        FAILED += 1
        print(f"  ✖ {name}")
        print(f"      expected: [{want}] clipboard [{expect_clip}]")
        print(f"      got:      [{line}] clipboard [{clip}]")


FAILED = 0
SHIFT_LEFT, OPT_SHIFT_LEFT, LEFT = "\x1b[1;2D", "\x1b[1;4D", "\x1b[D"
CTRL_A, CTRL_Z, BACKSPACE = "\x01", "\x1a", "\x7f"

PAUSE = "PAUSE"   # stop typing for a moment, the way you would before Cmd+C

press("Shift+Left selects, Backspace deletes it (and doesn't copy it)", "echo hello wo", "",
      "echo hello world", SHIFT_LEFT, SHIFT_LEFT, SHIFT_LEFT, BACKSPACE)
press("a selection you stop at is copied", "echo hello world", "world",
      "echo hello world", OPT_SHIFT_LEFT, PAUSE)
press("…once, not every step of it", "echo hello world", "hello world",
      "echo hello world", OPT_SHIFT_LEFT, OPT_SHIFT_LEFT, PAUSE)
press("typing replaces the selection", "echo X", "",
      "echo hello world", OPT_SHIFT_LEFT, OPT_SHIFT_LEFT, "X")
press("pasting replaces the selection", "echo hello woXY", "",
      "echo hello world", SHIFT_LEFT, SHIFT_LEFT, SHIFT_LEFT, "\x1b[200~XY\x1b[201~")
press("Ctrl+A, Delete deletes the line", "echo new", "",
      "echo old", CTRL_A, BACKSPACE, "echo new")
press("Ctrl+A then typing adds to the front, as always", "builtin echo abc", "",
      "echo abc", CTRL_A, "builtin ")
press("Ctrl+A then Ctrl+K cuts the line, as always", "echo x", "",
      "echo abc", CTRL_A, "\x0b", "echo x")
press("Ctrl+A then a pause copies the line (for Cmd+C)", "echo abc", "echo abc",
      "echo abc", CTRL_A, PAUSE)
press("Ctrl+Z undoes a replacement in one go", "echo hello world", "",
      "echo hello world", OPT_SHIFT_LEFT, "X", CTRL_Z)
press("Ctrl+A, Delete, then Ctrl+Z brings it back", "echo hello", "",
      "echo hello", CTRL_A, BACKSPACE, CTRL_Z)
press("Left with a selection lands at its start, as in a text field", "echo hello worZld", "",
      "echo hello world", SHIFT_LEFT, SHIFT_LEFT, LEFT, "Z")
press("Shift+Up then Left goes to the start of the line", "Xecho hello", "",
      "echo hello", "\x1b[1;2A", LEFT, "X")
press("Backspace with nothing selected", "echo ab", "", "echo abc", BACKSPACE)
press("Ctrl+A on an empty line, as before", "echo start", "", CTRL_A, "echo start")
press("dotcom autocopy off leaves the clipboard alone", "echo abc", "",
      "dotcom autocopy off\r", "echo abc", SHIFT_LEFT, SHIFT_LEFT, PAUSE)
press("dotcom keys off: Ctrl+A goes to the start again", "Xecho abc", "",
      "dotcom keys off\r", "echo abc", CTRL_A, "X")
# the guard mod: a risky line needs Enter twice (git fails harmlessly here)
press("guard: one Enter doesn't run a force-push to main", "", "",
      "git push --force origin main #END", "\r", "\x15", "\r", finish=False)
press("guard: Enter again runs it anyway", "git push --force origin main #END", "",
      "git push --force origin main #END", "\r", "\r", finish=False)
# vi mode: Backspace with nothing selected does what vi mode's Backspace does
press("vi mode: Backspace stops where you started typing", "echo abc #END", "",
      "bindkey -v\r", "echo abc", "\x1b", "a", BACKSPACE, BACKSPACE, BACKSPACE, " #END\r", finish=False)

sys.exit(1 if FAILED else 0)
