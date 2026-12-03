defmodule Restaurants.Story.StoryProfile do
  @moduledoc """
  Schema storing the customizable "Our Story" narrative, founder quote,
  opening hours, contact details, and story photos for Melprichi Restaurant.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "story_profiles" do
    field :eyebrow, :string
    field :headline, :string
    field :story_body, :string
    field :founder_quote, :string
    field :founder_name, :string
    field :address, :string
    field :phone, :string
    field :email, :string
    field :opening_hours, :string
    field :primary_image_path, :string
    field :secondary_image_path, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(story, attrs) do
    story
    |> cast(attrs, [
      :eyebrow,
      :headline,
      :story_body,
      :founder_quote,
      :founder_name,
      :address,
      :phone,
      :email,
      :opening_hours,
      :primary_image_path,
      :secondary_image_path
    ])
    |> validate_required([:eyebrow, :headline, :story_body, :address, :opening_hours])
    |> validate_length(:eyebrow, min: 2, max: 80)
    |> validate_length(:headline, min: 3, max: 200)
    |> validate_length(:story_body, min: 10, max: 5000)
    |> validate_length(:founder_quote, max: 600)
    |> validate_length(:founder_name, max: 120)
  end
end
