# DeskMate

**Find your space. Book your productivity.**

DeskMate is a workspace booking platform designed to connect people looking for productive workspaces with businesses that offer desks, private offices, and meeting rooms.

The platform allows workspace owners to register their locations and manage available spaces, while customers can discover workspaces and make reservations.

This project focuses on designing and implementing the relational database using PostgreSQL.

## Project Overview

DeskMate is designed around three main user roles:

- **Customer:** Discovers workspaces and books available spaces.
- **Workspace Owner:** Registers and manages workspaces and their bookable rooms.
- **Administrator:** Oversees platform activities and verifies registered workspaces.

### Core Features

1. Workspace registration and management.
2. Bookable room and desk management.
3. Customer reservation management.
4. Payment transaction tracking.
5. Customer reviews and ratings.
6. Workspace verification.

## Technology Stack

- **Database:** PostgreSQL
- **Language:** SQL
- **Database Management:** pgAdmin 4

## Database Structure

The database consists of six related tables:

| Table | Description |
|---|---|
| `users` | Stores customers, workspace owners, and administrators. |
| `workspaces` | Stores workspace locations and ownership information. |
| `rooms` | Stores individual bookable spaces within workspaces. |
| `bookings` | Stores customer reservations. |
| `payments` | Tracks payment transactions associated with bookings. |
| `reviews` | Stores customer ratings and feedback for bookings. |

## Entity Relationships

The database uses primary keys and foreign keys to maintain relationships between entities.

### Relationships

| Relationship | Cardinality | Description |
|---|---|---|
| Users → Workspaces | One-to-Many | One owner can register multiple workspaces. |
| Workspaces → Rooms | One-to-Many | One workspace can contain multiple rooms. |
| Users → Bookings | One-to-Many | One customer can make multiple bookings. |
| Rooms → Bookings | One-to-Many | One room can have multiple bookings over time. |
| Bookings → Payments | One-to-Many | One booking can have multiple payment attempts. |
| Bookings → Reviews | One-to-Zero-or-One | A booking can have at most one review. |

### Relationship Flow

```text
USERS
  |
  | 1:N (Owner)
  |
WORKSPACES
  |
  | 1:N
  |
ROOMS
  |
  | 1:N
  |
BOOKINGS
  |             |
  | 1:N         | 1:0..1
  |             |
PAYMENTS      REVIEWS

USERS
  |
  | 1:N (Customer)
  |
BOOKINGS
```

## Table Details

### 1. Users

Stores all registered platform users.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | Primary Key, Identity |
| full_name | VARCHAR(100) | NOT NULL |
| email | VARCHAR(255) | NOT NULL, UNIQUE |
| password_hash | TEXT | NOT NULL |
| role | VARCHAR(20) | NOT NULL, DEFAULT 'customer' |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

**Allowed roles:** `customer`, `owner`, `admin`.

### 2. Workspaces

Stores workspace locations registered by owners.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | Primary Key, Identity |
| owner_id | BIGINT | Foreign Key, NOT NULL |
| name | VARCHAR(150) | NOT NULL |
| description | TEXT | Optional |
| address | VARCHAR(255) | NOT NULL |
| city | VARCHAR(100) | NOT NULL |
| country | VARCHAR(100) | NOT NULL, DEFAULT 'Ethiopia' |
| is_verified | BOOLEAN | NOT NULL, DEFAULT FALSE |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

**Foreign Key:** `owner_id` references `users(id)`.

### 3. Rooms

Stores bookable spaces belonging to workspaces.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | Primary Key, Identity |
| workspace_id | BIGINT | Foreign Key, NOT NULL |
| name | VARCHAR(150) | NOT NULL |
| room_type | VARCHAR(30) | NOT NULL |
| description | TEXT | Optional |
| capacity | INTEGER | NOT NULL, DEFAULT 1 |
| price_per_hour | NUMERIC(10,2) | NOT NULL |
| is_available | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

**Allowed room types:** `desk`, `private_office`, `meeting_room`.

