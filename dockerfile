FROM maven:3.9-eclipse-temurin-25-alpine AS build
WORKDIR /app

# 1. Copy the ROOT pom and all module poms
COPY shared/pom.xml ./shared/
COPY producer/pom.xml ./producer/

# 2. Install the 'shared' module first so 'producer' can find it
COPY shared ./shared
RUN mvn install -pl shared -am  # -pl = project list, -am = also make dependencies

# 3. Now build the producer
COPY producer ./producer
WORKDIR /app/producer
RUN mvn clean package -DskipTests


# ==========================================
# STAGE 2: Runtime (JRE 25)
# ==========================================
# Switch to the small Runtime Environment for Java 25
FROM eclipse-temurin:25-jre-alpine

WORKDIR /app

# Professional standard: Non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Extract the JAR from the builder stage
COPY --from=build /app/producer/target/*.jar app.jar

# Standard Java 25 execution
# Optional: Added flags for better container memory management
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-Xmx512m", "-jar", "app.jar"]