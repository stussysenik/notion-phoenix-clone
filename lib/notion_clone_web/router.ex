defmodule NotionCloneWeb.Router do
  use NotionCloneWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {NotionCloneWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", NotionCloneWeb do
    pipe_through :browser

    live "/", WorkspaceLive, :home
    live "/pages/:page_id", WorkspaceLive, :page
  end

  if Application.compile_env(:notion_clone, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: NotionCloneWeb.Telemetry
    end
  end
end
