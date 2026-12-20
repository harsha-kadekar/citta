#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# dependencies = ["imageio-ffmpeg==0.6.0"]
# ///
"""Evens out the loudness of the bundled bells (issue #201) and trims silent
starts (issue #204).

Usage:
  uv run scripts/even-bell-loudness.py          # rebuild the bells and manifest
  uv run scripts/even-bell-loudness.py --check  # re-measure the committed bells
  Add --originals DIR for bells whose original isn't in git history.

Every bell is brought to the same loudness at its loudest 0.4 seconds (EBU R128
momentary maximum), measured on a mono mix, as a single phone speaker plays it.
Bells whose peaks would then distort go through a limiter.

The bells are always rebuilt from the original recordings in git history, never
from already processed files, so running this again doesn't process them twice.
The manifest (citta/test/assets/bell_loudness.json) ties each file's hash to its
measurements. citta/test/assets/bell_loudness_test.dart checks it in CI, which
therefore needs no audio tools.

uv downloads the pinned FFmpeg (7.0.2, inside imageio-ffmpeg); nothing is
installed system-wide. Output is identical between runs on one machine. Another
CPU type may encode a few bytes differently, so commit the files and the
manifest together.
"""

import argparse
import hashlib
import json
import re
import subprocess
import sys
import tempfile
from array import array
from dataclasses import dataclass
from pathlib import Path

import imageio_ffmpeg

REPO = Path(__file__).resolve().parent.parent
SOUNDS = "citta/assets/sounds"
MANIFEST = REPO / "citta/test/assets/bell_loudness.json"
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()

TARGET_LUFS = -12.0
TOLERANCE_LU = 1.0  # An original already this close is left as it is.
MAX_TRUE_PEAK_DB = -1.0
MAX_FIRST_SOUND_SECONDS = 0.6
LIMIT_DB = -1.5  # Leaves room for the MP3 encoder to overshoot a little.
ORIGINALS_COMMIT = "453a3adae333482d140dc3be7a950ad576a13fff"


@dataclass(frozen=True)
class Bell:
    """An original recording and any clean-up it needs before the gain."""

    source_sha256: str
    # FFmpeg filters applied first, such as a fade or a trim.
    prepare: str | None = None
    # Commit that holds the original file. None if it was never committed: it
    # must then be downloaded from its source and passed with --originals.
    commit: str | None = ORIGINALS_COMMIT


BELLS = {
    "bell-meditation.mp3": Bell(
        "f4e6de3eb74fb5caffb0f19d89aaee1508928bd5b085f9e5623242888372b35e"
    ),
    "brass-bell.mp3": Bell(
        "70c02acb5983d950fbe195ac6a4ce5963070caea1dc118400f041f437eeeb224"
    ),
    "bright-tibetan-bell.mp3": Bell(
        "8f8a925ee4d854f414e3dfc1b8cb3b05b43ae6fe3410f4fab1c72967ee4bd6e9",
        # The recording starts mid-wave with a click far above the bell itself.
        # The silence keeps the app's seek to 1 ms from skipping the fade.
        prepare="afade=t=in:d=0.003:curve=qsin,adelay=50:all=1",
    ),
    "flat-tibetan-singing-bowl.mp3": Bell(
        "fa4bb994d3283a24f69260284fda7275d4df196143584e6448408e17e44104dc",
        # Starts right on the strike, so the app's seek would cut into it.
        prepare="adelay=50:all=1",
    ),
    "ghanta.mp3": Bell(
        "8f3566c435cbcaf41c2e06411ecd2c89084678767e0405294af2cfde9efc7b45",
        # The first strike is at 1.818 s.
        prepare="atrim=start=1.77,asetpts=PTS-STARTPTS,afade=t=in:d=0.02",
    ),
    "hindu-temple-bells.mp3": Bell(
        "acd45dfcc1936cd94626fddf4279a2862897fbaebdd9e85082fccfb53e042a64",
        # The first strike is at 9.440 s. Cutting at 9.39 would leave 15 extra
        # samples at the end, because of how MP3 stores the length.
        prepare="atrim=start=9.385,asetpts=PTS-STARTPTS,afade=t=in:d=0.02",
    ),
    "indian-temple-bell.mp3": Bell(
        "3f80e0db39afd37a0c0c6808dd9bc5152e2ae0d9360c4c5e1331c60a71a38de1"
    ),
    "shiva-bells.mp3": Bell(
        "5d6348d17112c1dd17775ab2642b521e64843bb27005d3d52100967757defb0d"
    ),
    "singing-bell.mp3": Bell(
        "54b8c1856ac33abe597bf93fd3656d64e2adbbfd95aa9834371cbc6fe72f5700"
    ),
    "temple-bells.mp3": Bell(
        "c111ac138f867e07ea2a62ce0b75e9bf27ed9cd17fcaa6cfe0803f8252418bf2"
    ),
    "wind-chime.mp3": Bell(
        "62a3a528304027df1b8ea53bdf6b7474d722fc3929b1cd014b0eca559f715c7a"
    ),
}


