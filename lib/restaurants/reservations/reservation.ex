defmodule Restaurants.Reservations.Reservation do
  @moduledoc """
  Schema representing a dining table reservation at Melprichi Restaurant.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @seating_areas ~w(main_dining chefs_counter garden_terrace private_alcove)
  @time_slots ~w(17:30 18:00 18:30 19:00 19:30 20:00 20:30 21:00 21:30)
  @statuses ~w(confirmed cancelled)

  schema "reservations" do
    field :confirmation_code, :string
    field :guest_name, :string
    field :guest_email, :string
    field :guest_phone, :string
    field :party_size, :integer, default: 2
    field :reservation_date, :date
    field :reservation_time, :string, default: "19:00"
    field :seating_area, :string, default: "main_dining"
    field :special_requests, :string
    field :status, :string, default: "confirmed"

    timestamps(type: :utc_datetime)
  end

  def seating_areas, do: @seating_areas
  def time_slots, do: @time_slots
  def statuses, do: @statuses

  @doc false
  def changeset(reservation, attrs) do
    reservation
    |> cast(attrs, [
      :guest_name,
      :guest_email,
      :guest_phone,
      :party_size,
      :reservation_date,
      :reservation_time,
      :seating_area,
      :special_requests
    ])
    |> validate_required([
      :guest_name,
      :guest_email,
      :guest_phone,
      :party_size,
      :reservation_date,
      :reservation_time,
      :seating_area
    ])
    |> validate_length(:guest_name, min: 2, max: 120)
    |> validate_format(:guest_email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:guest_phone, min: 7, max: 30)
    |> validate_number(:party_size, greater_than_or_equal_to: 1, less_than_or_equal_to: 12)
    |> validate_inclusion(:reservation_time, @time_slots)
    |> validate_inclusion(:seating_area, @seating_areas)
    |> validate_length(:special_requests, max: 500)
    |> validate_future_or_today(:reservation_date)
    |> unique_constraint(:confirmation_code)
  end

  defp validate_future_or_today(changeset, field) do
    validate_change(changeset, field, fn _, date ->
      if Date.compare(date, Date.utc_today()) == :lt do
        [{field, "must be today or a future date"}]
      else
        []
      end
    end)
  end
end
