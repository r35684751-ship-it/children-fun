$root="$env:USERPROFILE\Desktop\children"
$files=@(
"js\supabase-credentials.js",
"js\kids-profile-cloud-sync.js",
"js\website-submissions.js",
"js\supabase-auth.js",
"js\profiles.js",
"js\profile-page.js",
"js\profile-session.js"
)

foreach($f in $files){
    $p=Join-Path $root $f
    Write-Host "`n========== $f ==========" -ForegroundColor Cyan

    if(Test-Path $p){
        $lines=Get-Content $p
        Write-Host "Total lines: $($lines.Count)"

        $lines | Select-String -Pattern 'supabase|createClient|website_submissions|insert|upsert|update|delete|auth|error|profile|from\(' |
        Select-Object -First 35 |
        ForEach-Object {
            $_.Line -replace 'sb_publishable_[A-Za-z0-9_-]+','[KEY HIDDEN]'
        }
    }
    else{
        Write-Host "FILE NOT FOUND" -ForegroundColor Red
    }
}
