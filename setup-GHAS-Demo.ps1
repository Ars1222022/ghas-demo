<#
.SYNOPSIS
    Reset and Recreate GitHub Advanced Security Demo
.DESCRIPTION
    This script resets your GitHub repository and recreates all vulnerable files.
    It creates a fresh repository with all vulnerabilities working correctly.
.NOTES
    Author: DevOps Demo
    Version: 1.0
    Filename: Reset-And-Recreate-GHAS-Demo.ps1
    Requirements: PowerShell 5.1+, Git, Internet connection
.EXAMPLE
    .\Reset-And-Recreate-GHAS-Demo.ps1
#>

# ============================================
# 1. CONFIGURATION
# ============================================

$script:colors = @{
    Header = "Cyan"
    Success = "Green"
    Warning = "Yellow"
    Error = "Red"
    Info = "White"
    Prompt = "Magenta"
    Explanation = "Gray"
    Menu = "DarkGray"
}

function Write-Step { param([string]$Message, [string]$StepNumber) Write-Host ""; Write-Host ("-" * 70) -ForegroundColor $script:colors.Menu; Write-Host "[$StepNumber] $Message" -ForegroundColor $script:colors.Header; Write-Host ("-" * 70) -ForegroundColor $script:colors.Menu }
function Write-Success { param([string]$Message) Write-Host "[OK] $Message" -ForegroundColor $script:colors.Success }
function Write-Warning { param([string]$Message) Write-Host "[WARNING] $Message" -ForegroundColor $script:colors.Warning }
function Write-Error { param([string]$Message) Write-Host "[ERROR] $Message" -ForegroundColor $script:colors.Error }
function Write-Info { param([string]$Message) Write-Host "[INFO] $Message" -ForegroundColor $script:colors.Info }
function Write-Explanation { param([string]$Message) Write-Host ""; Write-Host "EXPLANATION:" -ForegroundColor $script:colors.Prompt; Write-Host "   $Message" -ForegroundColor $script:colors.Explanation; Write-Host "" }
function Write-Separator { Write-Host ("=" * 70) -ForegroundColor $script:colors.Menu }

# ============================================
# 2. MAIN SCRIPT
# ============================================

Clear-Host
Write-Separator
Write-Host "     RESET AND RECREATE GHAS DEMO" -ForegroundColor Yellow
Write-Separator
Write-Host ""
Write-Info "This script will reset your GitHub repository and recreate all vulnerable files."
Write-Warning "This will DELETE your existing repository and create a new one!"
Write-Host ""

$choice = Read-Host "Do you want to continue? (y/n)"
if ($choice -ne 'y') { Write-Info "Exiting script."; exit }

# Get user info
Write-Step -Message "Enter your GitHub details" -StepNumber "1"
$username = Read-Host "Enter your GitHub username"
$repoName = Read-Host "Enter repository name" -Default "ghas-demo"
$branchName = Read-Host "Enter main branch name" -Default "main"

# Create PAT
Write-Step -Message "Create Personal Access Token" -StepNumber "2"
Write-Info "You need a Personal Access Token (PAT) to push to GitHub."
Write-Explanation "Follow these steps to create one:"
Write-Host ""
Write-Host "   1. Go to: https://github.com/settings/tokens" -ForegroundColor Cyan
Write-Host "   2. Click 'Generate new token (classic)'" -ForegroundColor Cyan
Write-Host "   3. Note: Write 'DevSecOps demo'" -ForegroundColor Cyan
Write-Host "   4. Expiration: 30 days" -ForegroundColor Cyan
Write-Host "   5. Scopes: CHECK 'repo' (Full control of private repositories)" -ForegroundColor Cyan
Write-Host "   6. Click 'Generate token'" -ForegroundColor Cyan
Write-Host "   7. COPY the token (starts with ghp_) - ONLY SHOWN ONCE!" -ForegroundColor Cyan
Write-Host ""
$pat = Read-Host "Enter your Personal Access Token (starts with ghp_)"

# Create files
Write-Step -Message "Creating vulnerable files" -StepNumber "3"
Write-Info "Creating files with vulnerabilities..."

# index.html
@'
<!DOCTYPE html>
<html>
<head><title>GHAS Demo</title></head>
<body>
    <h1>GitHub Advanced Security Demo</h1>
    <p>This repository contains intentionally vulnerable code.</p>
