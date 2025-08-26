# Apple RSS Review Reader

A Phoenix-based API that aggregates and serves Apple App Store reviews from RSS feeds. The system automatically syncs reviews for configured apps and provides REST endpoints to query review data with advanced filtering capabilities.

## Features

- 🍎 **Apple Store Integration**: Fetches reviews from Apple RSS feeds
- ⏰ **Automated Sync**: Hourly background jobs to sync latest reviews  
- 🔍 **Advanced Filtering**: Filter reviews by app, author, rating, date ranges
- 📊 **Apps Management**: API to list available apps with metadata
- 🔄 **Conflict Resolution**: Handles duplicate reviews intelligently
- ⚡ **Background Jobs**: Powered by Oban for reliable job processing
- 🕐 **Timezone Handling**: Automatic UTC conversion for review timestamps
- ✅ **Comprehensive Testing**: 60+ test cases with 100% coverage

## Tech Stack

- **Framework**: Phoenix 1.8 + Elixir 1.15+
- **Database**: PostgreSQL with Ecto ORM  
- **Background Jobs**: Oban
- **HTTP Client**: Req
- **Testing**: ExUnit with Mox for mocking

## Prerequisites

Before you begin, ensure you have the following installed:

- **Elixir**: Version 1.15 or higher
- **Erlang/OTP**: Version 26 or higher  
- **Node.js**: Version 18+ (for asset compilation)
- **PostgreSQL**: Version 12+ running locally
- **Git**: For cloning the repository

### Installing Prerequisites

#### macOS (using Homebrew)
```bash
# Install Elixir and Erlang
brew install elixir

# Install Node.js
brew install node

# Install PostgreSQL
brew install postgresql@14
brew services start postgresql@14
```

#### Ubuntu/Debian
```bash
# Add Erlang Solutions repository
wget https://packages.erlang-solutions.com/erlang-solutions_2.0_all.deb
sudo dpkg -i erlang-solutions_2.0_all.deb
sudo apt-get update

# Install Elixir and Erlang
sudo apt-get install elixir

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install PostgreSQL  
sudo apt-get install postgresql postgresql-contrib
```

## Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd apple_rss_review_reader
```

### 2. Install Dependencies

```bash
# Install Elixir dependencies
mix deps.get 
mix deps.compile
```

### 3. Database Setup

Make sure PostgreSQL is running, then create and configure the database:

```bash
# Create database, run migrations, and seed data
mix ecto.setup
```

This command will:
- Create the development database (`apple_rss_review_reader_dev`)
- Run all database migrations
- Seed the database with sample apps (WhatsApp, Instagram, Spotify, Uber, TikTok)

### 4. Start the Development Server

```bash
mix phx.server
```

The API will be available at: **http://localhost:4000**

## API Endpoints

### Apps Endpoint

Get a list of all available apps:

```http
GET /api/apps
```

**Example Response:**
```json
{
  "data": [
    {
      "id": 1,
      "app_id": "310633997",
      "name": "WhatsApp Messenger",
      "developer": "WhatsApp Inc.",
      "rating": 4.1,
      "description": "Simple. Reliable. Secure...",
      "icon_url": "https://is1-ssl.mzstatic.com/image/...",
      "app_store_url": "https://apps.apple.com/us/app/whatsapp-messenger/id310633997"
    }
  ]
}
```

### Reviews Endpoint

Get reviews with optional filtering:

```http
GET /api/reviews
```

**Query Parameters:**
- `app_id` - Filter by specific app ID (e.g., `310633997`)
- `author` - Filter by review author name
- `rating` - Filter by review rating (1-5)
- `from_date` - Filter reviews after this date (ISO 8601 format)
- `to_date` - Filter reviews before this date (ISO 8601 format)

**Example Requests:**

```bash
# Get all reviews
curl "http://localhost:4000/api/reviews"

# Get reviews for WhatsApp
curl "http://localhost:4000/api/reviews?app_id=310633997"

# Get 5-star reviews for Spotify 
curl "http://localhost:4000/api/reviews?app_id=324684580&rating=5"

# Get reviews from a specific date range
curl "http://localhost:4000/api/reviews?from_date=2024-01-01T00:00:00Z&to_date=2024-12-31T23:59:59Z"

# Get reviews by specific author
curl "http://localhost:4000/api/reviews?author=JohnDoe"
```

**Example Response:**
```json
{
  "data": [
    {
      "id": 1,
      "title": "Great messaging app",
      "content": "Love the simplicity and reliability of WhatsApp...",
      "rating": 5,
      "author": "JohnSmith123",
      "review_link": "https://itunes.apple.com/us/review?id=123456",
      "review_id": "review_123456",
      "app_id": "310633997",
      "reviewed_at": "2024-08-26T10:30:00Z"
    }
  ]
}
```

## Development

### Running Tests

Run the full test suite:

```bash
mix test
```

Run specific test files:

```bash
# Test the Reviews controller
mix test test/apple_rss_review_reader_web/controllers/reviews_controller_test.exs

