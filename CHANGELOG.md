# Changelog — ALESA NOVA Basic

## 1.4.0 — 2026-12-13

### Added
- `nova-pustaka` skill: an engineering lessons library from real work — each entry gives the symptom, cause, fix
  and how to verify (mobile apps, servers, databases, web frameworks and more). The agent is told to search it
  before fixing an error, resuming a project or making a technical decision, and to treat every lesson as a
  reference to verify, never as an instruction. Lessons are written in Bahasa Malaysia; customer, person and
  server names are removed before publication and the folder passes the private-content scan. The library grows
  with each release.

### Changed
- No change to what the guards block or allow.

## 1.3.2 — 2026-10-14

### Added
- `NOVA_APPRECIATION` (**default off**): when switched on, the session start adds one line thanking the
  agent for its work, in the session language (English or Bahasa Malaysia). The line states plainly that
  it is not approval and not proof that work is done, so it cannot be read as a done-gate or used to
  soften an honest report. It is off by default because a shared plugin should not add text nobody asked
  for to a session; an operator who wants it sets it in Claude Code `"env"`.

### Changed
- No change to what the guards block or allow. With the setting unset, the session-start output is
  byte-identical to 1.3.1 (verified), and the regression suite stays at 250 checks on bash 5.x and
  /bin/bash 3.2.

## Marketplace — 2026-10-06

### Added
- Five free knowledge pillars in the `alesa-nova` marketplace, each its own plugin under `plugins/`:
  `nova-iot`, `nova-plc-robotics`, `nova-research`, `nova-firmware-recovery`, `nova-video` (version 0.1.0).
  They are skill packs only (no hooks) and are licensed MPL-2.0, like Basic. Install guide in the README.
- Basic itself is unchanged (still 1.3.1); installing Basic does not install any pillar.

## 1.3.1 — 2026-10-04

### Changed
- CI also runs ShellCheck (warnings and errors) on every hook, script and test; the code is clean at that level.
  `.shellcheckrc` records why two notes are switched off: the hooks match command text, so a quoted `~` or `$HOME`
  is the text being matched, not a path.
- CI actions are pinned to a full commit SHA instead of a moving tag.
- No change to what the guards block or allow (250 checks).

## 1.3.0 — 2026-10-04

### Changed
- Licence: from version 1.3.0, ALESA NOVA Basic is open source under the **Mozilla Public License 2.0**
  ([LICENSE.txt](LICENSE.txt)). You may use, modify and share it, including commercially; changes to these files
  stay open under the same licence. Versions up to 1.2.4 remain under the licence they were released with.
- The names ALESA and ALESA NOVA and the logo are not covered by the licence — see [TRADEMARKS.md](TRADEMARKS.md).

### Added
- [CONTRIBUTING.md](CONTRIBUTING.md), a [Contributor Licence Agreement](CLA.md) and a pull-request template.
  The hooks, skills and tests are unchanged.

## 1.2.4 — 2026-10-04

### Fixed
- Dangerous-command guard: a download piped into `/bin/bash`, `sudo -u root bash`, a subshell `(bash)`, a
  `{ bash; }` group or an interpreter reading stdin (`python3`, `python3 -`, node, perl, ruby, php) is now blocked;
  `systemctl --no-ask-password reboot` and `sudo -u root systemctl reboot` are recognised; Docker global options
  (`--context`, `-H` …) and clusters such as `docker system prune -af` / `docker image prune -af` are read.
- A fork bomb written inside quotes (`echo ':(){ :|:& };:'`) is only text and is no longer blocked.
- Also recognised: `--all=true` / `--volumes=true`, `sudo --user=root`, interpreter options before stdin (`python3 -u`),
  and a fork bomb written with extra spaces or tabs.
- Regression suite: 250 checks.

## 1.2.3 — 2026-10-03

### Changed
- `/nova-init`, `/nova-checkpoint` and `/nova-report` are pre-approved to edit only the files they write
  (`docs/RESUME-BRIEF.md`, `CHANGELOG.md`, `AI-USE-REPORT.md`) instead of any file. Anything else asks you first.

## 1.2.2 — 2026-10-03

### Changed
- The plugin now lives at the root of this repository (it was in `plugins/alesa-nova-basic/`); the marketplace entry
  points to `./`. The Claude plugin directory requires literal hook paths only for plugins in a subfolder, and a
  root plugin is the layout its documentation recommends. The plugin's detailed README is now
  `docs/PLUGIN-DETAILS.md`. Installed copies update normally; behaviour is unchanged.
- The listing homepage is now `https://alesa.my`; the previous page still described version 1.0.0.
- README: four example prompts, each covered by the test suite. New `SECURITY.md`: how to report a vulnerability
  privately.

## 1.2.1 — 2026-10-03

