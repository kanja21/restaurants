defmodule RestaurantsWeb.ReservationsLiveTest do
  use RestaurantsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias Restaurants.Reservations

  test "books a table, looks it up, and cancels it", %{conn: conn} do
    tomorrow = Date.add(Date.utc_today(), 1) |> Date.to_iso8601()
    {:ok, view, _html} = live(conn, ~p"/reservations?date=#{tomorrow}&party_size=4&time=19:30")

    assert has_element?(view, "#reservation-form")

    view |> element("#time-slot-20-00") |> render_click()
    view |> element("#seating-area-chefs_counter") |> render_click()

    view
    |> form("#reservation-form", %{
      reservation: %{
        guest_name: "Elena Vance",
        guest_email: "elena@example.com",
        guest_phone: "503-555-0199",
        party_size: "4",
        reservation_date: tomorrow,
        special_requests: "Window or hearth view"
      }
    })
    |> render_submit()

    assert has_element?(view, "#reservation-confirmation")
    code = Reservations.list_reservations() |> hd() |> Map.fetch!(:confirmation_code)
    assert element(view, "#confirmed-code") |> render() =~ code

    # Switch to Manage Booking tab, look up reservation, and cancel it
    view |> element("#tab-manage-booking") |> render_click()
    assert has_element?(view, "#lookup-form")

    view
    |> form("#lookup-form", %{
      lookup: %{confirmation_code: code, guest_email: "elena@example.com"}
    })
    |> render_submit()

    assert has_element?(view, "#lookup-result")
    assert has_element?(view, "#cancel-reservation-btn")

    view |> element("#cancel-reservation-btn") |> render_click()
    refute has_element?(view, "#cancel-reservation-btn")
    assert element(view, "#lookup-result") |> render() =~ "cancelled"
  end
end
