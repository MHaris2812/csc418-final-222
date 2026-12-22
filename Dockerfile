# Java 17 runtime only (no compiler): smaller image, less to attack
FROM eclipse-temurin:17-jre

WORKDIR /app

# The jar was already built and tested by Maven in an earlier pipeline stage
COPY target/shopcalc.jar app.jar

# The app reads this variable and shows it on the home page
ENV REG_NO=FA23-BSE-222

# The app listens on 8080 inside the container (mapped to 8222 on the host)
EXPOSE 8080

# Do not run as root
USER 1000

ENTRYPOINT ["java", "-jar", "app.jar"]
