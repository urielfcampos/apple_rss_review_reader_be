defmodule AppleRssReviewReaderWeb.AppsController do
  @moduledoc """
  A controller for listing apps.

  It handles the HTTP requests related to apps, such as fetching and displaying a list of available apps.
  """
  use AppleRssReviewReaderWeb, :controller

  alias AppleRssReviewReader.Apps

  @doc """
  Lists all apps available in the system.
  """
  def index(conn, _params) do
    apps = Apps.list_apps()
    render(conn, :index, apps: apps)
  end
end
