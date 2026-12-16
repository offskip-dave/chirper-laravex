<p align="center">
  <img src="public/images/chirper_logo.svg" width="96" alt="Chirper">
</p>

# Chirper

Chirper is a recreation of the Laravel bootcamp microblog, built on [Laravex](https://github.com/offskip-dave/laravex). Visitors can read the latest chirps. Registered users can sign in, post a chirp, and edit or delete their own chirps.

## Features

- Public feed of the 50 latest chirps
- Registration, login, remember-me, and logout
- Authenticated chirp create, edit, and delete
- Owners only: editing or deleting someone else's chirp returns 403
- Message validation (required, max 255 characters)
- Flash success toasts
- `chirps:delete-all` console command, scheduled hourly

## Quick start

```bash
cp .env.example .env
mix deps.get
mix compile
./artisan key:generate
./artisan migrate
./artisan db:seed
./artisan serve
mix test
```

The app is available at `http://localhost:8000`.

Seeded account:

- Email: `test@example.com`
- Password: `password`

## Layout

The project keeps the Laravex application shape: `app/`, `routes/`, `resources/views/`, `database/`, and `artisan`.
