defmodule RestaurantsWeb.LandingPageLiveTest do
  use RestaurantsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias Restaurants.Menu

  test "renders hero, interactive carousel, visitor counter, featured dishes, and quick reserve",
       %{
         conn: conn
       } do
    {:ok, dish} =
      Menu.create_menu_item(%{
        name: "Cedar-Planked Sea Bass",
        slug: "landing-cedar-sea-bass",
        category: "wood_fired",
        description: "Roasted over live white oak embers.",
        price_cents: 48_500,
        featured: true
      })

    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "#hero-section")
    refute has_element?(view, "#nav-admin")
    refute has_element?(view, "#footer-admin-link")
    refute has_element?(view, "#hero-visitor-count")
    assert has_element?(view, "#restaurant-carousel")

    # Minimal auto-playing carousel with dot indicators only (no arrows, thumbnails, or pause button)
    refute has_element?(view, "#carousel-prev")
    refute has_element?(view, "#carousel-next")
    refute has_element?(view, "#carousel-thumb-0")
    refute has_element?(view, "#carousel-toggle-play")

    view |> element("#carousel-dot-3") |> render_click()
    assert element(view, "#carousel-active-title") |> render() =~ "Caramelized Fig"

    assert has_element?(view, "#featured-dishes")
    assert has_element?(view, "#featured_items-#{dish.id}")
    assert has_element?(view, "#quick-reserve-form")

    tomorrow = Date.add(Date.utc_today(), 1) |> Date.to_iso8601()

    {:error, {:live_redirect, %{to: redirect_to}}} =
      view
      |> form("#quick-reserve-form", %{
        quick_reserve: %{date: tomorrow, party_size: "4", time: "20:00"}
      })
      |> render_submit()

    assert redirect_to =~ "/reservations?"
    assert redirect_to =~ "party_size=4"
    assert redirect_to =~ "time=20%3A00"
  end
end
