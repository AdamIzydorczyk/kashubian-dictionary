package tk.aizydorczyk.kashubian

import org.springframework.beans.factory.annotation.Autowired
import org.springframework.core.io.ClassPathResource
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder
import spock.lang.Specification


import static java.nio.charset.StandardCharsets.UTF_8
import static org.springframework.http.MediaType.APPLICATION_JSON

class BaseTest extends Specification {

    @Autowired
    protected MockMvc mockMvc

    def authToken = "Basic YWRtaW46YWRtaW4="

    protected String asJsonString(String fileName) {
        // (was Testcontainers' shaded Guava Resources.toString - Testcontainers 2 dropped it)
        def resource = new ClassPathResource(fileName)
        return resource.inputStream.getText(UTF_8.name())
    }

    protected String asJsonQueryString(String fileName) {
        def findQuery = asJsonString(fileName)
                .replaceAll("\\n", "")
                .trim()
                .replaceAll(" +", " ")
        return "{ \"query\": \"$findQuery\" }"
    }

    protected MockHttpServletRequestBuilder prepareRequest(MockHttpServletRequestBuilder requestBuilder,
                                                           String requestBody) {
        return requestBuilder.content(requestBody)
                .header("Authorization", authToken)
                .contentType(APPLICATION_JSON)
                .accept(APPLICATION_JSON)
    }

}
