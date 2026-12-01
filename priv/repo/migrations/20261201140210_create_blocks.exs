defmodule NotionClone.Repo.Migrations.CreateBlocks do
  use Ecto.Migration

  def change do
    create table(:blocks) do
      add :page_id, references(:pages, on_delete: :delete_all), null: false
      add :type, :string, null: false
      add :content, :text, null: false, default: ""
      add :position, :integer, null: false
      add :checked, :boolean, null: false, default: false

      timestamps(type: :utc_datetime)
    end

    create index(:blocks, [:page_id])
    create index(:blocks, [:page_id, :position])
  end
end
