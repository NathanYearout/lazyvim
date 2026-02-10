#!/usr/bin/env bash
# Fetch a random Bible verse from the RSV2CE via bolls.life API

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/nvim-bible"
BOOKS_CACHE="$CACHE_DIR/rsv2ce-books.json"
mkdir -p "$CACHE_DIR"

# Cache the book list for 30 days
if [ ! -f "$BOOKS_CACHE" ] || [ "$(find "$BOOKS_CACHE" -mtime +30 2>/dev/null)" ]; then
  curl -s 'https://bolls.life/get-books/RSV2CE/' > "$BOOKS_CACHE" 2>/dev/null
fi

VERSE_JSON=$(curl -s 'https://bolls.life/get-random-verse/RSV2CE/' 2>/dev/null)

if [ -z "$VERSE_JSON" ]; then
  echo "Could not fetch verse."
  exit 1
fi

python3 -c "
import json, textwrap, sys

verse = json.loads('''$VERSE_JSON''')
try:
    with open('$BOOKS_CACHE') as f:
        books = {b['bookid']: b['name'] for b in json.load(f)}
except Exception:
    books = {}

book_name = books.get(verse['book'], f'Book {verse[\"book\"]}')
ref = f'{book_name} {verse[\"chapter\"]}:{verse[\"verse\"]}'
text = verse['text'].strip()

# Wrap to 60 chars for a nice dashboard look
wrapped = textwrap.fill(text, width=60)
print(wrapped)
print()
print(f'  — {ref} (RSV2CE)')
"
