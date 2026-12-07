defmodule Restaurants.Accounts do
  @moduledoc """
  The Accounts context for Melprichi Restaurant owner/kitchen login and authentication.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Accounts.AdminUser
  alias Restaurants.Repo

  @doc """
  Gets an admin user by ID, returning nil if not found.
  """
  def get_admin_user(id) when is_integer(id), do: Repo.get(AdminUser, id)
  def get_admin_user(_), do: nil

  @doc """
  Gets an admin user by username (case-insensitive).
  """
  def get_admin_user_by_username(username) when is_binary(username) do
    clean = username |> String.trim() |> String.downcase()
    Repo.get_by(AdminUser, username: clean)
  end

  def get_admin_user_by_username(_), do: nil

  @doc """
  Gets an admin user by email (case-insensitive).
  """
  def get_admin_user_by_email(email) when is_binary(email) do
    clean = email |> String.trim() |> String.downcase()
    Repo.get_by(AdminUser, email: clean)
  end

  def get_admin_user_by_email(_), do: nil

  @doc """
  Authenticates an admin user by username and password.
  """
  def authenticate_admin(username, password) when is_binary(username) and is_binary(password) do
    admin = get_admin_user_by_username(username)

    if admin && AdminUser.valid_password?(admin, password) do
      {:ok, admin}
    else
      {:error, :invalid_credentials}
    end
  end

  def authenticate_admin(_, _), do: {:error, :invalid_credentials}

  @doc """
  Registers a new admin user account.
  """
  def register_admin_user(attrs \\ %{}) do
    %AdminUser{role: "owner"}
    |> AdminUser.registration_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Ensures an owner account exists with the given username or email (used for idempotent seeding).
  """
  def ensure_owner_account!(attrs) do
    username = (attrs[:username] || attrs["username"] || "") |> String.trim() |> String.downcase()
    email = (attrs[:email] || attrs["email"] || "") |> String.trim() |> String.downcase()

    existing =
      if(username != "", do: get_admin_user_by_username(username)) ||
        if(email != "", do: get_admin_user_by_email(email))

    case existing do
      %AdminUser{} = admin ->
        admin

      nil ->
        {:ok, admin} = register_admin_user(attrs)
        admin
    end
  end

  @doc """
  Updates an admin user's password after verifying their current password.
  """
  def update_admin_password(%AdminUser{} = admin, current_password, new_password) do
    if AdminUser.valid_password?(admin, current_password) do
      admin
      |> AdminUser.password_changeset(%{password: new_password})
      |> Repo.update()
    else
      changeset =
        admin
        |> AdminUser.password_changeset(%{password: new_password})
        |> Ecto.Changeset.add_error(:current_password, "is not valid")

      {:error, %{changeset | action: :update}}
    end
  end
end
