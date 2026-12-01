## Why

A local, editable Notion-like workspace demonstrates Phoenix LiveView's real-time UI model while giving users a fast place to capture structured notes. Building an MVP now establishes the core document primitives—pages, nesting, and blocks—on a simple SQLite-backed stack.

## What Changes

- Add a workspace for creating, renaming, nesting, and deleting pages.
- Add a block-based page editor supporting paragraph, heading, todo, and bulleted list blocks.
- Persist pages and blocks in SQLite through Ecto schemas and context functions.
- Add a polished LiveView UI with sidebar navigation, page canvas, and inline block editing.
- Add tests covering page/block behavior and core LiveView flows.

## Capabilities

### New Capabilities
- `workspace-pages`: Create, browse, nest, rename, and delete workspace pages.
- `page-block-editor`: View and edit ordered content blocks within a page.

### Modified Capabilities
- None.

## Impact

- **Code**: Ecto schemas/migrations, Documents context, LiveView routes/UI, components, styles.
- **Dependencies**: switch generated Postgres adapter to `ecto_sqlite3` for local persistence.
- **Systems**: SQLite database files in dev/test; LiveView-driven browser UI.
- **Non-goals**: authentication, realtime multi-user collaboration, rich media embeds, databases/tables, permissions/sharing, full Notion parity.
