#!/usr/bin/env python3
"""
tools/semver.py - Strict Semantic Versioning and Android VersionCode Generator

Derives:
  - versionName: tag without leading 'v' (e.g. 1.2.3, 1.2.3-rc.1)
  - versionCode: MAJOR * 1_000_000 + MINOR * 10_000 + PATCH * 100 + PRE
    where PRE = 99 for stable releases, and N (1..49) for prereleases (-alpha.N, -beta.N, -rc.N).
"""

import re
import sys

SEMVER_REGEX = re.compile(
    r"^v?(?P<major>0|[1-9]\d*)\."
    r"(?P<minor>0|[1-9]\d*)\."
    r"(?P<patch>0|[1-9]\d*)"
    r"(?:-(?P<prerelease>(?P<pre_type>alpha|beta|rc)\.(?P<pre_num>[1-9]\d*)))?$"
)

def parse_semver(tag: str):
    tag = tag.strip()
    match = SEMVER_REGEX.match(tag)
    if not match:
        raise ValueError(f"Tag '{tag}' is not a valid SemVer format.")

    major = int(match.group("major"))
    minor = int(match.group("minor"))
    patch = int(match.group("patch"))

    if minor > 99 or patch > 99:
        raise ValueError(f"Minor ({minor}) and Patch ({patch}) must be <= 99 for versionCode calculation.")

    pre_type = match.group("pre_type")
    pre_num = match.group("pre_num")

    if pre_type is None:
        pre_val = 99
        version_name = f"{major}.{minor}.{patch}"
    else:
        num = int(pre_num)
        if num < 1 or num > 49:
            raise ValueError(f"Prerelease number must be between 1 and 49 (got {num}).")
        
        type_offset = {"alpha": 0, "beta": 10, "rc": 20}[pre_type]
        pre_val = type_offset + num
        version_name = f"{major}.{minor}.{patch}-{pre_type}.{num}"

    version_code = major * 1_000_000 + minor * 10_000 + patch * 100 + pre_val

    return {
        "versionName": version_name,
        "versionCode": version_code,
        "isPrerelease": pre_type is not None,
    }

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: semver.py <tag>", file=sys.stderr)
        sys.exit(1)

    try:
        res = parse_semver(sys.argv[1])
        print(f"versionName={res['versionName']}")
        print(f"versionCode={res['versionCode']}")
        print(f"isPrerelease={str(res['isPrerelease']).lower()}")
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)
