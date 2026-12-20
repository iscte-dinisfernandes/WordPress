# WordPress (Docker Compose)

Projeto individual da Ficha Laboratorial nº 6 de Engenharia de Software (ISCTE-IUL).

## Acesso Local

| Serviço    | URL                          |
| ---------- | ---------------------------- |
| WordPress  | http://localhost (porta 80)  |
| Admin WP   | http://localhost/wp-admin/   |
| phpMyAdmin | http://localhost:8081/       |

## Credenciais `wp-admin`

> **Por preencher após a instalação do WordPress:**
- **Utilizador:** `<UTILIZADOR_WP_ADMIN>`
- **Password:** `<PASSWORD_WP_ADMIN>`

## Estrutura do Repositório

```
WordPress/
|-- docker-compose.yml
|-- db/
|   `-- backup.sql   <- dump da base de dados MySQL
|-- wp-content/      <- temas, plugins e uploads
`-- README.md        <- porta, utilizador e password do wp-admin
```

## Como executar

1. Criar um ficheiro `.env` na raiz com:
   ```env
   MYSQL_ROOT_PASSWORD=<root_password>
   MYSQL_USER=<wp_user>
   MYSQL_PASSWORD=<wp_password>
   ```
2. Iniciar os contentores:
   ```bash
   docker compose up -d
   ```
3. Para exportar a base de dados após criar o site:
   ```bash
   docker compose exec -T db mysqldump -uroot -p<MYSQL_ROOT_PASSWORD> --single-transaction --set-gtid-purged=OFF wordpress > db/backup.sql
   ```
4. Para copiar a pasta `wp-content` (se necessário):
   ```bash
   docker cp <ID_contentor_wordpress>:/var/www/html/wp-content ./wp-content
   ```
