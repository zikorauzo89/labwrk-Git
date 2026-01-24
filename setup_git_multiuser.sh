#!/usr/bin/env bash

# === User Configuration ===
PERSONAL_NAME="zikorauzo89 (Personal)"
PERSONAL_EMAIL="zikorauzo.89@gmail.com"
PERSONAL_KEY="$HOME/.ssh/id_ed25519_personal"
PERSONAL_ALIAS="github.com-personal"

WORK_NAME="Airmekar89 (Work)"
WORK_EMAIL="EIwenofu.89@gmail.com"
WORK_KEY="$HOME/.ssh/id_ed25519_work"
WORK_ALIAS="github.com-work"

# === Step 1: Generate ed25519 SSH Keys ===
mkdir -p ~/.ssh
chmod 700 ~/.ssh

if [[ ! -f "$PERSONAL_KEY" ]]; then
  echo "🔐 Generating personal ed25519 SSH key..."
  ssh-keygen -t ed25519 -C "$PERSONAL_EMAIL" -f "$PERSONAL_KEY" -N ""
fi

if [[ ! -f "$WORK_KEY" ]]; then
  echo "🔐 Generating work ed25519 SSH key..."
  ssh-keygen -t ed25519 -C "$WORK_EMAIL" -f "$WORK_KEY" -N ""
fi

# === Step 2: Update ~/.ssh/config with host aliases ===
touch ~/.ssh/config
chmod 600 ~/.ssh/config

if ! grep -q "$PERSONAL_ALIAS" ~/.ssh/config; then
cat <<EOF >> ~/.ssh/config

# Personal GitHub
Host $PERSONAL_ALIAS
  HostName github.com
  User git
  IdentityFile $PERSONAL_KEY
EOF
fi

if ! grep -q "$WORK_ALIAS" ~/.ssh/config; then
cat <<EOF >> ~/.ssh/config

# Work GitHub
Host $WORK_ALIAS
  HostName github.com
  User git
  IdentityFile $WORK_KEY
EOF
fi

echo "✅ SSH config updated with host aliases."

# === Step 3: Create commit message template ===
TEMPLATE_PATH="$HOME/.gitmessage"
if [[ ! -f "$TEMPLATE_PATH" ]]; then
  cat <<EOF > "$TEMPLATE_PATH"
        ########50 characters##################################################
        Scope / Description with fix, feat (SemVer)
        Contributing-to: https://3plepoint.atlassian.net/browse/<JIRA-TICKET>
        ########72 characters##################################################
        Problem
        # Problem, Task, Reason for Commit
        Solution
        # Solution or List of Changes
        Note
        # Special instructions, testing steps, rake, etc
EOF
  echo "📄 Created default commit template at $TEMPLATE_PATH"
fi

# === Step 4: Function to configure Git per repository ===
configure_git_project() {
  local dir="$1"
  local name="$2"
  local email="$3"
  local ssh_key="$4"

  # Create directory if it doesn't exist
  if [[ ! -d "$dir" ]]; then
    echo "📁 Creating directory: $dir"
    mkdir -p "$dir"
  fi

  # Initialize git repo if not already a repo
  if [[ ! -d "$dir/.git" ]]; then
    echo "🛠️ Initializing git repository in: $dir"
    git -C "$dir" init
  fi


  (
    cd "$dir"
    echo "🔧 Configuring Git in $dir..."
    git config user.name "$name"
    git config user.email "$email"
    git config user.signingkey "$ssh_key"
    git config core.editor "vim"
    git config merge.tool "vimdiff"
    git config credential.helper "store"
    git config commit.gpgsign true
    git config gpg.format "ssh"
    git config init.defaultBranch main
    git config commit.template "$TEMPLATE_PATH"
    echo "✅ Git config set for $dir ($name <$email>)"
  )
}

# === Step 5: Apply Git config per repository ===
personal_pub_key=$(cat "${PERSONAL_KEY}.pub")
work_pub_key=$(cat "${WORK_KEY}.pub")

# Replace these with actual repo paths
configure_git_project "$HOME/Projects/Personal-repo" "$PERSONAL_NAME" "$PERSONAL_EMAIL" "$personal_pub_key"
configure_git_project "$HOME/Projects/Work-repo" "$WORK_NAME" "$WORK_EMAIL" "$work_pub_key"

echo "🎉 Multi-user Git and SSH setup complete!"
