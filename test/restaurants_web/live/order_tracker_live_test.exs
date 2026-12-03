defmodule RestaurantsWeb.OrderTrackerLiveTest do
  use RestaurantsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias Restaurants.Customers
  alias Restaurants.Menu
  alias Restaurants.Orders

  setup do
    {:ok, user_a} =
      Customers.register_user(%{
        name: "Alice Banda",
        email: "alice@example.com",
        phone: "0975550101",
        password: "password123"
      })

    {:ok, user_b} =
      Customers.register_user(%{
        name: "Bob Phiri",
        email: "bob@example.com",
        phone: "0965550202",
        password: "password123"
      })

    {:ok, dish} =
      Menu.create_menu_item(%{
        name: "Saffron Pasta",
        slug: "tracker-saffron-pasta",
        category: "mains",
        description: "Handmade pasta.",
        price_cents: 30_000
      })

    {:ok, order_a} =
      Orders.create_pickup_order(
        %{
          customer_name: user_a.name,
          customer_email: user_a.email,
          customer_phone: user_a.phone,
          fulfillment_type: "pickup",
          pickup_time: "18:30",
          payment_method: "cash"
        },
        [%{item: dish, quantity: 1}],
        user_id: user_a.id
      )

    %{user_a: user_a, user_b: user_b, order_a: order_a}
  end

  test "only the customer who placed the order can view and track it", %{
    conn: conn,
    user_a: user_a,
    user_b: user_b,
    order_a: order_a
  } do
    # 1. User A sees their own order automatically on /track and does NOT see Kitchen / Admin links
    {:ok, view_a, _html} = live(log_in_user(conn, user_a), ~p"/track")
    refute has_element?(view_a, "#nav-admin")
    refute has_element?(view_a, "#footer-admin-link")
    assert has_element?(view_a, "#my-order-btn-#{order_a.order_code}")
    assert has_element?(view_a, "#live-order-status-card")
    assert element(view_a, "#tracker-status-pill") |> render() =~ "Order Received"

    # 2. User B tries to directly visit /track/:code for User A's order -> DENIED!
    {:ok, view_b_direct, _html} =
      live(log_in_user(conn, user_b), ~p"/track/#{order_a.order_code}")

    assert has_element?(view_b_direct, "#order-not-found")
    refute has_element?(view_b_direct, "#live-order-status-card")

    # 3. User B tries searching User A's order code on /track -> DENIED!
    {:ok, view_b, _html} = live(log_in_user(conn, user_b), ~p"/track")
    assert has_element?(view_b, "#my-orders-empty")

    view_b
    |> form("#track-order-form", %{track: %{order_code: order_a.order_code}})
    |> render_submit()

    assert has_element?(view_b, "#order-not-found")
    refute has_element?(view_b, "#live-order-status-card")
  end
end
