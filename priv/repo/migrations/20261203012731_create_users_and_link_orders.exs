defmodule Restaurants.Repo.Migrations.CreateUsersAndLinkOrders do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :name, :string, null: false
      add :email, :string, null: false
      add :phone, :string, null: false
      add :password_hash, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])

    alter table(:pickup_orders) do
      add :user_id, references(:users, on_delete: :nilify_all)
    end

    create index(:pickup_orders, [:user_id])
  end
end
