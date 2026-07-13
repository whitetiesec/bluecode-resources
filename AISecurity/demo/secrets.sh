# Authenticate using the GH CLI
gh auth login
# Check the status of the authentication
gh auth status

# If you haven't downloaded the test repository you need to download it first
git clone git@github-personal:whitetie-org/badbugny-vuln-test.git
cd badbugny-vuln-test
git checkout -b whitetie

# ------ IN THE TARGET REPOSITORY 
# We donwload the pre-commit hook code from the security-baseline repository
gh api -H "Accept: application/vnd.github.v3.raw" repos/whitetie-org/security-baseline/contents/.pre-commit-config.yaml > .pre-commit-config.yaml
# We install the hook for the repository
pre-commit install

# Testing the local webhook, from the ROOT of the BADBUGNY repository
echo 'const demoToken = "ghp_0123456789abcdefghijklmnopqrstuvwxyz"' >> backend/secrets.go

# Try to git commit it
git add backend/secrets.go
git commit -m "adding a new parameter"

# This will fail and the git hook prevented the token to reach the repository
# We will skip the local hook with --no-verify
git commit -m "adding a new parameter" --no-verify

# At this point we have managed to bypass the local web hook but now we will push it and create the PR to trigger the second layer
git push
gh pr create --base main --title "secret creation" --body "secret creation"

# This will trigger the GH action and we can see the result in the Actions Tab -> Secrets Scan


