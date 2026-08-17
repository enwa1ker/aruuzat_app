# Proof-based application — Mad Devs Junior Agentic Developer

## Project

**Repository:** [github.com/enwa1ker/aruuzat_app](https://github.com/enwa1ker/aruuzat_app)

**What it does:** Flutter mobile/web prototype for a beauty salon «Аруузат» with three roles in one app — **client**, **master**, and **owner**. Clients book services, masters confirm/complete appointments, owners manage masters, services, and all bookings. Business logic lives in `AppState` with in-memory seed data (no backend yet), so the full booking workflow is testable end-to-end.

## AI tools used

| Tool | How I used it |
|------|----------------|
| **Cursor (Claude)** | Primary agent for scaffolding screens, models, `AppState`, widgets, and iterative UI polish across client/master/owner flows |
| **GitHub Copilot** | Inline completions for repetitive UI (list tiles, form fields, navigation shells) |

## What AI generated vs what I did personally

### Generated / drafted by AI agents
- Initial project structure (`lib/` layout, role-based navigation via `AuthGate`)
- Most UI screens under `screens/` (client tabs, master tabs, owner tabs)
- Reusable widgets in `widgets/widgets.dart`
- Seed data in `data/mock_data.dart`
- Theme palette in `theme/app_theme.dart`

### Designed, reviewed, fixed, tested, or improved by me
- **Architecture decision:** single `AppState` (`ChangeNotifier`) as the source of truth — keeps the prototype fully functional without a backend; method signatures are ready for a future API layer
- **Business rules:** appointment lifecycle (pending → confirmed → completed/cancelled), slot conflict detection (`isSlotTaken`), owner CRUD for masters/services
- **Bug fixes & review:** validated auth edge cases, booking slot logic, role routing after login/logout
- **Tests:** unit tests for `AppState` and `formatters`, widget smoke tests for login and client navigation (`test/`)
- **DevOps:** GitHub Actions CI (analyze, test, web build, Docker image build), `Dockerfile` + `docker-compose.yml` for web deployment
- **Documentation:** README, this application note, demo credentials for all three roles

## Evidence of quality practices

| Practice | Where |
|----------|-------|
| Unit tests | `test/app_state_test.dart`, `test/formatters_test.dart` |
| Widget tests | `test/widget_test.dart` |
| Static analysis | `analysis_options.yaml` + `flutter analyze` in CI |
| CI/CD | `.github/workflows/ci.yml` |
| Docker | `Dockerfile`, `docker-compose.yml`, `docker/nginx.conf` |
| Git workflow | feature commits, pull-request ready structure |

## How to verify locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome          # web prototype
docker compose up --build      # production-like web container on :8080
```

## Demo accounts

| Role | Phone | Password |
|------|-------|----------|
| Client | 0555123456 | 1234 |
| Master | 0700111111 | 1234 |
| Owner | 0700000000 | admin |

## Real-world context

This is a portfolio/prototype project for a local beauty salon concept. It demonstrates agentic development workflow: AI accelerates UI scaffolding, while human review ensures coherent architecture, test coverage, and deployable infrastructure.
