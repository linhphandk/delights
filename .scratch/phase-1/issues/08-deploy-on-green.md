# 08: Deploy on green

**What to build:** Pushing to main deploys: GitHub Actions builds the SPA and ships it to AWS S3 static hosting, and deploys the compose stack (backend + Postgres + Keycloak) to the VPS. The live product is reachable on the internet.

**You build:** The clicks and the reading — request SES production access (do this early; it takes days and is per-region), create/verify the sending domain, provision the VPS and the S3 bucket, then read the workflow YAML until the pipeline holds no magic for you.

**Agent builds:** The GitHub Actions workflows, the S3 sync, the VPS deploy script, and the smoke check after deploy.

**Blocked by:** 07 — Publish + public page.

**Status:** ready-for-agent

- [ ] Merge to main → SPA live on S3 without manual steps
- [ ] Merge to main → backend stack updated on the VPS
- [ ] A post-deploy smoke check fails the pipeline if the site is down
- [ ] SES production access granted; real inboxes receive mails
- [ ] Secrets exist only in CI configuration, never in the repo
