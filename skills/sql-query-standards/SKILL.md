---
name: sql-query-standards
description: BigQuery SQL style and standard English column names for Interseguro analytics repos (proc-soat-pricing, mod-soat-taxis-lookalike). Use whenever writing, editing, reviewing or showing a SQL query, including one-off queries shown only in chat, or when naming dataset columns in configs or pandas code.
---

# SQL query standards

These rules follow `proc-soat-pricing/queries/input.sql` and `mod-soat-taxis-lookalike/queries/input.sql`.
Some legacy blocks in those files break the rules: one-letter or abbreviated aliases (`POL`, `DPO`,
`VEH`), leading-comma column lists and unused `ROW_NUMBER` columns. Never copy those blocks.

## Naming

- **Never use one-letter or abbreviated aliases** (`p`, `v`, `t1`, `DPO`). Alias every table with
  its own table name, without project or dataset, in lower case:
  - `V_HIST_VEHICULO` → `AS hist_vehiculo`
  - `v_MD_ENTITY_POLIZA` → `AS md_entity_poliza`
  - `V_PERSONA` → `AS persona`
  - `UNNEST(DATOS_POLIZA) AS datos_poliza`
- When the same table appears twice, add a suffix that says why:
  `taxi_lookalike_scoring` / `taxi_lookalike_scoring_latest`, `hist_vehiculo_current`.
- **CTE names say what each CTE holds**, in English snake_case. Examples: `soat_policies`,
  `vehicle_owners`, `policies_loss`, `clients_last_policy_data`, `plates_expiring_in_period`.
  - A CTE named after its source table (`opm015`, `persona`, `hist_vehiculo`) holds a filtered or
    renamed copy of that table.
  - Use a `_raw` suffix for an intermediate step that a later CTE finishes:
    `clients_last_policy_data_raw` → `clients_last_policy_data`.
- **Output columns** are English snake_case and start with the entity they describe:
  - `car_`: `car_plate`, `car_model_year`
  - `owner_`: `owner_id`, `owner_birth_date`
  - `policy_`: `policy_id`, `policy_start_date`
  - `meta_` for lineage and run metadata: `meta_snapshot_date`, `meta_query_execution_date`,
    `meta_car_plate_source`
  - `client_` for the policy holder (`datos_contratante`), which can differ from the vehicle owner
    (`owner_`, from `hist_vehiculo`): `client_id`, `client_previous_insurer`
- Binary columns end in `_flag`, e.g. `car_renewal_business_flag`, `owner_region_is_province_flag`.
  This includes the target (`car_taxi_flag`, not `flag_taxi`).
- Rename source columns once, in the first CTE that reads them (`placa AS car_plate`,
  `NUMERO_DOCUMENTO AS owner_id`). From then on, use the new names everywhere.
- **No Spanish in output column names.** Source tables keep their Spanish names; only the columns a
  query returns are English. The same names apply in configs, dtypes YAMLs and pandas code.

### Standard column names

Use these names for the usual Spanish source columns. They follow `proc-soat-pricing/queries/input.sql`.

| Source column | Output name |
| --- | --- |
| `periodo` | `period` |
| `placa`, `numero_placa` | `car_plate` |
| `tipo_uso`, `uso_filled` | `car_use` |
| `marca` / `modelo` / `ano_fabricacion` | `car_make` / `car_model` / `car_model_year` |
| `clase`, `clase_filled` | `car_class` |
| `carroceria` | `car_body_type` |
| `asientos` | `car_seats` |
| `suma_asegurada` | `car_value` (`car_market_value` in the taxi model, kept because the trained booster uses it) |
| `numero_poliza` | `policy_id` |
| `fecha_inicio` / `fecha_fin` | `policy_start_date` / `policy_end_date` |
| `prima_total` | `policy_gross_premium` |
| claims / exposure / claim indicator | `policy_claims` / `policy_exposure` / `policy_claim_flag` |
| `hist_vehiculo.numero_documento` / `tipo_documento` | `owner_id` / `owner_id_type` |
| `datos_contratante.numero_documento` / `tipo_documento` | `client_id` / `client_id_type` |
| `party_id` | `owner_party_id` (or `client_party_id`, by whose document was joined) |
| plates per owner document | `owner_cars` (`owner_nontaxi_cars` when taxis are excluded) |
| `sexo` / `fecha_nacimiento` | `owner_sex` / `owner_birth_date` |
| `ubigeo_parque_automotor` | `owner_district_id` |
| `zona_lead` | `owner_area` |
| `departamento` / `provincia` / `distrito` | `owner_region` / `owner_province` / `owner_district` |
| `ingreso_promedio` | `owner_nominal_salary` |
| `ram_mediana` / `ram_promedio` / `ingreso_mediana` (banned sources) | `owner_median_insurable_salary` / `owner_mean_insurable_salary` / `owner_median_income` |

Exception: external contracts keep their names until both sides change together. The taxi batch
inference manifest (`placa`, `numero_documento_cliente`, `tipo_documento_cliente`, `periodo`) and
its `score` / `pred` output are one.

## Layout

- Keywords in UPPER CASE (`SELECT`, `FROM`, `LEFT JOIN`, `CASE WHEN`, `QUALIFY`). Two-space indent.
- `WITH` on its own line. Every later CTE starts on a new line with a **leading comma**:
  ```sql
  WITH soat_policies AS (
    ...
  )

  , vehicle_owners AS (
    ...
  )
  ```
