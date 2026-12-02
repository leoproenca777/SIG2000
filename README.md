# SIG2000 — Integração de Pedidos B2B e Controle de Estoque

**Solução do desafio técnico SIG 2000 | Delphi + Firebird**

Aplicação desktop desenvolvida em Delphi para integrar pedidos de um portal B2B a um sistema ERP, relacionando clientes e produtos externos aos cadastros internos, controlando disponibilidade e reservas de estoque e mantendo histórico das operações.

A implementação prioriza integridade transacional, validação de dados, rastreabilidade, tratamento de falhas e proteção das operações de estoque.

## Documentação

- [Enunciado original do desafio técnico SIG 2000](docs/DESAFIO_SIG2000.md)
- [Estrutura do banco de dados](sql/01_estrutura.sql)
- [Carga inicial de clientes, produtos e estoque](sql/02_carga_inicial.sql)

## 1. Tecnologias utilizadas

| Tecnologia | Versão / Utilização |
|---|---|
| RAD Studio CE (Community Edition) | Ambiente de desenvolvimento Delphi |
| Object Pascal | Linguagem de programação |
| VCL | Interface gráfica desktop |
| FireDAC | Comunicação com o banco de dados |
| Firebird | 5.0.4.1812-0-windows-x64 |
| SQL Dialect 3 | Dialeto SQL |
| DummyJSON | API externa de autenticação e consulta de carrinhos |
| Git e GitHub | Versionamento |

**Ambiente utilizado no desenvolvimento:**

- IDE: RAD Studio CE (Community Edition).
- Banco de dados: Firebird 5.0.4.1812-0-windows-x64.
- Acesso ao banco: FireDAC.
- Interface: VCL.
- Linguagem: Object Pascal.

A aplicação utiliza componentes FireDAC e a biblioteca cliente do Firebird (`fbclient.dll`), compatível com a instalação utilizada.

## 2. Estrutura do projeto

O projeto está organizado por responsabilidade:

```text
SIG2000/
│
├── API/
│   ├── uAPIAuth.pas
│   └── uAPICart.pas
│
├── Forms/
│   ├── uFrmCadastroCliente.pas
│   ├── uFrmCadastroProduto.pas
│   ├── uFrmConsultaClientes.pas
│   ├── uFrmConsultaEstoque.pas
│   ├── uFrmConsultaPedidos.pas
│   ├── uFrmConsultaProdutos.pas
│   ├── uFrmEntradaEstoque.pas
│   ├── uFrmHistoricoEstoque.pas
│   └── uFrmImportacaoPedidos.pas
│
├── Models/
│   ├── uCliente.pas
│   ├── uEstoque.pas
│   ├── uImportacaoTentativa.pas
│   ├── uMovimentacaoEstoque.pas
│   ├── uPedido.pas
│   ├── uPedidoItem.pas
│   └── uProduto.pas
│
├── Repositories/
│   ├── uClienteRepository.pas
│   ├── uEstoqueRepository.pas
│   ├── uImportacaoRepository.pas
│   ├── uMovimentacaoEstoqueRepository.pas
│   ├── uPedidoRepository.pas
│   └── uProdutoRepository.pas
│
├── Services/
│   └── uImportacaoService.pas
│
├── Tests/
│   └── uTesteConcorrencia.pas
│
├── docs/
│   └── DESAFIO_SIG2000.md
│
├── sql/
│   ├── 01_estrutura.sql
│   └── 02_carga_inicial.sql
│
├── SIG2000.dpr
├── SIG2000.dproj
├── uDM.pas
├── uDM.dfm
├── uFrmPrincipal.pas
└── uFrmPrincipal.dfm
```

### Responsabilidades das camadas

**API**

- `uAPIAuth`: autenticação, armazenamento dos tokens em memória e renovação do token.
- `uAPICart`: consulta dos carrinhos na API externa e tratamento dos códigos HTTP.

**Forms**

Contém as telas VCL para importação de pedidos, cadastros, consultas, movimentações e histórico de estoque.

**Models**

Representa as entidades utilizadas pela aplicação, como cliente, produto, pedido, item, estoque, tentativa de importação e movimentação.

**Repositories**

Centraliza o acesso e a persistência dos dados no Firebird. As consultas utilizam parâmetros do FireDAC.

**Services**

`uImportacaoService` coordena o fluxo de importação, as validações, a reserva de estoque, a gravação do pedido e o registro do resultado da tentativa.

**Tests**

Contém a rotina de teste concorrente de reserva de estoque, implementada com `TThreadReserva`.

**SQL**

