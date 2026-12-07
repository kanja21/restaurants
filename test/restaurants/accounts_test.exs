defmodule Restaurants.AccountsTest do
  use Restaurants.DataCase, async: true

  alias Restaurants.Accounts

  describe "admin authentication" do
    test "registers an admin, hashes password, authenticates by username, and updates password" do
      assert {:ok, admin} =
               Accounts.register_admin_user(%{
                 name: "Melprichi Owner",
                 username: "Melprichi_Owner",
                 email: "Owner@Melprichi.com",
                 password: "secretpassword123"
               })

      assert admin.username == "melprichi_owner"
      assert admin.email == "owner@melprichi.com"
      assert String.starts_with?(admin.password_hash, "pbkdf2_sha256$")

      assert {:ok, authed} =
               Accounts.authenticate_admin("MELPRICHI_OWNER", "secretpassword123")

      assert authed.id == admin.id

      # Email is no longer accepted for login
      assert {:error, :invalid_credentials} =
               Accounts.authenticate_admin("owner@melprichi.com", "secretpassword123")

      assert {:error, :invalid_credentials} =
               Accounts.authenticate_admin("melprichi_owner", "wrongpass")

      assert {:ok, updated} =
               Accounts.update_admin_password(admin, "secretpassword123", "newpass456")

      assert {:ok, _} = Accounts.authenticate_admin("melprichi_owner", "newpass456")

      assert {:error, :invalid_credentials} =
               Accounts.authenticate_admin(updated.username, "secretpassword123")
    end
  end
end
