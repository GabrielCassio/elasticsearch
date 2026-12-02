# Roteiro enxuto: Elasticsearch em 25 minutos

Apresentação de 25 minutos (mais 3 de folga) conduzida **somente no Kibana Dev Tools Console**, com um único índice, `produtos`, e 100 documentos. As demonstrações ocupam cerca de 17 dos 28 minutos (≈ 60%).

## Visão geral

| Etapa | Tempo | Formato |
| --- | --: | --- |
| 1. Introdução: o que é e casos de uso | 3 min | Slides |
| 2. Conceitos fundamentais (inclui 1 min de demo) | 4 min | Slides + Console |
| 3. Demo 1: índice e documentos | 4 min | Console |
| 4. Demo 2: consultas e Query DSL | 12 min | Console |
| 5. Encerramento | 2 min | Slides |
| **Total** | **25 min** | + 3 min de folga |

**Antes de começar (1 min, fora da apresentação):**

- Abra o Kibana → **Dev Tools → Console**. Execute `GET /` e confirme a versão (8.x ou 9.x; as queries abaixo existem nas duas séries).
- Execute `DELETE produtos`. Um erro 404 é normal se o índice ainda não existe.
- No Console, **Ctrl/Cmd + Enter** executa a requisição sob o cursor. Deixe cada bloco abaixo colado em ordem, separado por uma linha em branco.
- Se o ambiente for **Elastic Cloud Serverless**, remova o bloco `settings` da criação do índice (shards e réplicas são gerenciados pela plataforma).
- Não executei estas queries em um cluster real. Faça um ensaio completo antes.

* Deixe aberto o arquivo `produtos-bulk-100.ndjson` (100 produtos) para copiar o conteúdo na demo 3.2.

## 1. Introdução (3 min · slides)

- **O que é:** um mecanismo de busca e análise distribuído, baseado no Apache Lucene, acessado por API REST com documentos JSON.
- **Problema que resolve:** buscar texto com relevância ("quais produtos têm a ver com notebook gamer?"), tolerar variações e agregar grandes volumes de dados em milissegundos.
- **Casos de uso:** busca em e-commerce e sites; logs e observabilidade; segurança (SIEM); busca em documentos e, mais recentemente, busca semântica.
- **Posição na arquitetura:** não substitui o banco de dados. É um índice de busca ao lado dele (um banco relacional garante transações; o Elasticsearch garante buscas rápidas e relevantes).
- **Elastic Stack:** Elasticsearch guarda e busca; Kibana visualiza e é onde faremos a demo.

**O que falar:** "Hoje vamos ver como o Elasticsearch guarda dados e, principalmente, como se faz uma pergunta a ele. Tudo ao vivo, só com o Console do Kibana."

## 2. Conceitos fundamentais (4 min · 3 min slides + 1 min Console)

| Conceito | Em uma frase | No nosso exemplo |
| --- | --- | --- |
| Cluster / Node | Conjunto de servidores (nós) que trabalham juntos | Um cluster, um ou mais nós |
| Index | Coleção de documentos parecidos (≈ tabela) | `produtos` |
| Document | Um registro em JSON (≈ linha) | Um produto |
| Field | Uma chave do documento | `nome`, `preco`, `categoria` |
| Mapping | O esquema: o tipo de cada campo | `nome` é `text`; `categoria` é `keyword` |
| Shard / Replica | Fatias do índice, distribuídas pelos nós; réplicas são cópias para tolerar falhas | 1 shard, 0 réplicas (demo) |
| Inverted index + Score | Mapa de termo → documentos, usado para buscar rápido; o score (BM25) ordena por relevância | "gamer" → docs 2 e 6 |

**Ideia central: `text` vs `keyword`.** Campos `text` são **analisados** (quebrados em termos, em minúsculas, sem palavras vazias) e servem para busca de texto completo. Campos `keyword` guardam o valor **exato** e servem para filtros, ordenação e agregações.

**Demo rápida (1 min):** mostre o que o analisador faz com um texto.

