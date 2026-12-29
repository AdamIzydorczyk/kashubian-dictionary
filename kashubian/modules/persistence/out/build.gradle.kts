import nu.studer.gradle.jooq.JooqEdition.OSS
import java.lang.System.getenv

plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.jooq) // the generated schema is the store's vocabulary: the read models
    // above the boundary compile against it, so it belongs to the contract module
}

description = "Contracts of the write model: the generated `entitysearch` schema (the store's vocabulary), the stored enums in `entry/values`; the store interfaces arrive with P5"

dependencies {
    implementation(platform(libs.spring.boot.dependencies))
    // the generated tables/records/POJOs are jOOQ types
    implementation(libs.spring.boot.starter.jooq)
    // api: the store contracts carry json types (the event payload, the variation field of a
    // draft) and Jackson-annotated view records
    api(libs.jackson.module.kotlin)

    // api: the change events carry the shared operation type, and the store contracts are seen
    // by every aggregate above
    api(project(":kashubian:modules:shared"))
    api(project(":kashubian:config"))

    // the classpath the code generator itself runs on: the JDBC driver to reach the schema
    // and the XML binding jOOQ's generator loads
    jooqGenerator(libs.jakarta.xml.bind.api)
    jooqGenerator(libs.postgresql.jdbc)
}

jooq {
    // [versions].nu-studer-jooq is the plugin, [versions].jooq is the library.
    version.set(libs.versions.jooq.get())
    edition.set(OSS)

    configurations {
        create("main") {
            jooqConfiguration.apply {
                jdbc.apply {
                    driver = "org.postgresql.Driver"
                    url = getenv("DB_URL")
                    user = getenv("DB_USER")
                    password = getenv("DB_PASSWORD")
                }
                generator.apply {
                    name = "org.jooq.codegen.DefaultGenerator"
                    database.apply {
                        name = "org.jooq.meta.postgres.PostgresDatabase"
                        inputSchema = "public"
                        excludes = "flyway_schema_history"
                    }
                    generate.apply {
                        isDeprecated = false
                        isRecords = true
                        isImmutablePojos = true
                        isFluentSetters = true
                    }
                    target.apply {
                        packageName = "tk.aizydorczyk.kashubian.persistence.out.entitysearch"
                        directory = "build/generated/source/jooq/main"
                    }
                    strategy.name = "org.jooq.codegen.DefaultGeneratorStrategy"
                }
            }
        }
    }
}

tasks {
    named("generateJooq") {
        // the schema the generator reads is the one the persistence implementation's Flyway
        // history produces
        dependsOn(":kashubian:modules:persistence:impl:flywayMigrate")
    }
}
