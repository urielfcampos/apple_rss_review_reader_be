defmodule AppleRssReviewReaderWeb.AppsJSON do
  @moduledoc """
  JSON rendering for apps.
  """

  @doc """
  Renders a list of apps.
  """
  def index(%{apps: apps}) do
    %{data: for(app <- apps, do: render_one("app.json", app))}
  end

  defp render_one("app.json", app) do
    %{
      id: app.id,
      app_id: app.app_id,
      name: app.name,
      developer: app.developer,
      rating: app.rating,
      description: app.description,
      icon_url: app.icon_url,
      app_store_url: app.app_store_url
    }
  end
end
