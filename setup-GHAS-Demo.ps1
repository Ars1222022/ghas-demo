<#
.SYNOPSIS
    GitHub Advanced Security Demo Setup - Creates a repository with vulnerabilities for DevSecOps demo
.DESCRIPTION
    This script creates a GitHub repository with intentionally vulnerable code to demonstrate:
    - Dependabot alerts & security updates
    - CodeQL code scanning
    - Secret scanning & push protection
    - Copilot Autofix
    All explanations are displayed in the terminal - perfect for beginners!
.NOTES
    Author: DevOps Demo
    Version: 2.0
    Filename: Setup-GHAS-Demo.ps1
    Requirements: PowerShell 5.1+, Git, Internet connection
.EXAMPLE
    .\Setup-GHAS-Demo.ps1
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

# ============================================
# 2. HELPER FUNCTIONS
# ============================================

function Write-Step {
    param([string]$Message, [string]$StepNumber)
    Write-Host ""
    Write-Host ("-" * 70) -ForegroundColor $script:colors.Menu
    Write-Host "[$StepNumber] $Message" -ForegroundColor $script:colors.Header
    Write-Host ("-" * 70) -ForegroundColor $script:colors.Menu
}

function Write-Success { param([string]$Message) Write-Host "[OK] $Message" -ForegroundColor $script:colors.Success }
function Write-Warning { param([string]$Message) Write-Host "[WARNING] $Message" -ForegroundColor $script:colors.Warning }
function Write-Error { param([string]$Message) Write-Host "[ERROR] $Message" -ForegroundColor $script:colors.Error }
function Write-Info { param([string]$Message) Write-Host "[INFO] $Message" -ForegroundColor $script:colors.Info }
function Write-Explanation { param([string]$Message) Write-Host ""; Write-Host "EXPLANATION:" -ForegroundColor $script:colors.Prompt; Write-Host "   $Message" -ForegroundColor $script:colors.Explanation; Write-Host "" }
function Write-Separator { Write-Host ("=" * 70) -ForegroundColor $script:colors.Menu }

function Get-UserInput {
    param([string]$Prompt, [string]$Default = "")
    if ($Default) {
        $result = Read-Host "$Prompt [$Default]"
        if ([string]::IsNullOrWhiteSpace($result)) { return $Default }
        return $result
    }
    return Read-Host $Prompt
}

function Test-CommandAvailable {
    param([string]$Command)
    try { $null = Get-Command $Command -ErrorAction Stop; return $true }
    catch { return $false }
}

# ============================================
# 3. MAIN MENU
# ============================================

function Show-MainMenu {
    Clear-Host
    Write-Separator
    Write-Host "     GITHUB ADVANCED SECURITY DEMO SETUP" -ForegroundColor Yellow
    Write-Separator
    Write-Host ""
    Write-Info "This script creates a repository with vulnerabilities to demonstrate:"
    Write-Host ""
    Write-Info "  Dependabot alerts - detects vulnerable dependencies"
    Write-Info "  Dependabot security updates - automatic pull requests with fixes"
    Write-Info "  CodeQL analysis - finds security bugs in your code"
    Write-Info "  Copilot Autofix - AI-powered fix suggestions"
    Write-Info "  Push protection - blocks commits with secrets"
    Write-Host ""
    Write-Warning "This script requires an internet connection and GitHub account."
    Write-Warning "The repository will be PUBLIC so security features work for free!"
    Write-Host ""
    
    $startChoice = Read-Host "Do you want to continue? (y/n)"
    if ($startChoice -ne 'y') { Write-Info "Exiting script."; exit }
}

# ============================================
# 4. ENVIRONMENT CHECK
# ============================================

