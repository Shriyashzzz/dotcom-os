#!/usr/bin/env python3
"""Re-records the screenshots and GIFs for the README and the website.

Starts dotcom.os in a hidden terminal with a made-up home folder (so your
own history, notes and config never show up), types each scene into it,
saves what the terminal printed as an asciinema recording, and turns that
into a GIF or PNG with agg (brew install agg) and ffmpeg.

    python3 tools/record.py            every scene
    python3 tools/record.py git demo   just these

Needs agg and ffmpeg (brew install agg ffmpeg), the JetBrains Mono font,
and Google Chrome or Chromium for the window frames (set CHROME to its
path if it isn't found).
"""
import codecs, json, os, pty, select, shutil, struct, subprocess, sys, tempfile, time, fcntl, termios

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# the site's colors: background, text, then the 16 ANSI colors
THEME = ",".join([
    "101624", "c8d3f5",
    "1b2230", "f38ba8", "a6e3a1", "f9e2af", "89b4fa", "f5c2e7", "94e2d5", "bac2de",
    "585b70", "f38ba8", "a6e3a1", "f9e2af", "89b4fa", "f5c2e7", "94e2d5", "cdd6f4",
])

ENTER = "\r"


def sandbox(tmp):
    """A home folder with a small startup project in it."""
    for d in ("home", "zdot", "config/dotcom-os", "bin", "cache"):
        os.makedirs(os.path.join(tmp, d), exist_ok=True)
    with open(os.path.join(tmp, "zdot", ".zshrc"), "w") as f:
        f.write(f'source "{ROOT}/dotcom-os.zsh"\nalias ls="ls -F"\n')
    # mods that would show things from this computer stay off
    with open(os.path.join(tmp, "config/dotcom-os/config"), "w") as f:
        f.write("DOTCOM_MOD_SERVERS=off\nDOTCOM_MOD_TIP=off\n")
    node = os.path.join(tmp, "bin", "node")
    with open(node, "w") as f:
        f.write("#!/bin/sh\necho v26.3.0\n")
    os.chmod(node, 0o755)

    home = os.path.join(tmp, "home")
    desk = os.path.join(home, "Desktop")
    os.makedirs(os.path.join(desk, "startup-idea"), exist_ok=True)
    os.makedirs(os.path.join(desk, "portfolio"), exist_ok=True)
    for name in ("business-plan.txt", "ideas.txt", "index.html"):
        open(os.path.join(desk, name), "w").close()

    # ~/Desktop/startup: on main, 2 commits ahead of the server, 1 behind
    env = dict(os.environ, HOME=home, GIT_CONFIG_GLOBAL="/dev/null",
               GIT_AUTHOR_NAME="you", GIT_AUTHOR_EMAIL="you@example.com",
               GIT_COMMITTER_NAME="you", GIT_COMMITTER_EMAIL="you@example.com")
    run = lambda *a, cwd: subprocess.run(a, cwd=cwd, env=env, check=True,
                                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    origin = os.path.join(tmp, "origin.git")
    run("git", "init", "-q", "--bare", "-b", "main", origin, cwd=tmp)
    repo = os.path.join(desk, "startup")
    run("git", "clone", "-q", origin, repo, cwd=tmp)
    with open(os.path.join(repo, "package.json"), "w") as f:
        f.write('{"name": "startup"}\n')
    run("git", "add", ".", cwd=repo)
    run("git", "commit", "-qm", "first", cwd=repo)
    run("git", "push", "-q", "-u", "origin", "main", cwd=repo)
    other = os.path.join(tmp, "other")
    run("git", "clone", "-q", origin, other, cwd=tmp)
    run("git", "commit", "-q", "--allow-empty", "-m", "theirs", cwd=other)
    run("git", "push", "-q", cwd=other)
    run("git", "fetch", "-q", cwd=repo)
    for msg in ("mine 1", "mine 2"):
        run("git", "commit", "-q", "--allow-empty", "-m", msg, cwd=repo)
    with open(os.path.join(repo, "index.js"), "w") as f:
        f.write("// TODO: profit\n")
    return home


def record(tmp, cols, rows, start, steps, env_extra, still):
    """Run zsh, play the steps, return the asciinema events."""
    home = sandbox(tmp)
    # nothing from your own setup gets into the pictures
    base = {k: v for k, v in os.environ.items()
            if not k.startswith(("DOTCOM_", "SSH_", "XDG_"))
            and k not in ("ZDOTDIR", "VIRTUAL_ENV", "CONDA_DEFAULT_ENV")}
    env = dict(base, HOME=home, ZDOTDIR=f"{tmp}/zdot", XDG_CONFIG_HOME=f"{tmp}/config",
               XDG_CACHE_HOME=f"{tmp}/cache", PATH=f"{tmp}/bin:" + os.environ["PATH"],
               TERM="xterm-256color", TERM_PROGRAM="dotcom-tests", COLORTERM="truecolor", CLICOLOR="1", USER="you", LANG="en_US.UTF-8",
               DOTCOM_SCREENSAVER="off", DOTCOM_GIT_ASYNC="off", **env_extra)
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(os.path.join(home, start))
        os.execvpe("zsh", ["zsh", "-i"], env)
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))
    events, t0 = [], time.time()
    # a character can arrive split across two reads: decode as a stream
    decoder = codecs.getincrementaldecoder("utf-8")("replace")

    def pump(seconds):
        end = time.time() + seconds
        while time.time() < end:
            ready, _, _ = select.select([fd], [], [], 0.02)
            if ready:
                try:
                    data = os.read(fd, 65536)
                except OSError:
                    return
                text = decoder.decode(data)
                if text:
                    events.append([round(time.time() - t0, 4), "o", text])

    # a still starts at a clean, ready prompt; one of the banner keeps it
    if still and env_extra.get("DOTCOM_BANNER") != "on":
        pump(2.0)
        events.clear()             # start the picture at a ready prompt
        os.write(fd, b"\x0c")      # Ctrl+L: a clean screen
        pump(0.6)
    for step in steps:
        kind, value = step[0], step[1]
        if kind == "type":
            for ch in value:
                os.write(fd, ch.encode())
                pump(0.07)
        elif kind == "key":
            os.write(fd, value.encode())
            pump(0.1)
        elif kind == "wait":
            pump(value)
    os.kill(pid, 9)
    try:
        os.waitpid(pid, 0)
    except ChildProcessError:
        pass
    return events


