@echo off
echo Pushing Zingo to GitHub...

git config user.name "Prince"
git config user.email "prince@zingo.app"
git add .
git commit -m "Complete Zingo WhatsApp Clone with Matte Black UI - All Features Working"
git branch -M main
git push -u origin main --force

echo.
echo Done! Check: https://github.com/princekop/app
pause
