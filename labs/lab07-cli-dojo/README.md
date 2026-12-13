# Lab 7 - CLI dojo
Pair: Eva Zadorozhnaya · Started: 01:18 PM · Finished: 09:56 PM (with breaks)

Environment: Windows 11 Pro ARM64 in VMware Fusion (installed via "Get Windows from Microsoft", no product key). Command Prompt only. Times are from the VM clock (`time /t`).

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | 01:30 PM |
| 2 | Create nested folders | `mkdir C:\dojo\a\b\c` | 01:32 PM |
| 3 | Write the date into a file | `date /t > C:\dojo\info.txt` | 01:35 PM |
| 4 | Append hostname and show the file | `hostname >> C:\dojo\info.txt ; type C:\dojo\info.txt` | 01:40 PM |
| 5 | Show user profile path and computer name | `echo %USERPROFILE% ; echo %COMPUTERNAME%` | 01:43 PM |
| 6 | List net*.exe in System32 | `dir C:\Windows\System32\net*.exe` | 01:47 PM |
| 7 | Count DLL files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 01:51 PM |
| 8 | Show IPv4 address and gateway | `ipconfig \| findstr "IPv4 Gateway"` | 01:53 PM |
| 9 | Show the MAC address | `getmac` | 01:56 PM |
| 10 | Ping the gateway twice | `ping -n 2 192.168.94.2` | 01:58 PM |
| 11 | DNS lookup | `nslookup ubuntu.com` | 02:23 PM |
| 12 | Trace the route to 8.8.8.8 | `tracert -d 8.8.8.8` | 02:24 PM |
| 13 | Who listens on port 135 | `netstat -ano \| findstr :135` | 02:28 PM |
| 14 | Which process has that PID | `tasklist /fi "PID eq 516"` | 02:31 PM |
| 15 | Start and kill Notepad | `start notepad ; taskkill /im notepad.exe` | 02:35 PM |
| 16 | Services inside svchost | `tasklist /svc /fi "IMAGENAME eq svchost.exe"` | 02:41 PM |
| 17 | Files in Logs newer than a date | `forfiles /p C:\Windows\Logs /s /d +12/06/2026 /c "cmd /c echo @path"` | 02:51 PM |
| 18 | Last boot time (Administrator) | `systeminfo \| findstr /c:"System Boot Time"` | 03:16 PM |
| 19 | Mirror a folder without .txt files | `robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /LOG:%USERPROFILE%\robolog.log` | 03:09 PM |
| 20 | Verify system files (Administrator) | `sfc /verifyonly` | 09:56 PM |

Result of 20: "Windows Resource Protection did not find any integrity violations."

## Read the help
- 17: `forfiles /?` - the switch that selects by date is `/d`. `/d +date` selects files newer than the date, `/d -N` selects files older than N days (from the Examples in the help).
- 19: `robocopy /?` - `/MIR` mirrors a folder (Copy options), `/XF` excludes files by name (File Selection options), `/LOG:file` writes the output to a log file (Logging options).

## Five hardest
evidence/output-for-five-hardest.txt - output of challenges 7, 8, 13, 18 and 19.

## What did not work the first time
- 15: I typed `time/ t` and Windows asked "Enter the new time"; I pressed Enter and retyped `time /t`. `taskkill` also printed an ERROR for another Notepad process that belongs to the system; I ignored it, the Notepad I started was closed with SUCCESS.
- 17: I wrote `/d + 12/06/2026` with a space and got "Invalid argument/option"; the correct form is `/d +12/06/2026` without a space.
- 19: robocopy first gave "Invalid Parameter #6" for `/LOG:` and then "ERROR 5 Access is denied" when the log was written to the root of C:\. It worked after I wrote the log to `%USERPROFILE%\robolog.log`.
- 20: `sfc` first said a system repair was pending and a reboot was required. I restarted Windows, opened an Administrator Command Prompt again and ran it successfully.
- Challenges 18 and 20 need Administrator; I first opened PowerShell without admin rights and checked with `net session` before switching to an Administrator Command Prompt.
- The VM clock was behind real time before the reboot and synced after it, so the time of challenge 20 is not comparable with the earlier ones.
- The evidence file was created after the reboot, so it shows a newer boot time (9:50:25 PM) than the table (1:06:16 PM) and a different PID for port 135 (596 instead of 516). The commands and results are otherwise the same.

## AI use
I used Claude (AI assistant) to explain what the commands do, to help read errors (forfiles, robocopy, sfc) and to format this README. I typed the commands and ran them myself in my own Windows VM.
