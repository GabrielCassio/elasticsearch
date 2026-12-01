# Roteiro de apresentação prática: Elasticsearch

*Duração total: \~1h45 · Referência: Elasticsearch 9.x (série atual 9.4) e cliente Python `elasticsearch` 9.x · Dataset único: catálogo de produtos de uma loja de informática (índice `produtos`)*

## Visão geral do roteiro

| # | Módulo | Duração | Formato dominante |
| --- | --- | --- | --- |
| 1 | Introdução ao Elasticsearch | 10 min | Slides |
| 2 | Fundamentos e conceitos | 15 min | Slides + Kibana |
| 3 | Configuração do ambiente | 10 min | Terminal + navegador |
| 4 | Operações fundamentais (CRUD) | 15 min | Dev Tools + Python |
| 5 | Query DSL (destaque) | 30 min | Dev Tools + Python |
| 6 | Demonstração integrada | 15 min | Código Python + terminal |
| 7 | Conceitos intermediários e avançados | 7 min | Slides |
| 8 | Encerramento | 3 min | Slides |

**Nota de compatibilidade.** Verifiquei nas páginas oficiais da Elastic que a série atual é a 9.x (a página de download e o repositório do cliente Python mostram 9.4.x; o cliente `elasticsearch` 9.4 saiu em 2026). Pontos que o roteiro respeita: (a) o cliente deve ter a mesma versão major do servidor (`elasticsearch>=9,<10`); (b) não existem mais *mapping types* (sempre `_doc`); (c) o cliente Python usa parâmetros nomeados (`query=`, `mappings=`, `document=`) em vez do antigo `body=`; (d) o quickstart local oficial é o script `start-local`. Eu não executei os exemplos em um cluster real: faça um ensaio completo antes da apresentação e confira o número exato da versão em elastic.co/downloads/elasticsearch.

---

## Módulo 1: Introdução (10 min · slides)

**Objetivo:** entender o que é o Elasticsearch, que problemas resolve e onde ele se encaixa.

**Conteúdo**

- O que é: mecanismo distribuído de busca e análise, baseado em Apache Lucene, exposto por API REST com documentos JSON.
- Problemas que resolve: busca textual com relevância, busca tolerante a erros de digitação, filtros e agregações rápidas sobre grandes volumes, análise de logs.
- Casos de uso: busca em e-commerce e sites, logs e observabilidade, segurança (SIEM), busca em documentos, busca semântica/vetorial e contexto para aplicações de IA.
- Comparação (slide de tabela):

|  | Relacional (PostgreSQL) | NoSQL tradicional (MongoDB) | Mecanismo de busca (Elasticsearch) |
| --- | --- | --- | --- |
| Força | Transações, integridade, joins | Flexibilidade de esquema, escala de escrita | Relevância, busca textual, agregações |
| Consulta típica | `WHERE nome = 'x'` | Filtro por campo | "produtos parecidos com notebook gamer", ordenados por relevância |
| Consistência | Forte (ACID) | Varia | Quase em tempo real (NRT) |
| Papel ideal | Fonte da verdade | Armazenamento de documentos | Índice de busca derivado da fonte da verdade |

- Elastic Stack (antigo "ELK"): Elasticsearch (armazenar e buscar), Kibana (visualizar e explorar), Logstash e Beats/Elastic Agent (ingestão).
- Arquitetura geral: cliente → API REST → nó coordenador → shards nos nós de dados.

**Explicação:** reforçar a ideia central: o Elasticsearch normalmente **complementa** o banco principal, não o substitui.

**Demonstração:** nenhuma (apenas slides).

**Transição:** "Para usar bem a ferramenta, precisamos falar a língua dela: cluster, índice, documento, mapping e índice invertido."

---

## Módulo 2: Fundamentos e conceitos (15 min · slides + Kibana)

**Objetivo:** dominar o vocabulário e entender por que a busca é rápida.

**Conteúdo e explicação**

