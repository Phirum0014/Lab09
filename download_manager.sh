#!/usr/bin/env bash
# download_manager.sh
# Organizes current directory files into folders by extension.
# Usage: ./download_manager.sh      (run in the folder to organize)
# Optional dry-run: ./download_manager.sh -n

set -euo pipefail

DRYRUN=0
if [[ "${1:-}" == "-n" || "${1:-}" == "--dry-run" ]]; then
  DRYRUN=1
  echo "Dry run: no files will be moved."
fi

scriptname="$(basename "$0")"

# Use find to safely handle names with spaces/newlines
find . -maxdepth 1 -type f -print0 | while IFS= read -r -d '' filepath; do
  # strip leading ./ from find
  file="${filepath#./}"
  # skip the script itself
  if [[ "$file" == "$scriptname" ]]; then
    continue
  fi

  base="$(basename "$file")"

  # Decide extension
  if [[ "$base" == .* && "$base" != *.* ]]; then
    ext="no_extension"
  elif [[ "$base" != *.* ]]; then
    ext="no_extension"
  else
    ext="${base##*.}"
    # lower-case
    ext="$(tr '[:upper:]' '[:lower:]' <<<"$ext")"
    # sanitize: if ext empty, use no_extension
    [[ -z "$ext" ]] && ext="no_extension"
  fi

  destdir="./$ext"
  if [[ $DRYRUN -eq 1 ]]; then
    echo "Would move: '$file' -> '$destdir/'"
    continue
  fi

  mkdir -p "$destdir"

  # if a file with same name exists in destination, append timestamp
  if [[ -e "$destdir/$base" ]]; then
    timestamp=$(date +%s)
    if [[ "$base" == *.* ]]; then
      name_part="${base%.*}"
      ext_part="${base##*.}"
      newname="${name_part}_${timestamp}.${ext_part}"
    else
      newname="${base}_${timestamp}"
    fi
    mv -- "$file" "$destdir/$newname"
    echo "Moved '$file' -> '$destdir/$newname' (name conflict)"
  else
    mv -- "$file" "$destdir/"
    echo "Moved '$file' -> '$destdir/'"
  fi
done

echo "Done."
