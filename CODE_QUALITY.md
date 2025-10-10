# Code Quality Standards for ListLift AI

## 🔒 Security First

### Never Commit Secrets
- [ ] No API keys in code
- [ ] No passwords or credentials  
- [ ] No `.env` files (except `.env.example`)
- [ ] No backup files with sensitive data
- [ ] Review `.gitignore` before first commit
- [ ] Use environment variables for all secrets

### Pre-Commit Checklist
Before every commit:
- [ ] Run `git status` and review what's being committed
- [ ] Check for sensitive files in the staging area
- [ ] Verify `.env` and backup files are NOT included
- [ ] Search for hardcoded keys: `grep -r "sk-ant-" .`
- [ ] Search for hardcoded passwords: `grep -r "password.*=" .`

### Automated Protection
```bash
# Install secret scanning
brew install gitleaks
gitleaks protect --staged  # Run before each commit

# Install pre-commit hook
echo '#!/bin/bash
gitleaks protect --staged' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

## 📝 Code Quality

### File Organization
- [ ] Group related files in logical directories
- [ ] Use meaningful file and directory names
- [ ] Keep test files adjacent to source files
- [ ] Document directory structure in README

### Code Style
- [ ] Use consistent naming conventions
- [ ] Write self-documenting code with clear names
- [ ] Add comments for complex logic only
- [ ] Keep functions small and focused
- [ ] Use TypeScript types everywhere

### Error Handling
- [ ] Handle all promise rejections
- [ ] Provide meaningful error messages
- [ ] Log errors with context
- [ ] Never expose internal errors to users
- [ ] Use try-catch blocks appropriately

### Testing
- [ ] Write tests for new features
- [ ] Test error cases and edge cases
- [ ] Mock external dependencies
- [ ] Aim for >80% code coverage
- [ ] Run tests before committing

## 🚀 Before Pushing to GitHub

### Final Checks
- [ ] All tests pass: `npm test`
- [ ] No console.log statements in production code
- [ ] No TODO comments without issue tracking
- [ ] No commented-out code blocks
- [ ] Run linter: `npm run lint`
- [ ] Build succeeds: `npm run build`

### Git Hygiene  
- [ ] Write clear, descriptive commit messages
- [ ] One logical change per commit
- [ ] Squash WIP commits before pushing
- [ ] Review diff before committing: `git diff --staged`
- [ ] Never force push to main (except for security fixes)

### Documentation
- [ ] Update README if features changed
- [ ] Document new environment variables in `.env.example`
- [ ] Update API documentation
- [ ] Add inline code documentation for public APIs

## 🔍 Code Review Standards

### What to Look For
- Security vulnerabilities
- Hardcoded secrets or credentials
- Inefficient algorithms or queries
- Missing error handling
- Unclear variable names
- Duplicate code that should be refactored
- Missing tests for new features
- Breaking changes without migration path

### Review Checklist
- [ ] Code solves the problem correctly
- [ ] No security issues
- [ ] Tests are comprehensive
- [ ] Documentation is updated
- [ ] Performance is acceptable  
- [ ] Error handling is robust
- [ ] Code follows project style

## 🎯 Quality Gates

### Must Pass Before Merge
1. All automated tests pass
2. No security scanning alerts
3. Code review approved
4. Documentation updated
5. No linting errors
6. Build succeeds

### Recommended Tools
- **Linting:** ESLint, Prettier
- **Type Checking:** TypeScript strict mode
- **Testing:** Vitest, Jest
- **Security:** Gitleaks, npm audit
- **Coverage:** Istanbul, c8

## 📊 Metrics to Track

- Test coverage percentage
- Build time
- Bundle size
- Dependency count
- Security vulnerabilities (none!)
- Code duplication percentage

## 🚨 When Something Goes Wrong

### Security Incident
1. Stop immediately
2. Follow SECURITY_INCIDENT.md procedures  
3. Rotate all exposed credentials
4. Clean git history
5. Document what happened
6. Prevent recurrence

### Bug in Production
1. Create hotfix branch
2. Write failing test
3. Fix the bug
4. Verify test passes
5. Fast-track review
6. Deploy immediately
7. Postmortem: why did it happen?

## 💡 Continuous Improvement

- Review and update these standards quarterly
- Learn from incidents and mistakes
- Share knowledge with the team
- Automate more quality checks over time
- Celebrate good catches in code review

---

**Remember:** Quality is not an accident. It requires consistent attention to detail, good processes, and a commitment to excellence.
