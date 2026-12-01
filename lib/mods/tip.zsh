# Mod: tip. Tip of the day, like the window old software opened with:
#
#   ✦ Tip of the day: cd - goes back to the folder you were just in.
#
# One a day under the banner, the same in every window that day.
#   dotcom tip          today's tip
#   dotcom tip next     another one

_dotcom_mod tip fun on 'tip of the day under the banner: a useful shell or git trick'
_dotcom_mod_example tip 'dotcom tip · dotcom tip next'
_dotcom_mod_cmd tip tip

typeset -ga _dotcom_tips=(
  # moving around
  'cd - goes back to the folder you were just in.'
  'cd with nothing after it takes you home.'
  'Option+← and Option+→ jump a word at a time on the command line.'
  'Ctrl+E jumps to the end of the line. Ctrl+U deletes the whole line.'
  'Ctrl+W deletes the word before the cursor.'
  'Ctrl+R searches your history as you type. Press it again for older matches.'
  '!! is the last command. sudo !! runs it again as admin. (Or: dotcom please.)'
  '!$ is the last word of the last command: mkdir app, then cd !$.'
  'Esc then . (or Alt+.) pastes the last word of the previous command. Press again for older ones.'
  'Tab completes almost everything in zsh: commands, files, git branches, even dotcom subcommands.'
  'In zsh, typing a folder name on its own goes there, if setopt autocd is on.'
  '** matches folders at any depth in zsh: ls **/*.md finds every Markdown file below here.'
  'ls -lt shows the newest files first. Add -r for oldest first.'
  'ls -lS sorts by size, biggest first.'
  'du -sh * shows how big each thing in this folder is.'
  'df -h shows how full your disks are.'
  'open . opens this folder in Finder (macOS). On Linux: xdg-open .'
  'pwd | pbcopy copies this folder path on a Mac. (Or: dotcom copy path.)'
  'pbpaste | sort | uniq -c counts duplicate lines on your clipboard (macOS).'
  'mkdir -p a/b/c makes every folder on the way, and no error if they exist.'
  'cp -R copies a folder and everything in it. mv renames as well as moves.'
  'rm -i asks before deleting each file. Good habit for wildcards.'
  'touch file creates it, or updates its time if it exists.'
  # finding things
  'grep -rn "text" . finds text in every file below here, with line numbers.'
  'grep -i ignores case. grep -v shows the lines that do not match.'
  'find . -name "*.log" -mtime -1 lists .log files changed in the last day.'
  'which -a node shows every node on your PATH, in the order they are tried.'
  'type ll tells you whether ll is an alias, a function or a program.'
  'man ls, then /pattern searches the page. n jumps to the next match, q quits.'
  'command --help | less makes long help readable. Space pages down, q quits.'
  'history 20 shows your last 20 commands. fc opens the last one in your editor.'
  # watching and processes
  'tail -f file.log follows a log as it grows. Ctrl+C stops following.'
  'less +F file.log follows a log too, and Ctrl+C lets you scroll back.'
  'Ctrl+Z pauses a running program. fg brings it back, bg keeps it running in the background.'
  'jobs lists what is paused or running in the background in this window.'
  'command & runs something in the background and gives you the prompt back.'
  'lsof -i :3000 shows what is using port 3000. (Or: dotcom servers.)'
  'kill %1 stops background job 1. kill -9 is the last resort, not the first.'
  'top (or htop, if installed) shows what is using your CPU and memory.'
  'time command tells you how long something takes.'
  'caffeinate -i command keeps a Mac awake until the command finishes.'
  'sleep 300; say "tea is ready" is a tea timer on a Mac. (Or: dotcom focus 5 tea.)'
  # text and files
  'head -20 file shows the first 20 lines, tail -20 the last 20.'
  'wc -l file counts lines. wc -l *.py counts them in every Python file.'
  'sort file | uniq -c | sort -rn counts how often each line appears, most first.'
  'diff -u old new shows changes the way git does.'
  'cat -A file (cat -et on a Mac) shows hidden tabs and line endings.'
  'Use quotes around file names with spaces: cd "My Documents".'
  'command > out.txt saves the output; >> adds to the end instead of replacing.'
  'command 2>&1 | less pages through the errors too, not just the output.'
  'command | tee out.txt shows the output and saves it at the same time.'
  'xargs turns lines into arguments: git ls-files "*.tmp" | xargs rm.'
  'curl -I https://example.com shows just the headers of a web page.'
  'python3 -m http.server 8000 serves this folder at localhost:8000.'
  'tar -czf backup.tgz folder packs a folder. tar -xzf backup.tgz unpacks it.'
  'zip -r site.zip folder and unzip site.zip, for when tar is too 2000s.'
  # git
  'git status -sb is the short version, with the branch on top.'
  'git log --oneline --graph --all draws your branches.'
  'git diff --staged shows what you are about to commit.'
  'git add -p lets you pick which changes to commit, piece by piece.'
  'git commit --amend fixes the last commit message (before you push it).'
  'git switch - goes back to the branch you were just on.'
  'git stash puts your changes aside; git stash pop brings them back.'
  'git restore file throws away your changes to one file. Careful: they are gone.'
  'git log -p file shows every change ever made to one file.'
  'git blame file shows who last changed each line, and when.'
  'git reflog remembers where you have been, even after a bad reset. It is the undo button.'
  'git push --force-with-lease is the safe force push: it stops if someone else pushed.'
  'git branch --merged lists branches already merged, which are safe to delete.'
  'git log --since=yesterday --author="$(git config user.email)" is your standup. (Or: dotcom recap.)'
  'git grep "text" searches only files git tracks, and it is fast.'
  'git clean -n shows what git clean -f would delete, without deleting it.'
  'git commit -v shows the diff while you write the message.'
  'git config --global alias.st "status -sb" makes git st a shortcut.'
  # zsh itself
  'alias gs="git status" in ~/.zshrc saves you 8 keystrokes, 100 times a day.'
  'Put settings in ~/.zshrc, then exec zsh to reload this window with them.'
  'setopt correct makes zsh offer to fix typos in commands.'
  'print -l $path shows each folder on your PATH on its own line, in zsh.'
  'export NAME=value sets a variable for this window and every program it starts.'
  'A command that starts with a space stays out of your history, if setopt hist_ignore_space is on.'
  '{1..5} expands to 1 2 3 4 5: mkdir day{1..5} makes five folders.'
  'mv file.{txt,md} renames file.txt to file.md.'
  'Ctrl+L clears the screen but keeps what you typed.'
  'Ctrl+C clears the line you are typing, too.'
  # dotcom.os
  'dotcom fav add saves this folder. dotcom fav <name> takes you back.'
  'back and forward walk through the folders you have visited, like a browser.'
  'dotcom note "remember this" leaves a note that shows up next time you come here.'
  'dotcom recap is today in one screen: projects, commands, commits.'
  'dotcom mods lists every add-on, and turns them on or off.'
  'Shift+arrows select text on the command line, and Cmd+C copies it.'
  '?? tar shows examples for a command, from its manual and your own notes.'
)

# today's tip: the same all day, in every window
_dotcom_tip_today() {
  local day
  strftime -s day '%j' $EPOCHSECONDS
  day=$(( 10#$day ))   # 008 is day 8, not a bad octal number
  local -i year
  strftime -s year '%Y' $EPOCHSECONDS
  REPLY=${_dotcom_tips[$(( (day + year * 7) % ${#_dotcom_tips} + 1 ))]}
}

_dotcom_mod_tip_banner() {
  _dotcom_tip_today
  REPLY="✦ Tip of the day: $REPLY"
}

_dotcom_mod_tip_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  if [[ $1 == (next|another|random) ]]; then
    REPLY=${_dotcom_tips[RANDOM % ${#_dotcom_tips} + 1]}
  else
    _dotcom_tip_today
  fi
  print -P -- "%F{${c[spark]}}✦%f %F{${c[dim]}}Tip:%f %F{${c[text]}}${REPLY//\%/%%}%f"
}

_dotcom_mod_tip_complete() {
  (( CURRENT == 3 )) || return
  local -a picks=('next:another tip, please')
  _describe -t tip 'tip' picks
  _dotcom_menu_only
  compadd -x 'or nothing: today'\''s tip again'
}
