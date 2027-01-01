:::why "Before you blame the network, read the files that configure it"
Most "the server cannot reach the database" tickets end in one of five plain-text files under
`/etc`: a wrong `/etc/hosts` line, a missing `nameserver` in `/etc/resolv.conf`, `dns` listed before
`files` in `/etc/nsswitch.conf`, a service looked up by the wrong port, or a stale hostname. They
are small, readable and examinable. Learn what each one does and the order in which the system
consults them.
:::

## Overview: five files, one lookup

```text
program asks: "what is the address of web1.example.com?"
        │
        ▼
/etc/nsswitch.conf     hosts: files dns    ← which sources, in which order
        │
        ├── files ──▶ /etc/hosts          ← local overrides, checked first
        │
        └── dns   ──▶ /etc/resolv.conf    ← which DNS servers to ask
                           │
                           ▼
                     DNS server (port 53)
```

Other files complete the picture: `/etc/hostname` gives the local name, `/etc/services` maps service
names to ports, `/etc/protocols` maps protocol names to IP protocol numbers, and
`/etc/network/interfaces` or netplan files configure addresses.

## `/etc/hosts` — the local address book

`/etc/hosts` is the simplest name service: a static table of IP addresses and names, one entry per
line. Every line has the form:

```text
IP-address   canonical-hostname   [aliases …]   [# comment]
```

A realistic example (all addresses are RFC 5737 documentation addresses):

```text
127.0.0.1       localhost
::1             localhost ip6-localhost ip6-loopback
192.0.2.10      web1.example.com web1
198.51.100.20   db1.example.com db1
203.0.113.7     cache.example.com cache
# 203.0.113.99  old-cache.example.com   decommissioned, kept for reference
```

Rules and habits:

- Fields are separated by spaces or tabs; everything from `#` to the end of the line is a comment.
- The **first name** on a non-comment line is the canonical name; the remaining names are
  **aliases**. `web1` and `web1.example.com` both resolve to `192.0.2.10` on the line above.
- `localhost` must map to `127.0.0.1` (and `::1` for IPv6). Never map a public name to `127.0.0.1`
  unless you really intend to override it locally.
- The lookup is exact, case-insensitive and returns the **first** matching entry.
- Local entries take priority over DNS in the default configuration. This makes `/etc/hosts` a
  handy temporary override (`192.0.2.10 web1.example.com` before a DNS change goes live) and a
  classic source of "it works on my machine".

Look up non-loopback entries with `awk`:

```transcript
$ printf '127.0.0.1 localhost\n192.0.2.10 web1.example.com web1\n198.51.100.20 db1.example.com db1\n# decommissioned\n203.0.113.7 cache.example.com cache\n' > hosts
$ awk '$1 !~ /^#/ && $1 != "127.0.0.1" { print $2 " -> " $1 }' hosts
web1.example.com -> 192.0.2.10
db1.example.com -> 198.51.100.20
cache.example.com -> 203.0.113.7
```

:::warning "Editing /etc/hosts needs root and affects the whole machine"
On the lab machine you do not have root and must not edit `/etc/hosts`. In the exercises you receive
copies of hosts-style files in the scratch directory. On a real machine, use `sudo` and keep a
comment on every custom line; a forgotten override is a debugging nightmare weeks later.
:::

## `/etc/resolv.conf` — which DNS servers to ask

`/etc/resolv.conf` configures the resolver library (the stub resolver linked into glibc). Its three
important keywords:

| Keyword | Meaning | Example |
|---|---|---|
| `nameserver IP` | DNS server to query, in order; usually up to three | `nameserver 192.0.2.53` |
| `search domain …` | Domains appended to short names that have no dot | `search lab.example.com` |
| `options …` | Resolver tuning: `timeout:N`, `attempts:N`, `rotate`, `edns0` | `options timeout:2 attempts:3` |
| `domain name` | Single search domain (older form) | `domain example.com` |

```text
# /etc/resolv.conf — lab example (documentation addresses only)
search lab.example.com
nameserver 192.0.2.53
nameserver 203.0.113.53
options timeout:2 attempts:3
```

