:::why "Two questions, two different tools"
When a server is unreachable, beginners type `ping` and stop. But "can I reach the address?" (ICMP,
the IP layer) and "does the name resolve?" (DNS) are separate questions, and a third — "does the
service answer on its port?" — comes after both. This section shows how to ask each question with
the right tool: `ping` for reachability, `dig`/`host`/`nslookup` for DNS names.
:::

## `ping` — is the address reachable?

`ping` sends **ICMP Echo Request** packets to an address (or a name, which it resolves first) and
waits for **Echo Reply** packets. It measures round-trip time and packet loss. It is the simplest
test of the IP layer.

```text
$ ping -c 4 192.0.2.10
PING 192.0.2.10 (192.0.2.10) 56(84) bytes of data.
64 bytes from 192.0.2.10: icmp_seq=1 ttl=64 time=0.412 ms
64 bytes from 192.0.2.10: icmp_seq=2 ttl=64 time=0.398 ms
64 bytes from 192.0.2.10: icmp_seq=3 ttl=64 time=0.401 ms
64 bytes from 192.0.2.10: icmp_seq=4 ttl=64 time=0.405 ms

--- 192.0.2.10 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3004ms
rtt min/avg/max/mdev = 0.398/0.404/0.412/0.005 ms
```

(Display-only example output. The real `ping` prints your latency, and on a network without that
machine it prints `100% packet loss`.)

| Option | Meaning |
|---|---|
| `-c N` | Send N packets and stop (without it `ping` runs until `Ctrl+C`) |
| `-W SECONDS` | Wait at most this long for each reply (GNU/Linux) |
| `-i SECONDS` | Interval between packets (default 1 second) |
| `-s BYTES` | Size of the payload (default 56 bytes, giving 64-byte packets) |
| `-4` / `-6` | Force IPv4 / IPv6 |
| `-q` | Quiet summary only |

The command exits **0** if at least one reply was received and non-zero otherwise, so
`ping -c 1 -W 2 HOST >/dev/null && echo up` works in scripts.

**Crucial caveat: ICMP may be blocked.** Many servers and firewalls drop ICMP Echo Request while
their web and SSH services work perfectly. `100% packet loss` from `ping` therefore means *"no ICMP
reply"*, not necessarily *"the host is down"*. Equally, a reply only proves the IP layer works; it
says nothing about whether port 443 is open. If `ping` fails, test the actual port with `nc -z` or
`curl` before concluding anything. Some minimal systems also lack `ping` or restrict it to
privileged users; in this lab's sandbox we do not rely on live ICMP at all.

:::note "ping a name vs ping an address"
`ping web1.example.com` first resolves the name through NSS (`/etc/hosts`, then DNS) and then sends
ICMP. If it prints `ping: web1.example.com: Name or service not known`, the failure is name
resolution, not reachability. Test `ping 192.0.2.10` directly to separate the two.
:::

## `dig` — the DNS swiss-army knife

`dig` (*domain information groper*, from BIND) sends a DNS query and prints the response in a
structured, script-friendly form. Unlike `ping` and `curl`, **`dig` asks DNS directly**: it does
not read `/etc/hosts` and ignores `/etc/nsswitch.conf`. That makes it the right tool to check what
DNS says, and the wrong tool to check what an application on your machine would resolve.

The general shape is `dig [@server] NAME [TYPE] [options]`:

```text
$ dig example.com A
; <<>> DiG 9.18.30 <<>> example.com A
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 51234
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 0, ADDITIONAL: 1

;; QUESTION SECTION:
;example.com.                   IN      A

;; ANSWER SECTION:
example.com.            3600    IN      A       203.0.113.10

;; Query time: 14 msec
;; SERVER: 192.0.2.53#53(192.0.2.53) (UDP)
;; WHEN: Sat Dec 19 10:00:00 UTC 2026
;; MSG SIZE  rcvd: 56
```

That output is realistic but display-only; on your machine the server, timing and addresses will
differ. The parts that matter:

