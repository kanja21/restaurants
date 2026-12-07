# Script for populating the database with Melprichi Restaurant's curated seasonal menu.
#
#     mix run priv/repo/seeds.exs
#
alias Restaurants.Accounts
alias Restaurants.Menu

owner =
  Accounts.ensure_owner_account!(%{
    name: "Melprichi Owner",
    username: "admin",
    email: "admin@melprichi.com",
    password: "melprichi2026"
  })

IO.puts("Owner login ready: #{owner.username} (#{owner.email})")

menu_items = [
  # Starters / Small Plates
  %{
    name: "Wood-Fired Sourdough & Whipped Ricotta",
    slug: "wood-fired-sourdough-whipped-ricotta",
    category: "starters",
    description:
      "Naturally leavened hearth bread brushed with Koroneiki olive oil, served with lemon-thyme ricotta, wildflower honey, and flaky sea salt.",
    price_cents: 16500,
    dietary_tags: ["vegetarian", "signature"],
    image_path: "/images/chef-hearth.jpg",
    featured: false,
    prep_time_minutes: 10,
    sort_order: 1
  },
  %{
    name: "Charred Spanish Octopus",
    slug: "charred-spanish-octopus",
    category: "starters",
    description:
      "Oak-grilled tentacle over smoked chickpea puree, pickled fennel, crispy capers, and Calabrian chili oil.",
    price_cents: 26500,
    dietary_tags: ["gluten-free", "spicy"],
    image_path: "/images/dish-woodfired.jpg",
    featured: true,
    prep_time_minutes: 15,
    sort_order: 2
  },
  %{
    name: "Heirloom Burrata & Roasted Figs",
    slug: "heirloom-burrata-roasted-figs",
    category: "starters",
    description:
      "Creamy Pugliese burrata with blistered black mission figs, toasted pistachios, aged balsamic reduction, and basil oil.",
    price_cents: 22000,
    dietary_tags: ["vegetarian", "gluten-free"],
    image_path: "/images/dish-dessert.jpg",
    featured: false,
    prep_time_minutes: 10,
    sort_order: 3
  },
  %{
    name: "Smoked Eggplant Baba Ganoush",
    slug: "smoked-eggplant-baba-ganoush",
    category: "starters",
    description:
      "Whole hearth-charred eggplant folded with tahini, pomegranate jewels, za'atar, and warm sesame flatbread.",
    price_cents: 17500,
    dietary_tags: ["vegetarian"],
    image_path: "/images/chef-hearth.jpg",
    featured: false,
    prep_time_minutes: 10,
    sort_order: 4
  },

  # Wood-Fired Hearth
  %{
    name: "Cedar-Planked Mediterranean Sea Bass",
    slug: "cedar-planked-mediterranean-sea-bass",
    category: "wood_fired",
    description:
      "Whole-roasted branzino finished over glowing white oak embers with blistered heirloom tomatoes, charred lemon, and oregano-caper salsa verde.",
    price_cents: 48500,
    dietary_tags: ["signature", "gluten-free"],
    image_path: "/images/dish-woodfired.jpg",
    featured: true,
    prep_time_minutes: 25,
    sort_order: 5
  },
  %{
    name: "Hearth-Roasted Half Heritage Chicken",
    slug: "hearth-roasted-heritage-chicken",
    category: "wood_fired",
    description:
      "Brined 24 hours in preserved lemon and rosemary, roasted crisp in cast iron with schmaltz-glazed fingerling potatoes and salsa rossa.",
    price_cents: 39000,
    dietary_tags: ["gluten-free"],
    image_path: "/images/chef-hearth.jpg",
    featured: true,
    prep_time_minutes: 25,
    sort_order: 6
  },
  %{
    name: "Dry-Aged Lamb Chops al Fuoco",
    slug: "dry-aged-lamb-chops",
    category: "wood_fired",
    description:
      "Pasture-raised double-cut lamb chops seared over live embers, plated with mint-pistachio gremolata, charred broccolini, and garlic jus.",
    price_cents: 56000,
    dietary_tags: ["signature", "gluten-free"],
    image_path: "/images/dish-woodfired.jpg",
    featured: true,
    prep_time_minutes: 25,
    sort_order: 7
  },
  %{
    name: "Coal-Roasted Maitake Mushroom Steak",
    slug: "coal-roasted-maitake-steak",
    category: "wood_fired",
    description:
      "Pressed cluster of wild maitake glazed in black garlic and pomegranate molasses over creamy polenta and crispy shallots.",
    price_cents: 34500,
    dietary_tags: ["vegetarian", "gluten-free"],
    image_path: "/images/dish-pasta.jpg",
    featured: false,
    prep_time_minutes: 20,
    sort_order: 8
  },

  # Seasonal Mains
  %{
    name: "Hand-Rolled Saffron Tagliatelle",
    slug: "hand-rolled-saffron-tagliatelle",
    category: "mains",
    description:
      "Silky egg pasta infused with Spanish saffron, tossed with wood-roasted wild chanterelles, creamy burrata, crispy sage, and aged Parmigiano.",
    price_cents: 33500,
    dietary_tags: ["vegetarian", "signature"],
    image_path: "/images/dish-pasta.jpg",
    featured: true,
    prep_time_minutes: 18,
    sort_order: 9
  },
  %{
    name: "Spiced Nduja & Gulf Prawn Rigatoni",
    slug: "spiced-nduja-prawn-rigatoni",
    category: "mains",
    description:
      "Bronze-die rigatoni folded into smoky Calabrian nduja tomato ragu, fire-kissed wild prawns, sweet basil, and toasted sourdough crumbs.",
    price_cents: 38500,
    dietary_tags: ["spicy"],
    image_path: "/images/dish-pasta.jpg",
    featured: false,
    prep_time_minutes: 20,
    sort_order: 10
  },
  %{
    name: "Pan-Seared Dayboat Scallops",
    slug: "pan-seared-dayboat-scallops",
    category: "mains",
    description:
      "Caramelized diver scallops resting on roasted fennel veloute with saffron-braised leeks and blood orange oil.",
    price_cents: 46000,
    dietary_tags: ["gluten-free"],
    image_path: "/images/dish-woodfired.jpg",
    featured: false,
    prep_time_minutes: 20,
    sort_order: 11
  },

  # Desserts
  %{
    name: "Caramelized Fig & Thyme Honey Galette",
    slug: "caramelized-fig-thyme-honey-galette",
    category: "desserts",
    description:
      "Flaky browned-butter pastry baked to order with roasted black mission figs, Greek mountain honey, and a quenelle of olive oil gelato.",
    price_cents: 17500,
    dietary_tags: ["vegetarian", "signature"],
    image_path: "/images/dish-dessert.jpg",
    featured: true,
    prep_time_minutes: 15,
    sort_order: 12
  },
  %{
    name: "Burnt Basque Cheesecake",
    slug: "burnt-basque-cheesecake",
    category: "desserts",
    description:
      "Velvety custard-centered cheesecake baked in the residual hearth heat, finished with macerated sour cherries and sea salt.",
    price_cents: 16500,
    dietary_tags: ["vegetarian", "gluten-free"],
    image_path: "/images/dish-dessert.jpg",
    featured: false,
    prep_time_minutes: 8,
    sort_order: 13
  },
  %{
    name: "Dark Chocolate & Espresso Pots de Crème",
    slug: "dark-chocolate-espresso-pots",
    category: "desserts",
    description:
      "70% Valrhona chocolate custard infused with roasted espresso beans, topped with smoked sea salt caramel and hazelnut tuile.",
    price_cents: 18500,
    dietary_tags: ["vegetarian"],
    image_path: "/images/dish-dessert.jpg",
    featured: false,
    prep_time_minutes: 8,
    sort_order: 14
  },

  # Cellar & Elixirs
  %{
    name: "Smoked Rosemary & Blood Orange Negroni",
    slug: "smoked-rosemary-negroni",
    category: "drinks",
    description:
      "Botanical gin, bitter aperitivo, sweet vermouth, and fresh blood orange peel kissed with torched rosemary smoke.",
    price_cents: 19500,
    dietary_tags: ["signature", "gluten-free"],
    image_path: "/images/hero-dining.jpg",
    featured: false,
    prep_time_minutes: 5,
    sort_order: 15
  },
  %{
    name: "Fig Leaf & Ginger Spritz (Zero-Proof)",
    slug: "fig-leaf-ginger-spritz",
    category: "drinks",
    description:
      "House-steeped fig leaf cordial, cold-pressed ginger, crisp verjus, and sparkling mineral water over hand-cut ice.",
    price_cents: 12500,
    dietary_tags: ["vegetarian", "gluten-free"],
    image_path: "/images/hero-dining.jpg",
    featured: false,
    prep_time_minutes: 5,
    sort_order: 16
  }
]

Enum.each(menu_items, &Menu.upsert_menu_item!/1)
IO.puts("Seeded #{length(menu_items)} Melprichi Restaurant menu items.")
