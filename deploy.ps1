Write-Host "🚀 Deploying Zingo to GitHub..." -ForegroundColor Cyan

# Configure Git
git config user.name "Prince"
git config user.email "prince@zingo.app"

# Add all files
git add .

# Commit
git commit -m "Complete Zingo with auto APK release, contacts messaging, matte black UI"

# Push
git branch -M main
git push -u origin main --force

Write-Host ""
Write-Host "✅ Pushed to GitHub!" -ForegroundColor Green
Write-Host "📦 GitHub Actions will automatically build APK" -ForegroundColor Yellow
Write-Host "🔗 Download link: https://github.com/princekop/app/releases/latest/download/app-release.apk" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