function Check-Environment {
    Write-Step -Message "Checking development environment" -StepNumber "1"
    
    Write-Info "Checking PowerShell version..."
    $psVersion = $PSVersionTable.PSVersion.Major
    if ($psVersion -ge 5) { Write-Success "PowerShell version $psVersion is installed." }
    else { Write-Warning "PowerShell version $psVersion is old. Some features may be limited." }
    
    Write-Info "Checking Git installation..."
    if (Test-CommandAvailable "git") {
        $gitVersion = git --version
        Write-Success "Git is installed: $gitVersion"
    } else {
        Write-Error "Git is not installed. Please install Git first."
        Write-Info "Download from: https://git-scm.com/download/win"
        Read-Host "Press Enter to exit"; exit
    }
    
    Write-Info "Checking internet connection..."
    try {
        $ping = Test-Connection -ComputerName "github.com" -Count 1 -Quiet -ErrorAction Stop
        if ($ping) { Write-Success "Internet connection OK." }
        else { Write-Error "Cannot reach github.com."; exit }
    } catch {
        Write-Error "Could not check internet connection."
        Write-Explanation "Please check your network connection and try again."
        exit
    }
}

# ============================================
# 5. GITHUB CLI CHECK
# ============================================

function Check-GitHubCLI {
    Write-Step -Message "Checking GitHub CLI" -StepNumber "2"
    
    Write-Info "Checking if GitHub CLI (gh) is installed..."
    if (Test-CommandAvailable "gh") {
        $ghVersion = gh --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "GitHub CLI is installed: $ghVersion"
            return $true
        }
    }
    
    Write-Warning "GitHub CLI (gh) is not installed."
    Write-Explanation "Without gh, you must create the repository manually in your browser."
    Write-Host ""
    Write-Info "Install GitHub CLI from: https://cli.github.com/"
    Write-Info "Or create the repo manually on github.com."
    return $false
}

# ============================================
# 6. REPOSITORY CONFIGURATION
# ============================================

function Configure-Repository {
    Write-Step -Message "Configure GitHub repository" -StepNumber "3"
    
    Write-Info "You need a GitHub repository for the DevSecOps demo."
    Write-Explanation "The repository will contain intentionally vulnerable code."
    Write-Host ""
    
    do {
        $repoName = Get-UserInput -Prompt "Enter a name for your repository" -Default "ghas-demo"
        if ([string]::IsNullOrWhiteSpace($repoName)) {
            Write-Warning "Repository name cannot be empty."
            continue
        }
        $repoName = $repoName -replace '[^a-zA-Z0-9\-_.]', ''
        if ([string]::IsNullOrWhiteSpace($repoName)) {
            Write-Warning "Repository name contains invalid characters."
            continue
        }
        break
    } while ($true)
    
    Write-Success "Repository name: $repoName"
    Write-Explanation "This is the name that appears on GitHub under your account."
    Write-Host ""
    
    do {
        $branchName = Get-UserInput -Prompt "Enter the main branch name" -Default "main"
        if ([string]::IsNullOrWhiteSpace($branchName)) {
            Write-Warning "Branch name cannot be empty."
            continue
        }
        $branchName = $branchName -replace '[^a-zA-Z0-9\-_.]', ''
        if ([string]::IsNullOrWhiteSpace($branchName)) {
            Write-Warning "Branch name contains invalid characters."
            continue
        }
        break
    } while ($true)
    
    Write-Success "Main branch: $branchName"
    Write-Explanation "This is the branch that GitHub Actions monitors for changes."
    Write-Host ""
    
    return @{
        RepoName = $repoName
        BranchName = $branchName
    }
}

# ============================================
# 7. GITHUB AUTHENTICATION - MED PAT-INSTRUKTIONER
# ============================================

