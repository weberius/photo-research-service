FROM gradle:8.10.2-jdk21-alpine as build
WORKDIR /workspace/app

COPY build.gradle.kts settings.gradle.kts ./
COPY src src

RUN gradle build -x test --no-daemon
RUN mkdir -p build/dependency && (cd build/dependency; jar -xf ../libs/*[!plain].jar)

FROM eclipse-temurin:21-jre-alpine
VOLUME /tmp
ARG DEPENDENCY=/workspace/app/build/dependency
COPY --from=build ${DEPENDENCY}/BOOT-INF/lib /app/lib
COPY --from=build ${DEPENDENCY}/META-INF /app/META-INF
COPY --from=build ${DEPENDENCY}/BOOT-INF/classes /app
ENTRYPOINT ["java","-cp","app:app/lib/*","com.photocommunity.research.PhotoResearchServiceApplicationKt"]
