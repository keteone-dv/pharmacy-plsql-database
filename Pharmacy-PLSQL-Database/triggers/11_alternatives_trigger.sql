-- Trigger that automatically generates alternative medicines
-- after new medicines are inserted into the medication table.
--
-- It is a compound trigger: each inserted id is collected row by row, and
-- generate_alternatives runs once the whole INSERT statement has finished.
-- Reading medication from a plain row-level trigger would raise ORA-04091
-- (mutating table) for multi-row inserts such as INSERT ... SELECT.

CREATE OR REPLACE TRIGGER trg_generate_alternatives
FOR INSERT ON medication
COMPOUND TRIGGER

    TYPE t_ids IS TABLE OF medication.id_medicamento%TYPE;
    g_new_ids t_ids := t_ids();

    AFTER EACH ROW IS
    BEGIN
        g_new_ids.EXTEND;
        g_new_ids(g_new_ids.LAST) := :NEW.id_medicamento;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        FOR i IN 1 .. g_new_ids.COUNT LOOP
            generate_alternatives(g_new_ids(i));
        END LOOP;
        g_new_ids.DELETE;
    END AFTER STATEMENT;

END trg_generate_alternatives;
/