**Foreign Key:** `workspace_id` references `workspaces(id)`.

### 4. Bookings

Stores customer reservations.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | Primary Key, Identity |
| customer_id | BIGINT | Foreign Key, NOT NULL |
| room_id | BIGINT | Foreign Key, NOT NULL |
| start_time | TIMESTAMP | NOT NULL |
| end_time | TIMESTAMP | NOT NULL |
| total_price | NUMERIC(10,2) | NOT NULL |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

**Allowed statuses:** `pending`, `confirmed`, `cancelled`, `completed`.

**Foreign Keys:**
- `customer_id` references `users(id)`.
- `room_id` references `rooms(id)`.

### 5. Payments

Stores payment attempts and transaction information.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | Primary Key, Identity |
| booking_id | BIGINT | Foreign Key, NOT NULL |
| amount | NUMERIC(10,2) | NOT NULL |
| currency | VARCHAR(3) | NOT NULL, DEFAULT 'ETB' |
| payment_method | VARCHAR(30) | NOT NULL |
| transaction_reference | VARCHAR(255) | UNIQUE |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' |
| paid_at | TIMESTAMP | Optional |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

**Allowed payment methods:** `telebirr`, `bank_transfer`, `card`, `cash`.

**Allowed statuses:** `pending`, `successful`, `failed`, `refunded`.

**Foreign Key:** `booking_id` references `bookings(id)`.

### 6. Reviews

Stores customer feedback associated with completed booking experiences.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | Primary Key, Identity |
| booking_id | BIGINT | Foreign Key, NOT NULL, UNIQUE |
| rating | INTEGER | NOT NULL |
| comment | TEXT | Optional |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

**Foreign Key:** `booking_id` references `bookings(id)`.

**Rating range:** 1 to 5.

The unique constraint on `booking_id` ensures that each booking can have at most one review.

## Database Constraints and Business Rules

The database uses several constraints to maintain data integrity.

| Constraint | Implementation | Purpose |
|---|---|---|
| PRIMARY KEY | All six tables | Uniquely identifies each record. |
| FOREIGN KEY | Related tables | Maintains valid relationships. |
| NOT NULL | Required columns | Prevents missing required values. |
| UNIQUE | users.email | Prevents duplicate user emails. |
| UNIQUE | payments.transaction_reference | Prevents duplicate non-null transaction references. |
| UNIQUE | reviews.booking_id | Allows at most one review per booking. |
| DEFAULT | role, status, timestamps | Provides default values. |
| CHECK | Role, room type, price, capacity, rating, etc. | Rejects invalid values. |

Additional business rules include:

- Booking end time must be later than its start time.
- Room capacity must be greater than zero.
- Room prices and booking totals must be positive.
- Workspace owners cannot be deleted while they still own workspaces.
- Rooms cannot have invalid workspace references.
- Bookings cannot reference nonexistent customers or rooms.

## Sample Data

The database was populated with fictional records to demonstrate the relationships between tables.

### Users

| ID | Full Name | Email | Role |
|---|---|---|---|
| 1 | Yohannes Abera | yohannes@example.com | customer |
| 2 | Abel Tadesse | abel@example.com | owner |
| 3 | Sara Bekele | sara@example.com | owner |
| 4 | Admin User | admin@example.com | admin |

### Workspaces

| ID | Owner ID | Name | Location |
|---|---|---|---|
| 1 | 2 | Addis Hub | Bole Road, Addis Ababa |
| 2 | 2 | Tech Space | Kazanchis, Addis Ababa |
| 3 | 3 | Creative Corner | Megenagna, Addis Ababa |

All three workspaces initially have `is_verified = FALSE`.

### Rooms

| ID | Workspace ID | Name | Type | Capacity | Price/Hour |
|---|---|---|---|---:|---:|
| 1 | 1 | Open Desk 01 | desk | 1 | 50.00 ETB |
| 2 | 1 | Private Office A | private_office | 4 | 200.00 ETB |
| 3 | 2 | Meeting Room 01 | meeting_room | 10 | 350.00 ETB |
| 4 | 3 | Open Desk 02 | desk | 1 | 60.00 ETB |

