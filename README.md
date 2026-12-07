# Pharmacy Database – PL/SQL Project

An Oracle database that normalizes a raw list of medicines into lookup tables, with PL/SQL procedures, a search function and triggers for keeping totals, auditing prices and finding equivalent medicines.

## Data model

- **Lookup tables:** `forma_farmaceutica` (pharmaceutical form), `dci_principio_ativo` (active ingredient, with a running count of medicines), `dosagem` (dosage), `embalagem` (packaging), `titular_aim` (marketing-authorization holder), `grupo_homogeneo` (homogeneous group)
- **`medication`:** the main table, referencing every lookup table, plus price and registration codes
- **`alternatives`:** pairs of equivalent medicines (same active ingredient, dosage and packaging)
- **`results`:** output table filled by the search function
- **`REGISTAALTERACOESPRECOS`:** audit log of price changes and deletions

## What the PL/SQL does

| File | Type | What it does |
|---|---|---|
| `procedures/06_populate_lookup_tables.sql` | procedures | Fill each lookup table with the distinct values from the raw `LISTAGEMMEDICAMENTOS` table |
| `procedures/07_search_function.sql` | function | `Search_Medicines(ingredient, dosage, packaging)` — case-insensitive partial match, writes matches to `results`, returns `0` if anything was found and `1` otherwise |
| `procedures/08_generate_alternatives.sql` | procedure | Records every medicine equivalent to a given one in `alternatives`, in both directions |
| `triggers/09_update_total_trigger.sql` | trigger | Keeps `dci_principio_ativo.total_medicamentos` up to date on insert, delete and change of active ingredient |
| `triggers/10_audit_price_trigger.sql` | trigger | Logs the old and new price on every price change, and the last price when a medicine is deleted |
| `triggers/11_alternatives_trigger.sql` | trigger | Calls `generate_alternatives` for each newly inserted medicine |
| `data/run.sql` | script | Fills the lookup tables and exercises the search function and each trigger with test rows |

## How to run

All scripts are in the `Pharmacy-PLSQL-Database/` folder.

1. **Import the raw dataset** as a table named `LISTAGEMMEDICAMENTOS` (the procedures read the columns `FORMA_FARMACEUTICA`, `DCI`, `DOSAGEM`, `EMBALAGEM_N_UNIDADES_VOLUME`, `TITULAR_AIM`, `GRUPO_HOMOGENEO` and `GRUPO`).
2. Run the scripts in `schema/` (01 → 05).
3. Run the scripts in `procedures/` (06 → 08).
4. Run the scripts in `triggers/` (09 → 11).
5. Run `data/run.sql` with server output on.

## Example

`Search_Medicines` deletes from and inserts into `results`, so call it from a PL/SQL block rather than from a `SELECT`:

```sql
SET SERVEROUTPUT ON;
DECLARE
    v_result NUMBER;
BEGIN
    v_result := Search_Medicines('Pantoprazol', '20 mg', 'Blister');
    DBMS_OUTPUT.PUT_LINE(CASE v_result WHEN 0 THEN 'Found' ELSE 'No match' END);
END;
/

SELECT * FROM results;
```

## Technologies

Oracle SQL · PL/SQL (procedures, functions, triggers)
