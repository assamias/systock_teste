--PARTE 4
--Estratégia de Validação com o Cliente (Fevereiro/2025)

--1. Principais pontos que eu validaria com o cliente Na reunião de validação dos dados de fevereiro de 2025, eu focaria nos pontos que mais impactam a operação no dia a dia:   Fechamento geral de vendas: Conferir com o cliente se o total de vendas, a quantidade de itens vendidos e o valor total em R$ de fevereiro de 2025 batem com os relatórios do sistema antigo ou do financeiro dele.   Produtos vendidos sem cadastro: Mostrar que encontramos vendas em fevereiro para os produtos P22 a P27, mas o cadastro da filial (produtos_filial) só vai até o P20. Eu perguntaria ao cliente se esses produtos são antigos/inativos ou se faltou cadastrar na base, para não ficar furo no relatório.   Pedidos de compra e entregas: Validar se os pedidos em aberto realmente ainda não chegaram ou se já entraram no estoque físico e só faltou lançar a nota fiscal em entradas_mercadoria vinculada à ordem_compra.   Preços e fornecedores: Conferir por amostragem se os preços de compra e venda importados estão corretos e alinhar a padronização dos códigos de fornecedores (que vieram misturados entre texto e número na base).

--2. Técnicas que eu utilizaria para garantir a exatidão e precisão Batimento de totais (planilha vs. banco): Comparar a contagem de linhas, a soma das quantidades e o valor financeiro total da planilha original com o que foi importado no PostgreSQL, para ter certeza de que nada se perdeu no caminho. Cruzamento com LEFT JOIN: Usar junções que não escondem dados sem correspondência, justamente para conseguir apontar registros órfãos (como as vendas dos produtos P22 a P27) em vez de simplesmente ignorá-los.   Conferência por amostragem (curva A): Pegar os produtos mais vendidos do mês (como o P26 e o P16) e conferir junto com o cliente nota por nota ou dia por dia para ele ganhar confiança nos números do sistema.   Checagem de inconsistências básicas: Verificar antes da reunião se existem datas fora do padrão, preços zerados/negativos ou vendas com preço abaixo do custo.

--3. Consultas que eu deixaria prontas para a reunião

--Conferir o fechamento total de Fevereiro/2025

SELECT 
COUNT(DISTINCT venda_id) AS qtd_vendas,
SUM(qtde_vendida) AS total_itens,
ROUND(SUM(qtde_vendida * valor_unitario)::numeric, 2) AS valor_total_rs
FROM venda
WHERE data_emissao BETWEEN '2025-02-01' AND '2025-02-28';

--Mostrar os produtos vendidos que não estão cadastrados na filial
SELECT 
    v.produto_id,
    SUM(v.qtde_vendida) AS qtde_vendida,
    ROUND(SUM(v.qtde_vendida * v.valor_unitario)::numeric, 2) AS valor_total_rs
FROM venda v
LEFT JOIN produtos_filial p 
    ON v.produto_id = p.produto_id
WHERE v.data_emissao BETWEEN '2025-02-01' AND '2025-02-28'
  AND p.produto_id IS NULL
GROUP BY v.produto_id
ORDER BY valor_total_rs DESC;

--Conferir pedidos de compra x notas fiscais recebidas
SELECT 
    pc.ordem_compra,
    pc.produto_id,
    pc.descricao_produto,
    pc.qtde_pedida,
    COALESCE(SUM(em.qtde_recebida), 0) AS qtde_recebida,
    (pc.qtde_pedida - COALESCE(SUM(em.qtde_recebida), 0)) AS saldo_pendente
FROM pedido_compra pc
LEFT JOIN entradas_mercadoria em
    ON pc.ordem_compra = em.ordem_compra
   AND pc.produto_id = em.produto_id
   AND pc.item = em.item
GROUP BY 
    pc.ordem_compra, 
    pc.produto_id, 
    pc.descricao_produto, 
    pc.qtde_pedida
ORDER BY saldo_pendente DESC;

--Checar se tem algum preço ou quantidade estranha na base
SELECT *
FROM venda
WHERE data_emissao BETWEEN '2025-02-01' AND '2025-02-28'
  AND (qtde_vendida <= 0 OR valor_unitario <= 0);
