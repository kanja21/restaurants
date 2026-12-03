defmodule Restaurants.Repo.Migrations.CreatePickupOrders do
  use Ecto.Migration

  def change do
    create table(:pickup_orders) do
      add :order_code, :string, null: false
      add :customer_name, :string, null: false
      add :customer_email, :string, null: false
      add :customer_phone, :string, null: false
      add :pickup_time, :string, null: false
      add :notes, :text
      add :subtotal_cents, :integer, null: false
      add :tax_cents, :integer, null: false
      add :total_cents, :integer, null: false
      add :status, :string, null: false, default: "received"

      timestamps(type: :utc_datetime)
    end

    create unique_index(:pickup_orders, [:order_code])
    create index(:pickup_orders, [:customer_email])

    create table(:pickup_order_items) do
      add :pickup_order_id, references(:pickup_orders, on_delete: :delete_all), null: false
      add :menu_item_id, references(:menu_items, on_delete: :nilify_all)
      add :item_name, :string, null: false
      add :unit_price_cents, :integer, null: false
      add :quantity, :integer, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:pickup_order_items, [:pickup_order_id])
    create index(:pickup_order_items, [:menu_item_id])
  end
end
