# Server_Database — Data Server Rack Management App

A Flutter front-end + FastAPI/MySQL back-end application for managing physical server rack assignments. Users register, log in, and then manage a 20-slot rack layout through a drag-and-drop dashboard.

## Features

### Secure registration & login

* Passwords hashed with `bcrypt` before being stored.
* Brute-force protection: 3 failed login attempts triggers a 5-minute account lockout, with a live countdown shown in the UI.
* Duplicate usernames are rejected with a `409 Conflict` response.

### Rack dashboard (20 slots)

* Slots 1–20 are displayed as a grid of cards (10 per row, split into two rows).
* Tap an empty slot to assign a rack name; tap a filled slot to edit it.
* Drag and drop a filled slot onto an empty one to move a rack to a new position.

### Slot detail/edit screen

* For naming or renaming a rack at a given slot position.

## Tech Stack

| Layer       | Technology                   |
| ----------- | ---------------------------- |
| Frontend    | Flutter / Dart (Material UI) |
| Backend     | Python, FastAPI              |
| Database    | MySQL (via SQLAlchemy)       |
| Auth        | bcrypt password hashing      |
| HTTP client | `http` package (Dart)        |

## Project Structure

```text
Server_Database/
├── main.py                  # FastAPI backend: /api/register, /api/login
├── main.dart                # Flutter app entry point
├── registration_page.dart   # Registration UI + API call
├── login_page.dart          # Login UI, lockout countdown, API call
├── dummy_dashboard.dart     # 20-slot rack dashboard with drag & drop
└── expanded_server.dart     # Rack slot detail/edit page (RackDetailPage)
```

> Note: the Dart files import from a package named `registration_app`, so they're meant to live inside a Flutter project with that name in `pubspec.yaml`.

## Backend Setup

### 1. Install dependencies

```bash
pip install fastapi uvicorn sqlalchemy pymysql bcrypt
```

### 2. Create the database and table

```sql
CREATE DATABASE registration;
USE registration;

CREATE TABLE Details (
    name VARCHAR(255) PRIMARY KEY,
    password VARCHAR(255) NOT NULL,
    failed_attempts INT DEFAULT 0,
    lockout_until DATETIME NULL
);
```

### 3. Configure the connection string in `main.py` (currently hardcoded)

```python
engine = create_engine("mysql+pymysql://root:<password>@localhost:3306/registration")
```

Update the username/password/host to match your local MySQL setup.

### 4. Run the server

```bash
uvicorn main:app --reload
```

The API will be available at:

```text
http://localhost:8000
```

### API Endpoints

| Method | Endpoint        | Description                                                                                               |
| ------ | --------------- | --------------------------------------------------------------------------------------------------------- |
| `POST` | `/api/register` | Registers a new user (`name`, `password`). Returns `409` if the username is taken.                        |
| `POST` | `/api/login`    | Authenticates a user. Returns `401` for invalid credentials, `403` if locked out after 3 failed attempts. |

## Frontend Setup

### 1. Create a Flutter project named `registration_app`

(Or rename the package references accordingly.)

```bash
flutter create registration_app
```

### 2. Add the `http` package to `pubspec.yaml`

```yaml
dependencies:
  http: ^1.0.0
```

### 3. Copy the files

Copy the following files into the project's `lib/` folder:

```text
main.dart
registration_page.dart
login_page.dart
dummy_dashboard.dart
expanded_server.dart
```

### 4. Run the app

```bash
flutter run
```

The app currently points to `http://localhost:8000` for API calls.

* Android emulator: `http://10.0.2.2:8000`
* Physical device: use your machine's LAN IP address

## UI/UX Design

The app uses a consistent white-and-light-purple design language across every screen, defined in a shared `_Palette` class in each file — a near-white lavender background, white cards, a vivid violet for buttons and active states, a deeper violet for headings and links, pale purple borders, and muted grey-purple for secondary text.

The login screen also has its own soft pink/red palette just for the lockout error banner.

Shared visual patterns:

* Centered card layout: forms (Registration/Login) sit in a white, rounded card with a soft violet drop shadow, centered on the lavender page background.
* Circular icon badges: each form has a circular badge with a light violet fill and a relevant icon — a "person add" icon for registration, a "lock" icon for login — sitting above the title.
* Rounded inputs with a pale violet border that thickens and darkens to the primary violet on focus.
* Full-width pill buttons in solid violet with white bold text; disabled/locked states swap to a muted grey.

### Registration Page

* Title: "Create your account" with subtext "Sign up to start managing your server racks."
* Name field + password field with a tappable show/hide (eye) icon.
* Inline validation dialog ("Registration Failed") for empty fields or a duplicate username (mirrors the backend's `409` message).
* Footer link to switch to the Login page.

### Login Page

* Title: "Welcome back" with subtext "Sign in to manage your server racks."
* Same field styling as Registration, plus a lockout banner: when locked out, a pink/red alert box appears above the inputs with a clock icon and a live `MM:SS` countdown, and all inputs/buttons become disabled until the timer expires.
* Footer link to switch to the Registration page.

### Dashboard (Rack Grid)

* App bar titled "Data Server Management".
* 20 rack slots arranged in two rows of five paired columns (slots 11–20 on top, 1–10 below), each slot a compact rounded card.
* Empty slots show a faint `+` icon; filled slots show the rack name (up to 3 lines, center-aligned) in violet, plus a small numbered pill badge in the corner.
* Drag and drop: long-press and drag a filled slot onto an empty one to relocate it — the drop target highlights with a lilac tint while hovering, and the dragged card becomes semi-transparent mid-drag.
* A violet "Log Out" pill button with a logout icon sits in the bottom bar.

### Rack Detail Page (slot editor)

* Opened by tapping any slot; app bar shows "Configure Slot Position N".
* A centered card with a circular badge showing the slot number, a labeled text field pre-filled with the current rack name, and a Save button that writes the new name back to the dashboard's state and pops back to the grid.

## App Flow

1. Registration Page → user enters name/password → posts to `/api/register` → redirected to Login.
2. Login Page → posts to `/api/login` → on success, navigates to the Dashboard with the verified username.
3. Dashboard → 20 rack slots; tap to open the Rack Detail Page and assign/edit a name, or drag a slot onto another to relocate it.

## License

No license specified.
