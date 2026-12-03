defmodule RestaurantsWeb.MenuLive.Index do
  use RestaurantsWeb, :live_view

  alias Restaurants.Menu
  alias Restaurants.Orders
  alias Restaurants.Orders.PickupOrder

  @default_order_params %{
    "fulfillment_type" => "pickup",
    "payment_method" => "mtn_momo",
    "pickup_time" => "As soon as possible (25–35 min)"
  }

  @impl true
  def mount(_params, _session, socket) do
    items = Menu.list_menu_items()
    current_user = socket.assigns[:current_user]

    initial_order_params =
      if current_user do
        Map.merge(@default_order_params, %{
          "customer_name" => current_user.name,
          "customer_email" => current_user.email,
          "customer_phone" => current_user.phone,
          "payment_phone" => current_user.phone
        })
      else
        @default_order_params
      end

    order_form = to_form(Orders.change_pickup_order(%PickupOrder{}, initial_order_params))
    search_form = to_form(%{"query" => ""}, as: :search)

    {:ok,
     socket
     |> assign(:page_title, "Menu & Online Ordering")
     |> assign(:categories, Menu.category_meta())
     |> assign(:dietary_options, Menu.dietary_options())
     |> assign(:pickup_times, Orders.pickup_times())
     |> assign(:payment_methods, Orders.payment_method_details())
     |> assign(:selected_category, "all")
     |> assign(:selected_dietary, nil)
     |> assign(:search_query, "")
     |> assign(:search_form, search_form)
     |> assign(:item_count, length(items))
     |> assign(:visible_ids, MapSet.new(items, & &1.id))
     |> assign(:bag, %{})
     |> assign(:bag_open?, false)
     |> assign(:order_params, initial_order_params)
     |> assign(:selected_fulfillment, "pickup")
     |> assign(:selected_payment_method, "mtn_momo")
     |> assign(:order_form, order_form)
     |> assign(:pending_payment_order, nil)
     |> assign(:confirmed_order, nil)
     |> stream(:menu_items, items)}
  end

  @impl true
  def handle_info({:order_updated, updated_order}, socket) do
    socket =
      cond do
        socket.assigns.confirmed_order &&
            socket.assigns.confirmed_order.id == updated_order.id ->
          socket = assign(socket, :confirmed_order, updated_order)

          if updated_order.status == "ready" do
            put_flash(
              socket,
              :info,
              updated_order.ready_message ||
                "Your Melprichi Restaurant order #{updated_order.order_code} is READY!"
            )
          else
            socket
          end

        socket.assigns.pending_payment_order &&
            socket.assigns.pending_payment_order.id == updated_order.id ->
          assign(socket, :pending_payment_order, updated_order)

        true ->
          socket
      end

    {:noreply, socket}
  end

  @impl true
  def handle_info({:order_created, _order}, socket), do: {:noreply, socket}

  @impl true
  def handle_info({:order_deleted, _order}, socket), do: {:noreply, socket}

  @impl true
  def handle_event("select_category", %{"category" => category}, socket) do
    {:noreply,
     socket
     |> assign(:selected_category, category)
     |> reload_menu_items()}
  end

  @impl true
  def handle_event("toggle_dietary", %{"tag" => tag}, socket) do
    next_tag = if socket.assigns.selected_dietary == tag, do: nil, else: tag

    {:noreply,
     socket
     |> assign(:selected_dietary, next_tag)
     |> reload_menu_items()}
  end

  @impl true
  def handle_event("search", %{"search" => %{"query" => query}}, socket) do
    {:noreply,
     socket
     |> assign(:search_query, query)
     |> assign(:search_form, to_form(%{"query" => query}, as: :search))
     |> reload_menu_items()}
  end

  @impl true
  def handle_event("clear_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:selected_category, "all")
     |> assign(:selected_dietary, nil)
     |> assign(:search_query, "")
     |> assign(:search_form, to_form(%{"query" => ""}, as: :search))
     |> reload_menu_items()}
  end

  @impl true
  def handle_event("add_to_bag", %{"id" => id_str}, socket) do
    id = String.to_integer(id_str)
    item = Menu.get_menu_item!(id)

    bag =
      Map.update(socket.assigns.bag, id, %{item: item, quantity: 1}, fn entry ->
        %{entry | quantity: entry.quantity + 1}
      end)

    socket =
      socket
      |> assign(:bag, bag)
      |> assign(:confirmed_order, nil)
      |> assign(:pending_payment_order, nil)
      |> maybe_restream_item(item)
      |> put_flash(:info, "Added #{item.name} to your order.")

    {:noreply, socket}
  end

  @impl true
  def handle_event("update_qty", %{"id" => id_str, "delta" => delta_str}, socket) do
    id = String.to_integer(id_str)
    delta = String.to_integer(delta_str)

    {bag, affected_item} =
      case Map.get(socket.assigns.bag, id) do
        nil ->
          {socket.assigns.bag, nil}

        %{item: item, quantity: qty} ->
          new_qty = qty + delta

          if new_qty <= 0 do
            {Map.delete(socket.assigns.bag, id), item}
          else
            {Map.put(socket.assigns.bag, id, %{item: item, quantity: new_qty}), item}
          end
      end

    socket =
      socket
      |> assign(:bag, bag)
      |> maybe_restream_item(affected_item)

    {:noreply, socket}
  end

  @impl true
  def handle_event("remove_from_bag", %{"id" => id_str}, socket) do
    id = String.to_integer(id_str)
    affected_item = get_in(socket.assigns.bag, [id, :item])
    bag = Map.delete(socket.assigns.bag, id)

    {:noreply,
     socket
     |> assign(:bag, bag)
     |> maybe_restream_item(affected_item)}
  end

  @impl true
  def handle_event("toggle_bag", _params, socket) do
    {:noreply, assign(socket, :bag_open?, !socket.assigns.bag_open?)}
  end

  @impl true
  def handle_event("close_bag", _params, socket) do
    {:noreply, assign(socket, :bag_open?, false)}
  end

  @impl true
  def handle_event("select_fulfillment", %{"type" => type}, socket) do
    merged = Map.put(socket.assigns.order_params, "fulfillment_type", type)
    changeset = Orders.change_pickup_order(%PickupOrder{}, merged)

    {:noreply,
     socket
     |> assign(:selected_fulfillment, type)
     |> assign(:order_params, merged)
     |> assign(:order_form, to_form(changeset))}
  end

  @impl true
  def handle_event("select_payment_method", %{"method" => method}, socket) do
    merged = Map.put(socket.assigns.order_params, "payment_method", method)
    changeset = Orders.change_pickup_order(%PickupOrder{}, merged)

    {:noreply,
     socket
     |> assign(:selected_payment_method, method)
     |> assign(:order_params, merged)
     |> assign(:order_form, to_form(changeset))}
  end

  @impl true
  def handle_event("validate_order", %{"pickup_order" => incoming_params}, socket) do
    merged = Map.merge(socket.assigns.order_params, incoming_params)

    # Auto-detect Zambian mobile money network when typing a mobile money number
    current_method = Map.get(merged, "payment_method", socket.assigns.selected_payment_method)
    payment_phone = Map.get(incoming_params, "payment_phone", "")

    detected =
      if Orders.mobile_money?(current_method) do
        Orders.detect_mobile_provider(payment_phone)
      else
        nil
      end

    final_method = detected || current_method
    merged = Map.put(merged, "payment_method", final_method)

    changeset =
      %PickupOrder{}
      |> Orders.change_pickup_order(merged)
      |> Map.put(:action, :validate)

    {:noreply,
     socket
     |> assign(:order_params, merged)
     |> assign(
       :selected_fulfillment,
       Map.get(merged, "fulfillment_type", socket.assigns.selected_fulfillment)
     )
     |> assign(:selected_payment_method, final_method)
     |> assign(:order_form, to_form(changeset))}
  end

  @impl true
  def handle_event("place_order", %{"pickup_order" => incoming_params}, socket) do
    case socket.assigns[:current_user] do
      nil ->
        {:noreply,
         socket
         |> put_flash(:error, "Please sign in or register an account before placing an order.")
         |> push_navigate(to: ~p"/login")}

      current_user ->
        merged = Map.merge(socket.assigns.order_params, incoming_params)
        cart_entries = bag_entries(socket.assigns.bag)

        case Orders.create_pickup_order(merged, cart_entries, user_id: current_user.id) do
          {:ok, order} ->
            if connected?(socket), do: Orders.subscribe_order(order.order_code)
            previous_items = Enum.map(cart_entries, & &1.item)

            reset_params =
              Map.merge(@default_order_params, %{
                "customer_name" => current_user.name,
                "customer_email" => current_user.email,
                "customer_phone" => current_user.phone,
                "payment_phone" => current_user.phone
              })

            socket =
              socket
              |> assign(:bag, %{})
              |> assign(:order_params, reset_params)
              |> assign(:selected_fulfillment, "pickup")
              |> assign(:selected_payment_method, "mtn_momo")
              |> assign(
                :order_form,
                to_form(Orders.change_pickup_order(%PickupOrder{}, reset_params))
              )

            socket =
              if order.payment_status == "awaiting_pin" do
                socket
                |> assign(:pending_payment_order, order)
                |> assign(:confirmed_order, nil)
                |> put_flash(
                  :info,
                  "Mobile Money prompt sent to #{order.payment_phone}. Approve on your phone to complete payment."
                )
              else
                socket
                |> assign(:pending_payment_order, nil)
                |> assign(:confirmed_order, order)
                |> put_flash(:info, "Order #{order.order_code} received by our kitchen!")
              end

            socket =
              Enum.reduce(previous_items, socket, fn item, acc ->
                maybe_restream_item(acc, item)
              end)

            {:noreply, socket}

          {:error, changeset} ->
            {:noreply,
             socket
             |> assign(:order_params, merged)
             |> assign(:order_form, to_form(changeset))}
        end
    end
  end

  @impl true
  def handle_event("confirm_mobile_payment", _params, socket) do
    case socket.assigns.pending_payment_order do
      %PickupOrder{} = order ->
        case Orders.confirm_mobile_money_payment(order) do
          {:ok, paid_order} ->
            {:noreply,
             socket
             |> assign(:pending_payment_order, nil)
             |> assign(:confirmed_order, paid_order)
             |> put_flash(
               :info,
               "Payment confirmed (#{paid_order.payment_reference})! Your order #{paid_order.order_code} is now being prepared."
             )}

          {:error, _changeset} ->
            {:noreply, put_flash(socket, :error, "Could not confirm payment. Please try again.")}
        end

      nil ->
        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("resend_mobile_prompt", _params, socket) do
    case socket.assigns.pending_payment_order do
      %PickupOrder{} = order ->
        {:noreply,
         put_flash(
           socket,
           :info,
           "Resent #{Orders.payment_method_label(order.payment_method)} prompt to #{order.payment_phone}."
         )}

      nil ->
        {:noreply, socket}
    end
  end

  defp reload_menu_items(socket) do
    items =
      Menu.list_menu_items(
        category: socket.assigns.selected_category,
        dietary: socket.assigns.selected_dietary,
        search: socket.assigns.search_query
      )

    socket
    |> assign(:item_count, length(items))
    |> assign(:visible_ids, MapSet.new(items, & &1.id))
    |> stream(:menu_items, items, reset: true)
  end

  defp maybe_restream_item(socket, nil), do: socket

  defp maybe_restream_item(socket, item) do
    if MapSet.member?(socket.assigns.visible_ids, item.id) do
      stream_insert(socket, :menu_items, item)
    else
      socket
    end
  end

  defp bag_entries(bag) do
    bag
    |> Map.values()
    |> Enum.sort_by(& &1.item.sort_order)
  end

  defp bag_item_count(bag) do
    bag
    |> Map.values()
    |> Enum.reduce(0, fn %{quantity: qty}, acc -> acc + qty end)
  end

  defp item_bag_qty(bag, item_id) do
    case Map.get(bag, item_id) do
      %{quantity: qty} -> qty
      nil -> 0
    end
  end
end
