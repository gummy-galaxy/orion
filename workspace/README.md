# Workspace

This folder holds the packages that make up Orion. The Luau packages are members of the Lute package workspace defined in the root [`pkg.luau`](../pkg.luau), alongside the TypeScript canvas app (`orion-app`) and Tauri desktop shell (`orion-desktop`).

## Luau package layers

Each Luau package owns one domain and exposes its public surface from `src/init.luau`. A package only depends on packages in lower layers, declared in its `pkg.luau`, and requires them through `@workspace/<package>/src`.

| Package | Layer | Holds |
| --- | --- | --- |
| [`orion-cli`](./orion-cli/) | Surfaces | The `orion` executable, commands, arguments, output formatting, aliases, and the MCP server. |
| [`orion-server`](./orion-server/) | Surfaces | The local HTTP and WebSocket server (`orion server start`), routes, file watcher, and background loops. |
| [`orion-sources`](./orion-sources/) | Outside world | Source and agent adapters (`github`, `jira`, `hop`, `claude`), ingestion, and card import. |
| [`orion-telemetry`](./orion-telemetry/) | Outside world | Usage consent, event catalog, queue storage, and batch sending. |
| [`orion-storage`](./orion-storage/) | Storage | Canvas files, the SQLite index, locking and transactions, migrations, the append-only log, and media. |
| [`orion-canvas`](./orion-canvas/) | Model | Pure operations over a canvas document: items, groups, links, placement, refs, queries, derivation, and appearance. |
| [`orion-common`](./orion-common/) | Foundation | Shared types, constants, geometry, error helpers, process runners, and platform utilities. |
| [`orion-testing`](./orion-testing/) | Dev only | Shared spec fixtures and CLI test harness (`dev_dependencies`). |
