package tk.aizydorczyk.kashubian.infrastructure.configuration

import org.springframework.beans.factory.annotation.Value
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.HttpMethod
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.core.userdetails.User
import org.springframework.security.core.userdetails.UserDetailsService
import org.springframework.security.provisioning.InMemoryUserDetailsManager
import org.springframework.security.web.SecurityFilterChain
import org.springframework.security.web.context.SecurityContextHolderFilter
import org.springframework.stereotype.Component
import org.springframework.web.cors.CorsConfiguration
import org.springframework.web.cors.CorsConfigurationSource
import org.springframework.web.cors.UrlBasedCorsConfigurationSource
import org.springframework.web.filter.OncePerRequestFilter
import tk.aizydorczyk.kashubian.crud.model.value.AnnotationConstants.Companion.FILE_PATH
import tk.aizydorczyk.kashubian.crud.model.value.AnnotationConstants.Companion.KASHUBIAN_ENTRY_PATH
import jakarta.servlet.FilterChain
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.HttpServletResponse


@Configuration
@EnableWebSecurity
@EnableMethodSecurity
class SecurityConfig(private val corsFilter: CorsFilter) {

    @Value("\${auth.credentials}")
    private lateinit var authCredentials: Array<String>

    @Bean
    fun filterChain(httpSecurity: HttpSecurity): SecurityFilterChain {
        // Spring Security 7 removed the old fluent chain (authorizeRequests/antMatchers)
        // and ChannelProcessingFilter; the CorsFilter anchors to SecurityContextHolderFilter,
        // keeping it first in the chain as before.
        httpSecurity
            .addFilterBefore(corsFilter, SecurityContextHolderFilter::class.java)
            .csrf { csrf -> csrf.disable() }
            .cors { cors -> cors.configurationSource(corsConfig()) }
            .sessionManagement { session ->
                session.sessionCreationPolicy(SessionCreationPolicy.STATELESS)
            }
            .authorizeHttpRequests { auth ->
                auth
                    .requestMatchers(
                        HttpMethod.GET,
                        "/",
                        "/actuator/health",
                        "/swagger-ui.html",
                        "/swagger-ui/**",
                        "/swagger-resources/**",
                        "/v3/**",
                        "/graphiql/**",
                        "/favicon.ico",
                        "/graphql",
                        "/custom-query/**",
                        "$KASHUBIAN_ENTRY_PATH$FILE_PATH"
                    ).permitAll()
                    .requestMatchers(HttpMethod.POST, "/graphql").permitAll()
                    .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                    .anyRequest().authenticated()
            }
            .formLogin { form -> form.disable() }
            .httpBasic { }
        return httpSecurity.build()
    }

    private fun corsConfig(): CorsConfigurationSource {
        return UrlBasedCorsConfigurationSource().apply {
            registerCorsConfiguration("/**",
                    CorsConfiguration().apply {
                        allowedOrigins = listOf("*")
                        allowedMethods = listOf("*")
                        allowedHeaders = listOf("*")
                        allowCredentials = true
                    }
            )
        }
    }

    @Bean
    fun userDetailsService(): UserDetailsService = authCredentials.map {
        val split = it.split(";", limit = 3)
        User.builder()
            .username(split[0])
            .password("{noop}${split[1]}")
            .roles(split[2])
            .build()
    }.let { InMemoryUserDetailsManager(it) }
}

@Component
class CorsFilter : OncePerRequestFilter() {
    override fun doFilterInternal(request: HttpServletRequest,
        response: HttpServletResponse,
        filterChain: FilterChain) {
        response.apply {
            setHeader("Access-Control-Allow-Origin", "*")
            setHeader("Access-Control-Allow-Methods", "*")
            setHeader("Access-Control-Allow-Headers", "*")
        }

        if ("OPTIONS" == request.method) {
            response.status = HttpServletResponse.SC_OK
        } else {
            filterChain.doFilter(request, response)
        }
    }

}

