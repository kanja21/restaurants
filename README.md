# Restaurants

To start your Phoenix server locally:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

## Deployment

This project includes a production `Dockerfile`, Phoenix release scripts (`rel/overlays/bin/`), a `render.yaml` Blueprint, and a `compose.yaml` stack.

### Option 1: Deploy from GitHub with Render

1. Create a new **Blueprint** on [Render](https://render.com) and connect your GitHub repository (`kanja21/restaurants`).
2. Render reads `render.yaml`, provisions PostgreSQL, runs `/app/bin/migrate`, and builds the `Dockerfile`.
3. Update `PHX_HOST` in Render's environment variables to match your assigned `*.onrender.com` hostname (or custom domain).
4. Optional: seed the default menu and admin account from the Render Shell:
   ```sh
   /app/bin/restaurants eval Restaurants.Release.seed
   ```

### Option 2: Deploy with Fly.io

```sh
fly launch
fly deploy
fly ssh console -C "/app/bin/restaurants eval Restaurants.Release.seed"
```

### Option 3: Deploy on a VPS with a Public IP (Docker Compose)

On your Linux server:

```sh
git clone https://github.com/kanja21/restaurants.git
cd restaurants
```

Create a `.env` file:

```env
PHX_HOST=your-domain-or-server-ip
SECRET_KEY_BASE=replace_with_output_of_mix_phx_gen_secret
POSTGRES_PASSWORD=choose_a_strong_password
```

Start the stack (runs migrations automatically):

```sh
docker compose up -d --build
```

Seed the database (optional):

```sh
docker compose exec web /app/bin/restaurants eval Restaurants.Release.seed
```

Put a reverse proxy with HTTPS (such as Caddy or Nginx) in front of port `4000` for production TLS.
