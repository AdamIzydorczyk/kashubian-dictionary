plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "Technical plumbing: TransactionSupport, the jOOQ DSLContext, AuditingInformation and its execution time, the Clock"

dependencies {
    // api: the plumbing hands the bound properties straight to its callers
    api(project(":kashubian:config")) // the only module edge infrastructure has

    implementation(platform(libs.spring.boot.dependencies))
    // `@Component`/`@Configuration` beans and the `@Transactional` annotations of
    // TransactionSupport; the event sink (TransactionEventListener) lives with the store it
    // writes, in `persistence.impl.event` (contra's placement), not here
    implementation(libs.spring.context)
    implementation(libs.spring.tx)
}