| Field | Meaning |
|---|---|
| `status: NOERROR` | The query succeeded; `NXDOMAIN` means the name does not exist, `SERVFAIL` means the server failed |
| `QUESTION SECTION` | What was asked |
| `ANSWER SECTION` | The records that answer it — the important part |
| `IN` | Class: Internet |
| `3600` | TTL in seconds — how long resolvers may cache the record |
| `SERVER: …#53` | Which DNS server answered |
| `A 203.0.113.10` | Record type and value |

### Options you will use every day

| Option | Effect |
|---|---|
| `+short` | Print only the answer values — perfect for scripts |
| `@SERVER` | Ask that DNS server instead of the ones in `/etc/resolv.conf` |
| `+noall +answer` | Print only the answer section |
| `A`, `AAAA`, `MX`, `TXT`, `NS`, `CNAME`, `SOA` | Record type to request (default `A`) |
| `-x ADDRESS` | Reverse lookup: address → name (PTR record) |
| `+trace` | Follow the delegation from the root servers |
| `+norecurse` | Ask without asking the server to recurse |

```text
# short answers for a script or a quick look
$ dig +short example.com
203.0.113.10
$ dig +short example.com MX
10 mail.example.com.

# ask a specific server
$ dig @192.0.2.53 example.com A +noall +answer
example.com.            3600    IN      A       203.0.113.10

# any record type
$ dig example.com TXT +short
"v=spf1 -all"
$ dig example.com NS +short
ns1.example.com.
ns2.example.com.

# reverse lookup is written with -x
$ dig -x 203.0.113.10 +short
example.com.
```

Notice the trailing **dot** on `example.com.`: DNS names are absolute when they end with the root
dot. Without the dot, the resolver may append a search domain from `/etc/resolv.conf` — which is
why `dig web1` can ask about `web1.lab.example.com` while `dig web1.` asks about `web1.` itself.

### Reading a saved `dig` answer with text tools

If you save `dig` output to a file (for a ticket, or in a lab fixture), it is just whitespace-
separated text, and records can be extracted with `awk`:

```transcript
$ printf 'www.example.com.\t300\tIN\tA\t192.0.2.80\nwww.example.com.\t300\tIN\tA\t192.0.2.81\nexample.com.\t3600\tIN\tMX\t10 mail.example.com.\nexample.com.\t3600\tIN\tTXT\t"v=spf1 -all"\n' > dig.out
$ awk '$4 == "A" { print $5 }' dig.out
192.0.2.80
192.0.2.81
$ awk '$4 == "MX" { print $5, $6 }' dig.out
10 mail.example.com.
$ awk -F'"' '/TXT/ { print $2 }' dig.out
v=spf1 -all
```

A name can legitimately have several `A` records (DNS round-robin or load balancing). In a lab
fixture, that is why the first `awk` prints two addresses.

## `host` and `nslookup` — shorter alternatives

Both query DNS and print a compact human-readable answer. `host` is the simplest; `nslookup` is
older and still common in interactive mode.

```text
$ host example.com
example.com has address 203.0.113.10
example.com mail is handled by 10 mail.example.com.

$ host -t mx example.com
example.com mail is handled by 10 mail.example.com.

$ host -t txt example.com
example.com descriptive text "v=spf1 -all"

$ host 203.0.113.10
10.113.0.203.in-addr.arpa domain name pointer example.com.

$ nslookup example.com
Server:         192.0.2.53
Address:        192.0.2.53#53

Non-authoritative answer:
Name:   example.com
Address: 203.0.113.10

$ nslookup -type=mx example.com 192.0.2.53
```

(All display-only examples.) `nslookup` can also be started with no arguments and used
interactively; type a name, get an answer, type `exit` to leave. `host` and `nslookup` differ from
`dig` in output format and options, not in what DNS they ask — all three ignore `/etc/hosts` unless
told otherwise (some `nslookup` builds consult the hosts file, so prefer `dig` or `getent` when the
distinction matters).

