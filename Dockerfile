# Imagem usada pelo Render para publicar o site na internet (Tomcat + Java)
FROM tomcat:10.1-jdk17-temurin

# O site vira a página principal do Tomcat (endereço raiz "/")
RUN rm -rf /usr/local/tomcat/webapps/*
COPY index.html arquivo.css grava.jsp /usr/local/tomcat/webapps/ROOT/
COPY Imagens /usr/local/tomcat/webapps/ROOT/Imagens
COPY WEB-INF /usr/local/tomcat/webapps/ROOT/WEB-INF

# O Render informa a porta pela variável PORT
CMD sed -i "s/port=\"8080\"/port=\"${PORT:-8080}\"/" /usr/local/tomcat/conf/server.xml && catalina.sh run
