defmodule Restaurants.Repo.Migrations.CreatePageViews do
  use Ecto.Migration

  def change do
    create table(:page_views) do
      add :path, :string, null: false
      add :visitor_id, :string, null: false

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:page_views, [:visitor_id])
    create index(:page_views, [:path])
    create index(:page_views, [:inserted_at])
  end
end
