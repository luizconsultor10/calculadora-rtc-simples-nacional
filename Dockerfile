# Estágio de compilação
FROM maven:3-eclipse-temurin-25 AS builder
WORKDIR /app

# Copia arquivos e dependências
COPY pom.xml .
COPY src ./src
COPY flyway ./flyway

# Compila gerando o JAR sem rodar testes demorados no deploy
RUN mvn clean package -DskipTests

# Estágio de execução
FROM eclipse-temurin:25-jre
WORKDIR /app

# Copia o JAR gerado
COPY --from=builder /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-Dspring.profiles.active=offline", "-jar", "app.jar"]
