# PizzaTracker

## Setup

```bash
mix deps.get
mix deps.compile
mix phx.server
```

Visit http://localhost:4000 to verify it's working.

---

## Challenge 1: Interactive Counter

Let's build a counter.

**Goal:** Create a LiveView with a counter that increments and decrements

### Part A: Static Display

Create file: `lib/pizza_tracker_web/live/counter_live.ex`

```elixir
defmodule PizzaTrackerWeb.CounterLive do
  use PizzaTrackerWeb, :live_view

  def mount(_params, _session, socket) do
    # TODO: Assign count to socket with initial value 0
  end

  def render(assigns) do
    ~H"""
    <div>
      <h1>Count: <%= @count %></h1>
    </div>
    """
  end
end
```

Add route to `router.ex` in the live scope:

```elixir
live "/counter", CounterLive
```

### Part B: Make It Interactive

Add buttons and handle the events:

```html
<!-- Add these buttons to your render -->
<button phx-click="increment">+1</button>
<button phx-click="decrement">-1</button>
```

Handle the events:

```elixir
def handle_event("increment", _params, socket) do
  # TODO: Increase count by 1
end

def handle_event("decrement", _params, socket) do
  # TODO: Decrease count by 1 (but don't go below 0)
end
```

<details>
<summary>Need help?</summary>

```elixir
def handle_event("increment", _params, socket) do
  {:noreply, assign(socket, count: socket.assigns.count + 1)}
end

def handle_event("decrement", _params, socket) do
  {:noreply, socket |> assign(count: max(0, socket.assigns.count - 1))}
end
```

</details>

---

## Challenge 2: Pizza Order Form (15 min)

Transform the counter into a pizza ordering system with a form.

**Goal:** Add a form that takes a name and pizza type, validates input, and tracks orders

### Requirements:

1. Replace the counter with pizza order tracking
2. Add a form with:
   - Text input for name
   - Dropdown for pizza type (Pepperoni, Cheese, Hawaiian)
3. Show validation feedback as they type
4. Display order confirmation when submitted

### Starting Point:

Update your mount function:

```elixir
def mount(_params, _session, socket) do
  {:ok,
   socket
   |> assign(orders: [])
   |> assign(name: "")
   |> assign(pizza_type: "pepperoni")
   |> assign(error: nil)}
end
```

Add this form to your render:

```html
<form phx-submit="order_pizza" phx-change="validate">
  <input type="text" name="name" value="{@name}" placeholder="Your name" />

  <select name="pizza_type" value="{@pizza_type}">
    <option value="pepperoni">Pepperoni</option>
    <option value="cheese">Cheese</option>
    <option value="hawaiian">Hawaiian</option>
  </select>

  <button type="submit">Order Pizza</button>
</form>

<!-- Show error if present -->
<%= if @error do %>
<p style="color: red;"><%= @error %></p>
<% end %>

<!-- Show orders -->
<ul>
  <%= for order <- @orders do %>
  <li><%= order.name %> ordered <%= order.pizza_type %></li>
  <% end %>
</ul>
```

Now implement the handlers:

```elixir
def handle_event("validate", %{"name" => name, "pizza_type" => type}, socket) do
  # TODO: Update the form state and check if name is empty
end

def handle_event("order_pizza", %{"name" => name, "pizza_type" => type}, socket) do
  # TODO:
  # - If name is empty, set an error
  # - Otherwise, add order to the list and clear the form
end
```

<details>
<summary>Need help?</summary>

```elixir
def handle_event("validate", %{"name" => name, "pizza_type" => type}, socket) do
  error = if name == "", do: "Name is required", else: nil

  {:noreply,
   socket
   |> assign(name: name)
   |> assign(pizza_type: type)
   |> assign(error: error)}
end

def handle_event("order_pizza", %{"name" => name, "pizza_type" => type}, socket) do
  if name == "" do
    {:noreply, assign(socket, error: "Name is required")}
  else
    order = %{name: name, pizza_type: type}
    {:noreply,
     socket
     |> update(:orders, &[order | &1])
     |> assign(name: "")
     |> assign(error: nil)}
  end
end
```

</details>

---

## Bonus: Real-Time Orders (If Time Allows)

Make orders visible to everyone in real-time.

Add to your mount:

```elixir
PizzaTrackerWeb.Endpoint.subscribe("pizza:orders")
```

Broadcast in your order handler:

```elixir
PizzaTrackerWeb.Endpoint.broadcast("pizza:orders", "new_order", order)
```

Handle incoming broadcasts:

```elixir
def handle_info(%{event: "new_order", payload: order}, socket) do
  {:noreply, update(socket, :orders, &[order | &1])}
end
```

Test by opening multiple browser windows.

---

## Getting Help

1. Check the browser console for JavaScript errors
2. Check your terminal for Elixir compilation errors
3. Event names must match exactly between HTML and handlers
4. Make sure your route is added to router.ex

That should get you started.