def ffmpeg(*args: str | Path) -> subprocess.CompletedProcess:
    result = subprocess.run(
        [FFMPEG, "-hide_banner", "-nostats", "-nostdin", *map(str, args)],
        capture_output=True,
        check=False,
    )
    if result.returncode != 0:
        sys.exit(f"ffmpeg failed: {result.stderr.decode(errors='replace')}")
    return result


def stream_format(path: Path) -> tuple[int, int]:
    """Sample rate and channel count."""
    log = ffmpeg("-i", path, "-t", "0", "-f", "null", "-").stderr.decode()
    match = re.search(r"Audio: mp3.*?, (\d+) Hz, (mono|stereo)", log)
    if not match:
        sys.exit(f"{path.name}: not a mono or stereo MP3")
    return int(match[1]), 1 if match[2] == "mono" else 2


def chain(*filters: str | None) -> str:
    return ",".join(f for f in filters if f)


def scan(path: Path, filters: str) -> tuple[float, float]:
    """Momentary maximum (LUFS) and true peak (dB) after [filters]."""
    meter = "ebur128=peak=true:dualmono=true:framelog=info"
    log = ffmpeg(
        "-i", path, "-af", chain(filters, meter), "-f", "null", "-"
    ).stderr.decode()
    momentary = re.findall(r"\bM:\s*(-?[\d.]+)\s+S:", log)
    peak = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", log)
    if not momentary or not peak:
        sys.exit(f"{path.name}: could not measure loudness")
    return max(map(float, momentary)), float(peak[-1])


def measure(path: Path, channels: int, filters: str = "") -> tuple[float, float]:
    """Loudness of the mono mix, and true peak of the channels as they are."""
    loudness, peak = scan(path, filters)
    if channels == 2:
        loudness, _ = scan(path, chain(filters, "pan=mono|c0=0.5*c0+0.5*c1"))
    return loudness, peak


def sample_count(path: Path, channels: int, filters: str = "") -> int:
    """Decoded samples per channel. Any decoding error stops the script."""
    args = ["-v", "error", "-xerror", "-i", path]
    if filters:
        args += ["-af", filters]
    result = ffmpeg(*args, "-f", "s16le", "-")
    if result.stderr:
        sys.exit(f"{path.name}: decoding errors: {result.stderr.decode()}")
    return len(result.stdout) // (2 * channels)


def first_sound_seconds(path: Path, channels: int) -> float:
    """When the bell first comes within 20 dB of its loudest 10 ms."""
    rate, _ = stream_format(path)
    mono = "pan=mono|c0=0.5*c0+0.5*c1" if channels == 2 else "anull"
    pcm = ffmpeg("-i", path, "-af", mono, "-f", "s16le", "-").stdout
    samples = array("h", pcm)
    if sys.byteorder == "big":
        samples.byteswap()
    window = rate // 100
    energy = [
        sum(s * s for s in samples[i : i + window])
        for i in range(0, len(samples) - window + 1, window)
    ]
    loudest = max(energy)
    first = next(i for i, e in enumerate(energy) if e * 100 >= loudest)
    return round(first * window / rate, 2)


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def fetch_original(name: str, originals: Path | None, directory: Path) -> Path:
    """Copies the original recording to [directory] and verifies its hash."""
    bell = BELLS[name]
    if originals and (originals / name).is_file():
        data = (originals / name).read_bytes()
    elif bell.commit is None:
        sys.exit(f"{name}: download the original and pass --originals DIR")
    else:
        result = subprocess.run(
            ["git", "-C", REPO, "show", f"{bell.commit}:{SOUNDS}/{name}"],
            capture_output=True,
            check=False,
        )
        if result.returncode != 0:
            sys.exit(
                f"{name}: original not found in git history "
                f"(a shallow clone?): {result.stderr.decode()}"
            )
        data = result.stdout
    if sha256(data) != bell.source_sha256:
        sys.exit(f"{name}: the original's hash doesn't match")
    path = directory / name
    path.write_bytes(data)
    return path


