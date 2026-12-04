<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    // ===== CONFIGURAÇÃO DO BANCO =====
    // No seu computador: usa o MySQL local, com o usuário criado pelo banco/banco.sql.
    // Na internet (Render): usa as variáveis DB_HOST, DB_PORT, DB_NAME, DB_USER e DB_PASS
    // configuradas no painel do Render, apontando para o MySQL da Aiven.
    String url, usuario, senha;
    String dbHost = System.getenv("DB_HOST");
    if (dbHost != null && !dbHost.trim().isEmpty()) {
        String dbPort = System.getenv("DB_PORT") != null ? System.getenv("DB_PORT").trim() : "3306";
        String dbName = System.getenv("DB_NAME") != null ? System.getenv("DB_NAME").trim() : "defaultdb";
        url     = "jdbc:mysql://" + dbHost.trim() + ":" + dbPort + "/" + dbName
                + "?sslMode=REQUIRED&serverTimezone=America/Sao_Paulo&characterEncoding=UTF-8";
        usuario = System.getenv("DB_USER") != null ? System.getenv("DB_USER").trim() : "";
        senha   = System.getenv("DB_PASS") != null ? System.getenv("DB_PASS").trim() : "";
    } else {
        url     = "jdbc:mysql://localhost:3306/trancas_percilia?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Sao_Paulo&characterEncoding=UTF-8";
        usuario = "trancas";
        senha   = "trancas123";
    }
    // ==================================

    request.setCharacterEncoding("UTF-8");

    // Só aceita envio pelo formulário (POST)
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("index.html#contato");
        return;
    }

    String nome     = request.getParameter("nome");
    String telefone = request.getParameter("telefone");
    String modelo   = request.getParameter("modelo");
    String obs      = request.getParameter("obs");

    nome     = (nome == null)     ? "" : nome.trim();
    telefone = (telefone == null) ? "" : telefone.trim();
    modelo   = (modelo == null)   ? "" : modelo.trim();
    obs      = (obs == null)      ? "" : obs.trim();

    // Validação no servidor (não confia só no navegador)
    String digitos = telefone.replaceAll("\\D", "");
    // Se vier com o código do Brasil (+55) na frente, tira
    if (digitos.length() >= 12 && digitos.startsWith("55")) digitos = digitos.substring(2);
    String erro = null;
    if (nome.isEmpty() || nome.length() > 100)          erro = "Informe seu nome (até 100 caracteres).";
    else if (digitos.length() < 10 || digitos.length() > 11) erro = "Telefone inválido. Use DDD + número, ex: (11) 99999-9999.";
    else if (modelo.isEmpty() || modelo.length() > 50)  erro = "Escolha um modelo de trança.";
    else if (obs.length() > 500)                        erro = "As observações podem ter no máximo 500 caracteres.";

    // Grava o telefone sempre no mesmo formato: (11) 99999-9999 ou (11) 3333-4444
    if (erro == null) {
        String ddd = digitos.substring(0, 2);
        String num = digitos.substring(2);
        int meio = num.length() - 4;
        telefone = "(" + ddd + ") " + num.substring(0, meio) + "-" + num.substring(meio);
    }

    boolean gravou = false;
    if (erro == null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection con = DriverManager.getConnection(url, usuario, senha)) {
                // Cria a tabela se ainda não existir (útil no banco novo da internet)
                if (dbHost != null && !dbHost.trim().isEmpty()) {
                    try (Statement st = con.createStatement()) {
                        st.execute("CREATE TABLE IF NOT EXISTS interesses ("
                            + "id INT AUTO_INCREMENT PRIMARY KEY, "
                            + "nome VARCHAR(100) NOT NULL, "
                            + "telefone VARCHAR(20) NOT NULL, "
                            + "modelo VARCHAR(50) NOT NULL, "
                            + "obs VARCHAR(500), "
                            + "data_envio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP)");
                    }
                }
                try (PreparedStatement ps = con.prepareStatement(
                     "INSERT INTO interesses (nome, telefone, modelo, obs) VALUES (?, ?, ?, ?)")) {
                    ps.setString(1, nome);
                    ps.setString(2, telefone);
                    ps.setString(3, modelo);
                    ps.setString(4, obs.isEmpty() ? null : obs);
                    ps.executeUpdate();
                    gravou = true;
                }
            }
        } catch (Exception e) {
            application.log("Erro ao gravar interesse", e);
            erro = "Não foi possível enviar agora. Tente novamente mais tarde.";
        }
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TRANÇAS PERCILIA</title>
    <link rel="stylesheet" href="arquivo.css">
</head>
<body>
    <section class="formulario">
        <div class="form-lado">
            <% if (gravou) { %>
                <span class="form-eyebrow">TUDO CERTO!</span>
                <h2>Recebemos seu interesse</h2>
                <p>Obrigada! Em breve entraremos em contato pelo WhatsApp.</p>
            <% } else { %>
                <span class="form-eyebrow">OPS!</span>
                <h2>Algo deu errado</h2>
                <p><%= erro %></p>
            <% } %>
            <p><a href="index.html" class="botao">Voltar ao site</a></p>
        </div>
    </section>
</body>
</html>
