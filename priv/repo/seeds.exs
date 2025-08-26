# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     AppleRssReviewReader.Repo.insert!(%AppleRssReviewReader.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias AppleRssReviewReader.Repo
alias AppleRssReviewReader.Reviews.Schemas.Apps

# Create sample apps
apps_data = [
  %{
    app_id: "310633997",
    name: "WhatsApp Messenger",
    developer: "WhatsApp Inc.",
    rating: 4.1,
    description:
      "Simple. Reliable. Secure. — WhatsApp from Facebook is a FREE messaging and video calling app.",
    icon_url:
      "https://is1-ssl.mzstatic.com/image/thumb/Purple126/v4/b5/a0/50/b5a05019-611d-6b64-dc25-1b8e77ff346e/AppIcon-0-0-1x_U007emarketing-0-0-0-7-0-0-sRGB-0-0-0-GLES2_U002c0-512MB-85-220-0-0.png/460x0w.webp",
    app_store_url: "https://apps.apple.com/us/app/whatsapp-messenger/id310633997"
  },
  %{
    app_id: "389801252",
    name: "Instagram",
    developer: "Instagram, Inc.",
    rating: 3.2,
    description:
      "Bringing you closer to the people and things you love. — Instagram from Facebook",
    icon_url:
      "https://is1-ssl.mzstatic.com/image/thumb/Purple126/v4/c8/6f/ba/c86fbaaa-b2a6-0c13-7d67-b3ad0bb6b004/ProductionAppIcon-0-0-1x_U007emarketing-0-0-0-7-0-0-sRGB-0-0-0-GLES2_U002c0-512MB-85-220-0-0.png/460x0w.webp",
    app_store_url: "https://apps.apple.com/us/app/instagram/id389801252"
  },
  %{
    app_id: "324684580",
    name: "Spotify: Music and Podcasts",
    developer: "Spotify AB",
    rating: 4.8,
    description: "Spotify is a digital music service that gives you access to millions of songs.",
    icon_url:
      "https://is1-ssl.mzstatic.com/image/thumb/Purple126/v4/7b/80/c8/7b80c84e-1fee-603c-f013-3d89e1bf5e83/AppIcon-0-0-1x_U007emarketing-0-0-0-7-0-0-sRGB-0-0-0-GLES2_U002c0-512MB-85-220-0-0.png/460x0w.webp",
    app_store_url: "https://apps.apple.com/us/app/spotify-music-and-podcasts/id324684580"
  },
  %{
    app_id: "368677368",
    name: "Uber",
    developer: "Uber Technologies, Inc.",
    rating: 3.9,
    description:
      "Request a ride, hop in, and go. Or, drive when you want and earn extra cash. Whatever you're up for, we've got you covered.",
    icon_url:
      "https://is1-ssl.mzstatic.com/image/thumb/Purple126/v4/1c/b3/8e/1cb38e12-2e9d-3349-8c99-fb12c20b6b8a/AppIcon-0-0-1x_U007emarketing-0-0-0-7-0-0-sRGB-0-0-0-GLES2_U002c0-512MB-85-220-0-0.png/460x0w.webp",
    app_store_url: "https://apps.apple.com/us/app/uber/id368677368"
  },
  %{
    app_id: "835599320",
    name: "TikTok",
    developer: "TikTok Pte. Ltd.",
    rating: 4.5,
    description:
      "TikTok is THE destination for mobile videos. On TikTok, short-form videos are exciting, spontaneous, and genuine.",
    icon_url:
      "https://is1-ssl.mzstatic.com/image/thumb/Purple126/v4/c1/dd/8f/c1dd8f6a-13b3-85cf-7c5d-6d3eca2d5bad/AppIcon-0-0-1x_U007emarketing-0-0-0-7-0-0-sRGB-0-0-0-GLES2_U002c0-512MB-85-220-0-0.png/460x0w.webp",
    app_store_url: "https://apps.apple.com/us/app/tiktok/id835599320"
  }
]

Enum.each(apps_data, fn app_attrs ->
  case Repo.get_by(Apps, name: app_attrs.name) do
    nil ->
      %Apps{}
      |> Apps.changeset(app_attrs)
      |> Repo.insert!()
      |> IO.inspect(label: "Created app")

    existing_app ->
      IO.puts("App '#{app_attrs.name}' already exists with ID: #{existing_app.id}")
  end
end)

IO.puts("Seeding completed!")
