# homebrew-secureaudit

Homebrew tap for [SecureAudit](https://github.com/quaresma870/secureaudit) — multi-plugin security audit tool.

## Install

```bash
brew tap quaresma870/secureaudit
brew install secureaudit
```

or in one line:

```bash
brew install quaresma870/secureaudit/secureaudit
```

## Verify

```bash
secureaudit --version
secureaudit list-plugins
```

## Updating the formula after a new release

After tagging a new SecureAudit release (which triggers `publish.yml` and
lands a new sdist on PyPI), update this tap:

```bash
./bin/update-formula.sh 1.0.9
git add Formula/secureaudit.rb
git commit -m "chore: bump secureaudit to 1.0.9"
git push
```

This fetches the real sha256 of the published sdist from PyPI's JSON API and
patches `Formula/secureaudit.rb` in place — the Python dependency resources
(click, rich, pyyaml, schedule, etc.) don't need updating unless SecureAudit's
own dependency versions change.

## Testing locally before pushing

```bash
brew install --build-from-source Formula/secureaudit.rb
brew test secureaudit
brew audit --strict secureaudit
```
