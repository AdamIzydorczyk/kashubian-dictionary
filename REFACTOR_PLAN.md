# Refactor plan: single-module Spring Boot 2.7 monolith → contra-be-style multi-module + newest versions

> **STATUS: complete** (2026-12-29). P1–P6 executed and committed phase by phase
> (`a330205` P1, `3d9f979` P2, `9ba084c` P3, `8b6c02c`/`311f06e`/`520a2fd`/`45c693b`/`889f596`
> P4 slices 1–5, `d82b2fe` P5, P6 docs). Final gate: `./gradlew clean build bootJar` green,
> 29/29 Spock tests, `checkContractBoundary` passing. Two follow-ups extended the result:
> the store port (`5d3ca13`, `c063aee` — the `KashubianEntryStore` interface with Draft/Record
> models) and the replacement of the JPA write path by jOOQ (`KashubianEntryJooqStore`; the
> whole JPA/Hibernate stack is gone). Where reality forced a deviation from
> the letter of this plan, it is recorded in the "execution notes" under the affected phase —
> those notes are now the authoritative description of the layout (mirrored in README.md and
> the `.opencode/skills/` documents). The plan is kept as the migration record.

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
| Spring Boot | 2.7.4 | **4.2.1** in one hop | 4.0.11 goes EOL 2026-12-31; contra pins 4.1.2 (supported to 2027-07) — choose 4.2.1 and offer to realign contra later |
| Kotlin (jvm/spring/jpa/allopen plugins) | 1.6.21 | **2.5.0** (latest stable; contra pins 2.4.21) | kapt for MapStruct stays for now; KSP is a later option |
| `io.spring.dependency-management` | 1.0.13 | **dropped** | replaced by version catalog + `spring-boot-dependencies` BOM, exactly like contra's `libs.versions.toml` |
| Flyway (plugin + core) | 8.5.13 **and 9.2.0 duplicated** | Boot-managed **13.x** + `flyway-database-postgresql` + `spring-boot-starter-flyway` | delete the duplicate `flyway-core` lines; keep the Flyway Gradle plugin (newest) because `generateJooq` depends on `flywayMigrate` |
| nu.studer.jooq plugin | 7.1.1 | **10.2.1** | |
| jOOQ | 3.17.3 | **3.21.10** (OSS edition) | codegen config **stayed in `:persistence:out`** — measured: the codegen needs a live database (`flywayMigrate` → `generateJooq`), and the generated sources are what the store *and* the read-model query machinery compile against, so moving the config to `:persistence:impl` would make that module depend on the module that uses it |
| springdoc | `springdoc-openapi-ui` 1.6.11 | **`springdoc-openapi-starter-webmvc-ui` 3.3.1** | coordinates changed in Boot 3 (2.x), then 3.x for Boot 4; `/swagger-ui.html` path check in CI smoke |
| spring-boot-admin (client/server/ui) | 2.7.4 | **dropped** | **decided §D4: delete** — self-monitoring admin server, only consumer of `ADMIN_*` env vars; also removes the `AdminServerModule` Jackson-3 risk |
| `com.vladmihalcea:hibernate-types-4` | 2.18.0 | **dropped** | Hibernate 6+/7 has native `@JdbcTypeCode(SqlTypes.JSON)`; only `Event.kt` uses `JsonNodeBinaryType` |
| MapStruct | 1.5.2 (+kapt) | **1.7.0** | or hand-write the 3 mappers (contra-style) — decision §D5 |
| graphql-java-extended-scalars | 18.1 | newest release matching the Boot-managed graphql-java | only `GraphQLConfig.kt` uses `ExtendedScalars.Json`/`ObjectScalar`; verify against Boot 4's graphql-java |
| `jackson-module-kotlin` | com.fasterxml (BOM) | **`tools.jackson.module:jackson-module-kotlin`** | Boot 4 = Jackson 3 (`tools.jackson`), as contra already uses |
| PostgreSQL JDBC | 42.5.0 | BOM-managed (42.7.x) | remove the explicit pin |
| `org.yaml:snakeyaml` 1.28 pin | pinned ancient | pin removed | let the BOM manage it |
| Spock | 2.0-M2-groovy-3.0 (!) | **2.5-groovy-5.0** (`spock-core` + `spock-spring`) | stable release; the groovy-5.0 flavor is required because Gradle 9.9's groovy plugin puts Groovy 5.1.4 on the classpath (Spock's AST transform refuses a mismatched flavor) |
| Groovy | `org.codehaus.groovy:groovy-all` 3.0.13 | **`org.apache.groovy:groovy-all` 5.1.4** | codehaus coordinates are dead; the version must equal the Gradle-managed Groovy |
| Testcontainers | 1.20.6 (core/spock/postgresql) | **2.0.5** — new coordinates `org.testcontainers:testcontainers` + `org.testcontainers:testcontainers-postgresql` | **removes the `api.version=1.40` workaround** (TC2 speaks the modern Docker API); no `testcontainers-spock` artifact in 2.x — BaseTest already manages its own `@Shared static` container, keep that (no `spring-boot-testcontainers` needed while TestConfig wires it by hand) |
| `com.github.javafaker:javafaker` | present | **removed** | unused |
| `org.jeasy:easy-random-core` | present | **removed** | was kept for `ExampleVariationsGenerator` (GET `/custom-query/variation-example`), which generated a *sample* paradigm because no client could see the shape of one; that endpoint and the generator are gone with VARIATION_PLAN.md P3 — the shape is data (`form_slot`) and the entry query answers it |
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
* **P2 — straight to latest, one hop (user decision 2026-12-29: "use latest versions at
  all" — the 3.5.16 intermediate hop was skipped).** Boot 2.7.4 → **4.2.1** (BOM via
  `platform()` — the `io.spring.dependency-management` plugin is gone), Gradle 9.9.0,
  JDK 25 toolchain + `system.properties`/Dockerfile/CI, Kotlin 2.5.0,
  `javax→jakarta` (sed), Security 6→7 DSL (`EnableMethodSecurity`,
  `authorizeHttpRequests`/`requestMatchers`), Jackson 2→3 (`tools.jackson.*`,
  `JsonMapper.builder()`, jsr310 module dropped), spring-boot-admin **deleted** (§D4:
  `@EnableAdminServer`, three starters, `AdminServerModule`, all `spring.boot.admin.*`
  and `ADMIN_*` config), modular starters
  (`spring-boot-starter-webmvc`, `spring-boot-starter-flyway` + `flyway-database-postgresql`),
  springdoc 3.3.1, Boot Admin 4.2.0, Testcontainers 2.0.5 with the new
  `testcontainers-postgresql` coordinates (the `api.version=1.40` hack and the
  `testcontainers-spock`/shaded-Guava uses deleted), jOOQ 3.21.10 + nu.studer 10.2.1,
  Flyway plugin 13.15.0 (single version now), `hibernate-types-4` dropped for
  `@JdbcTypeCode(SqlTypes.JSON)`, Spock 2.5-groovy-5.0 + `org.apache.groovy` 5.1.4 (must
  match the Gradle-managed Groovy),
  <!-- P2 execution notes (behavior captured, verified against the old suite): -->
  - Boot 4 moved `@EntityScan` → `org.springframework.boot.persistence.autoconfigure`;
    removed the redundant naming-strategy properties (their old class paths are gone; the
    defaults are identical);
  - Jackson 3: `JsonMappingException`→`DatabindException`; the custom mapper bean must be
    typed `JsonMapper` (Boot's `jacksonJsonMapper` autoconfig only backs off to that type —
    typed as `ObjectMapper` it became a second `@Primary` bean);
  - Jackson 3's Kotlin module treats non-null constructor params without defaults as
    required creator properties → added Jackson-2-equivalent defaults (`priority = false`,
    `entryId/meaningId = 0`) to `KashubianEntryDto/OtherDto/AntonymDto/SynonymDto`;
  - Spring 7: `@LazyCollection` gone (→ `@OneToMany(fetch = EAGER)`), `ChannelProcessingFilter`
    gone (CorsFilter anchors to `SecurityContextHolderFilter`), `@AutoConfigureMockMvc` moved
    to `spring-boot-starter-webmvc-test`, `SecurityContext.authentication` null-annotated,
    and the `ViolationFieldError`/`ViolationObjectError` classes `ControllerExceptionHandler`
    grouped by are gone → split `allErrors` by `FieldError`/`ObjectError` type instead;
  - `spring.mvc.pathmatch.matching-strategy=ANT_PATH_MATCHER` removed (Framework 7 has only
    PATH_PATTERN_PARSER; all patterns here are PathPattern-compatible);
  - validators: `URI_TEMPLATE_VARIABLES_ATTRIBUTE` cast relaxed `LinkedHashMap`→`Map` (Spring
    6+ hands out an unmodifiable map — `HV000028`);
  - `findRandomWordOfTheDay`: Hibernate 7 no longer elides the REF_CURSOR registration for
    PG refcursor functions → replaced with the equivalent
    `select * from find_word_of_the_day(:seed) as j(...)` native query;
  - MapStruct/kapt dropped (see D5): the generated `KashubianEntryMapperImpl` lost all
    constructor-only `val` properties; mapper is hand-written now;
  - Spring GraphQL no longer dispatches async (Framework 7 removed async request types) →
    the CRUD/SoundFile specs perform `/graphql` directly, `asyncDispatch(...)` removed;
  - pgjdbc hands a `refcursor` back as a `java.sql.ResultSet` value in the single row of a
    one-column native query → `findRandomWordOfTheDay` casts and reads it directly;
  - jOOQ's `DefaultConverterProvider` picks the Jackson 2 converter whenever
    `com.fasterxml.jackson.databind` is on the classpath (then fails to map jsonb into
    `tools.jackson` nodes); Jackson 2 had no other business being on the test classpath —
    it leaked via `groovy-all → groovy-yaml`, now excluded;
  - GraphQL finders now append every joined id column to `ORDER BY` — the nested
    collection order was previously whatever the join plan produced (old PG/jOOQ chose
    DESC for meanings); id ASC is now deterministic and matches what the specs describe;
  - `WordOfTheDayFinderTest` expectations re-pinned to PG 18's `setseed()+random()`
    picks (3 / 5 / 2) — PostgreSQL changed its PRNG; values are deterministic for the
    pinned `postgres:18.6-alpine` test image.
  MapStruct 1.7.0, Postgres images → `postgres:18.6-alpine` in CI and tests.
