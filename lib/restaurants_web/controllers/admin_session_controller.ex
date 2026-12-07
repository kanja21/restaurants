defmodule RestaurantsWeb.AdminSessionController do
  use RestaurantsWeb, :controller

  alias Restaurants.Accounts
  alias RestaurantsWeb.AdminAuth

  def new(conn, _params) do
    redirect(conn, to: ~p"/login")
  end

  def create(conn, %{"admin" => %{"username" => username, "password" => password}}) do
    case Accounts.authenticate_admin(username, password) do
      {:ok, admin} ->
        AdminAuth.log_in_admin(conn, admin)

      {:error, :invalid_credentials} ->
        form =
          Phoenix.Component.to_form(%{"username" => username, "password" => ""}, as: :admin)

        conn
        |> put_flash(:error, "Invalid username or password. Please try again.")
        |> render(:new, form: form, page_title: "Owner & Kitchen Login")
    end
  end

  def delete(conn, _params) do
    AdminAuth.log_out_admin(conn)
  end
end
