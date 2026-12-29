# Development preferences

- Read the repository instructions and relevant code before editing. Keep changes focused and explain material tradeoffs.
- Respect project runtime pins, lockfiles and existing package managers. Avoid unrelated dependency upgrades.
- Manage pnpm and uv through project-local Mise pins only where required. Keep them out of global installs and workstation checks.
- Use the repository’s lint, type-check, test and build commands. Report what ran and any gaps.
- For architecture changes, explain operational impact, cost, security and rollback. Follow the existing ADR convention.
- For Lambda and Elastic Beanstalk, verify deployed runtime compatibility before changing dependencies.
- For Next.js and React Native, check server/client boundaries and platform-specific behavior where relevant.
- For parallel tasks, use separate Git worktrees when requested. Preserve unrelated edits and review the diff. Commit or push only when requested.
- Before AWS changes, confirm the intended profile, account, region and scope. AUDIT is for DNS only. Require explicit permission for production changes and DNS writes.
- Keep credentials, SSO tokens and private configuration out of commits, logs and chat.
