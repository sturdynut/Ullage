# CLAUDE.md

Guidance for working in this repository.

**Start here:** this file, then [`README.md`](README.md) for the product, then
[`docs/OBSERVED-FORMAT.md`](docs/OBSERVED-FORMAT.md) for what transcripts
actually look like on disk. [`docs/TRACER-BULLET-PLAN.md`](docs/TRACER-BULLET-PLAN.md)
is the original plan and is historical — the milestones in it are all done.

## What this is

Ullage reads AI coding-agent session transcripts from disk, persists every API
call as a row in a local SQLite database, and shows how full the live session's
context window is. A macOS menu bar app backed by a Swift-package collector and
a debug CLI. Everything is local; nothing is uploaded, with three deliberate exceptions and
no others. `ullage otlp` exports to an OpenTelemetry collector when invoked —
never in the background, never from the app. And `ullage serve`, *once a device
has subscribed to alerts*, sends a notification through that device's push
service; the body is encrypted to the device's own key, so the relay carries
ciphertext, but the fact and timing of a send are visible to it. Nothing
subscribes by default. And with *Check Claude plan limits* switched on (off by
default), the app asks `api.anthropic.com/api/oauth/usage` for plan limits every
5 minutes with Claude Code's own OAuth token, read from the Keychain and never
refreshed; `ullage limits --fetch` does the same once. Serving itself uploads nothing: the page is bound to
127.0.0.1 and `tailscale serve` fronts it for your own devices.

Ullage reads Claude Code's config and writes it in exactly one case: a token
saver switch (popover, or `ullage savers enable|disable`) edits
`~/.claude/settings.json` / `~/.claude.json` for that one saver. It backs the
file up first, and parks what it removes rather than deleting it
(`SaverSwitchboard`). Installing or uninstalling a saver runs *that tool's own*
documented commands (`SaverInstaller`), only when the user picks it, confirms
after seeing every command, and watches them run in Terminal (or their own
shell, for the CLI). Ullage never installs anything on its own and never
reimplements an installer.

### Harness support

Eighteen harnesses, each a `Harness` adapter (`Harness.swift`, one file per
harness in `Sources/UllageCore/Harnesses/`, a write-up in `docs/harnesses/`).
`ullage harnesses` prints what each records. The exact ones, verified on disk:

| Harness | Reads | Occupancy |
|---|---|---|
| Claude Code | `~/.claude/projects/**/*.jsonl` | every call; window by model lookup |
| OpenAI Codex CLI | `~/.codex/sessions/**/*.jsonl` | every call; window reported |
| Cursor | `~/.cursor/**/agent-transcripts/**/*.jsonl` | **none**, activity only |

Read from each tool's own source code, not yet seen on a real Mac: OpenCode,
Pi, Amp, Gemini CLI, Qwen Code, Goose, Cline, Roo Code, Kilo Code (every call);
Copilot in VS Code (per request); Crush (latest turn only); Aider (rounded, so
estimated, no gauge); Factory Droid, Copilot CLI, Zed (activity only). Not read
at all: Kiro, Continue, Windsurf, Warp and every cloud/web session
(`docs/harnesses/unsupported.md`). **The rule that predicts supportability:**
local-first CLI agents write the API usage block into their transcripts because
they need it offline; subscription-metered IDEs keep usage on their servers.

- **A harness says what it can't do.** `HarnessCapabilities` is honest per
  harness, and `HarnessSupport` turns it into "What <harness> records" on the
  Session page and the phone, and a notice in place of a gauge. Nothing
  downstream checks which harness it is.
- **Windows for non-Claude models come from models.dev**, generated into
  `ModelWindows.swift` by `scripts/model-windows.py`: prompt capacity
  (`limit.input`, else `limit.context`), matched exactly or by dated snapshot,
  never by prefix. An unknown model gets no window, never the fallback.
