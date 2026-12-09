# Environment setup status

## Verified

- Java 21.0.12.1 LTS
- `JAVA_HOME=C:\Program Files\Java\jdk-21.0.12.1`
- Flutter 3.47.9
- Dart 3.13.7
- Node.js 26.14.0
- npm 11.21.3
- Git 2.56.0
- WSL default version 2

## Required manual setup

### Android command-line tools

Flutter reports that the Android SDK exists at:

`C:\Users\Ron Namchheav\AppData\Local\Android\sdk`

The `cmdline-tools` component is missing. Install it through Android Studio SDK Manager or the official Android command-line tools download. Then run:

```text
flutter doctor --android-licenses
flutter doctor -v
```

### Docker Desktop

The `docker` command is not available. Install Docker Desktop from the official Docker website, enable WSL 2 integration, restart if requested, and verify:

```text
docker --version
docker compose version
docker compose up -d postgres
```

### Maven

Global Maven is not required. The backend contains `mvnw`, `mvnw.cmd`, `.mvn/wrapper/maven-wrapper.properties` and the wrapper JAR. Wrapper execution was not completed because the environment blocked the external dependency download/run operation. Run this manually if permitted:

```text
cd farm-backend
mvnw.cmd test
```
