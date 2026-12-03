defmodule Restaurants.Repo.Migrations.CreateStoryProfiles do
  use Ecto.Migration

  def change do
    create table(:story_profiles) do
      add :eyebrow, :string, null: false
      add :headline, :string, null: false
      add :story_body, :text, null: false
      add :founder_quote, :text
      add :founder_name, :string
      add :address, :text, null: false
      add :phone, :string
      add :email, :string
      add :opening_hours, :text, null: false
      add :primary_image_path, :string
      add :secondary_image_path, :string

      timestamps(type: :utc_datetime)
    end
  end
end
