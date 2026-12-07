defmodule RestaurantsWeb.MenuLiveTest do
  use RestaurantsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias Restaurants.Customers
  alias Restaurants.Menu
  alias Restaurants.Orders

  setup do
    {:ok, user} =
      Customers.register_user(%{
        name: "Chileshe Mwansa",
        username: "chileshe_menu",
        email: "chileshe-menu@example.com",
        phone: "0975550177",
        password: "password123"
      })

    {:ok, bass} =
      Menu.create_menu_item(%{
        name: "Cedar-Planked Sea Bass",
        slug: "menu-sea-bass",
        category: "wood_fired",
        description: "Oak-roasted coastal branzino.",
        price_cents: 48_500,
        dietary_tags: ["gluten-free"],
        sort_order: 1
      })

    {:ok, pasta} =
      Menu.create_menu_item(%{
        name: "Saffron Tagliatelle",
        slug: "menu-saffron-pasta",
        category: "mains",
        description: "Handmade pasta with wild chanterelles.",
        price_cents: 33_500,
        dietary_tags: ["vegetarian", "signature"],
        sort_order: 2
      })

    %{user: user, bass: bass, pasta: pasta}
  end

  test "filters menu items by category, dietary tag, and search query", %{
    conn: conn,
    bass: bass,
    pasta: pasta
  } do
    {:ok, view, _html} = live(conn, ~p"/menu")

    assert has_element?(view, "#menu_items-#{bass.id}")
    assert has_element?(view, "#menu_items-#{pasta.id}")

    view |> element("#category-tab-wood_fired") |> render_click()
    assert has_element?(view, "#menu_items-#{bass.id}")
    refute has_element?(view, "#menu_items-#{pasta.id}")

    view |> element("#category-tab-all") |> render_click()
    view |> element("#dietary-filter-vegetarian") |> render_click()
    refute has_element?(view, "#menu_items-#{bass.id}")
    assert has_element?(view, "#menu_items-#{pasta.id}")

    view |> element("#clear-filters-btn") |> render_click()

    view
    |> form("#menu-search-form", %{search: %{query: "branzino"}})
    |> render_change()

    assert has_element?(view, "#menu_items-#{bass.id}")
    refute has_element?(view, "#menu_items-#{pasta.id}")
  end

  test "prompts unauthenticated guest to sign in or register before checkout", %{
    conn: conn,
    bass: bass
  } do
    {:ok, view, _html} = live(conn, ~p"/menu")

    view |> element("#add-to-order-#{bass.id}") |> render_click()
    view |> element("#open-bag-btn") |> render_click()

    assert has_element?(view, "#order-login-required")
    refute has_element?(view, "#pickup-order-form")
  end

  test "registered user orders food via Mobile Money and order belongs to their account", %{
    conn: conn,
    user: user,
    bass: bass
  } do
    {:ok, view, _html} = live(log_in_user(conn, user), ~p"/menu")

    view |> element("#add-to-order-#{bass.id}") |> render_click()
    assert element(view, "#bag-count-badge") |> render() =~ "1"
    assert has_element?(view, "#floating-bag-bar")

    view |> element("#open-bag-btn") |> render_click()
    assert has_element?(view, "#order-bag-drawer")
    assert has_element?(view, "#bag-item-#{bass.id}")

    view |> element("#fulfillment-delivery") |> render_click()
    view |> element("#payment-method-airtel_money") |> render_click()

    view
    |> form("#pickup-order-form", %{
      pickup_order: %{
        customer_name: user.name,
        customer_email: user.email,
        customer_phone: user.phone,
        delivery_address: "Plot 12, Woodlands, Lusaka",
        pickup_time: "19:00",
        payment_phone: user.phone,
        notes: "Extra lemon"
      }
    })
    |> render_submit()

    # Step 1: Mobile money prompt sent to phone
    assert has_element?(view, "#mobile-money-prompt")
    assert element(view, "#prompt-mobile-number") |> render() =~ "+260 97 555 0177"
    assert element(view, "#bag-count-badge") |> render() =~ "0"

    # Step 2: Confirm approval on phone
    view |> element("#confirm-mobile-payment-btn") |> render_click()
    assert has_element?(view, "#order-confirmation")
    assert element(view, "#order-confirmation") |> render() =~ "PK-"
    assert element(view, "#order-payment-status-badge") |> render() =~ "Paid"

    # Verify the order is persisted and owned by the signed-in user
    [saved_order] = Orders.list_orders_for_user(user.id)
    assert saved_order.user_id == user.id
  end
end
