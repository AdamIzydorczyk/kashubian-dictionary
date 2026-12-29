import nu.studer.gradle.jooq.JooqEdition.OSS
import org.gradle.api.tasks.testing.logging.TestExceptionFormat
import org.gradle.api.tasks.testing.logging.TestLogEvent.FAILED
import org.gradle.api.tasks.testing.logging.TestLogEvent.PASSED
import org.gradle.api.tasks.testing.logging.TestLogEvent.SKIPPED
import org.gradle.api.tasks.testing.logging.TestLogEvent.STANDARD_ERROR
import org.gradle.api.tasks.testing.logging.TestLogEvent.STANDARD_OUT
import org.gradle.api.tasks.testing.logging.TestLogEvent.STARTED
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile
import java.lang.System.getenv

buildscript {
    repositories {
        mavenCentral()
    }
    dependencies {
        // The flywayMigrate task runs on the buildscript classpath, and Flyway 10+ keeps
        // Postgres support in a separate artifact; the JDBC driver is needed there too.
        classpath("org.flywaydb:flyway-database-postgresql:13.15.0")
        classpath("org.postgresql:postgresql:42.7.15")
    }
}

plugins {
    alias(libs.plugins.spring.boot)
    alias(libs.plugins.flyway)
    alias(libs.plugins.jooq)
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
    alias(libs.plugins.kotlin.jpa)
    alias(libs.plugins.kotlin.allopen)
    groovy
}

// group/version come from the root build; P3 (REFACTOR_PLAN.md): :kashubian:app is the module
// the old single source set lives in until P4 moves it out slice by slice.

repositories {
    mavenCentral()
}

configurations {
    all {
        exclude("org.springframework.boot", "spring-boot-starter-logging")
    }
}

dependencies {
    // The application is the composition root, so it is the one module that sees both sides: the
    // `out` contracts at compile time and the `impl` jars at runtime (the edge list of §2 of
    // REFACTOR_PLAN.md; empty until P4 moves code, declared now because it is the architecture).
    implementation(project(":kashubian:modules:shared"))
    implementation(project(":kashubian:config")) // the properties of the Boot jar and the classes
    // that bind them: the composition root is what publishes them
    implementation(project(":kashubian:infrastructure")) // TransactionSupport, the Clock
    implementation(project(":kashubian:modules:persistence:out")) // the store and event contracts
    implementation(project(":kashubian:modules:context:kashubian-entry:out")) // the aggregate's contracts
    // the write model and the aggregate beans, as jars: the stores, the migrations, the controllers
    runtimeOnly(project(":kashubian:modules:persistence:impl"))
    runtimeOnly(project(":kashubian:modules:context:kashubian-entry:impl"))

    // Spring Boot 4 dropped the io.spring.dependency-management plugin: the BOM is a
    // plain platform() now, and every version-less library below resolves through it.
    implementation(platform(libs.spring.boot.dependencies))

    implementation(libs.spring.boot.starter.data.jpa)
    implementation(libs.spring.boot.starter.security)
    implementation(libs.spring.boot.starter.jooq)
    implementation(libs.spring.boot.starter.webmvc) {
        exclude("org.springframework.boot", "spring-boot-starter-tomcat")
    }
    implementation(libs.spring.boot.starter.graphql)
    implementation(libs.spring.boot.starter.log4j2)
    implementation(libs.spring.boot.starter.actuator)
    // Flyway moved out of the core starters in Boot 4, and its Postgres dialect is
    // a separate artifact since Flyway 10.
    implementation(libs.spring.boot.starter.flyway)
    implementation(libs.flyway.database.postgresql)
    implementation(libs.spring.boot.starter.validation)
    // MapStruct/kapt dropped (decision D5, forced by reality): Kotlin 2.x kapt stubs expose
    // the kotlin-jpa no-arg constructor, and MapStruct then maps entity `val` properties away.
    // KashubianEntryMapper is hand-written; no annotation processors remain.
    implementation(libs.spring.boot.starter.jetty)
    // Boot 4 ships Jackson 3 (tools.jackson.*); only jackson-annotations stays on com.fasterxml.
    implementation(libs.jackson.module.kotlin)
    implementation(libs.kotlin.reflect)
    implementation(libs.postgresql)
    implementation(libs.springdoc)
    implementation(libs.graphql.extended.scalars)
    // EasyRandom backs ExampleVariationsGenerator (GET /custom-query/variation-example);
    // the former JavaFaker/EasyRandom *seeding* is gone, this use is not.
    implementation(libs.easy.random)
    jooqGenerator(libs.jakarta.xml.bind.api)
    jooqGenerator(libs.postgresql.jdbc)
    testImplementation(libs.spring.boot.starter.test)
    testImplementation(libs.spring.boot.starter.webmvc.test)
    testImplementation(libs.spock.core)
    testImplementation(libs.spock.spring)
    testImplementation(libs.groovy.all) {
        // groovy-yaml drags the whole Jackson 2 stack onto the test classpath; jOOQ then
        // prefers its Jackson 2 converter and can't map jsonb into tools.jackson JsonNode
        // ("Cannot construct instance of tools.jackson.databind.JsonNode"). Nothing in the
        // specs uses Groovy YAML/JSON helpers, so drop it.
        exclude("com.fasterxml.jackson.core")
        exclude("com.fasterxml.jackson.dataformat")
        exclude("com.fasterxml.jackson")
    }
    // Testcontainers 2 renamed the artifacts and speaks the modern Docker Engine API
    // natively (the api.version=1.40 workaround of 1.x is gone); there is no :spock
    // module any more, but TestConfig starts its container manually anyway.
    testImplementation(libs.testcontainers)
    testImplementation(libs.testcontainers.postgresql)
}