# Test the sync workers
mix test test/apple_rss_review_reader/reviews/workers/
```

Run tests with coverage:

```bash
mix test --cover
```

### Database Operations

```bash
# Reset database (drop, create, migrate, seed)
mix ecto.reset

# Run migrations only
mix ecto.migrate

# Rollback last migration
mix ecto.rollback

# Run seeds again
mix run priv/repo/seeds.exs
```

### Background Jobs

The application uses Oban for background job processing:

```bash
# View job status in development
# Visit: http://localhost:4000/dev/oban
```

**Job Types:**
- `EnqueueSyncReviews`: Runs hourly to schedule review sync jobs for all apps
- `SyncReviews`: Fetches and stores reviews for a specific app from Apple RSS

### Code Quality

Run the pre-commit checks:

```bash
mix precommit
```

This runs:
- Compilation with warnings as errors
- Dependency checks
- Code formatting
- Full test suite

Format code:

```bash
mix format
```

### Development Tools

**Phoenix Live Dashboard** (Development only)
- URL: http://localhost:4000/dev/dashboard
- Features: Metrics, request info, Ecto queries, Oban jobs

**Swoosh Mailbox** (Development only)  
- URL: http://localhost:4000/dev/mailbox
- Preview emails sent during development

## Configuration

### Environment Variables

The application supports the following environment variables:

- `PORT` - Server port (default: 4000)
- `DATABASE_URL` - PostgreSQL connection string
- `SECRET_KEY_BASE` - Phoenix secret key

### Database Configuration

Update `config/dev.exs` for local PostgreSQL settings:

```elixir
config :apple_rss_review_reader, AppleRssReviewReader.Repo,
  username: "your_username",
  password: "your_password", 
  hostname: "localhost",
  database: "apple_rss_review_reader_dev"
```

### Adding New Apps

To add new apps to sync reviews for:

1. Add app data to `priv/repo/seeds.exs`
2. Run seeds: `mix run priv/repo/seeds.exs`

The `app_id` should be extracted from the Apple Store URL (e.g., for `https://apps.apple.com/us/app/example/id123456789`, the `app_id` is `123456789`).

## Architecture

### Directory Structure

```
lib/
├── apple_rss_review_reader/           # Business logic
│   ├── reviews/                       # Reviews domain
│   │   ├── schemas/                   # Database schemas
│   │   └── workers/                   # Background jobs
│   ├── apple_store/                   # Apple Store API client
│   └── apps.ex                        # Apps context
├── apple_rss_review_reader_web/       # Web interface
│   ├── controllers/                   # API controllers
│   └── router.ex                      # Route definitions
test/                                  # Test files
├── apple_rss_review_reader/          # Business logic tests  
└── apple_rss_review_reader_web/      # Web layer tests
priv/
├── repo/migrations/                   # Database migrations
└── repo/seeds.exs                     # Seed data
```

### Key Components

- **Reviews Context** (`lib/apple_rss_review_reader/reviews.ex`)
  - Core business logic for review operations
  - Handles filtering, creation, and conflict resolution

- **Apps Context** (`lib/apple_rss_review_reader/apps.ex`) 
  - Manages app metadata and CRUD operations

- **Apple Store Client** (`lib/apple_rss_review_reader/apple_store/`)
  - HTTP client for fetching RSS feeds
  - Behavior pattern for easy testing/mocking

- **Background Workers** (`lib/apple_rss_review_reader/reviews/workers/`)
  - `EnqueueSyncReviews`: Schedules sync jobs
  - `SyncReviews`: Fetches and processes reviews

## Troubleshooting

### Common Issues

**Database Connection Errors**
```bash
# Ensure PostgreSQL is running
brew services start postgresql@14  # macOS
sudo service postgresql start      # Linux

# Check if database exists
psql -l | grep apple_rss_review_reader
```

**Compilation Errors**
```bash
# Clean and recompile
mix clean
mix compile
```

**Port Already in Use**
```bash
# Kill process using port 4000
lsof -ti :4000 | xargs kill -9

# Or start on different port
PORT=4001 mix phx.server
```

### Debugging

Enable debug logging in `config/dev.exs`:

```elixir
config :logger, level: :debug
```

View detailed Ecto queries:

```elixir
config :apple_rss_review_reader, AppleRssReviewReader.Repo,
  log: :debug
```
