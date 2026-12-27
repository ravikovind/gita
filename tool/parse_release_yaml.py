#!/usr/bin/env python3
"""Parse distribution/release.yaml using only Python stdlib for GitHub Actions."""

import os
import sys


def parse_release_yaml(path: str = 'distribution/release.yaml') -> tuple[str, dict[str, dict[str, str]]]:
    version = '1.0.0+1'
    platforms: dict[str, dict[str, str]] = {}
    in_platforms = False
    current_platform: str | None = None

    with open(path, encoding='utf-8') as f:
        for raw_line in f:
            line = raw_line.split('#', 1)[0].rstrip()
            if not line.strip():
                continue
            indent = len(line) - len(line.lstrip(' '))
            stripped = line.strip()

            if indent == 0:
                in_platforms = stripped == 'platforms:'
                current_platform = None
                if stripped.startswith('version:'):
                    version = stripped.split(':', 1)[1].strip().strip('"\'')
                continue

            if not in_platforms:
                continue

            if indent == 2 and stripped.endswith(':'):
                current_platform = stripped[:-1].strip()
                platforms.setdefault(current_platform, {})
            elif indent >= 4 and current_platform and ':' in stripped:
                k, v = stripped.split(':', 1)
                platforms[current_platform][k.strip()] = v.strip().strip('"\'')

    return version, platforms


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit('Usage: parse_release_yaml.py <platform>')
    platform = sys.argv[1]
    raw_version, platforms = parse_release_yaml()
    ver, _, build = raw_version.partition('+')
    cfg = platforms.get(platform, {})
    is_dispatch = os.environ.get('GITHUB_EVENT_NAME') == 'workflow_dispatch'
    enabled = cfg.get('enabled', 'false').lower() == 'true'

    print(f"run={'true' if (is_dispatch or enabled) else 'false'}")
    print(f"version={ver}")
    print(f"build_number={build or '1'}")
    for k, v in cfg.items():
        if k != 'enabled':
            print(f"{k}={v.lower() if v.lower() in ('true', 'false') else v}")


if __name__ == '__main__':
    main()
