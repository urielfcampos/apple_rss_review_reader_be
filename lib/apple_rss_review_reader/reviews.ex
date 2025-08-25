defmodule AppleRssReviewReader.Reviews do
  alias AppleRssReviewReader.Reviews.Schemas
  alias AppleRssReviewReader.Repo

  import Ecto.Query

  def get_reviews(attrs) do
    from(r in Schemas.Reviews)
    |> filter(attrs)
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
end
