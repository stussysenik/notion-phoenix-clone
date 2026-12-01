defmodule NotionClone.Documents.Page do
  use Ecto.Schema
  import Ecto.Changeset

  alias NotionClone.Documents.{Block, Page}

  schema "pages" do
    field :title, :string
    field :icon, :string

    belongs_to :parent, Page
    has_many :children, Page, foreign_key: :parent_id
    has_many :blocks, Block

    timestamps(type: :utc_datetime)
  end

  def changeset(page, attrs) do
    page
    |> cast(attrs, [:title, :icon, :parent_id])
    |> validate_required([:title])
    |> validate_length(:title, min: 1, max: 120)
    |> foreign_key_constraint(:parent_id)
  end
end
