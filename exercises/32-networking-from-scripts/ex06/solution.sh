#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: mesh-check.sh CATALOG DIR" >&2; exit 2; fi
catalog=$1
dir=$2
if [ ! -f "$catalog" ] || [ ! -r "$catalog" ]; then printf 'mesh-check.sh: cannot read catalog: %s\n' "$catalog" >&2; exit 1; fi
if [ ! -d "$dir" ]; then printf 'mesh-check.sh: not a directory: %s\n' "$dir" >&2; exit 1; fi
if ! jq -e '
def ident: type == "string" and test("^[A-Za-z0-9][A-Za-z0-9._-]*$");
def octet: type == "string" and test("^(0|[1-9][0-9]{0,2})$") and (tonumber <= 255);
def docip:
  split(".") as $p
  | ($p | length) == 4
    and (($p[0] + "." + $p[1] + "." + $p[2]) == "192.0.2"
      or ($p[0] + "." + $p[1] + "." + $p[2]) == "198.51.100"
      or ($p[0] + "." + $p[1] + "." + $p[2]) == "203.0.113")
    and ($p[3] | octet);
type == "array"
and all(.[]; type == "object"
  and (.name | ident)
  and (.file | ident)
  and (.host | type == "string" and docip)
  and (.port | type == "number" and . == floor and . >= 1 and . <= 65535))
and ((map(.name) | length) == (map(.name) | unique | length))
' "$catalog" >/dev/null 2>&1; then
  printf 'mesh-check.sh: invalid catalog: %s\n' "$catalog" >&2
  exit 1
fi
resp=$(mktemp)
trap 'rm -f -- "$resp"' EXIT
ok=0
fail=0
while IFS=$'\t' read -r name host port file; do
  url="file://$PWD/$dir/$file"
  st=fail
  if curl -fsS --connect-timeout 3 --max-time 5 -o "$resp" "$url" 2>/dev/null \
    && jq -e --arg name "$name" 'type == "object" and .service == $name and (.status == "ok" or .status == "degraded")' "$resp" >/dev/null 2>&1; then
    st=$(jq -r '.status' "$resp")
    ok=$((ok + 1))
  else
    fail=$((fail + 1))
  fi
  printf 'check %s http://%s:%s status=%s\n' "$name" "$host" "$port" "$st"
done < <(jq -r 'sort_by(.name)[] | [.name, .host, (.port | tostring), .file] | @tsv' "$catalog" | LC_ALL=C sort -t $'\t' -k1,1)
printf 'ok=%d fail=%d\n' "$ok" "$fail"
[ "$fail" -eq 0 ]
