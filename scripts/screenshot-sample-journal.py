#!/usr/bin/env python3
"""Write a made-up Citta journal for the store screenshots (issue #169).

The output is a plain Citta export (version 1), so the app's own
Settings > Data > Import loads it. Every session, note and setting in it is
invented: the screenshots must not show anyone's real journal.

The journal covers the six weeks before --today, with a fixed random seed,
so the same date always gives the same journal.

Usage:
  scripts/screenshot-sample-journal.py OUT.json [--today YYYY-MM-DD]
"""

import argparse
import datetime as dt
import json
import random

NOTES = [
    "Breath settled after a few minutes.",
    "Mind wandered to work, came back each time.",
    "Quiet morning. Counted breaths to ten.",
    "Sleepy at first, clearer by the end.",
    "Noticed tension in the shoulders and let it go.",
    "Long exhale helped today.",
    "Birds outside. Used the sounds as the anchor.",
    "Short sit before lunch.",
    "Restless legs, stayed with it.",
    "Gratitude for a calm evening.",
    None,
    None,
    None,
]
TAGS = ["calm", "restless", "deep", "distracted"]
DURATIONS = [600, 600, 900, 900, 900, 1200, 1200, 1800]


def config():
    return {
        "timerMode": "countdown",
        "countdownDuration": 900,
        "bellStart": "bundled:bright_tibetan_bell",
        "bellEnd": "bundled:bell_meditation",
        "bellInterval": "bundled:singing_bell",
        "intervalDuration": 300,
        "intervalEnabled": False,
        "backgroundMusic": None,
        "calendarViewEnabled": True,
        "userName": None,
        "themeMode": "light",
        "language": "en",
        "colorPalette": "hoysala",
        "hasCompletedLanguageSelection": True,
        "hasCompletedFirstTimeSetup": True,
        "tags": TAGS,
        "quoteSources": [
            "subhashita",
            "yoga_sutras",
            "bhagavad_gita",
            "upanishads",
            "ramayana",
            "mahabharata",
        ],
    }


def sessions(today, rng):
    out = []
    for back in range(42, 0, -1):
        day = today - dt.timedelta(days=back)
        # A few missed days, but an unbroken streak over the last 9 days.
        if back > 9 and rng.random() < 0.18:
            continue
        sits = [(6, 30)]
        if rng.random() < 0.25:
            sits.append((19, 0))
        for hour, minute in sits:
            local = dt.datetime(day.year, day.month, day.day, hour,
                                minute + rng.randrange(0, 25))
            duration = rng.choice(DURATIONS)
            completed = rng.random() > 0.06
            out.append({
                "id": f"sample-{local:%Y%m%d%H%M}",
                "date": local.strftime("%Y-%m-%dT%H:%M:00.000"),  # phone-local time
                "duration": duration if completed else duration // 2,
                "timerMode": "countdown",
                "notes": rng.choice(NOTES),
                "tags": rng.sample(TAGS, rng.choice([0, 1, 1, 2])),
                "completedFully": completed,
            })
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("out")
    parser.add_argument("--today", type=dt.date.fromisoformat,
                        default=dt.date.today())
    args = parser.parse_args()
    rng = random.Random(169)
    data = {
        "version": 1,
        "exportDate": f"{args.today.isoformat()}T12:00:00.000Z",
        "config": config(),
        "sessions": sessions(args.today, rng),
        "userQuotes": [],
    }
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"{args.out}: {len(data['sessions'])} sessions")


if __name__ == "__main__":
    main()
