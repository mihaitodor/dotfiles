# Install dependencies (manually)
# # Install iTerm2 from https://www.iterm2.com/
# # In iTerm2 go to Settings > Advanced and change `Scroll wheel sends arrow keys when in alternate screen mode` to Yes
# > brew install bash-completion coreutils gnu-tar gnu-sed tree telnet the_silver_searcher fd bat htop btop eza ripgrep jq yq gnupg git go gofumpt graphviz python3 uv ruff pipx colima docker docker-buildx docker-compose broot mc dua-cli dust jless gron fzf tokei oha git-delta difftastic homeport/tap/dyff jesseduffield/lazydocker/lazydocker lazygit rustup npm glow libpq pgcli kubectl kubie derailed/k9s/k9s helm dive mitmproxy oha sevenzip maccy
# > pipx install oshit
# > ssh-keygen -t rsa -b 4096
# > cat .ssh/id_rsa.pub # Paste the output in https://github.com/settings/keys -> SSH keys for both authentication and signing
# > echo "$(git config --get user.email) namespaces=\"git\" $(cat ~/.ssh/id_rsa.pub)" >> ~/.ssh/allowed_signers

# Command history
export HISTSIZE=10000000
export SAVEHIST=10000000
setopt extended_history       # Write the history file in the ":start:elapsed;command" format
setopt append_history         # Allow multiple parallel shells to append to the command history file
setopt inc_append_history     # Immediately append to the history file, not just when a term is killed
#setopt share_history          # Share history across terminals
setopt hist_expire_dups_first # Expire duplicate entries first when trimming history
setopt hist_expire_dups_first # Expire duplicate entries first when trimming history
setopt hist_find_no_dups      # Do not display a line previously found
setopt hist_reduce_blanks     # Remove superfluous blanks before recording entry

# Enhance zsh experience
setopt hist_verify          # Don't execute immediately upon history expansion when using `!...` to search for a previously-run command
export DIRSTACKSIZE=8       # Depth of directory stack
setopt auto_pushd           # Make the `cd` command push the previous dir onto dirstack
setopt pushd_silent         # Don't print the dirstack when running the `cd` command
setopt pushd_to_home        # Naked pushd (or cd with autopushd) takes you to the home dir
setopt interactive_comments # Enable comments in interactive terminal

# Don't trim space when typing a `|` following tab completion
export ZLE_REMOVE_SUFFIX_CHARS=$' \t\n;&'

# Hide OSX bash deprecation warning
export BASH_SILENCE_DEPRECATION_WARNING=1

# Enable autocompletion
autoload -Uz compinit && compinit

# Gpg
export GPG_TTY=$(tty)

# Git
function parse_git_branch() {
  # Try to fetch the current branch, if any
  ref=$(git rev-parse --abbrev-ref HEAD 2> /dev/null) || true
  if [[ "${ref}" == "HEAD" ]]; then
    # If we're not on a branch, then try to fetch the current (latest) tag which matches the current commit
    # If we can't find any tag for this commit, then return the current short SHA
    ref=$(git describe --exact-match --tags 2> /dev/null || git rev-parse --short --verify HEAD 2> /dev/null) || true
  fi

  if [[ -z "${ref}" ]]; then
    # Check if we're in a git repo which might be freshly-initialised and not contain any commits
    if [[ "$(git rev-parse --is-inside-work-tree 2> /dev/null)" == "true" ]]; then
      echo " [#] "
    else
      echo " "
    fi
    # Bail out early if we couldn't find any ref
    return
  fi

  if [[ -n $(git status -s -uno --ignore-submodules=dirty 2> /dev/null) ]]; then
    echo " [${ref} *] "
  else
    echo " [${ref}] "
  fi
}
COLOR_DEF=$'%f'
COLOR_USR=$'%F{243}'
COLOR_DIR=$'%F{197}'
COLOR_GIT=$'%F{39}'
setopt PROMPT_SUBST
export PROMPT='${COLOR_USR}%n@%m ${COLOR_DIR}%~${COLOR_GIT}$(parse_git_branch)${COLOR_DEF}%% '
alias g='git'
alias gd='git -c core.pager=delta -c delta.navigate=true'
alias gdd='git -c core.pager=delta -c delta.side-by-side=true -c delta.navigate=true'
alias gsb='g co $(g br | fzf)'
# Fix trackpad scroll when using delta for diffs
export DELTA_PAGER='less --mouse'

# The Silver Searcher
alias agcpp='ag -G "[ch]\+\+$"'
alias agg='ag --go'
alias agp='ag --py'

# Go
export PATH="${PATH}:${HOME}/go/bin"
function goimports_all() {
  # Usage: goimports_all excluded_dir1 excluded_dir2 ...

  declare -a excluded_folders
  for folder in "$@"; do
    excluded_folders+=(-not -path "./${folder}/*")
  done

  find . -name \*.go "${excluded_folders[@]}" -exec goimports -w {} \;
}

# Python
alias uvsh='eval $(uv venv --allow-existing 2>&1 | tail -n 1 | sed "s/Activate with: //")'

# Postgres psql
export PATH="${PATH}:/opt/homebrew/opt/libpq/bin"

# pipx
export PATH=${HOME}/.local/bin:${PATH}

# Broot
source "${HOME}/.config/broot/launcher/bash/br"

# Kubernetes
alias k='kubectl'
alias kb='kubie'
function klogs () {
  if (( $# == 0 )); then
    echo "usage: klogs [extra kubectl logs args...] app-name" >&2
    return 1
  fi
  local app="${@: -1}"
  kubectl logs -l "app=${app}" --prefix --all-containers --max-log-requests 10 "${@:1:${#}-1}"
}

# Benthos
alias benthos='redpanda-connect'
