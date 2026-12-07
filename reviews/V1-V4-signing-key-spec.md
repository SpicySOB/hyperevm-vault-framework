# V1 to V4: signing-key section of the SPEC (documentation findings)

- **Reviewer:** Happy, review of SPEC section 21.7 "signing-key exposure", dated 2026-12-04. Verdict: **PASS WITH FIXES**, documentation only.
- **Fixed in:** `abbe54d`, "SPEC v0.8.3: Happy fixes to signing-key exposure".

| ID | Severity | Finding (summarized) | Fix |
|---|---|---|---|
| V1 | High (framing) | The live risk is not only quantum: a classical break of the elliptic-curve signature scheme needs no quantum hardware, and the joint statement named no algorithms; the NSA's companion NSS guidance lists algorithms for removal, including some used in cryptocurrencies, without saying they're broken | Section retitled "classical or quantum"; unsourced quotes removed; claims tied to cited sources |
| V2 | High | Rotating to a fresh key is not a mitigation for an algorithm break; a new key's public key is exposed on its first signature | The SPEC now says so plainly and files rotation under "single-key compromise" |
| V3 | Medium | The split between rotation types was inaccurate, and rotation of the trading key is not free (a multi-day gap with no trading key under the old procedure) | Sentences corrected; the gap and the fallback plan are stated |
| V4 | Medium | The escalation trigger was too loose | Trigger widened to the technical terms agencies actually use; concrete signals and a pre-decided response menu added; a deterministic watcher (no model call) is specified |

The commit message summarizes the same fixes: "Classical-or-quantum framing, rotation is not an algorithm-break mitigation, multi-day trading-key gap, tighter trigger and a pre-decide response menu. Docs only; no watcher built."