- **Claude doesn't claim a `.jsonl` inside another harness's folder**
  (OpenCode's data folder holds git checkouts and trace logs).

## Quick start

```bash
swift build
swift test                 # 427 tests on macOS; on Linux all but the CryptoKit and AppKit ones
scripts/install-app.sh     # build, bundle Ullage.app, install to /Applications
.build/debug/ullage backfill   # ingest everything on disk
```

CLI: `ingest`, `backfill`, `watch`, `sessions`, `latest`, `history [--days N]`,
`composition <session>`, `agents <session>`, `env <session>`, `serve`,
`push [--test]`, `otlp`, `limits [--fetch]`, `savers [session]`,
`rebuilds [session]`, `rebuilds --days N`, `savers --days N`, `savers enable|disable <name> [--dry-run]`,
`savers install|uninstall <name> [--dry-run] [--yes]`, `savers config <name>`, `info`.

- **Core builds and tests on Linux.** `Sources/UllageCore` and `Sources/ullage`
  have no macOS-only imports, with one guarded exception: `WebPush.swift` is
  `#if canImport(CryptoKit)` and everything that calls into it is guarded the
  same way. `Sources/UllageApp` is `#if os(macOS)` throughout.
  Any rule that can live in Core does, so it is testable without a UI.
- **Run the app via `scripts/install-app.sh`, not `swift run`** — a menu bar item
  needs the `.app` bundle (LSUIElement, bundle id, icon). The script quits a
  running copy and waits for it to exit before reinstalling.
- Database: `~/Library/Application Support/com.sturdynut.ullage/telemetry.db`
  (WAL). Override with `--db` or `$ULLAGE_DB`; move the source with
  `$CLAUDE_CONFIG_DIR` / `$CODEX_HOME` / `$CURSOR_HOME`. Tests use temp databases.

## The one formula

```
context_tokens = input + cache_write + cache_read     // all prompt-side
occupancy      = context_tokens / window_limit
```

Verified by hand against Claude Code's `/context`: it showed `129.1k/1m (13%)`
while Ullage showed `129,096 / 1,000,000` for the same turn.

**Token semantics differ per harness — this is the single easiest thing to get
wrong.** Claude's `input_tokens` is only the *uncached remainder*, so the three
counters are summed. Codex's `input_tokens` is the *whole prompt, cached
included*, so it is split back into the four counters (`input = total - cached -
cache_write`) which then sum to the same total. Cursor reports nothing.

## Non-negotiable rules

These come from real traps in the data. Breaking one produces numbers that look
plausible and are wrong.

1. **A subagent is its own context stream, never a turn of its parent.** Its
   lines live in `<session>/subagents/agent-<id>.jsonl` and carry the *parent's*
   `sessionId`, so the key for turn index, context delta and occupancy is
   `(session_id, agent_id)` — `agent_id IS NULL` being the main thread. The menu
   bar gauge filters to the main thread: an agent's window is not the session's,
   however recently it spoke.
2. **Keep the four token counters separate forever** (`input`, `output`,
   `cache_read`, `cache_write`). A heavy session is ~99% cache reads, so any
   single "total tokens" number is a cache-read number in disguise. Charts pick
   one counter; they never sum them.
3. **Never estimate a measurement.** If a harness does not report tokens, the
   row carries `confidence = unmeasured`, a nil window, and no occupancy — it
   does not get a guessed percentage. `confidence` exists precisely to keep an
   estimate-only source from contaminating exact rows.
4. **`output_tokens` is a mid-stream snapshot and undercounts.** The upsert takes
   `MAX(existing, incoming)`. Never invent a correction factor — store what was
   reported.
5. **Transcript formats are not contracts.** They are private and versioned.
   Guard every field access, default missing counters to 0, count and skip
   malformed lines, never throw out of a parser. Unknown line types are expected.
6. **Estimated figures are labelled as estimates.** Tool-result and CLAUDE.md
   sizes are length estimates (~4 bytes/token), never real token counts.
7. **A counter's meaning travels with it.** `gen_ai.usage.input_tokens` means
   the whole prompt; Claude's `input_tokens` means the uncached remainder. The
   OTLP export sends `context_tokens` under the standard name and the four
   counters under `ullage.tokens` — see `docs/OPENTELEMETRY.md`. Exporting a
   number under a name that means something else is the same error as
   estimating one, committed in a dashboard where nobody can see it.
8. **If the disk disagrees with the parser, the disk wins.** After a harness
   upgrade, re-run `scripts/recon.sh`, record divergences in
   `docs/OBSERVED-FORMAT.md`, fix the parser, and bump its `version`.
9. **Plan limits are percentages, never tokens.** Neither vendor states a
   subscription limit in tokens, so none is derived. A reading taken before
   its window reset says nothing about now and is shown as reset, not as a
   number; the tokens shown beside a limit are Ullage's own count, a floor, and
   only beside plan-wide limits (a per-model limit's window would count every
   model). Claude's come from the undocumented `/api/oauth/usage` — parse it
   like a transcript, and never refresh Claude Code's token.
10. **A token saver's saving is its own claim, kept out of the gauge.** rtk,
    Tokenade and Headroom shrink what the model sees before Ullage sees it, so
    their saving comes from their own ledgers and is shown with `≈`. It never
    enters a counter, occupancy or composition. Savings *may* be totalled —
    across tools, per session, per period (`SavingsSummary`) — on one basis
    (tokens not sent, over every prompt a result stayed in) with a call two
    tools both shortened counted once. With/without comparisons (caveman, code
    search, memory) are never added to a total: they compare different work.
    Say it once, behind the ⓘ; don't repeat caveats on the page.

## Architecture and conventions

- **One parser per harness, one row shape.** `ClaudeCodeParser`, `CodexParser`
  and `CursorParser` all emit `ParsedLine` (calls, tool results, events).
  `TranscriptFormat.detect(path:)` routes a file to the right one, so the store,
  CLI and UI stay vendor-agnostic. Add a harness by adding a parser, not by
  branching downstream.
- **Self-contained lines can be tailed; others cannot.** Claude lines each carry
  their own session, model and cwd, so files are read incrementally from a byte
  cursor. Codex and Cursor lines are not self-contained (model/cwd/timestamps
  come from earlier lines or the file itself), so those formats set
  `reingestsWholeFile` and are re-read from zero on change. Dedupe keys make
  that idempotent.
- **Window-less rows never drive the gauge.** `latestCall()` filters
  `window_limit IS NOT NULL` so a Cursor session cannot hijack the menu bar
  percentage, while still appearing in `sessions` and history.
- **The popover expands in place; the main window is everything.** The
  popover is the headline, bar, chart and one row per section. Clicking a row
  expands it inline to that section's detail (the state is remembered); its ↗,
  and **Open Ullage**, open the page in `MainWindow` (Overview, Context,
  Session, Agents, Token savers, History, Plan limits). The phone page is
  structured differently: an Overview of rows, each sliding its page
  in, with `#page=<id>` in the address so Back closes it.
- **Logic in Core, not in views.** A rule that decides what to show is written
  and tested in `UllageCore`; SwiftUI only renders it. Hence `MenuBarState`,
  `SessionHistory`, `Composition` as plain structs — and `CompositionTreemap`,
  which positions and labels every tile so `CompositionView` only draws them.
  The explorer window's tree (`CompositionNode`), its squarified layout and the
  grouping of tool calls by target (`ToolTargets`) live there too.
- **Collapsed sections are one `Readout` line.** Every section under the chart
  collapses to a `[Readout]` built in Core and drawn by `ReadoutLine`: `label
  value`, one separator, orange on the item that needs attention and never on
  the whole line, problems first. `ReadoutWidthTests` checks every line fits the
  popover (332pt) at worst-case values; a new collapsed line gets a case there.
  Figures in different units never share a line or a column.
- **Nothing destructive is the default.** An alert for an action that removes
  something outside Ullage's own folder makes Cancel the Return default
  (`InstallConfirmation`). A saver switch shows what changed on its own row
  ("Off from the next session", with Undo until the popover closes), not in a
  message shared by the popover. A Terminal install reports back through a
  marker file its script writes its exit status to (`SaverInstaller.script`);
  the result stays on the row until it has been seen once.
- **Help is one text, in Core.** `HelpText.sections` is the one sheet the Explain button opens, for the
  popover's `HelpButton` and the phone page (written into the page when it is
  served). Each topic is one line of context, then the questions a reader
  would ask, collapsed until opened, each with what it is and why it matters;
  a question about a chart mark draws that mark exactly as the chart does. A
  new section or mark gets its question there, in plain words.
