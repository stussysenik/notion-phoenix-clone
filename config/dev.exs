import Config

config :notion_clone, NotionClone.Repo,
  database: Path.expand("../notion_clone_dev.db", __DIR__),
  pool_size: 5,
  stacktrace: true,
  show_sensitive_data_on_connection_error: true

config :notion_clone, NotionCloneWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "6Q8CLyML3XvD2T/77a1DRglzLcecYl8E1BfVNEwPmnq1AlUMB1JUwNR+vW0q5za0",
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:notion_clone, ~w(--sourcemap=inline --watch)]},
    tailwind: {Tailwind, :install_and_run, [:notion_clone, ~w(--watch)]}
  ]

config :notion_clone, NotionCloneWeb.Endpoint,
  live_reload: [
    web_console_logger: true,
    patterns: [
      ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$",
      ~r"priv/gettext/.*\.po$",
      ~r"lib/notion_clone_web/router\.ex$",
      ~r"lib/notion_clone_web/(controllers|live|components)/.*\.(ex|heex)$"
    ]
  ]

config :notion_clone, dev_routes: true

config :logger, :default_formatter, format: "[$level] $message\n"

config :phoenix, :stacktrace_depth, 20

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  debug_heex_annotations: true,
  debug_attributes: true,
  enable_expensive_runtime_checks: true
