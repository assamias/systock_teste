# Case Técnico – Analista de Integração de Dados (Implantação Systock)

Este repositório contém a resolução completa do desafio técnico, incluindo a documentação do processo de ETL/importação, correções estruturais de modelagem, consultas SQL analíticas, rotinas de transformação e o roteiro de validação com o cliente.

## 📁 Estrutura do Repositório

- `sytock_teste/dump-systock_teste.sql`: Backup completo do banco de dados PostgreSQL analisado. 
- `sql/parte1_ documentacao_ajustes.sql`: Scripts de criação das tabelas com os ajustes estruturais aplicados.(Parte 1)
- `sql/02_consultas.sql`: Consultas SQL da Parte 2 (consumo mensal e requisições pendentes).
- `sql/03_transformacoes.sql`: Consulta consolidada e trigger da Parte 3.
- `sql/04_validacao.sql`: Consultas de apoio para a reunião de validação (Parte 4).

## 🛠️ Como Restaurar o Banco de Dados

1. Crie um banco de dados vazio no PostgreSQL chamado `systock_teste`.
2. Restaure o backup via terminal (`psql`) ou diretamente pelo DBeaver (**Ferramentas > Restaurar**):
```bash
psql -U postgres -d systock_teste -f backup/systock_teste.sql