def build(name: str, original: Path, output: Path) -> dict | None:
    """Writes the processed bell. Returns what was done, or None if nothing."""
    bell = BELLS[name]
    rate, channels = stream_format(original)
    loudness, peak = measure(original, channels, bell.prepare or "")
    if (
        bell.prepare is None
        and abs(loudness - TARGET_LUFS) <= TOLERANCE_LU
        and peak <= MAX_TRUE_PEAK_DB
    ):
        output.write_bytes(original.read_bytes())
        return None

    gain = TARGET_LUFS - loudness
    # Limiting can lower the loudness a little, so correct the gain if needed.
    for _ in range(5):
        louder = chain(bell.prepare, f"volume={gain:.2f}dB")
        limit = scan(original, louder)[1] > LIMIT_DB
        limiter = (
            # Oversampled, so that peaks between samples are caught too.
            f"aresample=192000,alimiter=limit={10 ** (LIMIT_DB / 20):.5f}"
            f":attack=5:release=50:level=0:latency=1,aresample={rate}"
        )
        ffmpeg(
            "-v", "error", "-y", "-i", original,
            "-af", chain(louder, limiter if limit else None),
            "-c:a", "libmp3lame", "-q:a", "0", "-map_metadata", "-1",
            "-fflags", "+bitexact", "-flags:a", "+bitexact", output,
        )  # fmt: skip
        error = TARGET_LUFS - measure(output, channels)[0]
        if abs(error) <= 0.15:
            break
        gain += error
    return {"prepare": bell.prepare, "gainDb": round(gain, 2), "limited": limit}


def problems_with(name: str, path: Path, original: Path) -> tuple[dict, list[str]]:
    """Measurements of a finished bell, and everything wrong with it."""
    _, channels = stream_format(path)
    loudness, peak = measure(path, channels)
    samples = sample_count(path, channels)
    first_sound = first_sound_seconds(path, channels)
    _, source_channels = stream_format(original)
    expected = sample_count(original, source_channels, BELLS[name].prepare or "")
    problems = []
    if abs(loudness - TARGET_LUFS) > TOLERANCE_LU:
        problems.append("loudness out of range")
    if peak > MAX_TRUE_PEAK_DB:
        problems.append("peaks too high")
    if first_sound > MAX_FIRST_SOUND_SECONDS:
        problems.append("starts with a long silence")
    if channels != source_channels:
        problems.append("channel count changed")
    if samples != expected:
        problems.append(f"length changed: {expected} -> {samples} samples")
    measured = {
        "sha256": sha256(path.read_bytes()),
        "momentaryMaxLufs": loudness,
        "truePeakDb": peak,
        "firstSoundSeconds": first_sound,
    }
    return measured, problems


def report(name: str, measured: dict, problems: list[str]) -> None:
    print(
        f"{name:31} {measured['momentaryMaxLufs']:6.1f} LUFS"
        f"  peak {measured['truePeakDb']:6.1f} dB"
        f"  first sound {measured['firstSoundSeconds']:5.2f} s"
        f"  {'; '.join(problems) or 'ok'}"
    )


def rebuild(originals: Path | None, directory: Path) -> bool:
    built = directory / "built"
    built.mkdir()
    entries, failed = {}, False
    for name in BELLS:
        original = fetch_original(name, originals, directory)
        processing = build(name, original, built / name)
        measured, problems = problems_with(name, built / name, original)
        report(name, measured, problems)
        failed |= bool(problems)
        entries[name] = {**measured, "processing": processing}
    if failed:
        print("Nothing was written.", file=sys.stderr)
        return False
    for name in BELLS:
        (REPO / SOUNDS / name).write_bytes((built / name).read_bytes())
    manifest = {
        "comment": "Written by scripts/even-bell-loudness.py. Do not edit.",
        "bells": entries,
    }
    MANIFEST.write_text(json.dumps(manifest, indent=2) + "\n")
    return True


def check(originals: Path | None, directory: Path) -> bool:
    entries = json.loads(MANIFEST.read_text())["bells"]
    present = {p.name for p in (REPO / SOUNDS).glob("*.mp3")}
    ok = True
    for label, names in (("manifest", set(entries)), ("sounds folder", present)):
        if names != set(BELLS):
            ok = False
            print(f"{label} and script differ: {sorted(names ^ set(BELLS))}")
    for name in BELLS:
        if name not in entries or name not in present:
            continue
        original = fetch_original(name, originals, directory)
        measured, problems = problems_with(name, REPO / SOUNDS / name, original)
        for key, value in measured.items():
            recorded = entries[name][key]
            same = (
                value == recorded
                if isinstance(value, str)
                else abs(value - recorded) < 0.15
            )
            if not same:
                problems.append(f"{key} differs from the manifest")
        report(name, measured, problems)
        ok &= not problems
    return ok


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--check",
        action="store_true",
        help="measure the committed bells without changing anything",
    )
    parser.add_argument(
        "--originals",
        type=Path,
        metavar="DIR",
        help="folder with original recordings, used before git history",
    )
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as directory:
        ok = (check if args.check else rebuild)(args.originals, Path(directory))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