function Login-GitHub {
    param([bool]$GhInstalled)
    
    Write-Step -Message "GitHub authentication" -StepNumber "4"
    
    Write-Info "To push code to GitHub, you need to authenticate."
    Write-Explanation "This allows the script to create the repository and push your code."
    Write-Host ""
    
    if ($GhInstalled) {
        Write-Menu -Title "Select authentication method" -Options @(
            "Login with GitHub CLI (recommended)",
            "Use Personal Access Token (PAT)",
            "Create repo manually in browser"
        )
        
        $authChoice = Read-Host "Select option (1-3)"
        
        switch ($authChoice) {
            "1" {
                Write-Info "Logging in via GitHub CLI..."
                Write-Explanation "A browser will open for login. Follow the instructions there."
                Write-Host ""
                
                $ghUser = gh api user --jq '.login' 2>$null
                if ($ghUser) {
                    Write-Success "Already logged in as: $ghUser"
                    return @{Method = "CLI"; User = $ghUser}
                }
                
                gh auth login
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Success "Login successful!"
                    $ghUser = gh api user --jq '.login' 2>$null
                    if ($ghUser) { Write-Success "Logged in as: $ghUser" }
                    return @{Method = "CLI"; User = $ghUser}
                } else {
                    Write-Error "Login failed. Using manual method."
                    return @{Method = "Manual"}
                }
            }
            "2" {
                Write-Info "Using Personal Access Token (PAT)..."
                Write-Explanation "A PAT is a secure way to authenticate instead of using your password."
                Write-Host ""
                
                Write-Info "STEP 1: Create a Personal Access Token on GitHub"
                Write-Explanation "Follow these steps:"
                Write-Host ""
                Write-Host "   1. Go to: https://github.com/settings/tokens" -ForegroundColor Cyan
                Write-Host "   2. Click the button: 'Generate new token (classic)'" -ForegroundColor Cyan
                Write-Host "   3. Under 'Note', write: 'DevSecOps demo'" -ForegroundColor Cyan
                Write-Host "   4. Under 'Expiration', select: 30 days or 90 days" -ForegroundColor Cyan
                Write-Host "   5. Under 'Select scopes', CHECK the box for: repo (Full control of private repositories)" -ForegroundColor Cyan
                Write-Host "      - Why? This gives permission to push code to your repository" -ForegroundColor Cyan
                Write-Host "   6. Scroll down and click: 'Generate token'" -ForegroundColor Cyan
                Write-Host "   7. COPY the token IMMEDIATELY! It starts with 'ghp_'" -ForegroundColor Cyan
                Write-Host "      - WARNING: The token is only shown ONCE!" -ForegroundColor Cyan
                Write-Host ""
                Write-Explanation "The token will be used as your password when pushing to GitHub."
                
                $pat = Read-Host "`nEnter your Personal Access Token (starts with ghp_)"
                if ($pat -and $pat.StartsWith('ghp_')) {
                    $env:GITHUB_TOKEN = $pat
                    Write-Success "PAT saved!"
                    return @{Method = "PAT"; Token = $pat}
                } else {
                    Write-Warning "No valid PAT provided. Using manual method."
                    Write-Explanation "You will need to push manually using the PAT as password."
                    return @{Method = "Manual"}
                }
            }
            default {
                return @{Method = "Manual"}
            }
        }
    } else {
        Write-Info "GitHub CLI is not installed. Using manual method."
        Write-Explanation "You will create the repository manually on GitHub.com."
        Write-Host ""
        
        Write-Info "To push code, you will need a Personal Access Token (PAT)."
        Write-Explanation "How to create one:"
        Write-Host ""
        Write-Host "   1. Go to: https://github.com/settings/tokens" -ForegroundColor Cyan
        Write-Host "   2. Click 'Generate new token (classic)'" -ForegroundColor Cyan
        Write-Host "   3. Note: Write 'DevSecOps demo'" -ForegroundColor Cyan
        Write-Host "   4. Expiration: 30 days" -ForegroundColor Cyan
        Write-Host "   5. Scopes: CHECK 'repo' (Full control of private repositories)" -ForegroundColor Cyan
        Write-Host "   6. Click 'Generate token'" -ForegroundColor Cyan
        Write-Host "   7. COPY the token (starts with ghp_) - ONLY SHOWN ONCE!" -ForegroundColor Cyan
        Write-Host ""
        
        return @{Method = "Manual"}
    }
}

