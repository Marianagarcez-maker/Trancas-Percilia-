

## Banco de dados do formulário (JSP + MySQL)

O formulário de contato (`index.html`) envia os dados para `grava.jsp`, que grava na tabela `interesses` do MySQL.

### 1. Criar o banco
No MySQL Workbench, abra e execute `banco/banco.sql`, ou pela linha de comando:

```
mysql -u root -p < banco/banco.sql
```

### 2. Usuário do banco
O script já cria o usuário `trancas` (senha `trancas123`), que é o que o `grava.jsp` usa. Não precisa mexer em nada.

### 3. Rodar no Tomcat
1. O driver do MySQL já vem no projeto, em `WEB-INF/lib/`.
2. Coloque o projeto numa pasta dentro de `webapps` do Tomcat (ex.: `webapps/trancas`) com esta estrutura:
   ```
   trancas/
   ├── index.html
   ├── arquivo.css
   ├── grava.jsp
   ├── Imagens/
   └── WEB-INF/
       └── lib/
           └── mysql-connector-j-8.4.0.jar
   ```
3. Inicie o Tomcat e acesse http://localhost:8080/trancas/

### 4. Ver os envios
```sql
SELECT * FROM trancas_percilia.interesses ORDER BY data_envio DESC;
```

## Publicar na internet (Render + Aiven)

O mesmo projeto roda na internet sem mudar código:

- **Aiven** (plano Free): hospeda o MySQL. A tabela `interesses` é criada sozinha no primeiro envio do formulário.
- **Render** (plano Free): roda o Tomcat usando o `Dockerfile` do projeto.

No Render, em **Environment**, cadastre as variáveis com os dados da Aiven:

| Variável  | Valor (da página do serviço na Aiven) |
|-----------|----------------------------------------|
| `DB_HOST` | Host                                   |
| `DB_PORT` | Port                                   |
| `DB_NAME` | Database name (normalmente `defaultdb`) |
| `DB_USER` | User (normalmente `avnadmin`)          |
| `DB_PASS` | Password                               |

Sem essas variáveis, o `grava.jsp` usa o MySQL local (`localhost`), como no seu computador.
