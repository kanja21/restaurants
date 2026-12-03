defmodule Restaurants.OrdersTest do
  use Restaurants.DataCase, async: true

  alias Restaurants.Menu
  alias Restaurants.Orders

  describe "mobile money and food orders" do
    setup do
      {:ok, item} =
        Menu.create_menu_item(%{
          name: "Fig Galette",
          slug: "orders-fig-galette",
          category: "desserts",
          description: "Caramelized fig tart with olive oil gelato.",
          price_cents: 17_500
        })

      %{item: item}
    end

    test "creates a Mobile Money order, normalizes Zambian phone, and confirms payment", %{
      item: item
    } do
      cart = [%{item: item, quantity: 2}]

      assert {:ok, order} =
               Orders.create_pickup_order(
                 %{
                   customer_name: "Chileshe Mwansa",
                   customer_email: "chileshe@example.com",
                   customer_phone: "097 555 0144",
                   fulfillment_type: "delivery",
                   delivery_address: "Plot 42, Kabulonga Road, Lusaka",
                   pickup_time: "18:30",
                   payment_method: "airtel_money",
                   payment_phone: "0971234567",
                   notes: "Call at the gate"
                 },
                 cart
               )

      assert String.starts_with?(order.order_code, "PK-")
      assert String.starts_with?(order.payment_reference, "MM-")
      assert order.payment_method == "airtel_money"
      assert order.payment_phone == "+260 97 123 4567"
      assert order.payment_status == "awaiting_pin"
      assert order.status == "awaiting_payment"
      assert order.subtotal_cents == 35_000
      assert order.tax_cents == 2_975
      assert order.total_cents == 37_975
      assert [line_item] = order.items
      assert line_item.item_name == "Fig Galette"
      assert line_item.quantity == 2

      assert {:ok, paid_order} = Orders.confirm_mobile_money_payment(order)
      assert paid_order.payment_status == "paid"
      assert paid_order.status == "preparing"
    end

    test "rejects invalid Zambian mobile money numbers and missing delivery addresses", %{
      item: item
    } do
      cart = [%{item: item, quantity: 1}]

      assert {:error, changeset} =
               Orders.create_pickup_order(
                 %{
                   customer_name: "Mutale Banda",
                   customer_email: "mutale@example.com",
                   customer_phone: "0965550100",
                   fulfillment_type: "delivery",
                   delivery_address: "",
                   pickup_time: "19:00",
                   payment_method: "mtn_momo",
                   payment_phone: "12345"
                 },
                 cart
               )

      errors = errors_on(changeset)
      assert errors.delivery_address != []
      assert errors.payment_phone != []
    end

    test "detects Zambian mobile money providers from phone prefix" do
      assert Orders.detect_mobile_provider("0961234567") == "mtn_momo"
      assert Orders.detect_mobile_provider("+260 76 123 4567") == "mtn_momo"
      assert Orders.detect_mobile_provider("097 555 0142") == "airtel_money"
      assert Orders.detect_mobile_provider("260771234567") == "airtel_money"
      assert Orders.detect_mobile_provider("095 222 3344") == "zamtel_kwacha"
    end

    test "creates a cash order without requiring a mobile money number", %{item: item} do
      cart = [%{item: item, quantity: 1}]

      assert {:ok, order} =
               Orders.create_pickup_order(
                 %{
                   customer_name: "Bwalya Phiri",
                   customer_email: "bwalya@example.com",
                   customer_phone: "0975550199",
                   fulfillment_type: "pickup",
                   pickup_time: "18:30",
                   payment_method: "cash"
                 },
                 cart
               )

      assert order.payment_status == "pay_on_pickup"
      assert order.status == "received"
      assert is_nil(order.payment_reference)
    end

    test "returns error when cart is empty" do
      assert {:error, changeset} =
               Orders.create_pickup_order(
                 %{
                   customer_name: "Jordan Lee",
                   customer_email: "jordan@example.com",
                   customer_phone: "0975550144",
                   pickup_time: "18:30",
                   payment_method: "cash"
                 },
                 []
               )

      assert "Please add at least one dish to your order" in errors_on(changeset).base
    end
  end
end
