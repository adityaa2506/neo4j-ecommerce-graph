
MATCH (p:Product)-[:IN_CATEGORY]->(c:Category)
RETURN p.sku AS sku, p.name AS product, collect(c.name)[0..3] AS categories
LIMIT 10;

:param SKU => 'SKU-123';
MATCH (:Product {sku: $SKU})<-[:CONTAINS]-(:Order)-[:CONTAINS]->(other:Product)
WHERE other.sku <> $SKU
RETURN other.sku AS alsoBoughtSKU, count(*) AS timesBoughtTogether
ORDER BY timesBoughtTogether DESC
LIMIT 10;

:param SKU => 'SKU-123';
MATCH (p:Product {sku: $SKU})-[:IN_CATEGORY]->(c:Category)<-[:IN_CATEGORY]-(other:Product)
WHERE other.sku <> $SKU
WITH other, count(*) AS sameCats
RETURN other.sku AS recommendedSKU, sameCats
ORDER BY sameCats DESC, recommendedSKU
LIMIT 10;

:param USER_A => 1;
:param USER_B => 500;
MATCH (a:User {userId: $USER_A}), (b:User {userId: $USER_B}),
      p = shortestPath((a)-[:FOLLOWS*..6]->(b))
RETURN p;

MATCH (:Order)-[:CONTAINS]->(p:Product)-[:IN_CATEGORY]->(c:Category)
RETURN c.name AS category, count(*) AS itemsSold
ORDER BY itemsSold DESC
LIMIT 10;

MATCH (u:User)-[:PLACED]->(o:Order)
WITH u, count(o) AS orders
WHERE orders >= 2
MATCH (u)-[:PLACED]->(o)-[r:CONTAINS]->()
WITH u, orders, count(r)*1.0/orders AS avgBasket
RETURN u.userId AS user, orders, round(avgBasket,2) AS avgItemsPerOrder
ORDER BY orders DESC
LIMIT 10;

CALL db.relationshipTypes() YIELD relationshipType
CALL {
  WITH relationshipType
  CALL db.relationships() YIELD relationshipType AS rt
  WITH rt WHERE rt = relationshipType
  RETURN count(*) AS c
}
RETURN relationshipType, c
ORDER BY c DESC;
