defmodule Restaurants.Orders do
  @moduledoc """
  The Orders context for managing takeaway pickup, delivery, Mobile Money payments,
  kitchen order tracking, and real-time "Food is Ready" client notifications.
  """
  import Ecto.Query, warn: false

  alias Restaurants.Notifier
  alias Restaurants.Orders.PickupOrder
  alias Restaurants.Orders.PickupOrderItem
  alias Restaurants.Repo

  @tax_rate 0.085
  @kitchen_topic "orders:kitchen"

  @payment_method_details [
    %{
      key: "mtn_momo",
      label: "MTN MoMo",
      full_label: "MTN Mobile Money",
      prefixes: "096 / 076",
      badge_bg: "bg-[#FFCC00]/20 text-[#856404] dark:bg-[#FFCC00]/15 dark:text-[#FFD633]"
    },
    %{
      key: "airtel_money",
      label: "Airtel Money",
      full_label: "Airtel Money",
      prefixes: "097 / 077",
      badge_bg: "bg-[#E40000]/12 text-[#B91C1C] dark:bg-[#E40000]/20 dark:text-[#FCA5A5]"
    },
    %{
      key: "zamtel_kwacha",
      label: "Zamtel Kwacha",
      full_label: "Zamtel Kwacha",
      prefixes: "095 / 075",
      badge_bg: "bg-[#15803D]/15 text-[#166534] dark:bg-[#22C55E]/15 dark:text-[#86EFAC]"
    },
    %{
      key: "cash",
      label: "Pay Later",
      full_label: "Cash on Pickup / Delivery",
      prefixes: "Cash / POS",
      badge_bg: "bg-[#EFE8DC] text-[#57534E] dark:bg-[#26201B] dark:text-[#C7BEB1]"
    }
  ]

  def pickup_times, do: PickupOrder.pickup_times()
  def payment_method_details, do: @payment_method_details

  def subscribe_kitchen do
    Phoenix.PubSub.subscribe(Restaurants.PubSub, @kitchen_topic)
  end

  def subscribe_order(order_code) when is_binary(order_code) do
    Phoenix.PubSub.subscribe(Restaurants.PubSub, order_topic(order_code))
  end

  def subscribe_user_orders(user_id) when is_integer(user_id) do
    Phoenix.PubSub.subscribe(Restaurants.PubSub, user_orders_topic(user_id))
  end

  defp order_topic(order_code), do: "order:#{String.upcase(String.trim(order_code))}"
  defp user_orders_topic(user_id), do: "user_orders:#{user_id}"

  defp broadcast_order(event, %PickupOrder{} = order) do
    Phoenix.PubSub.broadcast(Restaurants.PubSub, @kitchen_topic, {event, order})
    Phoenix.PubSub.broadcast(Restaurants.PubSub, order_topic(order.order_code), {event, order})

    if is_integer(order.user_id) do
      Phoenix.PubSub.broadcast(
        Restaurants.PubSub,
        user_orders_topic(order.user_id),
        {event, order}
      )
    end

    order
  end

  def payment_method_label(key) do
    case Enum.find(@payment_method_details, &(&1.key == key)) do
      %{full_label: label} -> label
      nil -> "Mobile Money"
    end
  end

  def status_label("awaiting_payment"), do: "Awaiting Mobile Payment"
  def status_label("received"), do: "Order Received"
  def status_label("preparing"), do: "Kitchen Preparing"
  def status_label("ready"), do: "Food is Ready!"
  def status_label("completed"), do: "Completed"
  def status_label("cancelled"), do: "Cancelled"
  def status_label(other), do: String.capitalize(to_string(other))

  def mobile_money?(method), do: method in PickupOrder.mobile_money_methods()

  @doc """
  Detects the Zambian mobile money network from a phone number prefix, or returns nil.
  """
  def detect_mobile_provider(phone) when is_binary(phone) do
    digits = String.replace(phone, ~r/[\s\-\(\)\+]/, "")

    local =
      cond do
        String.starts_with?(digits, "260") -> String.slice(digits, 3, 2)
        String.starts_with?(digits, "0") -> String.slice(digits, 1, 2)
        true -> String.slice(digits, 0, 2)
      end

    case local do
      p when p in ["96", "76"] -> "mtn_momo"
      p when p in ["97", "77"] -> "airtel_money"
      p when p in ["95", "75"] -> "zamtel_kwacha"
      _ -> nil
    end
  end

  def detect_mobile_provider(_), do: nil

  @doc """
  Formats a Zambian mobile number cleanly as `+260 XX XXX XXXX`.
  """
  def format_zambian_phone(nil), do: nil

  def format_zambian_phone(phone) when is_binary(phone) do
    digits = String.replace(phone, ~r/[\s\-\(\)\+]/, "")

    nine_digits =
      cond do
        String.starts_with?(digits, "260") and String.length(digits) == 12 ->
          String.slice(digits, 3, 9)

        String.starts_with?(digits, "0") and String.length(digits) == 10 ->
          String.slice(digits, 1, 9)

        String.length(digits) == 9 ->
          digits

        true ->
          nil
      end

    case nine_digits do
      <<p::binary-size(2), a::binary-size(3), b::binary-size(4)>> ->
        "+260 #{p} #{a} #{b}"

      _ ->
        phone
    end
  end

  @doc """
  Calculates subtotal, tax, and total in ngwee (cents) for a list of `%{item: %MenuItem{}, quantity: integer}` entries.
  """
  def calculate_totals(cart_entries) when is_list(cart_entries) do
    subtotal =
      Enum.reduce(cart_entries, 0, fn %{item: item, quantity: qty}, acc ->
        acc + item.price_cents * qty
      end)

    tax = round(subtotal * @tax_rate)
    total = subtotal + tax

    %{subtotal_cents: subtotal, tax_cents: tax, total_cents: total}
  end

  @doc """
  Returns a changeset for validating pickup / delivery checkout fields.
  """
  def change_pickup_order(%PickupOrder{} = order, attrs \\ %{}) do
    PickupOrder.changeset(order, attrs)
  end

  @doc """
  Lists all food orders with items preloaded, optionally filtered by status.
  """
  def list_orders(opts \\ []) do
    status = Keyword.get(opts, :status, "all")

    PickupOrder
    |> maybe_filter_status(status)
    |> order_by([o], desc: o.inserted_at, desc: o.id)
    |> preload(:items)
    |> Repo.all()
  end

  defp maybe_filter_status(query, nil), do: query
  defp maybe_filter_status(query, ""), do: query
  defp maybe_filter_status(query, "all"), do: query
  defp maybe_filter_status(query, status), do: where(query, [o], o.status == ^status)

  @doc """
  Returns summary statistics for the Kitchen / Admin dashboard.
  """
  def order_stats do
    orders = Repo.all(PickupOrder)

    %{
      total_count: length(orders),
      active_count:
        Enum.count(orders, &(&1.status in ["awaiting_payment", "received", "preparing"])),
      ready_count: Enum.count(orders, &(&1.status == "ready")),
      paid_total_cents:
        orders
        |> Enum.filter(&(&1.payment_status == "paid" and &1.status != "cancelled"))
        |> Enum.reduce(0, &(&1.total_cents + &2))
    }
  end

  @doc """
  Lists all orders belonging to a specific customer, newest first, with items preloaded.
  """
  def list_orders_for_user(user_id) when is_integer(user_id) do
    PickupOrder
    |> where([o], o.user_id == ^user_id)
    |> order_by([o], desc: o.inserted_at, desc: o.id)
    |> preload(:items)
    |> Repo.all()
  end

  @doc """
  Looks up an order by its `PK-XXXX` order code ONLY if it belongs to `user_id`.
  """
  def get_user_order_by_code(user_id, code) when is_integer(user_id) and is_binary(code) do
    clean = code |> String.trim() |> String.upcase()

    if clean == "" do
      nil
    else
      PickupOrder
      |> where([o], o.user_id == ^user_id and o.order_code == ^clean)
      |> preload(:items)
      |> Repo.one()
    end
  end

  def get_user_order_by_code(_, _), do: nil

  @doc """
  Looks up an order by its `PK-XXXX` order code (case-insensitive) with items preloaded.
  """
  def get_order_by_code(code) when is_binary(code) do
    clean = code |> String.trim() |> String.upcase()

    if clean == "" do
      nil
    else
      PickupOrder
      |> where([o], o.order_code == ^clean)
      |> preload(:items)
      |> Repo.one()
    end
  end

  def get_order_by_code(_), do: nil

  @doc """
  Creates a food order along with its line items inside a database transaction.
  Accepts optional `opts` such as `[user_id: user.id]` to bind ownership programmatically.
  """
  def create_pickup_order(attrs, cart_entries, opts \\ []) when is_list(cart_entries) do
    user_id = Keyword.get(opts, :user_id)

    if cart_entries == [] do
      changeset =
        %PickupOrder{}
        |> PickupOrder.changeset(attrs)
        |> Ecto.Changeset.add_error(:base, "Please add at least one dish to your order")

      {:error, changeset}
    else
      totals = calculate_totals(cart_entries)
      order_code = generate_order_code()

      payment_method =
        Map.get(attrs, "payment_method") || Map.get(attrs, :payment_method) || "mtn_momo"

      {payment_status, order_status, payment_ref} =
        if mobile_money?(payment_method) do
          {"awaiting_pin", "awaiting_payment", generate_payment_reference()}
        else
          {"pay_on_pickup", "received", nil}
        end

      order_struct = %PickupOrder{
        user_id: user_id,
        order_code: order_code,
        status: order_status,
        payment_status: payment_status,
        payment_reference: payment_ref,
        subtotal_cents: totals.subtotal_cents,
        tax_cents: totals.tax_cents,
        total_cents: totals.total_cents
      }

      changeset =
        order_struct
        |> PickupOrder.changeset(attrs)
        |> normalize_payment_phone_change()

      if changeset.valid? do
        result =
          Repo.transaction(fn ->
            case Repo.insert(changeset) do
              {:ok, order} ->
                items =
                  Enum.map(cart_entries, fn %{item: item, quantity: qty} ->
                    %PickupOrderItem{pickup_order_id: order.id}
                    |> PickupOrderItem.changeset(%{
                      menu_item_id: item.id,
                      item_name: item.name,
                      unit_price_cents: item.price_cents,
                      quantity: qty
                    })
                    |> Repo.insert!()
                  end)

                %{order | items: items}

              {:error, failed_changeset} ->
                Repo.rollback(failed_changeset)
            end
          end)

        case result do
          {:ok, order} -> {:ok, broadcast_order(:order_created, order)}
          error -> error
        end
      else
        {:error, %{changeset | action: :insert}}
      end
    end
  end

  @doc """
  Marks a Mobile Money order as paid once the customer approves the prompt on their mobile number.
  """
  def confirm_mobile_money_payment(%PickupOrder{} = order) do
    order
    |> Ecto.Changeset.change(
      payment_status: "paid",
      status: "preparing",
      alert_dismissed_status: nil
    )
    |> Repo.update()
    |> case do
      {:ok, updated} ->
        updated = Repo.preload(updated, :items)
        {:ok, broadcast_order(:order_updated, updated)}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Updates the kitchen status of an order (e.g. `"preparing"`, `"completed"`).
  """
  def update_order_status(%PickupOrder{} = order, status)
      when status in ~w(awaiting_payment received preparing ready completed) do
    order
    |> Ecto.Changeset.change(status: status, alert_dismissed_status: nil)
    |> Repo.update()
    |> case do
      {:ok, updated} ->
        updated = Repo.preload(updated, :items)
        {:ok, broadcast_order(:order_updated, updated)}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Marks an order as READY, records notification timestamps & message, sends an email
  via Swoosh, and broadcasts a live PubSub alert to the client's browser.
  """
  def mark_order_ready_and_notify(%PickupOrder{} = order, custom_message \\ nil) do
    order = Repo.preload(order, :items)
    now = DateTime.utc_now() |> DateTime.truncate(:second)

    message =
      case custom_message do
        msg when is_binary(msg) and byte_size(msg) > 0 -> String.trim(msg)
        _ -> Notifier.default_ready_message(order)
      end

    order
    |> Ecto.Changeset.change(
      status: "ready",
      ready_at: order.ready_at || now,
      client_notified_at: now,
      ready_message: message,
      alert_dismissed_status: nil
    )
    |> Repo.update()
    |> case do
      {:ok, updated} ->
        updated = Repo.preload(updated, :items)
        _ = Notifier.deliver_order_ready(updated)
        {:ok, broadcast_order(:order_updated, updated)}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Cancels an order with a required reason explaining why it was cancelled,
  notifies the customer via Swoosh email, and broadcasts a live PubSub update.
  """
  def cancel_order_with_reason(%PickupOrder{} = order, reason) when is_binary(reason) do
    trimmed = String.trim(reason)

    if String.length(trimmed) < 3 do
      changeset =
        order
        |> Ecto.Changeset.change()
        |> Ecto.Changeset.add_error(
          :cancellation_reason,
          "please provide a reason (at least 3 characters)"
        )

      {:error, changeset}
    else
      now = DateTime.utc_now() |> DateTime.truncate(:second)
      order = Repo.preload(order, :items)

      order
      |> Ecto.Changeset.change(
        status: "cancelled",
        cancellation_reason: trimmed,
        cancelled_at: now,
        alert_dismissed_status: nil
      )
      |> Repo.update()
      |> case do
        {:ok, updated} ->
          updated = Repo.preload(updated, :items)
          _ = Notifier.deliver_order_cancelled(updated)
          {:ok, broadcast_order(:order_updated, updated)}

        {:error, changeset} ->
          {:error, changeset}
      end
    end
  end

  def cancel_order_with_reason(%PickupOrder{} = order, _) do
    cancel_order_with_reason(order, "")
  end

  @doc """
  Persists that the customer has closed the notification banner for the given order status
  so it does not reappear on subsequent navigations, reloads, or other tabs.
  """
  def dismiss_order_alert(user_id, order_code, status)
      when is_integer(user_id) and is_binary(order_code) and is_binary(status) do
    case get_user_order_by_code(user_id, order_code) do
      nil ->
        {:error, :not_found}

      order ->
        order
        |> Ecto.Changeset.change(alert_dismissed_status: status)
        |> Repo.update()
        |> case do
          {:ok, updated} ->
            Phoenix.PubSub.broadcast(
              Restaurants.PubSub,
              user_orders_topic(user_id),
              {:order_alert_dismissed, updated}
            )

            {:ok, updated}

          {:error, changeset} ->
            {:error, changeset}
        end
    end
  end

  def dismiss_order_alert(_, _, _), do: {:error, :invalid}

  @doc """
  Permanently deletes an order (and its line items) and broadcasts `:order_deleted`.
  """
  def delete_order(%PickupOrder{} = order) do
    case Repo.delete(order) do
      {:ok, deleted} ->
        {:ok, broadcast_order(:order_deleted, deleted)}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Fetches a pickup order with items preloaded.
  """
  def get_pickup_order!(id) do
    PickupOrder
    |> Repo.get!(id)
    |> Repo.preload(:items)
  end

  defp normalize_payment_phone_change(changeset) do
    case Ecto.Changeset.get_field(changeset, :payment_phone) do
      phone when is_binary(phone) and phone != "" ->
        Ecto.Changeset.put_change(changeset, :payment_phone, format_zambian_phone(phone))

      _ ->
        changeset
    end
  end

  defp generate_order_code do
    digits = :rand.uniform(8999) + 1000
    "PK-#{digits}"
  end

  defp generate_payment_reference do
    digits = :rand.uniform(899_999) + 100_000
    "MM-#{digits}"
  end
end