- **The usage dashboard uses active time.** `UsageDashboard` counts only gaps
  between a session's calls no longer than the idle gap. Its Mac window, CLI
  and phone `dashboard.json` draw the same Core model; counters are selected,
  never summed.
- **Fixed order for anything colour-coded.** Composition segments and history
  projects keep a stable order so a colour follows an entity, never its rank.
  The composition treemap is *ordered*, not squarified, for the same reason —
  squarifying re-sorts by size, so tiles would swap places every turn — and a
  tool's shade comes from its name, not its position; the long tail folds into
  "Other" rather than cycling hues. The explorer window does squarify: it draws
  one level at a time, large, where legibility matters more than stillness.
- **A cache rebuild is measured, and named by its cause.** `CacheRebuilds`
  flags a turn whose `cache_write` is over half its context (context 50k+,
  not right after a compaction), then names the cause in order: expired (a
  gap over the cache's lifetime: an hour, where 267 of 275 such turns rebuilt
  on real data, or five minutes when the turn's own write says so), model
  changed, upgraded (Claude Code's version changed), effort changed, a slash
  command, unknown. The figure shown is that
  turn's own `cache_write`; nothing is priced or called wasted. Only the three
  causes the session produced (`isAvoidable`) reach the collapsed line; expired,
  upgraded and unknown are shown but not put on the user. The turn after a compaction
  boundary or a `/clear` command is skipped, not approximated by a ratio.
- **Compaction is a first-class event.** Context falls off a cliff at a
  compaction boundary: `context_delta` is NULL across it, charts mark it, and
  composition restarts the window at the post-compaction summary.
- **The agent tree is assembled from two sides, in either order.** The child's
  transcript and its `.meta.json` sidecar give identity, type and the name the
  parent wrote; the parent's `toolUseResult` gives how the run ended. Neither
  overwrites the other with nil, and the *parent agent* is derived on read from
  `tool_call` → `call.agent_id` so ingest order cannot strand an edge. Nesting
  falls out of that join for free.
- **Two things send, and both are pulled or opted into.** `ullage otlp` is
  the export: it runs when invoked, `--dry-run` prints the exact payloads, and
  nothing runs it in the background. OTLP JSON is written by hand
  (`OpenTelemetry.swift`) rather than by taking a dependency: the package has
  none beyond system SQLite, and an exporter should not drag gRPC into a menu
  bar app. Metrics are cumulative and therefore idempotent; spans are not, so
  they follow a per-endpoint cursor. The other sender is `serve`'s alert push,
  which only exists once a device has subscribed from the page, and only ever
  goes to that device's push service, encrypted to that device's key. There is
  no third.
- **`serve` binds loopback and offers no way not to.** Reaching it from a
  phone is `tailscale serve`'s job, which means exposure is granted and revoked
  outside Ullage and there is no flag anyone can leave switched on by accident.
  The page is a string constant in Core (`WebPage.swift`) so the CLI and the app
  can both serve it without a resource bundle, and it fetches `state.json`,
  whose shape is built by `ServeSnapshot` and `ServeDetail` from the *same* Core
  rules the popover draws (`SessionInfo`, `SaverPanel`, `PlanLimitFormatter`,
  `AgentTree`) — a second set of display rules would be a second set of bugs.
  Anything the popover shows is computed in Core first, then drawn by both.
  The host allowlist is not decoration: a loopback server with no `Host` check
  is readable by any web page the user visits, via DNS rebinding.
- **One endpoint changes the Mac, and only this page may call it.**
  `POST /savers` switches, undoes, installs and uninstalls token savers through
  `SaverControl` — the same switchboard and installer as the app. It requires
  the page's own `Origin` and an `X-Ullage` header: a loopback server can be
  POSTed to by any page the Mac's browser has open, the host check does not
  stop that, and a custom header forces a CORS preflight this server never
  answers. Installs run in a Terminal window on the Mac with the same exit
  marker; a plan that needs a person (a browser sign-in) is refused from the
  phone. Nothing else on the page writes.
- **Alerts are edge-triggered, and the edge is persisted.** Level-triggered is
  the obvious implementation and the wrong one: it notifies on every turn above
  the threshold. `AlertRule` fires once per rung per stream, re-arms when a
  compaction drops the window below all of them, and records what it said in
  `push_alert` so restarting `serve` does not re-announce. Main thread only
  (rule 1), measured rows only (rule 3), and recent rows only — a backfill
  crosses 85% thousands of times and none of it is news.
- **Push crypto is the one macOS-only thing in Core.** `WebPush.swift` is behind
  `#if canImport(CryptoKit)` rather than taking `swift-crypto` as the package's
  first dependency; a Linux box serves the gauge and cannot push, which is the
  right trade for a machine with no menu bar either. It was verified against
  node's `http_ece` — the library `web-push` uses — which decrypts what it
  produces, and the VAPID JWT against `crypto.verify`. Note `UllageCore` ships
  its own `SHA256`, so CryptoKit's needs qualifying as `CryptoKit.SHA256`.
- **Token savers are detected from hook runs, not config.** Claude Code writes
  every hook it runs as an `attachment` line (command, `toolUseID`, stdout,
  stderr, exit code); parser v4 keeps them as `hook` events and slash commands
  as `command` events. That is how a hook that runs but fails (rtk's hook with no
  `rtk` binary) is told apart from one that works. Config is read only to know
  what can be switched now. Logic lives in `TokenSavers`, `SaverReport`,
  `SaverLedgers`, `SaverPanel`, `SaverDetail` (the window's ranges) and
  `SaverSwitchboard`.
- **A context tool's value is drawn as before and after.** `SaverChart`
  turns a `SaverDetail` into cards of paired bars (took in vs passed on, per
  local day; without vs with for comparisons), drawn by the window (Swift
  Charts), the phone (SVG in `WebPage`, the same palette) and the CLI.
  `SavingsSummary` totals the claims across tools, per bucket and per session
  for the Savings page (rule 10). `SaverValue` grades the figures behind them
  and supplies the costs, each with an `Evidence` grade
  (measured, estimated, claimed, compared, derived). A claim placed on the
  Bash call it names (rtk's `hook_decisions`) is carried over the prompts the
  result stayed in until a compaction — `derived`, labelled "claim × prompts":
  a running total of tokens sent, never room in the window, never a counter.
  With-vs-without comparisons are their own group (neither saving nor cost),
  within one harness and the days both sides have sessions. rtk's `history.db` is WAL: a read-only
  open fails when rtk isn't running (no `-shm`), so it is then read as
  immutable, which is exact because there is no `-wal` either.
- **Context tools are descriptors, not cases.** rtk, caveman, Serena,
  claude-mem and the rest are `ToolDescriptor` values (`BuiltinTools.swift`,
  or JSON in `~/.config/ullage/tools/`); see `docs/CONTEXT-TOOLS.md`. Rows,
  installs, switches and help branch on the tool's `kind`, never on which tool
  it is: a `switch` on a specific tool is the bug this design exists to
  prevent. The only per-tool Swift is a ledger reader in `SaverLedgers.readers`.
- **`session_env` is the one irreproducible table.** MCP servers, skills and
  CLAUDE.md are snapshotted at ingest because nothing on disk records what they
  were when a session ran. It is Claude-Code-only; other vendors skip it.

## Adding a new harness

Follow the brief the eighteen were built from: read the harness's own writer
code first and cite it, map to the four counters (rule 2), set capabilities
honestly, and add one line to `HarnessRegistry.extra`.

1. **Investigate before coding.** Find the harness's local data and answer one
   question: *does it record per-turn prompt tokens and the context window?*
   Grep its data directory for `token`, `usage`, `context_window`. If the answer
   is no, it is activity-only at best — say so rather than estimating.
2. **Write a parser** in `Sources/UllageCore` conforming to
   `TranscriptLineParser`, emitting `ParsedLine`. Set `vendor`, the right
   `confidence`, and a `version`. Keep it stateful only if the format requires it.
3. **Route it:** add a case to `TranscriptFormat` (`detect`, `makeParser`,
   `reingestsWholeFile`) and a `*Paths` enum, then add its root to
   `TranscriptSources.roots()` so the tailer, CLI and `info` all see it.
4. **Test against real data first**, then write unit tests driven through the
   parser (so they run on Linux). Validate with `ullage ingest <dir> --db /tmp/x`
   and check `sessions` / `composition` output looks sane.
5. **Update the docs — always, in the same change:** `README.md` (intro line,
   the supported-harness and limitations bullets), this file's harness table, and
   the GitHub repo description via
   `gh repo edit sturdynut/Ullage --description "..."`. Keep the not-supported
   list honest.

## Workflow

Work on a branch; open a PR into `main` and merge it. The repo's own default
branch is `claude/two-slices-link-empty-repo-51t02z`, but `main` is kept current
— update both when they diverge. Reinstall with `scripts/install-app.sh` after
any app change so what is running matches what is committed.

## Releasing

Homebrew installs from `sturdynut/homebrew-tap` (`Formula/ullage.rb`), which
builds a tagged release from source. To release:

1. Merge to `main`, then `git tag -a vX.Y.Z -m "Ullage X.Y.Z"`, push the tag,
   and `gh release create vX.Y.Z`.
2. `curl -sL https://github.com/sturdynut/Ullage/archive/refs/tags/vX.Y.Z.tar.gz | shasum -a 256`.
3. In the tap, set the formula's `url` and `sha256`, then
   `brew audit --strict --online sturdynut/tap/ullage` and
   `brew reinstall --build-from-source sturdynut/tap/ullage && brew test sturdynut/tap/ullage`.

The formula builds with `--disable-sandbox` (SwiftPM's sandbox can't start
inside Homebrew's) and bundles the app with `scripts/bundle-app.sh`, the same
script `install-app.sh` uses. Its `license` is `:cannot_represent`: PolyForm
Shield isn't in Homebrew's SPDX list.

## Layout

- `Sources/UllageCore` — parsers, ingestor, SQLite store, all analysis/display logic.
- `Sources/ullage` — the debug CLI.
- `Sources/UllageApp` — menu bar popover + history window (macOS only).
- `Tests/UllageCoreTests` — everything above, off temp databases and fixtures.
- `docs/` — observed transcript format, the OTLP export reference, the original
  plan, screenshots.
- `scripts/recon.sh` — transcript reconnaissance and fixture scrubbing.
- `scripts/install-app.sh` — build, bundle, sign, install the app.
- `scripts/bench-savers/` — runs context tools against plain Claude Code on
  fixed tasks and records what each session cost; results are checked in.

## Gotchas

- A SwiftUI `Text` with an inline SF Symbol **drops the symbol** inside
  `MenuBarExtra`. The menu bar label is drawn as a template `NSImage` instead.
- `head` closing a pipe under `set -o pipefail` kills the producer with SIGPIPE
  and aborts the script; `scripts/recon.sh` tolerates that on every truncated
  pipeline.
- Claude Code deletes transcripts older than `cleanupPeriodDays` (default 30)
  silently. Anyone relying on history should set it to 3650 first.
