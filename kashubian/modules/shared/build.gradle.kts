plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "Cross aggregate building blocks: the error contract (ControllerExceptionHandler, ValidationErrorDto, ResponseDto), the extensions, the GraphQL paging and criteria primitives, the path constants"

// No cross module dependency on purpose: this module is the bottom of the graph (the edge list
// of §2 of REFACTOR_PLAN.md). Everything it holds is either a plain Kotlin type or an adapter of
// a framework type that belongs to the whole application rather than to one aggregate.

dependencies {
    implementation(platform(libs.spring.boot.dependencies))

    // the error contract is an HTTP/bean-validation adapter (`@RestControllerAdvice`,
    // `MethodArgumentNotValidException`, constraint violations)
    implementation(libs.spring.boot.starter.webmvc)
    implementation(libs.spring.boot.starter.validation)
    // the GraphQL paging/criteria primitives name `SelectedField` and jOOQ, exactly as the
    // finder machinery did when it lived in the single-module build
    implementation(libs.spring.boot.starter.graphql)
    implementation(libs.spring.boot.starter.jooq)
    // criteria expressions are reflected over with kotlin-reflect, jsonb values are JsonNode
    implementation(libs.kotlin.reflect)
    implementation(libs.jackson.module.kotlin)
    // Extensions.normalize()
    implementation(libs.commons.lang3)
}
