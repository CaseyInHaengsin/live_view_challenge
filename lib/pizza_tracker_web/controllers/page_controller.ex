defmodule PizzaTrackerWeb.PageController do
  use PizzaTrackerWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
