defmodule AppleRssReviewReader.Reviews do
  @moduledoc """
  A module for managing reviews.

  It contains the context for the reviews feature, including querying and manipulating review data.
  """
  alias AppleRssReviewReader.Reviews.Schemas
  alias AppleRssReviewReader.Repo

  import Ecto.Query

  def get_reviews(attrs) do
    from(r in Schemas.Reviews)
    |> filter(attrs)
    |> sort_by(%{reviewed_at: :desc})
  end

  @spec create_review(any()) :: any()
  def create_review(attrs) do
    %Schemas.Reviews{}
    |> Schemas.Reviews.changeset(attrs)
    |> Repo.insert(on_conflict: :replace_all, conflict_target: [:review_id, :app_id])
  end

  def update_review(review, attrs) do
    review
    |> Schemas.Reviews.changeset(attrs)
    |> Repo.update()
  end

  def delete_review(review) do
    Repo.delete(review)
  end

  defp filter(query, filters) do
    Enum.reduce(filters, query, fn
      {:app_id, app_id}, query_acc ->
        from r in query_acc, where: r.app_id == ^app_id

      {:min_rating, min_rating}, query_acc ->
        from r in query_acc, where: r.rating >= ^min_rating

      {:max_rating, max_rating}, query_acc ->
        from r in query_acc, where: r.rating <= ^max_rating

      {:author, author}, query_acc ->
        from r in query_acc, where: r.author == ^author

      {:reviewed_after, datetime}, query_acc ->
        from r in query_acc, where: r.reviewed_at > ^datetime

      {:reviewed_before, datetime}, query_acc ->
        from r in query_acc, where: r.reviewed_at < ^datetime

      _, query_acc ->
        query_acc
    end)
  end

  defp sort_by(query, sort_fields) do
    Enum.reduce(sort_fields, query, fn
      {field, order}, query_acc ->
        from r in query_acc, order_by: [{^order, field(r, ^field)}]
    end)
  end
end
