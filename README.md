# WordPress — Ficha Laboratorial 6 (Engenharia de Software)

Projeto individual para distribuição e operação de uma instância WordPress com Docker Compose.

## Serviços

| Serviço | URL local | Credencial inicial |
|---|---|---|
| WordPress | http://localhost | Criar durante a instalação |
| Administração WordPress | http://localhost/wp-admin/ | Utilizador/password definidos na instalação |
| phpMyAdmin | http://localhost:8081 | Utilizador `root` e password `MYSQL_ROOT_PASSWORD` |

## Arranque rápido

1. Instalar e iniciar Docker Desktop.
2. Criar uma cópia local de `.env.example` com o nome `.env`.
3. Definir passwords locais no `.env` (o ficheiro real está ignorado pelo Git).
4. Na pasta do projeto, executar:

```powershell
docker compose up -d
docker compose ps
```

5. Abrir http://localhost e concluir a instalação em português.
6. Criar o site com o CV pessoal.
7. Guardar as credenciais do administrador nesta documentação antes da entrega.

## Exportação pedida no guião

Depois de o WordPress estar instalado e o site criado:

```powershell
New-Item -ItemType Directory -Force db, wp-content | Out-Null
docker compose exec -T db sh -c 'exec mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --single-transaction --set-gtid-purged=OFF wordpress' > db/backup.sql
```

A pasta `wp-content` está montada como volume local em `./wp-content`. Os temas, plugins e uploads criados pelo WordPress ficam diretamente nessa pasta. Confirma que contém os ficheiros antes do commit.

## Estrutura a entregar

```
WordPress/
|-- .env.example
|-- .gitignore
|-- docker-compose.yml
|-- db/
|   |-- .gitkeep
|   `-- backup.sql
|-- wp-content/
|   |-- .gitkeep
|   `-- temas, plugins e uploads
`-- README.md
```

## Credenciais de administrador

Preencher apenas depois da instalação local:

- **URL:** http://localhost/wp-admin/
- **Utilizador:** `dinis-admin`
- **Password:** A PREENCHER

**Segurança:** nunca fazer commit do ficheiro `.env`, passwords MySQL reais ou tokens. O `.env.example` contém apenas valores exemplificativos.
