defmodule AppleRssReviewReader.Reviews.Schemas.Apps do
  use Ecto.Schema
  import Ecto.Changeset

  schema "apps" do
    field :app_id, :string
    field :name, :string
    field :developer, :string
    field :rating, :float
    field :description, :string
    field :icon_url, :string
    field :app_store_url, :string
  end

  @doc false
  def changeset(app, attrs) do
    app
    |> cast(attrs, [:app_id, :name, :developer, :rating, :description, :icon_url, :app_store_url])
    |> validate_required([:name, :developer])
    |> validate_number(:rating, greater_than_or_equal_to: 0, less_than_or_equal_to: 5)
    |> unique_constraint(:app_id)
  end
end
