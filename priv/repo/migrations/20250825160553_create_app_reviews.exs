defmodule AppleRssReviewReader.Repo.Migrations.CreateAppReviews do
  use Ecto.Migration

  def change do
    create table(:reviews) do
      add :title, :text
      add :content, :text
      add :rating, :integer
      add :author, :text
      add :review_link, :text
      add :app_id, :text
      add :review_id, :text
      add :reviewed_at, :utc_datetime

      timestamps()
    end

    create unique_index(:reviews, [:review_id, :app_id])
  end
end
