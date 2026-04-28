---
obsidianUIMode: preview
---

#  Planejamento de Safra: Stardew Valley + Cornucopia Mod

> **Problema:** Como saber exatamente o que plantar em cada estação para completar +600 receitas em um único ano de jogo?

> **Detalhes** 
> Deixei todas as tabelas que obtive na pasta notbookjupyter, inclusive a dos códigos em python.
> as tabelas mais importantes são stv_cornucopia_cooking_data que está pouco tratada, e a stv_cornucopia_dados_final onde estão os dados tratados.

###  O que eu usei

- **Python:** Web Scraping (BeautifulSoup) e Limpeza de Dados (Pandas & Regex).
url:
https://stardewcornucopia.wiki.gg/wiki/Cooking#Recipes
https://stardewcornucopia.wiki.gg/wiki/Crops
 https://www.stardewvalleywiki.com/Cooking
 
- **SQL Server:** Modelagem Relacional e Criação de Views.

- **Power BI:** Dashboard para tomada de decisão.

---

###  Etapa 1: Extração e Limpeza (Python)

Coletei dados de três wikis diferentes. O maior desafio foi a inconsistência nos nomes dos itens.

- **Web Scraping:** Automatizei a captura de tabelas de receitas e cultivos de diversas url's.

- **Data Cleaning:** Usei Regex para eliminar caracteres "fantasmas" (`any_`, `?_`) que impediam o cruzamento de dado, cortei e gerei diferentes colunas.

- **Tabela de Ligação:** Criei uma tabela centralizada que conecta cada receita aos seus ingredientes específicos e quantidades.

    --- **RESUMO DO SEU BANCO DE DADOS** ---
    
    TABELA: recipes_vanilla
    Linhas: 81 | Colunas: ['name', 'description', 'ingredients', 'buffs', 'buff_duration', 'recipe_sources', 'sell_price', 'health', 'energy']
    --------------------------------------------------
    
    TABELA: recipes_cornucopia
    Linhas: 525 | Colunas: ['name', 'ingredients', 'buffs', 'buff_duration', 'recipe_sources', 'configuration_setting', 'sell_price', 'health', 'energy']
    --------------------------------------------------
    
    TABELA: ingredients_vanilla
    Linhas: 88 | Colunas: ['name', 'amount_needed', 'season', 'growth_time', 'notes', 'required_for', 'location', 'source', 'input_item', 'producing_time', 'time', 'weather', 'difficulty', 'price_per_unittotal', 'ingredients', 'is_spring', 'is_summer', 'is_fall', 'is_winter']
    --------------------------------------------------
    
    TABELA: ingredients_cornucopia
    Linhas: 210 | Colunas: ['name', 'type', 'seedsapling', 'season', 'growth_time', 'used_in', 'ingredients', 'processing_time', 'energy_health_buffs', 'health', 'energy', 'ing_energy', 'ing_health', 'sell_price', 'is_spring', 'is_summer', 'is_fall', 'is_winter']
    --------------------------------------------------
    ---

### Enriquecimento e engenharia de dados

 Eu já estava na etapa de dashboard quando percebi outras necessidades, alguns ingredientes apenas ficam disponíveis depois do ano 1, e para ter essa informação eu precisava viajar por mais tabelas nas wikis atrás dessa informação. Além disso, quando tentei criar uma tabela de lucro para descobrir se vale a pena vender a receita ou os ingredientes separados, os ingredientes vanilla estavam sem o dado de preço, assim também sendo necessário voltar para as wikis atrás da informação de preço.

Pra fazer isso eu tive que utilizar o sqlalchemy de uma maneira diferente e mais desafiadora.

### Problema enfrentado
 Com as novas necessidades de webScraping, o site que estou coletando os dados começou a reconhecer o request como robo, para ultrapassar esse recurso eu tive que usar o undetected_chromedriver e aumentar o delay de requisições.
 
###  Etapa 2: Inteligência de Dados (SQL)

Em vez de tabelas soltas, montei um banco de dados relacional.
## Perguntas
 Quais as perguntas que eu quero responder com os dados tratados
    1 - quais ingredientes eu vou precisar por estação para completar todas as receitas em apenas um ano, soma.
    2 - agrupar receitas por estação
    3 - lucro de venda de receitas

- **Normalização:** Mantive os dados originais (Vanilla) separados do Mod (Cornucopia) para integridade.

- **View de Análise:** Criei "Super Tabelas" que respondem as perguntas

- **Lógica de Ordenação:** Implementei uma coluna de peso (`season_order`) para que o calendário siga a ordem do jogo (Primavera → Inverno) e não a ordem alfabética.

---

###  Etapa 3: Dashboard (Power BI)

O resultado final é um painel interativo onde eu consigo:

- **Simulador de Inventário:** Filtro de seleção múltipla de ingredientes que identifica dinamicamente quais receitas podem ser produzidas com os itens em estoque.

- **Análise de Margem de Lucro:** Comparação direta entre o valor de venda do ingrediente bruto e o valor de venda da receita processada.

- **Ajuste por Qualidade:** Sistema de filtros que adapta o custo dos ingredientes com base no nível de qualidade (Normal, Gold, Iridium), revelando em quais cenários o processamento de itens de alta qualidade resulta em prejuízo financeiro.

- **Lista de Compras Sazonal:** Agrupamento automático de sementes e quantidades necessárias para o início de cada estação.

 **Você pode ver os gráficos no documento Stv_Recipe_view nesse zip**
---