Contém os scripts para criação da estrutura e carga inicial do banco.

## 3. Funcionalidades implementadas

- Autenticação na API DummyJSON.
- Renovação de sessão por Refresh Token após resposta HTTP 401.
- Consulta de carrinhos pelo identificador do portal.
- Associação de clientes e produtos por códigos externos.
- Validação de cadastros antes da importação.
- Verificação de disponibilidade de estoque.
- Gravação de pedidos e itens.
- Reserva de estoque durante a importação.
- Prevenção de importação duplicada.
- Registro de tentativas e possibilidade de reprocessamento.
- Cadastro e consulta de clientes e produtos.
- Consulta de pedidos e respectivos itens.
- Consulta de estoque.
- Entradas, saídas e ajustes de estoque com justificativa.
- Histórico de movimentações.
- Tratamento de falhas de API e de gravação.
- Teste de concorrência com threads e conexões independentes.

## 4. Configuração do ambiente

### 4.1. Banco de dados

Utilize a instalação do Firebird 5.0.4.1812-0-windows-x64 e crie um banco de dados dedicado ao projeto.

Execute os scripts na seguinte ordem:

1. `sql/01_estrutura.sql`
2. `sql/02_carga_inicial.sql`

Utilize SQL Dialect 3.

A estrutura contempla as seguintes tabelas:

| Tabela | Responsabilidade |
|---|---|
| CLIENTE | Cadastro de clientes e código externo |
| PRODUTO | Cadastro de produtos e código externo |
| ESTOQUE | Quantidade física e quantidade reservada |
| PEDIDO | Cabeçalho dos pedidos importados |
| PEDIDO_ITEM | Produtos e quantidades de cada pedido |
| IMPORTACAO_TENTATIVA | Histórico de tentativas e reprocessamentos |
| MOVIMENTO_ESTOQUE | Histórico de entradas e saídas |

O script de carga inicial inclui os cadastros utilizados nos cenários de demonstração do desafio.

### 4.2. Conexão com Firebird

Configure a conexão no DataModule da aplicação (`uDM`), apontando para o arquivo do banco criado localmente.

Confira os parâmetros:

- Driver: Firebird.
- Database: caminho do arquivo `.FDB`.
- User: usuário do banco.
- Password: senha configurada no ambiente.
- ClientLibrary: biblioteca cliente compatível, quando necessária.

Não versione credenciais pessoais ou senhas de produção.

### 4.3. API DummyJSON

A integração utiliza os seguintes endpoints:

| Operação | Endpoint |
|---|---|
| Autenticação | `POST https://dummyjson.com/auth/login` |
| Consulta de carrinho | `GET https://dummyjson.com/auth/carts/{id}` |
| Renovação do token | `POST https://dummyjson.com/auth/refresh` |

A autenticação utiliza as credenciais de demonstração definidas no código de integração.

A API é externa ao projeto; portanto, sua disponibilidade depende do serviço DummyJSON.

### 4.4. Compilação e execução

1. Instale o RAD Studio CE (Community Edition).
2. Instale o Firebird 5.0.4.1812-0-windows-x64.
3. Crie o banco e execute os dois scripts SQL.
4. Configure a conexão no DataModule.
5. Confira a disponibilidade da `fbclient.dll`.
6. Abra `SIG2000.dproj` no RAD Studio.
7. Compile e execute a aplicação.

## 5. Regras de negócio e integridade

### 5.1. Cálculo do estoque disponível

O saldo disponível é calculado por:

`Disponível = QTD_FISICA - QTD_RESERVADA`

A reserva não reduz o estoque físico. Ela compromete parte do saldo disponível para pedidos.

Uma saída manual só pode ocorrer quando houver saldo disponível suficiente.

### 5.2. Importação transacional

A gravação do pedido, dos itens e das reservas ocorre dentro de uma mesma transação.

O fluxo principal de `TImportacaoService.ImportarCarrinho` é:

1. Registrar a tentativa de importação.
2. Verificar se o pedido já foi importado.
3. Autenticar na API, quando aplicável.
4. Consultar o carrinho.
5. Validar o cliente.
6. Validar os produtos.
7. Verificar a disponibilidade do estoque.
8. Montar o pedido e seus itens.
9. Iniciar a transação.
10. Reservar o estoque e gravar o pedido e os itens.
11. Confirmar a transação ou executar rollback.
12. Finalizar a tentativa com o resultado correspondente.

Se ocorrer uma falha durante a gravação ou reserva, a transação é revertida para evitar pedidos incompletos e reservas parciais.

O histórico da tentativa é mantido para permitir análise e reprocessamento.

