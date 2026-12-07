import gzip
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parent
ASSETS = ROOT / "assets"
OUTPUT = ASSETS / "match_data.json.gz"


def main():
    files = sorted(
        ASSETS.glob("output_*.json"),
        key=lambda path: int(path.stem.rsplit("_", 1)[1]),
    )
    if not files:
        raise FileNotFoundError(f"No match data files found in {ASSETS}")

    match_data = {}
    for path in files:
        with path.open(encoding="utf-8") as source:
            rows = json.load(source)
        if not isinstance(rows, list) or not all(
            isinstance(row, dict) for row in rows
        ):
            raise ValueError(f"Expected a list of objects in {path}")
        for row in rows:
            match_data.update(row)

    encoded = json.dumps(
        match_data,
        ensure_ascii=False,
        separators=(",", ":"),
    ).encode("utf-8")
    OUTPUT.write_bytes(gzip.compress(encoded, compresslevel=9, mtime=0))
    print(f"Generated {OUTPUT} from {len(files)} source files")


if __name__ == "__main__":
    main()
