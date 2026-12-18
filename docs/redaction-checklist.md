# Redaction checklist (run before every commit)

- [ ] No passwords, API keys, tokens, recovery codes, or private keys (`git diff --cached` check)
- [ ] No public or private IPs, subnets, MAC addresses, or internal DNS names
- [ ] No device serials, service tags, license keys, or account/tenant/subscription IDs
- [ ] No usernames tied to real accounts, emails, or personal info
- [ ] Screenshots cropped/blurred (address bars, system trays, hostnames)
- [ ] Use placeholders: `10.0.LAB.0/24`, `<redacted>`, `lab-hv01`
- [ ] Turn on GitHub secret scanning + push protection when the repo goes public

Source: GitHub secret scanning / push protection docs: https://docs.github.com/en/code-security/secret-scanning
