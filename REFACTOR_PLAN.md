# Refactor plan: single-module Spring Boot 2.7 monolith → contra-be-style multi-module + newest versions

Move the structure of this repository to the architecture of
[`~/Projects/contra/contra-be`](../contra/contra-be) (Gradle multi-module with `out`/`impl`
pairs, a `:config` and an `:infrastructure` module, `modules/shared`, `modules/persistence`,
`modules/context/<aggregate>`, role-named packages `operations/command/view/graph/values` and
`config/command/query/rest/graph/mapping`), and bump every dependency to the newest current
release. Versions below were checked on 2026-12-29 against Maven Central / endoflife.date /
the Gradle plugin portal; contra-be's own pins (`gradle/libs.versions.toml`) are quoted where
they differ from "absolute newest" — matching the sibling project is an explicit goal.

Rules of engagement (same as contra-be's migration plan):

* **Sequential, one work stream.** A phase starts only after the previous one leaves
  `./gradlew clean test bootJar` green; every phase ends green and is committed.
* **Additive first, delete last.** New module trees arrive first; the old packages are
  removed only after every consumer points at the new location.
* **Behaviour is frozen** except where a phase explicitly changes it (dropping the mail
  starter, switching the DB image). The GraphQL/REST contracts, the event log format, the
  seed data and `find_word_of_the_day()` must not change in any phase.

---

## 1. Version bumps (what "newest" means, checked 2026-12-29)

Two hops for Spring Boot — 2.7 → 3.5 is the `javax→jakarta` hop, 3.5 → 4.x is the modular
starters + Jackson 3 hop. A direct 2.7 → 4.2 hop is possible but mixes every breaking change
into one unreviewable commit.

| Component | Now | Target | Note |
|---|---|---|---|
| Gradle wrapper | 7.5 | **9.9.x** (contra: 9.9.0) | |
| JDK toolchain | 17 | **25** (newest LTS — decided 2026-12-29, §D2) | contra-be pins 21; it can be raised to 25 later, the projects need not match here |
| Spring Boot | 2.7.4 | **4.2.1** via 3.5.16 as hop | 4.0.11 goes EOL 2026-12-31; contra pins 4.1.2 (supported to 2027-07) — choose 4.2.1 and offer to realign contra later |
| Kotlin (jvm/spring/jpa/allopen plugins) | 1.6.21 | **2.5.0** (latest stable; contra pins 2.4.21) | kapt for MapStruct stays for now; KSP is a later option |
| `io.spring.dependency-management` | 1.0.13 | **dropped** | replaced by version catalog + `spring-boot-dependencies` BOM, exactly like contra's `libs.versions.toml` |
| Flyway (plugin + core) | 8.5.13 **and 9.2.0 duplicated** | Boot-managed **13.x** + `flyway-database-postgresql` + `spring-boot-starter-flyway` | delete the duplicate `flyway-core` lines; keep the Flyway Gradle plugin (newest) because `generateJooq` depends on `flywayMigrate` |
| nu.studer.jooq plugin | 7.1.1 | **10.2.1** | |
| jOOQ | 3.17.3 | **3.21.10** (OSS edition) | codegen config moves to the `:persistence:impl` module in phase P5 |
| springdoc | `springdoc-openapi-ui` 1.6.11 | **`springdoc-openapi-starter-webmvc-ui` 3.3.1** | coordinates changed in Boot 3 (2.x), then 3.x for Boot 4; `/swagger-ui.html` path check in CI smoke |
| spring-boot-admin (client/server/ui) | 2.7.4 | **4.2.0** | or drop entirely — decision §D4 |
| `com.vladmihalcea:hibernate-types-4` | 2.18.0 | **dropped** | Hibernate 6+/7 has native `@JdbcTypeCode(SqlTypes.JSON)`; only `Event.kt` uses `JsonNodeBinaryType` |
| MapStruct | 1.5.2 (+kapt) | **1.7.0** | or hand-write the 3 mappers (contra-style) — decision §D5 |
| graphql-java-extended-scalars | 18.1 | newest release matching the Boot-managed graphql-java | only `GraphQLConfig.kt` uses `ExtendedScalars.Json`/`ObjectScalar`; verify against Boot 4's graphql-java |
| `jackson-module-kotlin` | com.fasterxml (BOM) | **`tools.jackson.module:jackson-module-kotlin`** | Boot 4 = Jackson 3 (`tools.jackson`), as contra already uses |
| PostgreSQL JDBC | 42.5.0 | BOM-managed (42.7.x) | remove the explicit pin |
| `org.yaml:snakeyaml` 1.28 pin | pinned ancient | pin removed | let the BOM manage it |
| Spock | 2.0-M2-groovy-3.0 (!) | **2.5-groovy-4.0** (`spock-core` + `spock-spring`) | stable release; Groovy 5/6 flavors exist, 4.0 flavor is the safe one |
| Groovy | `org.codehaus.groovy:groovy-all` 3.0.13 | **`org.apache.groovy:groovy` 4.0.x** (4.0.34) | codehaus coordinates are dead |
| Testcontainers | 1.20.6 (core/spock/postgresql) | **2.0.5** — new coordinates `org.testcontainers:testcontainers-{postgresql,junit-jupiter}` + **`org.springframework.boot:spring-boot-testcontainers`** | **removes the `api.version=1.40` workaround** (TC2 speaks the modern Docker API); no `testcontainers-spock` artifact in 2.x — BaseTest already manages its own `@Shared static` container, keep that |
| `com.github.javafaker:javafaker` | present | **removed** | unused |
| `org.jeasy:easy-random-core` | present | **kept** | still in use: `ExampleVariationsGenerator` (GET `/custom-query/variation-example`) builds sample paradigms with it — only its *seeding* use is gone |
| `spring-boot-starter-mail` + `crud/email/*` | present, dummy `MAIL_*` env required | **removed** | nothing sends mail; deleting kills the `MAIL_*` placeholder ritual entirely |
| Jetty vs Tomcat | jetty starter | keep Jetty starter, bump with Boot | decision §D6 |
| Postgres images (compose, CI, Testcontainers) | `postgres:14.5` | **`postgres:18.6-alpine`** (contra's pin) | single image version defined once in `libs.versions.toml`, shared by compose/CI/tests as contra does |
| Dockerfile | `eclipse-temurin:17-jdk-alpine` | `eclipse-temurin:25-jdk-alpine` | |
| CI (`github-ci.yml`) | JDK 17, PG 14.5 | JDK 25, PG 18.6, Gradle 9 via setup-gradle | mirror contra-be's workflow where it exists |
| duplicates in the dependency list | `spring-boot-starter-jooq` ×2, `flyway-core` ×2 (8.5.13 + 9.2.0) | single managed entries | fixed in P1 |

Adopt contra-be's **`gradle/libs.versions.toml`** version catalog and its comment convention
(versions "managed" are left empty and come from the Boot BOM), plus its toolchain block,
with `languageVersion = JavaLanguageVersion.of(25)` (per §D2).

## 2. Target module tree

Everything application-shaped lives under one `kashubian/` directory (contra keeps `contra/`),
the repository root keeps build files, compose, scripts, README:

```
settings.gradle.kts          # include list, with the contra-style architecture comment
gradle/libs.versions.toml    # every version in one place
kashubian/
  app/                       # :kashubian:app — composition root, security chain, GraphiQL/
                             #   schema-locations merge, integration tests (BootJar lives here)
  config/                    # :kashubian:config — application.yml + @ConfigurationProperties
                             #   classes (initializer.*, auth credentials, datasource)
  infrastructure/            # :kashubian:infrastructure — TransactionSupport, jOOQ DSLContext,
                             #   AuditingInformation, TimeConfig (technical plumbing only)
  modules/
    shared/                  # :kashubian:modules:shared — error contract
                             #   (ControllerExceptionHandler + ValidationErrorDto/ResponseDto),
                             #   Extensions.kt, GraphQL paging/criteria primitives, path constants
    persistence/
      out/                   # store interfaces (KashubianEntryStore…), event types as contracts,
                             #   stored enums (PartOfSpeechType → .../entry/values)
      impl/                  # JPA entities + Spring Data repositories, the `event` table,
                             #   jOOQ-generated `entitysearch` sources + generator config,
                             #   Flyway migrations (db/migration resource moves here),
                             #   query/sql (the AllFinderBase/OneFinderBase jOOQ machinery)
    context/
      kashubian-entry/
        out/                 # operations (EntryCreator/Updater/Remover/Finder interfaces),
                             #   command DTOs (KashubianEntryDto → Create/Update commands),
                             #   view types, graph contracts (*GraphQL types, criteria, paged
                             #   models), values (model/json variation shapes)
        impl/                # command implementations + write rules (the 17 Bean-Validation
                             #   validators → checks), rest controllers (KashubianEntryController,
                             #   CustomQueryController), query (WordOfTheDayFinder,
                             #   VariationBySubtypeFinder, ExampleVariationsGenerator),
                             #   graph resolvers + `graphql/kashubian_entry.graphqls` as this
                             #   module's resource, mapping (the 3 mappers), DataInitializer →
                             #   command/SeedKashubianEntries (registered by app)
```

The single aggregate stays one aggregate: `Meaning`, `Example`, `Proverb`, … are children of
the entry root (nested entities, no own routes), so they live inside `kashubian-entry`, not in
extra module pairs.

Dependency edges (each module's `build.gradle.kts` repeats its own, with contra's
`api`/`implementation` comments):

```
shared                     no edge
config                     no edge (leaf, only yaml + property classes)
infrastructure             config (api)
persistence:out            shared, config
persistence:impl           own out, infrastructure, shared
entry:out                  persistence:out, shared
entry:impl                 own out (api), persistence:out, infrastructure, shared
app                        entry:out + all out (compile), impls runtimeOnly, config
```

`impl` classes become Kotlin `internal`; `out` modules contain interfaces/DTOs only.

## 3. Old → new mapping (every current package accounted for)

| Current (`tk.aizydorczyk.kashubian.`) | New module · package |
|---|---|
| `crud/model/entity` (JPA entities, `BaseEntity`, `Event`, `SoundFile`) | `persistence.impl` — `<agg>.store` row classes |
| `crud/model/entitysearch` (jOOQ generated) | `persistence.impl` generated sources; jooq+flyway plugin config in that module |
| `db/migration` (Flyway SQL) | `persistence.impl/src/main/resources/db/migration` |
| `crud/domain/KashubianEntryRepository` | `persistence.impl` store + `persistence.out` store interface |
| `crud/event/*` (Create/Update/Delete/Upload/DeleteSound event) | `persistence.out` (event contracts, carry the shared operation enum) + consumers in entry impl |
| `crud/model/value/PartOfSpeechType` | `persistence.out.…entry.values` (it is the stored column enum, contra §8.36) |
| `crud/model/json/*` (variation shapes) | `entry.out.…values` (shown to the world, not stored as such) |
| `crud/model/value/{GraphQLFields,GraphQLColumnsAndTables,AnnotationConstants,ValidationMessages}` | `shared` / `persistence.impl.query.sql` |
| `crud/model/dto/*` | `entry.out.command` (write shapes) / `entry.out.view` (read shapes); `ResponseDto`, `ValidationErrorDto` → `shared` |
| `crud/model/graphql/{model,criteria,page}/*` + `crud/query/graphql/base/*` | graph contracts → `entry.out.graph`; jOOQ finder machinery → `persistence.impl.query.sql` |
| `crud/query/graphql/{entry,meaning}/*` | `entry.impl.graph` (resolvers call `persistence` reads) |
| `crud/query/graphql/GraphQLQueries.kt`, `KashubianEntryController` | `entry.impl.rest` / `entry.impl.command` (the controller's write verbs) |
| `crud/query/rest/{WordOfTheDayFinder,VariationBySubtypeFinder,ExampleVariationsGenerator,CustomQueryController}` | `entry.impl.query` + `entry.impl.rest` (routes keep their exact URLs) |
| `crud/validator/*` | `entry.impl.command` write rules (keep Bean Validation for now — §D3) |
| `crud/model/mapper/*` | `entry.impl.mapping` |
| `crud/exception/ControllerExceptionHandler` | `shared.error` |
| `crud/extension/Extensions.kt` | `shared` |
| `crud/email/*` + mail starter | **deleted** |
| `infrastructure/{TransactionSupport,TransactionEventListener,AuditingInformation}` | `kashubian/infrastructure` |
| `infrastructure/configuration/{JpaConfig,GraphQLConfig,JacksonConfig,SwaggerConfig,WebConfig,AsyncConfig,TimeConfig}` | `app` (wiring) or `infrastructure` (technical); property classes + `application.properties` → `config` (split into `application.yml` per contra) |
| `infrastructure/configuration/SecurityConfig` | `app` — platform wiring, like contra's "the security chain … is `config`" |
| `DataInitializer` (root package) | `entry.impl.command.SeedKashubianEntries` + one `app` registration |
| tests: `BaseTest.groovy`, `TestConfig.java`, all Spock specs, `src/test/resources/{json,graphQL}` | `app/src/test` (integration tests live in the composition root, contra-style); Testcontainers via `spring-boot-testcontainers` |

## 4. Phases

Each phase: build + tests green, app boots, seed/replay smoke test passes (fresh schema →
100 entries seeded; events replayed after wipe), then commit.

* **P1 — repo hygiene, same versions.** New `gradle/libs.versions.toml` (versions stay at
  today's values); delete the duplicated `flyway-core`/`starter-jooq` entries, easy-random,
  javafaker, the snakeyaml pin; delete `crud/email` + `spring-boot-starter-mail` and every
  `MAIL_*` reference (README, CI, plan to re-run). Acceptance: same tests green with fewer
  deps.
* **P2 — hop 2.7 → 3.5.16 + JDK 25.** `javax→jakarta`, springdoc 1→2, Spock
  2.4-groovy-4.0 + `org.apache.groovy`, Kotlin 2.4.x, Gradle 8.14.x, Flyway 10.x +
  `flyway-database-postgresql`, MapStruct 1.6.x, Boot Admin 3.x, jOOQ 3.19+. Dockerfile +
  CI to JDK 25 (Temurin 25; Boot 3.5 is officially tested up to Java 24 — if Hibernate or
  ByteBuddy misbehave on 25 in this hop, keep P2 on 21 and make 25 final at P3, which
  officially supports it). This is the biggest compile-fix phase; keep it isolated.
* **P3 — hop 3.5 → 4.2.1 + Gradle 9.9.** Modular starters (`spring-boot-starter-webmvc`,
  `spring-boot-starter-flyway`, `*-test` starters), Jackson 3 `tools.jackson`, springdoc 3.3.1,
  Boot Admin 4.2.0, Testcontainers 2.0.5 + `spring-boot-testcontainers` (delete the
  `api.version=1.40` hack and the 1.x coordinates), jOOQ 3.21.10 + nu.studer 10.2.1,
  drop `hibernate-types-4` → `@JdbcTypeCode(SqlTypes.JSON)`, Kotlin 2.5.0. Postgres images →
  `postgres:18.6-alpine` in compose, CI and tests from the single catalog key.
* **P4 — module skeleton.** Create `kashubian/…` tree, empty sources, settings includes with
  the architecture comment, per-module `build.gradle.kts` with the edge list; app boots with
  the old code still in one legacy source set (temporarily included).
* **P5 — move by slice (additive).** shared → config → infrastructure → persistence (incl.
  jooq/flyway plugin configs and migration resources) → entry out/impl. GraphQL schema slices
  move to module resources and app merges them via `spring.graphql.schema.locations`. After
  each slice: its tests are green at the new place; the old copy is deleted in the same
  commit only when nothing references it.
* **P6 — boundaries.** Make every `impl` class `internal`, strip DTOs/interfaces from nothing
  but `out`, add a contract-boundary test in the style of contra's `checkContractBoundary`
  (no store type appears in an `out` signature that doesn't need it; `out` has no Spring
  annotations).
* **P7 — docs and skills.** README (stack, running, tests sections — Testcontainers/
  `api.version` section becomes history), the settings-include comment, and update the local
  `.opencode/skills/kashubian-*` skills to the new paths; delete this plan or mark it done.

## 5. Decisions to make before starting (defaults are the contra-be answer)

* **D1 — Boot target**: 4.2.1 (newest) vs 4.1.2 (what contra-be pins, longer support window
  in its config). Default: 4.2.1, realign contra later.
* **D2 — JDK**: **decided 2026-12-29: 25** (newest LTS; contra-be's 21 may be raised to match
  later). Install a Temurin 25 alongside the existing 17/21 before P2 starts.
* **D3 — validators**: keep the 17 Bean-Validation annotations (zero behaviour risk) vs
  convert to plain `BusinessRuleViolation` checks like contra. Default: keep for now, convert
  in a later decision log.
* **D4 — spring-boot-admin**: bump to 4.2.0 or delete client+server+ui (a hobby deployment
  watching itself). Default: delete — it is the only consumer of `ADMIN_*` env vars.
* **D5 — MapStruct**: bump to 1.7.0 vs hand-write 3 mappers (kills kapt). Default: bump now,
  hand-write in a later phase.
* **D6 — Jetty**: keep the Jetty starter vs default Tomcat. Default: keep.
* **D7 — Spock**: 2.5-groovy-4.0 (keep all specs) vs migrate to JUnit/kotlin-test like
  contra-be. Default: keep Spock — the specs are a real asset.
* **D8 — sound files**: keep inside the entry aggregate (the `UPLOAD_SOUND_FILE` event and
  replay live there today) vs model it as a `modules:file` facility like contra's §8.32.
  Default: keep inside entry; the contra facility exists because *many* aggregates attach
  files, here only one does.

## 6. Appendix — skills useful for this work (from the 2026-12-29 registry research)

Already local (written for this repo): `.opencode/skills/kashubian-seed-data`,
`kashubian-run-test`, `kashubian-backend-architecture` — P7 must update their paths.

Install from [skills.sh](https://skills.sh) for the duration of the upgrade (copy the folder
into `~/.config/opencode/skills/` or `npx skills add <owner>/<repo>`):

* `github/awesome-copilot` → `java-springboot`, `kotlin-springboot`, `java-testcontainers`,
  `javax-to-jakarta-migration` (P2 directly), `spring-security`
* `affaan-m/ecc` → `springboot-patterns`, `springboot-tdd`, `jpa-patterns`, `kotlin-patterns`
* `jvm-skills/jvm-skills` → `jooq-best-practices` (the only real jOOQ skill in the registry)
* `rrezartprebreza/spring-boot-skills` → `flyway-migrations`; `jabrena/plinth` →
  `313-frameworks-spring-db-migrations-flyway`
* `kotlin/kotlin-agent-skills` (JetBrains) → `kotlin-backend-jpa-entity-mapping`
* `apollographql/skills` → `graphql-schema`, `graphql-operations`
* `supabase/agent-skills` → `supabase-postgres-best-practices`
* `obra/superpowers` → `test-driven-development`, `verification-before-completion`,
  `systematic-debugging` (fits the every-phase-green rule)
* `vercel-labs/skills` → `find-skills` (lets the agent discover registry skills mid-work)
