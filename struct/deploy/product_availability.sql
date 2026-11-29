-- Deploy struct:product_availability to pg
-- requires: batch_balance
-- requires: store_products
-- requires: product_components

BEGIN;

CREATE VIEW core.v_product_availability AS
WITH stock AS (
    SELECT store_id, material_id, sum(balance) AS qty
    FROM core.v_batch_balance
    WHERE NOT is_expired AND balance > 0
    GROUP BY store_id, material_id
)
SELECT
    sp.store_id,
    sp.product_id,
    NOT EXISTS (
        SELECT 1
        FROM core.product_components AS pc
        LEFT JOIN stock AS st
               ON st.store_id = sp.store_id
              AND st.material_id = pc.material_id
        WHERE pc.product_id = sp.product_id
          AND COALESCE(st.qty, 0) < pc.quantity
    ) AS is_available
FROM core.store_products AS sp;

COMMIT;
