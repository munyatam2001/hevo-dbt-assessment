# Hevo dbt Assessment

## Architecture
PostgreSQL (Docker) → Hevo Pipeline (Logical Replication) → Snowflake → dbt → customers table

## Prerequisites
- Python 3.8+
- dbt-snowflake installed
- Snowflake account
- Hevo account

## Environment Variables Required
```bash
export SNOWFLAKE_ACCOUNT="your-account"
export SNOWFLAKE_USER="your-user"
export SNOWFLAKE_PRIVATE_KEY_PATH="/path/to/rsa_key.p8"
```

## dbt Profile
Place this in ~/.dbt/profiles.yml (outside the project):
```yaml
hevo_project:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: "{{ env_var('SNOWFLAKE_ACCOUNT') }}"
      user: "{{ env_var('SNOWFLAKE_USER') }}"
      private_key_path: "{{ env_var('SNOWFLAKE_PRIVATE_KEY_PATH') }}"
      role: SYSADMIN
      warehouse: COMPUTE_WH
      database: HEVO_DB
      schema: HEVO_PUBLIC
      threads: 1
```

## Run the Project
```bash
dbt debug    # test connection
dbt run      # build customers table
dbt test     # run all tests
```

## Models
| Model | Type | Description |
|-------|------|-------------|
| customers | Table | Customer info with order history and lifetime value |

## Tests
- customer_id: unique, not_null
- first_name: not_null
- last_name: not_null
