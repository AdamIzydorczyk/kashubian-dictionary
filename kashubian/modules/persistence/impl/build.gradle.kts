plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
    alias(libs.plugins.kotlin.jpa) // the JPA entities are data classes; P4 moves them here
}

description = "Implementation of the write model: the JPA entities and Spring Data stores, the event table, the jOOQ-generated `entitysearch` sources and their generator, the one Flyway history, the jOOQ finder machinery of the GraphQL read model"

dependencies {
    // api: this module provides the beans behind those interfaces, and the wiring of the
    // application hands them out as the `persistence.out` types
    api(project(":kashubian:modules:persistence:out"))

    // implementation: everything this module adds is invisible from the outside - the entities,
    // the repositories, the generated sources and the SQL of the finders are all internal
    implementation(project(":kashubian:infrastructure"))
    implementation(project(":kashubian:modules:shared"))
}

// P4 moves the jooq {} and flyway {} plugin configuration here together with the migrations and
// the entity sources; until then :kashubian:app owns them.
