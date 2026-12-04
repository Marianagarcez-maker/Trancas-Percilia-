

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
1. Baixe o driver **MySQL Connector/J** (`mysql-connector-j-x.x.x.jar`) em https://dev.mysql.com/downloads/connector/j/
2. Coloque o projeto numa pasta dentro de `webapps` do Tomcat (ex.: `webapps/trancas`) com esta estrutura:
   ```
   trancas/
   ├── index.html
   ├── arquivo.css
   ├── grava.jsp
   ├── Imagens/
   └── WEB-INF/
       └── lib/
           └── mysql-connector-j-x.x.x.jar
   ```
3. Inicie o Tomcat e acesse http://localhost:8080/trancas/

### 4. Ver os envios
```sql
SELECT * FROM trancas_percilia.interesses ORDER BY data_envio DESC;
```
