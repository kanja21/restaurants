defmodule Restaurants.AnalyticsTest do
  use Restaurants.DataCase, async: true

  alias Restaurants.Analytics

  describe "page views and visitor stats" do
    test "counts unique visitors, total views, today's traffic, and per-page breakdown" do
      {:ok, _} = Analytics.record_page_view("/", "visitor-a")
      {:ok, _} = Analytics.record_page_view("/menu", "visitor-a")
      {:ok, _} = Analytics.record_page_view("/", "visitor-b")
      {:ok, _} = Analytics.record_page_view("/track/PK-9999", "visitor-b")

      stats = Analytics.visitor_stats()

      assert stats.total_views == 4
      assert stats.unique_visitors == 2
      assert stats.today_views == 4
      assert stats.today_visitors == 2

      home_row = Enum.find(stats.by_page, &(&1.path == "/"))
      assert home_row.views == 2
      assert home_row.visitors == 2
      assert home_row.label == "Home"

      track_row = Enum.find(stats.by_page, &(&1.path == "/track"))
      assert track_row.views == 1
    end
  end
end
