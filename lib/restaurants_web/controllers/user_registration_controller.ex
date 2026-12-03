defmodule RestaurantsWeb.UserRegistrationController do
  use RestaurantsWeb, :controller

  alias Restaurants.Customers
  alias Restaurants.Customers.User
  alias RestaurantsWeb.UserAuth

  def new(conn, _params) do
    changeset = Customers.change_user_registration(%User{})
    render(conn, :new, form: Phoenix.Component.to_form(changeset), page_title: "Create Account")
  end

  def create(conn, %{"user" => user_params}) do
    case Customers.register_user(user_params) do
      {:ok, user} ->
        UserAuth.log_in_user(conn, user, ~p"/menu")

      {:error, changeset} ->
        conn
        |> render(:new,
          form: Phoenix.Component.to_form(changeset),
          page_title: "Create Account"
        )
    end
  end
end
