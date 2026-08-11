# Sanitized archive: Codex configuration backup, 2026-08-06

This is the durable, safe record of `/Users/anthony/.codex/config.toml.bak-2026-08-06`, retained for the Section 8 skills/plugins/connectors audit. The original backup contained plaintext credential values and must not be kept or backed up. No credential values are included here.

## Historical state worth preserving

- Default routing at the time: `gpt-5.6-luna` at low effort. It was superseded by the audited baseline in `config/codex-config-baseline.toml`; this record does not authorize changing the current live default.
- Previously enabled plugin inventory: `anthropic-skills@claude-cowork`, `cowork-plugin-management@claude-cowork`, `productivity@claude-cowork`, `zoom-plugin@claude-cowork`, `google-calendar@openai-curated`, `slack@openai-curated`, and `dak@data-agent-kit-starter-pack-marketplace`, in addition to the current bundled/runtime plugins.
- Historical MCP inventory for Section 8 review: `computer-use` (disabled), `xcode`, `notebook`, `visualization`, `bigquery`, `spanner`, `alloydb-postgres-admin`, `alloydb-postgres`, `cloud-sql-postgresql-admin`, `cloud-sql-postgresql`, `knowledge_catalog`, `dataproc`, `serverless-spark`, `bigtable`, `google-developer-knowledge`, and `supabase`.
- The old Stitch MCP launched a package directly; the active configuration now uses the Keychain wrapper. Preserve that safer live arrangement.

## Deliberately excluded

The source backup had legacy values in Stitch, database-password, and Gemini-key fields. They are intentionally not copied here. Section 13's no-plaintext-keys verification applies to this archive too.
