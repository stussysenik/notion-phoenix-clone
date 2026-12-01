defmodule NotionCloneWeb.WorkspaceLive do
  use NotionCloneWeb, :live_view

  alias NotionClone.Documents
  alias NotionClone.Documents.Block

  @impl true
  def mount(params, _session, socket) do
    home = Documents.ensure_home_page!()
    page_id = parse_page_id(params["page_id"]) || home.id
    page = load_page(page_id) || Documents.get_page_with_blocks!(home.id)

    {:ok,
     socket
     |> assign(:page_tree, Documents.page_tree())
     |> assign(:current_page, page)
     |> assign(:page_form, to_form(Documents.change_page(page)))
     |> assign(:editing_block_id, nil)
     |> assign(:block_form, nil)}
  end

  @impl true
  def handle_params(%{"page_id" => id}, _uri, socket) do
    with {page_id, _} <- Integer.parse(id),
         page <- load_page(page_id) do
      {:noreply, assign_page(socket, page)}
    else
      _ -> {:noreply, push_patch(socket, to: ~p"/")}
    end
  end

  def handle_params(_params, _uri, socket) do
    if socket.assigns[:current_page] do
      {:noreply, socket}
    else
      page = Documents.ensure_home_page!()
      {:noreply, assign_page(socket, Documents.get_page_with_blocks!(page.id))}
    end
  end

  @impl true
  def handle_event("new_page", %{"parent_id" => parent_id}, socket) do
    parent_id = blank_to_nil(parent_id)

    {:ok, page} =
      Documents.create_page(%{
        title: "Untitled",
        parent_id: parent_id && String.to_integer(parent_id)
      })

    {:noreply,
     socket
     |> refresh_tree()
     |> push_patch(to: ~p"/pages/#{page.id}")}
  end

  def handle_event("rename_page", %{"page" => params}, socket) do
    case Documents.update_page(socket.assigns.current_page, params) do
      {:ok, page} ->
        {:noreply,
         socket
         |> refresh_tree()
         |> assign_page(Documents.get_page_with_blocks!(page.id))}

      {:error, changeset} ->
        {:noreply, assign(socket, :page_form, to_form(changeset))}
    end
  end

  def handle_event("delete_page", _params, socket) do
    current = socket.assigns.current_page
    {:ok, _} = Documents.delete_page(current)
    next = Documents.ensure_home_page!()

    {:noreply,
     socket
     |> refresh_tree()
     |> push_patch(to: ~p"/pages/#{next.id}")}
  end

  def handle_event("add_block", %{"after-id" => after_id}, socket) do
    page = socket.assigns.current_page
    {after_id, _} = Integer.parse(after_id)
    {:ok, block} = Documents.add_block_after(page.id, after_id)

    {:noreply,
     socket
     |> assign_page(Documents.get_page_with_blocks!(page.id))
     |> start_edit(block)}
  end

  def handle_event("delete_block", %{"id" => id}, socket) do
    block = Documents.get_block!(String.to_integer(id))
    {:ok, _} = Documents.delete_block(block)

    {:noreply,
     socket
     |> assign_page(Documents.get_page_with_blocks!(socket.assigns.current_page.id))
     |> assign(:editing_block_id, nil)
     |> assign(:block_form, nil)}
  end

  def handle_event("edit_block", %{"id" => id}, socket) do
    block = Documents.get_block!(String.to_integer(id))
    {:noreply, start_edit(socket, block)}
  end

  def handle_event("save_block", %{"block" => params}, socket) do
    id = socket.assigns.editing_block_id
    block = Documents.get_block!(id)
    params = normalize_block_params(params)

    case Documents.update_block(block, params) do
      {:ok, _block} ->
        {:noreply,
         socket
         |> assign_page(Documents.get_page_with_blocks!(socket.assigns.current_page.id))
         |> assign(:editing_block_id, nil)
         |> assign(:block_form, nil)}

      {:error, changeset} ->
        {:noreply, assign(socket, :block_form, to_form(changeset))}
    end
  end

  def handle_event("cancel_edit", _params, socket) do
    {:noreply, assign(socket, editing_block_id: nil, block_form: nil)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="flex min-h-screen bg-[var(--nc-bg)] text-[var(--nc-fg)]">
        <aside class="w-72 shrink-0 border-r border-[var(--nc-border)] bg-[var(--nc-sidebar)]/95 backdrop-blur px-3 py-4 hidden md:flex md:flex-col">
          <div class="flex items-center justify-between px-2 mb-4">
            <div>
              <p class="text-[11px] uppercase tracking-[0.2em] text-[var(--nc-muted)]">Workspace</p>
              <p class="font-semibold text-sm">Notion Clone</p>
            </div>
            <button
              phx-click="new_page"
              phx-value-parent_id=""
              class="nc-icon-btn"
              aria-label="New root page"
              id="new-root-page"
            >
              <.icon name="hero-plus" class="size-4" />
            </button>
          </div>

          <nav class="space-y-0.5 overflow-y-auto" id="page-tree">
            <%= for node <- @page_tree do %>
              <.page_node node={node} current_id={@current_page.id} depth={0} />
            <% end %>
          </nav>
        </aside>

        <main class="flex-1 min-w-0">
          <div class="md:hidden border-b border-[var(--nc-border)] px-4 py-3 flex items-center justify-between bg-[var(--nc-sidebar)]">
            <p class="font-semibold text-sm">Notion Clone</p>
            <button
              phx-click="new_page"
              phx-value-parent_id=""
              class="nc-icon-btn"
              id="mobile-new-page"
            >
              <.icon name="hero-plus" class="size-4" />
            </button>
          </div>

          <div class="max-w-3xl mx-auto px-5 sm:px-10 py-10 sm:py-14">
            <div class="flex items-start gap-3 mb-8 group">
              <div class="mt-1 text-[var(--nc-muted)]">
                <.icon name="hero-document-text" class="size-5" />
              </div>
              <div class="flex-1 min-w-0">
                <.form
                  for={@page_form}
                  id="page-title-form"
                  phx-change="rename_page"
                  phx-submit="rename_page"
                >
                  <input
                    type="text"
                    name={@page_form[:title].name}
                    id={@page_form[:title].id}
                    value={Phoenix.HTML.Form.input_value(@page_form, :title)}
                    class="w-full bg-transparent text-4xl sm:text-5xl font-bold tracking-tight outline-none placeholder:text-[var(--nc-muted)]"
                    placeholder="Untitled"
                    phx-debounce="400"
                  />
                </.form>
                <div class="mt-3 flex items-center gap-2 opacity-100 md:opacity-0 md:group-hover:opacity-100 transition-opacity">
                  <button
                    phx-click="new_page"
                    phx-value-parent_id={@current_page.id}
                    class="nc-chip"
                    id="add-child-page"
                  >
                    <.icon name="hero-plus-small" class="size-4" /> Add subpage
                  </button>
                  <button
                    phx-click="delete_page"
                    class="nc-chip nc-chip-danger"
                    id="delete-page"
                    data-confirm="Delete this page and its subpages?"
                  >
                    <.icon name="hero-trash" class="size-4" /> Delete
                  </button>
                </div>
              </div>
            </div>

            <div class="space-y-1" id="blocks">
              <%= for block <- @current_page.blocks do %>
                <.block_row
                  block={block}
                  editing={@editing_block_id == block.id}
                  form={@block_form}
                />
              <% end %>
            </div>
          </div>
        </main>
      </div>
    </Layouts.app>
    """
  end

  attr :node, :map, required: true
  attr :current_id, :integer, required: true
  attr :depth, :integer, required: true

  def page_node(assigns) do
    ~H"""
    <div>
      <div
        class={[
          "group flex items-center gap-1 rounded-md px-2 py-1.5 text-sm transition-colors",
          @node.page.id == @current_id && "bg-[var(--nc-active)] text-[var(--nc-fg)]",
          @node.page.id != @current_id &&
            "text-[var(--nc-muted)] hover:bg-[var(--nc-hover)] hover:text-[var(--nc-fg)]"
        ]}
        style={"padding-left: #{(@depth * 12) + 8}px"}
      >
        <.link
          patch={~p"/pages/#{@node.page.id}"}
          class="flex-1 truncate flex items-center gap-2"
          id={"page-link-#{@node.page.id}"}
        >
          <.icon name="hero-document" class="size-4 shrink-0 opacity-70" />
          <span class="truncate">{@node.page.title}</span>
        </.link>
        <button
          phx-click="new_page"
          phx-value-parent_id={@node.page.id}
          class="nc-icon-btn opacity-0 group-hover:opacity-100 focus:opacity-100"
          aria-label="Add subpage"
          id={"add-subpage-#{@node.page.id}"}
        >
          <.icon name="hero-plus-small" class="size-4" />
        </button>
      </div>
      <%= for child <- @node.children do %>
        <.page_node node={child} current_id={@current_id} depth={@depth + 1} />
      <% end %>
    </div>
    """
  end

  attr :block, Block, required: true
  attr :editing, :boolean, required: true
  attr :form, :any, required: true

  def block_row(assigns) do
    ~H"""
    <div
      class="group flex items-start gap-2 rounded-md px-2 py-1 hover:bg-[var(--nc-hover)]/60 transition-colors"
      id={"block-#{@block.id}"}
    >
      <div class="pt-2 flex items-center gap-1 w-14 shrink-0 text-[var(--nc-muted)]">
        <button
          phx-click="add_block"
          phx-value-after-id={@block.id}
          class="nc-icon-btn opacity-0 group-hover:opacity-100"
          aria-label="Add block"
          id={"add-block-#{@block.id}"}
        >
          <.icon name="hero-plus-small" class="size-4" />
        </button>
        <button
          phx-click="delete_block"
          phx-value-id={@block.id}
          class="nc-icon-btn opacity-0 group-hover:opacity-100"
          aria-label="Delete block"
          id={"delete-block-#{@block.id}"}
        >
          <.icon name="hero-minus-small" class="size-4" />
        </button>
      </div>

      <div class="flex-1 min-w-0">
        <%= if @editing do %>
          <.form for={@form} id={"block-form-#{@block.id}"} phx-submit="save_block" class="space-y-2">
            <div class="flex gap-2 items-center">
              <select name={@form[:type].name} class="nc-select">
                <%= for type <- Block.types() do %>
                  <option value={type} selected={Phoenix.HTML.Form.input_value(@form, :type) == type}>
                    {type}
                  </option>
                <% end %>
              </select>
              <button type="submit" class="nc-chip">Save</button>
              <button type="button" phx-click="cancel_edit" class="nc-chip">Cancel</button>
            </div>
            <textarea
              name={@form[:content].name}
              id={@form[:content].id}
              rows="3"
              class="nc-textarea"
              placeholder="Write something..."
            >{Phoenix.HTML.Form.input_value(@form, :content)}</textarea>
          </.form>
        <% else %>
          <button
            phx-click="edit_block"
            phx-value-id={@block.id}
            class="w-full text-left"
            id={"edit-block-#{@block.id}"}
          >
            <.block_content block={@block} />
          </button>
        <% end %>
      </div>
    </div>
    """
  end

  attr :block, Block, required: true

  def block_content(%{block: %{type: "heading"}} = assigns) do
    ~H"""
    <h2 class="text-2xl font-semibold tracking-tight py-1">{blank(@block.content, "Heading")}</h2>
    """
  end

  def block_content(%{block: %{type: "todo"}} = assigns) do
    ~H"""
    <div class="flex items-start gap-2 py-1.5">
      <div class={[
        "mt-0.5 size-4 rounded border flex items-center justify-center",
        @block.checked && "bg-[var(--nc-fg)] border-[var(--nc-fg)] text-[var(--nc-bg)]",
        !@block.checked && "border-[var(--nc-muted)]"
      ]}>
        <.icon :if={@block.checked} name="hero-check-mini" class="size-3" />
      </div>
      <p class={[@block.checked && "line-through text-[var(--nc-muted)]"]}>
        {blank(@block.content, "To-do")}
      </p>
    </div>
    """
  end

  def block_content(%{block: %{type: "bullet"}} = assigns) do
    ~H"""
    <div class="flex items-start gap-2 py-1.5">
      <span class="mt-2 size-1.5 rounded-full bg-[var(--nc-fg)] shrink-0"></span>
      <p>{blank(@block.content, "List item")}</p>
    </div>
    """
  end

  def block_content(assigns) do
    ~H"""
    <p class="py-1.5 leading-7 text-[15px]">{blank(@block.content, "Write something...")}</p>
    """
  end

  defp assign_page(socket, page) do
    socket
    |> assign(:current_page, page)
    |> assign(:page_form, to_form(Documents.change_page(page)))
  end

  defp refresh_tree(socket), do: assign(socket, :page_tree, Documents.page_tree())

  defp load_page(nil), do: nil

  defp load_page(id) do
    Documents.get_page_with_blocks!(id)
  rescue
    Ecto.NoResultsError -> nil
  end

  defp parse_page_id(nil), do: nil

  defp parse_page_id(id) when is_binary(id) do
    case Integer.parse(id) do
      {int, _} -> int
      _ -> nil
    end
  end

  defp start_edit(socket, block) do
    assign(socket, editing_block_id: block.id, block_form: to_form(Documents.change_block(block)))
  end

  defp blank_to_nil(""), do: nil
  defp blank_to_nil(nil), do: nil
  defp blank_to_nil(v), do: v

  defp blank("", fallback), do: fallback
  defp blank(nil, fallback), do: fallback
  defp blank(v, _), do: v

  defp normalize_block_params(params) do
    type = Map.get(params, "type", "paragraph")

    params
    |> Map.put(
      "checked",
      type == "todo" && String.trim(Map.get(params, "content", "")) != "" &&
        Map.get(params, "checked") == "true"
    )
    |> Map.put("content", Map.get(params, "content", ""))
  end
end
