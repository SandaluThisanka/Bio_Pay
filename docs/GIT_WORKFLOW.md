# 🔀 Git Workflow & Version Control Strategy

## 📊 Branching Strategy

We follow a **Modified GitFlow** workflow optimized for microservices development.

### Branch Types

```
main (production)
├── develop (integration)
│   ├── feature/biometric-face-registration
│   ├── feature/payment-transaction-processing
│   ├── feature/client-profile-page
│   ├── feature/merchant-dashboard
│   ├── bugfix/payment-duplicate-transaction
│   └── hotfix/security-jwt-vulnerability
```

### Branch Naming Convention

| Type | Pattern | Example | Description |
|------|---------|---------|-------------|
| **Feature** | `feature/<service>-<description>` | `feature/biometric-face-verification` | New features |
| **Bugfix** | `bugfix/<service>-<issue>` | `bugfix/payment-card-validation` | Bug fixes |
| **Hotfix** | `hotfix/<critical-issue>` | `hotfix/security-patch` | Critical production fixes |
| **Release** | `release/v<version>` | `release/v1.0.0` | Release preparation |
| **Chore** | `chore/<task>` | `chore/update-dependencies` | Maintenance tasks |

### Service Prefixes

Use these prefixes for better organization:

- `biometric-` → Biometric Service changes
- `payment-` → Payment Service changes
- `client-` → User mobile app changes
- `merchant-` → Merchant mobile app changes
- `admin-` → Admin panel changes
- `infra-` → Infrastructure/DevOps changes
- `docs-` → Documentation changes

## 📝 Commit Message Convention

We use **Conventional Commits** specification.

### Format

```
<type>(<scope>): <subject>

[optional body]

[optional footer]
```

### Types

| Type | Description | Example |
|------|-------------|---------|
| `feat` | New feature | `feat(biometric): add face detection endpoint` |
| `fix` | Bug fix | `fix(payment): resolve transaction timeout` |
| `docs` | Documentation | `docs(readme): update setup instructions` |
| `style` | Code style (formatting) | `style(payment): format code with prettier` |
| `refactor` | Code refactoring | `refactor(biometric): optimize face matching algorithm` |
| `test` | Adding tests | `test(payment): add unit tests for transactions` |
| `chore` | Maintenance | `chore(deps): update spring boot to 3.2.1` |
| `perf` | Performance improvement | `perf(biometric): improve face recognition speed` |
| `ci` | CI/CD changes | `ci(github): add deployment workflow` |
| `build` | Build system changes | `build(maven): update dependencies` |
| `revert` | Revert previous commit | `revert: revert "feat: add payment gateway"` |

### Examples

```bash
# Good commit messages
feat(biometric): implement face registration API endpoint
fix(payment): handle null pointer in transaction service
docs(api): add swagger documentation for user endpoints
refactor(client): restructure authentication flow
test(merchant): add integration tests for QR generation
chore(docker): update biometric service dockerfile

# Bad commit messages (avoid these)
fixed bug
update
WIP
asdfgh
done
```

### Commit Message Body (Optional)

For complex changes, add a body:

```
feat(payment): implement card tokenization

- Integrate with payment gateway API
- Add card validation logic
- Store encrypted card tokens
- Implement PCI-DSS compliance measures

Closes #123
```

## 🔄 Workflow Process

### 1. Starting New Work

```bash
# Update your local develop branch
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/biometric-face-registration

# Make changes and commit
git add .
git commit -m "feat(biometric): add face registration endpoint"

# Push to remote
git push origin feature/biometric-face-registration
```

### 2. Pull Request Process

1. **Create PR** from your feature branch to `develop`
2. **Title format:** Same as commit convention
   - Example: `feat(biometric): add face registration API`
3. **Description:** Include:
   - What changes were made
   - Why these changes are needed
   - Related issues (if any)
   - Testing done
4. **Request review** from team members
5. **Address feedback** and push updates
6. **Merge** after approval (use squash merge for features)

### 3. Code Review Checklist

Reviewers should check:

