<div align="center">

# SQL Readiness

**Is your database ready for AI to query it?**

SQL Readiness scans a SQL Server or Azure SQL database, scores how ready it is for
text-to-SQL on a 0–100 scale, and hands your DBA the exact T-SQL to close the gap —
without a single row of your data leaving your network.

[**Website**](https://sql-readiness.netlify.app) ·
[**Live demo report**](https://sql-readiness.netlify.app/demo) ·
[**Docs**](https://sql-readiness.netlify.app/docs) ·
[**Download**](#download)

<br>

[![SQL Readiness in action: a wrong AI query, the readiness score, a scan, and the fix](media/sql-readiness-preview.gif)](media/sql-readiness.mp4)

<sub>Preview at 2× speed · <a href="media/sql-readiness.mp4"><b>Watch the full 68-second video</b></a></sub>

</div>

---

## Why

Point a text-to-SQL model at a real production schema and accuracy falls apart. The
model usually isn't the problem. The schema is:

- columns named `dt1`, `flg`, `cst_id` that nobody can tell apart
- relationships that exist in practice but were never declared as foreign keys
- three date columns on one table and no hint which one is "order date"
- no descriptions, duplicate tables, placeholder values, sentinel dates

SQL Readiness turns "the AI keeps getting it wrong" into a score, a ranked list of
causes, and a script that fixes them.

## Does fixing the schema actually help?

We ran the same 25 questions through the same model (llama-3.1-8b-instruct, temperature 0,
schema-only prompting, no access to the answers), first against a deliberately degraded
copy of Northwind and then against the same database after applying SQL Readiness's
fixes:

| Schema | Execution accuracy |
|---|---|
| Degraded (cryptic names, no FKs, no descriptions) | 24% |
| After SQL Readiness remediation | **52%** |

**+28 points from schema fixes alone. The model and the questions didn't change.**
Questions that tripped over ambiguous columns and ambiguous dates went to 100%.
Questions that are just hard SQL barely moved, because that
limit comes from the model, not the schema. The messier the schema, the bigger the gain.

## What it checks

Nine weighted dimensions roll up into one score: **Ready ≥ 80 · Needs work 50–79 · Not ready < 50**.

| Dimension | What it catches |
|---|---|
| Referential integrity | FK-shaped columns with no declared FK, with orphan rows confirmed in sampling mode |
| Semantic naming clarity | Cryptic, generic or abbreviated column names |
| Documentation coverage | Tables and columns with no description |
| Naming consistency | The same concept spelled differently across tables |
| Data-type sanity | Dates and amounts stored as strings |
| Ambiguity / duplication | Near-duplicate tables a model can't choose between |
| Obscured logic | Business logic hidden in triggers and computed columns |
| Cardinality signal | Undocumented enum-like columns |
| Junk / data quality | Constant columns, high null rates, placeholders, sentinel dates |

**PII exposure** and **performance risk** are reported as separate flags and kept out of
the score on purpose, so the number can't look good while compliance issues go unaddressed.

Every finding comes with copy-paste remediation SQL (`ALTER TABLE … ADD CONSTRAINT`,
`sp_rename`, column descriptions) for your DBA to review.

## Built for locked-down environments

- **Read-only by default.** The scanner reads catalog views and DMVs. Sampling mode is
  opt-in and only adds `TABLESAMPLE` reads.
- **Your data stays put.** Only findings leave the scanner, never rows. Sampled values
  are reduced to statistics before anything is written.
- **Works fully offline.** Generates a self-contained HTML report with no server, no
  JavaScript and no external calls, so it runs on air-gapped networks.
- **Deterministic.** No LLM in the scoring, so every point traces back to a specific
  finding you can audit.
- **Uploading is opt-in.** Push findings to the web app for trends and team sharing only
  if you choose to.

Supports **SQL Server 2016+** (on-prem, VM or local) and **Azure SQL**.

## Download

| Installer | What you get |
|---|---|
| [**SQLReadiness.msi**](https://github.com/ZEUSXXIV/sqlreadiness-downloads/releases/latest/download/SQLReadiness.msi) | The `readiness-scan` CLI (added to `PATH`) and an MCP server for AI agents |
| [**SqlReadiness-SSMS22.msi**](https://github.com/ZEUSXXIV/sqlreadiness-downloads/releases/latest/download/SqlReadiness-SSMS22.msi) | The SSMS 22 extension: scan, review and remediate inside Management Studio |

These links always point to the newest build. See [all releases](../../releases) for
version history and versioned files.

> **Note:** the installers aren't code-signed yet, so Windows SmartScreen may warn
> you. Choose **More info → Run anyway**.

## Quick start

```powershell
# Score a database and open the report (read-only, metadata only)
readiness-scan --connection "Server=.;Database=MyDb;Integrated Security=true;TrustServerCertificate=true" --output report.html

# Deeper scan: confirms orphan rows, null and junk rates (still never exports rows)
readiness-scan --connection "<conn-string>" --mode sampling --output report.html
```

To preview and apply remediation plans, or upload findings for score trends and a
CI/CD readiness gate, see the [docs](https://sql-readiness.netlify.app/docs).

## About this repository

This repo only hosts the installers. The SQL Readiness source code is private, and
releases are published here automatically by its build pipeline.

**Interested in a pilot or a team license?** [Open an issue](../../issues/new) and
we'll be in touch.
