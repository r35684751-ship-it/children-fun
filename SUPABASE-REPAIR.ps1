$ErrorActionPreference = "Continue"

$root = "$env:USERPROFILE\Desktop\children"
$report = "$root\SUPABASE-REPAIR-REPORT.txt"

"========================================" | Out-File $report -Encoding utf8
"KIDS FUN WORLD - SUPABASE REPAIR CHECK" | Out-File $report -Append
"========================================" | Out-File $report -Append

"`nDATE: $(Get-Date)" | Out-File $report -Append

"`n--- PROJECT FILES ---" | Out-File $report -Append

Get-ChildItem $root -Recurse -File -Include *.js,*.html,*.json |
Where-Object {
    $_.FullName -notmatch '\\node_modules\\|\\.git\\|\\backup'
} |
ForEach-Object {
    $_.FullName.Replace($root,"") |
    Out-File $report -Append
}

"`n--- SUPABASE CONFIGURATION ---" | Out-File $report -Append

Get-ChildItem $root -Recurse -File -Include *.js,*.html |
Where-Object {
    $_.FullName -notmatch '\\node_modules\\|\\.git\\'
} |
Select-String -Pattern 'supabase|createClient|KIDS_SUPABASE|KidsSupabaseClient|window\.db' |
ForEach-Object {
    $line = $_.Line
    $line = $line -replace 'sb_publishable_[A-Za-z0-9_-]+','[KEY HIDDEN]'
    "$($_.Path.Replace($root,'')) : $line" |
    Out-File $report -Append
}

"`n--- TABLE OPERATIONS ---" | Out-File $report -Append

Get-ChildItem $root -Recurse -File -Include *.js,*.html |
Where-Object {
    $_.FullName -notmatch '\\node_modules\\|\\.git\\'
} |
Select-String -Pattern 'website_submissions|\.insert\(|\.upsert\(|\.update\(|\.from\(|localStorage|saveProfile|createProfile' |
ForEach-Object {
    "$($_.Path.Replace($root,'')) : $($_.Line)" |
    Out-File $report -Append
}

"`n--- PROFILE CLOUD SYNC FILE ---" | Out-File $report -Append

$sync = "$root\js\kids-profile-cloud-sync.js"

if (Test-Path $sync) {
    Get-Content $sync |
    ForEach-Object {
        $_ -replace 'sb_publishable_[A-Za-z0-9_-]+','[KEY HIDDEN]'
    } |
    Out-File $report -Append
}
else {
    "ERROR: kids-profile-cloud-sync.js NOT FOUND" |
    Out-File $report -Append
}

"`n--- SUPABASE CREDENTIAL FILE ---" | Out-File $report -Append

$credential = "$root\js\supabase-credentials.js"

if (Test-Path $credential) {
    Get-Content $credential |
    ForEach-Object {
        $_ -replace 'sb_publishable_[A-Za-z0-9_-]+','[KEY HIDDEN]'
    } |
    Out-File $report -Append
}
else {
    "ERROR: supabase-credentials.js NOT FOUND" |
    Out-File $report -Append
}

"`n--- HTML SCRIPT LOADING ---" | Out-File $report -Append

Get-ChildItem $root -Recurse -File -Filter *.html |
Where-Object {
    $_.FullName -notmatch '\\node_modules\\|\\.git\\'
} |
Select-String -Pattern '<script|supabase-credentials|kids-profile-cloud-sync' |
ForEach-Object {
    "$($_.Path.Replace($root,'')) : $($_.Line)" |
    Out-File $report -Append
}

"`n--- END OF DIAGNOSTIC ---" | Out-File $report -Append

Write-Host ""
Write-Host "====================================" -ForegroundColor Green
Write-Host "REPAIR DIAGNOSTIC COMPLETED" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Green
Write-Host "Report: $report" -ForegroundColor Yellow
Write-Host ""
notepad $report
