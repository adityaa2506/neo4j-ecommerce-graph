
from neo4j import GraphDatabase
import os

NEO4J_URI = os.getenv("NEO4J_URI", "neo4j+s://<your-instance-id>.databases.neo4j.io")
NEO4J_USER = os.getenv("NEO4J_USER", "neo4j")
NEO4J_PASSWORD = os.getenv("NEO4J_PASSWORD", "replace-with-password")

driver = GraphDatabase.driver(NEO4J_URI, auth=(NEO4J_USER, NEO4J_PASSWORD))

def run_query(tx, cypher, params=None):
    return list(tx.run(cypher, params or {}))

def also_bought(sku):
    cypher = """
    MATCH (:Product {sku: $SKU})<-[:CONTAINS]-(:Order)-[:CONTAINS]->(other:Product)
    WHERE other.sku <> $SKU
    RETURN other.sku AS sku, count(*) AS together
    ORDER BY together DESC
    LIMIT 10
    """
    with driver.session() as session:
        return session.execute_write(run_query, cypher, {"SKU": sku})

def top_categories():
    cypher = """
    MATCH (:Order)-[:CONTAINS]->(p:Product)-[:IN_CATEGORY]->(c:Category)
    RETURN c.name AS category, count(*) AS itemsSold
    ORDER BY itemsSold DESC
    LIMIT 10
    """
    with driver.session() as session:
        return session.execute_read(run_query, cypher)

if __name__ == "__main__":
    print("Top Categories:")
    for rec in top_categories():
        print(rec["category"], rec["itemsSold"])

    print("\nPeople also bought with SKU-123:")
    for rec in also_bought("SKU-123"):
        print(rec["sku"], rec["together"])

    driver.close()
