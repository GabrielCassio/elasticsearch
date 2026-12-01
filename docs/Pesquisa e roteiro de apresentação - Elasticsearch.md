# **Pesquisa e roteiro de apresentação \- Elasticsearch**

*Data de apresentação: 02/12*  
Link de acesso para o slide – [Banco de Dados: elasticsearch \- 2026.2](https://canva.link/rti64mnd4jekqzc) 

## **Pesquisa**

↪ add links de sites, vídeo aulas, documentação, etc.

* Apresentação \- [Elasticsearch: The Official Distributed Search & Analytics Engine \| Elastic](https://www.elastic.co/elasticsearch)   
* Recomendações gerais \- [General recommendations \| Elastic Docs](https://www.elastic.co/docs/deploy-manage/production-guidance/general-recommendations)   
* O que é \- [O que é o Elasticsearch? \| IBM](https://www.ibm.com/br-pt/think/topics/elasticsearch)   
* Índice e como funciona \- [O que é um índice do Elasticsearch? \| Elastic Blog](https://www.elastic.co/pt/blog/what-is-an-elasticsearch-index)   
* Link aqui

## **Roteiro**

**1\. Fundamentação teórica**  
*Recomendado: 1 slide – No máximo 2 slides*

* **O que é o Elasticsearch?**

O Elasticsearch é um mecanismo de busca e análise distribuído e de código aberto baseado na biblioteca *Apache Lucene\**. Lançado inicialmente em 2010 pela Elastic, o Elasticsearch foi desenvolvido como uma solução distribuída em Java **para levar a funcionalidade de busca em texto completo a documentos JSON sem esquema em vários tipos de banco de dados.**

*Apache Lucene* – é uma biblioteca de mecanismos de busca de código aberto sem custo escrita inteiramente em Java. O Lucene é principalmente reconhecido por sua implementação de motores de busca. **Vários projetos existem para expandir seus recursos, incluindo o Elasticsearch.**

* **Para que ele foi desenvolvido?**

O elasticsearch foi **desenvolvido para velocidade, escala e aplicações de IA.** Na forma de uma plataforma de recuperação, ele armazena dados estruturados, não estruturados e vetoriais em tempo real, fornecendo busca híbrida e vetorial rápida, melhorando a observabilidade e a análise de segurança, além de permitir aplicações orientadas por IA com alto desempenho, precisão e relevância.

Contudo, recursos de busca rápida são apenas um dos diversos recursos que a ferramenta oferece:

- *Escalabilidade horizontal:* O Elasticsearch facilita a adição de mais capacidade e confiabilidade aos seus nós e clusters. O Elasticsearch **dimensiona junto com sua empresa e oferece suporte à replicação entre clusters (CCR) por índice**. Isso dá à sua organização a capacidade de aproveitar todos os recursos do Elasticsearch, ao mesmo tempo em que reduz latências para os usuários e garante alta disponibilidade de serviços;  
- *Compatibilidade com várias linguagens de programação:* Como solução de código aberto, o Elasticsearch é **extremamente adaptável e acessível para desenvolvedores** e suporta várias linguagens de programação, incluindo Java, Python, .NET, PHP, Plus e outras;  
- *Preenchimento automático:* Outro recurso importante do Elasticsearch é sua funcionalidade de **autocompletar**. Seu design amigável torna fácil para os usuários aprimorar suas buscas e encontrar resultados relevantes à medida que digitam suas consultas;  
- *Compatibilidade com plug-ins e integrações:* Uma das características definidoras do Elasticsearch é sua compatibilidade com uma variedade de plug-ins e integrações. Isso inclui extensões de API, ferramentas de alerta, plug-ins de segurança, integrações de recuperação de dados e mais. A funcionalidade de fácil extensão do Elasticsearch **o torna adaptável a todas as necessidades da sua empresa sem sacrificar seus recursos principais**.

* **Por que precisamos de bancos otimizados para busca?**

Precisamos de bancos otimizados para busca porque **bancos de dados tradicionais (como PostgreSQL ou MySQL) são projetados para transações exatas e integridade, tornando-se extremamente lentos e rígidos quando precisam encontrar palavras soltas em grandes volumes de texto.**

Enquanto um banco relacional lê linha por linha para achar um termo (o que trava o sistema conforme os dados crescem), motores como o Elasticsearch usam uma estrutura chamada Índice Invertido — funcionando exatamente como o índice remissivo no final de um livro, que aponta direto para as páginas onde cada palavra aparece.

**2\. Como funciona a sua estrutura?**

**O que é um índice do elasticsearch?** Um índice do Elasticsearch é um espaço de nome lógico que contém uma coleção de documentos, onde cada documento é uma coleção de campos — que, por sua vez, são pares de chave-valor que contém seus dados.

* **Como um índice do Elasticsearch é diferente de um banco de dados relacional?**  
  Os índices do Elasticsearch não são os mesmos que você encontraria em um banco de dados relacional. Pense em um cluster do Elasticsearch como um banco de dados que pode conter muitos índices que você pode considerar como uma tabela e onde, dentro de cada índice, você tem muitos documentos. 


  RDBMS ➝ bancos de dados ➝ tabelas ➝ colunas/linhas

  Elasticsearch ➝ clusters ➝ índices ➝ shards ➝ documentos com pares de chave-valor


  Embora o Elasticsearch armazene documentos JSON, o que você insere no índice é incrivelmente flexível. É um processo rápido para começar a funcionar usando a infinidade de integrações e Beats disponíveis. Ou você pode ir um pouco além e definir seus próprios processos ETL usando Ingest Pipelines ou Logstash®, com a ajuda dos inúmeros processadores e plugins deles

↪ Como já vimos, além da consulta básica, o Elasticsearch oferece recursos avançados de busca, como correspondência difusa, stemização, pontuação de relevância, realce e tokenização, que divide o texto em partes menores, chamadas de tokens. Na maioria dos casos, esses tokens são palavras individuais, mas existem muitos tokenizers diferentes disponíveis.

* **Por que os dados desnormalizados são essenciais para uma recuperação de dados mais rápida?**  
  Em bancos de dados relacionais, a normalização é frequentemente aplicada para eliminar a redundância de dados e garantir a consistência dos dados. Por exemplo, você pode ter tabelas separadas para clientes, produtos e pedidos. 

  No Elasticsearch, a desnormalização é uma prática comum. Em vez de dividir os dados em várias tabelas, você armazena todas as informações relevantes em um único documento JSON. Um documento de pedido conteria as informações do cliente e do produto, em vez de conter chaves estrangeiras referindo-se a índices separados de produtos e clientes. Isso permite uma recuperação de dados mais rápida e eficiente no Elasticsearch durante as operações de busca. Como regra geral, o armazenamento pode ser mais barato do que os custos de computação para a junção de dados.

**3\. Mão na massa**

Proposta 1: Primeiros passos com Elasticsearch  
Proposta 2: apresentar um problema real, mostrar como o Elasticsearch resolve esse problema e, em  seguida, construir/ou levar uma pequena aplicação e em seguida executar consultas para demonstrar seu funcionamento  
Proposta 3: apresentar um problema com IA – sites que podem ajudar: 

- Busca com IA e RAG – [Soluções de plataforma RAG para busca empresarial \| Elastic](https://www.elastic.co/pt/elasticsearch/rag)  
- Análise em tempo real, anomalias e logs: Modela dados continuamente para detectar anomalias, acelerar análises de causa raiz e estruturar ou enriquecer logs com IA agêntica. [Streams — gerenciamento e processamento de logs com IA \| Elastic](https://www.elastic.co/pt/elasticsearch/streams) 