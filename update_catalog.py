"""Refresh the public ModList catalogue from the eight independent GitHub Releases."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import re
import sys
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parent
INDEX = ROOT / 'updates.json'
OWNER = 'SiRanOvO'
# Only these repositories and exact asset templates are allowed in the client.
PROJECTS = {
    'TinkerlandsModList': ('ModList', 'Modlist_v'),
    'TinkerlandsJustEnoughItems': ('JEI', 'Just_Enough_Items_'),
    'TinkerlandsQualityOfLife': ('QoL', 'SiRans_QoL_'),
    'TinkerlandsPointShop': ('Point Shop', 'Point_Shop_'),
    'TinkerlandsActionQueue': ('Action Queue', 'Action_Queue_for_Tinkerlands_'),
    'TinkerlandsPersonalChinese': ('Personal Chinese', 'SiRan.s.Presonal.Chinese_'),
    'TinkerlandsPtilopsis': ('Ptilopsis', 'Ptilopsis_Among_the_Clouds_'),
    'TinkerlandsDevourerOfGods': ('Devourer of Gods', 'DevourerOfGods_'),
}


def github(endpoint):
    headers = {'Accept': 'application/vnd.github+json', 'User-Agent': 'ModList-release-catalogue'}
    if token := os.getenv('GITHUB_TOKEN'):
        headers['Authorization'] = 'Bearer ' + token
    with urlopen(Request('https://api.github.com' + endpoint, headers=headers), timeout=30) as reply:
        return json.load(reply)


def package(repo, release, local):
    tag = release['tag_name']
    if release['draft'] or release['prerelease'] or not re.fullmatch(r'v\d+\.\d+\.\d+', tag):
        raise ValueError(f'{repo} {tag} is not a stable release')
    ver = tag[1:]
    name = PROJECTS[repo][1] + ver + '.zip'
    asset, = [a for a in release['assets'] if a['name'] == name and a['state'] == 'uploaded']
    url = f'https://github.com/{OWNER}/{repo}/releases/download/{tag}/{name}'
    if asset['browser_download_url'] != url:
        raise ValueError(f'Unexpected URL for {repo} {tag}')
    expected = asset['digest'].removeprefix('sha256:')
    if expected in local:
        data = local[expected].read_bytes()
    else:
        with urlopen(url, timeout=50) as reply:
            data = reply.read()
    if hashlib.sha256(data).hexdigest() != expected or len(data) != asset['size']:
        raise ValueError(f'GitHub digest mismatch for {name}')
    # GameMaker exposes native sha1_file for fast identification and transfer checks.
    return dict(repo=repo, version=ver, size=len(data), sha1=hashlib.sha1(data).hexdigest(), sha256=expected)


def refresh(repo, previous, local, api=github):
    base = f'/repos/{OWNER}/{repo}/releases'
    latest = api(base + '/latest')
    if previous and latest['tag_name'] == 'v' + previous['version']:
        name = PROJECTS[repo][1] + previous['version'] + '.zip'
        if any(a['name'] == name and a['digest'] == 'sha256:' + previous['sha256'] for a in latest['assets']):
            return previous
    result = package(repo, latest, local)
    history = {}
    if previous:
        history.update(previous['history'])
        history[previous['sha1']] = previous['version']
    for release in api(base + '?per_page=100'):
        if release['draft'] or release['prerelease'] or release['id'] == latest['id']:
            continue
        if previous and release['tag_name'] == 'v' + previous['version']:
            break
        tag = release['tag_name']
        if not re.fullmatch(r'v\d+\.\d+\.\d+', tag):
            continue
        if not any(a['name'] == PROJECTS[repo][1] + tag[1:] + '.zip' for a in release['assets']):
            continue
        older = package(repo, release, local)
        history[older['sha1']] = older['version']
    history.pop(result['sha1'], None)
    result['history'] = sorted(history.items())
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--archives', type=Path, action='append', default=[], help='Local ZIPs to reuse by verified SHA-256')
    args = parser.parse_args()
    local = {hashlib.sha256(p.read_bytes()).hexdigest(): p for root in args.archives for p in root.rglob('*.zip')}
    existing = {m['repo']: m for m in json.loads(INDEX.read_text('utf-8'))['mods']} if INDEX.exists() else {}
    def update(repo):
        try:
            entry = refresh(repo, existing.get(repo), local)
            print(repo, entry['version'], len(entry['history']), flush=True)
            return entry
        except Exception as error:
            print(f'{repo}: {error}', file=sys.stderr, flush=True)
            raise
    with ThreadPoolExecutor(3) as workers:
        entries = list(workers.map(update, PROJECTS))
    text = json.dumps({'schema': 1, 'mods': entries}, separators=(',', ':')) + '\n'
    INDEX.write_text(text, encoding='utf-8', newline='\n')


if __name__ == '__main__':
    main()