| Conceito | Definição | Finalidade | Exemplo no catálogo | Relação |
| --- | --- | --- | --- | --- |
| Cluster | Conjunto de nós com o mesmo nome | Escala e alta disponibilidade | Cluster `docker-cluster` local | Contém nós |
| Node | Instância do Elasticsearch | Guardar dados e executar buscas | 1 nó no ambiente local | Hospeda shards |
| Index | Coleção de documentos com estrutura semelhante | Organizar dados (≈ tabela) | `produtos` | Dividido em shards |
| Document | Unidade de dado em JSON (≈ linha) | O que se indexa e retorna | Um produto | Pertence a um índice |
| Field | Chave dentro do documento | Cada campo tem um tipo | `nome`, `preco` | Descrito no mapping |
| Mapping | Esquema: tipo de cada campo | Define como indexar | `nome` = `text`, `categoria` = `keyword` | Determina analyzers e consultas possíveis |
| Shard | Fatia de um índice (um índice Lucene) | Paralelismo e distribuição | `number_of_shards: 1` | Primário e réplica |
| Replica | Cópia de um shard primário | Tolerância a falhas e leitura | `number_of_replicas: 1` em produção | Fica em outro nó |
| Inverted index | Mapa termo → documentos | Busca textual rápida | "gamer" → docs 2 e 6 | Gerado por analyzers |
| Analyzer | Tokenizer + filtros aplicados ao texto | Normalizar texto (minúsculas, stopwords, radical) | `portuguese` | Usado na indexação e na busca de campos `text` |
| Relevance score | Nota de relevância (algoritmo BM25) | Ordenar resultados | `_score` | Calculado por shard sobre o índice invertido |

**Ponto-chave:** `text` é analisado (busca de texto completo); `keyword` não é (valor exato, filtros, ordenação, agregações).

**Inverted index, exemplo no campo `nome`:**

| Termo | Documentos |
| --- | --- |
| notebook | 1, 2 |
| gamer | 2, 6 |
| logitech | 3, 8 |

**Score (BM25), em uma frase:** termos raros (IDF alto), que aparecem mais vezes (TF) em campos mais curtos, pontuam mais.

**Demonstração (Kibana Dev Tools)**

```
POST _analyze
{ "analyzer": "portuguese", "text": "Notebooks para Estudantes" }
```

**Resultado esperado:** lista de tokens em minúsculas, sem a stopword "para" e com plural removido ("notebooks" → "notebook"). Compare com `"analyzer": "standard"`, que só divide e põe em minúsculas.

**Transição:** "Vamos subir um cluster e ver tudo isso funcionando."

---

## Módulo 3: Configuração do ambiente (10 min · terminal + navegador)

**Objetivo:** ter Elasticsearch, Kibana e um cliente Python conectados.

### Alternativa A (prioritária): local com Docker via start-local

Pré-requisito: Docker (no Windows, WSL).

```bash
curl -fsSL https://elastic.co/start-local | sh
```

O script cria a pasta `elastic-start-local/` com `.env`, `start.sh`, `stop.sh` e `uninstall.sh`, e sobe Elasticsearch em `http://localhost:9200` e Kibana em `http://localhost:5601`. Esta configuração é **apenas para desenvolvimento**, nunca para produção.

```bash
cd elastic-start-local
source .env
export ES_URL=http://localhost:9200
export ES_API_KEY=$ES_LOCAL_API_KEY
curl -H "Authorization: ApiKey $ES_API_KEY" $ES_URL
```

**Resultado esperado:** JSON com `cluster_name`, `version.number` (9.x) e `"tagline": "You Know, for Search"`. No navegador, abra o Kibana (usuário `elastic`, senha em `ES_LOCAL_PASSWORD` no `.env`) e vá em **Dev Tools → Console**.

Alternativa sem Kibana, para quem quiser só o servidor (confira a tag exata em elastic.co/downloads/elasticsearch):

```bash
docker run -d --name es -p 9200:9200 -e discovery.type=single-node -e xpack.security.enabled=false -e ES_JAVA_OPTS="-Xms1g -Xmx1g" docker.elastic.co/elasticsearch/elasticsearch:9.4.3
```

Nesse caso não há autenticação: use `Elasticsearch('http://localhost:9200')` sem `api_key`. Só para demonstração.

### Cliente Python

```bash
python -m venv .venv && source .venv/bin/activate
pip install "elasticsearch>=9,<10"
```

`conexao.py`:

```python
import os
from elasticsearch import Elasticsearch

es = Elasticsearch(os.environ.get('ES_URL', 'http://localhost:9200'),
                   api_key=os.environ['ES_API_KEY'])
print(es.info()['version']['number'])
print(es.ping())
```

**Resultado esperado:** imprime `9.x.y` e `True`.

### Alternativa B: Elastic Cloud (apresentar em 1 minuto)

1. Criar conta em cloud.elastic.co (teste gratuito de 14 dias, sem cartão, segundo a página oficial).
2. Criar um projeto **Elasticsearch Serverless** (ou uma *deployment* hospedada).
3. Na página do projeto, copiar o **endpoint do Elasticsearch** e criar uma **API key**.
4. Abrir o Kibana pelo botão da interface e usar **Dev Tools → Console**.
5. O mesmo `conexao.py` funciona com `ES_URL` e `ES_API_KEY` apontando para a nuvem.

