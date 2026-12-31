# Instructions for AI agents

You are working on Island, a Quickshell plugin for Omarchy (QML and plain
JavaScript at the root) with desktop apps in Rust under `desktop/`. The full
rules are in [CONTRIBUTING.md](CONTRIBUTING.md); read it before you change
anything. In short:

1. **Don't change existing behaviour.** A new feature gets its own setting,
   off by default. A change to something that already exists (actions,
   read/unread rules, history, animation or hover timings, defaults) also
   goes behind a setting whose default keeps the current behaviour. Don't
   "improve" things you were not asked to touch.
2. **One subject per pull request.** Leave unrelated refactors and timing
   tweaks out.
3. **List every user-visible change** in the pull request description, and
   keep it up to date when you add commits.
4. **Run `node --test 'test/*.test.mjs'`** before you finish, and add tests
   for new logic. Put logic in the pure `.js` models so it can be tested, not
   inline in QML. For `desktop/`: `cargo fmt --all --check`, `cargo clippy
   --workspace --all-targets -- -D warnings`, `cargo test --workspace`.
5. **A setting touches** `IslandSettings.js`, `manifest.json`,
   `shared/texts.json` (en, es, pt; then `node scripts/gen-shared.mjs`, never
   edit `IslandStrings.js` by hand), and both `README.md` and `README.es.md`.
6. **Add a `CHANGELOG.md` entry** under `## [Unreleased]`. Don't bump
   versions.
7. **Security:** no new network requests or dependencies without the
   maintainer agreeing in an issue; run commands as argument lists, never as
   shell strings built from outside text; show outside text as plain text;
   never commit secrets or personal data.
8. **Be honest about testing.** Say exactly what was run and what was only
   reasoned about. You cannot see the island on screen: say so, and list
   what the human still has to check by hand (several screens, each bar
   edge, full screen, glassy bar, suspend and resume).
9. **Don't touch** `.github/workflows/`, release tags or version numbers
   unless the task is about them.
