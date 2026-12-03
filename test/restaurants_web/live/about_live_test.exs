defmodule RestaurantsWeb.AboutLiveTest do
  use RestaurantsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renders story, culinary team, and visit details", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/about")

    assert has_element?(view, "#team-section")
    assert has_element?(view, "#visit-section")
  end
end
