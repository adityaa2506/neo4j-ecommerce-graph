
/*
Data generator for AuraDB to exceed 100k relationships.
Safe to run on Aura Free. APOC is not required.
*/

:param SCALE_USERS => 20000;
:param SCALE_PRODUCTS => 10000;
:param SCALE_CATEGORIES => 50;
:param SCALE_ORDERS => 60000;
:param MAX_ITEMS_PER_ORDER => 5;

// MATCH (n) DETACH DELETE n;  // optional wipe

UNWIND range(1, $SCALE_USERS) AS i
CREATE (:User {userId: i, name: 'User ' + toString(i)});

UNWIND range(1, $SCALE_CATEGORIES) AS i
CREATE (:Category {name: 'Category ' + toString(i)});

UNWIND range(1, $SCALE_PRODUCTS) AS i
WITH i, toString(i) AS s
CREATE (:Product {sku: 'SKU-' + s, name: 'Product ' + s});

MATCH (p:Product), (c:Category)
WITH p, c, rand() AS r
WHERE r < (1.0 / toFloat($SCALE_CATEGORIES)) * 2.0
WITH p, collect(c)[0] AS c1, collect(c)[1] AS c2
WITH p, [c1, c2] AS cats
UNWIND cats AS cat
WITH p, cat WHERE cat IS NOT NULL
MERGE (p)-[:IN_CATEGORY]->(cat);

UNWIND range(1, $SCALE_ORDERS) AS oid
WITH oid, toInteger(rand() * $SCALE_USERS) + 1 AS uid,
     datetime({epochMillis: timestamp() - toInteger(rand()*1000*60*60*24*90)}) AS ts
CREATE (o:Order {orderId: oid, ts: ts})
WITH o, uid
MATCH (u:User {userId: uid})
MERGE (u)-[:PLACED]->(o)
WITH o
WITH o, toInteger(rand()*$MAX_ITEMS_PER_ORDER) + 1 AS itemCount
UNWIND range(1, itemCount) AS _
WITH o, toInteger(rand()*$SCALE_PRODUCTS) + 1 AS pid
MATCH (p:Product {sku: 'SKU-' + toString(pid)})
MERGE (o)-[:CONTAINS]->(p);

CALL {
  WITH 1 AS _
  UNWIND range(1, 100000) AS i
  WITH toInteger(rand() * $SCALE_USERS) + 1 AS a,
       toInteger(rand() * $SCALE_USERS) + 1 AS b
  WITH a, b WHERE a <> b
  MATCH (u1:User {userId: a}), (u2:User {userId: b})
  MERGE (u1)-[:FOLLOWS]->(u2);
} IN TRANSACTIONS OF 5000 ROWS;