### Bookings

| ID | Customer ID | Room ID | Start | End | Total | Status |
|---|---|---|---|---|---:|---|
| 1 | 1 | 1 | Jan 5, 2027, 09:00 | Jan 5, 2027, 12:00 | 150.00 ETB | completed |
| 2 | 1 | 2 | Jan 10, 2027, 10:00 | Jan 10, 2027, 12:00 | 400.00 ETB | confirmed |
| 3 | 1 | 3 | Jan 15, 2027, 08:00 | Jan 15, 2027, 10:00 | 700.00 ETB | pending |

### Payments

| ID | Booking ID | Amount | Payment Method | Transaction Reference | Status |
|---|---|---:|---|---|---|
| 1 | 1 | 150.00 ETB | telebirr | TXN-001 | successful |
| 2 | 2 | 400.00 ETB | bank_transfer | TXN-002 | successful |
| 3 | 3 | 700.00 ETB | card | TXN-003 | pending |

### Reviews

| ID | Booking ID | Rating | Comment |
|---|---|---:|---|
| 1 | 1 | 5 | Excellent workspace with a comfortable environment. |

All sample records are fictional and intended for database testing.

## Installation and Setup

### Prerequisites

- PostgreSQL installed.
- pgAdmin 4 or PostgreSQL SQL Shell (psql).
- Git installed.

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/deskmate.git
```

Replace `YOUR_USERNAME` with your GitHub username.

### 2. Create the database

Create a PostgreSQL database named:

```sql
CREATE DATABASE deskmate_db;
```

### 3. Execute the database script

Open the `deskmate_db` database in pgAdmin 4.

Open Query Tool, load `db.sql`, and execute the script.

Alternatively, using psql:

```bash
psql -U postgres -d deskmate_db -f db.sql
```

### 4. Verify the tables

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

Expected tables:

```text
bookings
payments
reviews
rooms
users
workspaces
```

## Data Integrity Testing

The database was tested with five invalid insertion attempts to verify that PostgreSQL correctly enforces its constraints.

| Test | Invalid Operation | Expected Result | Result |
|---|---|---|---|
| 1 | Insert duplicate user email | UNIQUE violation | Passed |
| 2 | Insert an unsupported user role | CHECK violation | Passed |
| 3 | Reference a nonexistent workspace owner | FOREIGN KEY violation | Passed |
| 4 | Insert a booking with an end time before its start time | CHECK violation | Passed |
| 5 | Insert a room with a zero price | CHECK violation | Passed |

**Testing outcome:** All five integrity tests passed. PostgreSQL rejected every invalid insertion as expected.

## Current Database Limitations

The current database design establishes the core relational structure. Some business rules still need additional enforcement as the project develops:

1. Workspace ownership references an existing user, but the database does not yet enforce that the user's role is `owner`.
2. The database does not yet prevent overlapping reservations for the same room.
3. Reviews are linked to bookings, but the database does not yet enforce that a booking must be completed before it can be reviewed.
4. Payment records are linked to bookings, but payment totals and successful payment requirements are not yet automatically validated against booking totals.

These rules can be implemented through additional PostgreSQL constraints, triggers, or application-level transaction logic.

## Future Improvements

- Prevent overlapping room reservations.
- Add stronger booking and payment validation.
- Implement workspace search and filtering.
- Add location and geospatial support.
- Introduce availability calendars.
- Implement authentication and role-based authorization.
- Integrate payment providers such as Telebirr.

## Project Structure

```text
deskmate/
│
├── README.md
└── db.sql
```

## Project Status

**Database Design and Initial Implementation Completed**

The initial PostgreSQL database schema has been created, populated with sample data, and tested against five data-integrity scenarios.

---

**DeskMate**

*Find your space. Book your productivity.*
