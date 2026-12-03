defmodule RestaurantsWeb.UserAuth do
  @moduledoc """
  Session plugs and LiveView `on_mount` hooks for registered Melprichi Restaurant
  customers who place food orders and privately track their own orders.
  """
  use RestaurantsWeb, :verified_routes

  import Plug.Conn
  import Phoenix.Controller

  alias Restaurants.Customers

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
    {:cont, mount_current_user(socket, session)}
  end

  def on_mount(:ensure_authenticated_user, _params, session, socket) do
    socket = mount_current_user(socket, session)

    if socket.assigns.current_user do
      {:cont, socket}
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
end
