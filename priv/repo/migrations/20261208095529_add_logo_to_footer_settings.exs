defmodule Restaurants.Repo.Migrations.AddLogoToFooterSettings do
  use Ecto.Migration

  def change do
    alter table(:footer_settings) do
      add :logo_path, :string
      add :logo_data, :binary
      add :logo_content_type, :string
    end
  end
end
