defmodule Restaurants.Customers do
  @moduledoc """
  The Customers context for registering and authenticating Melprichi Restaurant guests,
  and reporting customer registrations to the Admin Dashboard.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Customers.User
  alias Restaurants.Repo

  @topic "customers:registered"

  def subscribe do
    Phoenix.PubSub.subscribe(Restaurants.PubSub, @topic)
  end

  def get_user(id) when is_integer(id), do: Repo.get(User, id)
  def get_user(_), do: nil

  def get_user_by_username(username) when is_binary(username) do
    clean = username |> String.trim() |> String.downcase()
    Repo.get_by(User, username: clean)
  end

  def get_user_by_username(_), do: nil

  def get_user_by_email(email) when is_binary(email) do
    clean = email |> String.trim() |> String.downcase()
    Repo.get_by(User, email: clean)
  end

  def get_user_by_email(_), do: nil

  def change_user_registration(%User{} = user, attrs \\ %{}) do
    User.registration_changeset(user, attrs)
  end

  def register_user(attrs \\ %{}) do
    changeset = User.registration_changeset(%User{}, attrs)
    username = Ecto.Changeset.get_field(changeset, :username)

    changeset =
      if changeset.valid? && is_binary(username) &&
           Restaurants.Accounts.get_admin_user_by_username(username) do
        Ecto.Changeset.add_error(changeset, :username, "this username is already taken")
      else
        changeset
      end

    changeset
    |> Repo.insert()
    |> case do
      {:ok, user} ->
        Phoenix.PubSub.broadcast(Restaurants.PubSub, @topic, {:user_registered, user})
        {:ok, user}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  def authenticate_user(username, password) when is_binary(username) and is_binary(password) do
    user = get_user_by_username(username)

    if user && User.valid_password?(user, password) do
      {:ok, user}
    else
      {:error, :invalid_credentials}
    end
  end

  def authenticate_user(_, _), do: {:error, :invalid_credentials}

  @doc """
  Returns the total number of registered customers.
  """
  def count_users do
    Repo.aggregate(User, :count, :id)
  end

  @doc """
  Returns registered customers (newest first) with their order counts and total spent in ngwee.
  """
  def list_users_with_stats do
    User
    |> order_by([u], desc: u.inserted_at, desc: u.id)
    |> preload(:orders)
    |> Repo.all()
    |> Enum.map(fn user ->
      orders_count = length(user.orders)
      total_spent_cents = Enum.reduce(user.orders, 0, &(&1.total_cents + &2))

      %{
        id: user.id,
        name: user.name,
        username: user.username,
        email: user.email,
        phone: user.phone,
        inserted_at: user.inserted_at,
        orders_count: orders_count,
        total_spent_cents: total_spent_cents
      }
    end)
  end

  @doc """
  Returns summary counts for customer registrations (total, joined today, with orders).
  """
  def customer_stats do
    users = list_users_with_stats()
    today_start = DateTime.new!(Date.utc_today(), ~T[00:00:00], "Etc/UTC")

    %{
      total_count: length(users),
      today_count:
        Enum.count(users, fn u ->
          DateTime.compare(u.inserted_at, today_start) != :lt
        end),
      with_orders_count: Enum.count(users, &(&1.orders_count > 0)),
      users: users
    }
  end
end
