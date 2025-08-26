defmodule AppleRssReviewReader.Apps do
  @moduledoc """
  A module for managing apps.

  It contains the context for the apps feature, including querying app data.
  """
  alias AppleRssReviewReader.Reviews.Schemas.Apps
  alias AppleRssReviewReader.Repo

  import Ecto.Query

  @doc """
  Returns the list of all apps.

  ## Examples

      iex> list_apps()
      [%Apps{}, ...]

  """
  def list_apps do
    from(a in Apps, order_by: [asc: a.name])
    |> Repo.all()
  end

  @doc """
  Gets a single app by id.

  Raises `Ecto.NoResultsError` if the App does not exist.

  ## Examples

      iex> get_app!(123)
      %Apps{}

      iex> get_app!(456)
      ** (Ecto.NoResultsError)

  """
  def get_app!(id), do: Repo.get!(Apps, id)

  @doc """
  Creates an app.

  ## Examples

      iex> create_app(%{field: value})
      {:ok, %Apps{}}

      iex> create_app(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_app(attrs \\ %{}) do
    %Apps{}
    |> Apps.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an app.

  ## Examples

      iex> update_app(app, %{field: new_value})
      {:ok, %Apps{}}

      iex> update_app(app, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_app(%Apps{} = app, attrs) do
    app
    |> Apps.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an app.

  ## Examples

      iex> delete_app(app)
      {:ok, %Apps{}}

      iex> delete_app(app)
      {:error, %Ecto.Changeset{}}

  """
  def delete_app(%Apps{} = app) do
    Repo.delete(app)
  end
end
