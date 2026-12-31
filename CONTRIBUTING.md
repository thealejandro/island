# Contributing to Island

Thanks for wanting to help. These rules apply to everyone who opens a pull
request, and to any AI agent working on their behalf. A pull request that
follows them gets reviewed and merged much faster.

Small fixes can go straight to a pull request. For a new feature, or for
anything that changes how the island already behaves, open an issue first
so the idea is agreed before you write the code.

## The rules

### 1. Nothing changes for people who did not ask for it

- A new feature comes with its own setting and starts **off** (or at a
  default that leaves the island exactly as it was).
- Changing what the island already does (what a button does, when a
  notification counts as read, what is kept in the history, animation and
  hover timings, default values) also needs a setting whose default keeps the
  current behaviour. If you think the default itself should change, say so in
  an issue first.
- Bug fixes are the exception: explain what was broken and how to see it.

### 2. One subject per pull request

A feature, a fix or a refactor, not the three together. Changes that are not
needed for the subject of the pull request go in another one.

### 3. Describe every change in behaviour

The description lists **everything** a user could notice, not only the main
feature. If a later commit adds something else, update the description. A
reviewer should never find a change in the diff that the description does not
mention.

### 4. Tests

- Run the suite before you push; it needs Node 22 or newer and nothing else:

  ```bash
  node --test 'test/*.test.mjs'
  ```

- New logic goes in the pure `.js` models (`IslandModel.js`,
  `NotificationModel.js`, `IslandGeometry.js`…), not inline in the QML, and
  comes with tests in `test/`.
- If you touch `desktop/`, also run `cargo fmt --all --check`,
  `cargo clippy --workspace --all-targets -- -D warnings` and
  `cargo test --workspace` from that folder.
- CI must be green. On a first contribution it waits for the maintainer to
  let it run.

### 5. Say what you tried by hand, and what you did not

Tests don't cover the QML. In the description, list what you checked on a
real session and what is still untested. Things that usually matter:

- more than one screen;
- the bar on each edge (top, bottom, left, right) and hidden;
- a full-screen window;
- the glassy and the solid bar;
- suspend and resume, plugging and unplugging the charger;
- `animations: false`.

"I have not tried X" is a perfectly good answer; leaving it out is not.

### 6. A new or changed setting touches all of these

- `IslandSettings.js` (the `SCHEMA`), and `manifest.json` to match (a test
  compares them);
- its texts in `shared/texts.json`, in English, Spanish and Portuguese, then
  `node scripts/gen-shared.mjs` (never edit `IslandStrings.js` by hand);
- the settings table and the relevant section in **both** `README.md` and
  `README.es.md`.

### 7. Changelog

Add an entry under `## [Unreleased]` in `CHANGELOG.md` (Added, Changed or
Fixed), written for the person who uses the island. Don't bump version
numbers; the maintainer does that on release.

### 8. Security and privacy

The island runs inside the user's shell and reads their notifications, so:

- no new network requests, telemetry or downloads without an issue agreeing
  to them first, and never on by default;
- commands are run as an argument list (`["cmd", "arg"]`), never as a shell
  string built from text that comes from outside (notifications, track
  names, file contents, settings);
- text from outside is shown as plain text (`textFormat: Text.PlainText`);
- no new dependency without saying so in the description, and why;
- no secrets, tokens, personal paths or personal data in code, tests,
  pictures or commit messages;
- anything that polls (timers, reading files) runs only while its feature is
  on and visible, and the description says how often.

### 9. Commits

[Conventional Commits](https://www.conventionalcommits.org/): `feat`, `fix`,
`refactor`, `docs`, `test`, `chore`…, with the area in brackets when it helps
(`omarchy`, `desktop`), for example `fix(omarchy): …`. Short summary, in the
present tense. English or Spanish are both fine.

## If you use an AI agent

You are welcome to. You are also responsible for what it writes:

- read the whole diff yourself before you open the pull request;
- the rules above apply to the agent's work exactly as to yours, and
  [AGENTS.md](AGENTS.md) gives them to the agent in short form;
- don't claim a test or a manual check that was not actually run.

## Reporting a security problem

Please don't open a public issue. Use "Report a vulnerability" in the
repository's Security tab.