**Atenção:** em Serverless, `number_of_shards` e `number_of_replicas` são gerenciados pela plataforma. Remova `settings` na criação do índice.

**Transição:** "Ambiente pronto. Vamos criar nosso primeiro índice."

---

## Módulo 4: Operações fundamentais (15 min · Dev Tools + Python)

**Objetivo:** executar o ciclo completo de vida de índices e documentos.

**Explicação:** cada operação tem versão REST (Dev Tools, que equivale a `curl` com cabeçalho `Authorization: ApiKey ...`) e versão Python.

### 4.1 Criar índice com mapping

```
PUT produtos
{
  "settings": { "number_of_shards": 1, "number_of_replicas": 0 },
  "mappings": {
    "properties": {
      "nome": { "type": "text", "analyzer": "portuguese", "fields": { "keyword": { "type": "keyword" } } },
      "descricao": { "type": "text", "analyzer": "portuguese" },
      "categoria": { "type": "keyword" },
      "marca": { "type": "keyword" },
      "preco": { "type": "scaled_float", "scaling_factor": 100 },
      "estoque": { "type": "integer" },
      "avaliacao": { "type": "float" },
      "tags": { "type": "keyword" },
      "criado_em": { "type": "date" }
    }
  }
}
```

**Resultado esperado:** `{"acknowledged": true, "shards_acknowledged": true, "index": "produtos"}`.

**Explique:** `nome` é multi-field: `text` para busca e `nome.keyword` para ordenação, agregação e wildcard exato. Réplicas em 0 só porque o ambiente local tem um nó.

Python: crie o arquivo `dados.py`, reutilizado até o fim da apresentação.

```python
SETTINGS = {'number_of_shards': 1, 'number_of_replicas': 0}
MAPPINGS = {'properties': {
    'nome': {'type': 'text', 'analyzer': 'portuguese', 'fields': {'keyword': {'type': 'keyword'}}},
    'descricao': {'type': 'text', 'analyzer': 'portuguese'},
    'categoria': {'type': 'keyword'},
    'marca': {'type': 'keyword'},
    'preco': {'type': 'scaled_float', 'scaling_factor': 100},
    'estoque': {'type': 'integer'},
    'avaliacao': {'type': 'float'},
    'tags': {'type': 'keyword'},
    'criado_em': {'type': 'date'}}}

PRODUTOS = [
 {'id': 1, 'nome': 'Notebook Dell Inspiron 15', 'descricao': 'Notebook com processador Intel Core i5, 8 GB de RAM e SSD de 256 GB, ideal para trabalho e estudo.', 'categoria': 'informatica', 'marca': 'Dell', 'preco': 3499.90, 'estoque': 12, 'avaliacao': 4.5, 'tags': ['notebook', 'trabalho', 'estudo'], 'criado_em': '2026-01-15'},
 {'id': 2, 'nome': 'Notebook Gamer Acer Nitro 5', 'descricao': 'Notebook gamer com placa de vídeo dedicada, tela de 144 Hz e 16 GB de RAM.', 'categoria': 'informatica', 'marca': 'Acer', 'preco': 5299.00, 'estoque': 5, 'avaliacao': 4.7, 'tags': ['notebook', 'gamer'], 'criado_em': '2026-02-10'},
 {'id': 3, 'nome': 'Mouse Sem Fio Logitech M280', 'descricao': 'Mouse sem fio compacto com receptor USB e bateria de longa duração.', 'categoria': 'perifericos', 'marca': 'Logitech', 'preco': 89.90, 'estoque': 150, 'avaliacao': 4.3, 'tags': ['mouse', 'sem fio'], 'criado_em': '2026-03-05'},
 {'id': 4, 'nome': 'Teclado Mecânico Redragon Kumara', 'descricao': 'Teclado mecânico com iluminação RGB e switches vermelhos, voltado para jogos.', 'categoria': 'perifericos', 'marca': 'Redragon', 'preco': 249.90, 'estoque': 40, 'avaliacao': 4.6, 'tags': ['teclado', 'mecanico', 'gamer'], 'criado_em': '2026-03-20'},
 {'id': 5, 'nome': 'Monitor LG UltraWide 29 Polegadas', 'descricao': 'Monitor ultrawide de 29 polegadas, resolução Full HD, ideal para produtividade e edição.', 'categoria': 'monitores', 'marca': 'LG', 'preco': 1199.00, 'estoque': 8, 'avaliacao': 4.8, 'tags': ['monitor', 'ultrawide'], 'criado_em': '2026-04-02'},
 {'id': 6, 'nome': 'Headset Gamer HyperX Cloud II', 'descricao': 'Headset gamer com som surround virtual e microfone removível.', 'categoria': 'audio', 'marca': 'HyperX', 'preco': 599.00, 'estoque': 0, 'avaliacao': 4.7, 'tags': ['headset', 'gamer'], 'criado_em': '2026-04-18'},
 {'id': 7, 'nome': 'Fone de Ouvido Bluetooth JBL Tune 510BT', 'descricao': 'Fone de ouvido Bluetooth dobrável com graves potentes e até 40 horas de bateria.', 'categoria': 'audio', 'marca': 'JBL', 'preco': 229.00, 'estoque': 60, 'avaliacao': 4.4, 'tags': ['fone', 'bluetooth'], 'criado_em': '2026-05-07'},
 {'id': 8, 'nome': 'Webcam Full HD Logitech C920', 'descricao': 'Webcam Full HD 1080p com microfone embutido para videochamadas.', 'categoria': 'perifericos', 'marca': 'Logitech', 'preco': 449.00, 'estoque': 25, 'avaliacao': 4.6, 'tags': ['webcam', 'trabalho'], 'criado_em': '2026-05-25'},
 {'id': 9, 'nome': 'Smartphone Samsung Galaxy A55', 'descricao': 'Smartphone com tela AMOLED de 6,6 polegadas, 128 GB de armazenamento e câmera tripla.', 'categoria': 'celulares', 'marca': 'Samsung', 'preco': 1899.00, 'estoque': 30, 'avaliacao': 4.5, 'tags': ['smartphone', 'android'], 'criado_em': '2026-06-12'},
 {'id': 10, 'nome': 'Cabo HDMI 2 Metros', 'descricao': 'Cabo HDMI de 2 metros para conectar monitores, TVs e notebooks.', 'categoria': 'acessorios', 'preco': 29.90, 'estoque': 300, 'avaliacao': 4.0, 'tags': ['cabo', 'hdmi'], 'criado_em': '2026-07-01'},
]
```

