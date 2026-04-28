CREATE OR ALTER VIEW [total_ingredientes_por_season] AS
    SELECT 
        L.ingredient_name, 
        SUM(L.quantity) AS total_necessario,
        -- Esta é a coluna que aparece no gráfico (Texto)
        CASE 
            WHEN I.is_spring = 1 THEN 'Spring'
            WHEN I.is_summer = 1 THEN 'Summer'
            WHEN I.is_fall = 1   THEN 'Fall'
            WHEN I.is_winter = 1 THEN 'Winter'
            ELSE 'All Year / Artisan'
        END AS season_name,
        -- ESTA É A COLUNA QUE CRIAMOS PARA ORDENAR (Números)
        CASE 
            WHEN I.is_spring = 1 THEN 1
            WHEN I.is_summer = 1 THEN 2
            WHEN I.is_fall = 1   THEN 3
            WHEN I.is_winter = 1 THEN 4
            ELSE 5 
        END AS season_order
    FROM recipe_ingredients_link L
    JOIN all_ingredients_catalog I ON L.ingredient_name = I.name
    GROUP BY L.ingredient_name, I.is_spring, I.is_summer, I.is_fall, I.is_winter;






