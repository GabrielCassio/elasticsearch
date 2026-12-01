/*Base case*/
GET /

/**/
POST _analyze
{
  "analyzer": "portuguese",
  "text": "Notebook Gamer Acer Nitro 5"
}


/*Product CRUD*/
DELETE produtos

GET produtos

PUT produtos
{
  "settings": {
    "number_of_shards": 1,
    "number_of_replicas": 1
  }, 
  "mappings": {
    "properties": {
      "nome":      { 
        "type": "text",
        "analyzer": "portuguese",
        "fields": {
          "keyword": { "type": "keyword"}
        }
      },
      "descricao": { 
        "type": "text",
        "analyzer": "portuguese"
      },
      "categoria": { "type": "keyword" },
      "marca":     { "type": "keyword" },
      "preco":     { 
        "type": "scaled_float",
        "scaling_factor": 100
      },
      "estoque":   { "type": "integer" },
      "tags":      { "type": "keyword" }
    }
  }
}

/* Buscas Gerais [text]*/
GET produtos/_doc/1

GET produtos/_count

GET produtos/_search
{ "size": 2, "query": { "match_all": {} } }

GET produtos/_search
{ 
  "query": {
    "match": {
      "nome": "notebook gamer"
    }
  }
}

GET produtos/_search
{
  "query": {
    "match": {
      "nome": {
        "query": "notebook gamer",
        "operator": "and"
      }
    }
  }
}

/* Buscas Exatas [Keyword]*/
GET produtos/_search
{ "query": { "term": { "categoria": "perifericos" } } }

GET produtos/_search
{ "query": { "term": { "nome": "Notebook" } } }

GET produtos/_search
{ "query": { "term": { "nome": "notebook" } } }


/* Buscas condicionais com bool */
GET produtos/_search
{
  "query": {
    "bool": {
      "must": [
        {"match": { "descricao": "notebook"} }
      ],
      "filter": [
          { "term": { "categoria": "informatica"} },
          { "range": { "preco": { "gte": 3000, "lte": 5000 } } }
      ],
      "must_not": [
        { "term": { "estoque": 0 } } 
      ],
      "should": [
        { "term": { "tags" : "estudo" } }
      ]
    }
  }
}


/* Filtros, Intervalo e Sorting */
GET produtos/_search
{
  "query": {
    "bool": {
      "filter": [
        { "term" : { "categoria": "monitores" } },
        { "range" : { "preco": { "gte": 800, "lte": 2500} } },
        { "range" : { "estoque": { "gte": 0 } } }
      ]
    }
  },
  "sort": [
    { "preco": "asc" },
    { "nome.keyword": "asc" }
  ],
  "size": 5
}

/* Agregação */
GET produtos/_search
{
  "size": 0,
  "aggs": {
    "por_categoria": { "terms": { "field": "categoria" } },
    "preco_medio": { "avg": { "field": "preco" } } 
  }
}

/**/
PUT produtos/_doc/1
{ "nome": "Notebook Dell Inspiron 15", "descricao": "Notebook com processador Intel Core i5, 8 GB de RAM e SSD de 256 GB, ideal para trabalho e estudo.", "categoria": "informatica", "marca": "Dell", "preco": 3499.90, "estoque": 12, "tags": ["notebook", "trabalho", "estudo"] }


