plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
}

description = "Technical plumbing: TransactionSupport, the jOOQ DSLContext, AuditingInformation and its execution time, the Clock"

dependencies {
    // api: the plumbing hands the bound properties straight to its callers
    api(project(":kashubian:config")) // the only module edge infrastructure has
}
