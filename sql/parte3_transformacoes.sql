
-- PARTE 3 - CONSULTA DA PARTE 3

SELECT 
    pc.produto_id || ' - ' || COALESCE(pc.descricao_produto, p.descricao, 'Sem descrição') AS "Produto",
    SUM(pc.qtde_pedida) AS "Qtde Requisitada",
    TO_CHAR(pc.data_pedido, 'DD/MM/YYYY') AS "Data Solicitação"
FROM public.pedido_compra pc
LEFT JOIN public.produtos_filial p 
    ON pc.produto_id = p.produto_id
WHERE pc.produto_id IN (
    SELECT produto_id
    FROM public.pedido_compra
    GROUP BY produto_id
    HAVING SUM(qtde_pedida) > 10
)
GROUP BY 
    pc.produto_id,
    pc.descricao_produto,
    p.descricao,
    pc.data_pedido
ORDER BY 
    pc.data_pedido ASC,
    pc.produto_id ASC;
