-- Test fixture following test/integration/historical_sale.dart. Run only
-- against a newly provisioned, isolated SETUP checkout, before browser use.
\set ON_ERROR_STOP on
BEGIN;
SELECT set_config('demo.expected', :'expected', true);
DO $$
DECLARE
  p product;
  manager bigint;
  cashier bigint;
  w bigint;
  sid bigint;
  stamp timestamp;
  opening int;
  qty int;
  amount bigint;
  today date := (now() AT TIME ZONE 'Asia/Kolkata')::date;
BEGIN
  IF current_database() <> 'stockroom' OR inet_server_addr() IS NOT NULL
     OR current_setting('data_directory') <> current_setting('demo.expected')
     OR current_setting('demo.expected') !~ '^/tmp/[^/]+/app/stockroom_server/\.serverpod/development/pgdata$'
  THEN RAISE EXCEPTION 'Expected isolated development socket'; END IF;
  LOCK TABLE product, sale, stock_movement IN SHARE ROW EXCLUSIVE MODE;
  SELECT id INTO STRICT w FROM workspace WHERE name='Cedar & Finch Supply';
  SELECT id INTO STRICT manager FROM membership WHERE "workspaceId"=w AND active AND role='manager';
  SELECT id INTO STRICT cashier FROM membership WHERE "workspaceId"=w AND active AND role='staff';
  IF (SELECT count(*) FROM product WHERE "workspaceId"=w AND "isActive")<>20
     OR (SELECT count(*) FROM workspace)<>1 THEN RAISE EXCEPTION 'Expected standard seed'; END IF;
  IF EXISTS (SELECT FROM sale WHERE "requestFingerprint"='portfolio-week-v1') THEN RETURN; END IF;
  IF EXISTS (SELECT FROM sale) OR EXISTS (SELECT FROM stock_movement)
     OR EXISTS (SELECT FROM product WHERE "onHand"<>0 OR id NOT BETWEEN 1 AND 20)
  THEN RAISE EXCEPTION 'Fresh fixture required'; END IF;

  FOR p IN SELECT * FROM product ORDER BY id LOOP
    opening := CASE WHEN p.id=19 THEN 0 WHEN p.id=20 THEN 3 ELSE 24+p.id END;
    IF opening=0 THEN CONTINUE; END IF;
    stamp := today-7 + time '04:00';
    INSERT INTO stock_movement ("workspaceId","actorMembershipId","productId",type,
      "quantityBefore","quantityDelta","quantityAfter","createdAt","manualRequestId","requestFingerprint",reason)
    VALUES(w,manager,p.id,'receipt',0,opening,opening,stamp,gen_random_uuid(),'fixture','Weekly delivery');
    UPDATE product SET "onHand"=opening,"updatedAt"=stamp WHERE id=p.id;
  END LOOP;
  FOR day_no IN 0..6 LOOP
    FOR basket IN 1..(ARRAY[3,5,4,6,3,7,4])[day_no+1] LOOP
      stamp := today-6+day_no + time '04:00' + basket*interval '65 minutes';
      IF day_no=6 THEN stamp := (now() AT TIME ZONE 'UTC') -
        (5-basket)*least(interval '45 minutes', ((now() AT TIME ZONE 'Asia/Kolkata')-today::timestamp)/6); END IF;
      qty := 1+(basket+day_no)%3;
      SELECT sum("sellingPriceMinor"*qty) INTO amount FROM product
        WHERE id IN (1+(day_no*5+basket)%9,10+(day_no+basket*2)%9);
      INSERT INTO sale ("workspaceId","createdByMembershipId","soldAt","requestId","requestFingerprint","currencyCode","totalMinor","lineCount")
        VALUES(w,cashier,stamp,gen_random_uuid(),'portfolio-week-v1','INR',amount,2) RETURNING id INTO sid;
      FOR p IN SELECT * FROM product WHERE id IN (1+(day_no*5+basket)%9,10+(day_no+basket*2)%9) LOOP
        INSERT INTO sale_line ("workspaceId","saleId","productId","skuSnapshot","productNameSnapshot",quantity,"unitPriceMinor","lineTotalMinor")
          VALUES(w,sid,p.id,p.sku,p.name,qty,p."sellingPriceMinor",qty*p."sellingPriceMinor");
        INSERT INTO stock_movement ("workspaceId","actorMembershipId","productId",type,"quantityBefore","quantityDelta","quantityAfter","createdAt","saleId")
          VALUES(w,cashier,p.id,'sale',p."onHand",-qty,p."onHand"-qty,stamp,sid);
        UPDATE product SET "onHand"="onHand"-qty,"updatedAt"=stamp WHERE id=p.id;
      END LOOP;
    END LOOP;
  END LOOP;
  INSERT INTO stock_movement ("workspaceId","actorMembershipId","productId",type,
    "quantityBefore","quantityDelta","quantityAfter","createdAt","manualRequestId","requestFingerprint",reason)
    VALUES(w,manager,20,'adjustment',3,-1,2,now() AT TIME ZONE 'UTC',gen_random_uuid(),'fixture','Damaged packaging');
  UPDATE product SET "onHand"=2,"updatedAt"=now() AT TIME ZONE 'UTC' WHERE id=20;
END $$;
SET CONSTRAINTS ALL IMMEDIATE;
DO $$
BEGIN
 IF (SELECT count(*) FROM sale)<>32 OR (SELECT count(*) FROM stock_movement)<>84
 OR EXISTS (SELECT FROM product p WHERE "onHand"<>coalesce((SELECT sum("quantityDelta") FROM stock_movement WHERE "productId"=p.id),0))
 OR EXISTS (SELECT FROM (SELECT "quantityBefore",lag("quantityAfter",1,0::bigint) OVER
   (PARTITION BY "productId" ORDER BY "createdAt",id) prior FROM stock_movement) m WHERE "quantityBefore"<>prior)
 OR EXISTS (SELECT FROM sale s JOIN sale_line l ON l."saleId"=s.id GROUP BY s.id
   HAVING count(*)<>s."lineCount" OR sum(l."lineTotalMinor")<>s."totalMinor")
 THEN RAISE EXCEPTION 'Fixture reconciliation failed'; END IF;
END $$;
COMMIT;
