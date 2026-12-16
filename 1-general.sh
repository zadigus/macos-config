#! /bin/sh

config_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

# homebrew
# Disable Homebrew confirmation prompts, including during initial installation.
export NONINTERACTIVE=1

/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
echo >>/Users/lmichel/.zprofile
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >>/Users/lmichel/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
brew update
brew upgrade

# wget
brew install wget

# certs
mkdir -p ~/.config/cognex
path_to_cert=~/.config/cognex/CGNX_cacert.pem
wget http://usna-wbscrptp01.pc.cognex.com/COMBINED_CERT_PACKAGE.pem -O ${path_to_cert}
sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain ${path_to_cert}

cat <<EOF >>~/.zshrc
export SSL_CERT_FILE=${path_to_cert}
EOF

cat <<'EOF' >>~/.zshrc
export NODE_EXTRA_CA_CERTS=${SSL_CERT_FILE}
export REQUESTS_CA_BUNDLE=${SSL_CERT_FILE}
EOF

# raycast
brew install --cask raycast
defaults write com.raycast.macos raycastGlobalHotkey -string "Command-49"

# raycast settings import (interactive)
# Complete the import in Raycast, including Settings, Aliases & Hotkeys.
# Enter the export passphrase if prompted.
raycast_config_path="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/raycast.rayconfig"
open -a Raycast "$raycast_config_path"

# karabiner
brew install --cask karabiner-elements
mkdir -p ~/.config/karabiner
cp ./karabiner.json ~/.config/karabiner

# macOS keyboard shortcuts
# Disable Spotlight's Cmd+Space so Raycast can use it.
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
    '<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array></dict></dict>'

# Disable Ctrl+Space (previous input source); use Ctrl+Opt+Space for the next one.
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 \
    '<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>262144</integer></array></dict></dict>'
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 61 \
    '<dict><key>enabled</key><true/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>786432</integer></array></dict></dict>'

# This sets "Move focus to next window" (symbolic hotkey ID 27) to Cmd+Ctrl+Opt+Shift+C
# Since Caps Lock is mapped to Hyper via Karabiner, this becomes Hyper + C
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 27 \
    "<dict><key>enabled</key><true/><key>value</key><dict>\
<key>type</key><string>standard</string>\
<key>parameters</key><array>\
<integer>99</integer>\
<integer>8</integer>\
<integer>1966080</integer>\
</array></dict></dict>"

# Apply keyboard shortcut changes
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

# wezterm
brew install --cask wezterm
brew install font-meslo-lg-nerd-font
cp ./.wezterm.lua ~/

# spotify
brew install --cask spotify

# google chrome
brew install --cask google-chrome

# desktop wallpaper
wallpaper_path="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/venom.jpg"
osascript - "$wallpaper_path" <<'EOF'
on run argv
    set wallpaperFile to POSIX file (item 1 of argv)
    tell application "System Events"
        set picture of every desktop to wallpaperFile
    end tell
end run
EOF

# pass
brew install gnupg pass pinentry-mac
gpgconf --kill gpg-agent
cat <<'EOF' >>~/.zshrc
export GPG_TTY=$(tty)
EOF
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/pass-store.git ~/.password-store

# on the old laptop, run gpg --list-keys --fingerprint
# get the fingerprint without spaces - this gives
fp="2FDBAFCD682D94902E3D64D38C02FDCEB0A18730"
# then run this too on that old laptop:
# gpg --export-secret-keys --armor $fp >~/private-$fp.asc
# gpg --export --armor $fp >~/public-$fp.asc
# gpg --export-ownertrust >~/ownertrust.txt

gpg --import ~/public-$fp.asc
gpg --import ~/private-$fp.asc
gpg --import-ownertrust ~/ownertrust.txt

# zsh
brew install powerlevel10k zsh-autosuggestions zsh-syntax-highlighting zsh-vi-mode
cat <<'EOF' >>~/.zshrc
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme
function zvm_config() {
  ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
}
source $(brew --prefix)/share/zsh-vi-mode/zsh-vi-mode.zsh
EOF

source ~/.zshrc

# if we don't like it, we can remove the "beginning" in the history key to bind below
cat <<'EOF' >>~/.zshrc
HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
EOF

