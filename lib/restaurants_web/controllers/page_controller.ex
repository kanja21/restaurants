defmodule RestaurantsWeb.PageController do
  use RestaurantsWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
