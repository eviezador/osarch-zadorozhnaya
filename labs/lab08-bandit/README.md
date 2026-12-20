# Lab 8 - Bandit 0-12, and my first bash script
Pair: Eva Zadorozhnaya · Date: 17 December 2026

## Levels

| Level | Command | Reasoning |
|---|---|---|
| 0 → 1 | `cat readme` | The goal says the password is in a file in the home directory; `ls` showed the file `readme` and `cat` printed it. |
| 1 → 2 | `cat ./-` | The file is named "-", which `cat` treats as standard input, so the `./` path makes it a file name. |
| 2 → 3 | `cat ./"--spaces in this filename--"` | The name has spaces, so I quoted it, and it starts with "--", so `./` stops `cat` from reading it as an option. |
| 3 → 4 | `cd inhere; ls -la; cat ...Hiding-From-You` | The goal points to the inhere folder; plain `ls` showed nothing because the file name starts with a dot, and `ls -a` shows such hidden files. |
| 4 → 5 | `cd inhere; file ./*; cat ./-file07` | The goal asks for the only human-readable file; `file` shows each file's type, and only `-file07` was ASCII text, so I opened just that one. |
| 5 → 6 | `cd inhere; find . -type f -size 1033c ! -executable; cat ./maybehere07/.file2` | The goal gives a size of 1033 bytes and "not executable"; `find` searches by these properties, so I did not have to open dozens of folders by hand. |
| 6 → 7 | `find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null`, then `cat` on the file it printed | The goal gives owner, group and size but not the location, so `find` searches from the root, and `2>/dev/null` hides the "Permission denied" errors. |
| 7 → 8 | `grep millionth data.txt` | The password is next to the word "millionth" in a huge file; `grep` prints only the lines containing that word. |
| 8 → 9 | `sort data.txt \| uniq -u` | The password is the only line that appears once; `uniq` only compares neighbouring lines, so `sort` puts identical lines next to each other first. |
| 9 → 10 | `strings data.txt \| grep ==` | The file is binary, so `strings` extracts the readable text and `grep` keeps the lines with several "=" characters. |
| 10 → 11 | `base64 -d data.txt` | The goal says the data is base64 encoded; `-d` decodes it back into readable text. |
| 11 → 12 | `cat data.txt \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` | The letters are rotated by 13 positions (ROT13); `tr` shifts each letter 13 places, which restores the original text. |
| 12 → 13 | `cd "$(mktemp -d)"; cp ~/data.txt .; xxd -r data.txt > data2`, then repeated `file`, `mv`, `gzip -d` / `bzip2 -d` / `tar xf` | The file is a hexdump of data compressed many times; `xxd -r` turned it back into binary, and after each step `file` told me which tool to use next, until readable text appeared. |

## The script
`scripts/bandit.sh` takes a level number and connects to that Bandit level over SSH as `bandit<N>` on port 2220. Call it like this: `./scripts/bandit.sh 5`. It replaces the `ssh banditN@bandit.labs.overthewire.org -p 2220` command I typed at every level, where only the user name changed. It has three checks: exactly one argument (`$#`), so it does not connect as a wrong or empty user; the argument must be digits only (`[[ =~ ]]`), so a typo like `abc` is refused; and the connection uses quoted variables, so ShellCheck finds no problems. Refusals print to standard error and exit with code 1, because a refusal is an error. There is no password in the script: SSH asks for it.

## What did not work the first time
On level 2 → 3 I typed `cat ./--sp` and got `No such file or directory`. I had typed only the beginning of the file name; the error taught me to give the full name or use Tab to complete it. Also, `brew install shellcheck` failed with `command not found: brew` because Homebrew is not installed, so I checked the script on shellcheck.net instead.

## Evidence
- evidence/script-run-level-5.txt - the script connecting as bandit5
- evidence/script-run-no-argument.txt - the refusal and its exit code
- evidence/shellcheck-clean.txt - ShellCheck with no findings (run on shellcheck.net, not locally)
