"""Validate Markdown files, local links, relative headings and the README index."""
from pathlib import Path
import re
from urllib.parse import unquote

root = Path(__file__).resolve().parents[1]
readme = root / 'README.md'
documents = set((root / 'docs').rglob('*.md'))
linked = set()
errors = []


def anchors(path):
    headings = re.findall(r'^#+\s+(.+)$', path.read_text(), re.MULTILINE)
    return {re.sub(r'[^\w -]', '', text.lower()).replace(' ', '-') for text in headings}


for source in sorted(documents | {readme}):
    for dest in re.findall(r'\]\(([^)]+)\)', source.read_text()):
        if dest.startswith(('https:', 'http:', 'mailto:')):
            continue
        name, _, anchor = dest.partition('#')
        path = (source.parent / unquote(name)).resolve() if name else source
        if not path.is_relative_to(root) or not path.exists():
            errors.append(f'{source.relative_to(root)} → {dest}')
        elif anchor and path.suffix == '.md' and unquote(anchor) not in anchors(path):
            errors.append(f'Heading missing in {source.relative_to(root)} → {dest}')
        elif source == readme:
            linked.add(path)
for missing in sorted(documents - linked):
    errors.append(f'No README link for {missing.relative_to(root)}')
gallery = root / 'previews/android/audit/index.html'
if gallery.exists():
    page = gallery.read_text()
    for link in re.findall(r'(?:href|src)="([^"]+)"', page):
        if link.startswith('#'):
            if f'id="{link[1:]}"' not in page:
                errors.append(f'Gallery anchor missing for {link}')
        else:
            path = (gallery.parent / unquote(link)).resolve()
            if not path.is_relative_to(root) or not path.is_file():
                errors.append(f'Gallery file missing for {link}')
    captures = re.findall(r'src="(\d{2}[abc]\.png)"', page)
    expected = {f'{n:02}{k}.png' for n in range(1, 31)
                for k in ('ab' if n == 29 else 'abc')}
    if set(captures) != expected or len(captures) != len(expected):
        errors.append('Expected one screenshot per mockup view')
if errors:
    raise SystemExit('\n'.join(errors))
print(f'{len(documents)} documents indexed. All local paths and Markdown headings resolve.')
