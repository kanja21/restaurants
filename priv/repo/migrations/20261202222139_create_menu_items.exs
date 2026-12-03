defmodule Restaurants.Repo.Migrations.CreateMenuItems do
  use Ecto.Migration

  def change do
    create table(:menu_items) do
      add :name, :string, null: false
      add :slug, :string, null: false
      add :category, :string, null: false
      add :description, :text, null: false
      add :price_cents, :integer, null: false
      add :dietary_tags, {:array, :string}, default: [], null: false
      add :image_path, :string
      add :featured, :boolean, default: false, null: false
      add :available, :boolean, default: true, null: false
      add :prep_time_minutes, :integer, default: 15, null: false
      add :sort_order, :integer, default: 0, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:menu_items, [:slug])
    create index(:menu_items, [:category])
    create index(:menu_items, [:featured])
  end
end