With `search lab.example.com`, looking up the short name `web1` makes the resolver try
`web1.lab.example.com` first. A name that already ends with a dot (`web1.example.com.`) is
**absolute** and no search list is applied.

```transcript
$ printf '# lab resolver\nsearch lab.example.com\nnameserver 192.0.2.53\nnameserver 203.0.113.53\noptions timeout:2 attempts:3\n' > resolv.conf
$ awk '$1 == "nameserver" { print $2 }' resolv.conf
192.0.2.53
203.0.113.53
$ awk '$1 == "search" { for (i = 2; i <= NF; i++) print "search domain: " $i }' resolv.conf
search domain: lab.example.com
```

On modern desktop and server systems `/etc/resolv.conf` is often **generated**: NetworkManager,
systemd-resolved or `dhclient` rewrites it when an interface comes up. If you edit it by hand and
it changes after reboot, that is why. systemd-resolved also listens on `127.0.0.53` and puts
`nameserver 127.0.0.53` in the file.

## `/etc/nsswitch.conf` — the order of sources

NSS (*Name Service Switch*) decides **which databases are consulted and in what order**. Each line
is `database: source [source …]`:

```text
passwd:         files systemd
group:          files systemd
shadow:         files systemd
hosts:          files dns
networks:       files
protocols:      db files
services:       db files
```

The line that matters for networking is `hosts:`. Its tokens are read left to right:

- `files` → `/etc/hosts`
- `dns` → the DNS servers from `/etc/resolv.conf`
- `myhostname`, `mdns`, `resolve`, `nis` → other NSS modules on some systems

So `hosts: files dns` means *check `/etc/hosts` first; if the name is not there, ask DNS*.
`hosts: dns files` checks DNS first and only falls back to the file if DNS did not answer. If
`files` is absent entirely, `/etc/hosts` is ignored for lookups — a surprising reason for
`localhost` not resolving. The default on Debian/Ubuntu and RHEL is `files` first
(`files systemd` or `files dns`).

```transcript
$ printf 'passwd: files systemd\nhosts: files dns\nnetworks: files\n' > nsswitch.conf
$ awk '$1 == "hosts:" { for (i = 2; i <= NF; i++) print "source " (i - 1) ": " $i }' nsswitch.conf
source 1: files
source 2: dns
```

A resolver simulation on fixed files makes the order concrete: `examples` that are in `/etc/hosts`
are answered locally, the rest go to DNS.

```transcript
$ printf '192.0.2.10 web1.example.com web1\n198.51.100.20 db1.example.com db1\n' > hosts
$ printf 'web1.example.com\ndb1.example.com\napi.example.com\n' > queries
$ awk 'NR == FNR { ip[$2] = $1; ip[$3] = $1; next } { if ($1 in ip) print $1 " -> files: " ip[$1]; else print $1 " -> dns" }' hosts queries
web1.example.com -> files: 192.0.2.10
db1.example.com -> files: 198.51.100.20
api.example.com -> dns
```

:::note "The real resolution order is longer than two steps"
Before NSS, glibc checks whether the "host name" is a valid numeric IP address (so `ping 192.0.2.10`
never consults hosts or DNS). Then NSS runs the `hosts:` sources in order. A typical desktop line
`hosts: files mdns4_minimal [NOTFOUND=return] dns` also tries multicast DNS (`.local` names) and
stops early under conditions written in square brackets. For this lab and the exam, remember
**/etc/hosts (files) → DNS → (fallback / NIS)**, and that `/etc/nsswitch.conf` holds the order.
:::

## `/etc/services` and `/etc/protocols` — name tables

`/etc/services` is a plain-text mapping between **service names** and **port/protocol** pairs, used
by programs such as `nc`, `ss`, `netstat` and older `inetd`. Format:
`service-name port/protocol [aliases …] # comment`.

```text
ssh             22/tcp
domain          53/tcp
domain          53/udp
http            80/tcp          www
https           443/tcp
mysql           3306/tcp
```

