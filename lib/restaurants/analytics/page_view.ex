defmodule Restaurants.Analytics.PageView do
  @moduledoc """
  Schema recording a single public website page view and anonymous visitor session ID.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "page_views" do
    field :path, :string
    field :visitor_id, :string

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc false
  def changeset(page_view, attrs) do
    page_view
    |> cast(attrs, [:path, :visitor_id])
    |> validate_required([:path, :visitor_id])
    |> validate_length(:path, max: 255)
    |> validate_length(:visitor_id, max: 120)
  end
end
