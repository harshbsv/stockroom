-- Read-only checks after generated migrations AND all three supplements.
\set ON_ERROR_STOP on
BEGIN READ ONLY;
DO $$
DECLARE
  missing text;
BEGIN
  SELECT string_agg(name, ', ') INTO missing FROM unnest(ARRAY[
    'workspace_details','membership_role','product_details','movement_balance',
    'movement_source','sale_amounts','sale_line_amounts','movement_product_scope',
    'movement_actor_scope','movement_sale_scope','sale_actor_scope',
    'line_sale_scope','line_product_scope','movement_sale_line'
  ]) name WHERE NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname=name AND convalidated
    AND connamespace='public'::regnamespace AND contype IN ('c','f')
  );
  IF missing IS NOT NULL THEN RAISE EXCEPTION 'Missing constraints %', missing; END IF;

  SELECT string_agg(name, ', ') INTO missing FROM unnest(ARRAY[
    'membership_workspace_user','membership_user','membership_workspace_id',
    'product_workspace_sku','product_workspace_catalog','product_workspace_id',
    'sale_workspace_request','sale_history','sale_workspace_id','sale_line_product',
    'sale_line_workspace_product','movement_manual_request','movement_sale_product',
    'movement_product_history','movement_workspace_history','membership_one_active'
  ]) name WHERE NOT EXISTS (
    SELECT 1 FROM pg_index WHERE indexrelid=to_regclass('public.'||name)
      AND indisvalid AND indisready
  );
  IF missing IS NOT NULL THEN RAISE EXCEPTION 'Missing indexes %', missing; END IF;
  IF NOT EXISTS (SELECT FROM pg_index WHERE indexrelid='public.membership_one_active'::regclass
      AND indisunique AND pg_get_expr(indpred, indrelid)='active') THEN
    RAISE EXCEPTION 'Active membership uniqueness missing';
  END IF;

  SELECT string_agg(name, ', ') INTO missing FROM unnest(ARRAY[
    'sale_immutable','sale_line_immutable','stock_movement_immutable',
    'sale_complete','sale_line_complete'
  ]) name WHERE NOT EXISTS (
    SELECT FROM pg_trigger WHERE tgname=name AND tgenabled IN ('O','A')
      AND tgrelid IN ('public.sale'::regclass,'public.sale_line'::regclass,
                       'public.stock_movement'::regclass)
  );
  IF missing IS NOT NULL THEN RAISE EXCEPTION 'Missing triggers %', missing; END IF;
END $$;
SELECT conrelid::regclass, conname, pg_get_constraintdef(oid)
FROM pg_constraint WHERE contype='f' AND conrelid IN
 ('membership'::regclass,'product'::regclass,'sale'::regclass,
  'sale_line'::regclass,'stock_movement'::regclass) ORDER BY 1,2;
SELECT indexdef FROM pg_indexes WHERE schemaname='public' AND tablename IN
 ('membership','product','sale','sale_line','stock_movement') ORDER BY indexname;
COMMIT;
