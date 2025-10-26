#!/bin/sh
set -e
BASEDIR=$(dirname "$0")
MAVEN_OPTS=""
JAVA_HOME=${JAVA_HOME:-$(dirname $(dirname $(readlink -f $(which java))))}
exec "$JAVA_HOME/bin/java" $MAVEN_OPTS -cp "$BASEDIR/.mvn/wrapper/maven-wrapper.jar" org.apache.maven.wrapper.MavenWrapperMain "$@"
