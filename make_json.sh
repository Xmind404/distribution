#!/bin/bash
#
# Write athena.json, the file the Updater app downloads, for an OTA zip.
#
# Usage: ./make_json.sh <lineage-...-athena.zip> <download URL of that zip>
#
set -e

if [ $# -ne 2 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 <OTA zip> <download URL>" >&2
    exit 1
fi

zip=$1
url=$2
out=$(dirname "$(readlink -f "$0")")/athena.json

# lineage-22.2-20261212-UNOFFICIAL-athena.zip
filename=$(basename "$zip")
IFS=- read -r _ version _ romtype device <<< "${filename%.zip}"
if [ "$device" != athena ]; then
    echo "Unexpected file name: $filename" >&2
    exit 1
fi

# The build date: the Updater only offers builds newer than the installed one
datetime=$(unzip -p "$zip" META-INF/com/android/metadata | sed -n 's/^post-timestamp=//p')
if [ -z "$datetime" ]; then
    echo "No build date in $filename" >&2
    exit 1
fi

cat > "$out" <<JSON
{
  "response": [
    {
      "datetime": $datetime,
      "filename": "$filename",
      "id": "$(sha256sum "$zip" | cut -d ' ' -f 1)",
      "romtype": "$romtype",
      "size": $(stat -Lc %s "$zip"),
      "url": "$url",
      "version": "$version"
    }
  ]
}
JSON

cat "$out"
