defmodule NotionCloneWeb.WorkspaceLiveTest do
  use NotionCloneWeb.ConnCase

  import Phoenix.LiveViewTest
  alias NotionClone.Documents

  test "renders workspace and creates page", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")
    assert has_element?(view, "#page-tree")
    view |> element("#new-root-page") |> render_click()
    assert_patch(view)
    assert has_element?(view, "#page-title-form")
  end

  test "renames page", %{conn: conn} do
    {:ok, page} = Documents.create_page(%{title: "Old"})
    {:ok, view, _html} = live(conn, ~p"/pages/#{page.id}")
    view |> form("#page-title-form", page: %{title: "New"}) |> render_change()
    assert Documents.get_page!(page.id).title == "New"
  end

  test "edits block content", %{conn: conn} do
    {:ok, page} = Documents.create_page(%{title: "Page"})
    [block] = Documents.list_blocks(page.id)
    {:ok, view, _html} = live(conn, ~p"/pages/#{page.id}")
    view |> element("#edit-block-#{block.id}") |> render_click()

    view
    |> form("#block-form-#{block.id}", block: %{type: "paragraph", content: "Hello"})
    |> render_submit()

    assert Documents.list_blocks(page.id) |> hd() |> Map.get(:content) == "Hello"
  end
end
