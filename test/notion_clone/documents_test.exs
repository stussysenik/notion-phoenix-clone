defmodule NotionClone.DocumentsTest do
  use NotionClone.DataCase

  alias NotionClone.Documents

  test "create_page/1 creates page with initial block" do
    assert {:ok, page} = Documents.create_page(%{title: "Page A"})
    page = Documents.get_page_with_blocks!(page.id)
    assert page.title == "Page A"
    assert length(page.blocks) == 1
    assert hd(page.blocks).type == "paragraph"
  end

  test "page tree nests children" do
    {:ok, root} = Documents.create_page(%{title: "Root"})
    {:ok, child} = Documents.create_page(%{title: "Child", parent_id: root.id})
    tree = Documents.page_tree()
    root_node = Enum.find(tree, fn n -> n.page.id == root.id end)
    assert Enum.any?(root_node.children, fn n -> n.page.id == child.id end)
  end

  test "delete_page/1 removes descendants" do
    {:ok, root} = Documents.create_page(%{title: "Root"})
    {:ok, child} = Documents.create_page(%{title: "Child", parent_id: root.id})
    {:ok, grand} = Documents.create_page(%{title: "Grand", parent_id: child.id})
    assert {:ok, _} = Documents.delete_page(root)
    assert Documents.get_page(root.id) == nil
    assert Documents.get_page(child.id) == nil
    assert Documents.get_page(grand.id) == nil
  end

  test "add_block_after/2 inserts block in order" do
    {:ok, page} = Documents.create_page(%{title: "P"})
    [first] = Documents.list_blocks(page.id)
    {:ok, second} = Documents.add_block_after(page.id, first.id)
    blocks = Documents.list_blocks(page.id)
    assert Enum.map(blocks, & &1.id) == [first.id, second.id]
  end

  test "delete_block/1 keeps one empty block" do
    {:ok, page} = Documents.create_page(%{title: "P"})
    [only] = Documents.list_blocks(page.id)
    {:ok, _} = Documents.delete_block(only)
    blocks = Documents.list_blocks(page.id)
    assert length(blocks) == 1
    assert hd(blocks).content == ""
  end

  test "update_block/2 updates content and type" do
    {:ok, page} = Documents.create_page(%{title: "P"})
    [block] = Documents.list_blocks(page.id)
    assert {:ok, updated} = Documents.update_block(block, %{type: "heading", content: "Hello"})
    assert updated.type == "heading"
    assert updated.content == "Hello"
  end
end
