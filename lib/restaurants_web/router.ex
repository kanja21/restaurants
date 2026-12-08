defmodule RestaurantsWeb.Router do
  use RestaurantsWeb, :router

  import RestaurantsWeb.AdminAuth
  import RestaurantsWeb.UserAuth
  import RestaurantsWeb.VisitorTracker

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {RestaurantsWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_admin
    plug :fetch_current_user
    plug :ensure_visitor_id
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", RestaurantsWeb do
    get "/site/logo", BrandingController, :logo
  end

  scope "/", RestaurantsWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    get "/register", UserRegistrationController, :new
    post "/register", UserRegistrationController, :create
    get "/login", UserSessionController, :new
    post "/login", UserSessionController, :create
  end

  scope "/", RestaurantsWeb do
    pipe_through :browser

    delete "/logout", UserSessionController, :delete

    live_session :public,
      on_mount: [
        {RestaurantsWeb.UserAuth, :mount_current_user},
        {RestaurantsWeb.VisitorTracker, :track_visit}
      ] do
      live "/", LandingPageLive.Index, :index
      live "/menu", MenuLive.Index, :index
      live "/reservations", ReservationsLive.Index, :index
      live "/about", AboutLive.Index, :index
    end

    live_session :customer_authenticated,
      on_mount: [
        {RestaurantsWeb.UserAuth, :ensure_authenticated_user},
        {RestaurantsWeb.VisitorTracker, :track_visit}
      ] do
      live "/track", OrderTrackerLive.Index, :index
      live "/track/:code", OrderTrackerLive.Index, :show
    end
  end

  scope "/admin", RestaurantsWeb do
    pipe_through [:browser, :redirect_if_admin_is_authenticated]

    get "/login", AdminSessionController, :new
    post "/login", AdminSessionController, :create
  end

  scope "/admin", RestaurantsWeb do
    pipe_through :browser

    delete "/logout", AdminSessionController, :delete

    live_session :admin_authenticated,
      on_mount: [{RestaurantsWeb.AdminAuth, :ensure_authenticated}] do
      live "/", AdminLive.Index, :index
    end
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:restaurants, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: RestaurantsWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
