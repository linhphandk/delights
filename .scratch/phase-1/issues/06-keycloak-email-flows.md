# 06: Keycloak email flows (human-core, Keycloak)

**What to build:** Verification and password-reset emails actually arrive in a Creator's inbox, sent by Keycloak over AWS SES SMTP. Passwords are governed by a NIST SP 800-63B-4 policy. A Creator who hasn't verified can log in and draft, but the platform reminds them to verify.

**You build:** The Keycloak realm configuration **yourself, in the admin console** — this is your Keycloak sandbox: SMTP settings (SES credentials), password policy (minimum length per NIST, no composition rules, no forced rotation, breached-password screening if available), required email verification, and the reset flow. Then export the realm and check it in. The agent verifies your config with tests.

**Agent builds:** SES credentials setup guidance, the SPA's "resend verification" and "forgot password" entry points, and the tests that prove emails work.

**Blocked by:** 02 — Signup → empty kit.

**Status:** ready-for-agent

- [ ] A new signup receives a verification email via SES (sandbox mode acceptable in dev; production access noted as a launch task)
- [ ] "Forgot password" delivers a working reset email
- [ ] Password policy matches the NIST checklist and is exported in the realm JSON
- [ ] Unverified Creators can draft but see a Danish verification reminder
- [ ] E2E against the local stack verifies the reminder state