```
POST _analyze
{ "analyzer": "portuguese", "text": "Notebooks para Estudantes" }
```

- **Resultado esperado:** uma lista de tokens em minúsculas, sem "para" e com o plural reduzido ("notebooks" vira "notebook").
- **Interpretação:** é esse texto transformado que entra no índice invertido. Por isso buscar "notebook" encontra "Notebooks".

## 3. Demo 1: índice e documentos (4 min · Console)

### 3.1 Criar o índice e o mapping (1,5 min)

**Objetivo:** definir a estrutura antes de guardar dados.

```
PUT produtos
{
  "settings": { "number_of_shards": 1, "number_of_replicas": 0 },
  "mappings": {
    "properties": {
      "nome":      { "type": "text", "analyzer": "portuguese", "fields": { "keyword": { "type": "keyword" } } },
      "descricao": { "type": "text", "analyzer": "portuguese" },
      "categoria": { "type": "keyword" },
      "marca":     { "type": "keyword" },
      "preco":     { "type": "scaled_float", "scaling_factor": 100 },
      "estoque":   { "type": "integer" },
      "tags":      { "type": "keyword" }
    }
  }
}
```

**Parâmetros principais:** `number_of_shards`/`number_of_replicas` (fatias e cópias); `type: text` com `analyzer: portuguese` (busca de texto completo em português); `fields.keyword` (uma segunda versão do mesmo campo, exata, usada para ordenar); `scaled_float` (preço com 2 casas decimais, de forma compacta).

**Resultado esperado:** `{ "acknowledged": true, "shards_acknowledged": true, "index": "produtos" }`.

**O que falar:** "Aqui eu digo ao Elasticsearch como cada campo deve ser tratado. Nome e descrição são texto para buscar; categoria e marca são valores exatos para filtrar."

### 3.2 Inserir documentos (1,5 min)

**Objetivo:** mostrar a inserção de um documento e a carga em lote.

Primeiro, **um** documento (id 1):

```
PUT produtos/_doc/1
{ "nome": "Notebook Dell Inspiron 15", "descricao": "Notebook com processador Intel Core i5, 8 GB de RAM e SSD de 256 GB, ideal para trabalho e estudo.", "categoria": "informatica", "marca": "Dell", "preco": 3499.90, "estoque": 12, "tags": ["notebook", "trabalho", "estudo"] }
```

**Resultado esperado:** `"result": "created"` e `"_version": 1`.

Depois, os **100 produtos** de uma vez com a Bulk API: digite a linha abaixo e, **na linha seguinte**, cole todo o conteúdo do arquivo `produtos-bulk-100.ndjson` (cada produto ocupa duas linhas: a ação e o documento). O id 1 já existe, então será sobrescrito.

```
POST _bulk?refresh=true
```

**Parâmetros principais:** `PUT .../_doc/1` define o id; `_bulk` envia vários documentos numa chamada; `refresh=true` torna os documentos buscáveis imediatamente (só para a demo; o padrão é ≈ 1 segundo).

**Resultado esperado:** na resposta do `_bulk`, `"errors": false` e 100 itens: 99 com `"result": "created"` e o id 1 com `"result": "updated"` (ele já existia: o mesmo id sobrescreve o documento e aumenta o `_version`).

**O que falar:** "Um documento é só um JSON. Não existe tabela nem esquema rígido; o mapping guia a indexação. Para carga em massa usamos o \_bulk."

### 3.3 Conferir (1 min)

```
GET produtos/_doc/1

GET produtos/_count

GET produtos/_search
{ "size": 2, "query": { "match_all": {} } }
```

**Resultado esperado:** o primeiro devolve `found: true` e o `_source` do produto (agora com `_version` 2, por causa do bulk); o segundo, `"count": 100`; o terceiro, `hits.total.value: 100` com apenas 2 documentos listados (`size: 2`), cada um com `_score: 1.0`.

**Interpretação:** `_source` é o JSON original; `hits.total` é o total que casou, independente de `size`; `match_all` casa tudo, por isso o score é igual para todos.