def render(events, cols, rows, out, still=False, font=20):
    with tempfile.NamedTemporaryFile("w", suffix=".cast", delete=False) as f:
        f.write(json.dumps({"version": 2, "width": cols, "height": rows}) + "\n")
        for e in events:
            f.write(json.dumps(e) + "\n")
        cast = f.name
    gif = out if out.endswith(".gif") else cast + ".gif"
    subprocess.run(["agg", "-q", "--theme", THEME, "--font-size", str(font), "--line-height", "1.25",
                    "--idle-time-limit", "2", "--last-frame-duration", "4",
                    "--text-font-family", "JetBrains Mono,SF Mono,Menlo",
                    *(["--select", "100%"] if still else []), cast, gif], check=True)
    if still:
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", gif,
                        "-frames:v", "1", "-update", "1", out], check=True)
    os.remove(cast)
    if gif != out:
        os.remove(gif)


def find_chrome():
    mac = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    for c in (os.environ.get("CHROME"), mac, shutil.which("google-chrome"),
              shutil.which("chromium"), shutil.which("chromium-browser")):
        if c and os.path.exists(c):
            return c
    return None


CHROME = find_chrome()
FRAME = """<!DOCTYPE html><html><head><style>
html, body {{ margin: 0; background: transparent; }}
svg {{ display: block; }}
</style></head><body>
<svg width="{W}" height="{H}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <filter id="s" x="-10%" y="-10%" width="120%" height="130%">
      <feDropShadow dx="0" dy="8" stdDeviation="12" flood-color="#2a3a55" flood-opacity="0.28"/>
    </filter>
    <linearGradient id="bar" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#2a3346"/><stop offset="1" stop-color="#232b3b"/>
    </linearGradient>
    <mask id="hole">
      <rect width="{W}" height="{H}" fill="#fff"/>
      <path d="M36 76 H{R} V{B0} Q{R} {B} {R0} {B} H48 Q36 {B} 36 {B0} Z" fill="#000"/>
    </mask>
  </defs>
  <g mask="url(#hole)">
    <rect width="{W}" height="{H}" fill="#dde6ee"/>
    <rect x="36" y="36" width="{w}" height="{h}" rx="12" fill="#101624" filter="url(#s)"/>
    <path d="M36 76 V48 Q36 36 48 36 H{R0} Q{R} 36 {R} 48 V76 Z" fill="url(#bar)"/>
    <rect x="36" y="75" width="{w}" height="1" fill="#0b0f19"/>
    <rect x="36.5" y="36.5" width="{w1}" height="{h1}" rx="11.5" fill="none" stroke="#3a4458" stroke-opacity="0.7"/>
    <circle cx="57" cy="56" r="6" fill="#fe5f57"/>
    <circle cx="79" cy="56" r="6" fill="#febc2e"/>
    <circle cx="101" cy="56" r="6" fill="#28c840"/>
    <text x="{mid}" y="60.5" text-anchor="middle" fill="#b9c3d3"
      font-family="-apple-system, Helvetica Neue, sans-serif" font-size="13" font-weight="600">{title}</text>
  </g>
</svg></body></html>"""