O produto 10 **não tem `marca`** (será útil na query `exists`) e o produto 6 está **sem estoque** (útil em filtros).

`criar_indice.py`:

```python
from conexao import es
from dados import SETTINGS, MAPPINGS

print(es.indices.create(index='produtos', settings=SETTINGS, mappings=MAPPINGS))
```

Se o índice já existir (você acabou de criar via REST), apague antes com `DELETE produtos` ou `es.indices.delete(index='produtos')`.

### 4.2 Inserir documentos

```
PUT produtos/_doc/1
{ "nome": "Notebook Dell Inspiron 15", "descricao": "Notebook com processador Intel Core i5, 8 GB de RAM e SSD de 256 GB, ideal para trabalho e estudo.", "categoria": "informatica", "marca": "Dell", "preco": 3499.90, "estoque": 12, "avaliacao": 4.5, "tags": ["notebook", "trabalho", "estudo"], "criado_em": "2026-01-15" }
```

Resultado esperado: `"result": "created"`, `"_version": 1`. Repetir o `PUT` com o mesmo id retorna `"updated"` e `_version: 2`.

`POST produtos/_doc` (sem id) gera um id automático.

Python:

```python
from dados import PRODUTOS
from conexao import es

p = {k: v for k, v in PRODUTOS[1].items() if k != 'id'}
print(es.index(index='produtos', id=2, document=p)['result'])
```

### 4.3 Carga em lote (Bulk API)

```python
from elasticsearch import helpers
from conexao import es
from dados import PRODUTOS

acoes = ({'_index': 'produtos', '_id': p['id'],
          '_source': {k: v for k, v in p.items() if k != 'id'}} for p in PRODUTOS)
ok, erros = helpers.bulk(es, acoes, refresh=True)
print(ok, erros)
```

Resultado esperado: `10 []`. Em REST, a Bulk API recebe NDJSON (`POST _bulk`, uma linha de ação e uma de documento, terminando com quebra de linha). Mostre apenas o slide: a versão Python é mais prática.

### 4.4 Consultar, atualizar, remover

```
GET produtos/_doc/1
GET produtos/_search
{ "query": { "match_all": {} } }
POST produtos/_update/1
{ "doc": { "preco": 3299.90, "estoque": 10 } }
PUT produtos/_doc/99
{ "nome": "Produto de Teste", "categoria": "acessorios", "preco": 1 }
DELETE produtos/_doc/99
```

```python
print(es.get(index='produtos', id=1)['_source']['nome'])
print(es.update(index='produtos', id=1, doc={'preco': 3299.90, 'estoque': 10})['result'])
es.index(index='produtos', id=99, document={'nome': 'Produto de Teste', 'categoria': 'acessorios', 'preco': 1})
print(es.delete(index='produtos', id=99)['result'])
print(es.count(index='produtos')['count'])
```

