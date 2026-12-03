# 05: Content samples

**What to build:** A Creator uploads images as content samples and can attach the link to the original post for each. Uploads persist, respect sensible caps, and appear in the kit.

**You build:** The caps (how many samples, max file size — your call, small but consequential) and the upload validation rules.

**Agent builds:** The multipart upload path through the backend, backend-served storage (the MediaStorage port), and the sample management UI.

**Blocked by:** 04 — Kit content editing.

**Status:** ready-for-agent

- [ ] Images upload, persist, and render in the kit
- [ ] Each sample can carry a link to the original post
- [ ] Over-count and over-size uploads are rejected with Danish errors per your rules
- [ ] Deleting a sample removes it from storage
- [ ] E2E: upload → publish later shows it on the public page (verified in 07)
