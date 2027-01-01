:::why "ip route is the command that explains the rest of networking"
Ping tells you whether a destination answers; `ip` tells you **why** it should or should not: which interface has which address, whether the link is up, and which gateway (if any) carries traffic for other networks. This closing section shows the three `ip` objects you need (`addr`, `link`, `route`), how to read their output safely, then collects the module's common mistakes, cheat sheet and checkpoint answers.
:::

## ip address, ip link and ip route

| Command | Shows |
|---|---|
| `ip addr` / `ip a` | interfaces and their IP addresses (IPv4 `inet`, IPv6 `inet6`) |
| `ip link` / `ip l` | interface state (`UP`, `DOWN`), MAC address and MTU |
| `ip route` / `ip r` | the routing table: which destinations go out which interface/gateway |
| `ip -br addr` | one-line-per-interface summary (`-br` = brief, `-c` colours) |
| `ip route get 192.0.2.10` | which route the kernel would pick for one destination |

A routing table on a typical host looks like this (documentation addresses):

```text
default via 192.0.2.1 dev eth0 proto static
192.0.2.0/24 dev eth0 proto kernel scope link src 192.0.2.10
198.51.100.0/24 via 192.0.2.1 dev eth0
```

Reading the rules:

- `default via 192.0.2.1 dev eth0` — anything with no more specific route is sent to gateway `192.0.2.1` out of `eth0`.
- `192.0.2.0/24 dev eth0 ... src 192.0.2.10` — the local subnet is reached directly on `eth0`.
- `198.51.100.0/24 via 192.0.2.1 dev eth0` — a remote network reached through the same gateway.
- The kernel picks the **most specific** matching prefix (longest prefix match); `default` (0.0.0.0/0) matches everything but loses to every longer prefix.

`ip` output is plain text and easy to probe with `awk` or `grep`:

```transcript
$ printf 'default via 192.0.2.1 dev eth0 proto static\n192.0.2.0/24 dev eth0 proto kernel scope link src 192.0.2.10\n198.51.100.0/24 via 192.0.2.1 dev eth0\n' > routes.txt
$ awk '$1 == "default" { print "gateway=" $3 " dev=" $5 }' routes.txt
gateway=192.0.2.1 dev=eth0
$ printf '2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500\n    inet 192.0.2.10/24 brd 192.0.2.255 scope global eth0\n' > addr.txt
$ awk '/inet / { print $2 }' addr.txt
192.0.2.10/24
```

## Common mistakes

:::mistake "Testing only with ping"
A host can drop ICMP echo requests while its web server works perfectly; another host answers ping while the application port is closed. Test in layers: name resolution (`dig`/`getent hosts`), reachability (`ping`), route (`ip route get`), port (`nc -z` or a TCP connection), then HTTP status (`curl -sS -o /dev/null -w '%{http_code}'`).
:::

:::mistake "Reading ss wrong when addresses contain colons"
The local address is field 3 of an `ss` row, not field 4, and IPv6 addresses contain colons too. Split the local address on `:` and take the **last** field as the port: `[::]:443` → `443`. Look at the State column to separate `LISTEN` from outgoing `ESTAB` sockets.
:::

:::mistake "Calling `curl URL` in a script without expecting a non-zero exit"
By default curl exits 0 even for HTTP 404/500 because the transfer itself succeeded. Add `-f` (or inspect `-w '%{http_code}'`) when status matters; add `--connect-timeout` so dead hosts do not hang the script. Keep stderr visible with `-sS` instead of `-s` alone.
:::

:::mistake "Editing /etc/hosts and expecting resolution to bypass DNS order"
Resolution follows `/etc/nsswitch.conf`. If `hosts: dns files` is set, DNS is asked first; an entry in `/etc/hosts` loses. Also some programs cache lookups, and a numeric IP literal never consults hosts or DNS at all.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Show all interface addresses | `ip -br addr` |
| Show link state / MAC | `ip link` |
| Show routing table / route to a host | `ip route`, `ip route get 192.0.2.10` |
| Map names to addresses from a file | `awk '{print $2, $1}' hosts` |
| Query DNS records | `dig example.com A`, `dig example.com MX +short`, `host example.com` |
| Check reachability | `ping -c 3 192.0.2.10` |
| Listenting TCP/UDP ports with processes | `ss -tulpn` |
| Test one TCP port | `nc -zv -w 2 192.0.2.10 22` |
| Fetch a URL quietly and show HTTP status | `curl -sS -o /dev/null -w '%{http_code}\n' URL` |
| Fail on HTTP errors | `curl -fsS URL` |
| Save response with headers included | `curl -s -i URL -o resp.txt` |
| POST JSON | `curl -sS -X POST -H 'Content-Type: application/json' -d '{"ok":true}' URL` |

## Checkpoint answers

**Section 05**

1. `-sS`: `-s` hides the progress meter, `-S` keeps error messages visible when `-s` is in effect.
2. `-o page.html` saves to the file name you choose; `-O` saves using the last path segment of the URL as the local name.
3. With `-f`, curl prints nothing for the body (we sent it to /dev/null anyway) and exits with a non-zero status (22 for HTTP errors) so scripts can detect the failure.
4. `-H 'Accept: application/json'` (repeat `-H` for more headers).

**Sections 01–04 quick recall**

1. *TCP/IP model:* link (Ethernet/MAC), internet (IP addresses, routing), transport (TCP ports/reliability, UDP), application (DNS, HTTP, SSH).
2. *`/etc/hosts` and `/etc/resolv.conf`:* hosts maps names to IP addresses locally; resolv.conf lists DNS `nameserver` addresses and search domains.
3. *`dig` versus `ping`:* dig asks a DNS server for records; ping sends ICMP echo requests to an IP address or a resolved name.
4. *`ss` versus `nc`:* `ss` shows sockets on the local machine; `nc` can connect to or listen on a port, which also makes it a port probe with `-z`.
