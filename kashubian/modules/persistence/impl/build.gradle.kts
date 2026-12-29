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
    alias(libs.plugins.kotlin.spring) // the store carries @Transactional - it must be openable
    alias(libs.plugins.flyway) // the one Flyway history of the application lives in this module
}

description = "Implementation of the write model: the jOOQ store behind KashubianEntryStore, the event table, the Flyway history, the SQL the aggregate reconciliation runs"

dependencies {
    implementation(platform(libs.spring.boot.dependencies))

    // the store is jOOQ over the generated `entitysearch` schema - the project's one query
    // language; the jsonb payload/variation trees are tools.jackson
    implementation(libs.spring.boot.starter.jooq)
    implementation(libs.jackson.module.kotlin)

    // compileOnly: only the base class of the one Java migration (`V1_0_10__Backfill_word_forms`)
    // is needed here; the Flyway engine itself runs in the application (spring-boot-starter-flyway)
    // and in the `flywayMigrate` task (the buildscript classpath above), never in this jar
    compileOnly(libs.flyway.core)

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
    // `V1_0_10__Backfill_word_forms` is a Java migration, and this task cannot load Java
    // migrations at all (the Flyway Gradle plugin resolves nothing but SQL from `locations`), so a
    // database the *application* has migrated — anyone who ran bootRun, and production — has a
    // 1.0.10 in its history that this task cannot see, which would stop the build. The pattern
    // syntax is `type:state` (no version), so what is excused here is any *missing* migration, and
    // only in this task: pending, future, failed and checksum-drifted migrations still fail it, and
    // the application's own Flyway run — startup, and every spec's Testcontainers database — still
    // validates everything, so a renamed or deleted migration file is caught the moment the schema
    // is actually used. See the KDoc of that migration for why the move and the drop stay one
    // migration in spite of this.
    ignoreMigrationPatterns = arrayOf("*:missing")
}
