plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "The application's own configuration: `application.properties` (split into yaml in P4) and the property classes that bind them"

// No edge, a leaf beside `shared` (the edge list of §2 of REFACTOR_PLAN.md): this module names
// no other module, and nothing but `:kashubian:app` publishes its resources.