* **P3 — module skeleton.** Create `kashubian/…` tree, empty sources, settings includes with
  the architecture comment, per-module `build.gradle.kts` with the edge list; app boots with
  the old code still in one legacy source set (temporarily included).
  <!-- P3 execution notes: -->
  - the legacy source set was moved (`git mv src → kashubian/app/src`) with the whole working
    build into `:kashubian:app`; the root keeps only conventions (plugins `apply false`,
    toolchain from `libs.versions.java`, `archivesName` scheme, wrapper from `libs.versions.gradle`);
  - Flyway/jOOQ plugins are NOT `apply false` at the root: that hoists the Flyway engine into
    the root plugin classloader, and Flyway 13 finds its database plugins by SPI **on that
    loader** — the applying module's `buildscript` `flyway-database-postgresql` then sits in a
    child loader → "No Flyway database plugin found". They are applied only in the module that
    runs them;
  - Boot jar is now `kashubian/app/build/libs/kashubian-app.jar` (Dockerfile updated);
    empty modules already carry the §2 edge list so P4 only moves code.
* **P4 — move by slice (additive).** shared → config → infrastructure → persistence (incl.
  jooq/flyway plugin configs and migration resources) → entry out/impl. GraphQL schema slices
  move to module resources and app merges them via `spring.graphql.schema.locations`. After
  each slice: its tests are green at the new place; the old copy is deleted in the same
  commit only when nothing references it.
  <!-- P4 execution notes (deviations from §2/§3, all behavior-neutral): -->
  - generated `entitysearch` moved to **persistence:out**, not impl: the GraphQL read models
    above the boundary name the generated tables, so the schema is the store's contract
    vocabulary (the jooq plugin + `jooqGenerator` classpath live there; `generateJooq`
    depends on `:persistence:impl:flywayMigrate`, and the Flyway plugin + migrations sit in
    persistence:impl — applied in-module for the SPI classloader reason from P3);
  - stored enums (`PartOfSpeechType/SubType`) → `persistence.out.entry.values` as planned;
  - store interfaces were **not** introduced: `entry:impl` (and app's remaining classes during
    the move) name `KashubianEntryRepository`/entities through a compile edge
    `→ persistence:impl`. Documented single-aggregate deviation: the write path is
    EntityManager-centric and an indirection-only interface adds nothing; introducing
    `KashubianEntryStore` in persistence:out is the P5 option if wanted;
  - `crud/event/*` carries the aggregate's own command DTOs, so the event contracts land in
    **entry.out** (not persistence.out — that would invert the dependency), and
    `TransactionEventListener` lands with the aggregate's sink in `entry.impl`;
  - shared carries the error contract, constants and the *generic* GraphQL/finder machinery;
    concrete graph models/criteria stay for entry.out (slice 5);
  - GraphQL schema slices: `kashubian_entry.graphqls` is a resource of **entry:impl**, and the
    config module sets `spring.graphql.schema.locations=classpath*:graphql/` — Boot 4's default
    (`classpath:graphql/**/`) scans a single classpath root and finds no slice in a dependency
    (silent 404 on /graphql, the whole GraphQL autoconfig backs off via `@ConditionalOnGraphQlSchema`);
  - the Bean-Validation guard stack lives with the command DTOs in **entry.out** (the constraint
    annotations are declared on the commands; a `@Constraint(validatedBy=…)` cannot reach into
    another module), which needs the kotlin-spring plugin there (validators are `@Transactional`)
    and an `entry.out → persistence:impl` edge for the stores it asks;
  - `AuditingInformation` → **shared** (it is the write envelope named by the event contracts;
    it cannot sit in `infrastructure` if `entry.out` names it); the event contracts →
    `entry.out.events`; the event-log sink (`TransactionEventListener`) → `entry.impl.command`;
  - `DataInitializer` → `entry.impl.command.SeedKashubianEntries`, and `seed/` (json + mock
    sounds) are entry:impl resources; registration stays component-scan (a `@Component`
    `ApplicationRunner` — an explicit app `@Bean` would add nothing).
  <!-- P5 execution notes: -->
  - implementation internals are now `internal` in Kotlin: every entry:impl class is
    `internal` except `WordOfTheDayFinder` (its Spock spec lives in app, see below) and the
    seed JSON binding helper data classes in `SeedKashubianEntries.kt`
    (internal classes stay public in bytecode, so component-scan, CGLIB and MVC handler
    mapping are unaffected);
  - the store interfaces of §3 were not introduced (decision recorded in the P4 notes):
    `internal` + the boundary check below is the enforceable equivalent for a single consumer;
  - contract boundary check: root task `checkContractBoundary` (wired into every module's
    `check`) rejects `import`s of `entry.impl.*` / `persistence.impl.*` / `infrastructure.*`
    from outside the edge lists it encodes — the two documented deviations
    (`entry:impl → persistence:impl`, `entry:out → persistence:impl` for the validators)
    are whitelisted there, everything else fails the build;
  - integration specs stay in `:kashubian:app` (it is the only place a full `@SpringBootTest`
    context exists); `WordOfTheDayFinderTest` therefore keeps `WordOfTheDayFinder` public.
  <!-- Follow-up (2026-12-29, closes the "store interface deferred" deviation): -->
  - the store port was introduced (contra-shaped Draft/Store/Record): `persistence.out` now
    carries `entry/store/KashubianEntryStore` (interface), `entry/command/*Draft` (the
    aggregate graph as the store receives it) and `entry/view/*Record` (event rows, hierarchy
    rows, word-of-the-day rows, sound files as the store hands them out); the JPA entities,
    all JPQL, the child-list reconciliation and the `find_*` function calls are private to
    `persistence.impl` again (its adapter class is `internal`);
  - the aggregate commands keep the business decisions (auditing, normalized* columns via
    `DraftNormalization`) and delegate persistence mechanics to the store; the validators ask
    the store interface, the event sink calls `recordEvent`;
  - both P4 deviations are therefore gone: `entry.out`/`entry.impl` have no
    `persistence.impl` edge and contain zero `jakarta.persistence` references;
    `checkContractBoundary` now allows `persistence.impl` imports only in the store module
    itself and the composition root; `:kashubian:app` holds it as `runtimeOnly` again;
  - the write path was then moved off JPA/Hibernate entirely: `KashubianEntryJooqStore`
    implements the same port with explicit jOOQ over the generated `entitysearch` tables
    (ids from the schema's sequences, jsonb as `org.jooq.JSONB` ↔ `ObjectNode` at the store
    edge, the positional child-list reconciliation as plain update/insert/delete — the FKs'
    `on delete cascade` does what `remove` relied on); the 14 entity classes, `JpaConfig`,
    `spring-boot-starter-data-jpa`/Hibernate and the `kotlin-jpa` plugin were deleted.
    Hibernate's `ddl-auto=validate` safety net is replaced by `generateJooq` compiling the
    store's own vocabulary from the migrated schema (schema drift fails at compile time);
  - the store port was then split contra-style — one focused interface per use case in
    `persistence.out.entry.store` (`KashubianEntryStore` write model,
    `KashubianEntrySoundFileStore`, `KashubianEntryEventStore`, `KashubianEntryQuestions`,
    `KashubianEntryHierarchyStore`, `WordOfTheDayStore`) and one jOOQ adapter per port in
    `persistence.impl.entry.command|query` (like contra's `StoreImpl`/`SearchImpl` pairs),
    each consumer now naming only the port it actually asks.
* **P5 — boundaries.** Make every `impl` class `internal`, strip DTOs/interfaces from nothing
  but `out`, add a contract-boundary test in the style of contra's `checkContractBoundary`
  (no store type appears in an `out` signature that doesn't need it; `out` has no Spring
  annotations).
* **P6 — docs and skills.** README (stack, running, tests sections — Testcontainers/
  `api.version` section becomes history), the settings-include comment, and update the local
  `.opencode/skills/kashubian-*` skills to the new paths; delete this plan or mark it done.

## 5. Decisions (defaults are the contra-be answer; statuses updated as phases run)

* **D1 — Boot target**: 4.2.1 (newest) vs 4.1.2 (what contra-be pins, longer support window
  in its config). **Decided 2026-12-29: 4.2.1**, realign contra later.
* **D2 — JDK**: **decided 2026-12-29: 25** (newest LTS; contra-be's 21 may be raised to match
  later). Temurin 25 installed at `~/tools/jdk-25`; `~/.gradle/gradle.properties` points
  Gradle at it, `org.gradle.java.installations.paths` also exposes the 17 kept for the
  pre-upgrade build.
* **D3 — validators**: keep the 17 Bean-Validation annotations (zero behaviour risk) vs
  convert to plain `BusinessRuleViolation` checks like contra. Default: keep for now, convert
  in a later decision log.
* **D4 — spring-boot-admin**: **decided 2026-12-29: deleted** in P2 — client+server+ui,
  `@EnableAdminServer`, `AdminServerModule` and every `spring.boot.admin.*`/`ADMIN_*`
  property are gone.
* **D5 — MapStruct**: **decided during P2 (2026-12-29): hand-written, MapStruct + kapt
  dropped.** Kotlin 2.x kapt stubs expose the kotlin-jpa no-arg constructor, and MapStruct
  1.7's generated mapper instantiates entities through it + setters, silently dropping every
  constructor-only `val` (`unmappedTargetPolicy = IGNORE` hid the damage). The plan's
  "hand-write the 3 mappers" option was pulled forward: `KashubianEntryMapper` is now plain
  Kotlin; no annotation processors remain in the build.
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
