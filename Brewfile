# System shape — edit freely. `brew bundle --file=Brewfile` installs anything missing.
# Seeded from the 2026 personal machine, curated (the decade of postgres 12/13/14,
# rbenv, python 3.9+3.10, etc. was intentionally left behind).

# Take over apps that were installed manually instead of erroring on them
cask_args adopt: true

# --- Shell & CLI ---
brew "zsh"
brew "autojump"
brew "gh"
brew "git-delta"
brew "mise"
brew "ripgrep"
brew "jq"
brew "sd"
brew "fd"
brew "neovim"
brew "tree-sitter-cli"  # nvim-treesitter builds parsers with it

# --- Dev ---
brew "awscli"
brew "yarn"

# --- Apps (skipped with --headless) ---
cask "ghostty" unless ENV["HOMEBREW_HEADLESS"]
cask "sublime-text" unless ENV["HOMEBREW_HEADLESS"]
cask "orbstack" unless ENV["HOMEBREW_HEADLESS"]
cask "slack" unless ENV["HOMEBREW_HEADLESS"]
cask "1password" unless ENV["HOMEBREW_HEADLESS"]
cask "ngrok" unless ENV["HOMEBREW_HEADLESS"]

# --- Quick Look niceties (skipped with --headless) ---
cask "qlmarkdown" unless ENV["HOMEBREW_HEADLESS"]
cask "quicklook-video" unless ENV["HOMEBREW_HEADLESS"]