```transcript
$ printf 'ssh             22/tcp\ndomain          53/tcp\ndomain          53/udp\nhttp            80/tcp          www\nhttps           443/tcp\nmysql           3306/tcp\n' > services
$ awk -F'[/ ]+' '$2 == 80 { print "service=" $1 " proto=" $3 }' services
service=http proto=tcp
$ awk -F'[/ ]+' '$2 == 53 { print $1 "/" $3 }' services
domain/tcp
domain/udp
```

`/etc/protocols` is the same idea for **IP protocols**: `ip 0 IP`, `icmp 1 ICMP`, `tcp 6 TCP`,
`udp 17 UDP`. It explains the numbers you see in `ss` or `iptables` output. Neither file is
authoritative for what is actually running on your machine — services can listen on a port that has
no name in `/etc/services` — but they are the standard lookup tables for names.

## `/etc/hostname`, `/etc/network/interfaces`, netplan

- **`/etc/hostname`** holds the machine's own name, one line, for example `lab-server`. The
  `hostname` command reads or sets it at runtime; `hostnamectl` is the systemd way. The name
  `localhost` is reserved and must not be used as a machine name.
- **`/etc/network/interfaces`** (Debian/Ubuntu with `ifupdown`) describes interfaces and addresses:

  ```text
  auto lo
  iface lo inet loopback

  auto eth0
  iface eth0 inet static
      address 192.0.2.20/24
      gateway 192.0.2.1
      dns-nameservers 192.0.2.53
  ```

- **netplan** (Ubuntu 18.04+ default) writes the same information in YAML under `/etc/netplan/*.yaml`,
  and `netplan apply` turns it into backend configuration for NetworkManager or systemd-networkd.
  RHEL/Fedora use `nmcli`/`/etc/sysconfig/network-scripts/`. All of them are just files describing
  the same three things: interface, address, gateway, DNS.

```text
# /etc/netplan/01-lab.yaml — example structure
network:
  version: 2
  ethernets:
    eth0:
      addresses: [192.0.2.20/24]
      routes:
        - to: default
          via: 192.0.2.1
      nameservers:
        addresses: [192.0.2.53]
```

:::mistake "Editing /etc/hosts but the name still resolves elsewhere"
Three usual causes. (1) `hosts: dns files` in `/etc/nsswitch.conf` puts DNS first, so a DNS answer
wins over your file — check the line and reorder to `files dns`. (2) The program caches the old
answer (browsers, Java, long-running services) — only a fresh process sees the new line. (3) A
trailing dot in the query (`web1.example.com.`) or a different name (alias vs canonical) means the
entry does not match. Confirm the lookup order and then the exact spelling in `/etc/hosts`.
:::

:::mistake "resolv.conf says nameserver 127.0.0.53 and you wonder why"
On many systems `/etc/resolv.conf` points at `127.0.0.53`, which is a **local stub resolver**
(systemd-resolved), not a remote server. That is normal: the stub forwards to the real DNS servers
learned from DHCP or configuration. `resolvectl status` (if available) shows the real servers and
search domains. A file with no reachable `nameserver` line at all, by contrast, breaks DNS
resolution for everything except `/etc/hosts`.
:::

:::exam "Exam tip — config files and resolution order"
Questions: *"What is the purpose of `/etc/hosts`?"* (static local mapping of IP addresses to
hostnames, checked before DNS by default), *"What is `/etc/resolv.conf`?"* (lists DNS nameservers
and search domains for the resolver), *"What does `/etc/nsswitch.conf` line `hosts: files dns`
mean?"* (look up hosts in `/etc/hosts` first, then via DNS), *"What is `/etc/services`?"* (maps
service names to port/protocol pairs, e.g. `http 80/tcp`), *"What is `/etc/protocols`?"* (maps
protocol names to IP protocol numbers). State that `/etc/hosts` overrides DNS only when `files`
comes first.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Write an `/etc/hosts` line that makes `web1.example.com` and its alias `web1` resolve to
   `192.0.2.10`.
2. What is the resolution order implied by `hosts: files dns` in `/etc/nsswitch.conf`?
3. Which file lists the DNS servers, and which directive names them?
4. In `/etc/services`, what does the line `https 443/tcp` mean?
5. What are the two ways Debian/Ubuntu systems typically configure network interfaces?
:::
