defmodule NotionClone.Documents do
  @moduledoc false

  import Ecto.Query, warn: false
  alias NotionClone.Repo
  alias NotionClone.Documents.{Block, Page}

  def list_pages do
    Page
    |> order_by([p], asc: p.inserted_at, asc: p.id)
    |> Repo.all()
  end

  def list_root_pages do
    Page
    |> where([p], is_nil(p.parent_id))
    |> order_by([p], asc: p.inserted_at, asc: p.id)
    |> Repo.all()
  end

  def get_page!(id), do: Repo.get!(Page, id)

  def get_page(id), do: Repo.get(Page, id)

  def get_page_with_blocks!(id) do
    Page
    |> Repo.get!(id)
    |> Repo.preload(blocks: from(b in Block, order_by: [asc: b.position, asc: b.id]))
  end

  def create_page(attrs \\ %{}) do
    %Page{}
    |> Page.changeset(attrs)
    |> Repo.insert()
    |> case do
      {:ok, page} ->
        ensure_initial_block!(page.id)
        {:ok, page}

      error ->
        error
    end
  end

  def ensure_home_page! do
    case list_pages() do
      [] ->
        {:ok, page} = create_page(%{title: "Untitled"})
        page

      [page | _] ->
        ensure_initial_block!(page.id)
        page
    end
  end

  def change_page(%Page{} = page, attrs \\ %{}) do
    Page.changeset(page, attrs)
  end

  def update_page(%Page{} = page, attrs) do
    page
    |> Page.changeset(attrs)
    |> Repo.update()
  end

  def delete_page(%Page{} = page) do
    Repo.transaction(fn ->
      ids = descendant_ids(page.id)
      Repo.delete_all(from b in Block, where: b.page_id in ^ids)
      Repo.delete_all(from p in Page, where: p.id in ^ids)
      :ok
    end)
    |> case do
      {:ok, :ok} -> {:ok, page}
      error -> error
    end
  end

  def descendant_ids(page_id) do
    pages = list_pages()
    children_by_parent = Enum.group_by(pages, & &1.parent_id)

    walk([page_id], children_by_parent, [])
    |> Enum.reverse()
  end

  defp walk([], _children_by_parent, acc), do: acc

  defp walk([id | rest], children_by_parent, acc) do
    children = Map.get(children_by_parent, id, [])
    child_ids = Enum.map(children, & &1.id)
    walk(child_ids ++ rest, children_by_parent, [id | acc])
  end

  def page_tree do
    pages = list_pages()
    grouped = Enum.group_by(pages, & &1.parent_id)

    Enum.map(Map.get(grouped, nil, []), &tree_node(&1, grouped))
  end

  defp tree_node(page, grouped) do
    children = Map.get(grouped, page.id, []) |> Enum.map(&tree_node(&1, grouped))
    %{page: page, children: children}
  end

  def list_blocks(page_id) do
    Block
    |> where([b], b.page_id == ^page_id)
    |> order_by([b], asc: b.position, asc: b.id)
    |> Repo.all()
  end

  def get_block!(id), do: Repo.get!(Block, id)

  def change_block(%Block{} = block, attrs \\ %{}) do
    Block.changeset(block, attrs)
  end

  def create_block(page_id, attrs \\ %{}) do
    position = next_position(page_id)

    %Block{}
    |> Block.changeset(
      attrs
      |> Enum.into(%{})
      |> Map.put_new(:page_id, page_id)
      |> Map.put_new(:position, position)
      |> Map.put_new(:type, "paragraph")
      |> Map.put_new(:content, "")
      |> Map.put_new(:checked, false)
    )
    |> Repo.insert()
  end

  def ensure_initial_block!(page_id) do
    case list_blocks(page_id) do
      [] ->
        {:ok, block} = create_block(page_id, %{type: "paragraph", content: "", position: 0})
        block

      [block | _] ->
        block
    end
  end

  def update_block(%Block{} = block, attrs) do
    block
    |> Block.changeset(attrs)
    |> Repo.update()
  end

  def add_block_after(page_id, after_block_id) do
    Repo.transaction(fn ->
      blocks = list_blocks(page_id)
      after_index = Enum.find_index(blocks, &(&1.id == after_block_id)) || length(blocks) - 1
      insert_pos = after_index + 1

      blocks
      |> Enum.with_index()
      |> Enum.filter(fn {_b, idx} -> idx >= insert_pos end)
      |> Enum.each(fn {b, _idx} ->
        b |> Ecto.Changeset.change(position: b.position + 1) |> Repo.update!()
      end)

      %Block{}
      |> Block.changeset(%{
        page_id: page_id,
        type: "paragraph",
        content: "",
        position: insert_pos,
        checked: false
      })
      |> Repo.insert!()
    end)
  end

  def delete_block(%Block{} = block) do
    Repo.transaction(fn ->
      Repo.delete!(block)
      remaining = list_blocks(block.page_id)

      cond do
        remaining == [] ->
          ensure_initial_block!(block.page_id)

        true ->
          remaining
          |> Enum.with_index()
          |> Enum.each(fn {b, idx} ->
            if b.position != idx do
              b |> Ecto.Changeset.change(position: idx) |> Repo.update!()
            end
          end)

          :ok
      end
    end)
    |> case do
      {:ok, result} -> {:ok, result}
      error -> error
    end
  end

  defp next_position(page_id) do
    Block
    |> where([b], b.page_id == ^page_id)
    |> select([b], max(b.position))
    |> Repo.one()
    |> case do
      nil -> 0
      pos -> pos + 1
    end
  end
end
