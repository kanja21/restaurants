defmodule Restaurants.Site.FooterSetting do
  @moduledoc """
  Schema storing Melprichi Restaurant's configurable website footer settings.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "footer_settings" do
    field :brand_name, :string
    field :tagline, :string
    field :hours_title, :string
    field :opening_hours, :string
    field :visit_title, :string
    field :address, :string
    field :phone, :string
    field :email, :string
    field :explore_title, :string
    field :show_explore_links, :boolean, default: true
    field :instagram_url, :string
    field :facebook_url, :string
    field :whatsapp_url, :string
    field :copyright_text, :string
    field :bottom_note, :string
    field :logo_path, :string
    field :logo_data, :binary
    field :logo_content_type, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(footer_setting, attrs) do
    footer_setting
    |> cast(attrs, [
      :brand_name,
      :tagline,
      :hours_title,
      :opening_hours,
      :visit_title,
      :address,
      :phone,
      :email,
      :explore_title,
      :show_explore_links,
      :instagram_url,
      :facebook_url,
      :whatsapp_url,
      :copyright_text,
      :bottom_note
    ])
    |> validate_required([
      :brand_name,
      :tagline,
      :hours_title,
      :opening_hours,
      :visit_title,
      :address,
      :explore_title,
      :copyright_text
    ])
    |> validate_length(:brand_name, min: 2, max: 120)
    |> validate_length(:tagline, min: 5, max: 400)
    |> validate_length(:hours_title, min: 2, max: 60)
    |> validate_length(:opening_hours, min: 3, max: 600)
    |> validate_length(:visit_title, min: 2, max: 60)
    |> validate_length(:address, min: 3, max: 300)
    |> validate_length(:phone, max: 60)
    |> validate_length(:email, max: 160)
    |> validate_length(:explore_title, min: 2, max: 60)
    |> validate_length(:copyright_text, min: 2, max: 200)
    |> validate_length(:bottom_note, max: 200)
    |> validate_http_url(:instagram_url)
    |> validate_http_url(:facebook_url)
    |> validate_http_url(:whatsapp_url)
  end

  defp validate_http_url(changeset, field) do
    validate_change(changeset, field, fn _, value ->
      trimmed = String.trim(value)

      if trimmed == "" or Regex.match?(~r/^https?:\/\/\S+$/i, trimmed) do
        []
      else
        [{field, "must start with https:// or http://"}]
      end
    end)
  end
end
