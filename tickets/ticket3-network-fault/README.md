# Ticket 3 — The intern cannot see the shared folder

**Adiyana Akbayeva** - Ubuntu guest
**Eva Zadorozhnaya** - Windows guest

## 1. What was asked

> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed

**"The internet is broken"** described a symptom caused by incorrect network settings on the two guests.
**"I checked on my machine and everything is fine"** suggested that the problem was on the new machines.
**"It was working on Friday"** meant that something had changed. The two machines had different faults. Windows had a disabled network adapter, and Ubuntu had an incorrect static IP address.
**Missing information:** the exact error message, the shared folder server address and when the problem started.
**Assumptions:** the faults were on the guests, and the shared folder represented any network resource.

## 3. What I did

### Windows

[Windows transcript](transcript-windows.md)

The `netsh interface show interface` command showed the Ethernet adapter as `Disabled / Disconnected`. The `ipconfig /all` output listed no active network adapter

The root cause was an administratively disabled Ethernet adapter. It was enabled using `netsh interface set interface name="Ethernet" admin=enabled`. Internet connectivity and name resolution worked immediately after enabling it

After restarting Windows, the adapter remained enabled, and the gateway, `8.8.8.8` and `google.com` answered with 0% packet loss

### Ubuntu

[Linux transcript](transcript-linux.md)

The interface was up with the static address `172.20.17.8/24`. There was no default route, and the gateway `172.20.10.1` was outside the configured subnet. Both gateway and internet IP pings failed

The previous boot log showed that DHCP had assigned `172.20.10.8/28`. Temporarily adding this address restored the default route, and both failed ping tests succeeded

The root cause was in `/etc/netplan/00-installer-config.yaml`, where DHCP was disabled and an incorrect static address and subnet mask were configured

The permanent fix was to set `dhcp4: true`, remove the static settings and run `sudo netplan apply`. After reboot, Ubuntu obtained the correct address and default route through DHCP. The gateway, `8.8.8.8` and `google.com` answered with 0% packet loss. `https://example.com` returned HTTP 200

### Shell comparison

CMD made the Windows fault quicker to find because `netsh interface show interface` immediately displayed the disabled adapter. Bash helped trace the more complicated Ubuntu fault because `journalctl -b -1` showed the previous DHCP address and gateway

### Snapshot

The `before-ticket3` snapshot was taken before the fault was introduced. Ubuntu's pre-fault ping results were recovered afterwards from a separate copy restored from that snapshot

## 4. Evidence

| File | What it proves |
| --- | --- |
| [windows-before-fault.txt](evidence/windows-before-fault.txt) | Windows reached the internet by IP and name before the fault. |
| [win-ipconfig-before.txt](evidence/win-ipconfig-before.txt), [win-route-before.txt](evidence/win-route-before.txt) | Original Windows IP address and gateway. |
| [win-interface-after.txt](evidence/win-interface-after.txt) | The Ethernet adapter was disabled. |
| [win-ipconfig-after.txt](evidence/win-ipconfig-after.txt) | No active adapter was listed. |
| [win-interface-after-enable.txt](evidence/win-interface-after-enable.txt), [win-ipconfig-after-enable.txt](evidence/win-ipconfig-after-enable.txt) | The adapter was enabled and configured again. |
| [win-ping-ip-after-enable.txt](evidence/win-ping-ip-after-enable.txt), [win-ping-name-after-enable.txt](evidence/win-ping-name-after-enable.txt), [win-nslookup-after-enable.txt](evidence/win-nslookup-after-enable.txt) | Internet connectivity and DNS worked after enabling the adapter. |
| [win-hosts-after.txt](evidence/win-hosts-after.txt) | The hosts file contained no overrides. |
| [win-interface-reboot.txt](evidence/win-interface-reboot.txt) | The adapter remained enabled after reboot. |
| [win-ping-gateway-reboot.txt](evidence/win-ping-gateway-reboot.txt), [win-ping-ip-reboot.txt](evidence/win-ping-ip-reboot.txt), [win-ping-name-reboot.txt](evidence/win-ping-name-reboot.txt) | Gateway, internet and name resolution worked after reboot. |
| [linux-before-fault.txt](evidence/linux-before-fault.txt) | Pre-fault baseline recovered from the snapshot copy. |
| [linux-link-before.txt](evidence/linux-link-before.txt), [linux-addr-before.txt](evidence/linux-addr-before.txt) | The adapter was up with an incorrect static IP address. |
| [linux-route-before.txt](evidence/linux-route-before.txt), [linux-neigh-before.txt](evidence/linux-neigh-before.txt) | The default route was missing, and the gateway was outside the configured subnet. |
| [linux-gateway-before.txt](evidence/linux-gateway-before.txt), [linux-ip-before.txt](evidence/linux-ip-before.txt) | The gateway and internet IP were unreachable. |
| [linux-dns-before.txt](evidence/linux-dns-before.txt), [linux-name-before.txt](evidence/linux-name-before.txt) | DNS servers were configured, and names resolved over IPv6. |
| [linux-previous-lease.txt](evidence/linux-previous-lease.txt) | The previous DHCP address and gateway. |
| [linux-route-temp.txt](evidence/linux-route-temp.txt), [linux-gateway-temp.txt](evidence/linux-gateway-temp.txt), [linux-ip-temp.txt](evidence/linux-ip-temp.txt) | The temporary address correction restored IPv4 connectivity. |
| [linux-netplan-before.txt](evidence/linux-netplan-before.txt) | Incorrect saved network configuration. |
| [linux-netplan-after.txt](evidence/linux-netplan-after.txt) | Corrected configuration with DHCP enabled. |
| [linux-reboot.txt](evidence/linux-reboot.txt) | Ubuntu was restarted. |
| [linux-addr-after-reboot.txt](evidence/linux-addr-after-reboot.txt), [linux-route-after-reboot.txt](evidence/linux-route-after-reboot.txt) | Correct DHCP address and default route after reboot. |
| [linux-gateway-after-reboot.txt](evidence/linux-gateway-after-reboot.txt), [linux-ip-after-reboot.txt](evidence/linux-ip-after-reboot.txt), [linux-name-after-reboot.txt](evidence/linux-name-after-reboot.txt), [linux-resource-after-reboot.txt](evidence/linux-resource-after-reboot.txt) | Gateway, internet, name resolution and web resource access worked after reboot. |

## 5. What I would do differently
- **Windows:** I lost a few minutes by typing the `netsh` command over two lines. Next time I will type it as one line, and I will check the adapter state first, because that was the whole problem.
- **Ubuntu:** names resolved over IPv6, which made DNS look healthy and hid the IPv4 fault. Next time I will test the IPv4 route first (`ip route`, `ping -4`) before looking at DNS.
- We also lost time to typing errors (`kdir`, `mkdi`, `udo`). They are kept in the transcript as dead ends.

**AI use:** declared in the AI table of the repository's root README. ( Use it to make a draft for README.md
