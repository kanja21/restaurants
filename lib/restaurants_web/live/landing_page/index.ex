defmodule RestaurantsWeb.LandingPageLive.Index do
  use RestaurantsWeb, :live_view

  alias Restaurants.Media
  alias Restaurants.Menu
  alias Restaurants.Reservations

  @carousel_interval_ms 5_000

  @default_slides [
    %{
      eyebrow: "The Dining Room",
      title: "Twilight Service Around the Hearth",
      caption: "Warm terracotta plaster, oak tables, and live white-oak embers every evening.",
      image_path: "/images/hero-dining.jpg",
      cta_label: "Reserve a Table",
      cta_path: "/reservations"
    },
    %{
      eyebrow: "Wood-Fired Signature",
      title: "Cedar-Planked Mediterranean Sea Bass",
      caption: "Whole-roasted over glowing white oak with charred lemon and herb salsa verde.",
      image_path: "/images/dish-woodfired.jpg",
      cta_label: "Order Now",
      cta_path: "/menu"
    },
    %{
      eyebrow: "Handmade Daily",
      title: "Hand-Rolled Saffron Tagliatelle",
      caption:
        "Silky saffron pasta tossed with roasted wild chanterelles, burrata, and crispy sage.",
      image_path: "/images/dish-pasta.jpg",
      cta_label: "Explore Menu",
      cta_path: "/menu"
    },
    %{
      eyebrow: "From the Pastry Hearth",
      title: "Caramelized Fig & Thyme Honey Galette",
      caption: "Baked to order in browned-butter pastry with olive oil gelato.",
      image_path: "/images/dish-dessert.jpg",
      cta_label: "View Sweets",
      cta_path: "/menu"
    },
    %{
      eyebrow: "Open Kitchen",
      title: "Cooked Over Seasoned White Oak",
      caption: "Pull up a seat at the Chef's Hearth Counter for our nightly five-course tasting.",
      image_path: "/images/chef-hearth.jpg",
      cta_label: "Read Our Story",
      cta_path: "/about"
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    featured_items = Menu.list_featured_items(6)
    carousel_images = Media.list_carousel_images(12)
    gallery_images = Media.list_gallery_images(6)
    slides = build_carousel_slides(carousel_images)
    today = Date.utc_today() |> Date.to_iso8601()

    timer_ref = if connected?(socket), do: schedule_carousel_tick(), else: nil

    quick_form =
      to_form(
        %{
          "date" => today,
          "party_size" => "2",
          "time" => "19:00"
        },
        as: :quick_reserve
      )

    {:ok,
     socket
     |> assign(:page_title, "Melprichi_Restaurnt")
     |> assign(:gallery_images, gallery_images)
     |> assign(:carousel_slides, slides)
     |> assign(:carousel_index, 0)
     |> assign(:carousel_timer_ref, timer_ref)
     |> assign(:quick_form, quick_form)
     |> assign(:time_slots, Reservations.time_slots())
     |> assign(:featured_empty?, featured_items == [])
     |> stream(:featured_items, featured_items)}
  end

  @impl true
  def handle_info(:carousel_tick, socket) do
    timer_ref = schedule_carousel_tick()
    next_idx = rem(socket.assigns.carousel_index + 1, length(socket.assigns.carousel_slides))

    {:noreply,
     socket
     |> assign(:carousel_index, next_idx)
     |> assign(:carousel_timer_ref, timer_ref)}
  end

  @impl true
  def handle_event("carousel_goto", %{"index" => idx_str}, socket) do
    total = length(socket.assigns.carousel_slides)

    idx =
      case Integer.parse(idx_str) do
        {n, ""} when n >= 0 and n < total -> n
        _ -> 0
      end

    if ref = socket.assigns[:carousel_timer_ref] do
      Process.cancel_timer(ref)
    end

    timer_ref = if connected?(socket), do: schedule_carousel_tick(), else: nil

    {:noreply,
     socket
     |> assign(:carousel_index, idx)
     |> assign(:carousel_timer_ref, timer_ref)}
  end

  @impl true
  def handle_event("quick_reserve", %{"quick_reserve" => params}, socket) do
    query =
      URI.encode_query(%{
        date: Map.get(params, "date", Date.utc_today() |> Date.to_iso8601()),
        party_size: Map.get(params, "party_size", "2"),
        time: Map.get(params, "time", "19:00")
      })

    {:noreply, push_navigate(socket, to: ~p"/reservations" <> "?" <> query)}
  end

  defp schedule_carousel_tick do
    Process.send_after(self(), :carousel_tick, @carousel_interval_ms)
  end

  defp build_carousel_slides([]) do
    @default_slides
  end

  defp build_carousel_slides(carousel_images) do
    Enum.map(carousel_images, fn img ->
      %{
        eyebrow: "Melprichi Restaurant",
        title: img.title,
        caption:
          img.caption ||
            "Freshly prepared wood-fired dishes and coastal flavors at Melprichi Restaurant.",
        image_path: img.image_path,
        cta_label: "Order Food Now",
        cta_path: "/menu"
      }
    end)
  end
end
