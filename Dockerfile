
# --- 1단계: 공장(빌드) ---
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app
# ---- CACHED 순서 적용 ---
COPY gradlew .
COPY gradle/ gradle
COPY build.gradle.kts .
COPY settings.gradle.kts .
RUN ./gradlew dependencies --no-daemon
COPY src src
RUN ./gradlew bootJar --no-daemon

# --- 2단계: 배송 ---
FROM eclipse-temurin:21-jre
WORKDIR /app

# -- 일반 사용자 계정 만들기
RUN useradd --system --no-create-home app
COPY --from=build --chown=app:app /app/build/libs/*.jar app.jar
USER app

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]