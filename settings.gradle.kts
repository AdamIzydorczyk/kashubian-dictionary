rootProject.name = "kashubian-dic"

// Everything the application builds lives in one directory, `kashubian/`: the composition root
// `:kashubian:app`, the plumbing `:kashubian:infrastructure`, and `kashubian/modules/` with the
// rest. The repository root therefore holds the build definition, the compose stack, the Dockerfile,
// the CI workflow and the README, plus one directory that is the application itself.
// The shape is contra-be's (REFACTOR_PLAN.md §2): the same out/impl pairs, the same role words.
//
// Under `kashubian/modules/` what sits directly is a group, never a Gradle project, and each name
// answers one question: what kind of thing lives here?
//
//   shared         the shared kernel: the error contract, the extensions, the GraphQL paging and
//                  criteria primitives, the path constants - named by every other group
//   persistence    the write model: the JPA entities and Spring Data stores, the event table,
//                  the jOOQ-generated schema sources, the one Flyway history, the jOOQ finder
//                  machinery of the GraphQL read model
//   context        the aggregates - and this schema has exactly one: `kashubian-entry`.
//                  `Meaning`, `Example`, `Proverb`, `Translation`, ... are nested children of the
//                  entry root (no own routes, no own module), so they live inside its pair
//
// Every module except :kashubian:app, :kashubian:config, :kashubian:infrastructure and
// :kashubian:modules:shared is a pair:
//
//  * `<name>:out`   what other modules compile against - interfaces and DTOs only,
//  * `<name>:impl`  the implementation, which nothing above may name (Kotlin `internal` is
//    enforced per Gradle module, so the classes cannot even be referenced).
//
// The include order below is the dependency direction. The edges are exactly these (each module
// build file repeats its own):
//
//   shared               no edge, the bottom of the graph
//   config               no edge, a leaf beside `shared`: the properties and their classes
//   infrastructure       config (api) - the only module edge infrastructure has
//   persistence:out      shared, config
//   persistence:impl     its own out, infrastructure, shared
//   entry:out            persistence:out, shared
//   entry:impl           its own out (api), persistence:out, infrastructure, shared
//   app                  the `out` modules at compile time, the `impl` modules runtimeOnly,
//                        plus config and infrastructure
//
// P3 (REFACTOR_PLAN.md): the tree is the skeleton; the old single source set currently lives in
// `:kashubian:app` and P4 moves it into the modules slice by slice.
include(
    ":kashubian:modules:shared", // the error contract, the extensions, the paging and criteria
    // primitives, the path constants
    ":kashubian:config", // the application's own configuration: `application.properties` and the
    // property classes that bind it (split into yaml in P4, §8.54 contra-style)
    ":kashubian:infrastructure", // technical plumbing: TransactionSupport, the jOOQ DSLContext,
    // AuditingInformation, the Clock
    ":kashubian:modules:persistence:out", // the store contracts and the event contracts of the write
    // model, and the stored enums (`values` lives with the store, contra §8.36)
    ":kashubian:modules:persistence:impl", // the JPA entities and repositories, the event table, the
    // jOOQ generated sources, the Flyway history, the jOOQ finder machinery
    ":kashubian:modules:context:kashubian-entry:out", // the entry aggregate's contracts: operations,
    // command and view DTOs, the graph types
    ":kashubian:modules:context:kashubian-entry:impl", // the write rules and validators, the REST and
    // graph adapters, the REST-only finders, the mappers, the seeder
    ":kashubian:app", // Spring Boot application: wiring, security chain, integration tests
)

// One repository definition for every module, contra-style; the per-module build files stay
// about edges only.
dependencyResolutionManagement {
    repositories {
        mavenCentral()
    }
}
