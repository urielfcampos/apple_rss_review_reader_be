defmodule AppleRssReviewReader.Reviews.Schemas.Reviews do
  @moduledoc """
  Schema for the reviews table.

  It's used to store the reviews from the Apple Store RSS feed.
  """

  use Ecto.Schema
  import Ecto.Changeset

  schema "reviews" do
    field :title, :string
    field :content, :string
    field :rating, :integer
    field :author, :string
    field :review_link, :string
    field :app_id, :string
    field :review_id, :string
    field :reviewed_at, :utc_datetime

    timestamps()
  end

  def changeset(review, attrs) do
    review
    |> cast(attrs, [
      :title,
      :content,
      :rating,
      :author,
      :review_link,
      :app_id,
      :review_id,
      :reviewed_at
    ])
    |> validate_required([
      :title,
      :content,
      :rating,
      :author,
      :review_link,
      :app_id,
      :review_id,
      :reviewed_at
    ])
    |> unique_constraint(:review_id, name: :reviews_review_id_app_id_index)
  end
end
