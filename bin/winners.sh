#!/bin/bash
# List all the players who have played, with the prize won, ordered by play time
# Usage: bin/winners.sh [--csv]   (--csv: print CSV instead of a table)
cd "$(dirname "$0")/../data/active_players" || exit 1

if ! command -v jq &> /dev/null; then
    echo "⚠️  Error: 'jq' is not installed."
    exit 1
fi

shopt -s nullglob
FILES=(*.json)
if [ ${#FILES[@]} -eq 0 ]; then
    echo "❌ No players have played yet." >&2
    exit 1
fi

# Times in the local timezone (TZ, default Europe/Rome as in .env.example)
export TZ="${TZ:-Europe/Rome}"

FILTER='select(.hasPlayed)
    | [(.playedAt | sub("\\.[0-9]+Z$"; "Z") | fromdate | localtime | strftime("%Y-%m-%d %H:%M:%S")),
       .vatNumber, .name, .email, .prize]'

if [ "$1" = "--csv" ]; then
    echo "date,vat_number,partner,email,prize"
    jq -r "$FILTER | @csv" "${FILES[@]}" | sort
else
    {
        printf 'DATE\tVAT NUMBER\tPARTNER\tEMAIL\tPRIZE\n'
        jq -r "$FILTER | @tsv" "${FILES[@]}" | sort
    } | column -t -s $'\t'
    echo
    echo "🎁 $(jq -s 'map(select(.hasPlayed)) | length' "${FILES[@]}") winners"
fi
