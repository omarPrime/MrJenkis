# start-jenkins.ps1 - Automated Jenkins Setup & Launcher
$ErrorActionPreference = "Stop"

$JenkinsDir = "S:\merceds\jenkins"
$WarPath = Join-Path $JenkinsDir "jenkins.war"
$JenkinsHome = Join-Path $JenkinsDir "home"
$JavaExe = "C:\Program Files\Eclipse Adoptium\jdk-21.0.5.11-hotspot\bin\java.exe"

if (-not (Test-Path $JenkinsDir)) {
    New-Item -ItemType Directory -Path $JenkinsDir -Force | Out-Null
}

if (-not (Test-Path $JenkinsHome)) {
    New-Item -ItemType Directory -Path $JenkinsHome -Force | Out-Null
}

$env:JENKINS_HOME = $JenkinsHome

# 1. Download Jenkins LTS WAR if not present
if (-not (Test-Path $WarPath)) {
    Write-Host "==> Downloading Jenkins LTS (jenkins.war)..." -ForegroundColor Cyan
    $downloadUrl = "https://get.jenkins.io/war-stable/latest/jenkins.war"
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $downloadUrl -OutFile $WarPath -UseBasicParsing
    Write-Host "==> Download complete!" -ForegroundColor Green
} else {
    Write-Host "==> jenkins.war already present." -ForegroundColor Green
}

# 2. Start Jenkins
Write-Host "==> Starting Jenkins on http://localhost:8080 ..." -ForegroundColor Cyan
Write-Host "==> Using Java: $JavaExe" -ForegroundColor Yellow
Write-Host "==> JENKINS_HOME: $JenkinsHome" -ForegroundColor Yellow

$proc = Start-Process -FilePath $JavaExe -ArgumentList "-jar", "`"$WarPath`"", "--httpPort=8080" -PassThru -NoNewWindow

Write-Host "==> Jenkins process started (PID: $($proc.Id)). Waiting for initialization..." -ForegroundColor Cyan

# 3. Wait for initialAdminPassword to be generated
$secretFile = Join-Path $JenkinsHome "secrets\initialAdminPassword"
$timeoutSeconds = 90
$elapsed = 0

while (-not (Test-Path $secretFile) -and $elapsed -lt $timeoutSeconds) {
    Start-Sleep -Seconds 3
    $elapsed += 3
    Write-Host "    Waiting for Jenkins to initialize ($elapsed s)..."
}

if (Test-Path $secretFile) {
    $adminPassword = (Get-Content $secretFile -Raw).Trim()
    Write-Host ""
    Write-Host "==========================================================" -ForegroundColor Green
    Write-Host " Jenkins is ready!" -ForegroundColor Green
    Write-Host " URL: http://localhost:8080" -ForegroundColor Cyan
    Write-Host " Initial Admin Password: $adminPassword" -ForegroundColor Yellow
    Write-Host "==========================================================" -ForegroundColor Green
    Write-Host "Opening http://localhost:8080 in your browser..."
    Start-Process "http://localhost:8080"
} else {
    Write-Host "Jenkins is still starting up. Please check http://localhost:8080 once it finishes." -ForegroundColor Yellow
    if (Test-Path $secretFile) {
        $adminPassword = (Get-Content $secretFile -Raw).Trim()
        Write-Host "Initial Admin Password: $adminPassword" -ForegroundColor Yellow
    }
}
