defmodule Restaurants.Repo.Migrations.AddAlertDismissedStatusToPickupOrders do
  use Ecto.Migration

  def change do
    alter table(:pickup_orders) do
      add :alert_dismissed_status, :string
    end
  end
end
