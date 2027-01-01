:::why "Every networking command assumes four ideas you can learn in ten minutes"
`curl`, `ss`, `dig` and `nc` look like a pile of unrelated tools until you hold one mental model:
a machine has an **address**, a program on it listens on a **port**, a name is translated to an
address by **DNS**, and a web request is a short **HTTP** conversation over that address and port.
This section builds that model with documentation-only addresses so that every command you try is
safe and predictable.
:::

## Addresses: who are you talking to?

An **IP address** identifies a network interface on a host. Two versions exist:

- **IPv4** — 32 bits, written as four decimal octets separated by dots, each 0–255:
  `192.0.2.10`. Every interface also has a subnet mask or prefix length such as `/24`, which says
  which addresses are on the same local network.
- **IPv6** — 128 bits, written as hexadecimal groups separated by colons: `2001:db8::10`.
  This lab keeps IPv6 examples conceptual so the fixtures stay in the IPv4 documentation ranges.

Three special ranges appear in every networking lab and exam:

| Range | Name | What it means |
|---|---|---|
| `127.0.0.0/8` | Loopback | `127.0.0.1` is **this machine**. Packets never leave the host; `localhost` resolves here. |
| `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` | Documentation ranges (RFC 5737) | Reserved for examples, documentation and tests. They are never real public servers. |
| `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16` | Private ranges (RFC 1918) | Used inside homes and offices; not routable on the public internet without NAT. |

**Do not** test a live command against the RFC 5737 ranges and expect an answer: there is no server
at `192.0.2.10` on the internet. In a lab, those addresses are used to write examples safely, and
the exercise fixtures simulate what the tools would show. The one name you may safely use in real
examples is `example.com`, reserved for documentation by RFC 2606.

## Ports: which program on that host?

One IP address can run many servers at once (SSH, a web server, a database). A **port number** from
0 to 65535 selects the program. A connection is identified by the pair **address + port**, and a
socket pair by four values: `(source address, source port, destination address, destination port)`.

| Range | Name | Use |
|---|---|---|
| 0–1023 | Well-known ports | Standard services; binding them needs root: 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS |
| 1024–49151 | Registered ports | Assigned by IANA to applications: 3306 MySQL, 5432 PostgreSQL, 8080 alternate HTTP |
| 49152–65535 | Ephemeral ports | Temporary source ports the kernel picks for outgoing connections |

The quick mapping between ports and service names lives in `/etc/services` (section 02), but every
administrator eventually memorises the common ones:

| Port | Protocol | Service |
|---:|---|---|
| 20, 21 | TCP | FTP data / control |
| 22 | TCP | SSH |
| 25 | TCP | SMTP mail transfer |
| 53 | TCP and UDP | DNS |
| 67, 68 | UDP | DHCP server / client |
| 80 | TCP | HTTP |
| 110 | TCP | POP3 |
| 123 | UDP | NTP time |
| 143 | TCP | IMAP |
| 443 | TCP | HTTPS |
| 3306 | TCP | MySQL / MariaDB |
| 3389 | TCP | RDP |
| 5432 | TCP | PostgreSQL |
| 6379 | TCP | Redis |

An **endpoint** is just an address plus a port. Modern tools write it with a colon, and IPv6
addresses in square brackets:

```text
192.0.2.10:443          IPv4 address 192.0.2.10, port 443
[2001:db8::10]:443      IPv6 address in brackets, port 443
:8080                   all local addresses, port 8080 (a listening socket)
127.0.0.1:631           loopback only, port 631
```

A small `awk` script shows how a column of `address:port` endpoints splits apart:

```transcript
$ printf '192.0.2.10:443\n198.51.100.7:8080\n203.0.113.5:53\n' > endpoints.txt
$ awk -F: '{ print "host=" $1 " port=" $2 }' endpoints.txt
host=192.0.2.10 port=443
host=198.51.100.7 port=8080
host=203.0.113.5 port=53
```

Port numbers are just integers in a range, and validating them is a common scripting task:

```transcript
$ printf '22\n443\n70000\n0\n-1\n' | awk '$1 >= 1 && $1 <= 65535 { print $1 " valid" } $1 < 1 || $1 > 65535 { print $1 " invalid" }'
22 valid
443 valid
70000 invalid
0 invalid
-1 invalid
```

:::note "Port 0 is not a service port"
Port **0** is reserved and means "let the kernel pick a free port" when a program asks to listen;
a client cannot connect to port 0. Valid service and client port numbers for this lab are
**1–65535**. Also remember that both sides of a connection use ports: the server listens on 443,
the client uses a random ephemeral port such as 51234 as its source.
:::

## TCP and UDP in two sentences each

- **TCP** (Transmission Control Protocol) is connection-oriented and reliable: a three-way handshake
  (`SYN`, `SYN-ACK`, `ACK`) opens the connection, every byte is acknowledged or retransmitted, and
  data arrives in order. HTTP, SSH, SMTP and databases use TCP.
