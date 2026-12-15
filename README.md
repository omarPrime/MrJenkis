# MrJenkis - Jenkins CI/CD Setup & Pipeline Configuration

This repository contains the Jenkins setup scripts, pipeline job configuration, and build execution logs for the **Jenkins CI/CD** task.

## Included Files
- `start-jenkins.ps1` / `start-jenkins.bat`: Automated PowerShell & Batch launcher scripts for Jenkins LTS on Windows (Java 21, port `8080`).
- `home/jobs/softwareSams-ci/config.xml`: Pipeline job configuration connecting Jenkins to `https://github.com/omarPrime/softwareSams.git` (`*/main`).
- `home/jobs/softwareSams-ci/builds/2/log`: Successful pipeline execution log (`Finished: SUCCESS`) showing checkout and Python 3 test execution.

> Note: Large binaries (`jenkins.war`, `*.jar`, `home/plugins/`, `home/war/`) and sensitive runtime files (`home/secrets/`, `home/users/`) are excluded via `.gitignore`.
