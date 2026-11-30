-- Deploy rls:rls_store_views to pg
-- requires: rls_helpers

BEGIN;

CREATE VIEW core.v_my_batch_balance AS
SELECT * FROM core.v_batch_balance
WHERE store_id IN (SELECT s FROM account.fn_my_stores() AS s);

CREATE VIEW core.v_my_product_availability AS
SELECT * FROM core.v_product_availability
WHERE store_id IN (SELECT s FROM account.fn_my_stores() AS s);

REVOKE ALL ON core.v_batch_balance, core.v_product_availability
    FROM PUBLIC, manager, florist, salesperson;
GRANT SELECT ON core.v_batch_balance, core.v_product_availability TO administ, analyst;

GRANT SELECT ON core.v_my_batch_balance TO manager, florist;
GRANT SELECT ON core.v_my_product_availability TO manager, florist, salesperson;

COMMIT;
