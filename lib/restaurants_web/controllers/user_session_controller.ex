defmodule RestaurantsWeb.UserSessionController do
  use RestaurantsWeb, :controller

  alias Restaurants.Accounts
  alias Restaurants.Customers
  alias RestaurantsWeb.AdminAuth
  alias RestaurantsWeb.UserAuth

  def new(conn, _params) do
    form = Phoenix.Component.to_form(%{"email" => "", "password" => ""}, as: :user)
    render(conn, :new, form: form, page_title: "Sign In")
  end

  def create(conn, %{"user" => %{"email" => email, "password" => password}}) do
    case Accounts.authenticate_admin(email, password) do
      {:ok, admin} ->
        AdminAuth.log_in_admin(conn, admin)

      {:error, :invalid_credentials} ->
        case Customers.authenticate_user(email, password) do
          {:ok, user} ->
            UserAuth.log_in_user(conn, user)

          {:error, :invalid_credentials} ->
            form = Phoenix.Component.to_form(%{"email" => email, "password" => ""}, as: :user)

            conn
            |> put_flash(:error, "Invalid email or password. Please try again.")
            |> render(:new, form: form, page_title: "Sign In")
        end
    end
  end

  def delete(conn, _params) do
    UserAuth.log_out_user(conn)
  end
end
