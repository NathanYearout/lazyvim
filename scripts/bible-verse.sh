#!/usr/bin/env bash

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/nvim-bible"
BOOKS_CACHE="$CACHE_DIR/rsv2ce-books.json"
mkdir -p "$CACHE_DIR"

# Cache the book list for 30 days
if [ ! -f "$BOOKS_CACHE" ] || [ "$(find "$BOOKS_CACHE" -mtime +30 2>/dev/null)" ]; then
  curl -s 'https://bolls.life/get-books/RSV2CE/' >"$BOOKS_CACHE" 2>/dev/null
fi

VERSE_JSON=$(curl -s 'https://bolls.life/get-random-verse/RSV2CE/' 2>/dev/null)

if [ -z "$VERSE_JSON" ]; then
  echo "Could not fetch verse."
  exit 1
fi

python3 -c "
import json, textwrap, os

verse = json.loads('''$VERSE_JSON''')
try:
    with open('$BOOKS_CACHE') as f:
        books = {b['bookid']: b['name'] for b in json.load(f)}
except Exception:
    books = {}

book_name = books.get(verse['book'], f'Book {verse[\"book\"]}')
ref = f'{book_name} {verse[\"chapter\"]}:{verse[\"verse\"]}'
text = verse['text'].strip()

# Account for dashboard indent (8) when calculating available width
indent = 8
try:
    cols = os.get_terminal_size().columns
except OSError:
    cols = 50
usable = cols - indent
wrap_width = max(usable, 30)

wrapped = textwrap.fill(text, width=wrap_width)
for line in wrapped.splitlines():
    print(line.center(usable))
print()
print(f'— {ref} (RSV2CE)'.center(usable))
"
