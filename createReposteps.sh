create a new repository on the command line

echo "# newGitRepo" >> README.md
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin git@github.com:zikorauzo89/labwrk-Git.git
git push -u origin main

…or push an existing repository from the command line

git remote add origin git@github.com:zikorauzo89/labwrk-Git.git
git branch -M main
git push -u origin main
