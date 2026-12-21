#!/usr/bin/env python3
"""One-off cleanup of users/{uid} documents (run with an account that can edit Firestore).

  * removes the legacy `password` field and the stored `email` (readable by every signed-in user),
  * backfills `nameLower` so people search is case-insensitive for everyone.

Default is a DRY RUN. Pass --apply to write. Removed values are saved to the --backup file first.
Auth: `gcloud auth print-access-token` (needs `gcloud auth login`).
"""
import argparse, json, subprocess, sys, urllib.request, urllib.parse

PROJECT = 'back-in-249'
BASE = f'https://firestore.googleapis.com/v1/projects/{PROJECT}/databases/(default)/documents'

def token():
    return subprocess.check_output(['gcloud', 'auth', 'print-access-token']).decode().strip()

def call(url, tok, method='GET', body=None):
    req = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body else None,
                                 headers={'Authorization': f'Bearer {tok}', 'x-goog-user-project': PROJECT,
                                          'Content-Type': 'application/json'})
    with urllib.request.urlopen(req) as r:
        return json.load(r)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--apply', action='store_true')
    ap.add_argument('--backup', default='users_cleanup_backup.json')
    a = ap.parse_args()
    tok = token()
    docs, page = [], None
    while True:
        q = {'pageSize': 300}
        if page: q['pageToken'] = page
        res = call(f'{BASE}/users?{urllib.parse.urlencode(q)}', tok)
        docs += res.get('documents', [])
        page = res.get('nextPageToken')
        if not page: break
    plan, backup = [], {}
    for d in docs:
        f = d['fields']; uid = d['name'].rsplit('/', 1)[1]
        remove = [k for k in ('password', 'email') if k in f]
        name = f.get('name', {}).get('stringValue', '')
        set_lower = ('nameLower' not in f or f['nameLower'].get('stringValue') != name.lower()) and name != ''
        if remove or set_lower:
            plan.append((uid, remove, set_lower, name.lower()))
            backup[uid] = {k: f[k] for k in remove}
    print(f'{len(docs)} user docs; {len(plan)} need changes '
          f'({sum(1 for p in plan if p[1])} have email/password to remove, {sum(1 for p in plan if p[2])} need nameLower)')
    if not a.apply:
        print('dry run - nothing written (use --apply)'); return
    json.dump(backup, open(a.backup, 'w'), ensure_ascii=False, indent=1)
    print('backup written to', a.backup)
    for uid, remove, set_lower, lower in plan:
        mask = remove + (['nameLower'] if set_lower else [])
        body = {'fields': {'nameLower': {'stringValue': lower}} if set_lower else {}}
        url = f'{BASE}/users/{uid}?' + '&'.join('updateMask.fieldPaths=' + urllib.parse.quote(m) for m in mask) + '&currentDocument.exists=true'
        call(url, tok, 'PATCH', body)
    print('done')

if __name__ == '__main__':
    main()
