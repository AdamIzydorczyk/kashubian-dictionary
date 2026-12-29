import org.jetbrains.kotlin.gradle.dsl.KotlinJvmProjectExtension

plugins {
    alias(libs.plugins.kotlin.jvm) apply false
    alias(libs.plugins.kotlin.spring) apply false
    alias(libs.plugins.kotlin.jpa) apply false
    alias(libs.plugins.kotlin.allopen) apply false
    alias(libs.plugins.spring.boot) apply false
    // The Flyway and jOOQ plugins are deliberately NOT declared here: applying them `apply false`
    // at the root hoists their engine into the root's plugin classloader, and Flyway 10+ looks its
    // database plugins up via SPI on that loader - the `buildscript` flyway-database-postgresql of
    // the applying module would then be invisible ("No Flyway database plugin found"). They belong
    // in the classloader of the one module that runs them (:kashubian:app until P4 moves it).
}

group = "tk.aizydorczyk.kashubian"
version = "0.0.1-SNAPSHOT"

// Keep the wrapper aligned with the Gradle version the build is developed against.
tasks.withType<Wrapper>().configureEach {
    gradleVersion = libs.versions.gradle.get()
    distributionType = Wrapper.DistributionType.BIN
}

// Conventions of every module, so a module's own build file says only one thing: which other
// modules it may see. That is the architecture, and it is the only thing that differs.
// During P3/P4 (REFACTOR_PLAN.md) the third-party dependencies still sit in :kashubian:app,
// which holds the old single source set; P4 gives each module its own edge list of libraries.
subprojects {
    plugins.withId("java") {
        extensions.configure<JavaPluginExtension>("java") {
            toolchain {
                languageVersion.set(JavaLanguageVersion.of(libs.versions.java.get().toInt()))
            }
        }

        // Gradle would name the jars of a module pair `out.jar` and `impl.jar`, so the Boot jar of
        // :kashubian:app, which keeps libraries by file name, would contain duplicates. The path
        // segments that say where a directory sits rather than what the jar is - `kashubian`,
        // `modules` - are therefore dropped: `kashubian-app.jar`, `kashubian-shared.jar`,
        // `kashubian-context-kashubian-entry-out.jar`.
        extensions.configure<BasePluginExtension>("base") {
            archivesName.set("kashubian-" + path.removePrefix(":kashubian:modules:").removePrefix(":kashubian:").replace(':', '-'))
        }
    }

    plugins.withId("org.jetbrains.kotlin.jvm") {
        extensions.configure<KotlinJvmProjectExtension>("kotlin") {
            compilerOptions {
                freeCompilerArgs.add("-Xjsr305=strict")
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Contract boundary check (P5, contra-be's ContractBoundaryCheck adapted): the
// internals of an implementation module may only be named through the edges this
// map documents. A new import of an impl type from anywhere else fails `check`.
// ---------------------------------------------------------------------------
val internalImportEdges: Map<String, Set<String>> = mapOf(
    // the aggregate's internals: only the aggregate itself and the composition root
    "tk.aizydorczyk.entry.impl." to setOf(
        "kashubian/modules/context/kashubian-entry/impl",
        "kashubian/app",
    ),
    // the store's internals: the store itself, the aggregate (documented P4 deviation: the
    // write path is EntityManager-centric), the command contract whose validators query it,
    // and the composition root
    "tk.aizydorczyk.persistence.impl." to setOf(
        "kashubian/modules/persistence/impl",
        "kashubian/modules/context/kashubian-entry/impl",
        "kashubian/modules/context/kashubian-entry/out",
        "kashubian/app",
    ),
    // framework plumbing: never reachable from the leaf modules (shared, config,
    // persistence.out, entry.out)
    "tk.aizydorczyk.infrastructure." to setOf(
        "kashubian/infrastructure",
        "kashubian/modules/persistence/impl",
        "kashubian/modules/context/kashubian-entry/impl",
        "kashubian/app",
    ),
)

val checkContractBoundary = tasks.register("checkContractBoundary") {
    group = "verification"
    description = "Fails when an internal of an implementation module is imported outside the documented edges"
    doLast {
        val violations = mutableListOf<String>()
        fileTree(projectDir) { include("kashubian/**/*.kt", "kashubian/**/*.groovy") }.forEach { file ->
            val module = file.relativeTo(projectDir).path.substringBefore("/src/")
            file.readLines().forEachIndexed { index, line ->
                if (!line.startsWith("import tk.aizydorczyk.")) return@forEachIndexed
                val imported = line.removePrefix("import ").substringBefore(" as ").trim()
                for ((internalPrefix, allowed) in internalImportEdges) {
                    if (imported.startsWith(internalPrefix) && module !in allowed) {
                        violations += "${file.relativeTo(projectDir)}:${index + 1}: $imported"
                    }
                }
            }
        }
        if (violations.isNotEmpty()) {
            throw GradleException(
                "Contract boundary violation - an implementation internal is named outside the documented " +
                    "edges:\n" + violations.joinToString("\n") +
                    "\nMove the type into the contract (out) module, or update the edge list in the root build.",
            )
        }
        logger.lifecycle("Contract boundary check passed.")
    }
}

subprojects {
    plugins.withId("java") {
        tasks.named("check") { dependsOn(checkContractBoundary) }
    }
}
