#!/usr/bin/env bash
# Usage: fetch.sh [-f] PAGE...
#   PAGE: Plot | ref/Plot | guide/NeuralNetworks | https://reference.wolfram.com/language/ref/Plot.html (or .en.md)
#   -f  re-download even if cached
# Downloads the markdown version of each page into ../cache/<uri>.en.md and prints the cache path.
# Exits non-zero if any page has no markdown version (e.g. resource functions, some workflows).

cache_dir="$(cd "$(dirname "$0")/.." && { pwd -W 2>/dev/null || pwd; })/cache"
force=0
[ "$1" = "-f" ] && { force=1; shift; }
[ $# -eq 0 ] && { sed -n '2,6p' "$0"; exit 1; }

status=0
for page in "$@"; do
	uri="${page#*reference.wolfram.com/language/}"
	uri="${uri%.html}"; uri="${uri%.en.md}"
	[[ "$uri" != */* ]] && uri="ref/$uri"
	file="$cache_dir/$uri.en.md"

	if [ $force -eq 1 ] || [ ! -s "$file" ]; then
		mkdir -p "$(dirname "$file")"
		tmp="$file.tmp"
		if curl -sSfL "https://reference.wolfram.com/language/$uri.en.md" -o "$tmp" && head -1 "$tmp" | grep -q '^---'; then
			mv "$tmp" "$file"
		else
			rm -f "$tmp"
			echo "FAILED: $uri (no markdown page at https://reference.wolfram.com/language/$uri.en.md)" >&2
			status=1; continue
		fi
	fi
	echo "$file"
done
exit $status