## 4. Demo 2: consultas e Query DSL (12 min · Console)

Todas as buscas usam `GET produtos/_search` com o corpo `{ "query": { ... } }`. Cada hit traz `_score` (relevância) e `_source` (o documento).

### 4.1 `match`: busca de texto completo (2 min)

**Objetivo:** encontrar documentos pelas palavras, com análise de texto e relevância.

```
GET produtos/_search
{ "query": { "match": { "nome": "notebook gamer" } } }
```

**Explicação:** o texto "notebook gamer" passa pelo mesmo analisador do campo e vira dois termos; por padrão basta casar **um deles** (operador OR).

**Resultado esperado:** `hits.total.value` = 17. No topo ficam os três **Notebook Gamer** (Acer Nitro 5, Lenovo LOQ e Asus TUF F15), que têm os dois termos no nome. Depois vêm os que casam com um termo só: os outros notebooks, headsets e mouses gamer e até o suporte e a mochila para notebook. Como o `size` padrão é 10, aparecem apenas os 10 primeiros.

**Variação (30 s):** exigir os dois termos.

```
GET produtos/_search
{ "query": { "match": { "nome": { "query": "notebook gamer", "operator": "and" } } } }
```

**Resultado:** 3 hits, exatamente os três Notebook Gamer. **Cenário real:** a caixa de busca de um site.

**O que falar:** "O match é como o Google: ele entende palavras, e quem casa mais e melhor fica no topo."

### 4.2 `term` vs. `match` (2,5 min)

**Objetivo:** entender a diferença entre busca de texto e busca exata.

```
GET produtos/_search
{ "query": { "term": { "categoria": "perifericos" } } }

GET produtos/_search
{ "query": { "term": { "nome": "Notebook" } } }

GET produtos/_search
{ "query": { "term": { "nome": "notebook" } } }
```

**Resultados esperados:**

- Query 1: **18 hits** (todos os periféricos), todos com o mesmo score. O valor é exato e não existe "mais relevante".
- Query 2: **0 hits.** O `term` não analisa a entrada; ele procura literalmente "Notebook", mas o índice só guarda "notebook" em minúsculas.
- Query 3: **10 hits**: os 8 notebooks e também o suporte e a mochila para notebook, porque "notebook" é um termo do nome deles.

|  | `match` | `term` |
| --- | --- | --- |
| Analisa o texto buscado? | Sim | Não |
| Campo ideal | `text` | `keyword`, números, datas |
| Pergunta | "Fala sobre isso?" | "É exatamente isso?" |
| Uso típico | Caixa de busca | Filtros (categoria, status, marca) |

**O que falar:** "Regra prática: texto livre digitado por pessoas, `match`. Valores exatos como categoria, marca ou status, `term`."

### 4.3 `bool`: combinando condições (2,5 min)

**Objetivo:** montar uma busca real com relevância e regras obrigatórias.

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

**Explicação das cláusulas:**

- `must`: precisa casar e **conta para o score**.
- `filter`: precisa casar, mas **não afeta o score** (e é mais rápido e cacheável).
- `must_not`: não pode casar.
- `should`: opcional; quem casar sobe no ranking.

**Resultado esperado:** 2 hits: o **Notebook Dell Inspiron 15** (R$ 3.499,90) e o **Notebook Asus Vivobook 15** (R$ 3.199,00). O Dell deve vir primeiro, pois o `should` com a tag "estudo" aumenta o score dele. Ficam de fora: Lenovo IdeaPad, Samsung Book e HP (abaixo de R$ 3.000); Acer, Lenovo LOQ, Asus TUF e MacBook (acima de R$ 5.000); e acessórios que citam "notebook" na descrição (cabo HDMI, hub, adaptador e mochila), por não serem da categoria `informatica`.

**Cenário real:** busca de e-commerce com categoria, faixa de preço e disponibilidade.

**O que falar:** "O bool é o coração das buscas reais: o que **precisa** casar, o que **filtra**, o que **exclui** e o que só **melhora** o ranking."

