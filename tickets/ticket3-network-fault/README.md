# Ticket 3 — The intern cannot see the shared folder

**Authors:** Name 1 Eva Zadorozhnaya, Name 2 Akbayeva Adiyana
**Who did which machine:** Name 1 worked on the Windows guest, Name 2 on the Ubuntu guest. Each of us has read the other's transcript and can explain every row.

## 1. What was asked
> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed
- **"The internet is broken" is wrong.** The office network and the internet were fine; the two guests were not. Madina described a symptom, not the cause.
- **"I checked on my machine and everything is fine"** showed that the network itself works and the problem is on these two machines.
- **"It was working on Friday"** meant that something had changed on the machines.
- **"Both new computers have the problem"** did not mean one shared fault. There were two different faults: a disabled network adapter on Windows and a wrong static address on Ubuntu.
- **Missing:** which machine showed which symptom, the exact error text, and when it started.
- **Assumed:** that the faults were on the guests and not on the network, and that "the shared folder" stands for any network resource, so we tested the gateway, an IP on the internet, a name, and a web resource.

## 3. What I did
**Windows** ([transcript-windows.md](transcript-windows.md)): `netsh interface show interface` showed the Ethernet adapter as `Disabled / Disconnected`, which is why `ipconfig /all` listed no adapter at all. Root cause: the adapter was administratively disabled. Fix: `netsh interface set interface name="Ethernet" admin=enabled`. After a restart the adapter was still enabled, and the gateway, `8.8.8.8` and `google.com` all answered with 0% loss. Dead end: I first typed the `netsh` command over two lines and it was rejected.

**Ubuntu** ([transcript-linux.md](transcript-linux.md)): the interface was up with `172.20.17.8/24`, but there was no default route, and the gateway `172.20.10.1` was outside that subnet ("Network is unreachable"). `getent hosts google.com` returned IPv6 addresses, so DNS looked healthy (dead end). The log of the previous boot showed that DHCP had given `172.20.10.8/28`. Root cause: `/etc/netplan/00-installer-config.yaml` had `dhcp4: false` with a wrong static address and mask. Fix: set `dhcp4: true`, remove the static settings, `sudo netplan apply`. After `sudo reboot` the address `172.20.10.8/28` and the default route came from DHCP, and the gateway, `8.8.8.8`, `google.com` and `https://example.com` all worked.

**Which shell made the fault easier to find:** On Windows, CMD found the fault with the very first command, because `netsh interface show interface` shows the adapter's Admin State in one line. On Ubuntu, bash made the harder fault easier to trace because `journalctl -b -1` kept the log of the previous boot, including the DHCP lease `172.20.10.8/28` and gateway, which showed what the correct subnet had been; CMD has no equally quick record of an earlier configuration.

**Snapshot note:** the snapshot `before-ticket3` was taken before the fault script ran. We did not restore it to fix anything. On Ubuntu, `linux-before-fault.txt` was recorded afterwards from a restored copy of the snapshot, and this is marked in the transcript.

## 4. Evidence
| File | What it proves |
|---|---|
| windows-before-fault.txt | Windows reached the internet by IP and by name before the fault |
| win-ipconfig-before.txt, win-route-before.txt | Windows baseline: address 192.168.94.135, gateway 192.168.94.2 |
| win-interface-after.txt | the Ethernet adapter was Disabled / Disconnected |
| win-ipconfig-after.txt | no adapter listed while it was disabled |
| win-interface-after-enable.txt, win-ipconfig-after-enable.txt | adapter enabled and configured again |
| win-ping-ip-after-enable.txt, win-ping-name-after-enable.txt, win-nslookup-after-enable.txt | internet, name resolution and the DNS server work once the adapter is on |
| win-hosts-after.txt | the hosts file has no overrides |
| win-interface-reboot.txt | the fix survived the restart |
| win-ping-gateway-reboot.txt, win-ping-ip-reboot.txt, win-ping-name-reboot.txt | gateway, internet and name work after reboot |
| linux-link-before.txt, linux-addr-before.txt | Ubuntu adapter up, with address 172.20.17.8/24 |
| linux-route-before.txt, linux-neigh-before.txt | no default route; router 172.20.10.1 outside the subnet |
| linux-gateway-before.txt, linux-ip-before.txt | gateway and 8.8.8.8 unreachable ("Network is unreachable") |
| linux-dns-before.txt, linux-name-before.txt | DNS server listed, names resolve over IPv6 (dead end) |
| linux-previous-lease.txt | the previous boot got 172.20.10.8/28 from DHCP |
| linux-route-temp.txt, linux-gateway-temp.txt, linux-ip-temp.txt | the temporary address fix restored IPv4 |
| linux-netplan-before.txt | root cause: static address 172.20.17.8/24 with dhcp4 false |
| linux-netplan-after.txt | corrected file with dhcp4 true |
| linux-reboot.txt | a new boot took place |
| linux-addr-after-reboot.txt, linux-route-after-reboot.txt | DHCP address and default route after reboot |
| linux-gateway-after-reboot.txt, linux-ip-after-reboot.txt, linux-name-after-reboot.txt, linux-resource-after-reboot.txt | gateway, internet, name and web resource work after reboot |
| linux-before-fault.txt | pre-fault baseline, recorded afterwards from the snapshot copy |

## 5. What I would do differently
- **Windows:** I lost a few minutes by typing the `netsh` command over two lines. Next time I will type it as one line, and I will check the adapter state first, because that was the whole problem.
- **Ubuntu:** names resolved over IPv6, which made DNS look healthy and hid the IPv4 fault. Next time I will test the IPv4 route first (`ip route`, `ping -4`) before looking at DNS.
- We also lost time to typing errors (`kdir`, `mkdi`, `udo`). They are kept in the transcript as dead ends.

**AI use:** declared in the AI table of the repository's root README. ( Use it to make a draft for README.md
