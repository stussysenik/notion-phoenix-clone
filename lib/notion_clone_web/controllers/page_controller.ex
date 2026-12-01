defmodule NotionCloneWeb.PageController do
  use NotionCloneWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