def frame(src, out, title):
    """Put a recording (GIF or PNG) inside a macOS-style window."""
    probe = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
                            "stream=width,height", "-of", "csv=p=0", src],
                           capture_output=True, text=True, check=True).stdout.split()[0]
    w, h = map(int, probe.split(","))
    W, H = w + 72, h + 40 + 72
    html = FRAME.format(W=W, H=H, w=w, h=h + 40, w1=w - 1, h1=h + 39, R=36 + w, R0=24 + w,
                        B=76 + h, B0=64 + h, mid=36 + w / 2, title=title)
    tmp = tempfile.mkdtemp()
    try:
        frame_in(tmp, src, out, html, W, H)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def frame_in(tmp, src, out, html, W, H):
    page, png = os.path.join(tmp, "frame.html"), os.path.join(tmp, "frame.png")
    with open(page, "w") as f:
        f.write(html)
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                    "--default-background-color=00000000", f"--window-size={W},{H}",
                    f"--screenshot={png}", "file://" + page],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
    graph = (f"[1:v]pad={W}:{H}:36:76:color=0x101624[t];[t][0:v]overlay=0:0")
    if out.endswith(".gif"):
        graph += ",split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse"
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", png, "-i", src,
                        "-filter_complex", graph, out], check=True)
    else:
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", png, "-i", src,
                        "-filter_complex", graph, "-frames:v", "1", out], check=True)


# name: (output files, cols, rows, start folder, steps, environment, still?)
SCENES = {
    "git": (["docs/img/git.png"], 44, 2, "Desktop/startup",
            [("wait", 1.0)], {"DOTCOM_BANNER": "off"}, True),
    "git-mobile": (["docs/img/git-mobile.png"], 38, 2, "Desktop/startup",
                   [("wait", 1.0)], {"DOTCOM_BANNER": "off"}, True),
    "demo": (["docs/img/demo.gif", "assets/demo.gif"], 84, 30, "Desktop", [
        ("wait", 1.5),
        ("type", "ls"), ("key", ENTER), ("wait", 1.4),
        ("type", "gti status"), ("key", ENTER), ("wait", 2.2),
        ("type", "cd startup"), ("key", ENTER), ("wait", 1.4),
        ("type", "sleep 3"), ("key", ENTER), ("wait", 4.2),
        ("type", "cd ../profi"), ("wait", 2.5),
    ], {"DOTCOM_BANNER": "on", "DOTCOM_BUBBLE_YEAR": "2000q1"}, False),
    "themes": (["assets/themes.png"], 112, 40, "", [
        ("type", "dotcom theme"), ("key", ENTER), ("wait", 1.5),
    ], {"DOTCOM_BANNER": "off"}, True),
    "timer": (["docs/img/timer.png"], 28, 5, "", [
        ("type", "sleep 3"), ("key", ENTER), ("wait", 4.0),
    ], {"DOTCOM_BANNER": "off"}, True),
    "typos": (["docs/img/typos.png"], 40, 9, "", [
        ("type", "gti status"), ("key", ENTER), ("wait", 1.5),
        ("type", "cd profits"), ("key", ENTER), ("wait", 1.5),
    ], {"DOTCOM_BANNER": "off", "DOTCOM_ACHIEVEMENTS": "off"}, True),
    "extras": (["assets/extras.gif"], 82, 32, "", [
        ("wait", 0.5),
        ("type", "dotcom ipo"), ("key", ENTER), ("wait", 7.0),
        ("type", "dotcom crash"), ("key", ENTER), ("wait", 7.0),
    ], {"DOTCOM_BANNER": "off", "DOTCOM_ACHIEVEMENTS": "off", "DOTCOM_NAME": "you"}, False),
}