### 5.3. Prevenção de duplicidade

A aplicação consulta previamente a existência do código do pedido no portal.

Além dessa validação, a coluna `PEDIDO.COD_PORTAL` possui restrição `UNIQUE` no banco, impedindo a persistência de dois pedidos com o mesmo código externo.

### 5.4. Proteção de estoque sob concorrência

A reserva utiliza uma atualização condicional no banco:

```sql
UPDATE ESTOQUE
SET QTD_RESERVADA = QTD_RESERVADA + :QUANTIDADE
WHERE PRODUTO_ID = :PRODUTO_ID
  AND (QTD_FISICA - QTD_RESERVADA) >= :QUANTIDADE;
```

A quantidade reservada somente é atualizada quando existe saldo disponível suficiente no momento da operação.

A saída de estoque também utiliza atualização condicional, respeitando a quantidade reservada e verificando as linhas afetadas.

Essas validações são executadas no banco de dados, e não dependem apenas do saldo que estava exibido na interface.

## 6. Testes e critérios de aceite

Os procedimentos abaixo descrevem como reproduzir os principais cenários do desafio. Para cada execução, utilize uma base de testes preparada com os dados iniciais correspondentes.

### CA01–CA07 — Importação, estoque e persistência

| Critério | Procedimento | Resultado esperado |
|---|---|---|
| CA01 | Importar um pedido válido do portal | Pedido e itens gravados, com reserva correspondente |
| CA02 | Registrar uma entrada de estoque | Quantidade física atualizada e movimentação registrada |
| CA03 | Importar pedido com estoque disponível | Reserva atualizada sem reduzir a quantidade física |
| CA04 | Consultar pedidos importados | Cabeçalhos e informações dos pedidos disponíveis para consulta |
| CA05 | Tentar importar novamente um pedido já importado | Tentativa finalizada como `JA_IMPORTADO`, sem duplicar o pedido |
| CA06 | Realizar saída com saldo disponível e depois tentar exceder o saldo | Saída permitida quando há disponibilidade; operação excedente recusada |
| CA07 | Fechar e reabrir a aplicação | Pedidos, saldos, movimentações e tentativas permanecem persistidos |

### CA08–CA09 — Autenticação e falhas da API

| Critério | Procedimento | Resultado esperado |
|---|---|---|
| CA08 | Receber HTTP 401 durante a consulta | Renovar o token e repetir a consulta |
| CA08 | Simular falha na renovação | Interromper a consulta sem importar o pedido |
| CA09 | Consultar um carrinho inexistente, com HTTP 404 | Registrar tentativa como `NAO_ENCONTRADO` |
| CA09 | Simular indisponibilidade da API, com HTTP 503 | Registrar tentativa como `FALHA_API` |

**Observação técnica sobre CA08:** o código implementa a renovação e a repetição da consulta após HTTP 401. A classificação específica da falha de renovação deve ser conferida no fluxo de retorno da integração antes de considerar comprovado o status `FALHA_AUTENTICACAO` em todos os cenários.

### CA10a–CA10f — Cadastro e reprocessamento

| Critério | Procedimento | Resultado esperado |
|---|---|---|
| CA10a | Importar pedido com produto externo 9999 não cadastrado | Rejeição por cadastro, sem gravar pedido ou reserva |
| CA10b | Cadastrar o produto 9999 e seu estoque; reprocessar | Pedido importado e estoque reservado |
| CA10c | Simular pedido com cliente externo 9999 não cadastrado | Rejeição identificando o cliente |
| CA10d | Cadastrar o cliente externo 9999 | Cliente vinculado ao código externo |
| CA10e | Tentar cadastrar outro cliente com o mesmo código externo | Duplicidade rejeitada |
| CA10f | Reprocessar a tentativa original | Pedido processado após a regularização do cadastro |

### CA11 — Rollback em falha de gravação

**Procedimento utilizado no teste:**

1. Preparar um pedido com mais de um item.
2. Criar temporariamente uma exception e uma trigger no Firebird para provocar falha na gravação do segundo item.
3. Executar a importação.
4. Consultar o pedido e os itens no banco.
5. Consultar o histórico de tentativas.
6. Remover a trigger e a exception de teste.

**Resultado observado:**

- A gravação foi interrompida durante a inclusão dos itens.
- O cabeçalho do pedido não permaneceu gravado.
- A tentativa foi registrada como `FALHA_GRAVACAO`.
- A operação transacional foi revertida.

A trigger e a exception utilizadas exclusivamente para simular a falha foram removidas após o teste.

### CA12 — Concorrência de reserva de estoque

