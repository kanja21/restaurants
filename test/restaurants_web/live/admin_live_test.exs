defmodule RestaurantsWeb.AdminLiveTest do
  use RestaurantsWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  import Swoosh.TestAssertions

  alias Restaurants.Accounts
  alias Restaurants.Customers
  alias Restaurants.Media
  alias Restaurants.Menu
  alias Restaurants.Orders

  setup %{conn: conn} do
    {:ok, admin} =
      Accounts.register_admin_user(%{
        name: "Melprichi Owner",
        username: "admin_live",
        email: "admin-live@melprichi.com",
        password: "melprichi2026"
      })

    {:ok, customer} =
      Customers.register_user(%{
        name: "Chileshe Mwansa",
        username: "chileshe_m",
        email: "chileshe@example.com",
        phone: "0975550199",
        password: "password123"
      })

    {:ok, dish} =
      Menu.create_menu_item(%{
        name: "Grilled Zambezi Bream",
        slug: "admin-zambezi-bream",
        category: "wood_fired",
        description: "Char-grilled whole bream with lemon herb butter.",
        price_cents: 42_000
      })

    {:ok, order} =
      Orders.create_pickup_order(
        %{
          customer_name: customer.name,
          customer_email: customer.email,
          customer_phone: customer.phone,
          fulfillment_type: "pickup",
          pickup_time: "19:00",
          payment_method: "airtel_money",
          payment_phone: customer.phone
        },
        [%{item: dish, quantity: 1}],
        user_id: customer.id
      )

    {:ok, order} = Orders.confirm_mobile_money_payment(order)

    %{
      admin_conn: log_in_admin(conn, admin),
      customer_conn: log_in_user(conn, customer),
      admin: admin,
      customer: customer,
      dish: dish,
      order: order
    }
  end

  test "kitchen sees orders, marks food ready, emails client, and pushes live alert to tracker",
       %{
         customer_conn: customer_conn,
         admin_conn: admin_conn,
         order: order
       } do
    # The customer who placed the order opens their private live order tracker and /menu
    {:ok, tracker_view, _html} = live(customer_conn, ~p"/track/#{order.order_code}")
    {:ok, menu_view, _html} = live(customer_conn, ~p"/menu")
    refute has_element?(tracker_view, "#food-ready-banner")
    refute has_element?(menu_view, "#global-order-notification-banner")

    # Authenticated owner opens /admin dashboard and sees the order
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    assert has_element?(admin_view, "#orders-#{order.id}")
    assert has_element?(admin_view, "#notify-ready-#{order.id}")

    # Kitchen clicks "Food is Ready — Notify Client"
    admin_view |> element("#notify-ready-#{order.id}") |> render_click()

    # Email notification sent via Swoosh
    assert_email_sent(
      to: {"Chileshe Mwansa", "chileshe@example.com"},
      subject: "Your Melprichi Restaurant Order #{order.order_code} is Ready!"
    )

    # Client's live tracker and /menu page both update immediately via PubSub
    assert has_element?(tracker_view, "#food-ready-banner")
    assert element(tracker_view, "#tracker-status-pill") |> render() =~ "Food is Ready!"
    assert has_element?(menu_view, "#global-order-notification-banner")
    assert element(menu_view, "#global-order-notification-banner") |> render() =~ "Food is Ready!"

    # Kitchen clicks "Mark Completed (Picked Up / Delivered)"
    admin_view |> element("#complete-order-#{order.id}") |> render_click()

    assert has_element?(tracker_view, "#order-completed-banner")
    assert element(tracker_view, "#tracker-status-pill") |> render() =~ "Completed"

    assert element(menu_view, "#global-order-notification-banner") |> render() =~
             "Order Completed"
  end

  test "updates existing dish prices in ZMW and reflects immediately on public menu", %{
    conn: conn,
    admin_conn: admin_conn,
    dish: dish
  } do
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    admin_view |> element("#admin-tab-menu") |> render_click()

    assert has_element?(admin_view, "#quick-price-form-#{dish.id}")

    # Quick inline price update from ZMW 420 to ZMW 515.50
    admin_view
    |> form("#quick-price-form-#{dish.id}", %{price_zmw: "515.50"})
    |> render_submit()

    updated = Menu.get_menu_item!(dish.id)
    assert updated.price_cents == 51_550

    # Verify the updated Kwacha price shows on the customer-facing /menu page
    {:ok, menu_view, _html} = live(conn, ~p"/menu")
    assert element(menu_view, "#menu_items-#{dish.id}") |> render() =~ "ZMW 515.50"

    # Also test full Edit Dish form
    admin_view |> element("#edit-dish-#{dish.id}") |> render_click()
    assert has_element?(admin_view, "#edit-dish-form")

    admin_view
    |> form("#edit-dish-form", %{
      edit_dish: %{name: "Royal Zambezi Bream", price_zmw: "550"}
    })
    |> render_submit()

    reloaded = Menu.get_menu_item!(dish.id)
    assert reloaded.name == "Royal Zambezi Bream"
    assert reloaded.price_cents == 55_000
  end

  test "uploads a new dish image, replaces an existing dish photo, and uploads a website gallery photo",
       %{
         conn: conn,
         admin_conn: admin_conn,
         dish: dish
       } do
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")

    # 1. Switch to Menu & Dish Photos tab and replace an existing dish's photo via modal
    admin_view |> element("#admin-tab-menu") |> render_click()
    assert has_element?(admin_view, "#new-dish-form")

    sample_jpg = File.read!("priv/static/images/dish-woodfired.jpg")

    admin_view |> element("#select-dish-photo-#{dish.id}") |> render_click()
    assert has_element?(admin_view, "#replace-dish-photo-panel")

    replace_upload =
      file_input(admin_view, "#replace-dish-photo-form", :replace_dish_image, [
        %{
          name: "bream-new.jpg",
          content: sample_jpg,
          type: "image/jpeg"
        }
      ])

    assert render_upload(replace_upload, "bream-new.jpg") =~ "Ready to save"
    admin_view |> element("#replace-dish-photo-form") |> render_submit()

    refute has_element?(admin_view, "#replace-dish-photo-panel")
    replaced_dish = Menu.get_menu_item!(dish.id)
    assert String.starts_with?(replaced_dish.image_path, "/uploads/melprichi-")

    on_exit(fn ->
      File.rm(Path.join(Media.uploads_dir(), Path.basename(replaced_dish.image_path)))
    end)

    # 2. Add a new dish with an uploaded image
    dish_upload =
      file_input(admin_view, "#new-dish-form", :dish_image, [
        %{
          name: "tbone.jpg",
          content: sample_jpg,
          type: "image/jpeg"
        }
      ])

    assert render_upload(dish_upload, "tbone.jpg") =~ "100%"

    admin_view
    |> form("#new-dish-form", %{
      dish: %{
        name: "Flame-Grilled T-Bone",
        category: "wood_fired",
        price_zmw: "450",
        description: "Dry-aged T-bone cooked over white oak embers.",
        prep_time_minutes: "25",
        featured: "true"
      }
    })
    |> render_submit()

    created_dish = Menu.list_menu_items(search: "Flame-Grilled T-Bone") |> hd()
    assert String.starts_with?(created_dish.image_path, "/uploads/melprichi-")

    on_exit(fn ->
      File.rm(Path.join(Media.uploads_dir(), Path.basename(created_dish.image_path)))
    end)

    # 3. Upload a Home Page Carousel slide and a Website Gallery photo
    admin_view |> element("#admin-tab-gallery") |> render_click()
    assert has_element?(admin_view, "#site-image-form")

    carousel_upload =
      file_input(admin_view, "#site-image-form", :site_image, [
        %{
          name: "melprichi-hero.jpg",
          content: sample_jpg,
          type: "image/jpeg"
        }
      ])

    assert render_upload(carousel_upload, "melprichi-hero.jpg") =~ "100%"

    admin_view
    |> form("#site-image-form", %{
      site_image: %{
        title: "Melprichi Signature Feast",
        slot: "carousel",
        caption: "Live oak cooking every evening in Lusaka."
      }
    })
    |> render_submit()

    [uploaded_carousel | _] = Media.list_carousel_images()
    assert uploaded_carousel.title == "Melprichi Signature Feast"

    on_exit(fn ->
      File.rm(Path.join(Media.uploads_dir(), Path.basename(uploaded_carousel.image_path)))
    end)

    gallery_upload =
      file_input(admin_view, "#site-image-form", :site_image, [
        %{
          name: "courtyard.jpg",
          content: sample_jpg,
          type: "image/jpeg"
        }
      ])

    assert render_upload(gallery_upload, "courtyard.jpg") =~ "100%"

    admin_view
    |> form("#site-image-form", %{
      site_image: %{
        title: "Candlelit Courtyard",
        slot: "gallery",
        caption: "Friday night tables ready for dinner."
      }
    })
    |> render_submit()

    [uploaded_gallery | _] = Media.list_gallery_images()
    assert uploaded_gallery.title == "Candlelit Courtyard"

    on_exit(fn ->
      File.rm(Path.join(Media.uploads_dir(), Path.basename(uploaded_gallery.image_path)))
    end)

    # Verify uploaded carousel slide AND gallery image appear on the public landing page
    {:ok, home_view, _html} = live(conn, ~p"/")
    assert element(home_view, "#carousel-active-title") |> render() =~ "Melprichi Signature Feast"
    assert has_element?(home_view, "#website-gallery-section")
  end

  test "tracks website visitors live in the Admin Dashboard", %{
    conn: conn,
    admin_conn: admin_conn
  } do
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    assert has_element?(admin_view, "#admin-visitor-kpi")

    admin_view |> element("#admin-tab-visitors") |> render_click()
    assert has_element?(admin_view, "#admin-visitors-panel")
    assert element(admin_view, "#visitors-unique-count") |> render() =~ "0"

    # First guest visits both homepage and menu using the same session (1 unique person, 2 views)
    guest1_conn = init_test_session(conn, %{visitor_id: "guest-session-1"})
    {:ok, _home_view, _html} = live(guest1_conn, ~p"/")
    {:ok, _menu_view, _html} = live(guest1_conn, ~p"/menu")

    assert element(admin_view, "#visitors-total-views") |> render() =~ "2"
    assert element(admin_view, "#visitors-unique-count") |> render() =~ "1"

    # Second distinct guest visits homepage (2 unique people, 3 views)
    guest2_conn = init_test_session(conn, %{visitor_id: "guest-session-2"})
    {:ok, _home_view2, _html} = live(guest2_conn, ~p"/")

    assert element(admin_view, "#visitors-total-views") |> render() =~ "3"
    assert element(admin_view, "#visitors-unique-count") |> render() =~ "2"
  end

  test "edits and publishes custom restaurant story and photo to /about", %{
    conn: conn,
    admin_conn: admin_conn
  } do
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    admin_view |> element("#admin-tab-story") |> render_click()
    assert has_element?(admin_view, "#story-editor-form")

    sample_jpg = File.read!("priv/static/images/chef-hearth.jpg")

    story_upload =
      file_input(admin_view, "#story-editor-form", :story_image, [
        %{
          name: "our-kitchen.jpg",
          content: sample_jpg,
          type: "image/jpeg"
        }
      ])

    assert render_upload(story_upload, "our-kitchen.jpg") =~ "100%"

    admin_view
    |> form("#story-editor-form", %{
      story_profile: %{
        eyebrow: "Born in Lusaka",
        headline: "From Family Recipes to Melprichi Table",
        story_body:
          "We started Melprichi with one dream: joyful Zambian hospitality.\n\nEvery meal is cooked fresh to order.",
        founder_quote: "Good food turns strangers into family.",
        founder_name: "Chileshe, Founder",
        address: "Plot 10, Kabulonga\nLusaka, Zambia",
        phone: "+260 97 111 2222",
        email: "founder@melprichi.com",
        opening_hours: "Daily: 11:00 AM – 10:30 PM"
      }
    })
    |> render_submit()

    saved = Restaurants.Story.get_story()
    assert String.starts_with?(saved.primary_image_path, "/uploads/melprichi-")

    on_exit(fn ->
      File.rm(Path.join(Media.uploads_dir(), Path.basename(saved.primary_image_path)))
    end)

    # Public /about page reflects the owner's custom story immediately
    {:ok, about_view, _html} = live(conn, ~p"/about")

    assert element(about_view, "#story-headline") |> render() =~
             "From Family Recipes to Melprichi Table"

    assert element(about_view, "#story-body") |> render() =~ "joyful Zambian hospitality"

    assert element(about_view, "#story-founder-quote") |> render() =~
             "Good food turns strangers into family."
  end

  test "shows registered people count and directory in real time on /admin", %{
    admin_conn: admin_conn,
    customer: customer
  } do
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    assert has_element?(admin_view, "#admin-customers-kpi")

    admin_view |> element("#admin-tab-customers") |> render_click()
    assert has_element?(admin_view, "#admin-customers-panel")
    assert has_element?(admin_view, "#registered-user-#{customer.id}")
    assert element(admin_view, "#customers-total-count") |> render() =~ "1"

    # A new person registers — admin dashboard updates live via PubSub!
    {:ok, new_user} =
      Customers.register_user(%{
        name: "Lombe Tembo",
        username: "lombe_t",
        email: "lombe@example.com",
        phone: "0965550333",
        password: "password123"
      })

    assert element(admin_view, "#customers-total-count") |> render() =~ "2"
    assert has_element?(admin_view, "#registered-user-#{new_user.id}")
  end

  test "cancels an order with a reason, notifies client live & by email, and deletes order", %{
    admin_conn: admin_conn,
    customer_conn: customer_conn,
    order: order
  } do
    {:ok, tracker_view, _html} = live(customer_conn, ~p"/track/#{order.order_code}")
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")

    # Open cancel modal and submit a clear cancellation reason
    admin_view |> element("#open-cancel-order-#{order.id}") |> render_click()
    assert has_element?(admin_view, "#cancel-order-modal")

    reason = "Fresh Zambezi bream just sold out for tonight"

    admin_view
    |> form("#cancel-order-form", %{reason: reason})
    |> render_submit()

    # SweetAlert "Are you sure?" dialog appears before cancelling
    assert has_element?(admin_view, "#sweet-alert-dialog")
    assert element(admin_view, "#sweet-alert-dialog") |> render() =~ "Are you sure?"

    # Confirm in SweetAlert
    admin_view |> element("#sweet-alert-confirm-btn") |> render_click()

    refute has_element?(admin_view, "#sweet-alert-dialog")
    refute has_element?(admin_view, "#cancel-order-modal")
    assert element(admin_view, "#cancelled-reason-#{order.id}") |> render() =~ reason

    # Customer receives email with the exact reason
    assert_email_sent(
      to: {"Chileshe Mwansa", "chileshe@example.com"},
      subject: "Your Melprichi Restaurant Order #{order.order_code} Has Been Cancelled",
      text_body: ~r/Fresh Zambezi bream just sold out for tonight/
    )

    # Customer's live tracker immediately shows the Cancelled banner & reason
    assert has_element?(tracker_view, "#order-cancelled-banner")
    assert element(tracker_view, "#order-cancelled-banner") |> render() =~ reason

    # Owner requests delete -> SweetAlert "Are you sure?" appears -> confirms deletion
    admin_view |> element("#delete-order-#{order.id}") |> render_click()
    assert has_element?(admin_view, "#sweet-alert-dialog")
    assert element(admin_view, "#sweet-alert-dialog") |> render() =~ "Are you sure?"

    admin_view |> element("#sweet-alert-confirm-btn") |> render_click()
    refute has_element?(admin_view, "#orders-#{order.id}")
    assert is_nil(Orders.get_order_by_code(order.order_code))
  end

  test "configures site-wide footer from Admin Dashboard and reflects immediately on public pages",
       %{
         conn: conn,
         admin_conn: admin_conn
       } do
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    admin_view |> element("#admin-tab-footer") |> render_click()
    assert has_element?(admin_view, "#admin-footer-panel")
    assert has_element?(admin_view, "#footer-editor-form")
    assert has_element?(admin_view, "#admin-footer-preview")

    admin_view
    |> form("#footer-editor-form", %{
      footer_setting: %{
        brand_name: "Melprichi Lusaka Hearth",
        tagline: "Wood-fired dining and warm hospitality in the heart of Lusaka.",
        hours_title: "Opening Times",
        opening_hours: "Mon – Sat: 11:00 AM – 10:30 PM\nSunday: 12:00 PM – 9:00 PM",
        visit_title: "Find Us",
        address: "Plot 24, Kabulonga Road\nLusaka, Zambia",
        phone: "+260 97 888 9999",
        email: "bookings@melprichi.com",
        instagram_url: "https://instagram.com/melprichi",
        facebook_url: "https://facebook.com/melprichi",
        whatsapp_url: "https://wa.me/260978889999",
        explore_title: "Quick Links",
        show_explore_links: false,
        copyright_text: "Melprichi Hospitality Ltd.",
        bottom_note: "Freshly grilled in Lusaka"
      }
    })
    |> render_submit()

    # Verify footer updates live on the public home page and /menu
    {:ok, home_view, _html} = live(conn, ~p"/")
    assert element(home_view, "#footer-brand-name") |> render() =~ "Melprichi Lusaka Hearth"

    assert element(home_view, "#footer-tagline") |> render() =~
             "Wood-fired dining and warm hospitality in the heart of Lusaka."

    assert element(home_view, "#footer-hours") |> render() =~ "Opening Times"
    assert element(home_view, "#footer-hours") |> render() =~ "11:00 AM – 10:30 PM"
    assert element(home_view, "#footer-visit") |> render() =~ "Plot 24, Kabulonga Road"
    assert element(home_view, "#footer-phone") |> render() =~ "+260 97 888 9999"
    assert element(home_view, "#footer-email") |> render() =~ "bookings@melprichi.com"
    assert has_element?(home_view, "#footer-instagram-link")
    assert has_element?(home_view, "#footer-facebook-link")
    assert has_element?(home_view, "#footer-whatsapp-link")
    refute has_element?(home_view, "#footer-explore")
    assert element(home_view, "#footer-copyright") |> render() =~ "Melprichi Hospitality Ltd."
    assert element(home_view, "#footer-bottom-note") |> render() =~ "Freshly grilled in Lusaka"

    # Resetting defaults restores the Explore links and default Melprichi branding
    admin_view |> element("#reset-footer-btn") |> render_click()

    {:ok, menu_view, _html} = live(conn, ~p"/menu")
    assert element(menu_view, "#footer-brand-name") |> render() =~ "Melprichi Restaurant"
    assert has_element?(menu_view, "#footer-explore")
    refute has_element?(menu_view, "#footer-social-links")
  end

  test "uploads and removes a configurable restaurant logo photo shown in header and footer", %{
    conn: conn,
    admin_conn: admin_conn
  } do
    # Initially no custom logo is uploaded -> built-in default logo is shown and /site/logo returns 404
    {:ok, initial_home, _html} = live(conn, ~p"/")

    assert element(initial_home, "#nav-brand-logo") |> render() =~
             ~s(src="/images/default-logo.jpg")

    assert element(initial_home, "#footer-brand-logo") |> render() =~
             ~s(src="/images/default-logo.jpg")

    assert get(conn, ~p"/site/logo").status == 404

    # Admin opens Logo & Footer tab and sees the default logo until a custom logo is uploaded
    {:ok, admin_view, _html} = live(admin_conn, ~p"/admin")
    admin_view |> element("#admin-tab-footer") |> render_click()
    assert has_element?(admin_view, "#logo-upload-form")

    assert element(admin_view, "#admin-current-logo-img") |> render() =~
             ~s(src="/images/default-logo.jpg")

    refute has_element?(admin_view, "#remove-logo-btn")

    sample_jpg = File.read!("priv/static/images/chef-hearth.jpg")

    logo_upload =
      file_input(admin_view, "#logo-upload-form", :site_logo, [
        %{
          name: "melprichi-logo.jpg",
          content: sample_jpg,
          type: "image/jpeg"
        }
      ])

    assert render_upload(logo_upload, "melprichi-logo.jpg") =~ "Ready to save"
    admin_view |> element("#logo-upload-form") |> render_submit()

    assert element(admin_view, "#admin-current-logo-img") |> render() =~ ~s(src="/site/logo?v=)
    assert has_element?(admin_view, "#remove-logo-btn")

    # Public pages immediately display the owner's uploaded custom logo in both header and footer
    {:ok, home_view, _html} = live(conn, ~p"/")
    assert element(home_view, "#nav-brand-logo") |> render() =~ ~s(src="/site/logo?v=)
    assert element(home_view, "#footer-brand-logo") |> render() =~ ~s(src="/site/logo?v=)

    # /site/logo serves the exact uploaded image bytes
    logo_resp = get(conn, ~p"/site/logo")
    assert logo_resp.status == 200
    assert get_resp_header(logo_resp, "content-type") == ["image/jpeg"]
    assert logo_resp.resp_body == sample_jpg

    # Resetting the custom logo restores the built-in default Melprichi logo
    admin_view |> element("#remove-logo-btn") |> render_click()

    assert element(admin_view, "#admin-current-logo-img") |> render() =~
             ~s(src="/images/default-logo.jpg")

    refute has_element?(admin_view, "#remove-logo-btn")

    {:ok, after_remove_view, _html} = live(conn, ~p"/")

    assert element(after_remove_view, "#nav-brand-logo") |> render() =~
             ~s(src="/images/default-logo.jpg")

    assert element(after_remove_view, "#footer-brand-logo") |> render() =~
             ~s(src="/images/default-logo.jpg")

    assert get(conn, ~p"/site/logo").status == 404
  end
end