### 4.4 Filtros, intervalo e ordenação (2 min)

**Objetivo:** listar os monitores disponíveis de R$ 800 a R$ 2.500, do mais barato ao mais caro.

```
GET produtos/_search
{
  "query": {
    "bool": {
      "filter": [
        { "term":  { "categoria": "monitores" } },
        { "range": { "preco":   { "gte": 800, "lte": 2500 } } },
        { "range": { "estoque": { "gt": 0 } } }
      ]
    }
  },
  "sort": [ { "preco": "asc" }, { "nome.keyword": "asc" } ],
  "size": 5
}
```

**Explicação:** `term` restringe à categoria; `range` aceita `gt`, `gte`, `lt`, `lte`; `sort` ordena por campo, e o segundo critério (`nome.keyword`) desempata preços iguais; quando há `sort`, o `_score` deixa de definir a ordem; `size` limita a quantidade e `from` permite paginar.

**Resultado esperado:** `hits.total.value` = 10, mostrando os 5 primeiros em ordem crescente: Monitor BenQ GW2480 (R$ 839), AOC Hero 24G2 (R$ 899), Samsung Odyssey G3 24 (R$ 899), Dell P2422H (R$ 999) e AOC 27G2 (R$ 1.149). O Gigabyte G24F (R$ 949) não aparece por estar **sem estoque**, e o Acer Nitro VG240Y (R$ 799) fica abaixo do piso. Para ver os demais, use `"from": 5`.

**Cenário real:** o filtro de uma loja ("Monitores de R$ 800 a R$ 2.500, menor preço primeiro").

### 4.5 Agregação simples (1,5 min · opcional)

**Objetivo:** gerar estatísticas sobre os dados, sem listar documentos.

```
GET produtos/_search
{
  "size": 0,
  "aggs": {
    "por_categoria": { "terms": { "field": "categoria" } },
    "preco_medio":   { "avg":   { "field": "preco" } }
  }
}
```

**Explicação:** `size: 0` evita listar documentos; `terms` conta documentos por valor; `avg` calcula a média.

**Resultado esperado:** `perifericos` 18; `audio` 17 e `informatica` 17; `acessorios`, `celulares` e `monitores` 16 cada; `preco_medio` ≈ 1287,16.

**Cenário real:** o painel de filtros lateral de uma loja ("Periféricos (3)", "Áudio (2)").

**Transição para o encerramento:** "Vimos guardar, buscar, filtrar, ordenar e contar. Falta só juntar tudo numa visão de uso real."

## 5. Encerramento (2 min · slides)

- **Aprendizados:** (1) documentos JSON em índices com mapping; (2) `text` para buscar, `keyword` para filtrar; (3) `match` busca por relevância, `term` busca valor exato; (4) `bool` combina tudo; (5) agregações geram estatísticas.
- **Aplicações:** busca em lojas e portais, busca em logs, autocomplete, painéis de métricas.
- **Para continuar:** indexar dados de um projeto seu; testar `multi_match` (várias colunas), `match_phrase` (frase exata) e `highlight`; conhecer o Kibana Discover e os dashboards.
- **Lembrete final:** Elasticsearch costuma ficar ao lado do banco de dados principal, não no lugar dele.

## Se o tempo apertar

Corte nesta ordem: (1) 4.5 agregação; (2) a variação `operator: and` do 4.1; (3) a demo `_analyze` (basta explicar no slide); (4) a consulta 2 do 4.2, mantendo as outras duas.

## Documentação oficial

A documentação da Elastic está migrando para elastic.co/docs; se um link redirecionar, busque o mesmo título.

- Referência do Elasticsearch: https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html
- Query DSL: https://www.elastic.co/guide/en/elasticsearch/reference/current/query-dsl.html
- Mapping: https://www.elastic.co/guide/en/elasticsearch/reference/current/mapping.html
- Bulk API: https://www.elastic.co/guide/en/elasticsearch/reference/current/docs-bulk.html
- Agregações: https://www.elastic.co/guide/en/elasticsearch/reference/current/search-aggregations.html
