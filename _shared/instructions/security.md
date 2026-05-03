# Safety And Secrets

This workspace may be deployed on a VPS and accessed from multiple devices.

Never store these in the repository:

- API keys
- SSH private keys
- OAuth tokens
- cookies
- auth/session files
- `.env` files with secrets
- private logs
- agent transcripts
- provider credentials

Before running commands that write outside this repository, confirm the target path and prefer a dry run.
The bootstrap script defaults to dry-run mode for this reason.

Do not try to replace hidden vendor system prompts.
Monorepo manages only the files that agents already document and load from disk.

