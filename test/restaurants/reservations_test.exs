defmodule Restaurants.ReservationsTest do
  use Restaurants.DataCase, async: true

  alias Restaurants.Reservations

  describe "reservations" do
    test "creates a confirmed reservation with generated confirmation code" do
      tomorrow = Date.add(Date.utc_today(), 1)

      assert {:ok, reservation} =
               Reservations.create_reservation(%{
                 guest_name: "Clara Bennett",
                 guest_email: "clara@example.com",
                 guest_phone: "503-555-0188",
                 party_size: 4,
                 reservation_date: tomorrow,
                 reservation_time: "19:30",
                 seating_area: "chefs_counter",
                 special_requests: "Anniversary dinner"
               })

      assert reservation.status == "confirmed"
      assert String.starts_with?(reservation.confirmation_code, "MR-")

      found =
        Reservations.lookup_reservation(
          String.downcase(reservation.confirmation_code),
          "CLARA@EXAMPLE.COM"
        )

      assert found.id == reservation.id

      assert {:ok, cancelled} = Reservations.cancel_reservation(found)
      assert cancelled.status == "cancelled"
    end

    test "rejects past reservation dates and invalid email" do
      yesterday = Date.add(Date.utc_today(), -1)

      assert {:error, changeset} =
               Reservations.create_reservation(%{
                 guest_name: "Alex",
                 guest_email: "not-an-email",
                 guest_phone: "503-555-0100",
                 party_size: 2,
                 reservation_date: yesterday,
                 reservation_time: "19:00",
                 seating_area: "main_dining"
               })

      errors = errors_on(changeset)
      assert "must be today or a future date" in errors.reservation_date
      assert "must be a valid email address" in errors.guest_email
    end
  end
end