POST _bulk?refresh=true
{"index": {"_index": "produtos", "_id": "1"}}
{"nome": "Notebook Dell Inspiron 15", "descricao": "Notebook com processador Intel Core i5, 8 GB de RAM e SSD de 256 GB, ideal para trabalho e estudo.", "categoria": "informatica", "marca": "Dell", "preco": 3499.9, "estoque": 12, "tags": ["notebook", "trabalho", "estudo"]}
{"index": {"_index": "produtos", "_id": "2"}}
{"nome": "Notebook Gamer Acer Nitro 5", "descricao": "Notebook gamer com placa de vídeo dedicada, tela de 144 Hz e 16 GB de RAM.", "categoria": "informatica", "marca": "Acer", "preco": 5299.0, "estoque": 5, "tags": ["notebook", "gamer"]}
{"index": {"_index": "produtos", "_id": "3"}}
{"nome": "Mouse Sem Fio Logitech M280", "descricao": "Mouse sem fio compacto com receptor USB e bateria de longa duração.", "categoria": "perifericos", "marca": "Logitech", "preco": 89.9, "estoque": 150, "tags": ["mouse", "sem fio"]}
{"index": {"_index": "produtos", "_id": "4"}}
{"nome": "Teclado Mecânico Redragon Kumara", "descricao": "Teclado mecânico com iluminação RGB e switches vermelhos, voltado para jogos.", "categoria": "perifericos", "marca": "Redragon", "preco": 249.9, "estoque": 40, "tags": ["teclado", "mecanico", "gamer"]}
{"index": {"_index": "produtos", "_id": "5"}}
{"nome": "Monitor LG UltraWide 29 Polegadas", "descricao": "Monitor ultrawide de 29 polegadas, resolução Full HD, ideal para produtividade e edição.", "categoria": "monitores", "marca": "LG", "preco": 1199.0, "estoque": 8, "tags": ["monitor", "ultrawide"]}
{"index": {"_index": "produtos", "_id": "6"}}
{"nome": "Headset Gamer HyperX Cloud II", "descricao": "Headset gamer com som surround virtual e microfone removível.", "categoria": "audio", "marca": "HyperX", "preco": 599.0, "estoque": 0, "tags": ["headset", "gamer"]}
{"index": {"_index": "produtos", "_id": "7"}}
{"nome": "Fone de Ouvido Bluetooth JBL Tune 510BT", "descricao": "Fone de ouvido Bluetooth dobrável com graves potentes e até 40 horas de bateria.", "categoria": "audio", "marca": "JBL", "preco": 229.0, "estoque": 60, "tags": ["fone", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "8"}}
{"nome": "Webcam Full HD Logitech C920", "descricao": "Webcam Full HD 1080p com microfone embutido para videochamadas.", "categoria": "perifericos", "marca": "Logitech", "preco": 449.0, "estoque": 25, "tags": ["webcam", "trabalho"]}
{"index": {"_index": "produtos", "_id": "9"}}
{"nome": "Smartphone Samsung Galaxy A55", "descricao": "Smartphone com tela AMOLED de 6,6 polegadas, 128 GB de armazenamento e câmera tripla.", "categoria": "celulares", "marca": "Samsung", "preco": 1899.0, "estoque": 30, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "10"}}
{"nome": "Cabo HDMI 2 Metros", "descricao": "Cabo HDMI de 2 metros para conectar monitores, TVs e notebooks.", "categoria": "acessorios", "preco": 29.9, "estoque": 300, "tags": ["cabo", "hdmi"]}
{"index": {"_index": "produtos", "_id": "11"}}
{"nome": "Notebook Lenovo IdeaPad 3", "descricao": "Notebook com processador AMD Ryzen 5, 8 GB de RAM e SSD de 512 GB para uso diário e estudo.", "categoria": "informatica", "marca": "Lenovo", "preco": 2799.0, "estoque": 18, "tags": ["notebook", "estudo"]}
{"index": {"_index": "produtos", "_id": "12"}}
{"nome": "Notebook Asus Vivobook 15", "descricao": "Notebook fino com tela Full HD de 15,6 polegadas, Intel Core i5 e 16 GB de RAM.", "categoria": "informatica", "marca": "Asus", "preco": 3199.0, "estoque": 14, "tags": ["notebook", "trabalho"]}
{"index": {"_index": "produtos", "_id": "13"}}
{"nome": "Notebook Samsung Galaxy Book", "descricao": "Notebook leve com processador Intel Core i3, 8 GB de RAM e bateria de longa duração.", "categoria": "informatica", "marca": "Samsung", "preco": 2999.0, "estoque": 9, "tags": ["notebook", "portatil"]}
{"index": {"_index": "produtos", "_id": "14"}}
{"nome": "Notebook HP 250 G9", "descricao": "Notebook corporativo com Intel Core i5, 8 GB de RAM e SSD de 256 GB.", "categoria": "informatica", "marca": "HP", "preco": 2599.0, "estoque": 22, "tags": ["notebook", "trabalho"]}
{"index": {"_index": "produtos", "_id": "15"}}
{"nome": "Notebook Gamer Lenovo LOQ", "descricao": "Notebook gamer com placa de vídeo dedicada, tela de 144 Hz e SSD de 512 GB.", "categoria": "informatica", "marca": "Lenovo", "preco": 5499.0, "estoque": 7, "tags": ["notebook", "gamer"]}
{"index": {"_index": "produtos", "_id": "16"}}
{"nome": "Notebook Gamer Asus TUF F15", "descricao": "Notebook gamer resistente com processador Intel Core i7 e 16 GB de RAM.", "categoria": "informatica", "marca": "Asus", "preco": 6299.0, "estoque": 4, "tags": ["notebook", "gamer"]}
{"index": {"_index": "produtos", "_id": "17"}}
{"nome": "MacBook Air M2", "descricao": "Notebook ultrafino da Apple com chip M2, 8 GB de memória e tela Liquid Retina.", "categoria": "informatica", "marca": "Apple", "preco": 8999.0, "estoque": 6, "tags": ["notebook", "apple"]}
{"index": {"_index": "produtos", "_id": "18"}}
{"nome": "Desktop Dell OptiPlex Micro", "descricao": "Computador compacto para escritório com Intel Core i5, 8 GB de RAM e SSD de 256 GB.", "categoria": "informatica", "marca": "Dell", "preco": 3899.0, "estoque": 10, "tags": ["desktop", "trabalho"]}
{"index": {"_index": "produtos", "_id": "19"}}
{"nome": "Mini PC Intel NUC", "descricao": "Mini computador silencioso com processador Intel Core i3 e SSD de 256 GB.", "categoria": "informatica", "marca": "Intel", "preco": 2399.0, "estoque": 0, "tags": ["mini pc", "desktop"]}
{"index": {"_index": "produtos", "_id": "20"}}
{"nome": "Tablet Samsung Galaxy Tab A9", "descricao": "Tablet com tela de 8,7 polegadas, 64 GB de armazenamento e Wi-Fi.", "categoria": "informatica", "marca": "Samsung", "preco": 1099.0, "estoque": 35, "tags": ["tablet", "android"]}
{"index": {"_index": "produtos", "_id": "21"}}
{"nome": "SSD Kingston NV2 500 GB", "descricao": "SSD NVMe de 500 GB para acelerar a inicialização e os programas do computador.", "categoria": "informatica", "marca": "Kingston", "preco": 289.0, "estoque": 80, "tags": ["ssd", "armazenamento"]}
{"index": {"_index": "produtos", "_id": "22"}}
{"nome": "SSD Samsung 970 Evo Plus 1 TB", "descricao": "SSD NVMe de 1 TB com alta velocidade de leitura e gravação.", "categoria": "informatica", "marca": "Samsung", "preco": 649.0, "estoque": 28, "tags": ["ssd", "armazenamento"]}
{"index": {"_index": "produtos", "_id": "23"}}
{"nome": "Memória RAM Kingston Fury 16 GB DDR4", "descricao": "Módulo de memória DDR4 de 16 GB 3200 MHz para desktop.", "categoria": "informatica", "marca": "Kingston", "preco": 259.0, "estoque": 55, "tags": ["memoria", "ram"]}
{"index": {"_index": "produtos", "_id": "24"}}
{"nome": "HD Externo Seagate 2 TB", "descricao": "HD portátil de 2 TB com conexão USB 3.0 para backup de arquivos.", "categoria": "informatica", "marca": "Seagate", "preco": 429.0, "estoque": 42, "tags": ["hd", "backup"]}
{"index": {"_index": "produtos", "_id": "25"}}
{"nome": "Roteador TP-Link Archer C6", "descricao": "Roteador Wi-Fi dual band AC1200 com quatro antenas e 4 portas Gigabit.", "categoria": "informatica", "marca": "TP-Link", "preco": 279.0, "estoque": 64, "tags": ["roteador", "wifi"]}
{"index": {"_index": "produtos", "_id": "26"}}
{"nome": "Mouse Gamer Logitech G203", "descricao": "Mouse gamer com iluminação RGB, sensor de 8.000 DPI e seis botões programáveis.", "categoria": "perifericos", "marca": "Logitech", "preco": 139.0, "estoque": 70, "tags": ["mouse", "gamer"]}
{"index": {"_index": "produtos", "_id": "27"}}
{"nome": "Mouse Razer DeathAdder Essential", "descricao": "Mouse gamer ergonômico com sensor óptico de 6.400 DPI.", "categoria": "perifericos", "marca": "Razer", "preco": 159.0, "estoque": 33, "tags": ["mouse", "gamer"]}
{"index": {"_index": "produtos", "_id": "28"}}
{"nome": "Mouse Ergonômico Logitech MX Vertical", "descricao": "Mouse vertical sem fio que reduz o esforço do pulso, com bateria recarregável.", "categoria": "perifericos", "marca": "Logitech", "preco": 549.0, "estoque": 12, "tags": ["mouse", "ergonomico"]}
{"index": {"_index": "produtos", "_id": "29"}}
{"nome": "Mouse Pad Gamer Redragon Kunlun", "descricao": "Mouse pad grande com base antiderrapante, ideal para jogos e trabalho.", "categoria": "perifericos", "marca": "Redragon", "preco": 79.9, "estoque": 120, "tags": ["mousepad", "gamer"]}
{"index": {"_index": "produtos", "_id": "30"}}
{"nome": "Teclado Logitech K380 Bluetooth", "descricao": "Teclado compacto sem fio que conecta em até três dispositivos.", "categoria": "perifericos", "marca": "Logitech", "preco": 269.0, "estoque": 45, "tags": ["teclado", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "31"}}
{"nome": "Teclado Logitech MX Keys", "descricao": "Teclado sem fio com teclas iluminadas e digitação confortável para trabalho.", "categoria": "perifericos", "marca": "Logitech", "preco": 799.0, "estoque": 15, "tags": ["teclado", "trabalho"]}
{"index": {"_index": "produtos", "_id": "32"}}
{"nome": "Teclado Mecânico HyperX Alloy Origins", "descricao": "Teclado mecânico gamer com estrutura em alumínio e iluminação RGB.", "categoria": "perifericos", "marca": "HyperX", "preco": 699.0, "estoque": 11, "tags": ["teclado", "mecanico", "gamer"]}
{"index": {"_index": "produtos", "_id": "33"}}
{"nome": "Teclado Mecânico Redragon Fizz 60%", "descricao": "Teclado mecânico compacto de 61 teclas, sem fio, voltado para jogos.", "categoria": "perifericos", "marca": "Redragon", "preco": 329.0, "estoque": 26, "tags": ["teclado", "mecanico", "compacto"]}
{"index": {"_index": "produtos", "_id": "34"}}
{"nome": "Webcam Logitech C270", "descricao": "Webcam HD 720p com microfone embutido para reuniões e aulas on-line.", "categoria": "perifericos", "marca": "Logitech", "preco": 199.0, "estoque": 58, "tags": ["webcam", "reuniao"]}
{"index": {"_index": "produtos", "_id": "35"}}
{"nome": "Webcam Razer Kiyo", "descricao": "Webcam Full HD com anel de luz integrado para transmissões ao vivo.", "categoria": "perifericos", "marca": "Razer", "preco": 649.0, "estoque": 0, "tags": ["webcam", "streaming"]}
{"index": {"_index": "produtos", "_id": "36"}}
{"nome": "Microfone HyperX SoloCast", "descricao": "Microfone condensador USB para podcasts, streaming e chamadas.", "categoria": "perifericos", "marca": "HyperX", "preco": 379.0, "estoque": 20, "tags": ["microfone", "streaming"]}
{"index": {"_index": "produtos", "_id": "37"}}
{"nome": "Microfone Fifine T669", "descricao": "Microfone USB com tripé, ideal para gravação de voz e reuniões.", "categoria": "perifericos", "marca": "Fifine", "preco": 229.0, "estoque": 37, "tags": ["microfone", "gravacao"]}
{"index": {"_index": "produtos", "_id": "38"}}
{"nome": "Impressora HP Deskjet 2774", "descricao": "Impressora multifuncional com Wi-Fi para impressão, cópia e digitalização.", "categoria": "perifericos", "marca": "HP", "preco": 489.0, "estoque": 19, "tags": ["impressora", "escritorio"]}
{"index": {"_index": "produtos", "_id": "39"}}
{"nome": "Impressora Epson EcoTank L3250", "descricao": "Impressora com tanque de tinta de alto rendimento e conexão Wi-Fi.", "categoria": "perifericos", "marca": "Epson", "preco": 1099.0, "estoque": 13, "tags": ["impressora", "tanque de tinta"]}
{"index": {"_index": "produtos", "_id": "40"}}
{"nome": "Controle Xbox sem Fio", "descricao": "Controle sem fio compatível com Xbox, PC e dispositivos Android.", "categoria": "perifericos", "marca": "Microsoft", "preco": 449.0, "estoque": 31, "tags": ["controle", "gamer"]}
{"index": {"_index": "produtos", "_id": "41"}}
{"nome": "Monitor LG 24MP400 24 Polegadas", "descricao": "Monitor Full HD de 24 polegadas com painel IPS e bordas finas.", "categoria": "monitores", "marca": "LG", "preco": 649.0, "estoque": 41, "tags": ["monitor", "ips"]}
{"index": {"_index": "produtos", "_id": "42"}}
{"nome": "Monitor Samsung Odyssey G3 24", "descricao": "Monitor gamer de 24 polegadas com taxa de atualização de 144 Hz.", "categoria": "monitores", "marca": "Samsung", "preco": 899.0, "estoque": 23, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "43"}}
{"nome": "Monitor Dell P2422H 24 Polegadas", "descricao": "Monitor profissional Full HD com painel IPS e ajuste de altura.", "categoria": "monitores", "marca": "Dell", "preco": 999.0, "estoque": 16, "tags": ["monitor", "trabalho"]}
{"index": {"_index": "produtos", "_id": "44"}}
{"nome": "Monitor AOC 27G2 27 Polegadas", "descricao": "Monitor gamer de 27 polegadas com painel IPS e 144 Hz.", "categoria": "monitores", "marca": "AOC", "preco": 1149.0, "estoque": 18, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "45"}}
{"nome": "Monitor LG UltraGear 27GP850", "descricao": "Monitor gamer QHD de 27 polegadas com 165 Hz e tempo de resposta de 1 ms.", "categoria": "monitores", "marca": "LG", "preco": 2299.0, "estoque": 6, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "46"}}
{"nome": "Monitor Samsung ViewFinity S6 27", "descricao": "Monitor QHD de 27 polegadas para produtividade, com painel IPS.", "categoria": "monitores", "marca": "Samsung", "preco": 1599.0, "estoque": 10, "tags": ["monitor", "qhd"]}
{"index": {"_index": "produtos", "_id": "47"}}
{"nome": "Monitor Dell UltraSharp U2723QE", "descricao": "Monitor 4K de 27 polegadas com hub USB-C para trabalho e design.", "categoria": "monitores", "marca": "Dell", "preco": 4299.0, "estoque": 3, "tags": ["monitor", "4k"]}
{"index": {"_index": "produtos", "_id": "48"}}
{"nome": "Monitor Acer Nitro VG240Y", "descricao": "Monitor gamer de 24 polegadas com painel IPS e tecnologia FreeSync.", "categoria": "monitores", "marca": "Acer", "preco": 799.0, "estoque": 27, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "49"}}
{"nome": "Monitor Gigabyte G24F", "descricao": "Monitor gamer de 24 polegadas com 165 Hz e boa reprodução de cores.", "categoria": "monitores", "marca": "Gigabyte", "preco": 949.0, "estoque": 0, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "50"}}
{"nome": "Monitor Philips 241V8", "descricao": "Monitor de 24 polegadas Full HD com entrada HDMI e VGA, para escritório.", "categoria": "monitores", "marca": "Philips", "preco": 589.0, "estoque": 52, "tags": ["monitor", "escritorio"]}
{"index": {"_index": "produtos", "_id": "51"}}
{"nome": "Monitor BenQ GW2480", "descricao": "Monitor de 24 polegadas que reduz o cansaço visual em longos períodos.", "categoria": "monitores", "marca": "BenQ", "preco": 839.0, "estoque": 14, "tags": ["monitor", "conforto visual"]}
{"index": {"_index": "produtos", "_id": "52"}}
{"nome": "Monitor Asus ProArt PA278", "descricao": "Monitor profissional de 27 polegadas com cores calibradas para edição de imagem.", "categoria": "monitores", "marca": "Asus", "preco": 2899.0, "estoque": 5, "tags": ["monitor", "design"]}
{"index": {"_index": "produtos", "_id": "53"}}
{"nome": "Monitor LG UltraWide 34 Polegadas", "descricao": "Monitor curvo ultrawide de 34 polegadas, ideal para multitarefa e edição.", "categoria": "monitores", "marca": "LG", "preco": 2399.0, "estoque": 7, "tags": ["monitor", "ultrawide"]}
{"index": {"_index": "produtos", "_id": "54"}}
{"nome": "Monitor MSI Optix G27", "descricao": "Monitor gamer de 27 polegadas com 170 Hz e painel IPS.", "categoria": "monitores", "marca": "MSI", "preco": 1349.0, "estoque": 12, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "55"}}
{"nome": "Monitor AOC Hero 24G2", "descricao": "Monitor gamer Full HD de 24 polegadas com 144 Hz e base ajustável.", "categoria": "monitores", "marca": "AOC", "preco": 899.0, "estoque": 29, "tags": ["monitor", "gamer"]}
{"index": {"_index": "produtos", "_id": "56"}}
{"nome": "Caixa de Som Bluetooth JBL Flip 6", "descricao": "Caixa de som portátil à prova d'água com som potente e 12 horas de bateria.", "categoria": "audio", "marca": "JBL", "preco": 799.0, "estoque": 34, "tags": ["caixa de som", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "57"}}
{"nome": "Caixa de Som Bluetooth JBL Charge 5", "descricao": "Caixa de som portátil com grande autonomia e função de carregar o celular.", "categoria": "audio", "marca": "JBL", "preco": 1199.0, "estoque": 17, "tags": ["caixa de som", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "58"}}
{"nome": "Headphone Sony WH-1000XM5", "descricao": "Headphone sem fio com cancelamento de ruído e até 30 horas de bateria.", "categoria": "audio", "marca": "Sony", "preco": 2299.0, "estoque": 8, "tags": ["headphone", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "59"}}
{"nome": "Fone de Ouvido Sony WF-C500", "descricao": "Fone intra-auricular sem fio com estojo de carregamento.", "categoria": "audio", "marca": "Sony", "preco": 449.0, "estoque": 26, "tags": ["fone", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "60"}}
{"nome": "Apple AirPods 3", "descricao": "Fones sem fio da Apple com áudio espacial e estojo de carregamento.", "categoria": "audio", "marca": "Apple", "preco": 1599.0, "estoque": 21, "tags": ["fone", "apple"]}
{"index": {"_index": "produtos", "_id": "61"}}
{"nome": "Samsung Galaxy Buds2", "descricao": "Fones sem fio com cancelamento de ruído e ajuste confortável.", "categoria": "audio", "marca": "Samsung", "preco": 599.0, "estoque": 24, "tags": ["fone", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "62"}}
{"nome": "Fone Xiaomi Redmi Buds 4", "descricao": "Fone sem fio com cancelamento de ruído e até 30 horas de bateria com o estojo.", "categoria": "audio", "marca": "Xiaomi", "preco": 229.0, "estoque": 72, "tags": ["fone", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "63"}}
{"nome": "Headset Gamer Logitech G435", "descricao": "Headset gamer sem fio, leve, com conexão Bluetooth e USB.", "categoria": "audio", "marca": "Logitech", "preco": 449.0, "estoque": 19, "tags": ["headset", "gamer"]}
{"index": {"_index": "produtos", "_id": "64"}}
{"nome": "Headset Gamer Razer BlackShark V2 X", "descricao": "Headset gamer com som surround 7.1 e microfone com cancelamento de ruído.", "categoria": "audio", "marca": "Razer", "preco": 399.0, "estoque": 15, "tags": ["headset", "gamer"]}
{"index": {"_index": "produtos", "_id": "65"}}
{"nome": "Headset Gamer Redragon Zeus H510", "descricao": "Headset gamer com som surround 7.1, iluminação RGB e microfone removível.", "categoria": "audio", "marca": "Redragon", "preco": 329.0, "estoque": 38, "tags": ["headset", "gamer"]}
{"index": {"_index": "produtos", "_id": "66"}}
{"nome": "Headset Gamer HyperX Cloud Stinger", "descricao": "Headset gamer leve com almofadas confortáveis e microfone giratório.", "categoria": "audio", "marca": "HyperX", "preco": 349.0, "estoque": 0, "tags": ["headset", "gamer"]}
{"index": {"_index": "produtos", "_id": "67"}}
{"nome": "Caixa de Som Edifier R1280DB", "descricao": "Par de caixas de som para computador com Bluetooth e entrada óptica.", "categoria": "audio", "marca": "Edifier", "preco": 1099.0, "estoque": 11, "tags": ["caixa de som", "desktop"]}
{"index": {"_index": "produtos", "_id": "68"}}
{"nome": "Caixa de Som Bose SoundLink Flex", "descricao": "Caixa de som portátil resistente à água com som equilibrado.", "categoria": "audio", "marca": "Bose", "preco": 1299.0, "estoque": 9, "tags": ["caixa de som", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "69"}}
{"nome": "Fone Anker Soundcore Q20", "descricao": "Headphone Bluetooth com cancelamento ativo de ruído e até 40 horas de bateria.", "categoria": "audio", "marca": "Anker", "preco": 499.0, "estoque": 23, "tags": ["headphone", "bluetooth"]}
{"index": {"_index": "produtos", "_id": "70"}}
{"nome": "Fone de Ouvido com Fio Multilaser P2", "descricao": "Fone de ouvido com fio e microfone, conector P2, para uso diário.", "categoria": "audio", "marca": "Multilaser", "preco": 29.9, "estoque": 200, "tags": ["fone", "com fio"]}
{"index": {"_index": "produtos", "_id": "71"}}
{"nome": "Smartphone Samsung Galaxy A15", "descricao": "Smartphone com tela Super AMOLED de 6,5 polegadas, 128 GB e câmera tripla.", "categoria": "celulares", "marca": "Samsung", "preco": 999.0, "estoque": 60, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "72"}}
{"nome": "Smartphone Samsung Galaxy S23 FE", "descricao": "Smartphone com tela de 6,4 polegadas, 128 GB de armazenamento e ótimas câmeras.", "categoria": "celulares", "marca": "Samsung", "preco": 2999.0, "estoque": 12, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "73"}}
{"nome": "Smartphone Samsung Galaxy A35", "descricao": "Smartphone com tela AMOLED de 6,6 polegadas, 128 GB e carregamento rápido.", "categoria": "celulares", "marca": "Samsung", "preco": 1599.0, "estoque": 28, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "74"}}
{"nome": "iPhone 13 128 GB", "descricao": "Smartphone da Apple com chip A15, tela de 6,1 polegadas e câmera dupla.", "categoria": "celulares", "marca": "Apple", "preco": 3799.0, "estoque": 10, "tags": ["smartphone", "apple"]}
{"index": {"_index": "produtos", "_id": "75"}}
{"nome": "iPhone 15 128 GB", "descricao": "Smartphone da Apple com conector USB-C, câmera de 48 MP e Dynamic Island.", "categoria": "celulares", "marca": "Apple", "preco": 5299.0, "estoque": 8, "tags": ["smartphone", "apple"]}
{"index": {"_index": "produtos", "_id": "76"}}
{"nome": "Smartphone Motorola Moto G54", "descricao": "Smartphone com tela de 6,5 polegadas, 5G e bateria de 5.000 mAh.", "categoria": "celulares", "marca": "Motorola", "preco": 1199.0, "estoque": 44, "tags": ["smartphone", "5g"]}
{"index": {"_index": "produtos", "_id": "77"}}
{"nome": "Smartphone Motorola Moto G84", "descricao": "Smartphone com tela pOLED de 6,5 polegadas, 256 GB e câmera de 50 MP.", "categoria": "celulares", "marca": "Motorola", "preco": 1499.0, "estoque": 25, "tags": ["smartphone", "5g"]}
{"index": {"_index": "produtos", "_id": "78"}}
{"nome": "Smartphone Motorola Edge 40", "descricao": "Smartphone com tela curva de 6,55 polegadas, 256 GB e carregamento ultrarrápido.", "categoria": "celulares", "marca": "Motorola", "preco": 2799.0, "estoque": 0, "tags": ["smartphone", "5g"]}
{"index": {"_index": "produtos", "_id": "79"}}
{"nome": "Smartphone Xiaomi Redmi Note 13", "descricao": "Smartphone com tela AMOLED de 6,67 polegadas, 256 GB e câmera de 108 MP.", "categoria": "celulares", "marca": "Xiaomi", "preco": 1499.0, "estoque": 39, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "80"}}
{"nome": "Smartphone Xiaomi Poco X6", "descricao": "Smartphone com tela AMOLED de 120 Hz, 256 GB e bom desempenho em jogos.", "categoria": "celulares", "marca": "Xiaomi", "preco": 1799.0, "estoque": 21, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "81"}}
{"nome": "Smartphone Xiaomi Redmi 13C", "descricao": "Smartphone de entrada com tela de 6,74 polegadas, 128 GB e bateria de 5.000 mAh.", "categoria": "celulares", "marca": "Xiaomi", "preco": 699.0, "estoque": 85, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "82"}}
{"nome": "Smartphone Realme C55", "descricao": "Smartphone com tela de 90 Hz, 256 GB de armazenamento e carregamento rápido.", "categoria": "celulares", "marca": "Realme", "preco": 849.0, "estoque": 30, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "83"}}
{"nome": "Smartphone Google Pixel 8a", "descricao": "Smartphone do Google com tela OLED de 6,1 polegadas e fotos com inteligência artificial.", "categoria": "celulares", "marca": "Google", "preco": 3999.0, "estoque": 5, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "84"}}
{"nome": "Smartphone Samsung Galaxy M15", "descricao": "Smartphone com bateria de 6.000 mAh, tela Super AMOLED e 5G.", "categoria": "celulares", "marca": "Samsung", "preco": 1099.0, "estoque": 47, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "85"}}
{"nome": "Smartphone Motorola Moto E14", "descricao": "Smartphone básico com tela de 6,5 polegadas e 64 GB para uso diário.", "categoria": "celulares", "marca": "Motorola", "preco": 549.0, "estoque": 90, "tags": ["smartphone", "android"]}
{"index": {"_index": "produtos", "_id": "86"}}
{"nome": "Cabo USB-C Anker 1 Metro", "descricao": "Cabo USB-C trançado de 1 metro para carregamento rápido e transferência de dados.", "categoria": "acessorios", "marca": "Anker", "preco": 59.9, "estoque": 140, "tags": ["cabo", "usb-c"]}
{"index": {"_index": "produtos", "_id": "87"}}
{"nome": "Carregador Turbo Samsung 25W", "descricao": "Carregador de parede de 25 W com carregamento rápido para celulares Samsung.", "categoria": "acessorios", "marca": "Samsung", "preco": 129.0, "estoque": 95, "tags": ["carregador", "rapido"]}
{"index": {"_index": "produtos", "_id": "88"}}
{"nome": "Carregador Anker Nano 30W", "descricao": "Carregador compacto de 30 W com saída USB-C para celular e tablet.", "categoria": "acessorios", "marca": "Anker", "preco": 179.0, "estoque": 66, "tags": ["carregador", "usb-c"]}
{"index": {"_index": "produtos", "_id": "89"}}
{"nome": "Power Bank Xiaomi 10000 mAh", "descricao": "Bateria externa de 10.000 mAh, fina e leve, com duas saídas USB.", "categoria": "acessorios", "marca": "Xiaomi", "preco": 149.0, "estoque": 78, "tags": ["power bank", "bateria"]}
{"index": {"_index": "produtos", "_id": "90"}}
{"nome": "Power Bank Baseus 20000 mAh", "descricao": "Bateria externa de 20.000 mAh com carregamento rápido de 22,5 W.", "categoria": "acessorios", "marca": "Baseus", "preco": 249.0, "estoque": 43, "tags": ["power bank", "bateria"]}
{"index": {"_index": "produtos", "_id": "91"}}
{"nome": "Hub USB-C Baseus 6 em 1", "descricao": "Hub com HDMI, USB 3.0 e leitor de cartão para notebooks com porta USB-C.", "categoria": "acessorios", "marca": "Baseus", "preco": 229.0, "estoque": 32, "tags": ["hub", "usb-c"]}
{"index": {"_index": "produtos", "_id": "92"}}
{"nome": "Adaptador HDMI para VGA", "descricao": "Adaptador para conectar notebooks com saída HDMI a monitores e projetores VGA.", "categoria": "acessorios", "preco": 49.9, "estoque": 110, "tags": ["adaptador", "hdmi"]}
{"index": {"_index": "produtos", "_id": "93"}}
{"nome": "Suporte Ajustável para Notebook", "descricao": "Suporte de alumínio com ajuste de altura e ângulo para melhorar a postura.", "categoria": "acessorios", "preco": 119.0, "estoque": 57, "tags": ["suporte", "notebook"]}
{"index": {"_index": "produtos", "_id": "94"}}
{"nome": "Mochila para Notebook 15,6 Polegadas", "descricao": "Mochila resistente à água com compartimento acolchoado para notebook.", "categoria": "acessorios", "marca": "Targus", "preco": 189.0, "estoque": 48, "tags": ["mochila", "notebook"]}
{"index": {"_index": "produtos", "_id": "95"}}
{"nome": "Capa de Silicone para iPhone 15", "descricao": "Capa de silicone macio que protege o aparelho contra quedas e arranhões.", "categoria": "acessorios", "marca": "Apple", "preco": 249.0, "estoque": 36, "tags": ["capa", "iphone"]}
{"index": {"_index": "produtos", "_id": "96"}}
{"nome": "Película de Vidro para Galaxy A15", "descricao": "Película de vidro temperado com alta resistência a riscos.", "categoria": "acessorios", "marca": "Gshield", "preco": 39.9, "estoque": 180, "tags": ["pelicula", "celular"]}
{"index": {"_index": "produtos", "_id": "97"}}
{"nome": "Filtro de Linha 6 Tomadas", "descricao": "Filtro de linha com seis tomadas, interruptor e proteção contra surtos.", "categoria": "acessorios", "preco": 69.9, "estoque": 92, "tags": ["filtro de linha", "energia"]}
{"index": {"_index": "produtos", "_id": "98"}}
{"nome": "Cabo Lightning Apple 1 Metro", "descricao": "Cabo original Apple para carregar e sincronizar iPhone e iPad.", "categoria": "acessorios", "marca": "Apple", "preco": 199.0, "estoque": 40, "tags": ["cabo", "lightning"]}
{"index": {"_index": "produtos", "_id": "99"}}
{"nome": "Cartão microSD SanDisk 128 GB", "descricao": "Cartão de memória microSD de 128 GB para celulares, câmeras e consoles.", "categoria": "acessorios", "marca": "SanDisk", "preco": 79.9, "estoque": 130, "tags": ["cartao", "armazenamento"]}
{"index": {"_index": "produtos", "_id": "100"}}
{"nome": "Pen Drive Kingston 64 GB", "descricao": "Pen drive USB 3.0 de 64 GB para transportar e fazer backup de arquivos.", "categoria": "acessorios", "marca": "Kingston", "preco": 44.9, "estoque": 160, "tags": ["pendrive", "armazenamento"]}