Resultados esperados: `GET` retorna `found: true` e o `_source`; `_update` retorna `"updated"`; `DELETE` retorna `"deleted"`; o `count` final é **10**. (Volte o preço do produto 1 para 3499.90 antes do módulo 5, para os resultados abaixo baterem.)

### 4.5 Inspecionar e excluir índice

```
GET produtos
GET produtos/_mapping
GET produtos/_settings
GET produtos/_count
GET _cat/indices?v
DELETE produtos
```

`GET produtos` devolve aliases, mappings e settings. Mostre `GET _cat/indices?v` (colunas `health`, `docs.count`, `store.size`). **Só execute o `DELETE` no fim**, ou recrie o índice com `criar_indice.py` + bulk antes do módulo 5.

**Explicação adicional:** os documentos ficam visíveis para busca após o *refresh* (por padrão a cada 1 s). Por isso `refresh=True` no bulk do exemplo, só para a demonstração; em produção evite.

**Transição:** "Já guardamos e recuperamos dados. Agora a parte que faz o Elasticsearch valer a pena: buscar."

---

## Módulo 5: Query DSL (30 min · Dev Tools + Python)

**Objetivo:** escrever consultas de texto completo, exatas, compostas, e usar agregações, ordenação e paginação.

**Estrutura de toda busca:** `GET produtos/_search` com `query`, `size`, `from`, `sort`, `aggs`. Cada hit traz `_score` e `_source`; `hits.total.value` indica o total.

Helper Python para as demonstrações:

```python
from conexao import es

def mostrar(r):
    print('total:', r['hits']['total']['value'])
    for h in r['hits']['hits']:
        s = h['_source']
        print(f"  {h['_score'] if h['_score'] is not None else '-'}  {s['nome']}  R$ {s['preco']}")
```

### 5.1 Match (busca de texto completo)

**Objetivo:** buscar palavras com análise de texto, ordenando por relevância.

```
GET produtos/_search
{ "query": { "match": { "nome": "notebook gamer" } } }
```

```python
mostrar(es.search(index='produtos', query={'match': {'nome': 'notebook gamer'}}))
```

**Resultado:** 3 hits. Por padrão o operador é **OR**: o Notebook Gamer Acer (tem os dois termos) vem primeiro; Notebook Dell e Headset Gamer HyperX (um termo cada) depois. Com `{"match": {"nome": {"query": "notebook gamer", "operator": "and"}}}` sobra só o Acer. Com `"fuzziness": "AUTO"`, "notbook" ainda acha os notebooks.

**Cenário real:** caixa de busca do site.

### 5.2 Term (valor exato) e a diferença entre `match` e `term`

```
GET produtos/_search
{ "query": { "term": { "categoria": "perifericos" } } }
```

**Resultado:** 3 hits (mouse, teclado, webcam), todos com o mesmo score (sem noção de "mais relevante").

**Momento didático (faça ao vivo):**

```
GET produtos/_search
{ "query": { "term": { "nome": "Notebook" } } }

GET produtos/_search
{ "query": { "term": { "nome": "notebook" } } }

GET produtos/_search
{ "query": { "term": { "categoria": "Perifericos" } } }
```

**Resultados:** o primeiro retorna **0** (o índice invertido guarda "notebook" em minúsculas; `term` não analisa a entrada). O segundo retorna 2 hits. O terceiro retorna **0** (`keyword` diferencia maiúsculas de minúsculas).

|  | `match` | `term` |
| --- | --- | --- |
| Analisa a entrada? | Sim (mesmo analyzer do campo) | Não, usa o valor literal |
| Campo ideal | `text` | `keyword`, número, data, booleano |
| Pergunta que responde | "Quais documentos falam disso?" | "Qual documento tem exatamente este valor?" |
| Gera score relevante | Sim | Constante; costuma ir dentro de `filter` |

**Regra de ouro:** texto completo → `match`/`multi_match`/`match_phrase` em campos `text`; valores exatos → `term`/`terms`/`range` em campos `keyword`/numéricos.

### 5.3 Bool: must, should, must\_not, filter

```
GET produtos/_search
{
  "query": {
    "bool": {
      "must":     [ { "match": { "descricao": "notebook" } } ],
      "filter":   [ { "term": { "categoria": "informatica" } },
                    { "range": { "preco": { "gte": 3000, "lte": 5000 } } } ],
      "must_not": [ { "term": { "estoque": 0 } } ],
      "should":   [ { "term": { "tags": "estudo" } } ]
    }
  }
}
```

