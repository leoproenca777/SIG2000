# SIG2000 — Integração de Pedidos B2B e Controle de Estoque

**Solução do desafio técnico SIG 2000 | Delphi + Firebird**

Aplicação desktop desenvolvida em Delphi para importar pedidos de um portal B2B, integrar cadastros externos aos registros internos do ERP, controlar reservas de estoque e manter histórico de operações e tentativas de importação.

O projeto foi desenvolvido com foco em integridade transacional, tratamento de falhas, rastreabilidade e proteção do estoque em operações concorrentes.

## Documentação

- [Enunciado original do desafio técnico SIG 2000](docs/DESAFIO_SIG2000.md)
- [Estrutura do banco de dados](sql/01_estrutura.sql)
- [Carga inicial de clientes, produtos e estoque](sql/02_carga_inicial.sql)

## 1. Tecnologias utilizadas

| Tecnologia | Utilização |
|---|---|
| Delphi Community Edition | Desenvolvimento da aplicação desktop |
| Object Pascal | Linguagem de programação |
| VCL | Interface gráfica |
| FireDAC | Acesso ao banco de dados |
| Firebird | Banco de dados relacional |
| SQL Dialect 3 | Dialeto SQL do banco |
| DummyJSON | API externa para autenticação e consulta de pedidos |
| Git e GitHub | Versionamento do projeto |

**Dependências:** componentes FireDAC disponibilizados com o Delphi e biblioteca cliente do Firebird (`fbclient.dll`) compatível com a instalação utilizada.

> As versões exatas do Delphi e do Firebird devem ser conferidas no ambiente de desenvolvimento e registradas na entrega.

## 2. Funcionalidades implementadas

- Autenticação na API externa e renovação de sessão.
- Consulta de pedidos pelo identificador do portal.
- Associação de clientes e produtos pelos códigos externos.
- Validação de cadastros e disponibilidade de estoque.
- Importação transacional de pedidos e itens.
- Reserva de estoque vinculada à importação.
- Prevenção de importação duplicada.
- Cadastro de clientes a partir de rejeições.
- Consulta e manutenção de estoque.
- Entradas, saídas e ajustes com justificativa.
- Histórico de movimentações de estoque.
- Histórico de tentativas de importação.
- Reprocessamento de pedidos rejeitados ou com falha.
- Tratamento de falhas de API, autenticação e banco de dados.
- Proteção de operações de estoque sob concorrência.

## 3. Arquitetura da solução

A aplicação separa responsabilidades entre interface, serviços de negócio, integração externa e persistência.

### Integração externa

Responsável por autenticar na DummyJSON, consultar carrinhos e tratar respostas HTTP.

### Serviços de negócio

O serviço de importação coordena as etapas do processo:

1. Registrar a tentativa.
2. Consultar o pedido externo.
3. Validar a existência do cliente.
4. Validar os produtos.
5. Verificar o estoque disponível.
6. Gravar pedido, itens e reservas.
7. Finalizar a tentativa com o resultado correspondente.

### Repositórios

Responsáveis pelas operações de persistência de clientes, produtos, pedidos, estoque, tentativas e movimentações.

### Camada de interface

Disponibiliza as operações de importação, consulta, cadastro, manutenção de estoque e reprocessamento.

## 4. Configuração do ambiente

### 4.1. Banco de dados

Utilize uma instalação do Firebird e crie um banco dedicado ao projeto.

Execute os scripts na seguinte ordem:

1. `sql/01_estrutura.sql`
2. `sql/02_carga_inicial.sql`

Utilize SQL Dialect 3.

A estrutura contempla as tabelas:

| Tabela | Responsabilidade |
|---|---|
| CLIENTE | Cadastro de clientes e código externo |
| PRODUTO | Cadastro de produtos e código externo |
| ESTOQUE | Quantidade física e reservada |
| PEDIDO | Cabeçalho das vendas importadas |
| PEDIDO_ITEM | Itens das vendas |
| IMPORTACAO_TENTATIVA | Histórico de importações e reprocessamentos |
| MOVIMENTO_ESTOQUE | Histórico de entradas e saídas |

A carga inicial disponibilizada pela SIG 2000 contempla os clientes e produtos necessários aos pedidos de demonstração.

### 4.2. Conexão com Firebird

Configure a conexão na aplicação, utilizando o banco criado no ambiente local.

Confira os parâmetros:

- Driver: Firebird.
- Database: caminho do arquivo `.FDB`.
- User: usuário autorizado do banco.
- Password: senha configurada no ambiente.
- ClientLibrary: biblioteca cliente compatível, quando necessária.