- Each clause keyword starts its own line, and its content is indented below it:
  ```sql
  FROM
    soat_policies
  LEFT JOIN
    policies_loss
  ON
    soat_policies.policy_id = policies_loss.policy_id
  ```
  For a single short condition, `ON soat_policies.placa = hist_vehiculo.placa` on one line is also fine.
- One column per line in `SELECT`, with trailing commas.
- Once a query has more than one source, **always qualify columns** (`hist_vehiculo.numero_documento`).
- Wrap `CASE` expressions in parentheses and put each `WHEN` on its own line, unless the whole
  expression fits on one short line.
- Start filters with `WHERE TRUE`, then one `AND` per line, so any condition can be commented out:
  ```sql
  WHERE
    TRUE
    AND hist_vehiculo.periodo = DATETIME_SUB(CAST(@SNAPSHOT_DATE AS DATETIME), INTERVAL 1 MONTH)
    AND hist_vehiculo.numero_documento IS NOT NULL
  ```
- In the final `SELECT`, group columns by entity (car, owner, policy, scores, metadata) and leave a
  blank line between groups.

## Sources, parameters and dates

- Always write fully qualified table names in backticks: `` `project.dataset.table` ``.
- When a source was migrated, keep the old table as a comment right under the new one:
  ```sql
  FROM
    `is-analytics-storage-pv-513714.sandbox_analitica.V_HIST_VEHICULO` AS hist_vehiculo
    -- Old table: `iter-data-storage-mlops-is-com.golden_record_ml.HIST_VEHICULO`
  ```
- **Pipeline queries** (files in `queries/`) receive their dates as named parameters such as
  `@SNAPSHOT_DATE` and `@MIN_START_DATE`. The values are passed in through the companion `.yaml` or
  the config. Never hard-code run dates in those files.
- **One-off queries** (shown in chat or run by hand) declare their dates at the top with
  `DECLARE START_DATE DATE DEFAULT '...';` and a short comment saying why that date.
- Use `CURRENT_DATE('America/Lima')` for "today".
- Use `DATE_TRUNC(..., MONTH)` for month boundaries.
- `period` (source `periodo`) is the month **before** the policy start, which keeps joins
  point-in-time correct.
- Prefer `SAFE_CAST` for columns that may be dirty.
- Use `IFNULL(x, 0)` only where a missing value really means zero, such as claims for a policy with
  no claims. Never use it to hide a missing join.
- Deduplicate with `QUALIFY ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...) = 1` and a deliberate
  `ORDER BY`. Don't add `ROW_NUMBER` columns that nothing reads.

## Comments

- Pipeline files start with a header block:
  ```sql
  ------------------------------------------------------------------------------------------------
  -- Description: <what the query produces>
  -- Author: <name>
  -- Updated: <YYYY-MM-DD>
  ------------------------------------------------------------------------------------------------
  ```
- Add a one-line comment to a CTE when its grain or purpose is not obvious from its name:
  `-- one row per document; party_id NULL when none is linked`.
- Mark pending clean-ups as `-- TODO(<initials>): ...`.

## Example

```sql
-- Share of SOAT vehicle owners without an Intercorp party_id
DECLARE START_DATE DATE DEFAULT '2024-01-01';   -- vehicle history view starts in 2024-01

WITH soat_policies AS (
  SELECT DISTINCT
    numero_placa AS car_plate,
    datos_vehiculo.tipo_uso AS car_use,
    DATE_SUB(DATE_TRUNC(SAFE_CAST(datos_poliza.fecha_inicio AS DATE), MONTH), INTERVAL 1 MONTH) AS period
  FROM
    `is-analytics-storage-pv.dm_analysis.v_MD_ENTITY_POLIZA` AS md_entity_poliza,
    UNNEST(DATOS_POLIZA) AS datos_poliza,
    UNNEST(DATOS_VEHICULO) AS datos_vehiculo
  WHERE
    TRUE
    AND md_entity_poliza.nombre_grupo_producto = 'SOAT'
    AND datos_vehiculo.tipo_uso IN ('PARTICULAR', 'TAXI')
    AND datos_poliza.fecha_inicio >= START_DATE
)

, vehicle_owners AS (  -- owner of each insured vehicle at the policy's period
  SELECT DISTINCT
    soat_policies.car_use,
    hist_vehiculo.numero_documento AS owner_id,
    hist_vehiculo.tipo_documento AS owner_id_type
  FROM
    soat_policies
  INNER JOIN
    `is-analytics-storage-pv-513714.sandbox_analitica.V_HIST_VEHICULO` AS hist_vehiculo
  ON
    soat_policies.car_plate = hist_vehiculo.placa
    AND soat_policies.period = hist_vehiculo.periodo
)

SELECT
  vehicle_owners.car_use,
  COUNT(*) AS owners
FROM
  vehicle_owners
GROUP BY
  vehicle_owners.car_use
```

## Checklist before showing or saving a query

1. No one-letter or abbreviated aliases. Every alias is its table's name.
2. Every CTE name describes its content.
3. Columns are qualified once there is more than one source.
4. Output columns are English snake_case with entity prefixes, use the standard names above, and
   binary columns end in `_flag`.
5. Dates come from `@PARAMETERS` (pipeline) or `DECLARE` (one-off), never as literals inside the logic.
6. Migrated sources have their `-- Old table:` comment.
