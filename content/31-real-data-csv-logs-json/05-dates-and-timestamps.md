:::why "Use UTC and ISO 8601, convert with date -d/@epoch and sort timestamps lexicographically"

Logs and reports constantly need time arithmetic. Use **UTC** and **ISO 8601** (`YYYY-MM-DDTHH:MM:SSZ`) whenever you generate timestamps: fixed-width UTC strings sort chronologically with plain `LC_ALL=C sort` and avoid timezone ambiguity. GNU `date` converts: `date -u -d '2026-10-10 10:00:00' +%s` gives Unix seconds, `date -u -d @1791626400 +%Y-%m-%dT%H:%M:%SZ` converts back, and `date -u +%Y%m%dT%H%M%SZ` makes a sortable filename label. `-d @0` anchors day zero for tests.

```transcript
$ date -u -d @0 +%Y-%m-%dT%H:%M:%SZ
1970-01-01T00:00:00Z
$ date -u -d '2026-10-10 10:00:00' +%s; date -u -d @1791626400 +%Y-%m-%dT%H:%M:%SZ
1791626400
2026-10-10T10:00:00Z
$ d1=$(date -u -d '2026-10-10 10:00:00' +%s); d2=$(date -u -d '2026-10-10 10:05:30' +%s); echo "elapsed=$((d2 - d1))s"
elapsed=330s
$ printf '2026-10-10T10:00:00Z\n2026-09-01T08:30:00Z\n2026-10-10T09:59:59Z\n' | LC_ALL=C sort | sed -n '1p;$p'
2026-09-01T08:30:00Z
2026-10-10T10:00:00Z
$ printf '2026-10-10T10:05:30Z\n' | sed 's/T/ /; s/Z$//' | { read -r d; date -u -d "$d" +%s; }
1791626730
$ TZ=UTC date -d @86400 +%Y-%m-%d
1970-01-02
```

GNU and BSD/macOS `date` differ: GNU uses `date -d STRING` and `date -d @EPOCH`; macOS uses `date -j -f FORMAT STRING` and `date -r EPOCH`. Put conversions in one helper function and test on both when portability matters. When validating timestamps, check the shape with a regex (`^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$`) and let `date` reject impossible dates such as February 30. Never rely on current wall-clock time in automated tests; pass fixed timestamps or anchors instead.
:::
