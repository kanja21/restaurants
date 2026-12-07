defmodule RestaurantsWeb.AdminSessionControllerTest do
  use RestaurantsWeb.ConnCase, async: true

  alias Restaurants.Accounts

  setup do
    {:ok, admin} =
      Accounts.register_admin_user(%{
        name: "Melprichi Owner",
        username: "admin",
        email: "owner@melprichi.com",
        password: "melprichi2026"
      })

    %{admin: admin}
  end

  test "redirects unauthenticated visitors from /admin and /admin/login to unified /login", %{
    conn: conn
  } do
    assert redirected_to(get(conn, ~p"/admin")) == ~p"/login"
    assert redirected_to(get(conn, ~p"/admin/login")) == ~p"/login"
  end

  test "owner signs in by username through the unified /login page and is redirected straight to /admin",
       %{conn: conn} do
    conn = get(conn, ~p"/login")
    assert html_response(conn, 200) =~ "Sign In"

    conn =
      post(conn, ~p"/login", %{
        user: %{username: "admin", password: "melprichi2026"}
      })

    assert redirected_to(conn) == ~p"/admin"
    assert get_session(conn, :admin_user_id)

    conn = delete(conn, ~p"/admin/logout")
    assert redirected_to(conn) == ~p"/"
    refute get_session(conn, :admin_user_id)
  end

  test "rejects invalid credentials and email login on unified /login", %{conn: conn} do
    conn =
      post(conn, ~p"/login", %{
        user: %{username: "admin", password: "wrong"}
      })

    assert html_response(conn, 200) =~ "Invalid username or password"
    refute get_session(conn, :admin_user_id)

    conn_email =
      post(build_conn(), ~p"/login", %{
        user: %{username: "owner@melprichi.com", password: "melprichi2026"}
      })

    assert html_response(conn_email, 200) =~ "Invalid username or password"
    refute get_session(conn_email, :admin_user_id)
  end
end
