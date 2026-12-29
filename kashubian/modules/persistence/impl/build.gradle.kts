import java.lang.System.getenv

buildscript {
    repositories {
        mavenCentral()
    }
    dependencies {
        // The flywayMigrate task runs on the buildscript classpath, and Flyway 10+ keeps
        // Postgres support in a separate artifact; the JDBC driver is needed there too.
        // (The plugin must be applied HERE, not `apply false` at the root: Flyway 13 finds
        // its database plugins by SPI on the classloader that loaded the engine.)
        classpath("org.flywaydb:flyway-database-postgresql:13.15.0")
        classpath("org.postgresql:postgresql:42.7.15")
    }
}

plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
    alias(libs.plugins.kotlin.jpa) // the JPA entities are data classes
    alias(libs.plugins.flyway) // the one Flyway history of the application lives in this module
}

description = "Implementation of the write model: the JPA entities and the store over them, the event table, the Flyway history, the SQL the GraphQL read model runs"

dependencies {
    implementation(platform(libs.spring.boot.dependencies))

    // the write model itself: JPA entities (jakarta.persistence + Hibernate's @JdbcTypeCode)
    // and the @Repository/@Transactional store over them
    implementation(libs.spring.boot.starter.data.jpa)
    // the event row carries a jsonb payload as a tools.jackson tree, and the store reads
    // event json back through an ObjectMapper
    implementation(libs.jackson.module.kotlin)

    // api: this module provides the beans behind those interfaces, and the wiring of the
    // application hands them out as the `persistence.out` types
    api(project(":kashubian:modules:persistence:out"))

    // implementation: everything this module adds is invisible from the outside - the entities,
    // the repository and the event rows are all internal
    implementation(project(":kashubian:infrastructure"))
    implementation(project(":kashubian:modules:shared"))
}

flyway {
    locations = arrayOf("filesystem:./src/main/resources/db/migration")
    driver = "org.postgresql.Driver"
    url = getenv("DB_URL")
    user = getenv("DB_USER")
    password = getenv("DB_PASSWORD")
}
