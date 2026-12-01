defmodule NotionClone.Documents.Block do
  use Ecto.Schema
  import Ecto.Changeset

  alias NotionClone.Documents.Page

  @types ~w(paragraph heading todo bullet)

  schema "blocks" do
    field :type, :string, default: "paragraph"
    field :content, :string, default: ""
    field :position, :integer
    field :checked, :boolean, default: false

    belongs_to :page, Page

    timestamps(type: :utc_datetime)
  end

  def types, do: @types

  def changeset(block, attrs) do
    block
    |> cast(attrs, [:type, :content, :position, :checked, :page_id])
    |> validate_required([:type, :position, :page_id])
    |> validate_inclusion(:type, @types)
    |> validate_length(:content, max: 10_000)
    |> foreign_key_constraint(:page_id)
  end
end
