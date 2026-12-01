FROM node:22-bookworm-slim AS web
WORKDIR /src
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
ENV EXPO_PUBLIC_API_URL_WEB=/api
RUN npm run build:web

FROM eclipse-temurin:21-jdk AS api
WORKDIR /src
COPY backend/.mvn .mvn
COPY backend/mvnw backend/pom.xml ./
COPY backend/src src
RUN ./mvnw -B -P hosted-demo -DskipTests package && cp target/tpoDA-*.jar /auctionpro.jar

FROM nginx:alpine
RUN apk add --no-cache bash openjdk21-jre-headless tini
ENV PORT=10000 BACKEND_ADDRESS=127.0.0.1:8080 \
    SPRING_PROFILES_ACTIVE=hosted-demo JAVA_TOOL_OPTIONS="-Xmx192m -XX:+UseSerialGC -XX:ActiveProcessorCount=2"
COPY frontend/nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=web /src/dist /usr/share/nginx/html
COPY --from=api /auctionpro.jar /app/auctionpro.jar
COPY scripts/start-hosted-demo.sh /app/start-hosted-demo.sh
EXPOSE 10000
ENTRYPOINT ["tini", "-g", "--", "bash", "/app/start-hosted-demo.sh"]
