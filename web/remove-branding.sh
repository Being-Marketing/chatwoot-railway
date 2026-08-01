#!/usr/bin/env bash
set -euo pipefail

# remove-branding.sh
# Safely remove "Powered by Chatwoot" branding from files at container start.
# This script makes backups under /tmp and replaces common branding keys/phrases.

# Directories to search. These cover common Chatwoot layouts inside the container.
SEARCH_DIRS=(/app /usr/src/app /opt/chatwoot /usr/local/bundle /var/www /)

TIMESTAMP=$(date +%s)
BACKUP_DIR="/tmp/branding_backup_${TIMESTAMP}"
mkdir -p "${BACKUP_DIR}"

echo "Removing 'Powered by Chatwoot' branding (backup -> ${BACKUP_DIR})..."

# Phrase to remove and JSON keys that commonly hold branding text
PHRASE="Powered by Chatwoot"
JSON_KEYS=("POWERED_BY" "BRANDING_TEXT")

# Find files that contain the phrase (exclude common noisy dirs)
files_found=()
while IFS= read -r -d '' f; do
  files_found+=("$f")
done < <(grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=tmp --exclude-dir=log --binary-files=without-match "${PHRASE}" "${SEARCH_DIRS[@]}" 2>/dev/null || true)

if [ ${#files_found[@]} -eq 0 ]; then
  echo "No files found containing '${PHRASE}'."
else
  for f in "${files_found[@]}"; do
    echo "Backing up: $f"
    mkdir -p "$(dirname "${BACKUP_DIR}${f}")"
    cp --preserve=mode,timestamps "$f" "${BACKUP_DIR}${f}" || true

    # If it's JSON, replace the key value with empty string where applicable
    if [[ "$f" =~ \.json$ ]]; then
      for key in "${JSON_KEYS[@]}"; do
        sed -i -E "s/(\"${key}\"[[:space:]]*:[[:space:]]*)\"${PHRASE}\"/\\1\"\"/g" "$f" || true
      done
      # Also remove any literal occurrences
      sed -i -E "s/${PHRASE}//g" "$f" || true
    else
      # General safe plain-text replacement for other file types (.js, .css, compiled assets)
      sed -i -E "s/${PHRASE}//g" "$f" || true
    fi
  done
  echo "Replacements complete."
fi

# Remove empty inline elements that may have been left behind (conservative)
for d in "${SEARCH_DIRS[@]}"; do
  while IFS= read -r -d '' hf; do
    sed -i -E 's/<(a|span)[^>]*>[[:space:]]*<\/(a|span)>//g' "$hf" || true
  done < <(find "$d" -type f \( -name '*.html' -o -name '*.js' -o -name '*.jsx' -o -name '*.tsx' -o -name '*.erb' \) -print0 2>/dev/null || true)
done

echo "Branding removal script finished. Backups saved at ${BACKUP_DIR}."

# Exec the original command so the container proceeds to start normally
exec "$@"
