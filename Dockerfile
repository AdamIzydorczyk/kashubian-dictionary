# Base image history: openjdk:17-jdk-alpine was retired from Docker Hub, then the
# project moved to JDK 25 with the Boot 4 upgrade (REFACTOR_PLAN.md decision D2).
# The jar lives in :kashubian:app since the P3 module skeleton (REFACTOR_PLAN.md §2).
FROM eclipse-temurin:25-jdk-alpine
LABEL maintainer="Adam Izydorczyk"
COPY kashubian/app/build/libs/kashubian-app.jar kashubian-app.jar
ENTRYPOINT ["java", "-jar", "-Xms1024m", "-Xmx4096m", "-XX:+UseG1GC", "/kashubian-app.jar"]
EXPOSE 8080
