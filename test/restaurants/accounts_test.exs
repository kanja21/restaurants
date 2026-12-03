defmodule Restaurants.AccountsTest do
  use Restaurants.DataCase, async: true

  alias Restaurants.Accounts

  describe "admin authentication" do
    test "registers an admin, hashes password, authenticates, and updates password" do
      assert {:ok, admin} =
               Accounts.register_admin_user(%{
                 name: "Melprichi Owner",
                 email: "Owner@Melprichi.com",
                 password: "secretpassword123"
               })

      assert admin.email == "owner@melprichi.com"
      assert String.starts_with?(admin.password_hash, "pbkdf2_sha256$")

      assert {:ok, authed} =
               Accounts.authenticate_admin("OWNER@melprichi.com", "secretpassword123")

      assert authed.id == admin.id

      assert {:error, :invalid_credentials} =
               Accounts.authenticate_admin("owner@melprichi.com", "wrongpass")

      assert {:ok, updated} =
               Accounts.update_admin_password(admin, "secretpassword123", "newpass456")

      assert {:ok, _} = Accounts.authenticate_admin("owner@melprichi.com", "newpass456")

      assert {:error, :invalid_credentials} =
               Accounts.authenticate_admin(updated.email, "secretpassword123")
    end
  end
end
