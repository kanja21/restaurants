defmodule Restaurants.MenuTest do
  use Restaurants.DataCase, async: true

  alias Restaurants.Menu

  describe "menu items" do
    setup do
      {:ok, bass} =
        Menu.create_menu_item(%{
          name: "Cedar-Planked Sea Bass",
          slug: "cedar-sea-bass",
          category: "wood_fired",
          description: "Whole-roasted sea bass over white oak embers.",
          price_cents: 3800,
          dietary_tags: ["signature", "gluten-free"],
          featured: true,
          sort_order: 1
        })

      {:ok, pasta} =
        Menu.create_menu_item(%{
          name: "Saffron Tagliatelle",
          slug: "saffron-tagliatelle",
          category: "mains",
          description: "Hand-rolled egg pasta with roasted wild mushrooms.",
          price_cents: 2850,
          dietary_tags: ["vegetarian"],
          featured: false,
          sort_order: 2
        })

      %{bass: bass, pasta: pasta}
    end

    test "lists and filters by category, dietary tag, and search", %{bass: bass, pasta: pasta} do
      assert length(Menu.list_menu_items()) == 2
      assert [%{id: id}] = Menu.list_menu_items(category: "wood_fired")
      assert id == bass.id

      assert [%{id: veg_id}] = Menu.list_menu_items(dietary: "vegetarian")
      assert veg_id == pasta.id

      assert [%{id: search_id}] = Menu.list_menu_items(search: "saffron")
      assert search_id == pasta.id
    end

    test "lists only featured items", %{bass: bass} do
      assert [%{id: id}] = Menu.list_featured_items()
      assert id == bass.id
    end

    test "formats prices cleanly in Zambian Kwacha" do
      assert Menu.format_price(38_000) == "ZMW 380"
      assert Menu.format_price(28_550) == "ZMW 285.50"
      assert Menu.format_price(125_000) == "ZMW 1,250"
      assert Menu.format_currency(38_000) == "ZMW 380.00"
      assert Menu.format_currency(125_000) == "ZMW 1,250.00"
    end
  end
end