- ✅ Code follows project conventions
- ✅ Tests are included and passing
- ✅ Documentation is updated
- ✅ No security vulnerabilities
- ✅ Performance considerations
- ✅ Error handling is proper
- ✅ Commit messages are clear

### 4. Release Process

```bash
# Create release branch from develop
git checkout develop
git pull origin develop
git checkout -b release/v1.0.0

# Update version numbers, changelog, etc.
# ... make final adjustments ...

# Commit changes
git commit -m "chore(release): prepare v1.0.0"

# Merge to main
git checkout main
git merge release/v1.0.0
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin main --tags

# Merge back to develop
git checkout develop
git merge release/v1.0.0
git push origin develop

# Delete release branch
git branch -d release/v1.0.0
```

### 5. Hotfix Process

```bash
# Create hotfix from main
git checkout main
git pull origin main
git checkout -b hotfix/security-patch

# Fix the issue
git commit -m "fix(security): patch JWT vulnerability"

# Merge to main
git checkout main
git merge hotfix/security-patch
git tag -a v1.0.1 -m "Hotfix v1.0.1"
git push origin main --tags

# Merge to develop
git checkout develop
git merge hotfix/security-patch
git push origin develop
```

## 🔒 Branch Protection Rules

### Main Branch

- ✅ Require pull request reviews (2 approvals)
- ✅ Require status checks to pass
- ✅ Require branches to be up to date
- ✅ No direct commits (merge through PR only)
- ✅ Require signed commits

### Develop Branch

- ✅ Require pull request reviews (1 approval)
- ✅ Require status checks to pass
- ✅ Allow force pushes (restricted to admins)

## 🏷️ Tagging Strategy

### Version Format

We use **Semantic Versioning (SemVer)**: `MAJOR.MINOR.PATCH`

- **MAJOR:** Breaking changes
- **MINOR:** New features (backwards compatible)
- **PATCH:** Bug fixes

### Tagging Commands

```bash
# Create annotated tag
git tag -a v1.0.0 -m "Release version 1.0.0"

# Push tags
git push origin --tags

# List tags
git tag -l

# Delete tag (if needed)
git tag -d v1.0.0
git push origin :refs/tags/v1.0.0
```

## 🚫 Common Mistakes to Avoid

### ❌ Don't

- Commit directly to `main` or `develop`
- Use vague commit messages ("fix", "update")
- Create PR with multiple unrelated changes
- Leave commented-out code
- Commit sensitive data (API keys, passwords)
- Use `git push -f` on shared branches

### ✅ Do

- Create feature branches for all work
- Write clear, descriptive commit messages
- Keep commits focused and atomic
- Update documentation with code changes
- Run tests before pushing
- Rebase feature branches regularly

## 🛠️ Useful Git Commands

```bash
# Sync with remote
git fetch origin
git pull origin develop

# Interactive rebase (clean up commits)
git rebase -i HEAD~3

# Stash changes
git stash save "work in progress"
git stash pop

# View commit history
git log --oneline --graph --decorate --all

# Undo last commit (keep changes)
git reset --soft HEAD~1

# Check branch status
git status

# View differences
git diff
git diff develop..feature/my-feature
```

## 📊 Git Workflow Visualization

```
main (v1.0.0) ──●────────────────────●─── (v1.1.0)
                │                    │
                └── hotfix/bug ──────┘
                
develop ────────●──●──●──●──●──●────●──────
                │  │  │  │  │  │    │
                │  │  │  │  │  │    └── feature/admin-dashboard
                │  │  │  │  │  └──────── feature/merchant-qr
                │  │  │  │  └──────────── bugfix/payment-issue
                │  │  │  └──────────────── feature/client-profile
                │  │  └──────────────────── feature/payment-api
                │  └──────────────────────── feature/biometric-verify
                └──────────────────────────── feature/biometric-register
```

## 📞 Need Help?

If you're unsure about any Git operation:
1. Ask the team lead
2. Check Git documentation: https://git-scm.com/docs
3. Use `git help <command>` for command-specific help

---

**Remember:** Good version control practices lead to better collaboration and code quality! 🎯
