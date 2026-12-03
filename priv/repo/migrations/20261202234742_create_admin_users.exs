defmodule Restaurants.Repo.Migrations.CreateAdminUsers do
  use Ecto.Migration

  def change do
    create table(:admin_users) do
      add :name, :string, null: false
      add :email, :string, null: false
      add :password_hash, :string, null: false
      add :role, :string, null: false, default: "owner"

      timestamps(type: :utc_datetime)
    end

    create unique_index(:admin_users, [:email])
  end
end
