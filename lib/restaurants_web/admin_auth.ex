defmodule RestaurantsWeb.AdminAuth do
  @moduledoc """
  Session plugs and LiveView `on_mount` hooks protecting Melprichi Restaurant's
  Kitchen & Admin dashboard.
  """
  use RestaurantsWeb, :verified_routes

  import Plug.Conn
  import Phoenix.Controller

  alias Restaurants.Accounts

  @doc """
  Plug that loads `:current_admin` from the session if signed in.
  """
  def fetch_current_admin(conn, _opts) do
    admin_id = get_session(conn, :admin_user_id)
    admin = admin_id && Accounts.get_admin_user(admin_id)
    assign(conn, :current_admin, admin)
  end

  @doc """
  Logs in an admin user with session renewal.
  """
  def log_in_admin(conn, admin) do
    conn
    |> configure_session(renew: true)
    |> clear_session()
    |> put_session(:admin_user_id, admin.id)
    |> put_session(:live_socket_id, "admin_sessions:#{admin.id}")
    |> put_flash(:info, "Welcome back, #{admin.name}!")
    |> redirect(to: ~p"/admin")
  end

  @doc """
  Logs out the current admin user and disconnects any active admin LiveViews.
  """
  def log_out_admin(conn) do
    if live_socket_id = get_session(conn, :live_socket_id) do
      RestaurantsWeb.Endpoint.broadcast(live_socket_id, "disconnect", %{})
    end

    conn
    |> configure_session(renew: true)
    |> clear_session()
    |> put_flash(:info, "You have signed out of Melprichi Kitchen.")
    |> redirect(to: ~p"/")
  end

  @doc """
  Plug that redirects already-authenticated admins to `/admin`.
  """
  def redirect_if_admin_is_authenticated(conn, _opts) do
    if conn.assigns[:current_admin] do
      conn
      |> redirect(to: ~p"/admin")
      |> halt()
    else
      conn
    end
  end

  @doc """
  Plug that requires an authenticated admin for HTTP routes.
  """
  def require_authenticated_admin(conn, _opts) do
    if conn.assigns[:current_admin] do
      conn
    else
      conn
      |> put_flash(:error, "Please sign in to continue.")
      |> redirect(to: ~p"/login")
      |> halt()
    end
  end

  @doc """
  LiveView `on_mount` hook ensuring an admin is logged in before mounting `/admin`.
  """
  def on_mount(:ensure_authenticated, _params, session, socket) do
    socket = mount_current_admin(socket, session)

    if socket.assigns.current_admin do
      {:cont, socket}
    else
      socket =
        socket
        |> Phoenix.LiveView.put_flash(:error, "Please sign in to continue.")
        |> Phoenix.LiveView.redirect(to: ~p"/login")

      {:halt, socket}
    end
  end

  defp mount_current_admin(socket, session) do
    Phoenix.Component.assign_new(socket, :current_admin, fn ->
      case session["admin_user_id"] do
        id when is_integer(id) -> Accounts.get_admin_user(id)
        _ -> nil
      end
    end)
  end
end
