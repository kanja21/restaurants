defmodule RestaurantsWeb.BrandingController do
  use RestaurantsWeb, :controller

  alias Restaurants.Site

  def logo(conn, _params) do
    case Site.get_site_logo() do
      {binary, content_type} when is_binary(binary) ->
        conn
        |> put_resp_content_type(content_type || "image/png", nil)
        |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
        |> send_resp(200, binary)

      _ ->
        send_resp(conn, 404, "Not found")
    end
  end
end
