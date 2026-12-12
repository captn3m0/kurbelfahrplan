# /// script
# requires-python = ">=3.14"
# dependencies = [
#   "unidecode",
#   "beautifulsoup4",
# ]
# ///

"""
Fetch the 40c3 schedule from the CCC hub API and write:

source/schedule.json  [ID, SUMMARY, CATEGORY, LOCATION, DTSTART, DTEND, DAY, LANGS]
source/abstracts.json {ID: abstract}
source/qr/<ID>.png    QR code of the event URL (needs qrencode)
"""

import json
import shutil
import subprocess
import urllib.request
from datetime import datetime, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

from bs4 import BeautifulSoup
from unidecode import unidecode

URL = "https://api.events.ccc.de/congress/2026/schedule.json"
TZ = ZoneInfo("Europe/Berlin")
SOURCE = Path(__file__).resolve().parent.parent / "source"


def clean(text):
    text = BeautifulSoup(text or "", "html.parser").get_text(separator=" ")
    return " ".join(unidecode(text).split())


def fmt(dt):
    return dt.astimezone(TZ).strftime("%Y%m%dT%H%M%S")


def times(e):
    start = datetime.fromisoformat(e["date"])
    hours, minutes = map(int, e["duration"].split(":"))
    return start, start + timedelta(hours=hours, minutes=minutes)


def languages(e):
    return ",".join(sorted({x.strip().lower() for x in (e.get("language") or "").split(",") if x.strip()}))


def event_id(e):
    return e.get("code") or str(e["id"])


def abstract(e):
    parts = [clean(e.get("abstract")), clean(e.get("description"))]
    return "\n\n".join(p for p in parts if p)


def write_qr(path, url):
    subprocess.run(["qrencode", "-l", "L", "-s", "2", "-m", "1", "-o", str(path), url], check=True)


def main():
    req = urllib.request.Request(URL, headers={"User-Agent": "kurbelfahrplan"})
    with urllib.request.urlopen(req) as r:
        conference = json.load(r)["schedule"]["conference"]

    events, abstracts, urls = [], {}, {}
    for day in conference["days"]:
        for room, room_events in day["rooms"].items():
            for e in room_events:
                eid = event_id(e)
                start, end = times(e)
                events.append([
                    eid,
                    clean(e["title"]),
                    clean(e.get("track") or room),
                    clean(room),
                    fmt(start),
                    fmt(end),
                    day["index"],
                    languages(e),
                ])
                if text := abstract(e):
                    abstracts[eid] = text
                urls[eid] = e["url"]

    events.sort(key=lambda e: (e[4], e[0]))
    (SOURCE / "schedule.json").write_text(json.dumps(events, separators=(",", ":")))
    (SOURCE / "abstracts.json").write_text(json.dumps(abstracts, indent=1))

    qr_dir = SOURCE / "qr"
    about = qr_dir / "ABOUT.png"
    keep = about.read_bytes() if about.exists() else None
    shutil.rmtree(qr_dir, ignore_errors=True)
    qr_dir.mkdir()
    if keep:
        about.write_bytes(keep)
    for eid, url in urls.items():
        write_qr(qr_dir / f"{eid}.png", url)

    print(f"{len(events)} events, {len(abstracts)} abstracts, {len(urls)} QR codes")


if __name__ == "__main__":
    main()
