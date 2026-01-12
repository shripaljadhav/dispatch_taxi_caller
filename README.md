# Dispatch Taxi Caller

Taxi dispatch system with admin panel, mobile applications (customer & driver), and backend API.

## Project Structure

- `Applications/` - Flutter mobile applications (customer & driver apps)
- `local-backend/` - Laravel backend API and admin panel

## Setup

### Backend (Laravel)
```bash
cd local-backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate
php artisan serve
```

### Mobile Apps (Flutter)
```bash
cd Applications/GoRide-5.2
flutter pub get
flutter run
```

## Features

- Real-time driver tracking
- Order management
- Payment processing
- Multi-tenant support
- WebSocket integration
- Admin dashboard