# the README's banner picture: four windows through the bubble, in a grid
BANNERS = [
    ("2000q1", "ticker", "Q1 2000 — zsh"),
    ("2001q1", "ticker", "Q1 2001 — zsh"),
    ("1999q4", "logo", "Q4 1999 — zsh"),
    ("2002q1", "matrix", "Q1 2002 — zsh"),
]

TITLES = {"demo": "you — Desktop — zsh", "themes": "you — dotcom theme — zsh",
          "extras": "you — dotcom-os — zsh"}


def banners(base):
    tmp = tempfile.mkdtemp()
    try:
        tiles = []
        for i, (year, style, title) in enumerate(BANNERS):
            home = os.path.realpath(tempfile.mkdtemp(prefix="dotcom-banner-"))
            try:
                events = record(home, 80, 10, "", [("wait", 0.5)],
                                {"DOTCOM_BANNER": "on", "DOTCOM_ANIMATION": "off",
                                 "DOTCOM_BUBBLE_YEAR": year, "DOTCOM_BANNER_STYLE": style,
                                 # zsh takes $USERNAME from the system, not the environment
                                 **({"DOTCOM_NAME": "you"} if style == "matrix" else {})}, True)
            finally:
                shutil.rmtree(home, ignore_errors=True)
            plain, tile = os.path.join(tmp, f"{i}.png"), os.path.join(tmp, f"t{i}.png")
            render(events, 80, 10, plain, True)
            frame(plain, tile, title)
            tiles.append(tile)
        out = os.path.join(base, "assets/banners.png")
        inputs = [a for t in tiles for a in ("-i", t)]
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", *inputs, "-filter_complex",
                        "[0][1]hstack=inputs=2[top];[2][3]hstack=inputs=2[bottom];[top][bottom]vstack=inputs=2",
                        "-frames:v", "1", out], check=True)
        print("  ✔ assets/banners.png")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def check_tools():
    missing = [t for t in ("agg", "ffmpeg", "ffprobe") if not shutil.which(t)]
    if not CHROME:
        missing.append("Google Chrome or Chromium (or set CHROME)")
    if missing:
        sys.exit("record.py needs: " + ", ".join(missing))


def main():
    check_tools()
    names = sys.argv[1:] or [*SCENES, "banners"]
    unknown = [n for n in names if n not in SCENES and n != "banners"]
    if unknown:
        sys.exit(f"no scene called {', '.join(unknown)}; the scenes are: {', '.join([*SCENES, 'banners'])}")
    for name in names:
        if name == "banners":
            banners(os.environ.get("RECORD_OUT", ROOT))
            continue
        outs, cols, rows, start, steps, env, still = SCENES[name]
        tmp = os.path.realpath(tempfile.mkdtemp(prefix=f"dotcom-{name}-"))
        try:
            events = record(tmp, cols, rows, start, steps, env, still)
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
        base = os.environ.get("RECORD_OUT", ROOT)
        for out in outs:
            path = os.path.join(base, out)
            if out.startswith("assets/"):
                # the README's pictures sit in a window, like a screenshot
                plain = os.path.join(tempfile.mkdtemp(), os.path.basename(out))
                render(events, cols, rows, plain, still)
                frame(plain, path, TITLES.get(name, "you — zsh"))
                shutil.rmtree(os.path.dirname(plain), ignore_errors=True)
            else:
                render(events, cols, rows, path, still)
            print(f"  ✔ {out}")
        if name == "demo":
            # the phone version is the top-left corner of the same recording
            src = os.path.join(os.environ.get("RECORD_OUT", ROOT), "docs/img/demo.gif")
            dst = os.path.join(os.environ.get("RECORD_OUT", ROOT), "docs/img/demo-mobile.gif")
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", src, "-vf",
                            "crop=760:560:0:0,split[a][b];[a]palettegen[p];[b][p]paletteuse",
                            dst], check=True)
            print("  ✔ docs/img/demo-mobile.gif")


if __name__ == "__main__":
    main()
