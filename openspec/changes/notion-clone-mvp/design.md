## Context

Phoenix 1.8 LiveView app scaffolded in an empty repo. No DB configured locally for Postgres auth; SQLite is simpler for a self-contained clone. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- Deliver a working Notion-like MVP: nested pages sidebar + block editor on LiveView.
- Persist data in SQLite via Ecto with clear context boundaries.
- Keep UI polished, keyboard-friendly where easy, and responsive.

**Non-Goals:**
- Auth, collaboration, presence, permissions, rich embeds, file uploads, databases.
- Complex block tree/drag-drop; MVP uses ordered flat block list per page.

## Decisions

- **SQLite (`ecto_sqlite3`) over Postgres**: avoids local DB auth friction; easy local run. Alternative: Postgres, rejected for environment portability.
- **Documents context**: `NotionClone.Documents` owns Page/Block schemas and CRUD/reorder logic. LiveViews call context, no direct Repo in views.
- **Page tree by `parent_id` self-ref**: simple recursive children preload in memory for sidebar; acceptable for MVP size. Alternative: ltree/closure table, rejected as overkill.
- **Blocks as ordered rows**: `blocks` table with `page_id`, `position`, `type`, `content`, `checked`. Reorder/insert manages integer positions in transaction. Alternative: fractional indexing, rejected for MVP simplicity.
- **Single primary LiveView**: `WorkspaceLive` handles page selection, page CRUD, block editing via events; sidebar and editor are function components. Alternative: many LiveViews, rejected for shared state simplicity.
- **No JS rich text editor**: inputs/contenteditable avoided; use plain inputs/textareas and buttons. Keeps no-inline-script rule and simpler tests.

## Risks / Trade-offs

- [Integer positions can drift under concurrent edits] → MVP single-user; updates serialized by DB transactions.
- [Recursive sidebar preload may grow] → acceptable for small workspaces; can optimize later.
- [SQLite write concurrency limited] → fine for local single-user MVP.

## Migration Plan

- Add migrations for `pages` and `blocks`.
- Run `mix ecto.setup`.
- Rollback by dropping DB / reverting migrations; no production migration concerns.
