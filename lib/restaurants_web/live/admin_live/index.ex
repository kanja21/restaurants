defmodule RestaurantsWeb.AdminLive.Index do
  use RestaurantsWeb, :live_view

  alias Restaurants.Accounts
  alias Restaurants.Analytics
  alias Restaurants.Customers
  alias Restaurants.Media
  alias Restaurants.Media.SiteImage
  alias Restaurants.Menu
  alias Restaurants.Menu.MenuItem
  alias Restaurants.Notifier
  alias Restaurants.Orders
  alias Restaurants.Reservations
  alias Restaurants.Site
  alias Restaurants.Story

  @order_filters [
    %{key: "all", label: "All Orders"},
    %{key: "awaiting_payment", label: "Awaiting Payment"},
    %{key: "received", label: "Received"},
    %{key: "preparing", label: "Preparing"},
    %{key: "ready", label: "Ready"},
    %{key: "completed", label: "Completed"},
    %{key: "cancelled", label: "Cancelled"}
  ]

  @quick_cancel_reasons [
    "Item is temporarily out of stock",
    "Kitchen is currently closed or at full capacity",
    "Delivery address is outside our delivery area",
    "Mobile Money payment was not received"
  ]

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Orders.subscribe_kitchen()
      Analytics.subscribe()
      Customers.subscribe()
    end

    orders = Orders.list_orders()
    menu_items = Menu.list_all_menu_items()
    site_images = Media.list_site_images()
    reservations = Reservations.list_reservations()

    dish_form =
      to_form(
        %{
          "name" => "",
          "category" => "mains",
          "price_zmw" => "250",
          "description" => "",
          "prep_time_minutes" => "20",
          "featured" => "false"
        },
        as: :dish
      )

    password_form =
      to_form(%{"current_password" => "", "new_password" => ""}, as: :password)

    site_image_form = to_form(Media.change_site_image(%SiteImage{}))
    story = Story.get_story()
    story_form = to_form(Story.change_story(story))
    footer_settings = Site.get_footer_settings()
    footer_form = to_form(Site.change_footer_settings(footer_settings))

    {:ok,
     socket
     |> assign(:page_title, "Kitchen & Admin Dashboard")
     |> assign(:active_tab, :orders)
     |> assign(:order_filters, @order_filters)
     |> assign(:quick_cancel_reasons, @quick_cancel_reasons)
     |> assign(:cancelling_order, nil)
     |> assign(:cancel_reason, "")
     |> assign(:cancel_error, nil)
     |> assign(:sweet_alert, nil)
     |> assign(:selected_status, "all")
     |> assign(:stats, Orders.order_stats())
     |> assign(:visitor_stats, Analytics.visitor_stats())
     |> assign(:customer_stats, Customers.customer_stats())
     |> assign(:dish_form, dish_form)
     |> assign(:dish_errors, [])
     |> assign(:editing_photo_item, nil)
     |> assign(:editing_dish, nil)
     |> assign(:edit_dish_form, nil)
     |> assign(:edit_dish_errors, [])
     |> assign(:password_form, password_form)
     |> assign(:password_error, nil)
     |> assign(:site_image_form, site_image_form)
     |> assign(:story, story)
     |> assign(:story_form, story_form)
     |> assign(:footer_settings, footer_settings)
     |> assign(:footer_preview, footer_settings)
     |> assign(:footer_form, footer_form)
     |> assign(:reservations, reservations)
     |> stream(:orders, orders)
     |> stream(:menu_items, menu_items)
     |> stream(:site_images, site_images)
     |> allow_upload(:dish_image,
       accept: ~w(.jpg .jpeg .png .webp .gif .avif),
       max_entries: 1,
       max_file_size: 15_000_000,
       auto_upload: true
     )
     |> allow_upload(:replace_dish_image,
       accept: ~w(.jpg .jpeg .png .webp .gif .avif),
       max_entries: 1,
       max_file_size: 15_000_000,
       auto_upload: true
     )
     |> allow_upload(:site_image,
       accept: ~w(.jpg .jpeg .png .webp .gif .avif),
       max_entries: 6,
       max_file_size: 15_000_000,
       auto_upload: true
     )
     |> allow_upload(:story_image,
       accept: ~w(.jpg .jpeg .png .webp .gif .avif),
       max_entries: 1,
       max_file_size: 15_000_000,
       auto_upload: true
     )
     |> allow_upload(:site_logo,
       accept: ~w(.jpg .jpeg .png .webp .gif .avif),
       max_entries: 1,
       max_file_size: 5_000_000,
       auto_upload: true
     )}
  end

  @impl true
  def handle_info({:order_created, order}, socket) do
    socket =
      socket
      |> assign(:stats, Orders.order_stats())
      |> maybe_insert_order(order, at: 0)
      |> put_flash(:info, "New order received: #{order.order_code} from #{order.customer_name}!")

    {:noreply, socket}
  end

  @impl true
  def handle_info({:order_updated, _order}, socket) do
    socket =
      socket
      |> assign(:stats, Orders.order_stats())
      |> reload_orders()

    {:noreply, socket}
  end

  @impl true
  def handle_info({:order_deleted, order}, socket) do
    socket =
      socket
      |> assign(:stats, Orders.order_stats())
      |> stream_delete(:orders, order)

    {:noreply, socket}
  end

  @impl true
  def handle_info({:page_view_recorded, visitor_stats}, socket) do
    {:noreply, assign(socket, :visitor_stats, visitor_stats)}
  end

  @impl true
  def handle_info({:user_registered, user}, socket) do
    {:noreply,
     socket
     |> assign(:customer_stats, Customers.customer_stats())
     |> put_flash(:info, "New customer registered: #{user.name} (@#{user.username})!")}
  end

  @impl true
  def handle_info({:email, _email}, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("switch_tab", %{"tab" => tab}, socket) do
    socket =
      case tab do
        "menu" ->
          socket
          |> assign(:active_tab, :menu)
          |> stream(:menu_items, Menu.list_all_menu_items(), reset: true)

        "gallery" ->
          socket
          |> assign(:active_tab, :gallery)
          |> stream(:site_images, Media.list_site_images(), reset: true)

        "reservations" ->
          socket
          |> assign(:active_tab, :reservations)
          |> assign(:reservations, Reservations.list_reservations())

        "visitors" ->
          socket
          |> assign(:active_tab, :visitors)
          |> assign(:visitor_stats, Analytics.visitor_stats())

        "customers" ->
          socket
          |> assign(:active_tab, :customers)
          |> assign(:customer_stats, Customers.customer_stats())

        "story" ->
          story = Story.get_story()

          socket
          |> assign(:active_tab, :story)
          |> assign(:story, story)
          |> assign(:story_form, to_form(Story.change_story(story)))

        "footer" ->
          footer_settings = Site.get_footer_settings()

          socket
          |> assign(:active_tab, :footer)
          |> assign(:footer_settings, footer_settings)
          |> assign(:footer_preview, footer_settings)
          |> assign(:footer_form, to_form(Site.change_footer_settings(footer_settings)))

        "account" ->
          assign(socket, :active_tab, :account)

        _ ->
          socket
          |> assign(:active_tab, :orders)
          |> reload_orders()
      end

    {:noreply, socket}
  end

  @impl true
  def handle_event("filter_orders", %{"status" => status}, socket) do
    {:noreply,
     socket
     |> assign(:selected_status, status)
     |> reload_orders()}
  end

  @impl true
  def handle_event("set_order_status", %{"id" => id_str, "status" => status}, socket) do
    order = Orders.get_pickup_order!(String.to_integer(id_str))

    case Orders.update_order_status(order, status) do
      {:ok, updated} ->
        {:noreply,
         socket
         |> assign(:stats, Orders.order_stats())
         |> reload_orders()
         |> put_flash(
           :info,
           "Order #{updated.order_code} updated to #{Orders.status_label(updated.status)}."
         )}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Unable to update order status.")}
    end
  end

  @impl true
  def handle_event("notify_order_ready", %{"id" => id_str}, socket) do
    order = Orders.get_pickup_order!(String.to_integer(id_str))

    case Orders.mark_order_ready_and_notify(order) do
      {:ok, updated} ->
        {:noreply,
         socket
         |> assign(:stats, Orders.order_stats())
         |> reload_orders()
         |> put_flash(
           :info,
           "Marked #{updated.order_code} as READY and notified #{updated.customer_name} (live tracker + email sent)!"
         )}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Could not notify client right now.")}
    end
  end

  @impl true
  def handle_event("open_cancel_order", %{"id" => id_str}, socket) do
    order = Orders.get_pickup_order!(String.to_integer(id_str))

    {:noreply,
     socket
     |> assign(:cancelling_order, order)
     |> assign(:cancel_reason, "")
     |> assign(:cancel_error, nil)}
  end

  @impl true
  def handle_event("close_cancel_order", _params, socket) do
    {:noreply,
     socket
     |> assign(:cancelling_order, nil)
     |> assign(:cancel_reason, "")
     |> assign(:cancel_error, nil)}
  end

  @impl true
  def handle_event("pick_cancel_reason", %{"reason" => reason}, socket) do
    {:noreply,
     socket
     |> assign(:cancel_reason, reason)
     |> assign(:cancel_error, nil)}
  end

  @impl true
  def handle_event("submit_cancel_order", %{"reason" => reason}, socket) do
    trimmed = String.trim(reason)

    case socket.assigns.cancelling_order do
      nil ->
        {:noreply, socket}

      _order when byte_size(trimmed) < 3 ->
        {:noreply,
         socket
         |> assign(:cancel_reason, reason)
         |> assign(
           :cancel_error,
           "Please enter a clear reason (at least 3 characters) for the client."
         )}

      order ->
        {:noreply,
         socket
         |> assign(:cancel_reason, trimmed)
         |> assign(:cancel_error, nil)
         |> assign(:sweet_alert, %{
           action: :cancel_order,
           order: order,
           reason: trimmed,
           title: "Are you sure?",
           message:
             "Cancel order #{order.order_code} for #{order.customer_name} and notify them with this reason?",
           confirm_label: "Yes, Cancel Order",
           cancel_label: "No, Go Back"
         })}
    end
  end

  @impl true
  def handle_event("request_delete_order", %{"id" => id_str}, socket) do
    order = Orders.get_pickup_order!(String.to_integer(id_str))

    {:noreply,
     assign(socket, :sweet_alert, %{
       action: :delete_order,
       order: order,
       reason: nil,
       title: "Are you sure?",
       message:
         "Permanently delete order #{order.order_code} (#{order.customer_name})? This action cannot be undone.",
       confirm_label: "Yes, Delete Order",
       cancel_label: "Cancel"
     })}
  end

  @impl true
  def handle_event("dismiss_sweet_alert", _params, socket) do
    {:noreply, assign(socket, :sweet_alert, nil)}
  end

  @impl true
  def handle_event("confirm_sweet_alert", _params, socket) do
    case socket.assigns.sweet_alert do
      %{action: :cancel_order, order: order, reason: reason} ->
        case Orders.cancel_order_with_reason(order, reason) do
          {:ok, cancelled} ->
            {:noreply,
             socket
             |> assign(:sweet_alert, nil)
             |> assign(:cancelling_order, nil)
             |> assign(:cancel_reason, "")
             |> assign(:cancel_error, nil)
             |> assign(:stats, Orders.order_stats())
             |> reload_orders()
             |> put_flash(
               :info,
               "Cancelled #{cancelled.order_code} and notified #{cancelled.customer_name} with the reason."
             )}

          {:error, _changeset} ->
            {:noreply,
             socket
             |> assign(:sweet_alert, nil)
             |> assign(:cancel_error, "Unable to cancel order right now.")}
        end

      %{action: :delete_order, order: order} ->
        case Orders.delete_order(order) do
          {:ok, deleted} ->
            {:noreply,
             socket
             |> assign(:sweet_alert, nil)
             |> assign(:stats, Orders.order_stats())
             |> stream_delete(:orders, deleted)
             |> put_flash(:info, "Permanently deleted order #{deleted.order_code}.")}

          {:error, _} ->
            {:noreply,
             socket
             |> assign(:sweet_alert, nil)
             |> put_flash(:error, "Unable to delete order.")}
        end

      _ ->
        {:noreply, assign(socket, :sweet_alert, nil)}
    end
  end

  @impl true
  def handle_event("validate_dish", %{"dish" => dish_params}, socket) do
    {:noreply, assign(socket, :dish_form, to_form(dish_params, as: :dish))}
  end

  @impl true
  def handle_event("save_dish", %{"dish" => dish_params}, socket) do
    uploaded_paths =
      consume_uploaded_entries(socket, :dish_image, fn %{path: tmp_path}, entry ->
        {:ok, Media.save_upload!(tmp_path, entry.client_name)}
      end)

    image_path = List.first(uploaded_paths) || "/images/dish-woodfired.jpg"
    price_cents = parse_zmw_to_ngwee(Map.get(dish_params, "price_zmw", ""))

    attrs = %{
      "name" => Map.get(dish_params, "name", ""),
      "category" => Map.get(dish_params, "category", "mains"),
      "description" => Map.get(dish_params, "description", ""),
      "price_cents" => price_cents,
      "prep_time_minutes" => parse_int(Map.get(dish_params, "prep_time_minutes"), 20),
      "featured" => Map.get(dish_params, "featured") == "true",
      "image_path" => image_path,
      "dietary_tags" => parse_tags(Map.get(dish_params, "dietary_tags", ""))
    }

    case Menu.create_menu_item(attrs) do
      {:ok, item} ->
        reset_form =
          to_form(
            %{
              "name" => "",
              "category" => "mains",
              "price_zmw" => "250",
              "description" => "",
              "prep_time_minutes" => "20",
              "featured" => "false"
            },
            as: :dish
          )

        {:noreply,
         socket
         |> assign(:dish_form, reset_form)
         |> assign(:dish_errors, [])
         |> stream_insert(:menu_items, item, at: 0)
         |> put_flash(
           :info,
           "Added \"#{item.name}\" (#{Menu.format_price(item.price_cents)}) to the menu!"
         )}

      {:error, changeset} ->
        errors = format_changeset_errors(changeset)

        {:noreply,
         socket
         |> assign(:dish_form, to_form(dish_params, as: :dish))
         |> assign(:dish_errors, errors)}
    end
  end

  @impl true
  def handle_event("update_dish_price", %{"item_id" => id_str, "price_zmw" => price_zmw}, socket) do
    item = Menu.get_menu_item!(String.to_integer(id_str))
    price_cents = parse_zmw_to_ngwee(price_zmw)

    case Menu.update_menu_item_price(item, price_cents) do
      {:ok, updated} ->
        {:noreply,
         socket
         |> stream_insert(:menu_items, updated)
         |> put_flash(
           :info,
           "Updated price for \"#{updated.name}\" to #{Menu.format_price(updated.price_cents)}!"
         )}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Please enter a valid price greater than 0 ZMW.")}
    end
  end

  @impl true
  def handle_event("open_edit_dish", %{"id" => id_str}, socket) do
    item = Menu.get_menu_item!(String.to_integer(id_str))

    edit_form =
      to_form(
        %{
          "name" => item.name,
          "category" => item.category,
          "price_zmw" => Menu.price_input_value(item.price_cents),
          "description" => item.description,
          "prep_time_minutes" => Integer.to_string(item.prep_time_minutes),
          "dietary_tags" => Enum.join(item.dietary_tags, ", ")
        },
        as: :edit_dish
      )

    {:noreply,
     socket
     |> assign(:editing_dish, item)
     |> assign(:editing_photo_item, nil)
     |> assign(:edit_dish_form, edit_form)
     |> assign(:edit_dish_errors, [])}
  end

  @impl true
  def handle_event("cancel_edit_dish", _params, socket) do
    {:noreply,
     socket
     |> assign(:editing_dish, nil)
     |> assign(:edit_dish_form, nil)
     |> assign(:edit_dish_errors, [])}
  end

  @impl true
  def handle_event("save_edit_dish", %{"edit_dish" => params}, socket) do
    case socket.assigns.editing_dish do
      %MenuItem{} = item ->
        attrs = %{
          "name" => Map.get(params, "name", item.name),
          "category" => Map.get(params, "category", item.category),
          "price_cents" => parse_zmw_to_ngwee(Map.get(params, "price_zmw", "")),
          "description" => Map.get(params, "description", item.description),
          "prep_time_minutes" =>
            parse_int(Map.get(params, "prep_time_minutes"), item.prep_time_minutes),
          "dietary_tags" => parse_tags(Map.get(params, "dietary_tags", ""))
        }

        case Menu.update_menu_item(item, attrs) do
          {:ok, updated} ->
            {:noreply,
             socket
             |> assign(:editing_dish, nil)
             |> assign(:edit_dish_form, nil)
             |> assign(:edit_dish_errors, [])
             |> stream_insert(:menu_items, updated)
             |> put_flash(
               :info,
               "Saved \"#{updated.name}\" (#{Menu.format_price(updated.price_cents)})."
             )}

          {:error, changeset} ->
            {:noreply,
             socket
             |> assign(:edit_dish_form, to_form(params, as: :edit_dish))
             |> assign(:edit_dish_errors, format_changeset_errors(changeset))}
        end

      nil ->
        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("delete_dish", %{"id" => id_str}, socket) do
    item = Menu.get_menu_item!(String.to_integer(id_str))
    {:ok, _} = Menu.delete_menu_item(item)

    {:noreply,
     socket
     |> stream_delete(:menu_items, item)
     |> put_flash(:info, "Removed \"#{item.name}\" from the menu.")}
  end

  @impl true
  def handle_event("open_photo_replace", %{"id" => id_str}, socket) do
    item = Menu.get_menu_item!(String.to_integer(id_str))

    socket =
      Enum.reduce(socket.assigns.uploads.replace_dish_image.entries, socket, fn entry, acc ->
        cancel_upload(acc, :replace_dish_image, entry.ref)
      end)

    {:noreply,
     socket
     |> assign(:editing_photo_item, item)
     |> assign(:editing_dish, nil)}
  end

  @impl true
  def handle_event("cancel_photo_replace", _params, socket) do
    socket =
      Enum.reduce(socket.assigns.uploads.replace_dish_image.entries, socket, fn entry, acc ->
        cancel_upload(acc, :replace_dish_image, entry.ref)
      end)

    {:noreply, assign(socket, :editing_photo_item, nil)}
  end

  @impl true
  def handle_event("validate_replace_photo", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("save_replace_photo", _params, socket) do
    case socket.assigns.editing_photo_item do
      %MenuItem{} = item ->
        uploaded_paths =
          consume_uploaded_entries(socket, :replace_dish_image, fn %{path: tmp_path}, entry ->
            {:ok, Media.save_upload!(tmp_path, entry.client_name)}
          end)

        case uploaded_paths do
          [new_path | _] ->
            {:ok, updated} = Menu.update_menu_item_image(item, new_path)

            {:noreply,
             socket
             |> assign(:editing_photo_item, nil)
             |> stream_insert(:menu_items, updated)
             |> put_flash(:info, "Updated photo for \"#{updated.name}\"!")}

          [] ->
            {:noreply, put_flash(socket, :error, "Please choose an image file first.")}
        end

      nil ->
        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("toggle_dish_available", %{"id" => id_str}, socket) do
    item = Menu.get_menu_item!(String.to_integer(id_str))
    {:ok, updated} = Menu.toggle_available(item)
    {:noreply, stream_insert(socket, :menu_items, updated)}
  end

  @impl true
  def handle_event("toggle_dish_featured", %{"id" => id_str}, socket) do
    item = Menu.get_menu_item!(String.to_integer(id_str))
    {:ok, updated} = Menu.toggle_featured(item)
    {:noreply, stream_insert(socket, :menu_items, updated)}
  end

  @impl true
  def handle_event("validate_site_image", %{"site_image" => params}, socket) do
    changeset =
      %SiteImage{}
      |> Media.change_site_image(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :site_image_form, to_form(changeset))}
  end

  @impl true
  def handle_event("save_site_image", %{"site_image" => params}, socket) do
    uploaded_paths =
      consume_uploaded_entries(socket, :site_image, fn %{path: tmp_path}, entry ->
        {:ok, Media.save_upload!(tmp_path, entry.client_name)}
      end)

    case uploaded_paths do
      [] ->
        {:noreply, put_flash(socket, :error, "Please select at least one image file to upload.")}

      paths ->
        base_title = Map.get(params, "title", "") |> String.trim()
        total = length(paths)

        results =
          paths
          |> Enum.with_index(1)
          |> Enum.map(fn {image_path, idx} ->
            title = if total > 1, do: "#{base_title} (#{idx})", else: base_title

            params
            |> Map.put("title", title)
            |> Map.put("image_path", image_path)
            |> Media.create_site_image()
          end)

        case Enum.find(results, &match?({:error, _}, &1)) do
          nil ->
            created = Enum.map(results, fn {:ok, img} -> img end)

            socket =
              Enum.reduce(created, socket, fn img, acc ->
                stream_insert(acc, :site_images, img, at: 0)
              end)

            label = if total == 1, do: "\"#{hd(created).title}\"", else: "#{total} images"

            {:noreply,
             socket
             |> assign(:site_image_form, to_form(Media.change_site_image(%SiteImage{})))
             |> put_flash(:info, "Published #{label} to the website!")}

          {:error, changeset} ->
            {:noreply, assign(socket, :site_image_form, to_form(changeset))}
        end
    end
  end

  @impl true
  def handle_event("delete_site_image", %{"id" => id_str}, socket) do
    site_image = Media.get_site_image!(String.to_integer(id_str))
    {:ok, _} = Media.delete_site_image(site_image)

    {:noreply,
     socket
     |> stream_delete(:site_images, site_image)
     |> put_flash(:info, "Removed image \"#{site_image.title}\".")}
  end

  @impl true
  def handle_event(
        "change_password",
        %{"password" => %{"current_password" => current, "new_password" => new_pass}},
        socket
      ) do
    case Accounts.update_admin_password(socket.assigns.current_admin, current, new_pass) do
      {:ok, updated_admin} ->
        {:noreply,
         socket
         |> assign(:current_admin, updated_admin)
         |> assign(:password_error, nil)
         |> assign(
           :password_form,
           to_form(%{"current_password" => "", "new_password" => ""}, as: :password)
         )
         |> put_flash(:info, "Your login password has been updated!")}

      {:error, changeset} ->
        msg = format_changeset_errors(changeset) |> Enum.join(" · ")
        {:noreply, assign(socket, :password_error, msg)}
    end
  end

  @impl true
  def handle_event("validate_story", %{"story_profile" => params}, socket) do
    changeset =
      socket.assigns.story
      |> Story.change_story(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :story_form, to_form(changeset))}
  end

  @impl true
  def handle_event("save_story", %{"story_profile" => params}, socket) do
    uploaded_paths =
      consume_uploaded_entries(socket, :story_image, fn %{path: tmp_path}, entry ->
        {:ok, Media.save_upload!(tmp_path, entry.client_name)}
      end)

    attrs =
      case uploaded_paths do
        [image_path | _] -> Map.put(params, "primary_image_path", image_path)
        [] -> params
      end

    case Story.save_story(attrs) do
      {:ok, saved_story} ->
        {:noreply,
         socket
         |> assign(:story, saved_story)
         |> assign(:story_form, to_form(Story.change_story(saved_story)))
         |> put_flash(:info, "Your story has been saved and published to the Our Story page!")}

      {:error, changeset} ->
        {:noreply, assign(socket, :story_form, to_form(changeset))}
    end
  end

  @impl true
  def handle_event("validate_footer", %{"footer_setting" => params}, socket) do
    changeset =
      socket.assigns.footer_settings
      |> Site.change_footer_settings(params)
      |> Map.put(:action, :validate)

    {:noreply,
     socket
     |> assign(:footer_preview, Ecto.Changeset.apply_changes(changeset))
     |> assign(:footer_form, to_form(changeset))}
  end

  @impl true
  def handle_event("save_footer", %{"footer_setting" => params}, socket) do
    case Site.save_footer_settings(params) do
      {:ok, saved_footer} ->
        {:noreply,
         socket
         |> assign(:footer_settings, saved_footer)
         |> assign(:footer_preview, saved_footer)
         |> assign(:footer_form, to_form(Site.change_footer_settings(saved_footer)))
         |> put_flash(:info, "Footer settings saved and published across the website!")}

      {:error, changeset} ->
        {:noreply,
         socket
         |> assign(:footer_preview, Ecto.Changeset.apply_changes(changeset))
         |> assign(:footer_form, to_form(changeset))}
    end
  end

  @impl true
  def handle_event("reset_footer", _params, socket) do
    {:ok, reset_footer} = Site.reset_footer_settings()

    {:noreply,
     socket
     |> assign(:footer_settings, reset_footer)
     |> assign(:footer_preview, reset_footer)
     |> assign(:footer_form, to_form(Site.change_footer_settings(reset_footer)))
     |> put_flash(:info, "Footer settings restored to defaults.")}
  end

  @impl true
  def handle_event("validate_logo", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("save_logo", _params, socket) do
    uploaded =
      consume_uploaded_entries(socket, :site_logo, fn %{path: tmp_path}, entry ->
        {:ok, {File.read!(tmp_path), entry.client_name}}
      end)

    case uploaded do
      [{binary, client_name} | _] ->
        case Site.save_logo(binary, client_name) do
          {:ok, updated_footer} ->
            {:noreply,
             socket
             |> assign(:footer_settings, updated_footer)
             |> assign(:footer_preview, updated_footer)
             |> assign(:footer_form, to_form(Site.change_footer_settings(updated_footer)))
             |> put_flash(:info, "Restaurant logo uploaded and published across the website!")}

          {:error, _changeset} ->
            {:noreply, put_flash(socket, :error, "Could not save logo image. Please try again.")}
        end

      [] ->
        {:noreply, put_flash(socket, :error, "Please choose a logo image file to upload.")}
    end
  end

  @impl true
  def handle_event("remove_logo", _params, socket) do
    {:ok, updated_footer} = Site.remove_logo()

    {:noreply,
     socket
     |> assign(:footer_settings, updated_footer)
     |> assign(:footer_preview, updated_footer)
     |> assign(:footer_form, to_form(Site.change_footer_settings(updated_footer)))
     |> put_flash(:info, "Logo removed. Restored the default restaurant emblem.")}
  end

  @impl true
  def handle_event("cancel_upload", %{"ref" => ref, "upload" => upload_name}, socket) do
    upload_atom =
      case upload_name do
        "dish_image" -> :dish_image
        "replace_dish_image" -> :replace_dish_image
        "site_image" -> :site_image
        "story_image" -> :story_image
        "site_logo" -> :site_logo
      end

    {:noreply, cancel_upload(socket, upload_atom, ref)}
  end

  defp reload_orders(socket) do
    orders = Orders.list_orders(status: socket.assigns.selected_status)
    stream(socket, :orders, orders, reset: true)
  end

  defp maybe_insert_order(socket, order, opts) do
    selected = socket.assigns.selected_status

    if selected == "all" or selected == order.status do
      stream_insert(socket, :orders, order, opts)
    else
      socket
    end
  end

  defp format_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      translate_error({msg, opts})
    end)
    |> Enum.map(fn {field, msgs} -> "#{field}: #{Enum.join(msgs, ", ")}" end)
  end

  defp parse_zmw_to_ngwee(val) when is_binary(val) do
    case Float.parse(String.trim(val)) do
      {num, _} when num > 0 -> round(num * 100)
      _ -> 0
    end
  end

  defp parse_zmw_to_ngwee(_), do: 0

  defp parse_int(val, default) when is_binary(val) do
    case Integer.parse(String.trim(val)) do
      {num, _} when num > 0 -> num
      _ -> default
    end
  end

  defp parse_int(_, default), do: default

  defp parse_tags(str) when is_binary(str) do
    str
    |> String.split(",", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  defp parse_tags(_), do: []

  defp upload_error_to_string(:too_large), do: "File is too large (max 15 MB)"

  defp upload_error_to_string(:not_accepted),
    do: "Only JPG, PNG, WebP, GIF, or AVIF images are supported"

  defp upload_error_to_string(:too_many_files), do: "Too many images selected at once"
  defp upload_error_to_string(err), do: "Upload error: #{inspect(err)}"
end
