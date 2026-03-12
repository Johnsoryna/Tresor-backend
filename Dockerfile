# First part
#============

# Build with Maven + JDK 17
FROM maven:3.9-eclipse-temurin-17 AS build

# Setup working directory 
WORKDIR /App

# Copy the pom.xml file to the image
COPY ./pom.xml /App/

# Cache maven dependencies
RUN mvn dependency:resolve

# Copy the entire src directory to the image
COPY ./src /App/src

# Build the app
RUN mvn clean package -Dmaven.test.skip=true

# Current dir is /App
# ==> You will find the result in folder target/ 

# Second part
#============

# Small runtime image with JRE 17
FROM eclipse-temurin:17-jre-alpine

# Set working directory 
WORKDIR /App

# copy jar form first image to second image
COPY --from=build /App/target/*.jar /App/

# db has to start for backend
COPY wait-for-db.sh /usr/local/bin/wait-for-db.sh
RUN chmod +x /usr/local/bin/wait-for-db.sh

# Expose Port
EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java -jar *.jar"]