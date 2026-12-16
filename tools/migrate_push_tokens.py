#!/usr/bin/env python3
"""Move users/{uid}.fcmToken (readable by every signed-in user) to
users/{uid}/private/push (owner-only). Dry run unless --apply. Never prints tokens."""
import json, subprocess, sys, urllib.request, urllib.parse

APPLY = '--apply' in sys.argv
PROJECT = 'back-in-249'
BASE = f'https://firestore.googleapis.com/v1/projects/{PROJECT}/databases/(default)/documents'
tok = subprocess.check_output(['gcloud', 'auth', 'print-access-token']).decode().strip()
H = {'Authorization': 'Bearer ' + tok, 'x-goog-user-project': PROJECT, 'Content-Type': 'application/json'}

def call(method, url, body=None):
    req = urllib.request.Request(url, method=method, headers=H, data=json.dumps(body).encode() if body is not None else None)
    return json.load(urllib.request.urlopen(req))

docs, pt = [], None
while True:
    r = call('GET', BASE + '/users?pageSize=300' + (f'&pageToken={pt}' if pt else ''))
    docs += r.get('documents', [])
    pt = r.get('nextPageToken')
    if not pt:
        break

todo = [d for d in docs if 'fcmToken' in d.get('fields', {})]
print(f'{len(docs)} user docs; {len(todo)} carry an fcmToken')
if not APPLY:
    print('dry run - nothing written (use --apply)')
    sys.exit(0)

for d in todo:
    uid = d['name'].split('/')[-1]
    f = d['fields']
    fields = {'fcmToken': f['fcmToken']}
    if 'fcmTokenUpdated' in f:
        fields['fcmTokenUpdated'] = f['fcmTokenUpdated']
    call('PATCH', f'{BASE}/users/{uid}/private/push', {'fields': fields})
    mask = '&'.join('updateMask.fieldPaths=' + urllib.parse.quote(k) for k in ('fcmToken', 'fcmTokenUpdated'))
    call('PATCH', f'{BASE}/users/{uid}?{mask}', {'fields': {}})  # mask without value deletes the fields
    print('moved', uid[:6] + '...')
print('done')
