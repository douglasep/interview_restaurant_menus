# Restaurant Menus API

Hi! Thanks for taking the time to review my submission. This is a JSON API for managing restaurant menus, built with **Rails 8.1** (API-only) and **PostgreSQL**.

I focused on keeping the code clean, tested, and easy to extend for future levels. Each level is built incrementally — commits reflect that progression.

---

## How to Run

### Prerequisites

- Ruby 3.3.10
- PostgreSQL

### Setup

```bash
bin/setup          # installs gems, creates & migrates the database
```

### Start the Server

```bash
bin/rails server   # http://localhost:3000
```

### Run Tests

```bash
bundle exec rspec
```

---

## Level 1: Menus

### What I Built

- A `Menu` model backed by PostgreSQL with a `name` attribute (validated for presence, non-null at the DB level).
- Two read-only endpoints: list all menus and fetch a single menu by ID.
- Full request and model specs.

### Data Model

| Column       | Type       | Constraints |
|--------------|------------|-------------|
| `id`         | `bigint`   | Primary key |
| `name`       | `string`   | Not null    |
| `created_at` | `datetime` | Not null    |
| `updated_at` | `datetime` | Not null    |

### Endpoints

#### `GET /menus`

Returns a simple list of menus.

```json
{
  [
    { "id": 1, "name": "lunch" },
    { "id": 2, "name": "dinner" }
  ]
}
```

#### `GET /menus/:id`

Returns a single menu. Responds with `404` if the menu does not exist.

```json
{ "id": 1, "name": "lunch" }
```

### Test Coverage

- **Model specs** — for validations, associations and future domain specifics.
- **Request specs** — verifies response structure, attributes, empty states, and basic error handling.

### Key Decisions

- **API-only Rails** — no view layer overhead; this is purely a JSON service.
- **RSpec + FactoryBot + Faker** — provides expressive data-driven tests.
- **DatabaseCleaner** — ensures a clean slate between specs for reliable isolated tests.
- **Shoulda Matchers** — keeps model validations specs simple and readable.
- **Select-only queries** — controller queries explicitly select `id` and `name`, avoiding over-fetching columns.

---

## Tech Stack

| Concern         | Library / Tool               |
|-----------------|------------------------------|
| Framework       | Rails 8.1.2 (API-only)       |
| Language        | Ruby 3.3.10                  |
| Database        | PostgreSQL                   |
| Testing         | RSpec, FactoryBot, Faker     |
| Deployment      | Docker, Kamal                |