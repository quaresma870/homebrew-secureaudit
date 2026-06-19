#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# Updates Formula/secureaudit.rb with the real sha256 of the published sdist.
# Run this after each PyPI release (the GitHub release workflow can call this
# automatically — see .github/workflows/bump-formula.yml in this repo).
#
# Usage: ./bin/update-formula.sh 1.0.8
# ──────────────────────────────────────────────────────────────────────────────

set -euo pipefail

VERSION="${1:?Usage: update-formula.sh <version>}"
FORMULA="Formula/secureaudit.rb"

URL="https://files.pythonhosted.org/packages/source/s/secureaudit/secureaudit-${VERSION}.tar.gz"

echo "Fetching sdist metadata for secureaudit ${VERSION}..."
JSON=$(curl -sf "https://pypi.org/pypi/secureaudit/${VERSION}/json")

SHA256=$(echo "$JSON" | python3 -c "
import json, sys
data = json.load(sys.stdin)
sdist = next((u for u in data['urls'] if u['packagetype'] == 'sdist'), None)
if not sdist:
    print('ERROR: no sdist found for this version', file=sys.stderr)
    sys.exit(1)
print(sdist['digests']['sha256'])
print(sdist['url'], file=sys.stderr)
")

REAL_URL=$(echo "$JSON" | python3 -c "
import json, sys
data = json.load(sys.stdin)
sdist = next((u for u in data['urls'] if u['packagetype'] == 'sdist'), None)
print(sdist['url'])
")

echo "Version:  ${VERSION}"
echo "URL:      ${REAL_URL}"
echo "SHA256:   ${SHA256}"

# Update the formula file
python3 - "$FORMULA" "$REAL_URL" "$SHA256" "$VERSION" << 'PYEOF'
import re
import sys

formula_path, url, sha256, version = sys.argv[1:5]
with open(formula_path) as f:
    content = f.read()

content = re.sub(r'url ".*secureaudit-[\d.]+\.tar\.gz"', f'url "{url}"', content, count=1)
content = re.sub(r'sha256 "[a-fA-F0-9]{64}"', f'sha256 "{sha256}"', content, count=1)
content = re.sub(r'PLACEHOLDER_UPDATE_AFTER_FIRST_PYPI_RELEASE', sha256, content, count=1)

with open(formula_path, "w") as f:
    f.write(content)

print(f"Updated {formula_path} for version {version}")
PYEOF

echo ""
echo "Done. Review the diff, then commit:"
echo "  git add ${FORMULA}"
echo "  git commit -m 'chore: bump secureaudit to ${VERSION}'"
echo "  git push"
