# Session security · 0.6.0

[Español](SESSION_SECURITY.md)

Options → Security offers inactivity locking after 1/5/15/30 minutes, defaulting to five. Only keyboard, clicks and scrolling inside Bael count, without recording key content or monitoring other apps. The monotonic timer checks every five seconds. Background progress does not reset it: long work may be cancelled. Completed files and summaries stay on disk; sensitive UI state is removed. System sleep/session locking also cancels pending authorization and work.

Restoring text/tables, restoring a Word batch, and creating or importing an encrypted backup request fresh macOS device-owner authorization. The system offers supported Touch ID, Apple Watch or user-password methods; Bael never receives that password. One authorization covers a complete batch. Cancelled/denied authorization does not perform the requested action or create a batch output folder. Input/session revisions are checked after authorization; late success cannot reopen a locked session.

Options → Retention reviews the last opening date of up to ten recent projects, using 30/90/180/365-day reminders (default 90). This is neither data age nor a full vault inventory. Forget recent history requires confirmation and removes only local names/access metadata, never vaults, keys or backups. No automatic/cryptographic deletion is implemented.

Red, yellow and green messages include text and symbols. Green confirms the stated check only; it does not certify anonymity. “?” buttons explain safeguards and their limits. Locking does not guarantee physical memory zeroing, clipboard erasure or deletion of exported copies.

The vault format, AES-GCM encryption and Keychain ACL remain unchanged. This is application-flow authorization, not a Secure Enclave migration or a comprehensive security audit. Validation uses synthetic data, injected success/denial/cancellation/late-success tests, one real system-approved synthetic restoration and a real timer with a simulated expired deadline. The native run does not identify the method used and does not validate native cancellation or five actual minutes of inactivity.

[Validation](VALIDATION.md) · [Security](../SECURITY.en.md) · [Privacy](PRIVACY.en.md)
