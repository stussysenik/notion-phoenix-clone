import Config

config :notion_clone, NotionClone.Repo,
  database:
    Path.expand("../notion_clone_test#{System.get_env("MIX_TEST_PARTITION")}.db", __DIR__),
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :notion_clone, NotionCloneWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "mr8xTAM8+npZjkZRYLG7I5tKOMVFsRL1jzIF+OEUFkC9bP31vZBq6S4px7fakuww",
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  enable_expensive_runtime_checks: true

config :phoenix,
  sort_verified_routes_query_params: true
