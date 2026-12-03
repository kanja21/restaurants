defmodule Restaurants.Media do
  @moduledoc """
  Context for managing uploaded website images (hero banner and gallery photos).
  """
  import Ecto.Query, warn: false

  alias Restaurants.Media.SiteImage
  alias Restaurants.Repo

  def uploads_dir do
    Path.join([:code.priv_dir(:restaurants), "static", "uploads"])
  end

  @doc """
  Copies a temporary uploaded file into `priv/static/uploads/` with a unique filename
  and returns its web path (e.g. `"/uploads/173...-dish.jpg"`).
  """
  def save_upload!(tmp_path, client_name) do
    dir = uploads_dir()
    File.mkdir_p!(dir)

    ext =
      client_name
      |> Path.extname()
      |> String.downcase()
      |> case do
        valid when valid in [".jpg", ".jpeg", ".png", ".webp", ".gif", ".avif"] -> valid
        _ -> ".jpg"
      end

    unique = "#{System.system_time(:millisecond)}-#{:rand.uniform(99_999)}"
    filename = "melprichi-#{unique}#{ext}"
    dest = Path.join(dir, filename)
    File.cp!(tmp_path, dest)
    "/uploads/#{filename}"
  end

  def change_site_image(%SiteImage{} = site_image, attrs \\ %{}) do
    SiteImage.changeset(site_image, attrs)
  end

  def create_site_image(attrs \\ %{}) do
    %SiteImage{}
    |> SiteImage.changeset(attrs)
    |> Repo.insert()
  end

  def list_site_images do
    SiteImage
    |> order_by([s], desc: s.inserted_at, desc: s.id)
    |> Repo.all()
  end

  def list_carousel_images(limit \\ 12) do
    SiteImage
    |> where([s], s.slot in ["carousel", "hero"])
    |> order_by([s], asc: s.inserted_at, asc: s.id)
    |> limit(^limit)
    |> Repo.all()
  end

  def list_gallery_images(limit \\ 12) do
    SiteImage
    |> where([s], s.slot == "gallery")
    |> order_by([s], desc: s.inserted_at, desc: s.id)
    |> limit(^limit)
    |> Repo.all()
  end

  def latest_hero_image do
    SiteImage
    |> where([s], s.slot == "hero")
    |> order_by([s], desc: s.inserted_at, desc: s.id)
    |> limit(1)
    |> Repo.one()
  end

  def get_site_image!(id), do: Repo.get!(SiteImage, id)

  def delete_site_image(%SiteImage{} = site_image) do
    Repo.delete(site_image)
  end
end
