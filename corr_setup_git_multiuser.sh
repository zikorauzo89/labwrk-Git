#!/usr/bin/env bash
set -e

# === User Configuration ===
PERSONAL_NAME="zikorauzo89 (Personal)"
PERSONAL_EMAIL="zikorauzo.89@gmail.com"
PERSONAL_KEY="$HOME/.ssh/id_ed25519_personal"
PERSONAL_ALIAS="github.com-personal"

WORK_NAME="Airmekar89 (Work)"
WORK_EMAIL="EIwenofu.89@gmail.com"
WORK_KEY="$HOME/.ssh/id_ed25519_work"
WORK_ALIAS="github.com-work"

# === Step 1: Generate SSH Keys ===
mkdir -p ~/.ssh
chmod 700 ~/.ssh

generate_key() {
  local key="$1"
  local email="$2"

  if [[ ! -f "$key" ]]; then
    echo "🔐 Generating SSH key: $key"
    ssh-keygen -t ed25519 -C "$email" -f "$key" -N ""
  fi
}

generate_key "$PERSONAL_KEY" "$PERSONAL_EMAIL"
generate_key "$WORK_KEY" "$WORK_EMAIL"

# === Step 2: SSH Config ===
SSH_CONFIG="$HOME/.ssh/config"
touch "$SSH_CONFIG"
chmod 600 "$SSH_CONFIG"

add_host() {
  local alias="$1"
  local key="$2"
  local label="$3"

  if ! grep -q "Host $alias" "$SSH_CONFIG"; then
    cat <<EOF >> "$SSH_CONFIG"

# $label GitHub
Host $alias
  HostName github.com
  User git
  IdentityFile $key
  IdentitiesOnly yes
EOF
  fi
}

add_host "$PERSONAL_ALIAS" "$PERSONAL_KEY" "Personal"
add_host "$WORK_ALIAS" "$WORK_KEY" "Work"

echo "✅ SSH config updated."

# === Step 3: Commit Message Template ===
TEMPLATE_PATH="$HOME/.gitmessage"

if [[ ! -f "$TEMPLATE_PATH" ]]; then
cat <<'EOF' > "$TEMPLATE_PATH"
######## 50 chars ############################################################
feat(scope): short summary

######## 72 chars ############################################################
Problem:
- What problem does this solve?

Solution:
- How was it solved?

Notes:
- Testing, follow-ups, caveats
EOF
echo "📄 Commit template created."
fi

# === Step 4: Per-Repo Git Config ===
configure_git_project() {
  local dir="$1"
  local name="$2"
  local email="$3"
  local key="$4"

  [[ ! -d "$dir/.git" ]] && {
    echo "⚠️  $dir is not a Git repo. Skipping."
    return
  }

  (
    cd "$dir"
    echo "🔧 Configuring $dir"
    git config user.name "$name"
    git config user.email "$email"
    git config user.signingkey "$key"
    git config gpg.format ssh
    git config commit.gpgsign true
    git config core.editor vim
    git config merge.tool vimdiff
    git config init.defaultBranch main
    git config commit.template "$TEMPLATE_PATH"
  )

  echo "✅ Configured: $name <$email>"
}

# === Step 5: Apply (EDIT PATHS) ===
configure_git_project "$HOME/Projects/Personal-repo" "$PERSONAL_NAME" "$PERSONAL_EMAIL" "$PERSONAL_KEY"
configure_git_project "$HOME/Projects/Work-repo" "$WORK_NAME" "$WORK_EMAIL" "$WORK_KEY"

echo "🎉 Git + SSH multi-identity setup complete!"

