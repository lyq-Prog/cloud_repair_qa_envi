"""Build the Cloud Repair QA ENVI App Store package."""

from __future__ import annotations

import hashlib
import os
import zipfile


ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PREFIX = "CloudRepairQA_ENVI_0.2.0/"
INCLUDED_TOP_LEVEL = {
    "README.md",
    "README_ZH.md",
    "LICENSE",
    "CHANGELOG.md",
    ".gitignore",
    "install_cloud_repair_qa.ps1",
}
INCLUDED_DIRECTORIES = {
    "custom_code",
    "extensions",
    "docs",
    "scripts",
    "samples",
}


def package_files():
    """Yield files belonging to the release package."""
    for name in sorted(INCLUDED_TOP_LEVEL):
        path = os.path.join(ROOT, name)
        if os.path.exists(path):
            yield path, name
    for directory in sorted(INCLUDED_DIRECTORIES):
        root = os.path.join(ROOT, directory)
        for current, directories, filenames in os.walk(root):
            directories[:] = sorted(
                item
                for item in directories
                if item not in {"__pycache__", ".git", ".pytest_cache"}
            )
            for filename in sorted(filenames):
                if filename.endswith((".pyc", ".pyo")) or filename == ".DS_Store":
                    continue
                path = os.path.join(current, filename)
                relative = os.path.relpath(path, ROOT).replace(os.sep, "/")
                yield path, relative


def main():
    dist = os.path.join(ROOT, "dist")
    os.makedirs(dist, exist_ok=True)
    output = os.path.join(
        dist, "CloudRepairQA_ENVI_0.2.0_Submission.zip"
    )
    with zipfile.ZipFile(
        output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9
    ) as archive:
        for path, relative in package_files():
            archive.write(path, PREFIX + relative)
    with open(output, "rb") as stream:
        digest = hashlib.sha256(stream.read()).hexdigest()
    print(f"Package: {output}")
    print(f"Size: {os.path.getsize(output)} bytes")
    print(f"SHA-256: {digest}")


if __name__ == "__main__":
    main()

