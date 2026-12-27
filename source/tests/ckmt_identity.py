"""Fail-closed checks for a new, independent edition. No live requests."""
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
profile=json.loads((root/'commission.json').read_text())
pkg=json.loads((root/'package.json').read_text())
assert profile['id']=='ckmt' and profile['name']=='ЦК МТ'
assert profile['repository']=='mltrcentre/ckmt-updates'
assert profile['storageDirectory']=='CKMTKomisiiaPC'
assert pkg['executableName']=='CKMT-Komisiia-PC.exe'
core=(root/'web/core.js').read_text();native=(root/'native/main.c').read_text();protocol=(root/'native/update_protocol.h').read_text();server=(root/'Code.gs').read_text()
assert 'CKMTKomisiiaPC' in native and 'LOCAL_PORT 18749u' in native and '127.0.0.1:18749' in native
assert 'browser_identity.h' in native and 'user-data-dir' in native
assert 'LOCAL_PORT 18748u' not in native and 'LOCAL_PORT 18747u' not in native
assert '/mltrcentre/ckmt-updates/releases/latest/download/' in protocol
assert 'CKMT-Komisiia-' in protocol
assert "APP_VERSION='"+pkg['version']+"'" in core
assert '#define PC_VERSION_NAME "'+pkg['version']+'"' in protocol
assert "LATEST_APP_VERSION_NAME = '"+pkg['version']+"'" in server
assert '#define PC_VERSION_CODE '+str(pkg['versionCode'])+'u' in protocol
assert 'LATEST_APP_VERSION_CODE = '+str(pkg['versionCode'])+';' in server
for value in ['1acfLVVoxCYs75ruUgTEIvwBLgb072QVz1MgEIW2b1sI','1681BlupvfIfWmQKy1BiGK8SOFpd7guAtaH20nn_5g64','AKfycbxthXT1noK9KVJGiqgLOu8L5HgUI8olKC4cySBYM8Yaj4Um8Usm0OgqzZeC1pt5csh7VQ','AKfycbx18jQ0GMTxLODwnA7QIe79fEYmy0nLAobGJaYxrUJA4BHUXvpEtai4hj5ZHUqRXyRsPQ']:
 assert value not in core+native+server
if not profile['cloud']['webAppUrl']:
 assert 'https://ckmt.invalid/not-configured' in core and 'CKMT_DEPLOYMENT_NOT_CONNECTED' in native
 assert "OWNER_SETUP_INVITE_HASH = ''" in server
 assert profile['signing']['certificateSha256'] is None
print('CKMT identity, cloud isolation, versions, native origin and channel: PASS')
