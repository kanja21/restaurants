defmodule RestaurantsWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by the Melprichi Restaurant application.
  """
  use RestaurantsWeb, :html

  embed_templates "layouts/*"

  @doc """
  Renders the primary restaurant application layout with sticky header,
  full-width main content region, editorial footer, and flash messages.
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://phoenix.hexdocs.pm/scopes.html)"

  attr :current_user, :map,
    default: nil,
    doc: "the currently signed-in customer user, if any"

  attr :current_admin, :map,
    default: nil,
    doc: "the currently signed-in owner/admin, if any"

  attr :current_nav, :atom,
    default: :home,
    values: [:home, :menu, :reservations, :about, :track, :admin],
    doc: "highlights the active navigation item"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="min-h-screen flex flex-col bg-[#FAF7F2] text-[#1C1917] dark:bg-[#12100E] dark:text-[#F5EFE6] transition-colors duration-300">
      <header
        id="site-header"
        class="sticky top-0 z-40 border-b border-[#E7DFD3]/80 dark:border-[#2E2722]/80 bg-[#FAF7F2]/90 dark:bg-[#12100E]/90 backdrop-blur-md"
      >
        <div class="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div class="flex h-20 items-center justify-between gap-4">
            <%!-- Brand Wordmark --%>
            <.link
              id="nav-brand"
              navigate={~p"/"}
              class="group flex items-center gap-3 focus:outline-none"
            >
              <span class="flex h-10 w-10 items-center justify-center rounded-full border border-[#B84A27]/30 bg-[#B84A27]/10 text-[#B84A27] dark:border-[#E07A53]/30 dark:bg-[#E07A53]/10 dark:text-[#E07A53] transition-transform duration-300 group-hover:scale-105">
                <.icon name="hero-fire" class="size-5" />
              </span>
              <div class="flex flex-col">
                <span class="font-editorial text-xl tracking-tight font-semibold text-[#1C1917] dark:text-[#F5EFE6]">
                  Melprichi Restaurant
                </span>
                <span class="text-[10px] uppercase tracking-[0.26em] text-[#78716C] dark:text-[#A89F91]">
                  Wood-Fired Kitchen
                </span>
              </div>
            </.link>

            <%!-- Primary Desktop Navigation --%>
            <nav aria-label="Main navigation" class="hidden md:flex items-center gap-8">
              <.nav_link navigate={~p"/"} active={@current_nav == :home} id="nav-home">
                Home
              </.nav_link>
              <.nav_link navigate={~p"/menu"} active={@current_nav == :menu} id="nav-menu">
                Menu &amp; Order
              </.nav_link>
              <.nav_link
                navigate={~p"/reservations"}
                active={@current_nav == :reservations}
                id="nav-reservations"
              >
                Reservations
              </.nav_link>
              <.nav_link navigate={~p"/about"} active={@current_nav == :about} id="nav-about">
                Our Story
              </.nav_link>
              <.nav_link navigate={~p"/track"} active={@current_nav == :track} id="nav-track">
                {if @current_user, do: "My Orders", else: "Track Order"}
              </.nav_link>
            </nav>

            <%!-- Actions & Theme Toggle --%>
            <div class="flex items-center gap-2.5">
              <div class="hidden sm:block">
                <.theme_toggle />
              </div>

              <%= cond do %>
                <% @current_admin != nil -> %>
                  <div class="hidden sm:inline-flex items-center gap-2 rounded-full border border-[#DDD3C5] dark:border-[#342C26] bg-white dark:bg-[#1C1815] pl-3.5 pr-2 py-1">
                    <.link
                      navigate={~p"/admin"}
                      class="text-xs font-semibold text-[#B84A27] dark:text-[#E07A53]"
                    >
                      {@current_admin.name}
                    </.link>
                    <.link
                      href={~p"/admin/logout"}
                      method="delete"
                      class="rounded-full bg-[#EFE8DC] dark:bg-[#2A231E] px-2.5 py-1 text-[11px] font-semibold text-[#57534E] dark:text-[#D6CEC2] hover:bg-[#B84A27] hover:text-white transition-colors"
                    >
                      Sign Out
                    </.link>
                  </div>
                <% @current_user != nil -> %>
                  <div class="hidden sm:inline-flex items-center gap-2 rounded-full border border-[#DDD3C5] dark:border-[#342C26] bg-white dark:bg-[#1C1815] pl-3.5 pr-2 py-1">
                    <span class="text-xs font-medium text-[#1C1917] dark:text-[#F5EFE6]">
                      {@current_user.name}
                    </span>
                    <.link
                      id="nav-user-logout"
                      href={~p"/logout"}
                      method="delete"
                      class="rounded-full bg-[#EFE8DC] dark:bg-[#2A231E] px-2.5 py-1 text-[11px] font-semibold text-[#57534E] dark:text-[#D6CEC2] hover:bg-[#B84A27] hover:text-white transition-colors"
                    >
                      Sign Out
                    </.link>
                  </div>
                <% true -> %>
                  <.link
                    id="nav-user-login"
                    navigate={~p"/login"}
                    class="hidden sm:inline-flex items-center rounded-full border border-[#D8CEC0] dark:border-[#342C26] px-4 py-2 text-xs font-semibold text-[#1C1917] dark:text-[#F5EFE6] hover:border-[#B84A27] hover:text-[#B84A27] transition-colors"
                  >
                    Sign In
                  </.link>
                  <.link
                    id="nav-user-register"
                    navigate={~p"/register"}
                    class="hidden sm:inline-flex items-center gap-1.5 rounded-full bg-[#B84A27] px-4 py-2 text-xs font-semibold text-[#FAF7F2] shadow-sm transition-all duration-200 hover:bg-[#9A3B1E] dark:bg-[#C95A36]"
                  >
                    <span>Register</span>
                  </.link>
              <% end %>

              <%!-- Mobile Menu Button --%>
              <button
                type="button"
                id="mobile-menu-toggle"
                aria-label="Toggle navigation menu"
                phx-click={
                  JS.toggle(
                    to: "#mobile-nav-drawer",
                    in:
                      {"transition ease-out duration-200", "opacity-0 -translate-y-2",
                       "opacity-100 translate-y-0"},
                    out:
                      {"transition ease-in duration-150", "opacity-100 translate-y-0",
                       "opacity-0 -translate-y-2"}
                  )
                }
                class="inline-flex md:hidden items-center justify-center rounded-full border border-[#D8CEC0] dark:border-[#342C26] p-2.5 text-[#1C1917] dark:text-[#F5EFE6] hover:bg-[#EFE8DC] dark:hover:bg-[#1E1A16] transition-colors cursor-pointer"
              >
                <.icon name="hero-bars-3" class="size-5" />
              </button>
            </div>
          </div>
        </div>

        <%!-- Mobile Navigation Drawer --%>
        <div
          id="mobile-nav-drawer"
          class="hidden md:hidden border-t border-[#E7DFD3] dark:border-[#2E2722] bg-[#FAF7F2] dark:bg-[#161310] px-4 py-5 space-y-3"
        >
          <div class="flex flex-col space-y-1">
            <.link
              navigate={~p"/"}
              class="rounded-xl px-4 py-2.5 text-base font-medium hover:bg-[#EFE8DC] dark:hover:bg-[#241E1A]"
            >
              Home
            </.link>
            <.link
              navigate={~p"/menu"}
              class="rounded-xl px-4 py-2.5 text-base font-medium hover:bg-[#EFE8DC] dark:hover:bg-[#241E1A]"
            >
              Menu &amp; Order
            </.link>
            <.link
              navigate={~p"/reservations"}
              class="rounded-xl px-4 py-2.5 text-base font-medium hover:bg-[#EFE8DC] dark:hover:bg-[#241E1A]"
            >
              Reservations
            </.link>
            <.link
              navigate={~p"/about"}
              class="rounded-xl px-4 py-2.5 text-base font-medium hover:bg-[#EFE8DC] dark:hover:bg-[#241E1A]"
            >
              Our Story
            </.link>
            <.link
              navigate={~p"/track"}
              class="rounded-xl px-4 py-2.5 text-base font-medium hover:bg-[#EFE8DC] dark:hover:bg-[#241E1A]"
            >
              Track Order
            </.link>
          </div>
          <div class="flex items-center justify-between pt-3 border-t border-[#E7DFD3] dark:border-[#2E2722]">
            <.theme_toggle />
            <%= if @current_user do %>
              <.link
                href={~p"/logout"}
                method="delete"
                class="inline-flex items-center gap-2 rounded-full border border-[#D8CEC0] px-4 py-2 text-xs font-semibold"
              >
                Sign Out ({@current_user.name})
              </.link>
            <% else %>
              <div class="flex items-center gap-2">
                <.link
                  navigate={~p"/login"}
                  class="rounded-full border border-[#D8CEC0] px-4 py-2 text-xs font-semibold"
                >
                  Sign In
                </.link>
                <.link
                  navigate={~p"/register"}
                  class="rounded-full bg-[#B84A27] px-4 py-2 text-xs font-semibold text-[#FAF7F2]"
                >
                  Register
                </.link>
              </div>
            <% end %>
          </div>
        </div>
      </header>

      <main class="flex-1">
        {render_slot(@inner_block)}
      </main>

      <footer
        id="site-footer"
        class="border-t border-[#E7DFD3] dark:border-[#2E2722] bg-[#F2EBE0] dark:bg-[#0D0B0A] text-[#57534E] dark:text-[#A89F91]"
      >
        <div class="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
          <div class="grid grid-cols-1 gap-12 md:grid-cols-2 lg:grid-cols-4">
            <div class="space-y-4">
              <div class="flex items-center gap-3">
                <span class="flex h-9 w-9 items-center justify-center rounded-full border border-[#B84A27]/30 bg-[#B84A27]/10 text-[#B84A27] dark:text-[#E07A53]">
                  <.icon name="hero-fire" class="size-4" />
                </span>
                <span class="font-editorial text-xl font-semibold text-[#1C1917] dark:text-[#F5EFE6]">
                  Melprichi Restaurant
                </span>
              </div>
              <p class="text-sm leading-relaxed">
                Seasonal Mediterranean cooking anchored by a live white-oak hearth, small-farm produce,
                and an old-world coastal wine cellar.
              </p>
            </div>

            <div class="space-y-3">
              <h3 class="text-xs font-semibold uppercase tracking-[0.2em] text-[#1C1917] dark:text-[#F5EFE6]">
                Hours
              </h3>
              <dl class="space-y-2 text-sm">
                <div class="flex justify-between gap-4">
                  <dt>Tue – Thu</dt>
                  <dd class="text-[#1C1917] dark:text-[#E7E0D5]">5:00 PM – 10:00 PM</dd>
                </div>
                <div class="flex justify-between gap-4">
                  <dt>Fri – Sat</dt>
                  <dd class="text-[#1C1917] dark:text-[#E7E0D5]">5:00 PM – 11:00 PM</dd>
                </div>
                <div class="flex justify-between gap-4">
                  <dt>Sunday Supper</dt>
                  <dd class="text-[#1C1917] dark:text-[#E7E0D5]">4:30 PM – 9:30 PM</dd>
                </div>
                <div class="flex justify-between gap-4">
                  <dt>Monday</dt>
                  <dd>Resting the Hearth</dd>
                </div>
              </dl>
            </div>

            <div class="space-y-3">
              <h3 class="text-xs font-semibold uppercase tracking-[0.2em] text-[#1C1917] dark:text-[#F5EFE6]">
                Visit Us
              </h3>
              <p class="text-sm leading-relaxed">
                418 Mercer Lane, Arts District<br /> Portland, OR 97209
              </p>
              <p class="text-sm">
                <span class="block text-[#1C1917] dark:text-[#E7E0D5]">(503) 555-0194</span>
                <span>hello@melprichi.com</span>
              </p>
            </div>

            <div class="space-y-3">
              <h3 class="text-xs font-semibold uppercase tracking-[0.2em] text-[#1C1917] dark:text-[#F5EFE6]">
                Explore
              </h3>
              <ul class="space-y-2 text-sm">
                <li>
                  <.link
                    navigate={~p"/menu"}
                    class="hover:text-[#B84A27] dark:hover:text-[#E07A53] transition-colors"
                  >
                    Seasonal Menu &amp; Order
                  </.link>
                </li>
                <li>
                  <.link
                    navigate={~p"/reservations"}
                    class="hover:text-[#B84A27] dark:hover:text-[#E07A53] transition-colors"
                  >
                    Table Reservations
                  </.link>
                </li>
                <li>
                  <.link
                    navigate={~p"/about"}
                    class="hover:text-[#B84A27] dark:hover:text-[#E07A53] transition-colors"
                  >
                    Our Hearth &amp; Story
                  </.link>
                </li>
                <li>
                  <.link
                    navigate={~p"/track"}
                    class="hover:text-[#B84A27] dark:hover:text-[#E07A53] transition-colors"
                  >
                    Track Your Order
                  </.link>
                </li>
              </ul>
            </div>
          </div>

          <div class="mt-12 flex flex-col sm:flex-row items-center justify-between gap-4 border-t border-[#E0D6C7] dark:border-[#26201B] pt-8 text-xs">
            <p>&copy; {Date.utc_today().year} Melprichi Restaurant. All rights reserved.</p>
            <p class="tracking-wide">
              Crafted over live white oak &middot; Powered by Phoenix LiveView
            </p>
          </div>
        </div>
      </footer>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  attr :navigate, :string, required: true
  attr :active, :boolean, default: false
  attr :id, :string, required: true
  slot :inner_block, required: true

  defp nav_link(assigns) do
    ~H"""
    <.link
      id={@id}
      navigate={@navigate}
      class={[
        "relative py-1 text-sm font-medium transition-colors duration-200",
        if(@active,
          do: "text-[#B84A27] dark:text-[#E07A53]",
          else: "text-[#44403C] dark:text-[#D6CEC2] hover:text-[#B84A27] dark:hover:text-[#E07A53]"
        )
      ]}
    >
      {render_slot(@inner_block)}
      <span
        :if={@active}
        class="absolute inset-x-0 -bottom-1 h-0.5 rounded-full bg-[#B84A27] dark:bg-[#E07A53]"
      />
    </.link>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite" class="fixed top-24 right-4 z-50 flex flex-col gap-3">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides system / light / dark theme toggle built with pure Tailwind utilities.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div
      class="relative inline-flex flex-row items-center rounded-full border border-[#DDD3C5] dark:border-[#342C26] bg-[#EFE8DC] dark:bg-[#1E1A16] p-0.5"
      role="group"
      aria-label="Theme switcher"
    >
      <div class="pointer-events-none absolute top-0.5 bottom-0.5 w-[calc(33.333%-2px)] rounded-full bg-white dark:bg-[#312A24] shadow-sm left-0.5 [[data-theme=light]_&]:left-[33.333%] [[data-theme=dark]_&]:left-[66.666%] [[data-theme-source=system]_&]:!left-0.5 transition-[left] duration-200" />

      <button
        type="button"
        aria-label="System theme"
        class="relative z-10 flex items-center justify-center p-1.5 cursor-pointer text-[#57534E] dark:text-[#D6CEC2] hover:text-[#1C1917] dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-3.5" />
      </button>

      <button
        type="button"
        aria-label="Light theme"
        class="relative z-10 flex items-center justify-center p-1.5 cursor-pointer text-[#57534E] dark:text-[#D6CEC2] hover:text-[#1C1917] dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-3.5" />
      </button>

      <button
        type="button"
        aria-label="Dark theme"
        class="relative z-10 flex items-center justify-center p-1.5 cursor-pointer text-[#57534E] dark:text-[#D6CEC2] hover:text-[#1C1917] dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-3.5" />
      </button>
    </div>
    """
  end
end
