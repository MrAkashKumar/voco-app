"""Copy a completed Android view audit into the offline comparison gallery."""
import argparse
import json
from pathlib import Path
import re
import shutil

gallery = Path(__file__).resolve().parents[1] / 'previews/android/audit'


def validate(source, log):
    ids = re.findall(r'src="([0-9]{2}[abc])\.png"', (gallery / 'index.html').read_text())
    if len(set(ids)) != 89 or len(ids) != 89:
        raise SystemExit('Expected 89 distinct gallery views.')
    records = [json.loads(line[5:]) for line in log.splitlines() if line.startswith('VIEW ')]
    if 'All tests passed!' not in log or sorted(row[0] for row in records) != sorted(ids):
        raise SystemExit('Provide the complete passing all_views_test log with expanded reporting.')
    for row in records:
        name = row[0]
        if json.loads((source / f'{name}.json').read_text()) != row:
            raise SystemExit(f'Capture metadata mismatch for {name}')
        data = (source / f'{name}.png').read_bytes()
        if not data.startswith(b'\x89PNG\r\n\x1a\n') or not data.endswith(b'IEND\xaeB`\x82'):
            raise SystemExit(f'Incomplete PNG capture for {name}')
    return ids


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('captures', type=Path)
    parser.add_argument('log', type=Path)
    parser.add_argument('--apply', action='store_true', help='replace gallery images after validation')
    args = parser.parse_args()
    ids = validate(args.captures, args.log.read_text())
    if args.apply:
        for name in ids:
            shutil.copyfile(args.captures / f'{name}.png', gallery / f'{name}.png')
    print('Updated 89 views.' if args.apply else 'Validated 89 views. Use --apply to update.')


if __name__ == '__main__':
    main()