# ============================================
# 8. CREATE FILES WITH VULNERABILITIES
# ============================================

function Create-VulnerableFiles {
    param([string]$RepoName)
    
    Write-Step -Message "Creating vulnerable code files" -StepNumber "5"
    
    Write-Info "Creating intentionally vulnerable files for the demo:"
    Write-Host ""
    Write-Host "  index.html - Simple web page" -ForegroundColor Gray
    Write-Host "  package.json - Vulnerable dependencies for Dependabot" -ForegroundColor Gray
    Write-Host "  app.js - Code with security bugs for CodeQL" -ForegroundColor Gray
    Write-Host "  secrets.txt - Dummy secrets for Secret Scanning" -ForegroundColor Gray
    Write-Host ""
    Write-Explanation "These files contain INTENTIONAL vulnerabilities for demo purposes only."
    Write-Explanation "NEVER use this code in production!"
    Write-Host ""
    
    # Create index.html
    $htmlContent = @'
<!DOCTYPE html>
<html>
<head>
    <title>GHAS Demo</title>
</head>
<body>
    <h1>GitHub Advanced Security Demo</h1>
    <p>This repository contains intentionally vulnerable code.</p>
</body>
</html>
'@
    $htmlContent | Out-File -FilePath ".\index.html" -Encoding utf8
    Write-Success "index.html created"
    
    # Create package.json with vulnerable dependencies
    $packageContent = @'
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
'@
    $packageContent | Out-File -FilePath ".\package.json" -Encoding utf8
    Write-Success "package.json created (with vulnerable dependencies)"
    Write-Explanation "Dependabot will alert on: lodash 4.17.15, express 4.17.1, axios 0.18.0"
    
    # Create app.js with security vulnerabilities
    $appContent = @'
// ============================================
// VULNERABLE CODE - DEMO PURPOSES ONLY!
// DO NOT USE IN PRODUCTION!
// ============================================

// SQL Injection vulnerability
function getUser(username) {
    // DANGER: Direct string concatenation in SQL query
    const query = "SELECT * FROM users WHERE username = '" + username + "'";
    return database.execute(query);
}

// Command Injection vulnerability
function runCommand(userInput) {
    // DANGER: Direct execution of user input
    exec("ls -la " + userInput, (error, stdout, stderr) => {
        console.log(stdout);
    });
}

// Cross-Site Scripting (XSS) vulnerability
function displayUserInput(name) {
    // DANGER: Direct injection of unescaped user input into HTML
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
    // DANGER: Using direct comparison
    return inputPassword === storedPassword;
}
'@
    $appContent | Out-File -FilePath ".\app.js" -Encoding utf8
    Write-Success "app.js created (with security vulnerabilities)"
    Write-Explanation "CodeQL will alert on: SQL injection, Command injection, XSS, and insecure cookies"
    
    # Create secrets.txt with dummy secrets
    $secretsContent = @'
# ============================================
# DUMMY SECRETS - DEMO PURPOSES ONLY!
# These are intentionally exposed for Secret Scanning demo
# DO NOT USE IN PRODUCTION!
# ============================================

# Stripe API Key (live)
STRIPE_LIVE_KEY = "sk_live_51AbC1234567890xYzAbC1234567890"

# AWS Access Key
AWS_ACCESS_KEY_ID = "AKIAIOSFODNN7EXAMPLE"

# AWS Secret Key
AWS_SECRET_ACCESS_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"

# GitHub Personal Access Token
GITHUB_TOKEN = "ghp_AbC1234567890xYzAbC1234567890"

# Slack Webhook URL
SLACK_WEBHOOK = "https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXXXXXX"

# Database password
DB_PASSWORD = "SuperSecretPassword123!"
'@
    $secretsContent | Out-File -FilePath ".\secrets.txt" -Encoding utf8
    Write-Success "secrets.txt created (with dummy secrets)"
    Write-Explanation "Secret Scanning will detect these dummy secrets"
    
    Write-Explanation "All files created! Now we will push them to GitHub."
    Write-Host ""
}

