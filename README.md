# Neo4j Connected Commerce Demo (AuraDB)

A small, verifiable project that demonstrates practical Neo4j skills:
- Data model (Users, Products, Categories, Orders)
- Data generation to exceed **100k relationships** (meets GraphAcademy verification requirement)
- Real Cypher queries for recommendations, "people also bought", shortest path, and basic graph analytics
- Minimal Python app using the official Neo4j driver

> **Important:** Replace placeholders (URI, USERNAME, PASSWORD) with your AuraDB credentials. Run the Cypher files in Neo4j Browser or Neo4j Desktop connected to Aura.

## 1) Data Model (High-Level)
- `(:User {userId, name})`
- `(:Product {sku, name})`
- `(:Category {name})`
- `(:Order {orderId, ts})`

**Relationships**
- `(:User)-[:PLACED]->(:Order)`
- `(:Order)-[:CONTAINS]->(:Product)`
- `(:Product)-[:IN_CATEGORY]->(:Category)`
- `(:User)-[:FOLLOWS]->(:User)` (optional social signal)

This model creates rich paths for recommendations, co-purchases, and traversal queries.

## 2) How to Run
1. Open **Neo4j AuraDB Free** (or an existing AuraDB instance).
2. In **Neo4j Browser**, run `data_generation.cypher` to create nodes and **>100k relationships**.
3. Run `queries.cypher` to test queries (recommendations, co-purchases, shortest path, top categories).
4. (Optional) Use `app.py` to execute queries from Python.

## 3) Expected Relationship Counts
- `PLACED` ~50k - 80k
- `CONTAINS` ~120k - 200k
- `IN_CATEGORY` = number of products (10k)
- `FOLLOWS` ~100k (if enabled)
> Aggregate relationships will exceed **100k** even without `FOLLOWS` due to `CONTAINS` edges.

## 4) Queries Included
- People also bought (co-purchase via shared orders)
- Product recommendations by category affinity
- Shortest path between two users via `FOLLOWS`
- Top categories by purchase volume
- Active users and basket size distribution

## 5) Getting Your Aura **Database ID**
In **Neo4j Aura Console** → open your instance → **Details** → copy **Database ID** (format like `123ab035`). Paste it into your submission.

## 6) Security & Cleanup
- Use separate credentials for demos.
- To reset, run `MATCH (n) DETACH DELETE n;` (dangerous—wipes all data).

---

## Repo Structure
```
neo4j-proof-pack/
├─ README.md
├─ data_generation.cypher
├─ queries.cypher
├─ app.py
├─ requirements.txt
└─ blog_post.md
```

## License
MIT
