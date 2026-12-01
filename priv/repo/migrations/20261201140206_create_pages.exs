defmodule NotionClone.Repo.Migrations.CreatePages do
  use Ecto.Migration

  def change do
    create table(:pages) do
      add :title, :string, null: false
      add :icon, :string
      add :parent_id, references(:pages, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create index(:pages, [:parent_id])
    create index(:pages, [:inserted_at])
  end
end
