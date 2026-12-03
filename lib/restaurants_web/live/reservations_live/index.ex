defmodule RestaurantsWeb.ReservationsLive.Index do
  use RestaurantsWeb, :live_view

  alias Restaurants.Reservations
  alias Restaurants.Reservations.Reservation

  @impl true
  def mount(_params, _session, socket) do
    today = Date.utc_today()

    default_attrs = %{
      "reservation_date" => Date.to_iso8601(today),
      "party_size" => "2",
      "reservation_time" => "19:00",
      "seating_area" => "main_dining"
    }

    changeset = Reservations.change_reservation(%Reservation{}, default_attrs)
    lookup_form = to_form(%{"confirmation_code" => "", "guest_email" => ""}, as: :lookup)

    {:ok,
     socket
     |> assign(:page_title, "Reserve a Table")
     |> assign(:active_tab, :book)
     |> assign(:seating_areas, Reservations.seating_area_details())
     |> assign(:time_slots, Reservations.time_slots())
     |> assign(:selected_time, "19:00")
     |> assign(:selected_seating, "main_dining")
     |> assign(:form_params, default_attrs)
     |> assign(:form, to_form(changeset))
     |> assign(:confirmed_reservation, nil)
     |> assign(:lookup_form, lookup_form)
     |> assign(:lookup_result, nil)
     |> assign(:lookup_searched?, false)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    date = Map.get(params, "date")
    party_size = Map.get(params, "party_size")
    time = Map.get(params, "time")

    if date || party_size || time do
      updated_params =
        socket.assigns.form_params
        |> maybe_put("reservation_date", date)
        |> maybe_put("party_size", party_size)
        |> maybe_put("reservation_time", valid_time_or_default(time))

      changeset = Reservations.change_reservation(%Reservation{}, updated_params)

      {:noreply,
       socket
       |> assign(:form_params, updated_params)
       |> assign(:selected_time, updated_params["reservation_time"])
       |> assign(:form, to_form(changeset))}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_event("switch_tab", %{"tab" => tab}, socket) do
    next_tab = if tab == "manage", do: :manage, else: :book
    {:noreply, assign(socket, :active_tab, next_tab)}
  end

  @impl true
  def handle_event("select_time", %{"time" => time}, socket) do
    updated_params = Map.put(socket.assigns.form_params, "reservation_time", time)

    changeset =
      %Reservation{}
      |> Reservations.change_reservation(updated_params)

    {:noreply,
     socket
     |> assign(:selected_time, time)
     |> assign(:form_params, updated_params)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("select_seating", %{"seating" => seating}, socket) do
    updated_params = Map.put(socket.assigns.form_params, "seating_area", seating)

    changeset =
      %Reservation{}
      |> Reservations.change_reservation(updated_params)

    {:noreply,
     socket
     |> assign(:selected_seating, seating)
     |> assign(:form_params, updated_params)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("validate", %{"reservation" => reservation_params}, socket) do
    merged = Map.merge(socket.assigns.form_params, reservation_params)

    changeset =
      %Reservation{}
      |> Reservations.change_reservation(merged)
      |> Map.put(:action, :validate)

    {:noreply,
     socket
     |> assign(:form_params, merged)
     |> assign(:selected_time, Map.get(merged, "reservation_time", socket.assigns.selected_time))
     |> assign(
       :selected_seating,
       Map.get(merged, "seating_area", socket.assigns.selected_seating)
     )
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("save", %{"reservation" => reservation_params}, socket) do
    merged = Map.merge(socket.assigns.form_params, reservation_params)

    case Reservations.create_reservation(merged) do
      {:ok, reservation} ->
        {:noreply,
         socket
         |> assign(:confirmed_reservation, reservation)
         |> put_flash(
           :info,
           "Table confirmed! Your confirmation code is #{reservation.confirmation_code}."
         )}

      {:error, changeset} ->
        {:noreply,
         socket
         |> assign(:form_params, merged)
         |> assign(:form, to_form(changeset))}
    end
  end

  @impl true
  def handle_event("book_another", _params, socket) do
    today = Date.utc_today()

    default_attrs = %{
      "reservation_date" => Date.to_iso8601(today),
      "party_size" => "2",
      "reservation_time" => "19:00",
      "seating_area" => "main_dining"
    }

    changeset = Reservations.change_reservation(%Reservation{}, default_attrs)

    {:noreply,
     socket
     |> assign(:confirmed_reservation, nil)
     |> assign(:selected_time, "19:00")
     |> assign(:selected_seating, "main_dining")
     |> assign(:form_params, default_attrs)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("lookup", %{"lookup" => params}, socket) do
    code = Map.get(params, "confirmation_code", "")
    email = Map.get(params, "guest_email", "")
    result = Reservations.lookup_reservation(code, email)

    {:noreply,
     socket
     |> assign(:lookup_form, to_form(params, as: :lookup))
     |> assign(:lookup_result, result)
     |> assign(:lookup_searched?, true)}
  end

  @impl true
  def handle_event("cancel_reservation", _params, socket) do
    case socket.assigns.lookup_result do
      %Reservation{} = reservation ->
        case Reservations.cancel_reservation(reservation) do
          {:ok, updated} ->
            {:noreply,
             socket
             |> assign(:lookup_result, updated)
             |> put_flash(
               :info,
               "Reservation #{updated.confirmation_code} has been cancelled."
             )}

          {:error, _changeset} ->
            {:noreply, put_flash(socket, :error, "Unable to cancel reservation right now.")}
        end

      nil ->
        {:noreply, socket}
    end
  end

  defp maybe_put(map, _key, nil), do: map
  defp maybe_put(map, _key, ""), do: map
  defp maybe_put(map, key, value), do: Map.put(map, key, value)

  defp valid_time_or_default(nil), do: nil

  defp valid_time_or_default(time) do
    if time in Reservations.time_slots(), do: time, else: "19:00"
  end
end
