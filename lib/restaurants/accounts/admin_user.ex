defmodule Restaurants.Accounts.AdminUser do
  @moduledoc """
  Schema representing a Melprichi Restaurant owner or kitchen staff account.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @iterations 100_000
  @key_length 32

  schema "admin_users" do
    field :name, :string
    field :username, :string
    field :email, :string
    field :password, :string, virtual: true, redact: true
    field :password_hash, :string, redact: true
    field :role, :string, default: "owner"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def registration_changeset(admin_user, attrs) do
    admin_user
    |> cast(attrs, [:name, :username, :email, :password])
    |> validate_required([:name, :username, :email, :password])
    |> update_change(:username, &(&1 |> String.trim() |> String.downcase()))
    |> update_change(:email, &(&1 |> String.trim() |> String.downcase()))
    |> validate_length(:username, min: 3, max: 30)
    |> validate_format(:username, ~r/^[a-z0-9][a-z0-9._-]*$/,
      message:
        "must start with a letter or number and only contain letters, numbers, '.', '_' or '-'"
    )
    |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:name, min: 2, max: 120)
    |> validate_length(:password, min: 6, max: 72)
    |> unique_constraint(:username, message: "this username is already taken")
    |> unique_constraint(:email)
    |> put_password_hash()
  end

  @doc false
  def password_changeset(admin_user, attrs) do
    admin_user
    |> cast(attrs, [:password])
    |> validate_required([:password])
    |> validate_length(:password, min: 6, max: 72)
    |> put_password_hash()
  end

  @doc """
  Verifies a plaintext password against the stored PBKDF2-SHA256 hash using constant-time comparison.
  """
  def valid_password?(%__MODULE__{password_hash: stored_hash}, password)
      when is_binary(stored_hash) and is_binary(password) and byte_size(password) > 0 do
    case String.split(stored_hash, "$") do
      ["pbkdf2_sha256", iter_str, salt_b64, hash_b64] ->
        with {iterations, ""} <- Integer.parse(iter_str),
             {:ok, salt} <- Base.decode64(salt_b64),
             {:ok, expected_hash} <- Base.decode64(hash_b64) do
          derived =
            :crypto.pbkdf2_hmac(:sha256, password, salt, iterations, byte_size(expected_hash))

          Plug.Crypto.secure_compare(derived, expected_hash)
        else
          _ -> false
        end

      _ ->
        false
    end
  end

  def valid_password?(_, _), do: false

  defp put_password_hash(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: password}} ->
        salt = :crypto.strong_rand_bytes(16)
        derived = :crypto.pbkdf2_hmac(:sha256, password, salt, @iterations, @key_length)
        encoded = "pbkdf2_sha256$#{@iterations}$#{Base.encode64(salt)}$#{Base.encode64(derived)}"

        changeset
        |> put_change(:password_hash, encoded)
        |> delete_change(:password)

      _ ->
        changeset
    end
  end
end
