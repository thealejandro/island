## What changes

<!-- Everything a user could notice, not only the main feature. -->

## Why

## How it was tested

<!-- What you ran, what you checked by hand, and what you did NOT try. -->

## Checklist

See [CONTRIBUTING.md](https://github.com/thealejandro/island/blob/main/CONTRIBUTING.md).

- [ ] One subject only
- [ ] Nothing changes for people who don't turn it on: new behaviour has its own setting, and the default keeps things as they were
- [ ] The description above lists every change in behaviour
- [ ] `node --test 'test/*.test.mjs'` passes, with tests for the new logic
- [ ] Settings: `IslandSettings.js`, `manifest.json`, `shared/texts.json` (en, es, pt) and both READMEs
- [ ] `CHANGELOG.md` entry under Unreleased
- [ ] No new network requests, dependencies or shell strings built from outside text (or they are explained above)
- [ ] I read the whole diff myself, also the parts an AI agent wrote
