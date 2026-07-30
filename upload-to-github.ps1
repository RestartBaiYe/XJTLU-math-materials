$localPath   = $PSScriptRoot
$repoName    = "XJTLU-math-materials"
$repoDesc    = "XJTLU Year 1 Math Materials (Calculus + Linear Algebra)"
$token       = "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"
$username    = "RestartBaiYe"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Math Materials -> GitHub" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. check git
Write-Host "[1/4] Checking git..."
$null = & { git --version 2>&1 }
Write-Host "  git OK"

# 2. make sure we are in the right folder + git init
Write-Host "[2/4] Init repo..."
Set-Location $localPath -ErrorAction Stop
if (-not (Test-Path ".git")) {
    $null = & { git init 2>&1 }
    Write-Host "  git init OK"
} else {
    Write-Host "  already a git repo"
}

# 3. config user + commit
Write-Host "[3/4] Commit..."
$gitName = & { git config user.name 2>&1 }
if (-not $gitName -or $gitName -eq "") {
    $null = & { git config user.name "RestartBaiYe" 2>&1 }
}
$gitEmail = & { git config user.email 2>&1 }
if (-not $gitEmail -or $gitEmail -eq "") {
    $email = Read-Host "Enter your GitHub email"
    $null = & { git config user.email $email 2>&1 }
}

$null = & { git add -A 2>&1 }
$null = & { git commit -m "Initial commit" 2>&1 }
Write-Host "  commit OK"

# 4. push to GitHub
Write-Host "[4/4] Push to GitHub..."

$apiHeaders = @{
    Authorization = "token $token"
    Accept        = "application/vnd.github.v3+json"
}

$repoApiUrl = "https://api.github.com/repos/$username/$repoName"

try {
    $null = Invoke-RestMethod -Uri $repoApiUrl -Headers $apiHeaders -Method GET -ErrorAction SilentlyContinue
    Write-Host "  repo exists"
} catch {
    Write-Host "  creating repo..."
    $body = @{
        name        = $repoName
        description = $repoDesc
        private     = $false
        auto_init   = $false
    } | ConvertTo-Json
    try {
        $newRepo = Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Headers $apiHeaders -Method POST -Body $body -ContentType "application/json"
        Write-Host "  repo created: $($newRepo.html_url)"
    } catch {
        Write-Host "  FAILED: $_"
        Read-Host
        exit 1
    }
}

# add remote (ignore error if origin doesn't exist)
$null = & { git remote remove origin 2>&1 }
$remoteUrl = "https://${username}:${token}@github.com/${username}/${repoName}.git"
$null = & { git remote add origin $remoteUrl 2>&1 }

# push
Write-Host "  pushing (please wait)..."
$null = & { git push -u origin master 2>&1 }

$token = ""
Write-Host "  DONE! https://github.com/$username/$repoName"
Read-Host