- **UDP** (User Datagram Protocol) is connectionless and best-effort: datagrams may be lost,
  duplicated or reordered and there is no handshake. DNS queries, DHCP, NTP and video streaming use
  UDP because speed and low overhead matter more than guaranteed delivery.

The **socket** is the programming interface to both: a program creates a socket, binds it to an
address and port, and either listens (server) or connects (client). When an incoming TCP connection
is accepted the server gets a *new* socket for it, so one listener can serve thousands of clients.

## Names: DNS

Humans remember `www.example.com`, not `203.0.113.10`. **DNS** (the Domain Name System) is a
distributed hierarchical database that translates names into records. The most important record
types:

| Type | Maps a name to | Example use |
|---|---|---|
| `A` | an IPv4 address | `www.example.com` → `203.0.113.10` |
| `AAAA` | an IPv6 address | IPv6-capable hosts |
| `CNAME` | another name (an alias) | `ftp.example.com` → `www.example.com` |
| `MX` | a mail exchanger with a preference number | `example.com` mail goes to `mail.example.com` |
| `TXT` | free-form text | SPF, DKIM and domain-verification records |
| `NS` | an authoritative name server for the zone | who answers for `example.com` |
| `PTR` | a name for an IP address (reverse lookup) | `dig -x 203.0.113.10` |

A name is read **right to left**: `web1.lab.example.com` is host `web1` in the `lab` subdomain of
`example.com`, and the root is the invisible dot at the end (`example.com.`). A **resolver** is the
library or server that answers a lookup: it checks local files first (section 02) and may then ask
a DNS server listed in `/etc/resolv.conf`. Section 03 shows the tools that query DNS directly.

## HTTP: a request and a response

**HTTP** (HyperText Transfer Protocol) is a text protocol carried over TCP (or over TLS for HTTPS,
usually on port 443). A client sends a request line, headers, a blank line and optionally a body:

```text
GET /status HTTP/1.1
Host: www.example.com
User-Agent: curl/8.5.0
Accept: */*
```

The server answers with a status line, headers, a blank line and a body:

```text
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: 15

{"status":"ok"}
```

The status code's first digit tells you who is responsible for the outcome:

| Class | Meaning | Examples |
|---|---|---|
| `2xx` | Success | `200 OK`, `201 Created`, `204 No Content` |
| `3xx` | Redirection | `301 Moved Permanently`, `302 Found`, `304 Not Modified` |
| `4xx` | Client error — the request is wrong | `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found` |
| `5xx` | Server error — the server failed | `500 Internal Server Error`, `502 Bad Gateway`, `503 Service Unavailable` |

Section 05 turns this into `curl` commands: `-I` for headers only, `-i` to include headers, `-s`
for silence, `-o` to save the body, and `-w '%{http_code}'` to print just the status.

## The layer picture

You do not need the full OSI model for this lab, but a rough stack helps you choose the right
tool when something fails:

| Layer | What it does | Address | Tools in this module |
|---|---|---|---|
| Application | HTTP, DNS, SSH, SMTP | names / URLs | `curl`, `dig`, `nc` |
| Transport | TCP / UDP, ports, reliability | IP + port | `ss`, `nc`, `nc -z` |
| Internet | IP routing between networks | IP address | `ping`, `ip route`, `traceroute` |
| Link | Ethernet, Wi-Fi, ARP | MAC address | `ip addr`, `ip link` |

When a command fails, ask which layer is broken: is the name resolved (DNS)? Is the address
reachable (IP)? Is the port open (TCP/UDP)? Does the application answer (HTTP)? Sections 02–06
follow exactly that order.

:::exam "Exam tip — the vocabulary questions"
Short-answer questions from this area are definitional: *"What is an IP address?"*, *"Differentiate
TCP and UDP"*, *"What is a port?"*, *"List four DNS record types"*, *"What does HTTP status 404
mean?"*, *"What is the loopback address?"*. Write the layer, a one-line definition and one example
each: TCP is connection-oriented and reliable (HTTP, SSH) while UDP is connectionless and
unreliable (DNS queries, streaming); port 80 is HTTP, 22 SSH, 443 HTTPS, 53 DNS; `127.0.0.1` is
localhost and never leaves the machine.
:::

:::mistake "Treating a DNS name as the machine itself"
`www.example.com` is a *label* that resolves to an address; the same name can point to a different
server tomorrow, and one server can host hundreds of names. When debugging, check both: does the
name resolve to the address you expect (`dig +short`), and is that address the one serving the
content (`curl -v`)? Changing `/etc/hosts` affects only your machine, not the rest of the world.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What does the loopback address `127.0.0.1` mean, and which range does it belong to?
2. Which port does HTTPS use by default, and which port does SSH use?
3. Name two differences between TCP and UDP, with one example protocol for each.
4. Which DNS record type maps a name to an IPv4 address? Which maps a domain to a mail server?
5. What do HTTP status classes 4xx and 5xx mean?
:::
