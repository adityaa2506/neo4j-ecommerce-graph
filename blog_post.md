
# From Tables to Relationships: Building a Connected Commerce Graph in Neo4j

This is a hands-on story of how I modeled a small e‑commerce graph in Neo4j, generated >100k relationships, and built useful queries for recommendations and exploration.

## Why a Graph?
Relational databases are great at transactions, but relationships become hard to express at scale (multi-join queries, growing join tables). Graphs store connections as first‑class citizens, so traversals like: “customers who also bought”, “shortest trust path between users”, or “top categories by co-purchase” become natural.

## Data Model
**Nodes**: User(userId, name), Product(sku, name), Category(name), Order(orderId, ts)  
**Relationships**: (:User)-[:PLACED]->(:Order), (:Order)-[:CONTAINS]->(:Product), (:Product)-[:IN_CATEGORY]->(:Category), (:User)-[:FOLLOWS]->(:User)

## Generating >100k Relationships
I used a deterministic Cypher script to create:
- 20k users
- 10k products across 50 categories
- 60k orders with ~3 items each
- Optional 100k FOLLOWS edges

Script: `data_generation.cypher` (runnable on Aura Free, no APOC needed).

## Queries That Matter
1) People Also Bought
```
:param SKU => 'SKU-123';
MATCH (:Product {sku: $SKU})<-[:CONTAINS]-(:Order)-[:CONTAINS]->(other:Product)
WHERE other.sku <> $SKU
RETURN other.sku AS alsoBoughtSKU, count(*) AS timesBoughtTogether
ORDER BY timesBoughtTogether DESC
LIMIT 10;
```
2) Category Affinity Recommendations
```
:param SKU => 'SKU-123';
MATCH (p:Product {sku: $SKU})-[:IN_CATEGORY]->(c:Category)<-[:IN_CATEGORY]-(other:Product)
WHERE other.sku <> $SKU
WITH other, count(*) AS sameCats
RETURN other.sku AS recommendedSKU, sameCats
ORDER BY sameCats DESC
LIMIT 10;
```
3) Shortest Social Path
```
:param USER_A => 1;
:param USER_B => 500;
MATCH (a:User {userId: $USER_A}), (b:User {userId: $USER_B}),
      p = shortestPath((a)-[:FOLLOWS*..6]->(b))
RETURN p;
```
4) Top Categories by Items Sold
```
MATCH (:Order)-[:CONTAINS]->(p:Product)-[:IN_CATEGORY]->(c:Category)
RETURN c.name AS category, count(*) AS itemsSold
ORDER BY itemsSold DESC
LIMIT 10;
```

## Reproducibility
- AuraDB instance: (insert your Database ID)
- Cypher scripts: in this repo
- Sample Python: `app.py` using the official driver

## Next Steps
- Session-based recommendations
- Try GDS on AuraDS
- Stream events via Kafka -> Neo4j

---
Add screenshots of your own runs and observations to make this clearly your original work.
