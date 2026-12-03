defmodule Restaurants.Reservations do
  @moduledoc """
  The Reservations context for booking, looking up, and managing dining tables.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Repo
  alias Restaurants.Reservations.Reservation

  @seating_area_details [
    %{
      key: "main_dining",
      label: "Main Dining Room",
      description: "Warm plaster arches, oak tables, and glowing candlelight.",
      capacity: "1–8 guests"
    },
    %{
      key: "chefs_counter",
      label: "Chef's Hearth Counter",
      description: "Front-row seats overlooking the live-oak fire and plating pass.",
      capacity: "1–4 guests"
    },
    %{
      key: "garden_terrace",
      label: "Olive Courtyard",
      description: "Heated stone terrace draped in olive branches and lantern light.",
      capacity: "2–6 guests"
    },
    %{
      key: "private_alcove",
      label: "The Cellar Alcove",
      description: "Intimate wine-lined dining nook ideal for celebrations.",
      capacity: "4–12 guests"
    }
  ]

  def seating_area_details, do: @seating_area_details
  def time_slots, do: Reservation.time_slots()

  def seating_area_label(key) do
    case Enum.find(@seating_area_details, &(&1.key == key)) do
      %{label: label} -> label
      nil -> "Main Dining Room"
    end
  end

  @doc """
  Formats 24h time string (e.g. "19:30") into display format ("7:30 PM").
  """
  def format_time_slot(slot) when is_binary(slot) do
    case String.split(slot, ":") do
      [h_str, m_str] ->
        h = String.to_integer(h_str)

        {hour_12, suffix} =
          if h >= 12, do: {if(h == 12, do: 12, else: h - 12), "PM"}, else: {h, "AM"}

        "#{hour_12}:#{m_str} #{suffix}"

      _ ->
        slot
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking reservation changes.
  """
  def change_reservation(%Reservation{} = reservation, attrs \\ %{}) do
    Reservation.changeset(reservation, attrs)
  end

  @doc """
  Creates a confirmed reservation with a unique confirmation code.
  """
  def create_reservation(attrs \\ %{}) do
    code = generate_confirmation_code()

    %Reservation{confirmation_code: code, status: "confirmed"}
    |> Reservation.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Finds a reservation by confirmation code and guest email (case-insensitive).
  """
  def lookup_reservation(code, email) when is_binary(code) and is_binary(email) do
    clean_code = code |> String.trim() |> String.upcase()
    clean_email = email |> String.trim() |> String.downcase()

    if clean_code == "" or clean_email == "" do
      nil
    else
      Reservation
      |> where(
        [r],
        r.confirmation_code == ^clean_code and
          fragment("lower(?)", r.guest_email) == ^clean_email
      )
      |> Repo.one()
    end
  end

  @doc """
  Cancels an existing reservation.
  """
  def cancel_reservation(%Reservation{} = reservation) do
    reservation
    |> Ecto.Changeset.change(status: "cancelled")
    |> Repo.update()
  end

  @doc """
  Returns the count of active reservations for a given date and time slot.
  """
  def booked_count_for_slot(date, time_slot) do
    Reservation
    |> where(
      [r],
      r.reservation_date == ^date and r.reservation_time == ^time_slot and r.status == "confirmed"
    )
    |> Repo.aggregate(:count, :id)
  end

  @doc """
  Lists recent reservations (ordered newest first).
  """
  def list_reservations do
    Reservation
    |> order_by([r], desc: r.inserted_at)
    |> Repo.all()
  end

  defp generate_confirmation_code do
    digits = :rand.uniform(8999) + 1000
    letters = for _ <- 1..2, into: "", do: <<Enum.random(?A..?Z)>>
    "MR-#{letters}#{digits}"
  end
end
