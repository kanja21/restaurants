defmodule Restaurants.Analytics do
  @moduledoc """
  Tracks website page views and unique visitor counts for Melprichi Restaurant
  with real-time PubSub broadcasts to the Kitchen & Admin dashboard.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Analytics.PageView
  alias Restaurants.Repo

  @topic "analytics:views"

  def subscribe do
    Phoenix.PubSub.subscribe(Restaurants.PubSub, @topic)
  end

  @doc """
  Records a public page view and broadcasts updated visitor stats to subscribers.
  """
  def record_page_view(path, visitor_id) when is_binary(path) and is_binary(visitor_id) do
    clean_path = normalize_path(path)

    case %PageView{}
         |> PageView.changeset(%{path: clean_path, visitor_id: visitor_id})
         |> Repo.insert() do
      {:ok, view} ->
        stats = visitor_stats()
        Phoenix.PubSub.broadcast(Restaurants.PubSub, @topic, {:page_view_recorded, stats})
        {:ok, view}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Computes total views, unique people (visitors), today's views/visitors, and per-page breakdown.
  """
  def visitor_stats do
    today_start = DateTime.new!(Date.utc_today(), ~T[00:00:00], "Etc/UTC")

    total_views = Repo.aggregate(PageView, :count, :id)

    unique_visitors =
      PageView
      |> select([p], count(p.visitor_id, :distinct))
      |> Repo.one() || 0

    today_views =
      PageView
      |> where([p], p.inserted_at >= ^today_start)
      |> Repo.aggregate(:count, :id)

    today_visitors =
      PageView
      |> where([p], p.inserted_at >= ^today_start)
      |> select([p], count(p.visitor_id, :distinct))
      |> Repo.one() || 0

    by_page =
      PageView
      |> group_by([p], p.path)
      |> select([p], %{path: p.path, views: count(p.id), visitors: count(p.visitor_id, :distinct)})
      |> order_by([p], desc: count(p.id))
      |> limit(6)
      |> Repo.all()
      |> Enum.map(fn row -> Map.put(row, :label, page_label(row.path)) end)

    %{
      total_views: total_views,
      unique_visitors: unique_visitors,
      today_views: today_views,
      today_visitors: today_visitors,
      by_page: by_page
    }
  end

  def page_label("/"), do: "Home"
  def page_label("/menu"), do: "Menu & Order"
  def page_label("/reservations"), do: "Reservations"
  def page_label("/about"), do: "Our Story"
  def page_label("/track"), do: "Track Order"
  def page_label("/track/" <> _), do: "Track Order"
  def page_label(other), do: other

  defp normalize_path(path) do
    case URI.parse(path).path do
      nil -> "/"
      "" -> "/"
      "/track/" <> _ -> "/track"
      clean -> clean
    end
  end
end
