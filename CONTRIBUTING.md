# Contributing to PayZap

## Branch Strategy
- `main` — Production-ready code
- `develop` — Integration branch
- `feature/*` — New features
- `fix/*` — Bug fixes
- `release/*` — Release preparation

## Commit Convention
```
feat(payment): add NFC offline payment support
fix(pin): correct constant-time comparison in verifyPin
refactor(crypto): extract PBKDF2 to separate utility
test(qr): add edge cases for VPA validation
docs(readme): update build instructions
```

## Pull Request Checklist
- [ ] Tests pass: `flutter test`
- [ ] No analyzer warnings: `flutter analyze`
- [ ] No hardcoded secrets
- [ ] PIN/crypto changes reviewed by security team
- [ ] Offline flow manually tested
- [ ] Updated CHANGELOG.md

## Security Reporting
Report vulnerabilities privately to: security@payzap.in
