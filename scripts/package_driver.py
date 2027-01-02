#!/usr/bin/env python3
import argparse
import os
import zipfile


def package(source_dir: str, output_zip: str) -> None:
    print(f"Creating standardized STORM DRIVER archive: {output_zip}")
    out_dir = os.path.dirname(os.path.abspath(output_zip))
    if out_dir:
        os.makedirs(out_dir, exist_ok=True)

    collected = []
    for root, _, files in os.walk(source_dir):
        for fname in files:
            full_path = os.path.join(root, fname)
            rel_path = os.path.relpath(full_path, source_dir).replace('\\', '/')
            collected.append((rel_path, full_path))

    # Place meta.json first so streaming parsers always locate the canonical metadata
    collected.sort(key=lambda item: (0 if item[0].lower() == 'meta.json' else 1, item[0]))

    with zipfile.ZipFile(output_zip, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for rel_path, full_path in collected:
            zi = zipfile.ZipInfo(rel_path)
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.create_system = 3  # UNIX
            zi.external_attr = (0o100755 if rel_path.endswith('.so') else 0o100644) << 16
            with open(full_path, 'rb') as f:
                zf.writestr(zi, f.read())

    print(f"Successfully created {output_zip} ({os.path.getsize(output_zip)} bytes)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Package STORM DRIVER 14.1.0 for AdrenoTools / STORM Emulators")
    parser.add_argument("--src", default="config", help="Source directory containing binaries and meta.json")
    parser.add_argument("--out", default="STORM_DRIVER_14.1.0.zip", help="Output zip archive")
    args = parser.parse_args()
    package(args.src, args.out)
