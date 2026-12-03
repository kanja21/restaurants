defmodule Restaurants.Notifier do
  @moduledoc """
  Handles sending real-time customer notifications (email via Swoosh and formatted
  mobile/WhatsApp alerts) when food orders are ready at Melprichi Restaurant.
  """
  import Swoosh.Email

  alias Restaurants.Mailer
  alias Restaurants.Menu
  alias Restaurants.Orders.PickupOrder

  @from_email {"Melprichi Restaurant", "kitchen@melprichi.com"}

  @doc """
  Builds the default ready notification text for a customer's food order.
  """
  def default_ready_message(%PickupOrder{fulfillment_type: "delivery"} = order) do
    "Hello #{order.customer_name}, your Melprichi Restaurant order #{order.order_code} is freshly prepared and ready for delivery to #{order.delivery_address || "your address"}!"
  end

  def default_ready_message(%PickupOrder{} = order) do
    "Hello #{order.customer_name}, your Melprichi Restaurant order #{order.order_code} is hot and READY for pickup at our counter!"
  end

  @doc """
  Sends an "Order Ready" email notification to the customer via Swoosh.
  """
  def deliver_order_ready(%PickupOrder{} = order) do
    message = order.ready_message || default_ready_message(order)

    items_text =
      order.items
      |> Enum.map_join("\n", fn item ->
        "  - #{item.quantity}x #{item.item_name} (#{Menu.format_currency(item.unit_price_cents * item.quantity)})"
      end)

    body = """
    #{message}

    Order Code: #{order.order_code}
    Total: #{Menu.format_currency(order.total_cents)}
    Payment Status: #{String.upcase(order.payment_status)}

    Items:
    #{items_text}

    Thank you for dining with Melprichi Restaurant!
    """

    email =
      new()
      |> to({order.customer_name, order.customer_email})
      |> from(@from_email)
      |> subject("Your Melprichi Restaurant Order #{order.order_code} is Ready!")
      |> text_body(body)

    Mailer.deliver(email)
  end

  @doc """
  Sends an "Order Cancelled" email notification to the customer with the kitchen's reason.
  """
  def deliver_order_cancelled(%PickupOrder{} = order) do
    reason = order.cancellation_reason || "Unable to fulfill the order at this time."

    body = """
    Hello #{order.customer_name},

    We are sorry to inform you that your Melprichi Restaurant order #{order.order_code} has been cancelled.

    Reason: #{reason}

    If you already paid via Mobile Money, our team will process your refund promptly or reach out on #{order.payment_phone || order.customer_phone}.

    For assistance, please contact us at hello@melprichi.com.

    — Melprichi Restaurant
    """

    email =
      new()
      |> to({order.customer_name, order.customer_email})
      |> from(@from_email)
      |> subject("Your Melprichi Restaurant Order #{order.order_code} Has Been Cancelled")
      |> text_body(body)

    Mailer.deliver(email)
  end

  @doc """
  Builds a pre-filled WhatsApp click-to-chat URL for notifying the client on their Zambian mobile number.
  """
  def whatsapp_ready_url(%PickupOrder{} = order) do
    phone = order.payment_phone || order.customer_phone || ""
    digits = normalize_zambian_wa_digits(phone)

    text =
      if order.status == "cancelled" do
        reason = order.cancellation_reason || "Unable to fulfill your order at this time."

        "Hello #{order.customer_name}, we are sorry to inform you that your Melprichi Restaurant order #{order.order_code} was cancelled. Reason: #{reason}"
      else
        order.ready_message || default_ready_message(order)
      end

    "https://wa.me/#{digits}?text=#{URI.encode_www_form(text)}"
  end

  defp normalize_zambian_wa_digits(phone) do
    digits = String.replace(phone, ~r/\D/, "")

    cond do
      String.starts_with?(digits, "260") ->
        digits

      String.starts_with?(digits, "0") and String.length(digits) == 10 ->
        "260" <> String.slice(digits, 1, 9)

      String.length(digits) == 9 ->
        "260" <> digits

      true ->
        digits
    end
  end
end
