"""Build ModList with ten native language objects and localized display text."""
import argparse
import json
from pathlib import Path
import zipfile

from siranlib import LANGUAGES, check_version, script_record, verify_package
from update_catalog import PROJECTS

ROOT = Path(__file__).resolve().parent
INDEX = ROOT / 'bundled-updates.json'
VERSION = '1.5.2'
PACKAGE_NAME = f'Modlist_v{VERSION}.zip'
SCRIPT_NAME = 'scripts/Modlist@main.json'


def source_text():
    catalog = json.loads((ROOT / 'src/ui_text.json').read_text(encoding='utf-8'))
    cases = []
    for english, translated in catalog.items():
        if not isinstance(translated, str) or not translated:
            raise ValueError(f'Invalid UI translations: {english}')
        cases.append(f'        case {json.dumps(english)}: return {json.dumps(translated, ensure_ascii=False)};')
    helper = (ROOT / 'src/localization.gml').read_text(encoding='utf-8')
    helper = helper.replace('@TRANSLATION_CASES@', '\n'.join(cases))
    update = (ROOT / 'src/modlist.gml').read_text(encoding='utf-8')
    # The native save warning runs inside the menu update and shares its menu instance.
    warning_marker = '\t// @SAVE_WARNING@\n'
    if update.count(warning_marker) != 1:
        raise ValueError('Expected one save warning include in the update callback')
    warning = (ROOT / 'src/save_warning.gml').read_text(encoding='utf-8')
    draw = (ROOT / 'src/draw.gml').read_text(encoding='utf-8')
    main = update.replace(warning_marker, warning) + '\n' + draw
    if main.count('@VERSION@') != 3:
        raise ValueError('Expected version tokens in author header, report and panel')
    clips = (ROOT / 'src/gui_clip.gml').read_text(encoding='utf-8')
    parts = [helper, clips]
    for name in ('panel', 'scan', 'dependencies', 'content', 'hooks', 'reload',
                 'update_install', 'update_download', 'update_panel'):
        parts.append((ROOT / f'src/{name}.gml').read_text(encoding='utf-8'))
    sources = [dict(repo=repo, title=title, prefix=prefix) for repo, (title, prefix) in PROJECTS.items()]
    index = json.loads(INDEX.read_text(encoding='utf-8'))
    if index['schema'] != 1 or [m['repo'] for m in index['mods']] != list(PROJECTS):
        raise ValueError('Update catalogue does not match the supported projects')
    definitions = '[' + ','.join('{repo:"%(repo)s",title:"%(title)s",prefix:"%(prefix)s"}' % d for d in sources) + ']'
    updater = (ROOT / 'src/update_catalog.gml').read_text(encoding='utf-8')
    parts.append(updater.replace('@UPDATE_SOURCES@', definitions).replace(
        '@UPDATE_INDEX@', json.dumps(json.dumps(index, separators=(',', ':')))))
    return '\n'.join(parts + [main.replace('@VERSION@', VERSION)])


def build(destination=None):
    check_version(VERSION)
    destination = Path(destination) if destination else ROOT / PACKAGE_NAME
    source = source_text()
    record = script_record('Modlist@main', 5470, source)
    entries = {SCRIPT_NAME: json.dumps(record, ensure_ascii=False, indent=2).encode('utf-8')}
    # Preserve the original item records byte for byte, including GameMaker's accepted trailing commas.
    for index in range(1, 17):
        name = f'items/Modlist@spare_{index:02}.json'
        entries[name] = (ROOT / 'src' / name).read_bytes()
    entries.update({language: b'{}' for language in LANGUAGES})
    destination.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(destination, 'w', zipfile.ZIP_DEFLATED) as archive:
        archive.comment = f'ModList {VERSION} | Main menu mod manager'.encode('ascii')
        for name, payload in entries.items():
            info = zipfile.ZipInfo(name, (2026, 11, 15, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, payload)
    with zipfile.ZipFile(destination) as archive:
        assert archive.testzip() is None
        assert len(archive.namelist()) == len(set(archive.namelist())) == 27
        assert set(archive.namelist()) == set(entries)
        for name, payload in entries.items():
            assert archive.read(name) == payload
        verify_package(archive, {SCRIPT_NAME: source})
        for language in LANGUAGES:
            assert json.loads(archive.read(language)) == {}
    return destination


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--candidate', action='store_true', help='Write a candidate ZIP under verification/')
    args = parser.parse_args()
    print(build(ROOT / 'verification' / f'Modlist_v{VERSION}_candidate.zip' if args.candidate else None))
