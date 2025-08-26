defmodule AppleRssReviewReader.Repo.Migrations.AddAppIdToApps do
  use Ecto.Migration

  def change do
    alter table(:apps) do
      add :app_id, :string
    end

    create unique_index(:apps, [:app_id])
  end
end
