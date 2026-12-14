# Context Tools Watchlist

Weekly tracking of context-saving tools for AI coding agents.

| Tool | Kind | Harnesses | Repo/home | Latest version | Checked |
|---|---|---|---|---|---|
| rtk | outputFilter | Claude Code, Copilot CLI, Cursor | https://github.com/rtk-ai/rtk | v1.3.1-rc.716 | 2026-12-14 |
| Tokenade | outputFilter | Claude Code, Copilot CLI, Cursor | https://github.com/pi-infected/tokenade | 2.0.17 | 2026-12-14 |
| caveman | replyStyle + outputFilter | Claude Code (plugin) | https://github.com/JuliusBrussee/caveman | v5.1.0 | 2026-12-14 |
| Headroom | onDemand + outputFilter | Claude Code, Cursor, OpenCode | https://github.com/headroomlabs-ai/headroom | 0.46.0 | 2026-12-14 |
| Serena | codeSearch | Claude Code | https://github.com/oraios/serena | 2.0.0 | 2026-12-14 |
| codegraph | codeSearch | Claude Code, Cline, Cursor | https://github.com/colbymchenry/codegraph | 1.6.7 | 2026-12-14 |
| claude-context | codeSearch | Claude Code | https://github.com/zilliztech/claude-context | unversioned (main branch) | 2026-12-14 |
| claude-mem | memory | Claude Code (plugin) | https://github.com/thedotmack/claude-mem | v17.4.1 | 2026-12-14 |

## New Candidates (First Check)

Kinds are the descriptor kinds in `docs/CONTEXT-TOOLS.md`. Latest version is the
GitHub release on the date checked.

| Tool | Kind | Harnesses | Repo/home | Latest | Status | Notes |
|---|---|---|---|---|---|---|
| token-optimizer-mcp | onDemand | Claude Code, multiple CLI clients | https://github.com/ooples/token-optimizer-mcp | v7.5.1 | candidate | MCP server, claims 60-90% reduction |
| squeez | outputFilter | Claude Code, OpenCode, Copilot CLI, others | https://github.com/claudioemmanuel/squeez | v1.50.0 | candidate | Hook plus MCP server, claims up to 95% bash compression |
| winnow | outputFilter | Claude Code, generic | https://github.com/jpoindexter/winnow | no release (pushed 2026-07-09) | candidate | Recoverable compression, claims 40-95% |
| mcp-compressor | onDemand | Claude Code (MCP) | https://github.com/atlassian-labs/mcp-compressor | unversioned | candidate | Schema compression proxy, claims 70-97% |
| context-firewall | onDemand | Claude Code, Cursor | https://github.com/alepha188838884/context-firewall | v0.4.0 | candidate | Wraps MCP servers, claims 60-95% output reduction |
| context-compress | outputFilter | Claude Code (MCP + hook) | https://github.com/Open330/context-compress | v2026.8.3 | candidate | Structural compression, claims 99.2% reduction |
| Ponytail | replyStyle + outputFilter | Claude Code (plugin) | https://github.com/DietrichGebert/ponytail | v5.4.0 | **NEW** | Decision-ladder skill; claims -53% code, -45% tokens on 39-task benchmark |
| token-saviour | composite | Claude Code, Codex | https://github.com/vagkaratzas/token-saviour | unversioned | **NEW** | Bundles Serena, rtk, caveman, Ponytail; claims -70% tokens |
| mcp-token-savers | composite | Claude Code, Codex, Cursor, Windsurf | https://github.com/g-shevchenko/mcp-token-savers | unversioned | **NEW** | Curated MCP collection; 75.5% reduction on 12-task benchmark |
| TZeroAlgorithm | codeSearch | Cursor, Claude Code, local LLMs | https://github.com/toprakahmetaydogmus/TZeroAlgorithm | unversioned | **NEW** | Deterministic AST Context Compressor + MCP; claims 85-95% cut |
| token-crunch | outputFilter | Claude Code | https://github.com/micaelmalta/token-crunch | unversioned | **NEW** | Deduplicates repeated tool outputs, context compaction at threshold |
| mcp-context-proxy | onDemand | Claude Code | https://github.com/kira-autonoma/mcp-context-proxy | unversioned | **NEW** | MCP proxy with lazy schema loading; claims 4-32x schema reduction |
| context-optimizer | — | Claude Code | https://github.com/egorfedorov/claude-context-optimizer | v5.0.2 | not a saver | Tracks usage and reports waste; shrinks nothing itself |
| context-compress (vidanov) | — | Claude Code, others | https://github.com/vidanov/context-compress | no release (pushed 2026-05-26) | stale | Same name as Open330's; compresses instruction files |
| ReCompress | — | Generic (research) | — | — | research | UC Berkeley hackathon prize, model-based |
| CtxGuard | — | Generic (research) | — | — | research | Governance gateway, Chinese docs |
| claude-code-hooks | — | Claude Code | — | — | research | Plugin marketplace, not itself a saver |
