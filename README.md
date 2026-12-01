# Notion Clone

A minimal Notion-like workspace built with Phoenix LiveView.

## Features

- Nested pages in sidebar
- Create, rename, delete pages (deleting removes descendants)
- Block-based editor: paragraph, heading, todo, bullet
- Add/edit/delete blocks, persisted in SQLite

## Setup

```bash
mix setup
```

## Run

```bash
mix phx.server
```

Visit [localhost:4000](http://localhost:4000).

## Quality

```bash
mix precommit
```

## OpenSpec

Planning artifacts live in `openspec/changes/notion-clone-mvp/`.
