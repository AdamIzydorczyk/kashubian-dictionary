plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "Implementation of the kashubian-entry aggregate: the creators/updaters/removers, the REST and graph adapters, the GraphQL finders over the generated schema, the REST-only finders, the mappers, the seeder; `graphql/kashubian_entry.graphqls` and `seed/` are this module's resources"

dependencies {
    implementation(platform(libs.spring.boot.dependencies))

    // REST adapters, the GraphQL query adapters (`DataFetchingEnvironment`), `@PreAuthorize`
    implementation(libs.spring.boot.starter.webmvc)
    implementation(libs.spring.boot.starter.graphql)
    implementation(libs.spring.boot.starter.security)
    implementation(libs.spring.boot.starter.validation)
    // the GraphQL finders build jOOQ queries over the generated schema
    implementation(libs.spring.boot.starter.jooq)
    implementation(libs.jackson.module.kotlin)
    implementation(libs.kotlin.reflect)
    // the OpenAPI `@Tag` of the REST adapters
    implementation(libs.springdoc)
    // ExampleVariationsGenerator (GET /custom-query/variation-example)
    implementation(libs.easy.random)

    // api: this module provides the beans behind those interfaces, and the wiring of the
    // application hands them out as the `entry.out` types
    api(project(":kashubian:modules:context:kashubian-entry:out"))

    // implementation: everything this module adds is invisible from the outside - the creators,
    // the controllers, the resolvers and the mappers are all internal (P5 makes that literal)
    implementation(project(":kashubian:modules:persistence:out")) // the store contracts
    implementation(project(":kashubian:modules:persistence:impl")) // entities and the store (P4 deviation)
    implementation(project(":kashubian:infrastructure")) // TransactionSupport
    implementation(project(":kashubian:modules:shared")) // path constants, extensions, envelopes
}