Não utilize credenciais pessoais ou senhas de produção na configuração versionada.

### 4.3. API DummyJSON

A integração utiliza:

- Base URL: `https://dummyjson.com`
- Autenticação: `POST /auth/login`
- Consulta de pedido: `GET /auth/carts/{id}`
- Renovação de sessão: `POST /auth/refresh`

Utilize as credenciais públicas de demonstração documentadas pela DummyJSON ou outra conta de teste válida.

A aplicação deve manter tokens e credenciais fora do repositório.

### 4.4. Compilação

1. Abra o projeto Delphi no ambiente compatível.
2. Confira a configuração da conexão com Firebird.
3. Verifique a disponibilidade da biblioteca cliente do Firebird.
4. Compile o projeto.
5. Execute a aplicação.

## 5. Regras de negócio importantes

### Estoque disponível

O saldo disponível é calculado por:

`Disponível = QTD_FISICA - QTD_RESERVADA`

A importação de uma venda aumenta a quantidade reservada, sem reduzir a quantidade física.

Uma saída manual reduz a quantidade física, desde que exista saldo disponível suficiente.

### Importação transacional

A gravação do cabeçalho, dos itens e das reservas deve ocorrer na mesma transação.

Se ocorrer uma falha durante a gravação, a operação é revertida para impedir pedidos incompletos ou reservas parciais.

O histórico da tentativa permanece registrado para permitir diagnóstico e reprocessamento.

### Proteção contra duplicidade

O código externo do pedido identifica a venda no portal.

Uma nova tentativa de importar um pedido já existente deve retornar `JA_IMPORTADO`, sem gerar uma segunda venda ou novas reservas.

### Proteção contra concorrência

As operações de reserva utilizam atualização condicional no banco, considerando o saldo disponível no momento da operação.

A saída manual também valida novamente o saldo durante a transação e utiliza uma condição no `UPDATE` para impedir que uma reserva concorrente seja consumida por uma saída.

## 6. Roteiro de testes para avaliação

Os testes abaixo seguem os critérios de aceite do enunciado original.

### CA01–CA07 — Fluxo principal

Comece com o banco preparado pelos scripts oficiais.

O pedido 1 da DummyJSON contém quatro produtos. O produto interno 501, código externo 162, começa com três unidades físicas e nenhuma reservada.

| Teste | Procedimento | Resultado esperado |
|---|---|---|
| CA01 | Importar pedido 1 | Estoque insuficiente para o produto 501; nenhum pedido, item ou reserva gravado |
| CA02 | Registrar entrada de duas unidades do produto 501 | Físico passa de 3 para 5; movimento registra motivo e saldos |
| CA03 | Reprocessar a tentativa do CA01 | Pedido importado e quatro unidades do produto 501 reservadas |
| CA04 | Consultar o pedido | Cliente, itens, quantidades, valores e total conferidos |
| CA05 | Importar novamente o pedido 1 | `JA_IMPORTADO`, sem duplicação |
| CA06 | Tentar saída de duas unidades e depois uma unidade do produto 501 | Primeira saída recusada; segunda permitida; reservas preservadas |
| CA07 | Fechar e reabrir a aplicação | Pedido, saldos, movimentos e tentativas persistidos |

### CA08–CA09 — Falhas de API e autenticação

| Teste | Procedimento | Resultado esperado |
|---|---|---|
| CA08 | Simular HTTP 401 e renovação bem-sucedida | Renovar a sessão e repetir a consulta uma vez |
| CA08 | Simular falha na renovação | `FALHA_AUTENTICACAO`, sem alterar pedidos e estoque |
| CA09 | Simular HTTP 404 | `NAO_ENCONTRADO` |
| CA09 | Simular HTTP 503 | `FALHA_API` |

### CA10a–CA10f — Cadastro e reprocessamento

| Teste | Procedimento | Resultado esperado |
|---|---|---|
| CA10a | Importar pedido com produto externo 9999 não cadastrado | `REJEITADO_CADASTRO`, sem gravar pedido, itens ou reservas |
| CA10b | Cadastrar produto 9999 e seu estoque; reprocessar | Pedido importado e reserva efetivada |
| CA10c | Simular pedido com cliente externo 9999 não cadastrado | `REJEITADO_CADASTRO`, identificando o cliente |
| CA10d | Cadastrar o cliente 9999 como Distribuidora de Teste | Cliente vinculado ao código externo |
| CA10e | Tentar cadastrar outro cliente com código 9999 | Duplicidade rejeitada, cadastro original preservado |
| CA10f | Reprocessar a tentativa original | Pedido importado e vinculado ao cliente cadastrado |

