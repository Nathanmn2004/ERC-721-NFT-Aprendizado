# Meu NFT

Contrato ERC-721 desenvolvido com **Foundry** e Solidity `0.8.24`. O projeto cria uma coleção chamada `Meu NFT`, com símbolo `MNFT`, e permite que o proprietário do contrato faça mint de tokens para qualquer endereço.

Cada token recebe uma URI de metadados no momento do mint. A URI pode apontar, por exemplo, para um arquivo hospedado no IPFS:

```text
ipfs://<CID>/0.json
```

## Como funciona

1. O script `DeployMeuNFT.s.sol` lê `PRIVATE_KEY` do ambiente.
2. O endereço correspondente à chave é usado como proprietário inicial do contrato.
3. O contrato `MeuNFT` é implantado com nome `Meu NFT`, símbolo `MNFT` e contador inicial `0`.
4. O proprietário chama `safeMint(recipient, metadataURI)`.
5. O contrato usa o próximo ID disponível, faz o mint seguro para `recipient` e grava a URI do token.
6. O próximo token começa sempre no ID `0` e o contador é incrementado a cada mint.
7. Depois do mint, o proprietário do token pode transferi-lo normalmente pelas funções padrão do ERC-721.

A função `safeMint` é protegida por `onlyOwner`; endereços que não sejam o proprietário não podem criar tokens. O contrato usa `ERC721URIStorage` e `Ownable` da OpenZeppelin.

## Estrutura do projeto

```text
src/MeuNFT.sol                 Contrato ERC-721
script/DeployMeuNFT.s.sol      Script de implantação
test/MeuNFT.t.sol              Testes do contrato
metadata/0.json                Exemplo de metadados
foundry.toml                   Configuração do Foundry
```

## Pré-requisitos

- [Foundry](https://book.getfoundry.sh/getting-started/installation) instalado (`forge`, `cast` e `anvil` disponíveis no PATH).
- Git, para inicializar as dependências em `lib/`.
- Uma chave privada de desenvolvimento e uma URL RPC quando o deploy for feito em uma rede externa.

Confirme a instalação:

```powershell
forge --version
cast --version
anvil --version
```

## Instalação

Clone o repositório e inicialize os submódulos usados pelo projeto:

```powershell
git submodule update --init --recursive
```

Se o projeto tiver sido criado sem os submódulos, as dependências também podem ser instaladas com:

```powershell
forge install foundry-rs/forge-std
forge install OpenZeppelin/openzeppelin-contracts
```

O arquivo `foundry.toml` configura `src` como diretório dos contratos, `out` como saída da compilação, `lib` como diretório de bibliotecas e o compilador Solidity `0.8.24`, com optimizer habilitado.

## Compilar, formatar e testar

Compile os contratos:

```powershell
forge build
```

Execute todos os testes:

```powershell
forge test
```

Para ver mais detalhes e o consumo de gas:

```powershell
forge test -vvv
```

Formate os arquivos Solidity e valide o formato sem alterar arquivos:

```powershell
forge fmt
forge fmt --check
```

Os testes cobrem as informações da coleção, mint pelo proprietário, bloqueio de mint por terceiros, transferência e incremento dos IDs.

## Execução local ponta a ponta

### 1. Inicie uma blockchain local

Abra um terminal e execute:

```powershell
anvil
```

O Anvil exibirá contas de teste, chaves privadas e a RPC local, normalmente `http://127.0.0.1:8545`. Use apenas as chaves fornecidas pelo Anvil em desenvolvimento local.

### 2. Configure a chave do deploy

Em outro terminal, defina a chave de uma conta do Anvil:

```powershell
$env:PRIVATE_KEY = "0x..."
```

Também é possível manter essa variável em um arquivo `.env` local. Esse arquivo não deve ser versionado. Nunca use a chave de uma carteira real em um repositório ou em comandos compartilhados.

### 3. Faça o deploy

O `--broadcast` envia a transação para a rede indicada. Sem ele, o Foundry executa apenas uma simulação:

```powershell
forge script script/DeployMeuNFT.s.sol:DeployMeuNFT `
  --rpc-url http://127.0.0.1:8545 `
  --broadcast
```

O endereço do contrato implantado pode ser consultado no arquivo gerado em `broadcast/` ou no resultado exibido pelo Foundry.

### 4. Consulte o contrato

Defina o endereço retornado no deploy:

```powershell
$env:NFT_ADDRESS = "0x..."
```

Consulte nome, símbolo, proprietário e próximo ID:

```powershell
cast call $env:NFT_ADDRESS "name()(string)" --rpc-url http://127.0.0.1:8545
cast call $env:NFT_ADDRESS "symbol()(string)" --rpc-url http://127.0.0.1:8545
cast call $env:NFT_ADDRESS "owner()(address)" --rpc-url http://127.0.0.1:8545
cast call $env:NFT_ADDRESS "nextTokenId()(uint256)" --rpc-url http://127.0.0.1:8545
```

### 5. Faça o mint

O endereço usado no deploy é o proprietário e precisa assinar a transação. O destinatário pode ser outra conta do Anvil:

```powershell
$env:RECIPIENT = "0x..."

cast send $env:NFT_ADDRESS `
  "safeMint(address,string)" $env:RECIPIENT "ipfs://<CID>/0.json" `
  --private-key $env:PRIVATE_KEY `
  --rpc-url http://127.0.0.1:8545
```

Depois do primeiro mint, o token terá ID `0`:

```powershell
cast call $env:NFT_ADDRESS "ownerOf(uint256)(address)" 0 --rpc-url http://127.0.0.1:8545
cast call $env:NFT_ADDRESS "tokenURI(uint256)(string)" 0 --rpc-url http://127.0.0.1:8545
```

## Deploy em uma rede externa

Defina a chave e a URL RPC da rede escolhida. A chave deve pertencer à conta que será a proprietária do contrato e precisa ter saldo para pagar gas:

```powershell
$env:PRIVATE_KEY = "0x..."
$env:RPC_URL = "https://..."
```

Simule primeiro:

```powershell
forge script script/DeployMeuNFT.s.sol:DeployMeuNFT --rpc-url $env:RPC_URL
```

Se a simulação estiver correta, envie a transação:

```powershell
forge script script/DeployMeuNFT.s.sol:DeployMeuNFT `
  --rpc-url $env:RPC_URL `
  --broadcast
```

Para verificar o contrato em um explorador compatível, são necessários o endereço do contrato, a chave da API do explorador e os parâmetros adequados à rede. A verificação é opcional e depende do suporte da rede:

```powershell
forge verify-contract <CONTRACT_ADDRESS> `
  src/MeuNFT.sol:MeuNFT `
  --chain-id <CHAIN_ID> `
  --rpc-url $env:RPC_URL `
  --etherscan-api-key $env:ETHERSCAN_API_KEY
```

## Comandos úteis do Foundry

```powershell
forge --help       # comandos de compilação, teste, script e verificação
cast --help        # leitura e envio de transações para contratos
anvil --help       # opções da blockchain local
forge snapshot     # gera um snapshot de consumo de gas
```

## Licença

O contrato utiliza a licença MIT, conforme declarado em `src/MeuNFT.sol`.
