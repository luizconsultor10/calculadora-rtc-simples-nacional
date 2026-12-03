
# Etapa 1: Obter os scripts oficiais do banco
FROM alpine:3.21 AS flyway-source

RUN apk add --no-cache git

RUN git clone --depth 1 \
    https://github.com/luizconsultor10/calculadora-rtc-regime-regular.git \
    /tmp/regime-regular

# Etapa 2: Compilar a calculadora
FROM maven:3-eclipse-temurin-25 AS builder

WORKDIR /app

COPY pom.xml ./
COPY src ./src

# Aproveita as migrações da primeira calculadora
COPY --from=flyway-source /tmp/regime-regular/flyway ./flyway

# Gera o banco SQLite oficial
RUN mkdir -p ./calculadora/db

RUN mvn flyway:migrate \
    -Dflyway.configFiles=./flyway/flyway-pro.conf \
    --batch-mode --errors

# Compila a calculadora do Simples Nacional
RUN mvn clean package -DskipTests --batch-mode

# Etapa 3: Executar a API
FROM eclipse-temurin:25-jre

WORKDIR /app

COPY --from=builder /app/target/api-simples-nacional.jar ./api-simples-nacional.jar

COPY --from=builder /app/calculadora/db ./calculadora/db

EXPOSE 8080

CMD ["sh", "-c", "java -Dspring.profiles.active=offline -Dserver.port=${PORT:-8080} -jar api-simples-nacional.jar"]