### CA11 — Rollback de gravação

**Procedimento:**

1. Preparar um pedido com mais de um item.
2. Simular uma falha na gravação do segundo item, por exemplo, utilizando temporariamente uma trigger de teste no Firebird.
3. Executar a importação.
4. Consultar o pedido e os itens no banco.
5. Consultar o histórico de tentativas.

**Resultado esperado:**

- Cabeçalho não permanece gravado.
- Itens não permanecem gravados.
- Reservas da operação são revertidas.
- Tentativa permanece registrada como `FALHA_GRAVACAO`.

A trigger e a exception temporárias utilizadas para o teste devem ser removidas após a execução.

### CA12 — Concorrência de reserva de estoque

O projeto possui uma rotina de teste com duas threads, `TThreadReserva`, utilizando conexões independentes com o Firebird.

**Preparação do teste:**

Produto interno: `2001`.

Deixe o estoque com:

| Campo | Valor |
|---|---:|
| QTD_FISICA | 26 |
| QTD_RESERVADA | 21 |
| Disponível | 5 |

Execute o teste de concorrência. Cada thread tenta reservar quatro unidades do mesmo produto.

**Resultado esperado:**

- Uma thread realiza a reserva de quatro unidades.
- A outra recebe estoque insuficiente para a reserva.
- Apenas uma reserva é efetivada.

**Resultado validado no ambiente de desenvolvimento:**

| Campo | Resultado |
|---|---:|
| QTD_FISICA | 26 |
| QTD_RESERVADA | 25 |
| Disponível | 1 |
| Reservas realizadas | 1 |

Consulta de conferência:

```sql
SELECT
    PRODUTO_ID,
    QTD_FISICA,
    QTD_RESERVADA,
    (QTD_FISICA - QTD_RESERVADA) AS DISPONIVEL
FROM ESTOQUE
WHERE PRODUTO_ID = 2001;
```

O teste comprova a proteção da operação de reserva sob concorrência, utilizando duas conexões independentes e atualização condicional.

### CA13 — Importação duplicada concorrente

**Procedimento:**

1. Preparar saldo suficiente para a venda.
2. Abrir duas instâncias da aplicação.
3. Tentar importar simultaneamente o mesmo número de pedido nas duas instâncias.
4. Consultar pedidos, itens, reservas e tentativas.

**Resultado esperado:**

- Uma tentativa termina como `IMPORTADO`.
- A outra termina como `JA_IMPORTADO`.
- Apenas um pedido é gravado.
- Apenas uma reserva correspondente à venda é efetivada.

### CA14 — Saída concorrente com reserva

**Preparação:**

1. Deixar cinco unidades disponíveis.
2. Abrir a tela de saída de estoque.
3. Em outra instância, realizar uma reserva de quatro unidades.
4. Na primeira instância, tentar confirmar uma saída de duas unidades.

**Resultado esperado:**

- A aplicação valida novamente o saldo no momento da confirmação.
- O disponível atualizado é uma unidade.
- A saída de duas unidades é recusada.
- A reserva de quatro unidades permanece preservada.
- Nenhuma movimentação de saída indevida é gravada.

## 7. Status dos critérios de aceite

Os critérios CA01 a CA14 foram executados e considerados concluídos durante o desenvolvimento, conforme os resultados observados e informados no processo de validação.

A evidência específica de concorrência do CA12 foi conferida diretamente no Firebird: uma reserva efetivada, 25 unidades reservadas e uma unidade disponível.

Para reproduzir os cenários, utilize sempre uma base de testes preparada com os dados iniciais correspondentes a cada critério.

## 8. Considerações finais

A solução busca preservar a integridade dos dados e do estoque em todas as etapas da integração.

Os principais cuidados de implementação estão concentrados em:

- Separação das responsabilidades.
- Validação de cadastros externos.
- Controle transacional de pedidos e reservas.
- Proteção contra duplicidade.
- Atualizações condicionais para concorrência.
- Histórico persistente de tentativas e movimentações.
- Reprocessamento sem perda de rastreabilidade.

O projeto foi desenvolvido como solução do desafio técnico SIG 2000, mantendo o enunciado original disponível em [`docs/DESAFIO_SIG2000.md`](docs/DESAFIO_SIG2000.md).