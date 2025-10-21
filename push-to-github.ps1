# Zingo - Push to GitHub Script

# Configure Git
git config user.name "Prince"
git config user.email "prince@zingo.app"

# Commit all changes
git commit -m "Complete Zingo app with matte black UI"

# Push to GitHub
git branch -M main
git push -u origin main --force

Write-Host "✅ Successfully pushed to https://github.com/princekop/app.git" -ForegroundColor Green