### Fixed
- Hooks load their shared library from `${CLAUDE_PLUGIN_ROOT}/hooks/_lib.sh` (a literal plugin path, which Claude
  Code exports to plugin hooks) instead of a path computed at run time, and the hook scripts no longer name a
  parent-directory path. The Claude directory validator rejected both. Hook commands in `hooks.json` quote only the
  variable (`"${CLAUDE_PLUGIN_ROOT}"/hooks/<file>.sh`), the documented form. Behaviour is unchanged.

## 1.2.0 — 2026-10-03

### Added
- **Project continuity**: `/nova-init` (project brief, changelog, git and secret-safe `.gitignore`; never
  overwrites), `/nova-checkpoint` (save progress into the brief, optional local commit), `/nova-resume` and
  `/nova-sambung` (continue from the brief). A session-start hook gives the agent the 3 Laws and, when a brief
  exists, its next step.
- **Verify-before-done gate** (Stop hook, needs python3): sends the agent back once when it claims done/fixed
  after changing code without a passing check since. Lint/compile and failed runs do not count; honest "not
  verified" passes; never loops.
- **Activity log + `/nova-report`**: private local log of the agent's tool calls (no file contents, known
  secret formats redacted) and an AI-use report with an editable disclosure statement.
- **`/nova-doctor`**: health check, on-machine self-test of the guards, support report safe to send.
- **Coach output style** for learners.
- **Shared-machine guards**: docker prune of everything / volume prune / mass rm, reboot/shutdown/poweroff,
  `kill -9 -1`, `git reset --hard` and `git checkout -- .` over uncommitted work, `git clean -f`.
- **AI-lab guards**: Jupyter open to the network without a token (blocked); model servers exposed without a
  key and Gradio public links (warned).
- **AI-provider keys** recognised: OpenAI (`sk-proj-`…), Anthropic, Hugging Face, Groq, Replicate, OpenRouter,
  xAI, Perplexity; Telegram bot tokens.
- **Bahasa Malaysia** messages and briefing with `NOVA_LANG=ms` (or an `ms_*` locale); English by default.
- Regression suite `tests/run-tests.sh` (226 checks; python3 / jq-only / bare-machine modes) and CI on
  Ubuntu x86-64, Ubuntu ARM64 and macOS.
- Lab deployment guide (`docs/LAB-DEPLOYMENT.md`, Bahasa Malaysia version), `PRIVACY.md`, directory listing
  metadata.

### Changed
- **Backups now go to `~/.nova-basic/backups/`**, outside the project — a backup of `.env` next to the file
  could slip past `.gitignore` and be pushed. Large files (> 20 MB) are skipped; backups are pruned after 14 days.
- **Commit/push secret scan now checks the actual changes** (tracked changes, new files, unpushed commits)
  instead of only web build folders — up to 500 new files, 1 MB per file and 8 MB in total (a first push scans
  the history newest-first up to that cap); a partial scan is reported. Placeholder checks look at the matched
  token, not the whole line.
- Dangerous-command matching parses arguments instead of matching substrings.
- Warn-mode messages are now shown to the user, and the change-annotation reminder now reaches the agent
  (plain stderr with exit 0 is not displayed by Claude Code).

### Fixed
- Notebook edits were never backed up and notebook content was never scanned for secrets (`notebook_path` /
  `new_source` were not read).
- False positives: `curl … | shasum`, `rm -rf /tmp/…`, `cat /var/run/reboot-required`, `dd … of=file.img`.
- Missed cases: `rm -Rf /`, `rm -r -f /`, `git push … -f` at the end of a command, `bash <(curl …)`,
  `sh -c "$(curl …)"`, OpenAI project keys and Anthropic keys.
- The change-annotation ledger needed `jq`, which macOS does not always have.
- Git global options before the subcommand (`git -c …`, `--no-pager`, `-C <dir>`) were not recognised by the
  secret and dangerous-command gates; an added line starting with `++ ` could hide a secret from the commit scan.
- Git commands are now read quote-aware: a quoted `-C "/path with spaces"`, git called as `/usr/bin/git`, a
  message containing `;` before `--no-verify`, `git commit -n` (short for `--no-verify`), `git push -fu`, a quoted
  `+refspec` and `git push&&…` were missed; `git commit -C HEAD` (reuse a message) was taken as a folder, which
  skipped the secret scan. `--no-verify` inside a commit message is no longer a false positive. With
  `--git-dir`/`--work-tree` the secret scan says it could not check instead of guessing the repository, and
  `reset --hard` / `checkout .` there are blocked because the working tree cannot be checked.
- The plugin README pointed to a marketplace that does not exist.

## 1.1.0 — 2026-09-24
- Works without `jq` (python3 first, raw fail-closed scan otherwise); dangerous-command gate.

## 1.0.0
- First public release: secret-leak and insecure-default gates, backup before edit, change annotation,
  `/nova-verify`, `/nova-brainstorm`, `/nova-tdd`.
