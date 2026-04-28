CREATE OR ALTER VIEW vw_analise_lucro_qualidade AS
WITH catalogo_precos_unificado AS (
    SELECT 
        LOWER(TRIM(name)) as join_name, 
        TRY_CAST(REPLACE(REPLACE(price_per_unittotal, ' ', ''), ',', '.') AS FLOAT) as base_price 
    FROM ingredients_vanilla
    UNION ALL
    SELECT 
        LOWER(TRIM(name)) as join_name, 
        TRY_CAST(REPLACE(REPLACE(sell_price, ' ', ''), ',', '.') AS FLOAT) as base_price 
    FROM ingredients_cornucopia
),
custo_por_qualidade AS (
    SELECT 
        L.recipe_name,
        -- Cálculo de custos baseados nos multiplicadores oficiais do jogo
        SUM(L.quantity * ISNULL(P.base_price, 0)) as custo_normal,
        SUM(L.quantity * ISNULL(P.base_price, 0) * 1.25) as custo_silver,
        SUM(L.quantity * ISNULL(P.base_price, 0) * 1.5) as custo_gold,
        SUM(L.quantity * ISNULL(P.base_price, 0) * 2.0) as custo_iridium,
        COUNT(DISTINCT L.ingredient_name) as total_ingredientes,
        COUNT(DISTINCT P.join_name) as itens_encontrados
    FROM recipe_ingredients_link L
    LEFT JOIN catalogo_precos_unificado P ON LOWER(TRIM(L.ingredient_name)) = P.join_name
    GROUP BY L.recipe_name
)
SELECT 
    R.name AS receita,
    TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) AS preco_venda_receita,
    
    -- Custos
    C.custo_normal,
    C.custo_gold,
    C.custo_iridium,

    -- Lucro Real por Qualidade
    (TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) - C.custo_normal) AS lucro_se_normal,
    (TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) - C.custo_gold) AS lucro_se_gold,
    (TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) - C.custo_iridium) AS lucro_se_iridium,

    -- Tomada de Decisão (Baseada em Ouro, que é o comum no mid-game)
    CASE 
        WHEN C.itens_encontrados = 0 THEN '⚠️ Sem dados de custo'
        WHEN TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) > C.custo_gold THEN '✅ Lucro mesmo com Gold'
        WHEN TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) > C.custo_normal THEN '⚠️ Lucro apenas com Normal'
        ELSE '❌ Prejuízo total (Venda puro)'
    END AS estrategia_sugerida
FROM recipes_cornucopia R 
LEFT JOIN custo_por_qualidade C ON R.name = C.recipe_name;