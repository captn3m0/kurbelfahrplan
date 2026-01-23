# /// script
# requires-python = ">=3.14"
# dependencies = [
#   "unidecode",
# ]
# ///


"""
Fetch FOSDEM 2026 schedule and convert to compact JSON format.
Zero dependencies - uses only Python stdlib.

Output format: Array of arrays, each event is:
[ID, SUMMARY, CATEGORY, LOCATION, DTSTART, DTEND]

ID is extracted from URL: https://fosdem.org/2026/schedule/event/L3BK7S-... -> L3BK7S
"""

import urllib.request
import json
import re
import ssl
from pathlib import Path
import functools


def fetch_ics(url):
    """Fetch ICS file from URL."""
    # Create SSL context that doesn't verify (for simplicity)
    ctx = ssl.create_default_context()

    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, context=ctx) as response:
        return response.read().decode("utf-8")

from unidecode import unidecode






def parse_ics_line(line):
    """Parse a single ICS line into key, value."""
    # Handle lines with parameters like DTSTART;TZID=Europe-Brussels:20260201T090000
    if ":" not in line:
        return None, None

    colon_pos = line.index(":")
    key_part = line[:colon_pos]
    value = line[colon_pos + 1:]

    # Extract just the key name (before any semicolon)
    if ";" in key_part:
        key = key_part[:key_part.index(";")]
    else:
        key = key_part

    return key, value


def extract_event_id(url):
    """Extract event ID from URL like /event/L3BK7S-something/ -> L3BK7S"""
    match = re.search(r"/event/([^-/]+)-", url)
    if match:
        return match.group(1)
    return None

@functools.cache
def clean_string(str):
    return unidecode(str)

def parse_ics(content):
    """Parse ICS content and return list of events."""
    events = []
    current_event = None

    for line in content.splitlines():
        line = line.strip()

        if line == "BEGIN:VEVENT":
            current_event = {}
        elif line == "END:VEVENT":
            if current_event:

                def fix_location(location):
                    if '(' in location:
                        return location.split('(')[0].strip()
                    return location
                # Only include events with a valid ID
                if current_event.get("ID"):
                    # Format: [ID, SUMMARY, CATEGORIES, LOCATION, DTSTART, DTEND]
                    event_array = [
                        current_event.get("ID", ""),
                        clean_string(current_event.get("SUMMARY", "")),
                        clean_string(current_event.get("CATEGORIES", "")),
                        clean_string(fix_location(current_event.get("LOCATION", ""))),
                        current_event.get("DTSTART", ""),
                        current_event.get("DTEND", ""),
                    ]
                    events.append(event_array)
            current_event = None
        elif current_event is not None:
            key, value = parse_ics_line(line)
            if key and value:
                if key == "URL":
                    event_id = extract_event_id(value)
                    if event_id:
                        current_event["ID"] = event_id
                elif key in ("SUMMARY", "CATEGORIES", "LOCATION", "DTSTART", "DTEND"):
                    current_event[key] = value

    return events


def main():
    script_dir = Path(__file__).parent
    project_dir = script_dir.parent
    output_file = project_dir / "source" / "schedule.json"

    url = "https://fosdem.org/2026/schedule/ical"

    print(f"Fetching {url}...")
    content = fetch_ics(url)
    print(f"Downloaded {len(content)} bytes")

    print("Parsing ICS...")
    events = parse_ics(content)
    print(f"Parsed {len(events)} events")

    # Sort by DTSTART (index 4)
    events.sort(key=lambda e: e[4])

    print(f"Writing to {output_file}...")
    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(events, f, separators=(",", ":"))

    file_size = output_file.stat().st_size
    print(f"Done! Output: {file_size} bytes ({file_size / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