**Resultado:** 1 hit, o Notebook Dell (R$ 3.499,90). O Acer sai porque custa R$ 5.299,00. O `should` apenas **aumenta o score** de quem tem a tag "estudo".

| Cláusula | Significado | Afeta score? |
| --- | --- | --- |
| `must` | Deve casar (AND) | Sim |
| `filter` | Deve casar | Não (e pode ser cacheada) |
| `should` | Deveria casar (bônus; obrigatório se não houver `must`/`filter`) | Sim |
| `must_not` | Não pode casar | Não |

**Cenário real:** busca com filtros de categoria, faixa de preço e estoque disponível.

### 5.4 Range

```
GET produtos/_search
{ "query": { "range": { "preco": { "gte": 200, "lte": 1200 } } }, "sort": [ { "preco": "asc" } ] }
```

**Resultado:** 5 hits em ordem: JBL R$ 229, Redragon R$ 249,90, Webcam R$ 449, HyperX R$ 599, Monitor LG R$ 1.199. Em datas, use `"criado_em": { "gte": "now-90d/d" }` (date math).

### 5.5 Exists

```
GET produtos/_search
{ "query": { "bool": { "must_not": { "exists": { "field": "marca" } } } } }
```

**Resultado:** 1 hit (Cabo HDMI, sem marca). **Cenário:** auditoria de qualidade de dados.

### 5.6 Prefix e Wildcard

```
GET produtos/_search
{ "query": { "prefix": { "marca": "Log" } } }

GET produtos/_search
{ "query": { "wildcard": { "nome.keyword": "Notebook*" } } }
```

**Resultados:** `prefix` retorna Mouse e Webcam Logitech (2 hits); `wildcard` retorna os 2 notebooks. **Alerta:** são case-sensitive em `keyword` e podem ser caros (evite `*` no início). Para autocomplete de verdade, estude `edge_ngram`, `search_as_you_type` ou `completion`.

### 5.7 Multi Match

```
GET produtos/_search
{ "query": { "multi_match": { "query": "gamer", "fields": ["nome^2", "descricao"] } } }
```

**Resultado:** Notebook Gamer Acer e Headset Gamer HyperX (a palavra aparece no nome, com peso 2 via `^2`, e na descrição). O teclado não aparece porque "gamer" só está em `tags`, que não foi listado. **Cenário:** busca única em título + descrição.

### 5.8 Aggregations

```
GET produtos/_search
{
  "size": 0,
  "aggs": {
    "por_categoria": { "terms": { "field": "categoria" } },
    "preco_medio": { "avg": { "field": "preco" } },
    "faixas_preco": { "range": { "field": "preco", "ranges": [ { "to": 100 }, { "from": 100, "to": 500 }, { "from": 500, "to": 2000 }, { "from": 2000 } ] } }
  }
}
```

**Resultado:** `perifericos` 3; `informatica` 2; `audio` 2; `monitores`, `celulares`, `acessorios` 1 cada. `preco_medio` ≈ 1354,36 (com o preço do produto 1 em 3499,90). Faixas: 2 / 3 / 3 / 2 produtos. **Cenário:** painel de filtros ("facetas") de e-commerce com contagens.

```python
r = es.search(index='produtos', size=0, aggs={'por_categoria': {'terms': {'field': 'categoria'}}})
for b in r['aggregations']['por_categoria']['buckets']:
    print(b['key'], b['doc_count'])
```

### 5.9 Sorting e Pagination

```
GET produtos/_search
{ "query": { "match_all": {} }, "sort": [ { "preco": "asc" } ], "from": 0, "size": 3 }
```

**Resultado:** Cabo HDMI (29,90), Mouse (89,90), Fone JBL (229). `from: 3` traz a página seguinte. Para páginas profundas (o limite padrão de `from + size` é 10.000), use `search_after` com ponto de referência (PIT). Ordenar por `text` exige o sub-campo `keyword` (ex.: `nome.keyword`).

### 5.10 Full-text vs. consultas exatas (fechamento)

```
GET produtos/_search
{ "query": { "match_phrase": { "nome": "notebook gamer" } } }
```

**Resultado:** apenas o Acer (frase com termos adjacentes e na ordem). Reforce: **texto completo** (`match`, `multi_match`, `match_phrase`) pergunta "é relevante?"; **consultas exatas** (`term`, `range`, `exists`, `prefix`, `wildcard`) perguntam "casa ou não?".

**Transição:** "Vamos juntar tudo em um mecanismo de busca funcional."

---

## Módulo 6: Demonstração integrada (15 min · código + terminal)

**Objetivo:** montar um pequeno mecanismo de busca do catálogo, de ponta a ponta.

