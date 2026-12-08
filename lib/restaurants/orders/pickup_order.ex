defmodule Restaurants.Orders.PickupOrder do
  @moduledoc """
  Schema representing a takeaway pickup or delivery food order with Mobile Money or cash payment.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Restaurants.Customers.User
  alias Restaurants.Orders.PickupOrderItem

  @fulfillment_types ~w(pickup delivery)
  @payment_methods ~w(mtn_momo airtel_money zamtel_kwacha cash)
  @mobile_money_methods ~w(mtn_momo airtel_money zamtel_kwacha)

  @pickup_times [
    "As soon as possible (25–35 min)",
    "17:30",
    "18:00",
    "18:30",
    "19:00",
    "19:30",
    "20:00",
    "20:30"
  ]

  schema "pickup_orders" do
    field :order_code, :string
    field :customer_name, :string
    field :customer_email, :string
    field :customer_phone, :string
    field :fulfillment_type, :string, default: "pickup"
    field :delivery_address, :string
    field :pickup_time, :string, default: "As soon as possible (25–35 min)"
    field :notes, :string
    field :payment_method, :string, default: "mtn_momo"
    field :payment_phone, :string
    field :payment_status, :string, default: "awaiting_pin"
    field :payment_reference, :string
    field :subtotal_cents, :integer
    field :tax_cents, :integer
    field :total_cents, :integer
    field :status, :string, default: "received"
    field :ready_at, :utc_datetime
    field :client_notified_at, :utc_datetime
    field :ready_message, :string
    field :cancellation_reason, :string
    field :cancelled_at, :utc_datetime
    field :alert_dismissed_status, :string

    belongs_to :user, User
    has_many :items, PickupOrderItem

    timestamps(type: :utc_datetime)
  end

  def pickup_times, do: @pickup_times
  def fulfillment_types, do: @fulfillment_types
  def payment_methods, do: @payment_methods
  def mobile_money_methods, do: @mobile_money_methods

  @doc false
  def changeset(order, attrs) do
    order
    |> cast(attrs, [
      :customer_name,
      :customer_email,
      :customer_phone,
      :fulfillment_type,
      :delivery_address,
      :pickup_time,
      :notes,
      :payment_method,
      :payment_phone
    ])
    |> validate_required([
      :customer_name,
      :customer_email,
      :customer_phone,
      :fulfillment_type,
      :pickup_time,
      :payment_method
    ])
    |> validate_length(:customer_name, min: 2, max: 120)
    |> validate_format(:customer_email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:customer_phone, min: 7, max: 30)
    |> validate_inclusion(:fulfillment_type, @fulfillment_types)
    |> validate_inclusion(:pickup_time, @pickup_times)
    |> validate_inclusion(:payment_method, @payment_methods)
    |> validate_length(:notes, max: 400)
    |> validate_delivery_address()
    |> validate_mobile_money_phone()
    |> unique_constraint(:order_code)
  end

  defp validate_delivery_address(changeset) do
    if get_field(changeset, :fulfillment_type) == "delivery" do
      changeset
      |> validate_required([:delivery_address], message: "is required for delivery orders")
      |> validate_length(:delivery_address, min: 5, max: 240)
    else
      changeset
    end
  end

  defp validate_mobile_money_phone(changeset) do
    method = get_field(changeset, :payment_method)

    if method in @mobile_money_methods do
      changeset
      |> validate_required([:payment_phone],
        message: "enter your Zambian mobile money number"
      )
      |> validate_zambian_mobile(:payment_phone)
    else
      changeset
    end
  end

  defp validate_zambian_mobile(changeset, field) do
    validate_change(changeset, field, fn _, value ->
      digits = String.replace(value, ~r/[\s\-\(\)\+]/, "")

      valid? =
        Regex.match?(~r/^(260|0)?(95|96|97|75|76|77)\d{7}$/, digits)

      if valid? do
        []
      else
        [
          {field,
           "must be a valid Zambian mobile number (e.g. 097 123 4567, 096 123 4567, or +260 95 123 4567)"}
        ]
      end
    end)
  end
end
