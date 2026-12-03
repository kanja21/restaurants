defmodule Restaurants.Menu do
  @moduledoc """
  The Menu context for querying and managing Melprichi Restaurant's dishes and drinks.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Menu.MenuItem
  alias Restaurants.Repo

  @category_meta [
    %{key: "all", label: "All Dishes", eyebrow: "Full Selection"},
    %{key: "starters", label: "Small Plates", eyebrow: "To Begin"},
    %{key: "wood_fired", label: "Wood-Fired Hearth", eyebrow: "Over Live Oak"},
    %{key: "mains", label: "Seasonal Mains", eyebrow: "From the Kitchen"},
    %{key: "desserts", label: "Sweets", eyebrow: "Final Notes"},
    %{key: "drinks", label: "Cellar & Elixirs", eyebrow: "Craft Pours"}
  ]

  @dietary_options [
    %{key: "signature", label: "Chef's Signature"},
    %{key: "vegetarian", label: "Vegetarian"},
    %{key: "gluten-free", label: "Gluten-Free"},
    %{key: "spicy", label: "Spiced"}
  ]

  def category_meta, do: @category_meta
  def dietary_options, do: @dietary_options

  def category_label(key) do
    case Enum.find(@category_meta, &(&1.key == key)) do
      %{label: label} -> label
      nil -> String.capitalize(to_string(key))
    end
  end

  @doc """
  Lists available menu items with optional filtering by category, dietary tag, and search query.
  """
  def list_menu_items(opts \\ []) do
    category = Keyword.get(opts, :category, "all")
    dietary = Keyword.get(opts, :dietary, nil)
    search = Keyword.get(opts, :search, "") |> to_string() |> String.trim()

    MenuItem
    |> where([m], m.available == true)
    |> maybe_filter_category(category)
    |> maybe_filter_dietary(dietary)
    |> maybe_filter_search(search)
    |> order_by([m], asc: m.sort_order, asc: m.id)
    |> Repo.all()
  end

  defp maybe_filter_category(query, nil), do: query
  defp maybe_filter_category(query, ""), do: query
  defp maybe_filter_category(query, "all"), do: query

  defp maybe_filter_category(query, category) do
    where(query, [m], m.category == ^category)
  end

  defp maybe_filter_dietary(query, nil), do: query
  defp maybe_filter_dietary(query, ""), do: query

  defp maybe_filter_dietary(query, tag) do
    where(query, [m], ^tag in m.dietary_tags)
  end

  defp maybe_filter_search(query, ""), do: query

  defp maybe_filter_search(query, search) do
    pattern = "%#{search}%"
    where(query, [m], ilike(m.name, ^pattern) or ilike(m.description, ^pattern))
  end

  @doc """
  Returns featured dishes for the homepage showcase.
  """
  def list_featured_items(limit \\ 6) do
    MenuItem
    |> where([m], m.available == true and m.featured == true)
    |> order_by([m], asc: m.sort_order, asc: m.id)
    |> limit(^limit)
    |> Repo.all()
  end

  @doc """
  Gets a single menu item by ID.
  """
  def get_menu_item!(id), do: Repo.get!(MenuItem, id)

  @doc """
  Gets a single menu item by ID, returning nil if not found.
  """
  def get_menu_item(id), do: Repo.get(MenuItem, id)

  @doc """
  Lists all menu items (including unavailable ones) for the Kitchen / Admin dashboard.
  """
  def list_all_menu_items do
    MenuItem
    |> order_by([m], asc: m.sort_order, desc: m.inserted_at)
    |> Repo.all()
  end

  @doc """
  Returns a changeset for creating or editing a menu item.
  """
  def change_menu_item(%MenuItem{} = menu_item, attrs \\ %{}) do
    MenuItem.changeset(menu_item, attrs)
  end

  @doc """
  Creates a menu item. Auto-generates a URL-safe slug if omitted.
  """
  def create_menu_item(attrs \\ %{}) do
    attrs = maybe_put_slug(attrs)

    %MenuItem{}
    |> MenuItem.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an existing menu item.
  """
  def update_menu_item(%MenuItem{} = menu_item, attrs) do
    menu_item
    |> MenuItem.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Updates the photo path of a menu item.
  """
  def update_menu_item_image(%MenuItem{} = menu_item, image_path) when is_binary(image_path) do
    menu_item
    |> Ecto.Changeset.change(image_path: image_path)
    |> Repo.update()
  end

  @doc """
  Updates the price (in ngwee) of a menu item.
  """
  def update_menu_item_price(%MenuItem{} = menu_item, price_cents) when is_integer(price_cents) do
    menu_item
    |> MenuItem.changeset(%{price_cents: price_cents})
    |> Repo.update()
  end

  @doc """
  Deletes a menu item.
  """
  def delete_menu_item(%MenuItem{} = menu_item) do
    Repo.delete(menu_item)
  end

  @doc """
  Formats ngwee as a plain numeric Kwacha string suitable for HTML number inputs (e.g. 48500 -> "485", 18550 -> "185.50").
  """
  def price_input_value(ngwee) when is_integer(ngwee) do
    kwacha = div(ngwee, 100)
    remainder = rem(ngwee, 100)

    if remainder == 0 do
      Integer.to_string(kwacha)
    else
      "#{kwacha}.#{String.pad_leading(Integer.to_string(remainder), 2, "0")}"
    end
  end

  @doc """
  Toggles availability of a menu item.
  """
  def toggle_available(%MenuItem{} = menu_item) do
    menu_item
    |> Ecto.Changeset.change(available: !menu_item.available)
    |> Repo.update()
  end

  @doc """
  Toggles featured status of a menu item.
  """
  def toggle_featured(%MenuItem{} = menu_item) do
    menu_item
    |> Ecto.Changeset.change(featured: !menu_item.featured)
    |> Repo.update()
  end

  defp maybe_put_slug(attrs) do
    slug = Map.get(attrs, :slug) || Map.get(attrs, "slug")
    name = Map.get(attrs, :name) || Map.get(attrs, "name")

    if (is_nil(slug) or slug == "") and is_binary(name) and name != "" do
      base =
        name
        |> String.downcase()
        |> String.replace(~r/[^a-z0-9]+/, "-")
        |> String.trim("-")

      generated = "#{base}-#{:rand.uniform(9999)}"

      if Map.has_key?(attrs, "name"),
        do: Map.put(attrs, "slug", generated),
        else: Map.put(attrs, :slug, generated)
    else
      attrs
    end
  end

  @doc """
  Upserts a menu item by slug (used for idempotent seeding).
  """
  def upsert_menu_item!(attrs) do
    %MenuItem{}
    |> MenuItem.changeset(attrs)
    |> Repo.insert!(
      on_conflict:
        {:replace,
         [
           :name,
           :category,
           :description,
           :price_cents,
           :dietary_tags,
           :image_path,
           :featured,
           :available,
           :prep_time_minutes,
           :sort_order,
           :updated_at
         ]},
      conflict_target: :slug
    )
  end

  @doc """
  Formats ngwee (cents) into a clean Zambian Kwacha string (e.g. 24000 -> "ZMW 240", 18550 -> "ZMW 185.50").
  """
  def format_price(ngwee) when is_integer(ngwee) do
    kwacha = div(ngwee, 100) |> format_thousands()
    remainder = rem(ngwee, 100)

    if remainder == 0 do
      "ZMW #{kwacha}"
    else
      "ZMW #{kwacha}.#{String.pad_leading(Integer.to_string(remainder), 2, "0")}"
    end
  end

  @doc """
  Always formats ngwee with two decimal places for receipts and totals (e.g. 24000 -> "ZMW 240.00").
  """
  def format_currency(ngwee) when is_integer(ngwee) do
    kwacha = div(ngwee, 100) |> format_thousands()
    remainder = rem(ngwee, 100)
    "ZMW #{kwacha}.#{String.pad_leading(Integer.to_string(remainder), 2, "0")}"
  end

  defp format_thousands(number) do
    number
    |> Integer.to_string()
    |> String.reverse()
    |> String.graphemes()
    |> Enum.chunk_every(3)
    |> Enum.map(&Enum.join/1)
    |> Enum.join(",")
    |> String.reverse()
  end
end
