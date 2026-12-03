defmodule Restaurants.Menu.MenuItem do
  @moduledoc """
  Schema representing a dish or beverage on the Melprichi Restaurant menu.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @categories ~w(starters wood_fired mains desserts drinks)

  schema "menu_items" do
    field :name, :string
    field :slug, :string
    field :category, :string
    field :description, :string
    field :price_cents, :integer
    field :dietary_tags, {:array, :string}, default: []
    field :image_path, :string
    field :featured, :boolean, default: false
    field :available, :boolean, default: true
    field :prep_time_minutes, :integer, default: 15
    field :sort_order, :integer, default: 0

    timestamps(type: :utc_datetime)
  end

  def categories, do: @categories

  @doc false
  def changeset(menu_item, attrs) do
    menu_item
    |> cast(attrs, [
      :name,
      :slug,
      :category,
      :description,
      :price_cents,
      :dietary_tags,
      :image_path,
      :featured,
      :available,
      :prep_time_minutes,
      :sort_order
    ])
    |> validate_required([:name, :slug, :category, :description, :price_cents])
    |> validate_inclusion(:category, @categories)
    |> validate_number(:price_cents, greater_than: 0)
    |> validate_number(:prep_time_minutes, greater_than: 0)
    |> unique_constraint(:slug)
  end
end