# ============================================
# 9. GIT INITIALIZATION
# ============================================

function Initialize-Git {
    param([string]$BranchName)
    
    Write-Step -Message "Initializing Git" -StepNumber "6"
    
    Write-Info "Initializing Git in the current folder..."
    Write-Explanation "Git init creates a version control system that tracks all changes."
    Write-Host ""
    
    if (Test-Path ".\.git") {
        Write-Warning ".git folder already exists. Removing it..."
        Remove-Item -Path ".\.git" -Recurse -Force -ErrorAction SilentlyContinue
    }
    
    git init
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Git initialized"
    } else {
        Write-Error "Git initialization failed"
        exit
    }
    
    Write-Info "Creating branch: $BranchName..."
    git checkout -b $BranchName 2>$null
    if ($LASTEXITCODE -ne 0) {
        git branch -m $BranchName
    }
    Write-Success "Branch created: $BranchName"
    
    Write-Info "Adding files..."
    Write-Explanation "'git add .' adds all files in the folder to Git tracking."
    git add .
    if ($LASTEXITCODE -eq 0) { Write-Success "Files added" }
    
    Write-Info "Creating initial commit..."
    Write-Explanation "'git commit' creates a snapshot of your files with a message."
    git commit -m "Initial commit: GitHub Advanced Security demo with vulnerabilities"
    if ($LASTEXITCODE -eq 0) { Write-Success "Commit created" }
}

# ============================================
# 10. CREATE REPO AND PUSH
# ============================================

function CreateRepoAndPush {
    param(
        [string]$RepoName,
        [string]$BranchName,
        [string]$RepoGitUrl,
        [string]$AuthMethod
    )
    
    Write-Step -Message "Creating repository and pushing" -StepNumber "7"
    
    Write-Info "Adding remote repository..."
    Write-Explanation "'git remote add origin' links your local folder to the GitHub repo."
    
    git remote remove origin 2>$null
    git remote add origin $RepoGitUrl
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Remote added: $RepoGitUrl"
    } else {
        Write-Error "Failed to add remote."
        Write-Explanation "Check that the URL is correct and you have access."
        return $false
    }
    
    Write-Info "Pushing code to GitHub..."
    Write-Explanation "'git push' sends your code to GitHub. This will trigger GitHub Actions."
    Write-Host ""
    
    $pushSuccess = $false
    
    if ($AuthMethod -eq "PAT" -and $env:GITHUB_TOKEN) {
        Write-Info "Using Personal Access Token for authentication..."
        Write-Explanation "Your PAT will be used as the password when pushing."
        Write-Host ""
        
        $repoUrlWithToken = $RepoGitUrl -replace '^https://', "https://$($env:GITHUB_TOKEN)@"
        git remote set-url origin $repoUrlWithToken
        git push -u origin $BranchName 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            $pushSuccess = $true
            git remote set-url origin $RepoGitUrl
        } else {
            Write-Error "Push with PAT failed."
            Write-Info "Try manually with the PAT:"
            Write-Host "   git push -u origin $BranchName" -ForegroundColor Cyan
            Write-Host "   When asked for username: $env:USERNAME" -ForegroundColor Cyan
            Write-Host "   When asked for password: paste your PAT (starts with ghp_)" -ForegroundColor Cyan
        }
    } else {
        git push -u origin $BranchName 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            $pushSuccess = $true
        } else {
            Write-Warning "Push failed. You need to authenticate."
            Write-Host ""
            Write-Info "To push manually:"
            Write-Host "   1. git push -u origin $BranchName" -ForegroundColor Cyan
            Write-Host "   2. Username: your GitHub username" -ForegroundColor Cyan
            Write-Host "   3. Password: your Personal Access Token (starts with ghp_)" -ForegroundColor Cyan
            Write-Host ""
            Write-Info "If you don't have a PAT, create one:"
            Write-Host "   1. Go to: https://github.com/settings/tokens" -ForegroundColor Cyan
            Write-Host "   2. Click 'Generate new token (classic)'" -ForegroundColor Cyan
            Write-Host "   3. Check 'repo' scope" -ForegroundColor Cyan
            Write-Host "   4. Generate and copy the token" -ForegroundColor Cyan
        }
    }
    
    if ($pushSuccess) {
        Write-Success "Code pushed to GitHub!"
        Write-Explanation "GitHub Advanced Security features are now scanning your repository."
        return $true
    } else {
        Write-Error "Could not push to GitHub."
        Write-Info "Try manually: git push -u origin $BranchName"
        return $false
    }
}

