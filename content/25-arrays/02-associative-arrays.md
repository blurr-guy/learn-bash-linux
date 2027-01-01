:::why "Maps keyed by arbitrary strings, declared with declare -A"

An associative array maps string keys to string values. Before first use declare it with `declare -A map=()` or `declare -A map=([k1]=v1 [k2]=v2)`. Read with `${map[key]}`, assign with `map[key]=value`, test membership with `[[ -v map[key] ]]` or `${map[key]+set}`, list keys with `"${!map[@]}"`, and remove one entry with `unset 'map[key]'`. Iteration order of keys is unspecified, so sort when order matters.

```transcript
$ declare -A sites=([db]=192.0.2.10 [web]=192.0.2.20); echo "${sites[web]}"
192.0.2.20
$ for k in db web; do echo "$k=${sites[$k]}"; done
db=192.0.2.10
web=192.0.2.20
$ [[ -v sites[db] ]] && echo has-db; [[ -v sites[mail] ]] || echo no-mail
has-db
no-mail
$ sites[cache]=192.0.2.30; printf '%s\n' "${!sites[@]}" | LC_ALL=C sort | tr '\n' ' '; echo
cache db web 
```

Subscripts are expanded like arithmetic or strings depending on context; quote keys that contain spaces inside the subscript (`"${map["$key"]}"`). `unset 'map[key]'` needs quotes so the shell does not expand the key. Associative arrays require Bash 4 or newer. Use them for counters, lookups and seen-sets; an indexed array is simpler when keys are integers or ordered values.
:::
