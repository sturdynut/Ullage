# Context Tools Watchlist

Weekly tracking of context-saving tools for AI coding agents.

| Tool | Kind | Harnesses | Repo/home | Latest version | Checked |
|---|---|---|---|---|---|
| rtk | outputFilter | Claude Code, Copilot CLI, Cursor | https://github.com/rtk-ai/rtk | v1.3.0 | 2026-12-07 |
| caveman | replyStyle | Claude Code (plugin) | https://github.com/JuliusBrussee/caveman | v5.1.0 | 2026-12-07 |
| Headroom | onDemand | Claude Code, Cursor | https://github.com/headroomlabs-ai/headroom | 0.45.0 | 2026-12-07 |
| Serena | codeSearch | Claude Code | https://github.com/oraios/serena | 2.0.0 | 2026-10-19 |
| codegraph | codeSearch | Claude Code, Cline, Cursor | https://github.com/colbymchenry/codegraph | 1.6.7 | 2026-12-07 |
| claude-context | codeSearch | Claude Code | https://github.com/zilliztech/claude-context | 0.1.14 | 2026-06-08 |
| claude-mem | memory | Claude Code (plugin) | https://github.com/thedotmack/claude-mem | v17.2.5 | 2026-12-07 |
| Tokenade | outputFilter | Claude Code, Copilot CLI, Cursor | https://github.com/pi-infected/tokenade | unconfirmed (repo status unclear) | 2026-12-07 |

## New Candidates (First Check)

Kinds are the descriptor kinds in `docs/CONTEXT-TOOLS.md`. Latest version is the
GitHub release on the date checked.

| Tool | Kind | Harnesses | Repo/home | Latest | Status | Notes |
|---|---|---|---|---|---|---|
| token-optimizer-mcp | onDemand | Claude Code, multiple CLI clients | https://github.com/ooples/token-optimizer-mcp | v7.12.0 | candidate | MCP server, claims 60-90% reduction |
| squeez | outputFilter | Claude Code, OpenCode, Copilot CLI, others | https://github.com/claudioemmanuel/squeez | v1.50.0 | candidate | Hook plus MCP server, claims up to 95% bash compression |
| winnow | outputFilter | Claude Code, generic | https://github.com/jpoindexter/winnow | no release (pushed 2026-07-09) | candidate | Recoverable compression, claims 40-95% |
| mcp-compressor | onDemand | Claude Code (MCP) | https://github.com/atlassian-labs/mcp-compressor | v0.40.3 | candidate | Schema compression proxy, claims 70-97% |
| context-firewall | onDemand | Claude Code, Cursor | https://github.com/alepha188838884/context-firewall | v0.4.0 | candidate | Wraps MCP servers, claims 60-95% output reduction |
| context-compress | outputFilter | Claude Code (MCP + hook) | https://github.com/Open330/context-compress | v2026.8.3 | candidate | Structural compression, claims 99.2% reduction |
| context-mode | onDemand | Claude Code | https://github.com/mksglu/context-mode | v2.2.7 | candidate | MCP server, keeps raw tool output in sandbox, claims 98% reduction |
| lean-ctx | outputFilter | Claude Code, Cursor, Copilot | https://github.com/yvgude/lean-ctx | v3.12.14 | candidate | Rust binary/MCP, compresses file reads and shell output, claims 60-99% |
| ctxfw | onDemand | All harnesses (MCP-based) | https://github.com/heuristicolab/ctxfw | v4.2.3 | candidate | MCP context firewall, collapses 50+ tools into 4 meta-tools, claims 60-95% |
| context-optimizer | — | Claude Code | https://github.com/egorfedorov/claude-context-optimizer | v5.0.2 | not a saver | Tracks usage and reports waste; shrinks nothing itself |
| context-compress (vidanov) | — | Claude Code, others | https://github.com/vidanov/context-compress | no release (pushed 2026-05-26) | stale | Same name as Open330's; compresses instruction files |
| token-savior (Mibayy) | — | Various | https://github.com/Mibayy/token-savior | v5.0+ | withdrawn | Benchmark retracted Aug 2026; no updates since Oct 15 |
| promptthrift-mcp | onDemand | Claude Code, Cursor | https://github.com/woling-dev/promptthrift-mcp | no release | early-stage | MCP, claims 70-90% reduction using local Gemma 4 |
| tokensaver (pozii) | onDemand | Claude Code | https://glama.ai/mcp/servers/pozii/tokensaver | no release | early-stage | MCP server, compression/caching/pruning, claims 97% |
| ReCompress | — | Generic (research) | — | — | research | UC Berkeley hackathon prize, model-based |
| CtxGuard | — | Generic (research) | — | — | research | Governance gateway, Chinese docs |
| claude-code-hooks | — | Claude Code | — | — | research | Plugin marketplace, not itself a saver |