# ============================================
# 11. EXPLAIN NEXT STEPS
# ============================================

function Show-NextSteps {
    param(
        [string]$RepoUrl,
        [string]$RepoName
    )
    
    Write-Step -Message "DevSecOps Demo - Next Steps" -StepNumber "8"
    
    Write-Separator
    Write-Host "     DEVSECOPS DEMO - SETUP COMPLETE!" -ForegroundColor Yellow
    Write-Separator
    Write-Host ""
    
    Write-Info "Your repository with vulnerabilities is ready at:"
    Write-Host "   $RepoUrl" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Info "DevSecOps Demo Guide:"
    Write-Host ""
    
    Write-Host "DEMO 1: Dependabot (Automatic Scanning of Dependencies)" -ForegroundColor Yellow
    Write-Host "   1. Go to Security -> Dependabot" -ForegroundColor Gray
    Write-Host "   2. Wait a few minutes for scanning to complete" -ForegroundColor Gray
    Write-Host "   3. Click on an alert (lodash, express, or axios)" -ForegroundColor Gray
    Write-Host "   4. See the vulnerable version and the fix" -ForegroundColor Gray
    Write-Host "   5. Click 'Review security update' to create a pull request" -ForegroundColor Gray
    Write-Host "   Koppling till DevSecOps: Continuous Security - sårbara beroenden upptäcks automatiskt" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "DEMO 2: CodeQL (Static Security Analysis)" -ForegroundColor Yellow
    Write-Host "   1. Go to Settings -> Code security and analysis" -ForegroundColor Gray
    Write-Host "   2. Under CodeQL, click 'Set up' -> 'Default'" -ForegroundColor Gray
    Write-Host "   3. Click 'Enable CodeQL'" -ForegroundColor Gray
    Write-Host "   4. Go to Security -> Code scanning after workflow runs" -ForegroundColor Gray
    Write-Host "   5. Click on alerts: SQL injection, XSS, Command injection" -ForegroundColor Gray
    Write-Host "   6. Try Copilot Autofix (if available)" -ForegroundColor Gray
    Write-Host "   Koppling till DevSecOps: Shift-Left Security - hittar sårbarheter tidigt i utvecklingen" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "DEMO 3: Secret Scanning + Push Protection" -ForegroundColor Yellow
    Write-Host "   1. Go to Settings -> Code security and analysis" -ForegroundColor Gray
    Write-Host "   2. Under Secret Protection, click 'Enable push protection'" -ForegroundColor Gray
    Write-Host "   3. Wait for Secret Scanning to run (a few minutes)" -ForegroundColor Gray
    Write-Host "   4. Go to Security -> Secret scanning" -ForegroundColor Gray
    Write-Host "   5. See exposed secrets: Stripe key, AWS keys, GitHub token" -ForegroundColor Gray
    Write-Host "   6. Try to push a new commit with a secret to see blocking" -ForegroundColor Gray
    Write-Host "   Koppling till DevSecOps: Automation - ingen manuell granskning behövs" -ForegroundColor Gray
    Write-Host ""
    
    Write-Info "DevSecOps connections:"
    Write-Host "   Dependabot -> Continuous Security (upptäcker sårbara beroenden)" -ForegroundColor Gray
    Write-Host "   CodeQL -> Shift-Left Security (hittar sårbarheter tidigt)" -ForegroundColor Gray
    Write-Host "   Secret Scanning -> Automation (ingen manuell granskning)" -ForegroundColor Gray
    Write-Host "   Copilot Autofix -> DevOps-hastighet (fixar snabbt)" -ForegroundColor Gray
    Write-Host ""
    
    Write-Separator
    Write-Host "     CONGRATULATIONS! Your DevSecOps demo is ready!" -ForegroundColor Yellow
    Write-Separator
    Write-Host ""
}