</body>
</html>
'@ | Out-File -FilePath ".\index.html" -Encoding utf8
Write-Success "index.html created"

# package.json with vulnerable dependencies
@'
{
  "name": "ghas-demo",
  "version": "1.0.0",
  "description": "Demo for GitHub Advanced Security",
  "main": "app.js",
  "dependencies": {
    "lodash": "4.17.15",
    "express": "4.17.1",
    "axios": "0.18.0"
  }
}
'@ | Out-File -FilePath ".\package.json" -Encoding utf8
Write-Success "package.json created (lodash 4.17.15, express 4.17.1, axios 0.18.0)"

# app.js with CodeQL-ready vulnerabilities
@'
// ============================================
// VULNERABLE CODE - DEMO PURPOSES ONLY!
// DO NOT USE IN PRODUCTION!
// ============================================

// ---------- REQUIRED IMPORTS FOR CODEQL ----------
const { exec } = require('child_process');

// Mock database for SQL Injection demo
const database = {
    execute: (query) => {
        console.log(`Executing: ${query}`);
        return { rows: [] };
    }
};

// Mock Express app for cookie demo
const app = {
    get: (path, callback) => {
        console.log(`Route: ${path}`);
        const req = {};
        const res = {
            cookie: (name, value, options) => {
                console.log(`Cookie: ${name}=${value}, options:`, options);
            }
        };
        callback(req, res);
    }
};

// Mock DOM for XSS demo
const document = {
    getElementById: (id) => ({
        innerHTML: ''
    })
};

// ---------- VULNERABLE CODE ----------

// SQL Injection vulnerability
function getUser(username) {
    const query = "SELECT * FROM users WHERE username = '" + username + "'";
    return database.execute(query);
}

// Command Injection vulnerability
function runCommand(userInput) {
    exec("ls -la " + userInput, (error, stdout, stderr) => {
        console.log(stdout);
    });
}

// Cross-Site Scripting (XSS) vulnerability
function displayUserInput(name) {
    document.getElementById('output').innerHTML = "Hello, " + name;
}

// Hardcoded secret (for Secret Scanning)
const API_KEY = "sk_live_51AbC1234567890xYzAbC1234567890";

// Insecure cookie (no HttpOnly flag)
app.get('/login', (req, res) => {
    res.cookie('session', 'abc123', { httpOnly: false });
});

// Insecure comparison (timing attack vulnerability)
function checkPassword(inputPassword, storedPassword) {
    return inputPassword === storedPassword;
}

// ---------- CALL FUNCTIONS TO TRIGGER CODEQL ----------
getUser("admin' OR '1'='1");
runCommand("; rm -rf /");
displayUserInput("<script>alert('XSS')</script>");
checkPassword("password123", "admin123");
'@ | Out-File -FilePath ".\app.js" -Encoding utf8
Write-Success "app.js created (CodeQL-ready)"

# secrets.txt with dummy secrets
@'
# DUMMY SECRETS - DEMO PURPOSES ONLY!
STRIPE_LIVE_KEY = "sk_live_51AbC1234567890xYzAbC1234567890"
AWS_ACCESS_KEY_ID = "AKIAIOSFODNN7EXAMPLE"
AWS_SECRET_ACCESS_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
GITHUB_TOKEN = "ghp_AbC1234567890xYzAbC1234567890"
SLACK_WEBHOOK = "https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXXXXXX"
DB_PASSWORD = "SuperSecretPassword123!"
'@ | Out-File -FilePath ".\secrets.txt" -Encoding utf8
Write-Success "secrets.txt created"

# Initialize Git
Write-Step -Message "Initializing Git" -StepNumber "4"
if (Test-Path ".\.git") { Remove-Item -Path ".\.git" -Recurse -Force }
git init
git checkout -b $branchName
git add .
git commit -m "Initial commit: GHAS demo with vulnerabilities"

# Push to GitHub
Write-Step -Message "Pushing to GitHub" -StepNumber "5"
Write-Info "Pushing with Personal Access Token..."
$repoUrl = "https://$($pat)@github.com/$username/$repoName.git"
git remote add origin $repoUrl
git push -u origin $branchName --force

Write-Separator
Write-Host "     SETUP COMPLETE!" -ForegroundColor Yellow
Write-Separator
Write-Host ""
Write-Info "Your repository is ready: https://github.com/$username/$repoName"
Write-Host ""