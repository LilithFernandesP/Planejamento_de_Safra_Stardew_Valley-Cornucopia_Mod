-- 1. Criando a tabela consolidada
SELECT 
    name, 
    growth_time, 
    is_spring, 
    is_summer, 
    is_fall, 
    is_winter,
    'Vanilla' as source  -- Identifica o que é original
INTO all_ingredients_catalog
FROM ingredients_vanilla

UNION ALL

SELECT 
    name, 
    growth_time, 
    is_spring, 
    is_summer, 
    is_fall, 
    is_winter,
    'Cornucopia' as source -- Identifica o que é do Mod
FROM ingredients_cornucopia;