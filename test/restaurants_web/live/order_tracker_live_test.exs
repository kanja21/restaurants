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
        username: "alice_banda",
        email: "alice@example.com",
        phone: "0975550101",
        password: "password123"
      })

    {:ok, user_b} =
      Customers.register_user(%{
        name: "Bob Phiri",
        username: "bob_phiri",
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

  test "customer sees live preparing and completed banners and alerts on /track", %{
    conn: conn,
    user_a: user_a,
    order_a: order_a
  } do
    {:ok, view, _html} = live(log_in_user(conn, user_a), ~p"/track")

    refute has_element?(view, "#order-preparing-banner")
    refute has_element?(view, "#order-completed-banner")

    # Kitchen starts preparing the order
    {:ok, preparing_order} = Orders.update_order_status(order_a, "preparing")

    assert has_element?(view, "#order-preparing-banner")
    assert element(view, "#tracker-status-pill") |> render() =~ "Kitchen Preparing"
    assert element(view, "#tracker-step-preparing") |> render() =~ "In Progress"
    assert render(view) =~ "now being prepared in the kitchen"

    # Kitchen marks the order as ready, then completed
    {:ok, ready_order} = Orders.mark_order_ready_and_notify(preparing_order)
    assert has_element?(view, "#food-ready-banner")
    refute has_element?(view, "#order-preparing-banner")

    {:ok, _completed_order} = Orders.update_order_status(ready_order, "completed")

    assert has_element?(view, "#order-completed-banner")
    refute has_element?(view, "#food-ready-banner")
    assert element(view, "#tracker-status-pill") |> render() =~ "Completed"
    assert element(view, "#tracker-step-completed") |> render() =~ "Done"
    assert render(view) =~ "is completed. Enjoy your meal!"
  end

  test "customer browsing /menu or / gets real-time order notifications and navbar badge when food is preparing, ready, or completed",
       %{
         conn: conn,
         user_a: user_a,
         order_a: order_a
       } do
    # User is browsing the home page (not /track)
    {:ok, home_view, _html} = live(log_in_user(conn, user_a), ~p"/")
    assert has_element?(home_view, "#nav-order-status-badge")
    refute has_element?(home_view, "#global-order-notification-banner")

    # Kitchen marks order preparing -> live banner & navbar badge update on /
    {:ok, prep_order} = Orders.update_order_status(order_a, "preparing")
    assert has_element?(home_view, "#global-order-notification-banner")

    assert element(home_view, "#global-order-notification-banner") |> render() =~
             "Kitchen Preparing Your Order"

    assert element(home_view, "#nav-order-status-badge") |> render() =~ "Preparing"

    # Kitchen marks order ready -> live banner updates to Food is Ready!
    {:ok, ready_order} = Orders.mark_order_ready_and_notify(prep_order)
    assert element(home_view, "#global-order-notification-banner") |> render() =~ "Food is Ready!"
    assert element(home_view, "#nav-order-status-badge") |> render() =~ "Ready!"

    # Even if the customer opens /menu fresh while food is ready, they immediately see the Ready banner
    {:ok, menu_view, _html} = live(log_in_user(build_conn(), user_a), ~p"/menu")
    assert has_element?(menu_view, "#global-order-notification-banner")
    assert element(menu_view, "#global-order-notification-banner") |> render() =~ "Food is Ready!"

    # Kitchen marks order completed -> live banner notifies customer on both pages
    {:ok, _completed} = Orders.update_order_status(ready_order, "completed")

    assert element(home_view, "#global-order-notification-banner") |> render() =~
             "Order Completed"

    refute has_element?(home_view, "#nav-order-status-badge")

    # Customer can dismiss the banner and it stays closed across navigations, reloads, and other tabs
    home_view |> element("#dismiss-global-order-alert") |> render_click()
    refute has_element?(home_view, "#global-order-notification-banner")
    refute has_element?(menu_view, "#global-order-notification-banner")

    {:ok, fresh_home_view, _html} = live(log_in_user(build_conn(), user_a), ~p"/")
    refute has_element?(fresh_home_view, "#global-order-notification-banner")

    {:ok, fresh_menu_view, _html} = live(log_in_user(build_conn(), user_a), ~p"/menu")
    refute has_element?(fresh_menu_view, "#global-order-notification-banner")
  end

  test "closing a ready notification keeps it closed until the order changes to a new status", %{
    conn: conn,
    user_a: user_a,
    order_a: order_a
  } do
    {:ok, ready_order} = Orders.mark_order_ready_and_notify(order_a)

    # Customer sees the ready notification on / and closes it
    {:ok, home_view, _html} = live(log_in_user(conn, user_a), ~p"/")
    assert has_element?(home_view, "#global-order-notification-banner")
    assert element(home_view, "#global-order-notification-banner") |> render() =~ "Food is Ready!"

    home_view |> element("#dismiss-global-order-alert") |> render_click()
    refute has_element?(home_view, "#global-order-notification-banner")

    # Navigating to another page or refreshing does NOT bring the closed ready notification back
    {:ok, menu_view, _html} = live(log_in_user(build_conn(), user_a), ~p"/menu")
    refute has_element?(menu_view, "#global-order-notification-banner")

    {:ok, about_view, _html} = live(log_in_user(build_conn(), user_a), ~p"/about")
    refute has_element?(about_view, "#global-order-notification-banner")

    # If the kitchen moves the order to a brand-new status (completed), the new notification appears
    {:ok, _completed} = Orders.update_order_status(ready_order, "completed")
    assert has_element?(menu_view, "#global-order-notification-banner")

    assert element(menu_view, "#global-order-notification-banner") |> render() =~
             "Order Completed"

    # Closing the completed notification keeps it closed permanently as well
    menu_view |> element("#dismiss-global-order-alert") |> render_click()
    refute has_element?(menu_view, "#global-order-notification-banner")

    {:ok, reloaded_view, _html} = live(log_in_user(build_conn(), user_a), ~p"/")
    refute has_element?(reloaded_view, "#global-order-notification-banner")
  end
end