# dns resolution azure stuff
sudo mkdir /etc/resolver
sudo cp ./etc/resolver/* /etc/resolver/
sudo install ./bin/*.sh /usr/local/bin
cat <<'EOF' >>~/.zshrc
alias prod_dns="pass cgnx | sudo -S switch-prod.sh"
alias nonprod_dns="pass cgnx | sudo -S switch-nonprod.sh"
EOF

# nvim
brew install nvim
git clone git@github.com:zadigus/neovim-wsl.git ~/.config/nvim

# tmux
brew install tmux
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cp .tmux.conf ~/
~/.tmux/plugins/tpm/bin/install_plugins

# eza
brew install eza
cat <<'EOF' >>~/.zshrc
alias ls="eza --icons=always"
EOF

# zoxide
brew install zoxide
cat <<'EOF' >>~/.zshrc
eval "$(zoxide init zsh)"
alias cd="z"
EOF

# diverse utilities
brew install yazi fzf rg fd bat yq jq
cat <<'EOF' >>~/.zshrc
alias cat="bat"
EOF

# direnv
brew install direnv
cat <<'EOF' >>~/.zshrc
eval "$(direnv hook zsh)"
EOF
mkdir -p ~/.config/direnv
cp direnv.toml ~/.config/direnv/

# git
brew install lazygit
cp lazygit-config.yml ~/Library/Application\ Support/lazygit/config.yml
cp git-ssh.sh ~/.config/cognex/

brew install git-lfs
sudo git lfs install --system

# obsidian
brew install --cask obsidian
git clone git@github.com:zadigus/math-notes.git ~/Documents/obsidian/math
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/obsidian-cognex.git ~/Documents/obsidian/lmichel
git clone git@github.com:zadigus/magyar.git ~/Documents/obsidian/magyar
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/obsidian-soc2.git ~/Documents/obsidian/soc2
git clone git@github.com:zadigus/srpski.git ~/Documents/obsidian/srpski

# psql
brew install libpq
cat <<'EOF' >>~/.zshrc
export PATH=/opt/homebrew/opt/libpq/bin:$PATH
EOF

# golang
brew install go
cat <<'EOF' >>~/.zshrc
export PATH=$HOME/go/bin:$PATH
EOF

# python
curl -LsSf https://astral.sh/uv/install.sh | sh
cat <<'EOF' >>~/.zshrc
export PATH=~/.local/bin:$PATH
EOF
source ~/.zshrc
uv python install 3.10 3.11 3.12 3.13 3.14 3.15

# terraform
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
brew install terragrunt

cat <<'EOF' >>~/.zshrc
# Force macOS system (cgo) DNS resolver for Terraform tooling.
terraform() {
  GODEBUG=netdns=cgo command terraform "$@"
}

terragrunt() {
  GODEBUG=netdns=cgo command terragrunt "$@"
}
EOF

# k8s
brew install kubectl helm derailed/k9s/k9s kubectx jinja2-cli

# docker
brew install --cask docker-desktop

# Azure
brew install azure-cli
sudo -E az aks install-cli
# Restore ownership of Azure CLI config files created by sudo.
if [ -d "$HOME/.azure" ]; then
    sudo chown -R "$(id -un):$(id -gn)" "$HOME/.azure"
fi
go install github.com/netr0m/az-pim-cli@latest

cat <<'EOF' >>~/.zshrc
alias azl="az login --tenant 35f551b8-4936-4cae-b5d5-ede25fc4816f"
EOF

cat <<'EOF' >>~/.zshrc
brew() {
    command brew "$@"
    local rc=$?
    case "$1" in
    upgrade | install | reinstall) az extension remove -n ssh && az extension add -n ssh >/dev/null ;;
    esac
    return ${rc}
}
EOF

# nodejs
brew install node

# intellij / java / maven
brew install --cask intellij-idea
brew install --cask temurin@21
brew install maven

cat <<'EOF' >>~/.zshrc
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
export PATH=${JAVA_HOME}/bin:${PATH}
EOF

# teamcity
brew install jetbrains/utils/teamcity

# Make Java trust the Cognex root cert as well (needed for Maven/TeamCity DSL
# downloads from corporate/proxied HTTPS endpoints such as
# https://download.jetbrains.com/teamcity-repository).
java_home_21=$(/usr/libexec/java_home -v 21)
if ! sudo "${java_home_21}/bin/keytool" -list -keystore "${java_home_21}/lib/security/cacerts" -storepass changeit -alias cognex-ca >/dev/null 2>&1; then
    sudo "${java_home_21}/bin/keytool" -importcert -trustcacerts \
        -keystore "${java_home_21}/lib/security/cacerts" \
        -storepass changeit \
        -alias cognex-ca \
        -file "${path_to_cert}" \
        -noprompt
fi

# Some corporate TLS paths are intercepted by the firewall and present a
# different chain (issuer CN=ssl.firewall.pc.cognex.com, root
# CN=pc-USNA-ROOTCAP01-CA). Import that chain too so Maven can resolve
# TeamCity DSL artifacts from download.jetbrains.com without PKIX warnings.
openssl s_client -showcerts -servername download.jetbrains.com -connect download.jetbrains.com:443 </dev/null |
    awk '/-----BEGIN CERTIFICATE-----/{i++} {print > ("/tmp/jb-cert-" i ".pem")}'

# The observed order is:
#   /tmp/jb-cert-1.pem -> leaf (CN=download.jetbrains.com)
#   /tmp/jb-cert-2.pem -> issuer (CN=ssl.firewall.pc.cognex.com)
#   /tmp/jb-cert-3.pem -> root (CN=pc-USNA-ROOTCAP01-CA)
if ! sudo "${java_home_21}/bin/keytool" -list -keystore "${java_home_21}/lib/security/cacerts" -storepass changeit -alias ssl-firewall-pc-cognex-com >/dev/null 2>&1; then
    sudo "${java_home_21}/bin/keytool" -importcert -trustcacerts \
        -keystore "${java_home_21}/lib/security/cacerts" \
        -storepass changeit \
        -alias ssl-firewall-pc-cognex-com \
        -file /tmp/jb-cert-2.pem \
        -noprompt
fi

if ! sudo "${java_home_21}/bin/keytool" -list -keystore "${java_home_21}/lib/security/cacerts" -storepass changeit -alias pc-usna-rootcap01-ca >/dev/null 2>&1; then
    sudo "${java_home_21}/bin/keytool" -importcert -trustcacerts \
        -keystore "${java_home_21}/lib/security/cacerts" \
        -storepass changeit \
        -alias pc-usna-rootcap01-ca \
        -file /tmp/jb-cert-3.pem \
        -noprompt
fi

# If Maven cached certificate failures before the cert import, force refresh:
# rm -rf ~/.m2/repository/org/jetbrains/teamcity/configs-dsl-kotlin-hashicorp-vault-plugin
# rm -rf ~/.m2/repository/org/jetbrains/teamcity/configs-dsl-kotlin-latest
# mvn -U teamcity-configs:generate

# ocmal
brew install opam
opam init
opam install ocaml-lsp-server odoc ocamlformat utop merlin
opam user-setup install

# coq
# cf. https://rocq-prover.org/docs/using-opam
eval $(opam env)
opam pin add rocq-prover 9.0.0
opam install rocqide
opam repo add rocq-released https://rocq-prover.org/opam/released
# this install coqc and coq_makefile among other things
opam install coq

# luarocks
brew install luarocks

# vim config
cat <<EOF >>~/.vimrc
inoremap jk <Esc>
" these are milliseconds
set timeoutlen=300
set relativenumber
EOF

ed -s ~/.vimrc <<EOF
0a
let mapleader = "\<Space>"
.
w
EOF

# coqtail support will work only on vim installed by homebrew
# because that version has python support (check with vim --version)
mkdir -p ~/.vim/pack/coq/start
git clone https://github.com/whonore/Coqtail.git ~/.vim/pack/coq/start/Coqtail
vim +helptags\ ~/.vim/pack/coq/start/Coqtail/doc +q

# environment variables
cat <<'EOF' >>~/.zshrc
export ARTIFACTORY_URL=usaw-artifactoryp01.pc.cognex.com
export ARTIFACTORY_USERNAME=lmichel
export ARTIFACTORY_USER_NAME=${ARTIFACTORY_USERNAME}
export ARTIFACTORY_PASSWORD=${ARTIFACTORY_PASSWORD:-$(pass ci/artifactory-token)}
export ARTIFACTORY_USER_PWD=${ARTIFACTORY_PASSWORD}
export DOCKER_REGISTRY=${ARTIFACTORY_URL}:7004/

export PIP_EXTRA_INDEX_URL="https://${ARTIFACTORY_USERNAME}:${ARTIFACTORY_PASSWORD}@${ARTIFACTORY_URL}/artifactory/api/pypi/pypi-usaw-local-MDL/simple https://${ARTIFACTORY_USERNAME}:${ARTIFACTORY_PASSWORD}@${ARTIFACTORY_URL}/artifactory/api/pypi/pypi-usaw-local-Edge_Learning/simple https://${ARTIFACTORY_USERNAME}:${ARTIFACTORY_PASSWORD}@${ARTIFACTORY_URL}/artifactory/api/pypi/pypi-usaw-local-DLCore/simple"
export PIP_INDEX_URL="https://${ARTIFACTORY_USERNAME}:${ARTIFACTORY_PASSWORD}@${ARTIFACTORY_URL}/artifactory/api/pypi/pypi-usaw-virtual-cognex/simple"

export UV_INDEX_URL=${PIP_INDEX_URL}
export UV_DEFAULT_INDEX=${UV_INDEX_URL}
export UV_EXTRA_INDEX_URL=${PIP_EXTRA_INDEX_URL}
export UV_INDEX=${UV_EXTRA_INDEX_URL}
export UV_INDEX_PYPI_USAW_LOCAL_MDL_USERNAME=${ARTIFACTORY_USERNAME}
export UV_INDEX_PYPI_USAW_LOCAL_MDL_PASSWORD=${ARTIFACTORY_PASSWORD}
export UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_USERNAME=${ARTIFACTORY_USERNAME}
export UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PASSWORD=${ARTIFACTORY_PASSWORD}
export UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_USERNAME=${ARTIFACTORY_USERNAME}
export UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_PASSWORD=${ARTIFACTORY_PASSWORD}
export UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_USERNAME=${ARTIFACTORY_USERNAME}
export UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_PASSWORD=${ARTIFACTORY_PASSWORD}

alias docker-python-3.8="docker run --mount type=bind,src=$(pwd),target=/work -e PIP_EXTRA_INDEX_URL -e PIP_INDEX_URL -it ${DOCKER_REGISTRY}python:3.8 bash"
alias docker-python-3.9="docker run --mount type=bind,src=$(pwd),target=/work -e UV_INDEX_PYPI_USAW_LOCAL_MDL_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_MDL_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_PASSWORD -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_USERNAME -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_PASSWORD -e PIP_EXTRA_INDEX_URL -e PIP_INDEX_URL -e UV_INDEX_URL -e UV_EXTRA_INDEX_URL -it ${DOCKER_REGISTRY}python:3.9 bash"
alias docker-python-3.10="docker run --mount type=bind,src=$(pwd),target=/work -e UV_INDEX_PYPI_USAW_LOCAL_MDL_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_MDL_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_PASSWORD -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_USERNAME -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_PASSWORD -e PIP_EXTRA_INDEX_URL -e PIP_INDEX_URL -e UV_INDEX_URL -e UV_EXTRA_INDEX_URL -it ${DOCKER_REGISTRY}python:3.10 bash"
alias docker-python-3.11="docker run --mount type=bind,src=$(pwd),target=/work -e UV_INDEX_PYPI_USAW_LOCAL_MDL_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_MDL_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_PASSWORD -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_USERNAME -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_PASSWORD -e PIP_EXTRA_INDEX_URL -e PIP_INDEX_URL -e UV_INDEX_URL -e UV_EXTRA_INDEX_URL -it ${DOCKER_REGISTRY}python:3.11 bash"
alias docker-python-3.12="docker run --mount type=bind,src=$(pwd),target=/work -e UV_INDEX_PYPI_USAW_LOCAL_MDL_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_MDL_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_PASSWORD -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_USERNAME -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_PASSWORD -e PIP_EXTRA_INDEX_URL -e PIP_INDEX_URL -e UV_INDEX_URL -e UV_EXTRA_INDEX_URL -it ${DOCKER_REGISTRY}python:3.12 bash"
alias docker-python-3.13="docker run --mount type=bind,src=$(pwd),target=/work -e UV_INDEX_PYPI_USAW_LOCAL_MDL_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_MDL_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PASSWORD -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_USERNAME -e UV_INDEX_PYPI_USAW_LOCAL_EDGE_LEARNING_PUBLIC_PASSWORD -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_USERNAME -e UV_INDEX_PYPI_USAW_VIRTUAL_COGNEX_PASSWORD -e PIP_EXTRA_INDEX_URL -e PIP_INDEX_URL -e UV_INDEX_URL -e UV_EXTRA_INDEX_URL -it ${DOCKER_REGISTRY}python:3.13 bash"
EOF

# devcontainer
brew install devcontainer
devcontainer_config_path=~/.config/cognex/devcontainer.json
cp devcontainer.json ${devcontainer_config_path}

cat <<EOF >>~/.zshrc
devup() {
  devcontainer up --config ${devcontainer_config_path} \
    --workspace-folder .
}
alias devnvim="devcontainer exec --config ${devcontainer_config_path} --workspace-folder . uv run nvim"
alias devdown="docker-compose -f docker-compose.fixture.yml -f docker-compose.dev.yml down --remove-orphans"
EOF

# k8scontainer
k8scontainer_config_path=~/.config/cognex/k8scontainer.yaml
cp k8scontainer.yaml $k8scontainer_config_path

cat <<'EOF' >>~/.zshrc
k8sup() {
    envsubst '$PWD $HOME' < ~/.config/cognex/k8scontainer.yaml | ./.k8scontainer/up.sh -c -

    export $(cat .k8scontainer/.env | xargs)

    deployment=${APP_NAME}
    namespace=${APP_NAMESPACE}

    kubectl rollout status deployment/"$deployment" -n "$namespace"

    while true; do
        not_ready=$(kubectl get pods -n "$namespace" -l app.kubernetes.io/name="$deployment" -o jsonpath='{.items[?(@.status.phase!="Running")].metadata.name}')

        if [[ -z "$not_ready" ]]; then
            echo "Development deployment is ready"
            break
        else
            echo "Waiting for development pods to be in 'Running' state: $not_ready"
            sleep 5
        fi
    done
}
k8snvim() {
    kubectl config use-context docker-desktop

    export $(cat .k8scontainer/.env | xargs)

    deployment=${APP_NAME}
    namespace=${APP_NAMESPACE}

    pod_name=$(kubectl get pods -n "$namespace" \
    -l app.kubernetes.io/name="$deployment" \
    -o jsonpath="{.items[0].metadata.name}")

    if [ -z "$pod_name" ]; then
        echo "No pod found for deployment '$deployment' in namespace '$namespace'"
        exit 1
    fi

    echo "Attaching to pod: $pod_name"
    kubectl -n $namespace exec -it $pod_name -- /bin/bash -lc 'uv run nvim'
}
alias k8sdown="./.k8scontainer/down.sh"
alias k8sdownall="./.k8scontainer/down_all.sh"
EOF

# opencode / copilot-cli / codex
brew install anomalyco/tap/opencode copilot-cli
brew install --cask codex

# opencode setup
if [ -d ~/.config/opencode/superpowers ]; then
    (cd ~/.config/opencode/superpowers && git pull)
else
    git clone https://github.com/obra/superpowers.git ~/.config/opencode/superpowers
fi
mkdir -p ~/.config/opencode/plugins ~/.config/opencode/skills ~/.config/opencode/agents
rm -rf ~/.config/opencode/skills/superpowers ~/.config/opencode/plugins/superpowers.js
ln -s ~/.config/opencode/superpowers/.opencode/plugins/superpowers.js ~/.config/opencode/plugins/superpowers.js
ln -s ~/.config/opencode/superpowers/skills ~/.config/opencode/skills/superpowers

git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/skills.git ~/.config/opencode/skills/skills-lmichel
git clone git@github.com:zadigus/skills.git ~/.config/opencode/skills/zadigus
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/agents.git ~/.config/opencode/agents/cognex
git clone git@github.com:zadigus/agents.git ~/.config/opencode/agents/zadigus
cp opencode.json ~/.config/opencode/

# codex: share OpenCode skill checkouts and register native agent adapters.
# Rerun this helper after adding agents to either shared repository.
ruby "$config_dir/bin/setup-codex.rb"

# copilot-cli setup
mkdir -p ~/.github ~/.github/skills
copilot plugin marketplace add obra/superpowers-marketplace
copilot plugin install superpowers@superpowers-marketplace
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/agents.git ~/.github/agents
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/~lmichel/skills.git ~/.github/skills/skills-lmichel
git clone git@github.com:zadigus/skills.git ~/.github/skills/zadigus

# docker sandbox
brew install docker/tap/sbx

# ollama
# curl -fsSL https://ollama.com/install.sh | sh
#
# ollama pull qwen3.6:35b
# ollama pull deepseek-r1:32b
# ollama pull nomic-embed-text
# ollama pull gemma4:31b
#
# cat <<'EOF' >>~/.zshrc
# export OLLAMA_MAX_LOADED_MODELS=2
# export OLLAMA_CONTEXT_LENGTH=128000
# EOF

# telepresence
brew install telepresenceio/telepresence/telepresence-oss

# mirrord
brew install metalbear-co/mirrord/mirrord
git clone ssh://git@usaw-bitbucketp01.pc.cognex.com:7999/mdl/mirrord-setup.git ~/workspace/mirrord-setup
cat <<'EOF' >>~/.zshrc
alias setup_mirrord="$HOME/workspace/mirrord-setup/setup-mirrord.sh"
EOF

# redis-cli -> command rdcli
npm install -g redis-cli

# aws cli
brew install awscli

# click the access token in https://d-906717cf23.awsapps.com/start/#/?tab=accounts
# to get the information required for this command:
aws configure sso

aws_profile=$(aws configure list-profiles)
cat <<EOF >>~/.zshrc
export AWS_PROFILE=${aws_profile}
EOF

aws sso login

# auth0
brew install auth0
