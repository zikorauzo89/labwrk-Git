#!/usr/bin/env bash
set -e

### ===== USER CONFIG =====
GIT_NAME="Zikora Uzo"
GIT_EMAIL="zikorauzo.89@gmail.com"
GIT_EDITOR="vim"
DEFAULT_BRANCH="main"
SSH_KEY="$HOME/.ssh/id_ed25519"
### =======================

echo "▶ Installing Git..."
sudo dnf install -y git

echo "▶ Setting Git defaults..."
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global core.editor "$GIT_EDITOR"
git config --global init.defaultBranch "$DEFAULT_BRANCH"
git config --global color.ui auto
git config --global pull.rebase false

echo "▶ Creating commit message template..."
cat <<'EOF' > ~/.gitmessage
# ------------------------------------------------
####################### 50 Characters #####################################
Scope / Description with fix, feat (SemVer)
Contributing to: https://3plepoint.atlassian.net/browse/<JIRA-TICKET>
###################### 72 Characters ######################################
#feat: New Feature
#fix: bug fix
#chore:
#Break Change:
Problem:
# Problem, Task, Reason for Commit
Solution:
# Solution or List of Changes
Note:
# Special Instructions, testing steps, rake, etc
# ------------------------------------------------
EOF

git config --global commit.template ~/.gitmessage

echo "▶ Setting up SSH key..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh

if [ ! -f "$SSH_KEY" ]; then
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY" -N ""
else
  echo "✔ SSH key already exists"
fi

eval "$(ssh-agent -s)"
ssh-add "$SSH_KEY"

echo
echo "👉 ADD THIS SSH KEY TO GITHUB:"
echo "--------------------------------"
cat "${SSH_KEY}.pub"
echo "--------------------------------"
echo "GitHub → Settings → SSH and GPG keys → New SSH key"
echo

echo "▶ Enabling SSH commit signing..."
git config --global gpg.format ssh
git config --global user.signingkey "$SSH_KEY"
git config --global commit.gpgsign true

echo "▶ Creating allowed_signers file..."
mkdir -p ~/.config/git
cat <<EOF > ~/.config/git/allowed_signers
$GIT_EMAIL $(cat "${SSH_KEY}.pub")
EOF

git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers

echo
echo "✅ Git SSH-signing setup complete!"
echo
echo "Next steps:"
echo "1. Add SSH key to GitHub"
echo "2. Mark the key as 'Signing' in GitHub"
echo "3. Test with:"
echo "   git commit -m \"Test SSH signed commit\""
echo "4. Push and confirm 'Verified' badge on GitHub"
