defmodule Restaurants.Repo.Migrations.CreateUploadedFiles do
  use Ecto.Migration

  def change do
    create table(:uploaded_files) do
      add :filename, :string, null: false
      add :content_type, :string, null: false
      add :data, :binary, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:uploaded_files, [:filename])
  end
end
