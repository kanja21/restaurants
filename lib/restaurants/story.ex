defmodule Restaurants.Story do
  @moduledoc """
  Context for reading and updating Melprichi Restaurant's configurable "Our Story" page.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Repo
  alias Restaurants.Story.StoryProfile

  @default_attrs %{
    eyebrow: "Our Story",
    headline: "Fire, warmth, and the quiet pleasure of a shared table.",
    story_body: """
    Melprichi Restaurant was born from a simple conviction: great ingredients need little more than glowing wood coals, fresh local harvests, and warm hospitality.

    Every day our kitchen lights the hearth, bakes fresh bread, and prepares seasonal dishes designed to bring family, friends, and neighbors together over unforgettable meals.
    """,
    founder_quote:
      "Every plate that leaves our kitchen carries the warmth of home and the pride of our craft.",
    founder_name: "Melprichi Restaurant Kitchen",
    address: "Melprichi Restaurant\nLusaka, Zambia",
    phone: "+260 97 555 0194",
    email: "hello@melprichi.com",
    opening_hours: """
    Tue – Thu: 5:00 PM – 10:00 PM
    Fri – Sat: 5:00 PM – 11:00 PM
    Sunday: 4:30 PM – 9:30 PM
    Monday: Closed
    """,
    primary_image_path: "/images/chef-hearth.jpg",
    secondary_image_path: "/images/dish-pasta.jpg"
  }

  @doc """
  Returns the saved `%StoryProfile{}` or a default struct with Melprichi Restaurant defaults.
  """
  def get_story do
    case Repo.one(from s in StoryProfile, order_by: [asc: s.id], limit: 1) do
      %StoryProfile{} = story ->
        story

      nil ->
        struct(StoryProfile, @default_attrs)
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for editing the story profile.
  """
  def change_story(%StoryProfile{} = story, attrs \\ %{}) do
    StoryProfile.changeset(story, attrs)
  end

  @doc """
  Creates or updates Melprichi Restaurant's story profile.
  """
  def save_story(attrs) when is_map(attrs) do
    case Repo.one(from s in StoryProfile, order_by: [asc: s.id], limit: 1) do
      %StoryProfile{} = existing ->
        existing
        |> StoryProfile.changeset(attrs)
        |> Repo.update()

      nil ->
        %StoryProfile{
          primary_image_path: @default_attrs.primary_image_path,
          secondary_image_path: @default_attrs.secondary_image_path
        }
        |> StoryProfile.changeset(attrs)
        |> Repo.insert()
    end
  end

  @doc """
  Splits multiline text into clean non-empty paragraphs for editorial rendering.
  """
  def paragraphs(nil), do: []

  def paragraphs(text) when is_binary(text) do
    text
    |> String.split(~r/\r?\n\s*\r?\n/, trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  @doc """
  Splits multiline text into individual non-empty lines (used for address & hours).
  """
  def lines(nil), do: []

  def lines(text) when is_binary(text) do
    text
    |> String.split(~r/\r?\n/, trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end
end
