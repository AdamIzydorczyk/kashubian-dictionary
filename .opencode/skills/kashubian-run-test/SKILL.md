---
name: Kashubian run and test
description: Running, building or testing the Kashubian dictionary Spring Boot backend locally — required env vars, the dev Postgres container, the generateJooq/flywayMigrate compile dependency on a reachable database, and the Testcontainers vs Docker Engine API workaround.
---

## Running the app

```bash
docker compose up -d                                   # kas-db on localhost:5555
export DB_URL=jdbc:postgresql://localhost:5555/kas
export DB_USER=kas DB_PASSWORD=kas
./gradlew bootRun
```

- No `MAIL_*` env vars: the mail starter and the `/email` endpoint were dead code,
  removed in refactor P1 (see `REFACTOR_PLAN.md`).
- `AUTH_CREDENTIALS=user;pass;ROLE` gates the REST mutations; default
  `admin;admin;ADMIN`. Swagger UI at `/swagger-ui.html`, actuator at
  `/actuator`, GraphiQL enabled at `/graphql`.
- On an empty DB the app self-seeds (see the kashubian-seed-data skill); with
  events but no entries it replays from the `event` table
  (`DataInitializer.recreateDataFromEvents`).

## Build & test quirks — do not "fix" these, they are load-bearing

- **Compiling tests needs a reachable Postgres.** `generateJooq` depends on
  `flywayMigrate` (build.gradle.kts), and the generated `entitysearch` sources
  are part of the main source set. Point `DB_URL`/`DB_USER`/`DB_PASSWORD` at the
  dev DB or a scratch schema before `./gradlew test` — the task only migrates
  and reads metadata.
- **Testcontainers vs Docker Engine >= 28:** Testcontainers 1.x speaks Docker
  API 1.32, which Engine 28+ rejects ("client version 1.32 is too old").
  build.gradle.kts sets the `api.version` system property to **1.40** for test
  JVMs (accepted by Engine 20.10–29). If specs die with "Could not find a valid
  Docker environment", check that this property and a working Docker daemon are
  still in place — do not upgrade Testcontainers casually (1.x → 2.x is a big
  API change).
- The Spock specs (`BaseTest` via `TestConfig.Initializer`) start their own
  `postgres:14.5` Testcontainers container — a Docker daemon is required for
  `./gradlew test`.
- CI (`.github/workflows/github-ci.yml`) runs `clean test` and `bootJar` against
  a throwaway `postgres:14.5` service container, then pushes the image to
  ghcr.io. Builds never touch the production database.
- Spring Boot 2.7 / Kotlin / JDK 17 (`system.properties`) — this is a
  `javax.*`-era stack; Spring guides written for Boot 3 (jakarta, security DSL)
  do not apply as-is.
