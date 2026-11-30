# EcoAção — Hábitos Sustentáveis

O **EcoAção** é um aplicativo mobile desenvolvido em Flutter com o objetivo de incentivar a adoção de hábitos sustentáveis no cotidiano. A aplicação permite que os usuários acompanhem suas atividades ecológicas, monitorem seu progresso e recebam dicas relacionadas à preservação ambiental.

## Objetivo do projeto

Promover a conscientização ambiental por meio da tecnologia, incentivando pequenas mudanças de comportamento que contribuam para um estilo de vida mais sustentável.

## Funcionalidades

- **Gerenciamento de hábitos:** adicionar, concluir e remover hábitos sustentáveis.
- **Acompanhamento de progresso:** indicador visual da quantidade de hábitos concluídos.
- **Persistência de dados:** armazenamento das informações para que permaneçam disponíveis após fechar e reabrir o aplicativo.
- **Dicas sustentáveis:** segunda tela com orientações para incentivar práticas ambientalmente responsáveis.
- **Dica do dia:** apresentação de uma orientação sustentável selecionada automaticamente.

## 🛠️ Tecnologias utilizadas

- **Flutter:** framework utilizado no desenvolvimento da aplicação.
- **Dart:** linguagem de programação.
- **SharedPreferences:** armazenamento local dos dados.
- **JSON:** formato utilizado para serialização e recuperação dos hábitos.

## Persistência de dados

O aplicativo utiliza o pacote `SharedPreferences` para armazenar os hábitos localmente no dispositivo.

Os dados são convertidos para o formato JSON antes de serem salvos. Quando o aplicativo é iniciado, as informações armazenadas são recuperadas e convertidas novamente em objetos, permitindo que os hábitos e seus estados sejam preservados entre as sessões de uso.

##  Como executar o projeto

1. Instale o Flutter e configure o ambiente de desenvolvimento.
2. Clone este repositório:

   ```bash
   git clone https://github.com/marinsant/ecoacao.git
   ```

3. Acesse a pasta do projeto:

   ```bash
   cd ecoacao
   ```

4. Instale as dependências:

   ```bash
   flutter pub get
   ```

5. Execute a aplicação:

   ```bash
   flutter run
   ```

## Gerar o APK

Para gerar a versão instalável para Android, execute:

```bash
flutter build apk --release
```

O arquivo APK será gerado em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

##  Capturas de tela


## Capturas de tela

### Tela inicial
![Tela inicial do EcoAção](documentacao/imagens/01-tela-inicial.jpg)

### Adicionar hábito
![Adicionar hábito](documentacao/imagens/02-adicionar-habito.jpg)

### Hábito concluído
![Hábito concluído](documentacao/imagens/03-habito-concluido.png)

### Remover hábito
![Remover hábito](documentacao/imagens/04-remover-habito.png)

### Dicas sustentáveis
![Tela de dicas](documentacao/imagens/05-tela-dicas.jpg)

### Persistência dos dados

**Antes de fechar o aplicativo:**

![Persistência antes](documentacao/imagens/06-persistencia-antes.jpg)

**Após reabrir o aplicativo:**

![Persistência depois](documentacao/imagens/07-persistencia-depois.jpg)


##  Desenvolvedor

**Mario Andrezao**

Projeto acadêmico desenvolvido como atividade prática de desenvolvimento mobile.

##  Repositório

[GitHub — EcoAção](https://github.com/marinsant/ecoacao)
