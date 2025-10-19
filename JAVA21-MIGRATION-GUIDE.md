# Java 21 Migration Guide

This guide will walk you through the steps to complete your migration to Java 21 with Spring Boot 3.

## Prerequisites

✅ **Java 21 JDK Installation Completed**
   - OpenJDK 21.0.8 has been successfully installed
   - Verified with: `java -version`
   ```
   openjdk version "21.0.8" 2025-07-15
   OpenJDK Runtime Environment OpenLogic-OpenJDK (build 21.0.8+9-adhoc.Administrator.jdk21u)
   OpenJDK 64-Bit Server VM OpenLogic-OpenJDK (build 21.0.8+9-adhoc.Administrator.jdk21u, mixed mode, sharing)
   ```

## Migration Steps

### 1. Configure Java 21 Environment

1. Run the `setup-java21-env.bat` script as Administrator
   - The script will try to automatically detect your Java 21 installation
   - If not found, you'll need to enter the path manually
   - The script will configure JAVA_HOME and update your system PATH
2. Restart your terminal/console after running the script
3. Verify the configuration:
   - Run `check-java-env.bat` to verify your Java environment
   - You should see Java 21.x.x as the current version
   - Make sure JAVA_HOME points to your Java 21 installation

### 2. Code Migration

The following changes have been made to your project:

1. Updated `pom.xml`:
   - Changed Java version from 1.8 to 21
   - Upgraded Spring Boot from 2.7.18 to 3.2.3
   - Updated thymeleaf-extras-springsecurity5 to thymeleaf-extras-springsecurity6
   - Updated maven-war-plugin to version 3.4.0

### 3. Update javax to jakarta

Since you're upgrading to Spring Boot 3, you need to update all Java EE (javax.*) imports to Jakarta EE (jakarta.*):

1. Run the `migrate-javax-to-jakarta.bat` script to automatically update imports in all Java files
2. This script will replace:
   - `javax.persistence.*` → `jakarta.persistence.*`
   - `javax.validation.*` → `jakarta.validation.*`
   - `javax.annotation.*` → `jakarta.annotation.*`
   - `javax.servlet.*` → `jakarta.servlet.*`

### 4. Build and Test Your Project

After updating all the necessary files:

1. Run your project using `start-app.bat` or use Maven directly:
   ```
   mvnw.cmd clean compile
   ```

2. Fix any compilation errors related to the Java 21 or Spring Boot 3 migration
   - Most common errors will be related to Jakarta EE imports
   - Some Spring Security configuration may need updates

### 5. Potential Code Changes Needed

Since you've migrated from Spring Boot 2.x to 3.x, you may need to make the following changes:

1. **Jakarta EE instead of Java EE**:
   - Update imports from `javax.*` to `jakarta.*`
   - This includes annotations like `@Valid`, `@Email`, etc.

2. **Spring Security Changes**:
   - If you have custom security configurations, you may need to update them

3. **JPA Entity Changes**:
   - Check entity mappings for any deprecated annotations

4. **Test your application**:
   - Run the application to identify any compatibility issues
   - Address any compile or runtime errors

### 4. Running the Application

1. Start the application using `start-app.bat`
2. Build WAR file using `build-war.bat`

## Complete Migration Process

1. **Install Java 21** - Install the JDK from Eclipse Temurin
2. **Configure Environment** - Run `setup-java21-env.bat` as Administrator
3. **Verify Setup** - Run `check-java-env.bat` to confirm Java 21 is active
4. **Update Code** - Run `migrate-javax-to-jakarta.bat` to convert Java EE imports
5. **Update Spring Security** - Run `update-spring-security.bat` to update security configuration
6. **Build and Test** - Run `mvnw.cmd clean compile` to verify everything works
7. **Run Application** - Use `start-app.bat` to run the application

## Common Migration Issues

1. **Classpath Issues**:
   - If you encounter classpath issues, ensure JAVA_HOME is correctly set to your Java 21 installation
   - Restart your terminal or IDE after changing JAVA_HOME

2. **Dependencies Compatibility**:
   - Some dependencies may not be compatible with Java 21
   - Check the console for any compatibility warnings
   - Update dependencies to versions that support Java 21

3. **Spring Boot 3.x Migration Issues**:
   - Refer to the [Spring Boot 3.0 Migration Guide](https://github.com/spring-projects/spring-boot/wiki/Spring-Boot-3.0-Migration-Guide)
   - See `JAVA21-NEXT-STEPS.md` for common issues and solutions

## Troubleshooting

If you encounter issues during the migration:

1. Check the console for specific error messages
2. Verify Java version: `java -version` should show Java 21
3. Ensure all batch files are using the new Java 21 environment