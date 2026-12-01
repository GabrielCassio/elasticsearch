from conf_client import EsClient

def resp():
    client = EsClient().get_client()
    resp = client.search(
        index="kibana_sample_data_ecommerce",
        query={"match": {"products.product_name": "shirt"}},
        size=3,
    )
    for hit in resp["hits"]["hits"]:
        print(hit["_source"]["products"][0]["product_name"])