# ============================================
# 12. MAIN PROGRAM
# ============================================

function Main {
    Show-MainMenu
    Check-Environment
    
    $ghInstalled = Check-GitHubCLI
    
    $repoConfig = Configure-Repository
    $repoName = $repoConfig.RepoName
    $branchName = $repoConfig.BranchName
    
    $authResult = Login-GitHub -GhInstalled $ghInstalled
    $authMethod = $authResult.Method
    
    # Get repo URL
    if ($authMethod -eq "CLI" -and $authResult.User) {
        $ghUser = $authResult.User
        $repoUrl = "https://github.com/$ghUser/$repoName"
        $repoGitUrl = "https://github.com/$ghUser/$repoName.git"
        Write-Success "Repository will be created: $repoUrl"
        
        Write-Info "Creating repository on GitHub..."
        gh repo create $repoName --public --clone 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Repository created on GitHub"
        } else {
            Write-Warning "Repository may already exist. Continuing..."
        }
    } else {
        $repoUrl = $null
        Write-Step -Message "Create repository manually" -StepNumber "4a"
        Write-Info "Create a new repository on GitHub.com:"
        Write-Host ""
        Write-Host "1. Go to: https://github.com/new" -ForegroundColor Cyan
        Write-Host "2. Name it: $repoName" -ForegroundColor Cyan
        Write-Host "3. Select 'Public' (important for free security features!)" -ForegroundColor Cyan
        Write-Host "4. Click 'Create repository'" -ForegroundColor Cyan
        Write-Host ""
        
        do {
            $repoUrl = Read-Host "Enter the repo URL (or press Enter to exit)"
            if ([string]::IsNullOrWhiteSpace($repoUrl)) {
                Write-Error "No URL provided. Exiting."
                exit
            }
            if ($repoUrl -match '^https://github\.com/.+/.+$') {
                if (-not $repoUrl.EndsWith('.git')) { $repoUrl = $repoUrl + '.git' }
                break
            } else {
                Write-Warning "URL format should be: https://github.com/username/reponame"
            }
        } while ($true)
        
        $repoGitUrl = $repoUrl
    }
    
    # Create vulnerable files
    Create-VulnerableFiles -RepoName $repoName
    
    # Initialize Git
    Initialize-Git -BranchName $branchName
    
    # Push to GitHub
    $pushSuccess = CreateRepoAndPush -RepoName $repoName -BranchName $branchName -RepoGitUrl $repoGitUrl -AuthMethod $authMethod
    
    # Show next steps
    Show-NextSteps -RepoUrl $repoGitUrl -RepoName $repoName
    
    if (-not $pushSuccess) {
        Write-Warning "The demo files were created but could not be pushed automatically."
        Write-Info "Try manually: git push -u origin $branchName"
    }
    
    Read-Host "`nPress Enter to exit"
}

# ============================================
# 13. START
# ============================================

if ($PSVersionTable.PSVersion.Major -lt 3) {
    Write-Error "This script requires PowerShell 3.0 or later."
    exit
}

try {
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
} catch { }

Main