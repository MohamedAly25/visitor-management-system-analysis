# Database Migrations

The Visitor Management System uses Flyway (https://flywaydb.org) to version-control the PostgreSQL schema that backs the core services.

## Structure
```
database/
  README.md
  migrations/
    V1__core_schema.sql
```
- Migration filenames follow `V<version>__<description>.sql` so the Flyway CLI can apply them sequentially.
- SQL scripts are idempotent where possible and guarded with `IF NOT EXISTS` clauses to support repeatable provisioning in lower environments.

## Prerequisites
1. PostgreSQL 14+ (managed instances such as Aurora, Azure Database for PostgreSQL, or self-hosted)
2. Flyway CLI 10+
3. An environment-specific configuration file that provides the JDBC URL, username, and password (see `flyway.conf.sample`).

## Running Migrations
```
flyway -configFiles ./flyway.conf.migration migrate
```
- `flyway.conf.migration` should define at minimum `flyway.url`, `flyway.user`, `flyway.password`, and `flyway.locations=filesystem:./database/migrations`.
- Use `flyway info` to view applied/pending migrations and `flyway repair` only if metadata table cleanup is required.

## Local Developer Workflow
1. Create a `.env` or `flyway.conf.local` that points to your local Postgres instance.
2. Run `flyway migrate` whenever a new migration is added.
3. Developers proposing schema changes should add a new versioned SQL file inside `database/migrations` and update `docs/system-analysis/data-model.md` to keep documentation synchronized.

## Continuous Integration
- CI pipelines should execute `flyway -configFiles ./flyway.conf.ci migrate -baselineOnMigrate=true` against disposable databases per pull request.
- Production deployments follow the same command but leverage a locked-down service principal for database access.
