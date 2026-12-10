defmodule Restaurants.Site do
  @moduledoc """
  Context for reading and updating configurable site-wide settings such as the website footer.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Repo
  alias Restaurants.Site.FooterSetting

  @default_logo_path "/images/default-logo.jpg"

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
    bottom_note: "Crafted over live white oak · Melprichi Hospitality",
    logo_path: nil
  }

  @doc """
  Returns the saved `%FooterSetting{}` (without loading binary logo bytes)
  or a default struct when none has been customized yet.
  """
  def get_footer_settings do
    query =
      from f in FooterSetting,
        order_by: [asc: f.id],
        limit: 1,
        select: %FooterSetting{
          id: f.id,
          brand_name: f.brand_name,
          tagline: f.tagline,
          hours_title: f.hours_title,
          opening_hours: f.opening_hours,
          visit_title: f.visit_title,
          address: f.address,
          phone: f.phone,
          email: f.email,
          explore_title: f.explore_title,
          show_explore_links: f.show_explore_links,
          instagram_url: f.instagram_url,
          facebook_url: f.facebook_url,
          whatsapp_url: f.whatsapp_url,
          copyright_text: f.copyright_text,
          bottom_note: f.bottom_note,
          logo_path: f.logo_path,
          inserted_at: f.inserted_at,
          updated_at: f.updated_at
        }

    case Repo.one(query) do
      %FooterSetting{} = footer ->
        footer

      nil ->
        struct(FooterSetting, @default_footer_attrs)
    end
  end

  @doc """
  Returns `{binary, content_type}` for the currently uploaded site logo, or `nil`.
  """
  def get_site_logo do
    query =
      from f in FooterSetting,
        where: not is_nil(f.logo_data),
        order_by: [asc: f.id],
        limit: 1,
        select: {f.logo_data, f.logo_content_type}

    Repo.one(query)
  end

  @doc """
  Saves an uploaded logo image binary into PostgreSQL and updates the cache-busted `logo_path`.
  """
  def save_logo(binary, client_name) when is_binary(binary) and is_binary(client_name) do
    content_type = content_type_for_filename(client_name)
    logo_path = "/site/logo?v=#{System.system_time(:millisecond)}"

    record =
      case Repo.one(from f in FooterSetting, order_by: [asc: f.id], limit: 1) do
        %FooterSetting{} = existing ->
          existing

        nil ->
          %FooterSetting{}
          |> FooterSetting.changeset(@default_footer_attrs)
          |> Repo.insert!()
      end

    record
    |> Ecto.Changeset.change(
      logo_data: binary,
      logo_content_type: content_type,
      logo_path: logo_path
    )
    |> Repo.update()
    |> case do
      {:ok, updated} -> {:ok, %{updated | logo_data: nil}}
      error -> error
    end
  end

  @doc """
  Removes the uploaded site logo so the layout falls back to the default brand emblem.
  """
  def remove_logo do
    case Repo.one(from f in FooterSetting, order_by: [asc: f.id], limit: 1) do
      %FooterSetting{} = existing ->
        existing
        |> Ecto.Changeset.change(logo_data: nil, logo_content_type: nil, logo_path: nil)
        |> Repo.update()
        |> case do
          {:ok, updated} -> {:ok, %{updated | logo_data: nil}}
          error -> error
        end

      nil ->
        {:ok, get_footer_settings()}
    end
  end

  defp content_type_for_filename(filename) do
    case filename |> Path.extname() |> String.downcase() do
      ".png" -> "image/png"
      ".webp" -> "image/webp"
      ".gif" -> "image/gif"
      ".avif" -> "image/avif"
      _ -> "image/jpeg"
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
        |> strip_logo_binary()

      nil ->
        %FooterSetting{}
        |> FooterSetting.changeset(attrs)
        |> Repo.insert()
        |> strip_logo_binary()
    end
  end

  defp strip_logo_binary({:ok, %FooterSetting{} = footer}), do: {:ok, %{footer | logo_data: nil}}
  defp strip_logo_binary(other), do: other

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

  @doc """
  Returns the static path to the built-in default Melprichi Restaurant logo.
  """
  def default_logo_path, do: @default_logo_path

  @doc """
  Returns the active logo path: the owner's uploaded custom logo if set,
  otherwise the default Melprichi Restaurant logo.
  """
  def effective_logo_path(%{logo_path: logo_path}) do
    if present?(logo_path), do: logo_path, else: @default_logo_path
  end

  def effective_logo_path(_), do: @default_logo_path

  @doc """
  Returns true when the owner has uploaded a custom logo overriding the default.
  """
  def custom_logo?(%{logo_path: logo_path}) do
    present?(logo_path) and logo_path != @default_logo_path
  end

  def custom_logo?(_), do: false
end
