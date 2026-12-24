# Security and privacy checklist

- Location is sensitive personal data. Collect only when needed for an explicitly stated attendance action.
- Show a clear notice explaining purpose, fields, retention, authorized viewers and correction process.
- Never track continuously in the background in this foundation.
- Browser GPS can be inaccurate or spoofed; accuracy radius is an estimate, not proof of physical presence or identity.
- Keep service-role credentials server-side. Use least privilege and rotate secrets.
- Test every RLS policy with separate ASN, approver, OPD admin and auditor accounts.
- Restrict admin role assignment to a trusted provisioning process; do not accept role from client payload.
- Minimize precise coordinate retention; define deletion/retention schedule approved by the institution.
- Provide correction/appeal workflow for GPS failures and boundary uncertainty.
- Log administrative policy changes and access to sensitive reports.
