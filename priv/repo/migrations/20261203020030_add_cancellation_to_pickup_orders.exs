defmodule Restaurants.Repo.Migrations.AddCancellationToPickupOrders do
  use Ecto.Migration

  def change do
    alter table(:pickup_orders) do
      add :cancellation_reason, :text
      add :cancelled_at, :utc_datetime
    end
  end
end
