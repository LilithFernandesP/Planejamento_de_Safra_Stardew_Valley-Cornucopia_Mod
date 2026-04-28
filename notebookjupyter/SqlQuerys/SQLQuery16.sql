CREATE OR ALTER VIEW vw_analise_lucro_total AS
WITH catalogo_precos_unificado AS (
    -- Unificamos todos os preços disponíveis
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
custo_final_por_receita AS (
    -- Calculamos o custo baseando-se no que encontramos no catálogo
    SELECT 
        L.recipe_name,
        SUM(L.quantity * ISNULL(P.base_price, 0)) as custo_total_ingredientes,
        COUNT(DISTINCT L.ingredient_name) as total_ingredientes_na_receita,
        COUNT(DISTINCT P.join_name) as ingredientes_com_preco_encontrado
    FROM recipe_ingredients_link L
    LEFT JOIN catalogo_precos_unificado P ON LOWER(TRIM(L.ingredient_name)) = P.join_name
    GROUP BY L.recipe_name
)
SELECT 
    R.name AS receita,
    TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) AS preco_venda_receita,
    C.custo_total_ingredientes,
    C.total_ingredientes_na_receita,
    C.ingredientes_com_preco_encontrado,
    -- Cálculo de lucro: Venda - Custo
    (TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) - ISNULL(C.custo_total_ingredientes, 0)) AS lucro_absoluto,
    CASE 
        WHEN C.ingredientes_com_preco_encontrado = 0 THEN '⚠️ Erro: Sem preços mapeados'
        WHEN C.ingredientes_com_preco_encontrado < C.total_ingredientes_na_receita THEN '🟡 Incompleto (Faltam itens)'
        WHEN TRY_CAST(REPLACE(REPLACE(R.sell_price, ' ', ''), ',', '.') AS FLOAT) > C.custo_total_ingredientes THEN '✅ Lucrativo'
        ELSE '❌ Prejuízo'
    END AS veredito_financeiro
FROM recipes_cornucopia R 
-- O segredo para não sumir com as linhas: LEFT JOIN
LEFT JOIN custo_final_por_receita C ON R.name = C.recipe_name;