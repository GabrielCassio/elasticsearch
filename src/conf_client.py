import os
from abc import ABC, abstractmethod
from venv import create
from elasticsearch import Elasticsearch

CLOUD_ID = os.environ.get('CLOUD_ID')
API_KEY = os.environ.get('ES_API_KEY')

class ClientFact(ABC):
    _instance: Elasticsearch | None

    @abstractmethod
    def create_client(self) -> Elasticsearch:
        """Factory Method."""

    @classmethod
    def get_client(cls) -> Elasticsearch:
        if cls._instance is None:
            cls._instance = cls().create_client()
        return cls._instance


class EsClient(ClientFact):

    def create_client(self) -> Elasticsearch:
        if CLOUD_ID:
            return Elasticsearch(
                cloud_id=CLOUD_ID,
                api_key=API_KEY
            )
            
        return Elasticsearch(
            os.environ.get('ES_URL', 'http://localhost:9200'),
            cloud_id=CLOUD_ID,
            api_key=API_KEY,
        )