O projeto contém a classe `TThreadReserva`, localizada em `Tests/uTesteConcorrencia.pas`.

Cada thread utiliza sua própria conexão com o Firebird. Um evento sincroniza o início das operações para aproximar as tentativas de reserva.

**Preparação do cenário:**

Produto interno: `2001`.

Saldo inicial utilizado:

| Campo | Valor |
|---|---:|
| QTD_FISICA | 26 |
| QTD_RESERVADA | 21 |
| Disponível | 5 |

As duas threads tentam reservar quatro unidades simultaneamente.

**Resultado esperado:**

- Uma thread consegue reservar quatro unidades.
- A outra não consegue reservar, pois o saldo restante é insuficiente.
- Não ocorre reserva acima do estoque físico.

**Resultado validado no ambiente de desenvolvimento:**

| Campo | Resultado |
|---|---:|
| QTD_FISICA | 26 |
| QTD_RESERVADA | 25 |
| Disponível | 1 |
| Reservas realizadas | 1 |

Consulta utilizada para conferência:

```sql
SELECT
    PRODUTO_ID,
    QTD_FISICA,
    QTD_RESERVADA,
    (QTD_FISICA - QTD_RESERVADA) AS DISPONIVEL
FROM ESTOQUE
WHERE PRODUTO_ID = 2001;
```

O resultado confirma que somente uma das duas reservas concorrentes foi efetivada.

### CA13 — Importação concorrente do mesmo pedido

**Procedimento:**

1. Preparar um pedido ainda não importado e com estoque suficiente.
2. Abrir duas instâncias da aplicação.
3. Tentar importar simultaneamente o mesmo código de pedido nas duas instâncias.
4. Consultar `PEDIDO`, `PEDIDO_ITEM`, `ESTOQUE` e `IMPORTACAO_TENTATIVA`.

**Resultado validado no ambiente de desenvolvimento:**

- Apenas um pedido permaneceu gravado para o código do portal testado.
- Uma tentativa foi finalizada como `IMPORTADO`.
- A outra tentativa foi finalizada como `JA_IMPORTADO`.
- Não houve duplicação do pedido.

A restrição `UNIQUE` de `PEDIDO.COD_PORTAL` protege a persistência contra duplicidade, enquanto o tratamento da colisão no fluxo de importação identifica a tentativa concorrente como pedido já importado.

### CA14 — Saída concorrente com reserva de estoque

**Preparação:**

1. Deixar cinco unidades disponíveis.
2. Abrir a tela de saída de estoque.
3. Em outra instância, realizar uma reserva de quatro unidades.
4. Na primeira instância, tentar confirmar uma saída de duas unidades.

**Resultado esperado:**

- O saldo disponível atualizado deve ser considerado.
- A saída de duas unidades deve ser recusada, pois resta apenas uma unidade disponível.
- A reserva de quatro unidades deve permanecer preservada.
- Nenhuma movimentação de saída indevida deve ser gravada.

A implementação de `SaidaEstoque`, em `uEstoqueRepository`, utiliza transação, consulta do saldo e `UPDATE` condicional com verificação de `RowsAffected`, além do registro da movimentação.

## 7. Status dos critérios de aceite

Durante o desenvolvimento, os critérios CA01 a CA14 foram executados e considerados concluídos conforme os resultados observados e informados nos testes.

Entre os resultados documentados, destaca-se o CA12, validado diretamente no Firebird com duas threads concorrentes: uma reserva efetivada, 25 unidades reservadas e uma unidade disponível.

O CA13 também foi validado com duas importações simultâneas do mesmo pedido, resultando em apenas um pedido gravado, uma tentativa `IMPORTADO` e outra `JA_IMPORTADO`.

Os procedimentos do CA14 estão descritos para reprodução e conferência do comportamento de saída concorrente.

## 8. Considerações finais

O SIG2000 foi desenvolvido como solução para o desafio técnico de integração de pedidos B2B e controle de estoque.

A implementação contempla:

- Separação de responsabilidades entre interface, serviços, integração e persistência.
- Uso de repositórios para centralizar operações no banco.
- Validação de clientes e produtos externos.
- Controle transacional na importação de pedidos.
- Reserva de estoque com atualização condicional.
- Prevenção de duplicidade por validação e restrição no banco.
- Histórico de tentativas e movimentações.
- Operações de estoque com justificativa e proteção contra consumo de quantidades reservadas.
- Testes de concorrência com conexões independentes.

O enunciado original do desafio permanece disponível em [`docs/DESAFIO_SIG2000.md`](docs/DESAFIO_SIG2000.md).