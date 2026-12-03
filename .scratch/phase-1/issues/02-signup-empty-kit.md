# 02: Signup → empty kit

**What to build:** A Creator signs up with email and password through Keycloak (OIDC Authorization Code flow with PKCE), logs in, and lands on a dashboard showing their empty draft Media Kit — created automatically and owned by their account. Logging out and back in shows the same kit.

**You build:** Decode your own login token (jwt.io) and read the OIDC flow in Keycloak's docs until you can say what the SPA, Keycloak, and the backend each do in the dance.

**Agent builds:** The OIDC wiring, session handling, and lazy kit creation on first authenticated API call.

**Blocked by:** 01 — Walking skeleton.

**Status:** ready-for-agent

- [ ] A new visitor can sign up with email + password and reach the dashboard
- [ ] The dashboard shows exactly one empty draft kit owned by the signed-up Creator
- [ ] Logout → login returns to the same kit
- [ ] Unauthenticated API calls are rejected by the backend
- [ ] E2E: signup → dashboard flow passes against the local stack
