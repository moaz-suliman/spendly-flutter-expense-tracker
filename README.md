# Spendly

A personal finance and budget tracker built with **Flutter** and **Supabase**.
Track income and expenses, set monthly category budgets, and see where your
money goes with charts and analytics.

This project is built **without the `supabase_flutter` package**: authentication
and database access go through the Supabase **REST APIs** (Auth and PostgREST)
using the `http` package, behind a layered MVVM architecture.

## Screenshots

| Splash | Login | Sign Up | Home |
|:---:|:---:|:---:|:---:|
| ![Splash](docs/screenshots/01_splash.png) | ![Login](docs/screenshots/02_login.png) | ![Sign Up](docs/screenshots/03_sign_up.png) | ![Home](docs/screenshots/04_home.png) |

| Add Transaction | Budgets | Analytics | Transactions |
|:---:|:---:|:---:|:---:|
| ![Add Transaction](docs/screenshots/05_add_transaction.png) | ![Budgets](docs/screenshots/06_budgets.png) | ![Analytics](docs/screenshots/07_analytics.png) | ![Transactions](docs/screenshots/08_transactions.png) |

| Profile | Categories |
|:---:|:---:|
| ![Profile](docs/screenshots/09_profile.png) | ![Categories](docs/screenshots/10_categories.png) |

## Features

- **Authentication:** register, login, logout, session restoration, automatic
  token refresh (no infinite refresh loops), change password.
- **Home:** total balance, monthly income and expenses, income vs. expenses
  chart for the last 4 months, recent transactions.
- **Transactions:** create, edit, delete; search, filter by type and date
  range, sort by date or amount; server-side pagination.
- **Categories:** default system categories plus custom ones. A category used
  by transactions cannot be deleted.
- **Budgets:** monthly budget per category, actual spending calculated from
  transactions, remaining amount, percentage used, and warning states when
  spending approaches or exceeds the limit. Duplicate budgets are prevented.
- **Analytics:** month and year selection, income, expenses, net savings,
  expense distribution (donut chart), 6-month trend (line chart), top
  spending categories.
- **Profile:** edit name, change password, preferred currency, theme preference.

## Tech Stack

| Area | Choice |
|---|---|
| Framework | Flutter (Material 3), Dart |
| Backend | Supabase (PostgreSQL, Auth) via REST |
| Networking | `http` |
| State management | `provider` (`ChangeNotifier`) |
| Dependency injection | `get_it` |
| Secure storage | `flutter_secure_storage` |
| Charts | `fl_chart` |
| Money | `decimal` (no floating point for stored or calculated amounts) |
| Formatting / fonts | `intl`, `google_fonts` |

## Architecture

```
View  ->  Provider (ViewModel)  ->  Repository  ->  Service  ->  ApiClient  ->  Supabase
```

- **View:** widgets only. No business logic, no HTTP.
- **Provider:** screen state (loading, error, data) and user actions.
- **Repository:** an abstract class plus an implementation. Maps JSON to
  models and combines several services when needed.
- **Service:** raw Supabase calls for one feature. Returns JSON only.
- **ApiClient:** the single place for HTTP: headers, auth token, error mapping,
  and session refresh.

Highlights:

- Row Level Security (RLS) on every table. Only the public anon key is used
  in the app. The `service_role` key is never used.
- Totals (balance, monthly totals, category spending) are calculated in
  PostgreSQL functions that run with the user's permissions
  (`security invoker`), so RLS still applies. Amounts travel as text and are
  parsed to `Decimal`.
- Tokens are stored in the platform secure storage. Passwords are never stored.
- Providers are cleared on logout so one user never sees another user's data.

## Project Structure

```
lib/
├── config/
│   ├── routes/            # route names and router
│   └── theme/             # light and dark theme
├── core/
│   ├── di/                # GetIt setup
│   ├── services/          # ApiClient, secure storage, config, exceptions
│   ├── utils/             # validators, currency formatter, money parser
│   ├── widgets/           # shared widgets (button, text field, card...)
│   ├── app_color.dart
│   └── app_text_style.dart
├── data/models/           # models shared by several features
├── feature/
│   ├── auth/
│   ├── home_page/
│   ├── transactions/
│   ├── categories/
│   ├── budgets/
│   ├── analytics/
│   ├── profile/
│   ├── dashboard/         # bottom navigation shell
│   └── splash_page/
│       (each feature: data/{model,services,repositories}
│        and presentation/{provider,view,widget})
└── main.dart
database/                  # SQL files, run in order
docs/screenshots/
```

## Getting Started

### 1) Create a Supabase project

1. Create a project at [supabase.com](https://supabase.com).
2. In **Project Settings > API**, copy the **Project URL** and the
   **anon / publishable key**. Never use the `service_role` key in the app.
3. In **Authentication > Sign In / Providers > Email**, turn **off**
   *Confirm email* for development.

### 2) Create the database

In the Supabase **SQL Editor**, run these files in order:

1. `database/01_schema.sql`: tables, constraints, indexes, triggers, RLS
2. `database/02_default_categories.sql`: default categories
3. `database/03_home_functions.sql`: totals for Home
4. `database/04_budget_functions.sql`: spending per category for Budgets
5. `database/05_analytics_functions.sql`: breakdown for Analytics
6. `database/06_profile_settings.sql`: theme preference column

### 3) Configure the app

Copy `env.example.json` to `env.json` and fill in your values:

```json
{
  "SUPABASE_URL": "https://YOUR-PROJECT.supabase.co",
  "SUPABASE_ANON_KEY": "YOUR-ANON-KEY"
}
```

`env.json` is listed in `.gitignore` and must never be committed.

### 4) Run

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

On Android, `flutter_secure_storage` requires `minSdk 23` or higher.

## Known Limitations

- **Dark theme is partial.** Most widgets use fixed light-theme colors, so dark
  mode only affects part of the UI. The preference itself is saved.
- **Currency is display only.** Changing it changes the symbol, it does not
  convert stored amounts.
- **No PDF export yet.**
- **No automated tests yet.** Testing has been manual.
- The Home "Full report" link and the notifications button have no action yet.

## License

Add a license of your choice (for example MIT) before making the repository
public.