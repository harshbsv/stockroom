"""Generate private local inputs in a fresh checkout, never production keys."""
import argparse
import json
import os
from pathlib import Path
import secrets

parser = argparse.ArgumentParser()
parser.add_argument('--test-only', action='store_true')
args = parser.parse_args()
server = Path(__file__).resolve().parents[1] / 'stockroom_server'
os.umask(0o077)
keys = ['database', 'serviceSecret', 'emailSecretHashPepper',
        'jwtRefreshTokenHashPepper', 'jwtHmacSha512PrivateKey']
modes = ['test'] if args.test_only else ['test', 'development']
with (server / 'config/passwords.yaml').open('x') as output:
    for mode in modes:
        print(mode + ':', file=output)
        for key in keys:
            print(f'  {key}: "{secrets.token_hex(64)}"', file=output)
if not args.test_only:
    private = server / '.dart_tool'
    private.mkdir(exist_ok=True)
    with (private / 'demo.json').open('x') as output:
        json.dump({role: secrets.token_urlsafe(24)
                   for role in ('manager', 'staff')}, output)
