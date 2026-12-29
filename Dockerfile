# Base image history: openjdk:17-jdk-alpine was retired from Docker Hub, then the
# project moved to JDK 25 with the Boot 4 upgrade (REFACTOR_PLAN.md decision D2).
FROM eclipse-temurin:25-jdk-alpine
LABEL maintainer="Adam Izydorczyk"
COPY build/libs/kashubian-dic.jar kashubian-dic.jar
ENTRYPOINT ["java", "-jar", "-Xms1024m", "-Xmx4096m", "-XX:+UseG1GC", "/kashubian-dic.jar"]
EXPOSE 8080
