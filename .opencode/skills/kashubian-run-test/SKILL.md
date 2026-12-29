---
name: Kashubian run and test
description: Running, building or testing the Kashubian dictionary Spring Boot backend locally — required env vars, the dev Postgres container, the generateJooq/flywayMigrate compile dependency on a reachable database, and the JDK/Gradle toolchain.
---

## Running the app

```bash
docker compose up -d                                   # kas-db on localhost:5555
export DB_URL=jdbc:postgresql://localhost:5555/kas
export DB_USER=kas DB_PASSWORD=kas
./gradlew bootRun                                      # runs :kashubian:app
```

- No `MAIL_*` env vars: the mail starter and the `/email` endpoint were dead code,
  removed in refactor P1. No `ADMIN_*`/spring-boot-admin either (removed in P2,
  decision D4 of `REFACTOR_PLAN.md`).
- `AUTH_CREDENTIALS=user;pass;ROLE` gates the REST mutations; default
  `admin;admin;ADMIN`. Swagger UI at `/swagger-ui.html`, actuator at
  `/actuator`, GraphiQL enabled at `/graphql`.
- On an empty DB the app self-seeds (see the kashubian-seed-data skill); with
  events but no entries it replays from the `event` table
  (`SeedKashubianEntries.recreateDataFromEvents`).

## Toolchain (after refactor P2)

- JDK **25** toolchain; run Gradle with the local Temurin 25 — `~/.gradle/gradle.properties`
  sets `org.gradle.java.home=~/tools/jdk-25`. Gradle 9.9, Spring Boot 4.2, Kotlin 2.5,
  `jakarta.*`/`tools.jackson.*` era — guides written for Boot 2 (`javax.*`, old security
  DSL) do not apply.

## Build & test quirks — do not "fix" these, they are load-bearing

- **Compiling needs a reachable Postgres.** `:kashubian:modules:persistence:out:generateJooq`
  depends on `:kashubian:modules:persistence:impl:flywayMigrate` (the jOOQ plugin is
  configured in `persistence/out`, the Flyway plugin + migrations in `persistence/impl`),
  and the generated `entitysearch` sources are part of `persistence:out`'s main source
  set. Point `DB_URL`/`DB_USER`/`DB_PASSWORD` at the dev DB or a scratch schema before
  `./gradlew test` — the task only migrates and reads metadata.
- **Do not move the Flyway/jOOQ plugin declarations to the root with `apply false`.**
  Flyway 10+ resolves its database plugins via SPI on the classloader that loaded the
  engine; a root-level `apply false` hoists the engine into the root's plugin
  classloader and the module's `buildscript` classpath becomes invisible
  ("No Flyway database plugin found").
- **Docker daemon is required for `./gradlew test`**: the Spock specs (`BaseTest`
  via `TestConfig.Initializer`) start their own `postgres:18.6-alpine`
  Testcontainers 2 container. Testcontainers 2 speaks the modern Docker Engine
  API natively — the `api.version=1.40` workaround of 1.x is gone for good.
- **`flywayMigrate` (the codegen path) sees SQL migrations only.** The Flyway Gradle plugin
  13.15.0 has no `javaMigrations`/classpath property, so a Java migration is invisible to it;
  `V1_0_10__Backfill_word_forms` is a Spring bean and runs when the *application* migrates.
  A database migrated by `flywayMigrate` alone (dev DB created by a build, CI service container)
  therefore never applies the move/drop inside it: it generates `kashubian_entry.VARIATION` and a
  nullable `word_form.NORMALIZED_FORM`, while one the application migrated does not. Both compile —
  nothing reads the first, the second is only written to. And because that history row is invisible
  to the task, `persistence/impl/build.gradle.kts` sets
  `ignoreMigrationPatterns = ["*:missing"]` on it; without it, `flywayMigrate` stops with
  “Detected applied migration not resolved locally: 1.0.10” on any database someone ran `bootRun`
  against. Load-bearing, do not "fix" either: the drop of a column belongs with the copy of its
  data, and the application's own Flyway run still validates everything.
- **Editing a comment inside an already-applied migration changes its checksum** and the next
  `flywayMigrate` fails validation. `./gradlew :kashubian:modules:persistence:impl:flywayRepair`
  (same `DB_URL`) or a wiped dev DB is enough.
- The full gate is `./gradlew build bootJar` (compiles every module, runs
  `checkContractBoundary`, then the specs); the boot jar is
  `kashubian/app/build/libs/kashubian-app.jar`.
- CI (`.github/workflows/github-ci.yml`) runs `clean test` and `bootJar` against
  a throwaway `postgres:18.6-alpine` service container, then pushes the image to
  ghcr.io. Builds never touch the production database.
