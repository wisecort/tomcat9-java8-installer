# tomcat9-installer

> Desenvolvido por **Matheus Miguel Corteletti Salles Ribeiro**

Pacote portável para instalação do Apache Tomcat 9 com Java 8 e driver MSSQL em ambientes Linux. Permite instalar múltiplas instâncias no mesmo servidor com nomes diferentes, sem risco de sobrescrever instalações existentes.

## Versões incluídas

| Componente | Versão |
|---|---|
| Apache Tomcat | 9.0.115 |
| Java (Oracle JDK) | 1.8.0_202 (Java 8) |
| Driver MSSQL JDBC | mssql-jdbc-13.2.0.jre8 |

## Estrutura do pacote

```
tomcat9/
├── bin/
├── conf/
├── lib/
│   └── mssql-jdbc-13.2.0.jre8.jar
├── logs/
├── temp/
├── webapps/
├── work/
├── jdk1.8.0_202/
└── .install-service
```

## Pré-requisitos

- Linux (RHEL / Oracle Linux / CentOS 7+)
- Acesso root ou sudo
- systemd

## Como usar

### 1. Transferir o pacote para o servidor

```bash
scp tomcat9.zip usuario@servidor:/home/usuario/
```

### 2. Extrair o pacote

```bash
unzip tomcat9.zip
```

### 3. Executar o instalador

```bash
bash tomcat9/install-service.sh
```

### 4. Informar o nome da instância

O script irá perguntar o nome da instância interativamente:

```
=============================================
   Instalação do Apache Tomcat 9 + Java 8
=============================================

  Versões incluídas neste pacote:
  - Apache Tomcat : 9.0.115
  - Java (JDK)    : 1.8.0_202 (Java 8)
  - Driver MSSQL  : mssql-jdbc-13.2.0.jre8
=============================================

  Exemplos de nome: tomcat9, tomcat, tomcat-sistema

Digite o nome para esta instância do Tomcat: tomcat9
```

## O que o instalador faz

1. Valida se o nome informado já existe como pasta em `/opt/` ou como serviço no systemd — se sim, **aborta** sem fazer nenhuma alteração
2. Exibe um resumo e pede confirmação antes de prosseguir
3. Cria o usuário `tomcat` no sistema, caso não exista
4. Copia os arquivos para `/opt/<nome-informado>/`
5. Ajusta as permissões de todos os arquivos e diretórios
6. Cria o arquivo de serviço em `/etc/systemd/system/<nome-informado>.service`
7. Habilita e inicia o serviço automaticamente

## Múltiplas instâncias no mesmo servidor

É possível instalar mais de uma instância desde que cada uma use um nome diferente:

```bash
# Primeira instância
bash tomcat9/install-service.sh
# → Nome: tomcat9

# Segunda instância (extrair o zip novamente)
bash tomcat9/install-service.sh
# → Nome: tomcat-sistema
```

Cada instância terá seu próprio diretório em `/opt/` e seu próprio serviço no systemd.

> **Atenção:** instâncias diferentes rodando na mesma porta causarão conflito. Ajuste a porta no arquivo `conf/server.xml` de cada instância antes de iniciar.

## Gerenciando o serviço

```bash
# Status
systemctl status tomcat9

# Iniciar
systemctl start tomcat9

# Parar
systemctl stop tomcat9

# Reiniciar
systemctl restart tomcat9

# Logs
tail -f /opt/tomcat9/logs/catalina.out
```

## Configurações JVM padrão

| Parâmetro | Valor |
|---|---|
| Heap inicial (`-Xms`) | 4096 MB |
| Heap máximo (`-Xmx`) | 7168 MB |
| Metaspace inicial | 256 MB |
| Metaspace máximo | 512 MB |
| Encoding | ISO-8859-1 |
| Locale | pt_BR |

Para ajustar, edite o `CATALINA_OPTS` no arquivo de serviço em `/etc/systemd/system/<nome>.service` e execute `systemctl daemon-reload`.
-e 
---

## Autor

**Matheus Miguel Corteletti Salles Ribeiro**
