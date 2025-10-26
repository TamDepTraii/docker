@ECHO OFF
setlocal
set BASE_DIR=%~dp0
set MAVEN_OPTS=
set JAVA_EXE=java
if defined JAVA_HOME set JAVA_EXE=%JAVA_HOME%\bin\java.exe
"%JAVA_EXE%" %MAVEN_OPTS% -cp "%BASE_DIR%\.mvn\wrapper\maven-wrapper.jar" org.apache.maven.wrapper.MavenWrapperMain %*
