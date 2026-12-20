# Back NLW Return

API backend do Feedget, projeto desenvolvido durante o NLW Return da Rocketseat. A API recebe feedbacks enviados pelo frontend, salva cada registro em um banco SQLite e envia uma notificação por e-mail.

## O que a API faz

- Recebe feedbacks com tipo, comentário e captura de tela opcional.
- Valida a presença do tipo e do comentário e aceita screenshots com o prefixo `data:image/png;base64`.
- Persiste os feedbacks no SQLite usando Prisma.
- Envia uma notificação por e-mail usando Nodemailer e um servidor SMTP configurado.
- Disponibiliza a rota `POST /feedbacks`.

## Stack

- **Node.js 16** e **TypeScript**
- **Express** para a API HTTP e **CORS** para habilitar requisicoes cross-origin
- **Prisma ORM** com **SQLite**
- **Nodemailer** para envio de e-mail via SMTP
- **Jest** para testes
- **Docker** e **Docker Compose** para execucao em container

## Estrutura do projeto

```text
.
├── prisma/
│   ├── migrations/                 # Migrações versionadas do banco
│   └── schema.prisma               # Modelo Feedback e datasource SQLite
├── src/
│   ├── adapters/
│   │   ├── MailAdapter.ts          # Contrato para envio de e-mail
│   │   └── NodeMailer/
│   │       └── NodemailerMailAdapter.ts
│   ├── controllers/
│   │   └── FeedbackController.ts   # Camada HTTP para POST /feedbacks
│   ├── repositories/
│   │   ├── FeedbacksRepositories.ts
│   │   └── prisma/
│   │       └── PrismaFeedbackRepository.ts
│   ├── useCases/
│   │   ├── SubmitFeedbackUseCase.ts
│   │   └── SubmitFeedbackUseCase.spec.ts
│   ├── prisma.ts                   # Instância do Prisma Client
│   ├── routes.ts
│   └── server.ts
├── .env.example                    # Exemplo de configuracao local
├── docker-compose.yml
└── Dockerfile
```

O SQLite é configurado por `DATABASE_URL`. Com o valor do exemplo (`file:./dev.db`), o arquivo do banco fica em `prisma/dev.db`, relativo ao `schema.prisma`.

## Requisitos

- Node.js 16 e npm para execução local
- Docker e Docker Compose (plugin `docker compose`) para execução em container
- Credenciais de um servidor SMTP para enviar notificações (por exemplo, uma caixa de testes)

## Configuracao local

Instale as dependências e crie seu arquivo de ambiente:

```bash
npm install
cp .env.example .env
```

Preencha em `.env` o host, usuário, senha e endereço de remetente do SMTP. A configuração esperada é:

```env
DATABASE_URL="file:./dev.db"

MAIL_HOST=seu-host-smtp
MAIL_USERNAME=seu-usuario
MAIL_PASSWORD=sua-senha
MAIL_FROM_ADDRESS=suporte@example.com
```

Gere o Prisma Client e aplique as migrações no banco configurado:

```bash
npx prisma generate
npx prisma migrate deploy
```

Inicie o servidor em modo de desenvolvimento:

```bash
npm run dev
```

Por padrão, a API escuta na porta `3000`. Defina `PORT` no ambiente para usar outra porta. Para compilar e executar a versão compilada:

```bash
npm run build
npm start
```

## Docker

Crie e configure `.env` como descrito acima. Depois, construa a imagem, aplique as migrações e inicie o serviço:

```bash
docker compose build
docker compose run --rm app npx prisma migrate deploy
docker compose up
```

O Compose publica a porta `3000` e monta `prisma/` para manter o arquivo SQLite no host. A API fica disponível em `http://localhost:3000`. Para parar o serviço, use `Ctrl+C` ou execute `docker compose down`.

## Endpoint

### `POST /feedbacks`

Envia um feedback. O corpo é JSON; `screenshot` é opcional e, quando informado, deve começar com `data:image/png;base64`.

```http
POST /feedbacks
Content-Type: application/json
```

Exemplo:

```json
{
  "type": "BUG",
  "comment": "O botao de enviar nao esta funcionando.",
  "screenshot": "data:image/png;base64,iVBORw0KGgo..."
}
```

Em caso de sucesso, a resposta é `201 Created` sem corpo. Atualmente, exceções do fluxo (incluindo validação ou falha no envio de e-mail) são retornadas pelo controller como `500 Internal Server Error`, também sem corpo.

## Testes

```bash
npm test
```

Os testes do caso de uso cobrem o envio de feedback válido e as validações de tipo, comentário e formato da captura de tela.

## Decisoes tecnicas

- `SubmitFeedbackUseCase` concentra o fluxo e as validações sem depender diretamente do Express ou do Prisma.
- `FeedbacksRepository` e `MailAdapter` definem contratos para persistência e envio de e-mail; as implementações concretas ficam em `repositories/prisma` e `adapters/NodeMailer`.
- Prisma centraliza o acesso tipado ao modelo `Feedback`, com migrações versionadas. SQLite foi escolhido por ser leve e não exigir um servidor de banco separado para este projeto.
- O feedback é salvo antes da notificação por e-mail. Portanto, uma falha SMTP pode resultar em resposta `500` mesmo que o registro já tenha sido persistido.
- Screenshots são armazenadas como texto base64 no banco e podem ser incluídas no e-mail.
