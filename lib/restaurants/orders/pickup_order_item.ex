defmodule Restaurants.Orders.PickupOrderItem do
  @moduledoc """
  Schema representing an individual line item within a pickup order.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Restaurants.Menu.MenuItem
  alias Restaurants.Orders.PickupOrder

  schema "pickup_order_items" do
    field :item_name, :string
    field :unit_price_cents, :integer
    field :quantity, :integer

    belongs_to :pickup_order, PickupOrder
    belongs_to :menu_item, MenuItem

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(order_item, attrs) do
    order_item
    |> cast(attrs, [:item_name, :unit_price_cents, :quantity, :menu_item_id])
    |> validate_required([:item_name, :unit_price_cents, :quantity])
    |> validate_number(:unit_price_cents, greater_than: 0)
    |> validate_number(:quantity, greater_than: 0)
  end
end
