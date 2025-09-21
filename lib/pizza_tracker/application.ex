defmodule PizzaTracker.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      PizzaTrackerWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:pizza_tracker, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: PizzaTracker.PubSub},
      # Start a worker by calling: PizzaTracker.Worker.start_link(arg)
      # {PizzaTracker.Worker, arg},
      # Start to serve requests, typically the last entry
      PizzaTrackerWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PizzaTracker.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PizzaTrackerWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
