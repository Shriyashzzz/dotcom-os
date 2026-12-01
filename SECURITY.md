# Security policy

dotcom.os runs inside your shell, and its installer edits your `.zshrc`, so security reports are taken seriously.

## Supported versions

Only the latest release gets fixes. `dotcom update` gets it.

## Reporting a problem

Please **don't open a public issue** for a security problem. Report it privately through GitHub: on the repository page, go to **Security → Report a vulnerability**. Include what you did, what happened, and the output of:

```sh
dotcom version; echo $ZSH_VERSION $TERM_PROGRAM; uname -sr
```

You'll get an answer within a week. Once it's fixed, the release notes credit you, unless you'd rather not be named.

## What counts

For example:

- text from a folder name, branch, file or another window that runs as code, or sends escape codes to the terminal
- the installer or uninstaller changing or deleting files it shouldn't
- something a mod keeps (the recap log, notes, estimates) being readable by other people, or recording a line you kept out of your history
- the `guard` or `privacy` mods missing something they say they catch
