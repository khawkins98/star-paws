"""Write a repeatable, self-contained ZIP from the public bank manifest."""
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED, ZIP_STORED

root = Path(__file__).resolve().parents[1] / "releases"
source = root / "questions"
output = root / "Star-Paws-Questions.zip"
temp = output.with_suffix(".zip.tmp")
bank = json.loads((source / "bank.json").read_text(encoding="utf-8"))
assets = {
    cue["file"]
    for collection in ("clips", "words")
    for cue in bank["narration"][collection].values()
}
with ZipFile(temp, "w") as archive:
    for name in ["README.md", "PLAYBACK.md", "example.html", "practice.mjs", "playback.mjs", "bank.json", *sorted(assets)]:
        path = (source / name).resolve()
        if not path.is_relative_to(source.resolve()) or path.stat().st_size == 0:
            raise ValueError(f"Bad asset {name}")
        info = ZipInfo(name)
        info.external_attr = 0o100644 << 16
        info.compress_type = ZIP_STORED if name.endswith(".mp3") else ZIP_DEFLATED
        archive.writestr(info, path.read_bytes())
with ZipFile(temp) as archive:
    bad = archive.testzip()
    if bad:
        raise ValueError(f"ZIP verification failed on {bad}")
temp.replace(output)
print(f"Verified {len(assets)} recordings in {output.name}")
