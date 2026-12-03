defmodule RestaurantsWeb.AboutLive.Index do
  use RestaurantsWeb, :live_view

  alias Restaurants.Story

  @impl true
  def mount(_params, _session, socket) do
    story = Story.get_story()

    team = [
      %{
        name: "Elena Maris",
        role: "Executive Chef & Co-Founder",
        bio:
          "Trained in coastal Liguria and wood-fired kitchens, Elena builds every menu around live white oak, heirloom grains, and bright coastal acidity."
      },
      %{
        name: "Tomas Lind",
        role: "Head Sommelier & Beverage Director",
        bio:
          "Tomas curates our cellar of volcanic Mediterranean reds, crisp island whites, and botanical zero-proof infusions."
      },
      %{
        name: "Nadia Okafor",
        role: "Head Pastry & Hearth Baker",
        bio:
          "Responsible for our 48-hour naturally leavened sourdough and warm fruit galettes finished in the dying embers each evening."
      }
    ]

    partners = [
      %{name: "Willamette Heritage Mills", focus: "Stone-milled spelt & einkorn flour"},
      %{name: "Cape Blanco Dayboat Co-op", focus: "Hook-and-line fresh seafood"},
      %{name: "Suncrest Valley Orchards", focus: "Black mission figs, quince & stone fruit"},
      %{name: "Linden Grove Apiary", focus: "Wildflower & thyme mountain honey"}
    ]

    {:ok,
     socket
     |> assign(:page_title, "Our Story & Visit")
     |> assign(:story, story)
     |> assign(:story_paragraphs, Story.paragraphs(story.story_body))
     |> assign(:address_lines, Story.lines(story.address))
     |> assign(:hours_lines, Story.lines(story.opening_hours))
     |> assign(:team, team)
     |> assign(:partners, partners)}
  end
end
