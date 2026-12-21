# Linux diagnostic transcript

The snapshot `before-ticket3` was taken and the fault script was run before diagnosis.

| Command | Expected | Got | Concluded |
| --- | --- | --- | --- |
| `kdir -p ~/tcet3-evience` | Create a folder for evidence | Command `kdir` not found | Typing error in the VM console. |
| `mkdi -p evidence` | Create the evidence directory | Command `mkdi` not found | Retried with the correct command. |
| `mkdir -p evidence` | Create the evidence directory | No error | Ready to save command output. |
| `ip link \| tee evidence/linux-link-before.txt` | Ethernet adapter up with a link | `enp2s0`: `UP,LOWER_UP`, state UP ([output](evidence/linux-link-before.txt)) | The adapter and link are working. Check the IP address next. |
| `ip addr \| tee evidence/linux-addr-before.txt` | An IPv4 address and subnet mask on the active adapter | `172.20.17.8/24`, address lifetime forever ([output](evidence/linux-addr-before.txt)) | The adapter has an address. Check the route for the gateway. |
| `ip route \| tee evidence/linux-route-before.txt` | A local subnet route and a default route | Only `172.20.17.0/24 dev enp2s0` ([output](evidence/linux-route-before.txt)) | No default route. Check the neighbor table to identify the router. |
| `ip neigh \| tee evidence/linux-neigh-before.txt` | An entry for the router | `172.20.10.1` is STALE, and IPv6 router neighbors are reachable ([output](evidence/linux-neigh-before.txt)) | The IPv4 router candidate is outside the configured /24 subnet. Test it directly. |
| `ping -c 4 172.20.10.1 2>&1 \| tee evidence/linux-gateway-before.txt` | Four replies from the local gateway | `Network is unreachable` ([output](evidence/linux-gateway-before.txt)) | The router is outside the guest's IPv4 subnet. Check a public IP as well. |
| `ping -c 4 8.8.8.8 2>&1 \| tee evidence/linux-ip-before.txt` | Four replies from the internet | `Network is unreachable` ([output](evidence/linux-ip-before.txt)) | IPv4 fails before traffic leaves the guest. |
| `resolvectl status \| tee evidence/linux-dns-before.txt` | Configured DNS servers | IPv4 `172.20.10.1` and IPv6 link-local DNS server listed ([output](evidence/linux-dns-before.txt)) | DNS has a server. Check whether names still resolve. |
| `getent hosts google.com \| tee evidence/linux-name-before.txt` | One or more addresses for the name | Four IPv6 addresses returned ([output](evidence/linux-name-before.txt)) | DNS was a dead end. The failure is in IPv4 addressing and routing. |
| `journalctl -b -1 -u systemd-networkd --no-pager \| tail -30` | The address and gateway from the last boot | DHCPv4 acquired `172.20.10.8/28`, gateway `172.20.10.1` | The current address `172.20.17.8/24` places the VM on the wrong subnet. |
| `journalctl -b -1 -u systemd-networkd --no-pager \| tail -30 \| tee evidence/linux-previous-lease.txt` | Save the previous boot log | [Previous DHCP lease](evidence/linux-previous-lease.txt) | Use the previous lease for a temporary IPv4 repair. |
| `sudo ip addr add 172.20.10.8/28 dev enp2s0` | Add the former DHCP address temporarily | No error | The correct local subnet is available again. |
| `udo ip route add default via 172.20.10.1 dev enp2s0 src 172.20.10.8` | Add a default route | Command `udo` not found | Corrected the typing error. |
| `sudo ip route add default via 172.20.10.1 dev enp2s0 src 172.20.10.8` | Add a default route | `RTNETLINK answers: File exists` | The route may have been installed automatically when the subnet became reachable. Check the table. |
| `ip route \| tee evidence/linux-route-temp.txt` | Default route via `172.20.10.1` | The default route exists, with both local subnets listed ([output](evidence/linux-route-temp.txt)) | The default route appeared after adding the correct address. |
| `ping -c 4 172.20.10.1 2>&1 \| tee evidence/linux-gateway-temp.txt` | Four replies | 4/4 received, 0% loss ([output](evidence/linux-gateway-temp.txt)) | The gateway is reachable again. |
| `ping -c 4 8.8.8.8 2>&1 \| tee evidence/linux-ip-temp.txt` | Four replies | 4/4 received, 0% loss ([output](evidence/linux-ip-temp.txt)) | The temporary address correction restored IPv4 internet access. Find the persistent setting responsible. |
| `sudo ls -l /etc/netplan` | Find the active configuration file | `00-installer-config.yaml`, modified at 07:11 | Inspect the file that controls the interface. |
| `sudo cat /etc/netplan/00-installer-config.yaml \| tee evidence/linux-netplan-before.txt` | DHCP enabled and a valid address | `dhcp4: false`, static `172.20.17.8/24`, gateway `172.20.10.1` ([output](evidence/linux-netplan-before.txt)) | Root cause: the wrong static address and mask were saved, so the configured gateway could not be reached. |
| `sudo sed -i '5s/false/true/;6,$d' /etc/netplan/00-installer-config.yaml` | Enable DHCP and remove the static address, route and DNS settings | No error | Restore automatic configuration as used before the fault. |
| `sudo cat /etc/netplan/00-installer-config.yaml \| tee evidence/linux-netplan-after.txt` | Corrected YAML file | `dhcp4: true` under `enp2s0` ([output](evidence/linux-netplan-after.txt)) | The persistent configuration is corrected. |
| `sudo netplan apply` | Apply the corrected configuration | No error | Reboot to confirm that the repair persists. |
| `sudo reboot` | Restart Ubuntu | Returned to login screen and logged back in | Temporary runtime actions no longer apply. |
| `uptime -s \| tee evidence/linux-reboot.txt` | New boot time | `2026-12-18 07:32:35` UTC ([output](evidence/linux-reboot.txt)) | Confirms a new boot. |
| `ip addr \| tee evidence/linux-addr-after-reboot.txt` | DHCP address in `172.20.10.0/28` on the active interface | `172.20.10.8/28`, dynamic, `enp2s0` UP ([output](evidence/linux-addr-after-reboot.txt)) | The valid address and mask were assigned automatically. |
| `ip route \| tee evidence/linux-route-after-reboot.txt` | DHCP default route via the gateway | `default via 172.20.10.1 dev enp2s0 proto dhcp` ([output](evidence/linux-route-after-reboot.txt)) | Routing is restored after reboot. |
| `ping -c 4 172.20.10.1 2>&1 \| tee evidence/linux-gateway-after-reboot.txt` | Four replies from the gateway | 4/4 received, 0% loss ([output](evidence/linux-gateway-after-reboot.txt)) | The VM reaches the router. |
| `ping -c 4 8.8.8.8 2>&1 \| tee evidence/linux-ip-after-reboot.txt` | Four replies from a public IP | 4/4 received, 0% loss ([output](evidence/linux-ip-after-reboot.txt)) | IPv4 internet access works after reboot. |
| `ping -4 -c 4 google.com 2>&1 \| tee evidence/linux-name-after-reboot.txt` | Name resolves and four replies arrive | Resolved to `142.251.110.113`, 4/4 received, 0% loss ([output](evidence/linux-name-after-reboot.txt)) | DNS and IPv4 connectivity both work. |
| `curl -4 -I --max-time 15 https://example.com 2>&1 \| tee evidence/linux-resource-after-reboot.txt` | Successful HTTP response from a network resource | `HTTP/2 200` ([output](evidence/linux-resource-after-reboot.txt)) | A named network resource is accessible after reboot. |
| `vmware-hgfsclient` | List the temporary host evidence share | `ticket3-evidence` appeared after a delay. The lookup was interrupted. | Copied the raw files through VMware guest file transfer instead. |
| `date -u > /home/akbayeva/linux-before-fault.txt` | Record the time of the tests in the restored snapshot copy | `Fri Dec 18 07:47:32 AM UTC 2026` ([output](evidence/linux-before-fault.txt)) | The baseline was recovered on 18 December at 12:47 Almaty time. |
| `ping -c 4 -W 4 8.8.8.8 >> /home/akbayeva/linux-before-fault.txt 2>&1` | Four replies from a public IP using the pre-fault configuration | 4/4 received, 0% loss ([output](evidence/linux-before-fault.txt)) | IPv4 internet access works in the pre-fault snapshot. |
| `ping -c 4 -W 4 google.com >> /home/akbayeva/linux-before-fault.txt 2>&1` | Name resolves and four replies arrive | Resolved to `2a00:1450:4001:c15::65`, 4/4 received, 0% loss ([output](evidence/linux-before-fault.txt)) | Name resolution and internet connectivity work in the pre-fault snapshot. |
