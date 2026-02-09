# Restaurant Menus API

Hi! Thanks for taking the time to review my submission. This is a PUBLIC JSON API for reading restaurant menus, built with **Rails 8.1** (API-only) and **PostgreSQL**.

I focused on keeping the code clean, tested, and easy to extend for future levels. Each level is built incrementally. Commits reflect that progression.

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

## Level 1: Menus with many MenuItems

### What I Built

- A `Menu` model with a `name` attribute (validated for presence, non-null at the DB level).
- A `MenuItem` model with `name` and `price`, belonging to a `Menu` (foreign key indexed).
- Three read-only endpoints: list menus, fetch a single menu, and list a menu's items.
- Full model and request specs for both resources.

### Data Model

**menus**

| Column       | Type       | Constraints |
|--------------|------------|-------------|
| `id`         | `bigint`   | Primary key |
| `name`       | `string`   | Not null    |
| `created_at` | `datetime` | Not null    |
| `updated_at` | `datetime` | Not null    |

**menu_items**

| Column       | Type           | Constraints                  |
|--------------|----------------|------------------------------|
| `id`         | `bigint`       | Primary key                  |
| `name`       | `string`       | Not null                     |
| `price`      | `decimal(10,2)`| Not null, >= 0               |
| `menu_id`    | `bigint`       | Not null, FK → menus, indexed|
| `created_at` | `datetime`     | Not null                     |
| `updated_at` | `datetime`     | Not null                     |

**Associations:** `Menu` has many `MenuItem`s (dependent: destroy).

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

#### `GET /menus/:menu_id/menu_items`

Returns all items for a given menu. Responds with `404` if the menu does not exist.

```json
[
  { "id": 1, "name": "Burger", "price": "9.0" },
  { "id": 2, "name": "Small Salad", "price": "5.0" }
]
```

### Test Coverage

- **Model specs** — for validations, associations and future domain specifics.
- **Request specs** — verifies response structure, attributes, empty states, and basic error handling.

### Key Decisions

- **API-only Rails** — no view layer overhead; this is purely a JSON service.
- **RSpec + FactoryBot + Faker** — provides expressive data-driven tests.
- **DatabaseCleaner** — ensures a clean slate between specs for reliable isolated tests.
- **Shoulda Matchers** — keeps model validations specs simple and readable.
- **Select-only queries** — controller queries explicitly select attributes, avoiding over-fetching columns.

---

## Level 2: Multiple Menus

### What I Built

- A `Restaurant` model with a `name` attribute (validated for presence, non-null at the DB level).
- `Menu` and `MenuItem` both belong to `Restaurant`.
- A `MenuEntry` join model enabling a many-to-many relationship between `Menu` and `MenuItem` — a `MenuItem` can appear on multiple `Menu`s within the same `Restaurant`.
- `MenuItem` names are unique per restaurant (validated at model and DB level via a unique index on `[restaurant_id, name]`).
- `MenuEntry` enforces uniqueness of a `MenuItem` on a given `Menu` (unique index on `[menu_id, menu_item_id]`).
- Read-only endpoints: list restaurants, show a restaurant, list menus, show a menu, and list a menu's items.
- Full model specs (associations, validations) and request specs for all resources.

### Data Model

**restaurants**

| Column       | Type       | Constraints |
|--------------|------------|-------------|
| `id`         | `bigint`   | Primary key |
| `name`       | `string`   | Not null    |
| `created_at` | `datetime` | Not null    |
| `updated_at` | `datetime` | Not null    |

**menus**

| Column          | Type       | Constraints                          |
|-----------------|------------|--------------------------------------|
| `id`            | `bigint`   | Primary key                          |
| `name`          | `string`   | Not null                             |
| `restaurant_id` | `bigint`  | Not null, FK → restaurants, indexed  |
| `created_at`    | `datetime` | Not null                             |
| `updated_at`    | `datetime` | Not null                             |

**menu_items**

| Column          | Type            | Constraints                                          |
|-----------------|-----------------|------------------------------------------------------|
| `id`            | `bigint`        | Primary key                                          |
| `name`          | `string`        | Not null, unique per restaurant                      |
| `price`         | `decimal(10,2)` | Not null, >= 0                                       |
| `restaurant_id` | `bigint`       | Not null, FK → restaurants, indexed                  |
| `created_at`    | `datetime`      | Not null                                             |
| `updated_at`    | `datetime`      | Not null                                             |

**menu_entries** (join table)

| Column         | Type       | Constraints                                                  |
|----------------|------------|--------------------------------------------------------------|
| `id`           | `bigint`   | Primary key                                                  |
| `menu_id`      | `bigint`   | Not null, FK → menus, indexed                                |
| `menu_item_id` | `bigint`   | Not null, FK → menu_items, indexed                           |
| `created_at`   | `datetime` | Not null                                                     |
| `updated_at`   | `datetime` | Not null                                                     |

Unique index on `[menu_id, menu_item_id]` prevents duplicate items on the same menu.

**Associations:**

- `Restaurant` has many `Menu`s and `MenuItem`s.
- `Menu` belongs to `Restaurant`, has many `MenuItem`s through `MenuEntry`.
- `MenuItem` belongs to `Restaurant`, has many `Menu`s through `MenuEntry`.
- `MenuEntry` belongs to both `Menu` and `MenuItem`.

### Endpoints

#### `GET /restaurants`

Returns a list of restaurants.

```json
[
  { "id": 1, "name": "Disfrutar" },
  { "id": 2, "name": "Asador Etxebarri" }
]
```

#### `GET /restaurants/:id`

Returns a single restaurant. Responds with `404` if it does not exist.

```json
{ "id": 1, "name": "Disfrutar" }
```

#### `GET /menus`

Returns a list of menus.

```json
[
  { "id": 1, "name": "lunch", "restaurant_id": 1 },
  { "id": 2, "name": "dinner", "restaurant_id": 1 }
]
```

#### `GET /menus/:id`

Returns a single menu. Responds with `404` if it does not exist.

```json
{ "id": 1, "name": "lunch" }
```

#### `GET /menus/:menu_id/menu_items`

Returns all items on a given menu (resolved through `menu_entries`). Responds with `404` if the menu does not exist.

```json
[
  { "id": 1, "name": "Burger", "price": "9.0" },
  { "id": 2, "name": "Small Salad", "price": "5.0" }
]
```

## Tech Stack

| Concern         | Library / Tool               |
|-----------------|------------------------------|
| Framework       | Rails 8.1.2 (API-only)       |
| Language        | Ruby 3.3.10                  |
| Database        | PostgreSQL                   |
| Testing         | RSpec, FactoryBot, Faker     |
| Deployment      | Docker, Kamal                |