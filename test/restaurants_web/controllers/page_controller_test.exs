defmodule RestaurantsWeb.PageControllerTest do
  use RestaurantsWeb.ConnCase

  test "GET / renders Melprichi Restaurant landing page", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Melprichi Restaurant"
  end
end
