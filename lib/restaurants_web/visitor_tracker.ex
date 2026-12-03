defmodule RestaurantsWeb.VisitorTracker do
  @moduledoc """
  Assigns an anonymous visitor ID in the browser session and records public
  page views once per connected LiveView navigation.
  """
  import Plug.Conn

  alias Restaurants.Analytics

  @doc """
  Plug that ensures every browser session has a stable anonymous `visitor_id`.
  """
  def ensure_visitor_id(conn, _opts) do
    case get_session(conn, :visitor_id) do
      id when is_binary(id) and byte_size(id) > 0 ->
        conn

      _ ->
        visitor_id = Base.url_encode64(:crypto.strong_rand_bytes(12), padding: false)
        put_session(conn, :visitor_id, visitor_id)
    end
  end

  @doc """
  LiveView `on_mount` hook that records connected page views for public routes.
  """
  def on_mount(:track_visit, _params, session, socket) do
    visitor_id =
      session["visitor_id"] ||
        Base.url_encode64(:crypto.strong_rand_bytes(12), padding: false)

    socket =
      socket
      |> Phoenix.Component.assign(:visitor_id, visitor_id)
      |> Phoenix.Component.assign(:last_tracked_path, nil)
      |> Phoenix.LiveView.attach_hook(:record_page_view, :handle_params, fn _params, uri, sock ->
        path = URI.parse(uri).path || "/"

        if Phoenix.LiveView.connected?(sock) and sock.assigns.last_tracked_path != path do
          _ = Analytics.record_page_view(path, sock.assigns.visitor_id)
          {:cont, Phoenix.Component.assign(sock, :last_tracked_path, path)}
        else
          {:cont, sock}
        end
      end)

    {:cont, socket}
  end
end