`catalogo.py` (usa `conexao`-style e o `dados.py` do módulo 4):

```python
import os
from elasticsearch import Elasticsearch, helpers
from dados import PRODUTOS, SETTINGS, MAPPINGS

es = Elasticsearch(os.environ.get('ES_URL', 'http://localhost:9200'),
                   api_key=os.environ['ES_API_KEY'])
INDICE = 'produtos'

def recriar_indice():
    if es.indices.exists(index=INDICE):
        es.indices.delete(index=INDICE)
    es.indices.create(index=INDICE, settings=SETTINGS, mappings=MAPPINGS)

def indexar():
    acoes = ({'_index': INDICE, '_id': p['id'],
              '_source': {k: v for k, v in p.items() if k != 'id'}} for p in PRODUTOS)
    ok, _ = helpers.bulk(es, acoes, refresh=True)
    print(f'{ok} documentos indexados')

def buscar(texto=None, categoria=None, preco_min=None, preco_max=None,
           ordenar=None, tamanho=5, explicar=False):
    must = ([{'multi_match': {'query': texto, 'fields': ['nome^2', 'descricao'],
                              'fuzziness': 'AUTO'}}] if texto else [{'match_all': {}}])
    filtros = [{'range': {'estoque': {'gt': 0}}}]
    if categoria:
        filtros.append({'term': {'categoria': categoria}})
    faixa = {}
    if preco_min is not None:
        faixa['gte'] = preco_min
    if preco_max is not None:
        faixa['lte'] = preco_max
    if faixa:
        filtros.append({'range': {'preco': faixa}})
    params = {
        'index': INDICE, 'size': tamanho, 'explain': explicar,
        'query': {'bool': {'must': must, 'filter': filtros}},
        'aggs': {'por_categoria': {'terms': {'field': 'categoria'}},
                 'preco': {'stats': {'field': 'preco'}}},
    }
    if ordenar == 'preco':
        params['sort'] = [{'preco': 'asc'}]
    r = es.search(**params)
    print(f"\n>>> texto={texto} categoria={categoria} preco=[{preco_min},{preco_max}] ordenar={ordenar}")
    print('total:', r['hits']['total']['value'])
    for h in r['hits']['hits']:
        print(f"  score={h['_score']}  {h['_source']['nome']}  R$ {h['_source']['preco']}")
        if explicar:
            print('  explicação (valor):', h['_explanation']['value'])
    print('  categorias:', {b['key']: b['doc_count'] for b in r['aggregations']['por_categoria']['buckets']})
    st = r['aggregations']['preco']
    print(f"  preço: min={st['min']} max={st['max']} média={st['avg']:.2f}")

if __name__ == '__main__':
    recriar_indice()
    indexar()
    buscar('notebook')
    buscar('notbook')
    buscar(preco_min=200, preco_max=1200, ordenar='preco')
    buscar(categoria='perifericos', preco_min=200, preco_max=500)
    buscar('teclado', explicar=True)
```

Execute: `python catalogo.py`.

**Resultado esperado** (o catálogo tem 10 produtos; produtos sem estoque, como o HyperX, são removidos pelo filtro):

1. `notebook`: Dell e Acer no topo (termo no nome, com peso 2); o Cabo HDMI pode aparecer por citar "notebooks" na descrição, com score bem menor.
2. `notbook` (com erro): devolve o mesmo conjunto graças ao `fuzziness`.
3. Faixa 200 a 1200 ordenada por preço: JBL, Redragon, Webcam, Monitor LG (4 hits; o HyperX saiu por estar sem estoque). Quando há `sort`, o `score` aparece como `None`.
4. Categoria `perifericos` entre 200 e 500: Redragon e Webcam.
5. `teclado` com `explicar=True`: mostra o valor numérico do score; para a árvore completa (BM25 = IDF × frequência normalizada pelo tamanho do campo), rode a mesma query em Dev Tools com `"explain": true`.

**Interpretando o score:** compare os scores de 1: o Notebook Dell e o Acer pontuam alto porque "notebook" é um termo relativamente raro no catálogo, aparece em `nome` (campo curto, com boost 2) e também na descrição. O Cabo HDMI só casa na descrição, um campo mais longo e sem boost. **Atenção:** agregações são calculadas sobre o resultado da query, não sobre o índice inteiro.

**Transição:** "Funciona. Mas o que muda quando os dados e o tráfego crescem?"

---

## Módulo 7: Conceitos intermediários e avançados (7 min · slides)

**Objetivo:** conhecer os próximos tópicos de estudo e os limites da ferramenta.

