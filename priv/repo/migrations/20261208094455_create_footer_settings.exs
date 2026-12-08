defmodule Restaurants.Repo.Migrations.CreateFooterSettings do
  use Ecto.Migration

  def change do
    create table(:footer_settings) do
      add :brand_name, :string, null: false
      add :tagline, :text, null: false
      add :hours_title, :string, null: false
      add :opening_hours, :text, null: false
      add :visit_title, :string, null: false
      add :address, :text, null: false
      add :phone, :string
      add :email, :string
      add :explore_title, :string, null: false
      add :show_explore_links, :boolean, default: true, null: false
      add :instagram_url, :string
      add :facebook_url, :string
      add :whatsapp_url, :string
      add :copyright_text, :string, null: false
      add :bottom_note, :string

      timestamps(type: :utc_datetime)
    end
  end
end
