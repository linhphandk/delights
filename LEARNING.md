# Learning Plan — Rust & Keycloak through Delights

The founder is building this product **as a learning experience for Rust and Keycloak**. Standing rule for every session:

> **Rules are the founder's; plumbing is the agent's.** Each ticket names a "You build" part — the decision-rich logic or configuration, usually under 100 lines. The agent builds everything around it. No ticket merges without the founder running it locally, and every review names one new Rust concept introduced.

## Reading path (arrives with tickets, not upfront)

| When | Read | Why then |
|---|---|---|
| Ticket 01 | Rust Book ch. 1–3 (skim); Keycloak Server Admin Guide, "Getting Started" | Running the stack, first console tour |
| Ticket 02 | Keycloak docs: OIDC clients & the Authorization Code + PKCE flow | You can trace the login dance |
| Ticket 03 | Rust Book ch. 4 (ownership), 6 (enums & match), 8 (strings); start Rustlings in parallel | Your first hand-written Rust |
| Ticket 04 | Diesel Getting Guide (models & migrations) | Reading the agent's models critically |
| Ticket 06 | Keycloak: password policies, SMTP/email, realm export | You configure the realm yourself |
| Ticket 07 | Playwright docs: how E2E asserts behavior, not internals | Reading the tests that prove the product |
| Ongoing | *Zero to Production in Rust* (Palmieri) as the backend reference | Same shape as this project: Rust web backend, tests, CI |

## Resources

- The Rust Programming Language — free, official (doc.rust-lang.org/book)
- Rustlings — free hands-on exercises, run alongside ticket 03
- Comprehensive Rust — free, Google's course, as a second reference
- Keycloak documentation — free (keycloak.org/docs)
- Zero to Production in Rust — the one paid book; its free repo is useful alone

## Division of labor per ticket

See each ticket's "You build" / "Agent builds" sections in `.scratch/phase-1/issues/`. The two human-core tickets are **03 (pure Rust)** and **06 (Keycloak admin UI)**.
