defmodule Restaurants.Site do
  @moduledoc """
  Context for reading and updating configurable site-wide settings such as the website footer.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Repo
  alias Restaurants.Site.FooterSetting

  @default_footer_attrs %{
    brand_name: "Melprichi Restaurant",
    tagline:
      "Seasonal Mediterranean cooking anchored by a live white-oak hearth, small-farm produce, and warm hospitality.",
    hours_title: "Hours",
    opening_hours: """
    Tue – Thu: 5:00 PM – 10:00 PM
    Fri – Sat: 5:00 PM – 11:00 PM
    Sunday Supper: 4:30 PM – 9:30 PM
    Monday: Resting the Hearth
    """,
    visit_title: "Visit Us",
    address: "Melprichi Restaurant\nLusaka, Zambia",
    phone: "+260 97 555 0194",
    email: "hello@melprichi.com",
    explore_title: "Explore",
    show_explore_links: true,
    instagram_url: nil,
    facebook_url: nil,
    whatsapp_url: nil,
    copyright_text: "Melprichi Restaurant. All rights reserved.",
    bottom_note: "Crafted over live white oak · Melprichi Hospitality"
  }

  @doc """
  Returns the saved `%FooterSetting{}` or a default struct when none has been customized yet.
  """
  def get_footer_settings do
    case Repo.one(from f in FooterSetting, order_by: [asc: f.id], limit: 1) do
      %FooterSetting{} = footer ->
        footer

      nil ->
        struct(FooterSetting, @default_footer_attrs)
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for editing footer settings.
  """
  def change_footer_settings(%FooterSetting{} = footer, attrs \\ %{}) do
    FooterSetting.changeset(footer, attrs)
  end

  @doc """
  Creates or updates the website's footer settings.
  """
  def save_footer_settings(attrs) when is_map(attrs) do
    case Repo.one(from f in FooterSetting, order_by: [asc: f.id], limit: 1) do
      %FooterSetting{} = existing ->
        existing
        |> FooterSetting.changeset(attrs)
        |> Repo.update()

      nil ->
        %FooterSetting{}
        |> FooterSetting.changeset(attrs)
        |> Repo.insert()
    end
  end

  @doc """
  Resets the saved footer settings back to the default Melprichi Restaurant values.
  """
  def reset_footer_settings do
    save_footer_settings(@default_footer_attrs)
  end

  @doc """
  Parses multiline opening hours into structured `%{label: ..., value: ...}` entries.
  Lines formatted as `"Day: Hours"` split on the first colon; plain lines keep `value: nil`.
  """
  def parse_hours(nil), do: []

  def parse_hours(text) when is_binary(text) do
    text
    |> String.split(~r/\r?\n/, trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.map(fn line ->
      case String.split(line, ":", parts: 2) do
        [label, value] ->
          %{label: String.trim(label), value: String.trim(value)}

        [label] ->
          %{label: label, value: nil}
      end
    end)
  end

  @doc """
  Splits multiline text into trimmed non-empty lines for rendering address blocks.
  """
  def address_lines(nil), do: []

  def address_lines(text) when is_binary(text) do
    text
    |> String.split(~r/\r?\n/, trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  @doc """
  Returns true when a string value is non-nil and non-blank.
  """
  def present?(value) when is_binary(value), do: String.trim(value) != ""
  def present?(_), do: false
end
