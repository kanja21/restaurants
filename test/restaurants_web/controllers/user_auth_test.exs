defmodule RestaurantsWeb.UserAuthTest do
  use RestaurantsWeb.ConnCase, async: true

  test "customer can register, sign out, sign in, and guests are redirected from /track", %{
    conn: conn
  } do
    # Unauthenticated guest cannot access /track
    conn_guest = get(conn, ~p"/track")
    assert redirected_to(conn_guest) == ~p"/login"

    # Register a new customer account
    conn = get(conn, ~p"/register")
    assert html_response(conn, 200) =~ "Create Your Account"

    conn =
      post(conn, ~p"/register", %{
        user: %{
          name: "Chileshe Mwansa",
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

    # Sign back in
    conn =
      post(conn, ~p"/login", %{
        user: %{email: "chileshe@example.com", password: "password123"}
      })

    assert redirected_to(conn) == ~p"/menu"
    assert get_session(conn, :user_id)
  end
end
