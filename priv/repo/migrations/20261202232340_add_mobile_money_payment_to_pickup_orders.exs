defmodule Restaurants.Repo.Migrations.AddMobileMoneyPaymentToPickupOrders do
  use Ecto.Migration

  def change do
    alter table(:pickup_orders) do
      add :fulfillment_type, :string, default: "pickup", null: false
      add :delivery_address, :string
      add :payment_method, :string, default: "mtn_momo", null: false
      add :payment_phone, :string
      add :payment_status, :string, default: "awaiting_pin", null: false
      add :payment_reference, :string
    end

    create index(:pickup_orders, [:payment_reference])
  end
end
