defmodule RestaurantsWeb.OrderTrackerLive.Index do
  use RestaurantsWeb, :live_view

  alias Restaurants.Menu
  alias Restaurants.Orders

  @impl true
  def mount(params, _session, socket) do
    current_user = socket.assigns.current_user
    user_orders = Orders.list_orders_for_user(current_user.id)

    code = Map.get(params, "code", "") |> String.trim() |> String.upcase()

    {selected_order, access_denied?} =
      cond do
        code != "" ->
          case Orders.get_user_order_by_code(current_user.id, code) do
            nil -> {nil, true}
            found -> {found, false}
          end

        user_orders != [] ->
          {hd(user_orders), false}

        true ->
          {nil, false}
      end

    if connected?(socket) do
      Enum.each(user_orders, fn order ->
        Orders.subscribe_order(order.order_code)
      end)
    end

    {:ok,
     socket
     |> assign(:page_title, "My Orders & Live Tracking")
     |> assign(:lookup_form, to_form(%{"order_code" => code}, as: :track))
     |> assign(:user_orders, user_orders)
     |> assign(:order, selected_order)
     |> assign(:access_denied?, access_denied?)}
  end

  @impl true
  def handle_info({:order_updated, updated_order}, socket) do
    current_user = socket.assigns.current_user

    if updated_order.user_id == current_user.id do
      user_orders = Orders.list_orders_for_user(current_user.id)

      selected =
        if socket.assigns.order && socket.assigns.order.id == updated_order.id do
          updated_order
        else
          socket.assigns.order
        end

      socket =
        socket
        |> assign(:user_orders, user_orders)
        |> assign(:order, selected)
        |> maybe_flash_ready(updated_order)

      {:noreply, socket}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:order_created, _order}, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_info({:order_deleted, deleted_order}, socket) do
    current_user = socket.assigns.current_user
    user_orders = Orders.list_orders_for_user(current_user.id)

    selected =
      if socket.assigns.order && socket.assigns.order.id == deleted_order.id do
        List.first(user_orders)
      else
        socket.assigns.order
      end

    {:noreply,
     socket
     |> assign(:user_orders, user_orders)
     |> assign(:order, selected)}
  end

  @impl true
  def handle_event("select_order", %{"code" => code}, socket) do
    current_user = socket.assigns.current_user
    order = Orders.get_user_order_by_code(current_user.id, code)

    {:noreply,
     socket
     |> assign(:order, order)
     |> assign(:access_denied?, is_nil(order))
     |> assign(:lookup_form, to_form(%{"order_code" => code}, as: :track))}
  end

  @impl true
  def handle_event("lookup_order", %{"track" => %{"order_code" => raw_code}}, socket) do
    current_user = socket.assigns.current_user
    code = raw_code |> String.trim() |> String.upcase()
    order = Orders.get_user_order_by_code(current_user.id, code)

    {:noreply,
     socket
     |> assign(:lookup_form, to_form(%{"order_code" => code}, as: :track))
     |> assign(:order, order)
     |> assign(:access_denied?, is_nil(order))}
  end

  defp maybe_flash_ready(socket, %{status: "ready"} = order) do
    put_flash(
      socket,
      :info,
      order.ready_message || "Your Melprichi Restaurant order #{order.order_code} is READY!"
    )
  end

  defp maybe_flash_ready(socket, %{status: "cancelled"} = order) do
    reason = order.cancellation_reason || "Unable to fulfill at this time."
    put_flash(socket, :error, "Order #{order.order_code} was cancelled: #{reason}")
  end

  defp maybe_flash_ready(socket, _order), do: socket

  defp step_completed?(status, step) do
    rank = %{
      "awaiting_payment" => 0,
      "received" => 1,
      "preparing" => 2,
      "ready" => 3,
      "completed" => 4
    }

    Map.get(rank, status, 0) >= step
  end
end
