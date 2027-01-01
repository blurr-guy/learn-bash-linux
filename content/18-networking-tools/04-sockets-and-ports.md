:::why "A port is open only if something is listening on it"
"Is the service up?" has a precise answer on Linux: does a process have a socket in the **LISTEN**
state on that port? `ss` shows every socket on the local machine instantly. For checking a remote
machine, `nc -z` makes a TCP connection and reports whether it was accepted. Together they separate
"the server is down", "the service is bound to the wrong address" and "a firewall is blocking the
port".
:::

## Sockets in one paragraph

A **socket** is the endpoint of a network connection: an IP address, a transport protocol (TCP or
UDP) and a port. A server that wants to accept connections creates a socket, binds it to an address
and port, and calls `listen()`. For TCP, each accepted client then gets its own connected socket;
the listening socket stays in the **LISTEN** state. A client creates a socket and calls `connect()`,
which the kernel assigns a random ephemeral local port automatically. For UDP there is no listen
backlog or connection state: a socket is simply **bound** and waits for datagrams, which `ss` shows
as `UNCONN` (unconnected).

Binding to `0.0.0.0:80` means *all local IPv4 addresses on port 80*; binding to `127.0.0.1:5432`
means *local connections only* (for example a database that should never be exposed to the
network); binding to a specific address such as `192.0.2.10:80` accepts only traffic for that
address.

## `ss` — socket statistics

`ss` (from the `iproute2` package) replaced the old `netstat` for inspecting sockets. Plain `ss`
lists **connected, non-listening TCP sockets**. The options you need first:

| Option | Meaning |
|---|---|
| `-t` | TCP sockets |
| `-u` | UDP sockets |
| `-l` | Listening sockets only (for UDP: bound sockets) |
| `-n` | Numeric ports and addresses (no `/etc/services` or DNS lookups) |
| `-p` | Show the process (program name, PID, file descriptor); needs root to see other users' processes |
| `-a` | All sockets: listening and connected, TCP and UDP |
| `-4` / `-6` | IPv4 / IPv6 only |
| `-s` | Summary statistics by protocol |

The two idioms worth memorising are **`ss -tulpn`** (everything that is listening, numeric, with
process names) and **`ss -tuln`** (the same without process names, works without root for your own
sockets). `netstat -tulpn` is the older equivalent; if `netstat` is
not installed, `ss` is the replacement.

A display-only example of `ss -tulpn` on a typical web server (output is environment-dependent, so
it is not a verified transcript):

```text
Netid State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
udp   UNCONN 0      0      0.0.0.0:68          0.0.0.0:*         users:(("dhclient",pid=500,fd=6))
tcp   LISTEN 0      128    0.0.0.0:22          0.0.0.0:*         users:(("sshd",pid=812,fd=3))
tcp   LISTEN 0      4096   127.0.0.1:631       0.0.0.0:*         users:(("cupsd",pid=990,fd=7))
tcp   LISTEN 0      511    0.0.0.0:80          0.0.0.0:*         users:(("nginx",pid=1104,fd=6))
tcp   LISTEN 0      511    0.0.0.0:443         0.0.0.0:*         users:(("nginx",pid=1104,fd=7))
tcp   ESTAB  0      0      192.0.2.20:443      203.0.113.40:51822 users:(("nginx",pid=1104,fd=9))
```

How to read it:

- **Netid** — `tcp`, `udp`, `tcp6`, `udp6` (some versions show `tcp` with `-4`/`-6`; the `Netid`
  column above uses the newer style).
- **State** — `LISTEN` for TCP listeners, `UNCONN` for bound UDP sockets, `ESTAB` for established
  connections, `TIME-WAIT`/`CLOSE-WAIT` for closing ones.
- **Recv-Q / Send-Q** — bytes waiting to be read by the application / to be acknowledged. A
  listener with a full Recv-Q may be dropping connections.
- **Local Address:Port** — what the socket is bound to. `0.0.0.0:80` accepts connections on every
  IPv4 interface; `127.0.0.1:631` only accepts them from the machine itself. `[::]:443` is the IPv6
  equivalent of `0.0.0.0:443`.
- **Peer Address:Port** — the remote end for connected sockets; `0.0.0.0:*` for listeners.
- **Process** — `users:(("name",pid=…,fd=…))`, visible only for processes you own unless you are
  root.

Because the table is plain text, an `ss`-style listing in a file can be parsed with standard tools.
This is the pattern the exercises use:

```transcript
$ printf 'Netid State  Local Address:Port  Peer Address:Port Process\ntcp   LISTEN 0.0.0.0:22       0.0.0.0:*\ntcp   LISTEN 127.0.0.1:631    0.0.0.0:*\ntcp   LISTEN [::]:443          [::]:*\nudp   UNCONN 0.0.0.0:68        0.0.0.0:*\n' > ss.txt
$ awk 'NR > 1 { n = split($3, a, ":"); printf "%s %s %s\n", $1, a[n], $2 }' ss.txt
tcp 22 LISTEN
tcp 631 LISTEN
tcp 443 LISTEN
udp 68 UNCONN
```

