defmodule AppleRssReviewReader.Repo.Migrations.CreateApps do
  use Ecto.Migration

  def change do
    create table(:apps) do
      add :name, :string, null: false
      add :developer, :string, null: false
      add :rating, :float
      add :description, :text
      add :icon_url, :string
      add :app_store_url, :string
    end

    create unique_index(:apps, [:name])
  end
end
