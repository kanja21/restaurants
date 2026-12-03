defmodule Restaurants.Repo.Migrations.CreateReservations do
  use Ecto.Migration

  def change do
    create table(:reservations) do
      add :confirmation_code, :string, null: false
      add :guest_name, :string, null: false
      add :guest_email, :string, null: false
      add :guest_phone, :string, null: false
      add :party_size, :integer, null: false
      add :reservation_date, :date, null: false
      add :reservation_time, :string, null: false
      add :seating_area, :string, null: false, default: "main_dining"
      add :special_requests, :text
      add :status, :string, null: false, default: "confirmed"

      timestamps(type: :utc_datetime)
    end

    create unique_index(:reservations, [:confirmation_code])
    create index(:reservations, [:reservation_date])
    create index(:reservations, [:guest_email])
  end
end
