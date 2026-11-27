#!/usr/bin/env python3
"""Build external Go agent sources; keep release binaries in ignored dist/."""

import argparse
import hashlib
from pathlib import Path
import re
import shutil
import subprocess


def main():
    root = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--agent-dir', type=Path, default=root.parent / 'go' / 'agent')
    args = parser.parse_args()
    source = args.agent_dir.resolve()
    if not (source / 'Makefile').is_file():
        parser.error('Go agent sources are missing; use --agent-dir. Installing this add-on does not require Go sources.')
    config = (root / 'ideonlab_connect' / 'config.yaml').read_text()
    version = re.search(r'^version:\s*["\']?([A-Za-z0-9._-]+)', config, re.M).group(1)
    agent_version = re.search(r'const Version = "([^"]+)"', (source / 'edge' / 'version.go').read_text()).group(1)
    if version != agent_version:
        parser.error(f'add-on version {version} differs from agent version {agent_version}')
    subprocess.run(['make', '-C', str(source), 'build'], check=True)
    output = root / 'dist' / 'release-assets'
    manifests = root / 'ideonlab_connect' / 'checksums'
    output.mkdir(parents=True, exist_ok=True)
    manifests.mkdir(parents=True, exist_ok=True)
    sums = []
    for arch, goarch in [('amd64', 'amd64'), ('aarch64', 'arm64')]:
        binary = source / 'dist' / f'linux-{goarch}' / 'ideonlab-agent'
        digest = hashlib.sha256(binary.read_bytes()).hexdigest()
        name = f'ideonlab-agent-{arch}'
        shutil.copy2(binary, output / name)
        (manifests / f'{arch}.sha256').write_text(f'{digest}  /usr/bin/ideonlab-agent\n')
        sums.append(f'{digest}  {name}\n')
    (output / 'SHA256SUMS').write_text(''.join(sums))
    dockerfile = root / 'ideonlab_connect' / 'Dockerfile'
    dockerfile.write_text(re.sub(r'/v[0-9A-Za-z._-]+/ideonlab-agent-', f'/v{version}/ideonlab-agent-', dockerfile.read_text()))
    workflow = root / '.github' / 'workflows' / 'check.yml'
    workflow.write_text(re.sub(r'version\)" = "[0-9A-Za-z._-]+"', f'version)" = "{version}"', workflow.read_text()))
    print(f'Release v{version}: {output}')
    print('Only checksums and add-on source files belong in Git; binaries belong in GitHub Release assets.')


if __name__ == '__main__':
    main()