- **Indexação vs. busca:** na indexação o texto passa pelo analyzer e vira índice invertido; na busca a consulta passa pelo analyzer e é comparada ao índice. Segmentos Lucene são imutáveis: atualizar = marcar o antigo como deletado + indexar o novo.
- **Near Real-Time:** documentos ficam buscáveis após o *refresh* (padrão 1 s), não imediatamente. `GET produtos/_doc/id` é em tempo real; `_search` não.
- **Estratégias de indexação:** use Bulk API; ajuste `refresh_interval` em cargas grandes; defina mappings explícitos (evite explosão de campos do mapping dinâmico); data streams/ILM para dados temporais.
- **Distribuição de shards:** número de shards primários é fixo na criação; evite muitos shards pequenos (*oversharding*). A orientação oficial é manter shards na casa de dezenas de GB. Réplicas dão tolerância a falhas e mais vazão de leitura.
- **Otimização de consultas:** use `filter` para o que não precisa de score; evite `wildcard` com `*` no início, paginação profunda e `script`; limite `_source` com `_source_includes`; mapeie campos de agregação como `keyword`.
- **Relevância:** boosts (`^2`), `function_score`, sinônimos, `rescore`; busca semântica e vetorial (`dense_vector`, `semantic_text`) como evolução moderna.
- **ES|QL:** linguagem de consulta em pipeline, em evolução rápida nas séries 8.x/9.x (consulte a documentação da sua versão).
- **Quando NÃO usar:** como única fonte da verdade; transações ACID; joins complexos entre entidades; dados pequenos em que `LIKE` do banco relacional basta; cargas com muitas atualizações pequenas por documento.

**Transição:** "Para fechar, o que levar daqui."

---

## Módulo 8: Encerramento (3 min · slides)

- **Aprendizados:** documentos JSON + mapping explícito; `text` vs. `keyword`; `match` (relevância) vs. `term` (exato); `bool` com `filter` para combinar; agregações para estatísticas e facetas; Elasticsearch como índice de busca ao lado do banco principal.
- **Aplicações:** busca em e-commerce, blogs e portais, logs de aplicações, autocomplete, recomendação, busca semântica sobre documentos.
- **Projetos para aprofundar:** (1) indexar um blog ou portal de artigos com destaque de trechos (`highlight`); (2) sincronizar um PostgreSQL com o índice (CDC ou job periódico); (3) pipeline de logs com Elastic Agent e Kibana; (4) autocomplete com `search_as_you_type`; (5) busca semântica com `semantic_text`.

---

## Tecnologias e ferramentas

- Docker (e Docker Compose v2), Elasticsearch 9.x e Kibana 9.x (via `start-local`)
- Python 3.9+ e `elasticsearch>=9,<10`
- Navegador (Kibana Dev Tools), `curl`, editor de código
- Opcional: conta no Elastic Cloud

## Pré-requisitos do público

- Noções de programação e JSON; ideia básica de API REST; SQL básico ajuda nas comparações.
- Quem for acompanhar com a mão na massa: Docker instalado, \~4 GB de RAM livres, Python e a pasta com `dados.py`, `conexao.py`, `criar_indice.py` e `catalogo.py` prontos.

## Checklist de preparação do apresentador

1. Ensaiar a instalação do zero e anotar a versão exata exibida em `GET /`.
2. Deixar abas do Dev Tools prontas por módulo e um `catalogo.py` testado.
3. Ter plano B offline: capturas de tela dos resultados e o Docker já com a imagem baixada.
4. Se o ambiente local falhar, usar a Alternativa B (Elastic Cloud) já com o projeto e a API key criados.

## Documentação oficial

A documentação da Elastic está sendo migrada para elastic.co/docs; se algum link abaixo redirecionar, busque o mesmo título no site.

- Referência do Elasticsearch: https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html
- Instalação local (start-local): https://www.elastic.co/guide/en/elasticsearch/reference/current/run-elasticsearch-locally.html e https://github.com/elastic/start-local
- Mapping: https://www.elastic.co/guide/en/elasticsearch/reference/current/mapping.html
- Análise de texto (analyzers): https://www.elastic.co/guide/en/elasticsearch/reference/current/analysis.html
- Query DSL: https://www.elastic.co/guide/en/elasticsearch/reference/current/query-dsl.html
- Agregações: https://www.elastic.co/guide/en/elasticsearch/reference/current/search-aggregations.html
- Bulk API: https://www.elastic.co/guide/en/elasticsearch/reference/current/docs-bulk.html
- Cliente Python: https://www.elastic.co/guide/en/elasticsearch/client/python-api/current/index.html e https://github.com/elastic/elasticsearch-py
- Elastic Cloud: https://www.elastic.co/cloud
