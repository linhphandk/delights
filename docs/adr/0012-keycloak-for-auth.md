# Keycloak for authentication

Authentication runs on Keycloak, self-hosted in the backend's docker-compose. The SPA performs the OIDC Authorization Code flow with PKCE; the Rust backend verifies Keycloak's JWTs via its published keys (JWKS). Email verification and password reset are Keycloak features over SMTP; publishing a Media Kit is gated on the verified-email claim.

Why: no vendor in the auth path, full ownership of user data, and — recorded explicitly — the founder wants to learn Keycloak. The security bar stays NIST SP 800-63B-4 / OWASP ASVS 5.0.0 V6 as Keycloak's configuration checklist.

## Considered Options

- Supabase Auth (rejected: vendor in the stack)
- AWS Cognito (rejected: cloud-only, no local replica for CI; more expensive per MAU)
- Hand-rolled auth in Rust (rejected: the ASVS checklist becomes permanent owned work)
- Ory Kratos (leaner, but no admin console — and the learning goal favors Keycloak)

## Consequences

- A second production service to operate: upgrades, realm/client configuration, SMTP setup.
- Keycloak needs a transactional SMTP provider (chosen at ticket time; free tiers cover Phase 1).
- CI boots Keycloak from a realm-export JSON checked into the repo — reproducible and offline.
- Shares the backend VPS: ~0.5–1 GB RAM; total infrastructure stays under ~€6/month.
