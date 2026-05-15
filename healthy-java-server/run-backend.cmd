@echo off
set JAVA_HOME=D:\Jdk17
set PATH=%JAVA_HOME%\bin;%PATH%
D:\cxdownload\apache-maven-3.6.3\bin\mvn.cmd -Dmaven.repo.local=D:\cxdownload\MAVEN -DskipTests spring-boot:run
