defmodule RestaurantsWeb.UserAuth do
  @moduledoc """
  Session plugs and LiveView `on_mount` hooks for registered Melprichi Restaurant
  customers who place food orders and privately track their own orders.
  """
  use RestaurantsWeb, :verified_routes

  import Plug.Conn
  import Phoenix.Controller

  alias Restaurants.Customers
  alias Restaurants.Orders

  @doc """
  Plug that loads `:current_user` from the session if signed in.
  """
  def fetch_current_user(conn, _opts) do
    user_id = get_session(conn, :user_id)
    user = user_id && Customers.get_user(user_id)
    assign(conn, :current_user, user)
  end

  @doc """
  Logs in a registered customer with session renewal.
  """
  def log_in_user(conn, user, redirect_to \\ nil) do
    return_to = redirect_to || get_session(conn, :user_return_to) || ~p"/menu"

    conn
    |> configure_session(renew: true)
    |> delete_session(:admin_user_id)
    |> delete_session(:live_socket_id)
    |> delete_session(:user_return_to)
    |> put_session(:user_id, user.id)
    |> put_session(:user_live_socket_id, "user_sessions:#{user.id}")
    |> put_flash(:info, "Welcome, #{user.name}!")
    |> redirect(to: return_to)
  end

  @doc """
  Logs out the current customer and disconnects any active customer LiveViews.
  """
  def log_out_user(conn) do
    if live_socket_id = get_session(conn, :user_live_socket_id) do
      RestaurantsWeb.Endpoint.broadcast(live_socket_id, "disconnect", %{})
    end

    conn
    |> configure_session(renew: true)
    |> delete_session(:user_id)
    |> delete_session(:user_live_socket_id)
    |> put_flash(:info, "You have signed out.")
    |> redirect(to: ~p"/")
  end

  @doc """
  Plug that redirects already-authenticated customers away from `/login` and `/register`.
  """
  def redirect_if_user_is_authenticated(conn, _opts) do
    cond do
      conn.assigns[:current_admin] ->
        conn
        |> redirect(to: ~p"/admin")
        |> halt()

      conn.assigns[:current_user] ->
        conn
        |> redirect(to: ~p"/track")
        |> halt()

      true ->
        conn
    end
  end

  @doc """
  LiveView `on_mount` hooks:
  - `:mount_current_user` — mounts `:current_user` (may be nil on public pages).
  - `:ensure_authenticated_user` — requires a logged-in customer before tracking orders.
  """
  def on_mount(:mount_current_user, _params, session, socket) do
    socket =
      socket
      |> mount_current_user(session)
      |> attach_order_notifications()

    {:cont, socket}
  end

  def on_mount(:ensure_authenticated_user, _params, session, socket) do
    socket = mount_current_user(socket, session)

    if socket.assigns.current_user do
      {:cont, attach_order_notifications(socket)}
    else
      socket =
        socket
        |> Phoenix.LiveView.put_flash(
          :error,
          "Please sign in or create an account to track your orders."
        )
        |> Phoenix.LiveView.redirect(to: ~p"/login")

      {:halt, socket}
    end
  end

  defp mount_current_user(socket, session) do
    Phoenix.Component.assign_new(socket, :current_user, fn ->
      case session["user_id"] do
        id when is_integer(id) -> Customers.get_user(id)
        _ -> nil
      end
    end)
  end

  defp attach_order_notifications(socket) do
    case socket.assigns[:current_user] do
      %{id: user_id} ->
        if Phoenix.LiveView.connected?(socket) do
          Orders.subscribe_user_orders(user_id)
        end

        orders = Orders.list_orders_for_user(user_id)
        summary = active_order_summary(orders)
        initial_alert = initial_ready_alert(orders)

        socket
        |> Phoenix.Component.assign(:active_order_summary, summary)
        |> Phoenix.Component.assign(:order_alert, initial_alert)
        |> Phoenix.LiveView.attach_hook(
          :user_order_notifications,
          :handle_info,
          &handle_user_order_info/2
        )
        |> Phoenix.LiveView.attach_hook(
          :user_order_alert_events,
          :handle_event,
          &handle_user_order_event/3
        )

      _ ->
        socket
        |> Phoenix.Component.assign(:active_order_summary, nil)
        |> Phoenix.Component.assign(:order_alert, nil)
    end
  end

  defp handle_user_order_info({:order_updated, updated_order}, socket) do
    case socket.assigns[:current_user] do
      %{id: user_id} when updated_order.user_id == user_id ->
        orders = Orders.list_orders_for_user(user_id)
        summary = active_order_summary(orders)

        alert =
          if alert_dismissed?(updated_order), do: nil, else: build_order_alert(updated_order)

        socket =
          socket
          |> Phoenix.Component.assign(:active_order_summary, summary)
          |> maybe_assign_order_alert(alert)
          |> maybe_flash_order_status(updated_order)
          |> maybe_push_order_sound(alert)

        if passthrough_order_view?(socket) do
          {:cont, socket}
        else
          {:halt, socket}
        end

      _ ->
        if passthrough_order_view?(socket), do: {:cont, socket}, else: {:halt, socket}
    end
  end

  defp handle_user_order_info({:order_created, new_order}, socket) do
    case socket.assigns[:current_user] do
      %{id: user_id} when new_order.user_id == user_id ->
        orders = Orders.list_orders_for_user(user_id)

        socket =
          Phoenix.Component.assign(socket, :active_order_summary, active_order_summary(orders))

        if passthrough_order_view?(socket), do: {:cont, socket}, else: {:halt, socket}

      _ ->
        if passthrough_order_view?(socket), do: {:cont, socket}, else: {:halt, socket}
    end
  end

  defp handle_user_order_info({:order_deleted, deleted_order}, socket) do
    case socket.assigns[:current_user] do
      %{id: user_id} ->
        orders = Orders.list_orders_for_user(user_id)

        socket =
          socket
          |> Phoenix.Component.assign(:active_order_summary, active_order_summary(orders))
          |> maybe_clear_deleted_alert(deleted_order)

        if passthrough_order_view?(socket), do: {:cont, socket}, else: {:halt, socket}

      _ ->
        if passthrough_order_view?(socket), do: {:cont, socket}, else: {:halt, socket}
    end
  end

  defp handle_user_order_info({:order_alert_dismissed, dismissed_order}, socket) do
    socket =
      case socket.assigns[:order_alert] do
        %{order_code: code, status: status}
        when code == dismissed_order.order_code and
               status == dismissed_order.alert_dismissed_status ->
          Phoenix.Component.assign(socket, :order_alert, nil)

        _ ->
          socket
      end

    {:halt, socket}
  end

  defp handle_user_order_info(_msg, socket), do: {:cont, socket}

  defp handle_user_order_event("dismiss_order_alert", _params, socket) do
    with %{id: user_id} <- socket.assigns[:current_user],
         %{order_code: order_code, status: status} <- socket.assigns[:order_alert] do
      _ = Orders.dismiss_order_alert(user_id, order_code, status)
    end

    {:halt, Phoenix.Component.assign(socket, :order_alert, nil)}
  end

  defp handle_user_order_event(_event, _params, socket), do: {:cont, socket}

  defp passthrough_order_view?(socket) do
    socket.view in [RestaurantsWeb.OrderTrackerLive.Index, RestaurantsWeb.MenuLive.Index]
  end

  defp active_order_summary(orders) do
    cond do
      ready = Enum.find(orders, &(&1.status == "ready")) ->
        %{
          status: "ready",
          order_code: ready.order_code,
          count: Enum.count(orders, &(&1.status == "ready"))
        }

      preparing = Enum.find(orders, &(&1.status == "preparing")) ->
        %{
          status: "preparing",
          order_code: preparing.order_code,
          count: Enum.count(orders, &(&1.status == "preparing"))
        }

      active = Enum.find(orders, &(&1.status in ["received", "awaiting_payment"])) ->
        %{
          status: "received",
          order_code: active.order_code,
          count: Enum.count(orders, &(&1.status in ["received", "awaiting_payment"]))
        }

      true ->
        nil
    end
  end

  defp initial_ready_alert(orders) do
    cutoff = DateTime.add(DateTime.utc_now(), -7200, :second)

    cond do
      ready_order =
          Enum.find(orders, fn order ->
            order.status == "ready" and not alert_dismissed?(order)
          end) ->
        build_order_alert(ready_order)

      recent_done =
          Enum.find(orders, fn order ->
            order.status in ["completed", "cancelled"] and
              not alert_dismissed?(order) and
                DateTime.compare(order.updated_at, cutoff) == :gt
          end) ->
        build_order_alert(recent_done)

      true ->
        nil
    end
  end

  defp alert_dismissed?(order) do
    is_binary(order.alert_dismissed_status) and order.alert_dismissed_status == order.status
  end

  defp build_order_alert(%{status: "ready"} = order) do
    %{
      id: System.unique_integer([:positive]),
      status: "ready",
      order_code: order.order_code,
      title: "Food is Ready!",
      message:
        order.ready_message ||
          "Your Melprichi Restaurant order #{order.order_code} is freshly prepared and ready!"
    }
  end

  defp build_order_alert(%{status: "preparing"} = order) do
    %{
      id: System.unique_integer([:positive]),
      status: "preparing",
      order_code: order.order_code,
      title: "Kitchen Preparing Your Order",
      message: "Our chefs are freshly preparing order #{order.order_code} right now."
    }
  end

  defp build_order_alert(%{status: "completed"} = order) do
    action = if order.fulfillment_type == "delivery", do: "delivered", else: "picked up"

    %{
      id: System.unique_integer([:positive]),
      status: "completed",
      order_code: order.order_code,
      title: "Order Completed",
      message: "Order #{order.order_code} has been #{action} and completed. Enjoy your meal!"
    }
  end

  defp build_order_alert(%{status: "cancelled"} = order) do
    reason = order.cancellation_reason || "Unable to fulfill at this time."

    %{
      id: System.unique_integer([:positive]),
      status: "cancelled",
      order_code: order.order_code,
      title: "Order Cancelled",
      message: "Order #{order.order_code} was cancelled: #{reason}"
    }
  end

  defp build_order_alert(_order), do: nil

  defp maybe_assign_order_alert(socket, nil), do: socket

  defp maybe_assign_order_alert(socket, alert),
    do: Phoenix.Component.assign(socket, :order_alert, alert)

  defp maybe_clear_deleted_alert(socket, deleted_order) do
    case socket.assigns[:order_alert] do
      %{order_code: code} when code == deleted_order.order_code ->
        Phoenix.Component.assign(socket, :order_alert, nil)

      _ ->
        socket
    end
  end

  defp maybe_flash_order_status(socket, %{status: "preparing"} = order) do
    Phoenix.LiveView.put_flash(
      socket,
      :info,
      "Order #{order.order_code} is now being prepared in the kitchen!"
    )
  end

  defp maybe_flash_order_status(socket, %{status: "ready"} = order) do
    Phoenix.LiveView.put_flash(
      socket,
      :info,
      order.ready_message || "Your Melprichi Restaurant order #{order.order_code} is READY!"
    )
  end

  defp maybe_flash_order_status(socket, %{status: "completed"} = order) do
    Phoenix.LiveView.put_flash(
      socket,
      :info,
      "Order #{order.order_code} is completed. Enjoy your meal!"
    )
  end

  defp maybe_flash_order_status(socket, %{status: "cancelled"} = order) do
    reason = order.cancellation_reason || "Unable to fulfill at this time."

    Phoenix.LiveView.put_flash(
      socket,
      :error,
      "Order #{order.order_code} was cancelled: #{reason}"
    )
  end

  defp maybe_flash_order_status(socket, _order), do: socket

  defp maybe_push_order_sound(socket, %{status: status} = alert)
       when status in ["preparing", "ready", "completed", "cancelled"] do
    Phoenix.LiveView.push_event(socket, "order_status_alert", %{
      status: alert.status,
      order_code: alert.order_code,
      title: alert.title,
      message: alert.message
    })
  end

  defp maybe_push_order_sound(socket, _), do: socket
end
