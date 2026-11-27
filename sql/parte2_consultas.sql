-- Consumo por produto e mês: Monte uma consulta que traga o total de vendas, em quantidade e em valores (R$), de cada produto, no mês de fevereiro de 2025: Nesse item a consulta está puxando os dados solicitados, no entanto o retorno das informações constam como vários produtos não cadastrados e após uma consulta foi identificado que esses itens realmente não cadastrados dando inconsistências nas informações e apresentando a informação "Produto não cadastrado".

SELECT 
    v.produto_id,
    COALESCE(p.descricao, 'Produto não cadastrado') AS descricao_produto,
    TO_CHAR(v.data_emissao, 'MM/YYYY') AS mes_ano,
    SUM(v.qtde_vendida) AS total_quantidade,
    ROUND(SUM(v.qtde_vendida * v.valor_unitario)::numeric, 2) AS total_valor_rs
FROM public.venda v
LEFT JOIN public.produtos_filial p 
    ON v.produto_id = p.produto_id
WHERE v.data_emissao BETWEEN '2025-02-01' AND '2025-02-28'
GROUP BY 
    v.produto_id, 
    p.descricao, 
    TO_CHAR(v.data_emissao, 'MM/YYYY')
ORDER BY 
    total_valor_rs DESC;




-- Produtos com requisição pendente: Crie uma consulta para listar os produtos que foram requisitados, mas não recebidos: SEGUNDA CONSULTA DA PARTE 2
SELECT 
    pc.pedido_id,
    pc.ordem_compra,
    pc.data_pedido,
    pc.produto_id,
    pc.descricao_produto,
    pc.qtde_pedida,
    COALESCE(SUM(em.qtde_recebida), 0) AS qtde_recebida,
    (pc.qtde_pedida - COALESCE(SUM(em.qtde_recebida), 0)) AS qtde_pendente
FROM public.pedido_compra pc
LEFT JOIN public.entradas_mercadoria em
    ON pc.ordem_compra = em.ordem_compra
   AND pc.produto_id = em.produto_id
   AND pc.item = em.item
GROUP BY 
    pc.pedido_id,
    pc.ordem_compra,
    pc.data_pedido,
    pc.produto_id,
    pc.descricao_produto,
    pc.qtde_pedida
HAVING 
    (pc.qtde_pedida - COALESCE(SUM(em.qtde_recebida), 0)) > 0
ORDER BY 
    pc.data_pedido, 
    pc.pedido_id;
