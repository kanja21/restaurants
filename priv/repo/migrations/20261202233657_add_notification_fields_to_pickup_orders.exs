defmodule Restaurants.Repo.Migrations.AddNotificationFieldsToPickupOrders do
  use Ecto.Migration

  def change do
    alter table(:pickup_orders) do
      add :ready_at, :utc_datetime
      add :client_notified_at, :utc_datetime
      add :ready_message, :text
    end
  end
end
