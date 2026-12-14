#!/usr/bin/env python3
import hashlib
import sys
from pathlib import Path


REPLACEMENTS = {
    b"ro.product.brand\x00": b"ro.rkp.cn.brand_\x00",
    b"ro.product.device\x00": b"ro.rkp.cn.device_\x00",
    b"ro.product.name\x00": b"ro.rkp.cn.name_\x00",
    b"ro.product.model\x00": b"ro.rkp.cn.model_\x00",
    b"ro.product.manufacturer\x00": b"ro.rkp.cn.manufacturer_\x00",
}


def main():
    if len(sys.argv) != 3:
        raise SystemExit(
            f"Usage: {sys.argv[0]} <input KmInstallKeybox> <output path>"
        )

    source = Path(sys.argv[1])
    target = Path(sys.argv[2])
    data = source.read_bytes()

    for old, new in REPLACEMENTS.items():
        if len(old) != len(new):
            raise SystemExit(f"length mismatch: {old!r} -> {new!r}")
        count = data.count(old)
        if count != 1:
            raise SystemExit(
                f"expected one occurrence of {old!r}, found {count}; "
                "this binary may be a different version"
            )
        data = data.replace(old, new)

    target.write_bytes(data)
    target.chmod(0o755)
    print(f"output: {target}")
    print(f"sha256: {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
