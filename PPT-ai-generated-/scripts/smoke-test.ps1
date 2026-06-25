# Smoke test: health + JWT login + /me (no LLM)
param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$Username = "editor",
    [string]$Password = "editor123"
)

$ErrorActionPreference = "Stop"

Write-Host "=== Health ===" -ForegroundColor Cyan
$health = Invoke-RestMethod -Uri "$BaseUrl/api/health" -Method Get -TimeoutSec 15
Write-Host "status: $($health.status)"

Write-Host "=== Login ===" -ForegroundColor Cyan
$loginBody = @{ username = $Username; password = $Password } | ConvertTo-Json -Compress
$auth = Invoke-RestMethod -Uri "$BaseUrl/api/auth/login" -Method Post `
    -Body $loginBody -ContentType "application/json; charset=utf-8" -TimeoutSec 30
if (-not $auth.token) { throw "Login failed: no token" }

$headers = @{ Authorization = "Bearer $($auth.token)" }
$me = Invoke-RestMethod -Uri "$BaseUrl/api/auth/me" -Method Get -Headers $headers -TimeoutSec 15
Write-Host "user: $($me.username) role: $($me.role)"

Write-Host "`n=== Smoke OK ===" -ForegroundColor Green
