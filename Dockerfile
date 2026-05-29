# ===== BUILD STAGE =====
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app

# Cache dependencies
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy source
COPY src ./src

# Build WAR
RUN mvn -B clean package -DskipTests

# ===== RUN STAGE =====
FROM tomcat:10.1-jdk21-temurin

# ⚠️ QUAN TRỌNG: set working dir đúng
WORKDIR /usr/local/tomcat

# Xóa app cũ
RUN rm -rf webapps/*

# Copy WAR vào ROOT
COPY --from=build /app/target/demo-1.0-SNAPSHOT.war webapps/ROOT.war

# Copy database vào đúng thư mục
COPY data.db /usr/local/tomcat/data.db

# Expose port
EXPOSE 8080

# ⚠️ FIX QUAN TRỌNG NHẤT: ép Tomcat chạy đúng thư mục
CMD ["sh", "-c", "cd /usr/local/tomcat && catalina.sh run"]
