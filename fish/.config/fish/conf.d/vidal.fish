# Vidal env vars
set -Ux INSTALL4J_HOME_7_0_9 "/opt/install4j7.0.9"
set -Ux INSTALL4J_HOME_8_0_11 "/opt/install4j8.0.11"
set -Ux INSTALL4J_HOME_11_0_5 "/opt/install4j11"
set -Ux INSTALL4J_HOME_13_1_1 "/opt/install4j13/"
set -Ux VAGRANT_HOME "/opt/vagrant-boxes/"

# exploradora settings
set -gx OTEL_EXPORTER_OTLP_ENDPOINT "http://otel.dockersw.vidal.net"
set -gx AGENTSVIEW_PG_URL "postgres://agentsview:agentsview@dockersw.vidal.net:5432/agentsview?sslmode=require" # agentsview pushes to postgres
set -gx AGENTSVIEW_PG_MACHINE "nicokosi" # instead of m machine name
set -gx COPILOT_DIR "~/.copilot/jetbrains-sessions" # agentsview reads this folder

# jcgay/glane settings (secrets live in the OS keyring, see the glane function)
set -gx MASTODON_INSTANCE_URL "https://fosstodon.org"
set -gx GLANE_SUMMARY_URL "http://localhost:11434/v1"   # e.g. Ollama
set -gx GLANE_SUMMARY_MODEL "gemma3"

# Give the tokens to glane only, instead of exporting them to every program.
# Store one with: secret-tool store --label="glane github" service glane-github
function glane
    GLANE_GITHUB_TOKEN=(secret-tool lookup service glane-github) \
    MASTODON_ACCESS_TOKEN=(secret-tool lookup service glane-mastodon) \
    BLUESKY_APP_PASSWORD=(secret-tool lookup service glane-bluesky) \
    command glane $argv
end

# For npm front-end tests that require Chrome:
set -gx CHROME_BIN "/opt/google/chrome/chrome"

# Docker remote host wrappers (inline VAR=val not supported in fish)
function dockersw
    env DOCKER_HOST="tcp://dockersw.vidal.net:4243" DOCKER_API_VERSION="1.39" docker $argv
end

function dockerbo
    env DOCKER_HOST="tcp://dockerbo.vidal.net:4243" DOCKER_API_VERSION="1.39" docker $argv
end

function dockertestsims
    env DOCKER_HOST="tcp://srv-vid-tux242.france.groupe.intra" docker $argv
end

function ctop-dockersw
    env DOCKER_HOST="tcp://dockersw.vidal.net:4243" ctop -a $argv
end

function ctop-dockerbo
    env DOCKER_HOST="tcp://dockerbo.vidal.net:4243" ctop -a $argv
end

function dockersw2
    env DOCKER_HOST="tcp://dockersw2.vidal.net:2376" docker \
        --tlsverify \
        --tlscacert=$HOME/.dotfiles/docker/dockersw2/ca.pem \
        --tlscert=$HOME/.dotfiles/docker/dockersw2/cert.pem \
        --tlskey=$HOME/.dotfiles/docker/dockersw2/key.pem \
        $argv
end

function gdl
    if test -e ./gradlew
        ./gradlew $argv
    else
        gradle $argv
    end
end

# Maven / XML aliases
alias mvn-deps-tree-vidal="mvn dependency:tree -Dincludes='com.vidal*:*:*:*'"
alias mvn-version="xmlstarlet sel -N ns='http://maven.apache.org/POM/4.0.0' -t -c '/ns:project/ns:version/text()' -n pom.xml"

# Script shortcuts
alias check-merges=~/.dotfiles/vidal/check-merges.sh
alias git-multi-fetch=~/.dotfiles/vidal/git-multi-fetch.sh
alias git-multi-tag-list=~/.dotfiles/vidal/git-multi-tag-list.sh
