plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "Implementation of the kashubian-entry aggregate: the write rules and validators, the REST and graph adapters, the REST-only finders, the mappers, the seeder; `graphql/kashubian_entry.graphqls` becomes this module's resource in P4"

dependencies {
    // api: this module provides the beans behind those interfaces, and the wiring of the
    // application hands them out as the `entry.out` types
    api(project(":kashubian:modules:context:kashubian-entry:out"))

    // implementation: everything this module adds is invisible from the outside - the operation
    // implementations, the controllers, the resolvers and the mappers are all `internal`
    implementation(project(":kashubian:modules:persistence:out")) // the store contracts
    implementation(project(":kashubian:infrastructure")) // TransactionSupport, AuditingInformation
    implementation(project(":kashubian:modules:shared")) // path constants, validation messages, extensions
}
