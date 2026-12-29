plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "Cross aggregate building blocks: the error contract (ControllerExceptionHandler, ValidationErrorDto, ResponseDto), the extensions, the GraphQL paging and criteria primitives, the path constants"

// No cross module dependency on purpose: this module is the bottom of the graph (the edge list
// of §2 of REFACTOR_PLAN.md). Everything it holds is either a plain Kotlin type or an adapter of
// a framework type that belongs to the whole application rather than to one aggregate.
