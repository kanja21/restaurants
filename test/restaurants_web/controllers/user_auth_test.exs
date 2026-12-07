defmodule RestaurantsWeb.UserAuthTest do
  use RestaurantsWeb.ConnCase, async: true

  alias Restaurants.Accounts

  test "customer can register, sign out, sign in by username (not email), and guests are redirected from /track",
       %{conn: conn} do
    # Unauthenticated guest cannot access /track
    conn_guest = get(conn, ~p"/track")
    assert redirected_to(conn_guest) == ~p"/login"

    # Register a new customer account with username
    conn = get(conn, ~p"/register")
    assert html_response(conn, 200) =~ "Create Your Account"

    conn =
      post(conn, ~p"/register", %{
        user: %{
          name: "Chileshe Mwansa",
          username: "Chileshe_M",
          email: "chileshe@example.com",
          phone: "0975550199",
          password: "password123"
        }
      })

    assert redirected_to(conn) == ~p"/menu"
    assert get_session(conn, :user_id)

    # Sign out
    conn = delete(conn, ~p"/logout")
    assert redirected_to(conn) == ~p"/"
    refute get_session(conn, :user_id)

    # Attempting to sign in with email fails
    conn_email =
      post(build_conn(), ~p"/login", %{
        user: %{username: "chileshe@example.com", password: "password123"}
      })

    assert html_response(conn_email, 200) =~ "Invalid username or password"
    refute get_session(conn_email, :user_id)

    # Sign back in with username (case-insensitive)
    conn =
      post(conn, ~p"/login", %{
        user: %{username: "CHILESHE_M", password: "password123"}
      })

    assert redirected_to(conn) == ~p"/menu"
    assert get_session(conn, :user_id)
  end

  test "customer cannot register with an existing admin username", %{conn: conn} do
    {:ok, _admin} =
      Accounts.register_admin_user(%{
        name: "Melprichi Owner",
        username: "admin",
        email: "owner@melprichi.com",
        password: "melprichi2026"
      })

    conn =
      post(conn, ~p"/register", %{
        user: %{
          name: "Another User",
          username: "admin",
          email: "other@example.com",
          phone: "0975550111",
          password: "password123"
        }
      })

    assert html_response(conn, 200) =~ "this username is already taken"
    refute get_session(conn, :user_id)
  end
end