| Tool | Best for | Typical invocation |
|---|---|---|
| `dig` | scripting, any record type, choosing a server, detailed flags | `dig +short NAME TYPE`, `dig @SERVER NAME` |
| `host` | quick one-line answer | `host NAME`, `host -t mx NAME` |
| `nslookup` | interactive exploration, old tutorials | `nslookup NAME [SERVER]` |
| `getent hosts` | what the local system's NSS resolver would return, **including** `/etc/hosts` | `getent hosts NAME` |

`getent hosts web1.example.com` calls the same resolver libraries as `ping`, `curl` and `ssh`, so
if `dig` and `getent` disagree, the difference is usually `/etc/hosts` (or another NSS source).
On systems with systemd-resolved, `resolvectl query NAME` does the same job.

## A DNS troubleshooting routine

1. **Is it a name or an address problem?** Try the IP address directly in `curl` or `ping`. If the
   address works, focus on DNS; if not, go to routing/sections 04–06.
2. **What does DNS say?** `dig +short NAME` and `dig NAME` (check `status:`). `NXDOMAIN` means the
   name does not exist; an empty answer with `NOERROR` means the name exists but has no record of
   that type; `SERVFAIL` means the server could not answer — try `@192.0.2.53` to test a specific
   server.
3. **Which server is being asked?** The `SERVER:` line in `dig` shows the destination. Compare it
   with `/etc/resolv.conf`; on systemd-resolved machines it is the local stub.
4. **Is `/etc/hosts` overriding the answer?** `getent hosts NAME` includes it; `dig` does not.
   Check `/etc/nsswitch.conf` for the order.
5. **Is it a TTL/cache issue?** A record changed a minute ago may still be cached for its TTL
   (`3600` seconds). Asking the authoritative server directly with `@` bypasses caches; there is no
   need to "flush" DNS on other people's resolvers.
6. **Check the type.** A host with only an `AAAA` record has no `A` answer; a mail domain has `MX`,
   not `A`, on the domain itself.

:::mistake "dig works, application fails (or the reverse)"
`dig web1.example.com` returns `192.0.2.10` from DNS, but `ssh web1.example.com` goes to another
address — because `/etc/hosts` has an override and `dig` never looks at it (`hosts: files dns` puts
files first). The reverse also happens: `dig` returns `NXDOMAIN` while `ping web1` works, because
`web1` is only in `/etc/hosts`. Use `getent hosts NAME` to see what non-DNS-aware programs will
actually get, and use `dig` when you want to inspect DNS itself.
:::

:::mistake "ping fails, so the server must be down"
No ICMP reply can mean the host is down, a firewall is dropping ICMP, or the address is simply not
routed from where you are. On the public internet many hosts do not answer ping at all. Test the
service you actually care about (`nc -z HOST PORT`, `curl -I http://HOST/`, `ssh HOST`) before
declaring an outage.
:::

:::exam "Exam tip — ping and DNS tools"
Questions: *"What protocol does ping use?"* (ICMP echo request/reply), *"Why might ping fail while
the web server works?"* (ICMP blocked by a firewall), *"Which command queries DNS records
directly?"* (`dig`, also `host`/`nslookup`), *"What does `dig +short example.com MX` print?"*
(the MX preference and mail server), *"Differentiate `dig` and `getent hosts`"* (`dig` asks DNS and
ignores `/etc/hosts`; `getent` uses NSS and therefore `/etc/hosts` first). Mention that `ping`
tests reachability, not whether a service is listening on a port.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Which protocol and message types does `ping` use, and what does `-c 4` do?
2. Your `ping 192.0.2.10` shows 100% loss but `curl http://192.0.2.10/` works. Give one explanation.
3. What is the difference between `dig NAME` and `getent hosts NAME`?
4. Which `dig` options print only the answer values, and how do you ask a specific DNS server?
5. What do `status: NXDOMAIN` and `status: SERVFAIL` mean?
:::
