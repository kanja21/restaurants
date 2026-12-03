defmodule Restaurants.Media.SiteImage do
  @moduledoc """
  Schema representing an uploaded image displayed on the Melprichi Restaurant website
  (such as the homepage hero banner or photo gallery).
  """
  use Ecto.Schema
  import Ecto.Changeset

  @slots ~w(carousel hero gallery)

  schema "site_images" do
    field :title, :string
    field :caption, :string
    field :slot, :string, default: "carousel"
    field :image_path, :string

    timestamps(type: :utc_datetime)
  end

  def slots, do: @slots

  @doc false
  def changeset(site_image, attrs) do
    site_image
    |> cast(attrs, [:title, :caption, :slot, :image_path])
    |> validate_required([:title, :slot, :image_path])
    |> validate_inclusion(:slot, @slots)
    |> validate_length(:title, min: 2, max: 120)
    |> validate_length(:caption, max: 300)
  end
end