The `split($3, a, ":")` trick takes a local address such as `127.0.0.1:631` or `[::]:443` and uses
the **last** colon-separated part as the port, which works for both IPv4 and bracketed IPv6 forms.

:::note "Checking one port quickly"
`ss -tlnp 'sport = :443'` filters by source port using `ss`'s own filter language;
`ss -tulpn | grep ':443 '` is the quick-and-dirty version. Remember that `grep 443` also matches
`4430`, `1443` and a peer port, so anchor on the colon-space or use the `sport = :443` filter.
:::

## `nc` — the network cat

`nc` (netcat; on Debian the package is `netcat-openbsd`, command `nc`) reads and writes data over
TCP or UDP connections. It can be a client, a listener, or a quick port scanner.

```text
# port check: -z = zero I/O (just connect), -v = verbose, -w = timeout in seconds
$ nc -zv -w 2 192.0.2.10 22
Connection to 192.0.2.10 22 port [tcp/ssh] succeeded!
$ nc -zv -w 2 192.0.2.10 80
nc: connect to 192.0.2.10 port 80 (tcp) failed: Connection refused

# check a range? nc accepts one port at a time on most versions; loop in the shell
$ for port in 22 80 443; do nc -z -w 2 192.0.2.10 "$port" && echo "$port open"; done

# send one line and print the reply over TCP
$ printf 'GET / HTTP/1.0\r\nHost: example.com\r\n\r\n' | nc -w 3 example.com 80

# send a UDP datagram (DNS query would normally be binary; this shows the syntax)
$ echo "ping" | nc -u -w 1 192.0.2.10 9999

# listen on a port (server side, for testing) and print what arrives
$ nc -l -p 12345
```

`nc -z` exit status is **0** if the TCP connection succeeded and **non-zero** (`1`, or the timeout
status) if the port is closed, refused, timed out or unreachable. That makes `nc -z` the standard
way to test a port in a script:

```bash
if nc -z -w 2 192.0.2.10 443 >/dev/null 2>&1; then
  echo "443 open"
else
  echo "443 closed or filtered"
fi
```

The differences between failure modes matter when diagnosing:

| What `nc -zv` says | Meaning | Typical cause |
|---|---|---|
| `succeeded!` | TCP handshake completed | Service is listening and reachable |
| `Connection refused` | The host answered with a TCP RST | Reachable host, but nothing is listening on that port |
| `timed out` | No answer at all | Firewall dropping packets, or the host is unreachable |
| `No route to host` | Network layer cannot deliver | Wrong address, missing route, or local firewall rejecting |

Use `-w 2` (or `-w 3`) so a filtered port does not hang for a minute. `nc -z` tests **TCP**;
`-u` checks UDP, but a UDP \"success\" only means the datagram was sent, because there is no
handshake and no reply is required. For UDP services (DNS, NTP) you need an application-level test
such as `dig @SERVER`.

:::note "Port checking without nc"
Bash can open a TCP connection itself through the pseudo-device `/dev/tcp/HOST/PORT`:
`timeout 2 bash -c 'echo > /dev/tcp/192.0.2.10/443'` exits 0 if the connect succeeds. It is handy
on minimal images without `nc`, but it is a Bash feature (not POSIX `sh`) and behaves like `nc -z`.
`curl -sS -o /dev/null --connect-timeout 2 telnet://HOST:PORT` is another fallback.
:::

:::mistake "ss shows 127.0.0.1:5432 but remote clients cannot connect"
The service is listening, but only on the **loopback** address. A socket bound to `127.0.0.1:5432`
accepts connections from the same machine and nothing from the network. Look at the Local Address
column: `0.0.0.0:5432` or `[::]:5432` accepts remote connections; `127.0.0.1:5432` does not. Fix the
service's `listen_addresses`/`bind-address` configuration (for PostgreSQL, `listen_addresses =
'*'` and an `pg_hba.conf` entry), not the firewall.
:::

:::mistake "nc -z says refused, so you blame the firewall"
`Connection refused` is actually good news at the network layer: the packet reached a host and the
kernel answered with a reset, meaning the host is reachable but **no program is listening on that
port**. A firewall that drops packets produces `timed out`, not `refused`. Check that the service is
running (`systemctl status NAME`) and bound to the right port (`ss -tulpn`); only then look at
firewall rules.
:::

:::exam "Exam tip — ss, nc and ports"
Questions: *"Which command lists all listening TCP and UDP ports with process names?"*
(`ss -tulpn`, or the older `netstat -tulpn`), *"What does `nc -z host port` do?"* (tries a TCP
connection without sending data; exit status 0 means the port is open), *"What is the difference
between a listening socket on `0.0.0.0` and `127.0.0.1`?"* (all interfaces vs loopback only),
*"What state does a TCP server socket wait in?"* (`LISTEN`). Mention that `-p` needs root to see
other users' processes and that `nc -z` tests TCP only.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What do the flags in `ss -tulpn` select?
2. A server listens on `127.0.0.1:8080`. Can another machine on the LAN connect? Why?
3. What exit status does `nc -z` return when the port is open? When it is closed?
4. Distinguish `Connection refused` from `timed out` in a port check.
5. Why is `ss -tulpn | grep :443` slightly safer than `ss -tulpn | grep 443`?
:::
