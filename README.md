# Back NLW Return

API backend do projeto Feedget, criada durante o evento NLW Return da Rocketseat. Ela recebe feedbacks enviados pelo frontend, persiste os dados no SQLite e envia uma notificacao por e-mail.

## Funcionalidades

- Recebe feedbacks do tipo, comentario e captura de tela opcional.
- Valida o tipo e o comentario.
- Aceita screenshots somente no formato `data:image/png;base64,...`.
- Persiste os feedbacks em um banco SQLite com Prisma.
- Envia o feedback por e-mail utilizando Nodemailer.
- Expoe o endpoint `POST /feedbacks`.

## Tecnologias

- Node.js
- TypeScript
- Express
- Prisma ORM
- SQLite
- Nodemailer
- Jest
- Docker e Docker Compose

## Estrutura

- `src/controllers`: recebe as requisicoes HTTP e monta a resposta.
- `src/useCases`: contem as regras de validacao e o fluxo de envio do feedback.
- `src/repositories`: define o contrato e a implementacao de persistencia.
- `src/adapters`: define e implementa o envio de e-mail.
- `src/prisma.ts`: instancia compartilhada do Prisma Client.
- `prisma/schema.prisma`: modelo e configuracao do banco.
- `prisma/dev.db`: banco SQLite utilizado pela aplicacao.
- `prisma/migrations`: historico das alteracoes do banco.

## Pre-requisitos

- Node.js 16 ou superior
- npm
- Conta SMTP, como Mailtrap, para envio real de e-mails

## Configuracao

Copie o arquivo de exemplo e configure as variaveis:

```bash
cp .env.example .env
```

Exemplo:

```env
DATABASE_URL="file:./dev.db"

MAIL_HOST=sandbox.smtp.mailtrap.io
MAIL_USERNAME=seu_usuario
MAIL_PASSWORD=sua_senha
MAIL_FROM_ADDRESS=suporte@example.com
```

`DATABASE_URL` usa um caminho relativo ao diretório `prisma`, portanto `file:./dev.db` aponta para `prisma/dev.db`.

## Instalacao e execucao local

```bash
npm install
npx prisma generate
npm run build
npm start
```

O servidor usa a porta `3000` por padrao. Para alterar a porta, defina `PORT` no ambiente.

Antes de iniciar em um banco novo, aplique as migracoes:

```bash
npx prisma migrate deploy
```

Em desenvolvimento, a seguinte aplicacao gera e observa alteracoes de TypeScript:

```bash
npm run dev
```

## Docker

```bash
docker compose up --build
```

A aplicacao sera exposta em `http://localhost:3000`.

## Endpoint

### Criar feedback

```http
POST /feedbacks
Content-Type: application/json
```

Exemplo de corpo:

```json
{
  "type": "BUG",
  "comment": "O botao de enviar nao esta funcionando.",
  "screenshot": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUg..."
}
```

Resposta de sucesso:

```http
HTTP/1.1 201 Created
```

Erros de validacao ou falhas internas sao devolvidos como `500`.

## Testes

```bash
npm test
```

Os testes cobrem o envio de feedback valido e as validacoes de tipo, comentario e formato da captura de tela.

## Decisoes arquiteturais

- O projeto separa regras de negocio, persistencia e envio de e-mail com interfaces e adaptadores.
- `SubmitFeedbackUseCase` concentra as validacoes e nao depende diretamente de Express, Prisma ou Nodemailer.
- Prisma foi escolhido para mapear o modelo de `Feedback` com tipagem gerada e migracoes versionadas.
- SQLite foi mantido pela simplicidade e portabilidade; o banco do projeto fica em `prisma/dev.db`.
- Nodemailer foi isolado em um adaptador, permitindo substituir o provedor ou o transportador sem alterar o caso de uso.
- Screenshots sao armazenadas como strings em formato base64 e validadas antes da persistencia.
- Em caso de erro no caso de uso, o controller evita expor detalhes da falha ao cliente e retorna status `500`.
