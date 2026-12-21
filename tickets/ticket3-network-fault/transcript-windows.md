# Transcript — Windows guest

## Before fault (Step 0)
| Command | Expected | Got | Concluded |
|---|---|---|---|
| `ping 8.8.8.8 > evidence\windows-before-fault.txt` | 4 replies | 4 of 4 replies, 0% loss | internet by IP works before the fault; [evidence](evidence/windows-before-fault.txt) |
| `ping google.com >> evidence\windows-before-fault.txt` | name resolves, replies | resolved to 173.194.220.113, 4 of 4 replies, 0% loss | DNS works before the fault |
| `ipconfig /all > evidence\win-ipconfig-before.txt` | IP, mask, gateway, DNS | IP: 192.168.94.135 , gateway: 192.168.94.2| baseline saved; [evidence](evidence/win-ipconfig-before.txt) |
| `route print > evidence\win-route-before.txt` | default route 0.0.0.0 | default route via 192.168.94.2 | baseline saved; [evidence](evidence/win-route-before.txt) |

## Diagnosis (bottom-up)
| Command | Expected | Got | Concluded |
|---|---|---|---|
| `netsh interface show interface` | Connected / Enabled | | |
| `ipconfig /all` | sensible IP, mask, gateway, DNS | | |
| `ping <gateway>` | replies | | |
| `route print` | default route 0.0.0.0 | | |
| `ping 8.8.8.8` | replies | | |
| `nslookup google.com` | IP returned | | |
| `type C:\Windows\System32\drivers\etc\hosts` | no strange overrides | | |
| `netsh advfirewall show allprofiles` | | | |
T
## Temporary fix (proves the cause)
| Command | Expected | Got | Concluded |
|---|---|---|---|
| | | | |
| (same test that failed before) | | | |

## Permanent fix
| Command | Expected | Got | Concluded |
|---|---|---|---|
| | | | |

## After reboot (earns top mark)
| Command | Expected | Got | Concluded |
|---|---|---|---|
| `ping <gateway>` | replies | | |
| `ping 8.8.8.8` | replies | | |
| `ping google.com` | replies | | |
| `net view \\<server>` | answers | | |