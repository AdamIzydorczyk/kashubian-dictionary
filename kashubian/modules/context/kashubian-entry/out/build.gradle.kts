plugins {
    alias(libs.plugins.kotlin.jvm)
    // the validator stack carries Spring annotations (`@Transactional`) — the kotlin-spring
    // plugin must open them exactly as the single-module build did (P4 deviation noted in plan:
    // Bean-Validation guards are part of the write contract, so they live with the DTOs)
    alias(libs.plugins.kotlin.spring)
}

description = "Contracts of the kashubian-entry aggregate: the command DTOs with their validation rules, the view shapes, the graph types/criteria/paged models, the event contracts, the variation value shapes"

dependencies {
    implementation(platform(libs.spring.boot.dependencies))

    // the command DTOs carry the Bean-Validation contract (`@Validated` groups, constraints);
    // the deviations of P4: the constraint annotations *are* the write contract, so the whole
    // validator stack lives here, and the validators read the store through it
    implementation(libs.spring.boot.starter.validation)
    implementation(libs.spring.boot.starter.webmvc)
    // the commands document themselves with `@Schema` (the OpenAPI view of the contract), and
    // the validators run `@Transactional`
    implementation(libs.springdoc)
    implementation(libs.spring.tx)
    // the variation field of a command is a jsonb tree
    implementation(libs.jackson.module.kotlin)

    // api: the command and graph signatures name the stored enums and the shared envelopes -
    // whoever calls an operation also sees the boundary of the layers below
    api(project(":kashubian:modules:persistence:out"))
    api(project(":kashubian:modules:shared"))
}