tasks.withType<KotlinCompile> {
    compilerOptions {
        freeCompilerArgs.add("-Xjsr305=strict")
    }
}

tasks.bootRun {
    jvmArgs = listOf("-Xms1g", "-Xmx2g")
}

tasks.bootJar {
    archiveFileName.set("${archiveBaseName.get()}.${archiveExtension.get()}")
}

tasks.withType<Test> {
    useJUnitPlatform()
    testLogging {
        events(STARTED,
                FAILED,
                PASSED,
                SKIPPED,
                STANDARD_ERROR,
                STANDARD_OUT)
        exceptionFormat = TestExceptionFormat.FULL
        showExceptions = true
        showCauses = true
        showStackTraces = true
        debug {
            events(STARTED,
                    FAILED,
                    PASSED,
                    SKIPPED,
                    STANDARD_ERROR,
                    STANDARD_OUT)
            exceptionFormat = TestExceptionFormat.FULL
        }
        info.events = debug.events
        info.exceptionFormat = debug.exceptionFormat

        val failedTests = mutableListOf<TestDescriptor>()
        val skippedTests = mutableListOf<TestDescriptor>()
        addTestListener(object : TestListener {
            override fun beforeSuite(suite: TestDescriptor) {}
            override fun beforeTest(testDescriptor: TestDescriptor) {}
            override fun afterTest(testDescriptor: TestDescriptor, result: TestResult) {
                when (result.resultType) {
                    TestResult.ResultType.FAILURE -> failedTests.add(testDescriptor)
                    TestResult.ResultType.SKIPPED -> skippedTests.add(testDescriptor)
                    else -> {}
                }
            }

            override fun afterSuite(suite: TestDescriptor, result: TestResult) {
                if (suite.parent == null) { // root suite
                    logger.lifecycle("----")
                    logger.lifecycle("Test result: ${result.resultType}")
                    logger.lifecycle("Test summary: ${result.testCount} tests, " +
                            "${result.successfulTestCount} succeeded, " +
                            "${result.failedTestCount} failed, " +
                            "${result.skippedTestCount} skipped")
                    if (failedTests.isNotEmpty()) {
                        logger.lifecycle("\tFailed Tests:")
                        failedTests.forEach {
                            parent?.let { parent ->
                                logger.lifecycle("\t\t${parent.name} - ${it.name}")
                            } ?: logger.lifecycle("\t\t${it.name}")
                        }
                    }

                    if (skippedTests.isNotEmpty()) {
                        logger.lifecycle("\tSkipped Tests:")
                        skippedTests.forEach {
                            parent?.let { parent ->
                                logger.lifecycle("\t\t${parent.name} - ${it.name}")
                            } ?: logger.lifecycle("\t\t${it.name}")
                        }
                    }
                }
            }
        })
    }
}

flyway {
    locations = arrayOf("filesystem:./src/main/resources/db/migration")
    driver = "org.postgresql.Driver"
    url = getenv("DB_URL")
    user = getenv("DB_USER")
    password = getenv("DB_PASSWORD")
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
                        packageName = "tk.aizydorczyk.kashubian.crud.model.entitysearch"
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
        dependsOn(flywayMigrate)
    }

}
