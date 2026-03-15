#!/usr/bin/env python3
"""
Fetch artwork URLs for tracks in assets/fakedata/tracks.json using MusicBrainz
and Cover Art Archive APIs (no API keys required).

Usage: python scripts/fetch_track_artwork.py
"""

import json
import urllib.request
import urllib.parse
import ssl
from pathlib import Path
from typing import Optional

# Artist name overrides for better MusicBrainz matching (artistId -> display name)
ARTIST_NAMES = {
    "kendrick-lamar": "Kendrick Lamar",
    "tame-impala": "Tame Impala",
    "djo": "Djo",
    "pinkpantheress-zara-larsson": "PinkPantheress",
    "olivia-dean": "Olivia Dean",
    "mall-grab": "Mall Grab",
    "dave-tems": "Dave",
    "yeat-esdeekid": "Yeat",
    "baby-keem-kendrick-lamar": "Baby Keem",
    "marvin-gaye": "Marvin Gaye",
    "the-marias": "The Marías",
    "bella-kay": "Bella Kay",
    "ewan-mcvicar": "Ewan McVicar",
    "charli-xcx": "Charli XCX",
    "ella-langley": "Ella Langley",
    "blackpink": "BLACKPINK",
    "snail-mail": "Snail Mail",
    "mitski": "Mitski",
    "fontaines-dc": "Fontaines D.C.",
    "amyl-and-the-sniffers": "Amyl and the Sniffers",
    "paolo-nutini": "Paolo Nutini",
    "brent-faiyaz": "Brent Faiyaz",
    "floating-points": "Floating Points",
    "ayra-starr": "Ayra Starr",
    "txc-davido-shoday": "TXC",
    "chella": "Chella",
    "hearts2hearts": "Hearts2Hearts",
    "ive": "IVE",
    "dj-japa-nk": "DJ Japa",
    "peso-pluma": "Peso Pluma",
    "gims-la-mano-19": "Gims",
    "patrice-rushen": "Patrice Rushen",
    "elkin-nelson": "Elkin & Nelson",
    "thompson-twins": "Thompson Twins",
    "the-viceroys": "The Viceroys",
    "sade": "Sade",
    "bjork": "Björk",
    "neneh-cherry": "Neneh Cherry",
    "luke-combs": "Luke Combs",
    "confidence-man": "Confidence Man",
    "ninajirachi": "Ninajirachi",
    "emma-louise-flume": "Emma Louise",
    "anotr": "ANOTR",
    "a-g-cook": "A. G. Cook",
    "ledbyher": "Led By Her",
    "kylie-minogue": "Kylie Minogue",
    "mylo": "Mylo",
    "young-fathers": "Young Fathers",
    "brian-fallon": "Brian Fallon",
    "sticky": "Sticky",
    "bts": "BTS",
}

# Manual release MBIDs when auto-search returns releases without cover art
RELEASE_OVERRIDES = {
    "end-of-beginning": "0c73a571-e88d-4c2c-96ab-32dca9bc0ce9",  # Djo - DECIDE
    "distant-lover": "21cf4da2-8b30-4acd-b69a-87da9fa76227",  # Marvin Gaye - Let's Get It On
    "answer-love-myself": "0e791714-b3e3-4daf-bb00-ac1926597cd7",  # BTS - LOVE YOURSELF Answer
    "share-the-house": "64bfea34-dc6a-4739-86a1-34a8b500cae0",  # Ewan McVicar - Share the House
    "im-cake": "a628b4d8-dced-43dd-acb4-52555c04c560",  # Confidence Man - Tilt
    "made-it-on-your-own": "1b5b1480-61bc-4217-bc90-271327373e75",  # Yeat - 2093
    "choosing-texas": "9cd8ebb9-935f-4963-8e36-568e9da9d4ff",  # Ella Langley - Choosin' Texas
}


def search_recordings(artist: str, track: str, track_id: str = "") -> list:
    """Search MusicBrainz for recordings and return list of release MBIDs."""
    mbids = []
    for query_str in [
        f'"{track}" AND artist:"{artist}"',
        f'recording:"{track}"',
    ]:
        query = urllib.parse.quote(query_str)
        url = f"https://musicbrainz.org/ws/2/recording/?query={query}&fmt=json&limit=10"
        req = urllib.request.Request(url, headers={"User-Agent": "MusiVest/1.0"})
        ctx = ssl.create_default_context()
        try:
            with urllib.request.urlopen(req, timeout=10, context=ctx) as resp:
                data = json.loads(resp.read().decode())
                for rec in data.get("recordings", []):
                    for r in rec.get("releases", []):
                        rid = r.get("id")
                        if rid and rid not in mbids:
                            mbids.append(rid)
                if mbids:
                    break
        except Exception:
            pass
    # Check manual overrides first
    if track_id and track_id in RELEASE_OVERRIDES:
        return [RELEASE_OVERRIDES[track_id]] + mbids
    return mbids


def get_cover_art(mbid: str) -> Optional[str]:
    """Fetch front cover URL from Cover Art Archive."""
    url = f"https://coverartarchive.org/release/{mbid}"
    req = urllib.request.Request(url, headers={"User-Agent": "MusiVest/1.0"})
    ctx = ssl.create_default_context()
    try:
        with urllib.request.urlopen(req, timeout=10, context=ctx) as resp:
            data = json.loads(resp.read().decode())
            images = data.get("images", [])
            for img in images:
                if img.get("front"):
                    thumb = img.get("thumbnails", {}).get("large")
                    return thumb or img.get("image")
            if images:
                img = images[0]
                thumb = img.get("thumbnails", {}).get("large")
                return thumb or img.get("image")
    except Exception as e:
        print(f"  Cover Art error: {e}")
    return None


def main():
    script_dir = Path(__file__).parent
    project_root = script_dir.parent
    tracks_path = project_root / "assets" / "fakedata" / "tracks.json"

    with open(tracks_path) as f:
        tracks = json.load(f)

    updated = 0
    for i, t in enumerate(tracks):
        track_name = t["trackName"]
        artist_id = t["artistId"]
        artist = ARTIST_NAMES.get(artist_id, artist_id.replace("-", " ").title())
        if t.get("artworkUrl"):
            print(f"[{i+1}/{len(tracks)}] {track_name} - already has artwork")
            continue
        print(f"[{i+1}/{len(tracks)}] {track_name} by {artist}...", end=" ")
        mbids = search_recordings(artist, track_name, t.get("id", ""))
        if not mbids:
            print("no release found")
            continue
        url = None
        for mbid in mbids:
            url = get_cover_art(mbid)
            if url:
                break
        if url:
            t["artworkUrl"] = url.replace("http://", "https://")
            updated += 1
            print("OK")
        else:
            print("no cover art")

    with open(tracks_path, "w") as f:
        json.dump(tracks, f, indent=2)

    print(f"\nUpdated {updated} tracks with artwork URLs.")


if __name__ == "__main__":
    main()
