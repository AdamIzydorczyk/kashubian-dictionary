package tk.aizydorczyk.kashubian.infrastructure.configuration

import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.context.annotation.Primary
import tools.jackson.core.JsonParser
import tools.jackson.databind.DeserializationContext
import tools.jackson.databind.DeserializationFeature
import tools.jackson.databind.deser.std.StdScalarDeserializer
import tools.jackson.databind.json.JsonMapper
import tools.jackson.databind.module.SimpleModule
import tools.jackson.module.kotlin.kotlinModule


@Configuration
class JacksonConfig {

    // Jackson 3 (Spring Boot 4): JsonMapper.builder() replaces `new ObjectMapper()`,
    // java.time needs no extra module any more, and the kotlin module moved to tools.jackson.
    // The bean type must be JsonMapper, not ObjectMapper: Boot 4's jacksonJsonMapper
    // auto-configuration only backs off in front of a JsonMapper-typed bean.
    @Bean
    @Primary
    fun objectMapper(): JsonMapper = JsonMapper.builder()
        .addModule(kotlinModule())
        .addModule(StringTrimModule())
        .enable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
        .build()

}

class StringTrimModule : SimpleModule() {
    init {
        this.addDeserializer(String::class.java, object : StdScalarDeserializer<String>(String::class.java) {
            override fun deserialize(p: JsonParser, ctxt: DeserializationContext): String {
                return p.valueAsString.trim()
            }
        })
    }
}
