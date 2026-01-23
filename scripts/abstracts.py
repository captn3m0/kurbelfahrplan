# /// script
# requires-python = ">=3.14"
# dependencies = [
#   "unidecode",
#   "beautifulsoup4"
# ]
# ///

import json
import re
import sys
import os
from unidecode import unidecode
from bs4 import BeautifulSoup
import urllib.request


URL = "https://bo.sojourner.rocks/conferences/fosdem-2026.json"
OUTPUT_FILE = 'source/abstracts.json'

try:
    with urllib.request.urlopen(URL) as response:
        data = json.load(response)
    
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=4)
        
except Exception as e:
    sys.stderr.write(f"Error: {e}\n")
    sys.exit(1)

def clean_text(text):
    # Strip HTML and decode entities using BS4
    text = BeautifulSoup(text, "html.parser").get_text(separator=" ")
    # Convert to nearest ASCII representation
    text = unidecode(text)
    # Normalize whitespace
    return " ".join(text.split())

abstracts = {}

for event in data.get('events', []):
    abstract = event.get('abstract')
    if not abstract:
        continue

    event_id = None
    for link in event.get('links', []):
        href = link.get('href', '')
        if 'pretalx.fosdem.org' in href and '/talk/' in href:
            # Extract ID from URL
            match = re.search(r'/talk/([A-Z0-9]+)/', href, re.IGNORECASE)
            if match:
                event_id = match.group(1)
                break
    
    if event_id:
        abstracts[event_id] = clean_text(abstract)

# Ensure output directory exists if needed
os.makedirs(os.path.dirname(OUTPUT_FILE), exist_ok=True)

with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
    json.dump(abstracts, f, indent=4)

print(f"Generated {OUTPUT_FILE} with {len(abstracts)} abstracts")