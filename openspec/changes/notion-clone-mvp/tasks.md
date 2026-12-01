## 1. Persistence and Domain

- [ ] 1.1 Switch Repo/config to SQLite and add deps; verify `mix deps.get` and `mix ecto.create` succeed.
- [ ] 1.2 Add migrations/schemas for pages and blocks; verify `mix ecto.migrate` succeeds.
- [ ] 1.3 Implement Documents context for page tree and block CRUD/order; verify `mix test test/notion_clone/documents_test.exs` passes.

## 2. LiveView Workspace UI

- [ ] 2.1 Add WorkspaceLive route/layout/sidebar and page selection; verify LiveView tests for page create/select pass.
- [ ] 2.2 Implement block editor interactions (edit, type change, add, remove); verify LiveView tests for block flows pass.
- [ ] 2.3 Apply polished styling and responsive layout; verify page renders without console errors in tests and layout is responsive by class structure.

## 3. Quality Gates

- [ ] 3.1 Add/adjust tests for regressions and run `mix precommit`; verify command exits 0.
- [ ] 3.2 Update README with setup/run notes; verify instructions match actual commands.
