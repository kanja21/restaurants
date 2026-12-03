defmodule Restaurants.Repo.Migrations.CreateSiteImages do
  use Ecto.Migration

  def change do
    create table(:site_images) do
      add :title, :string, null: false
      add :caption, :string
      add :slot, :string, null: false, default: "gallery"
      add :image_path, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:site_images, [:slot])
  end
end
