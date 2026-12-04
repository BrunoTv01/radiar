# Radiar — Gestão do Espectro

Aplicação web para estudos de radiodifusão e gestão do espectro: Início (portal), Banco de dados (catálogo de antenas), Rede (objetos FM/TV/AM com análises), Mapa (contornos e medições), Licenciamento, Planejamento, Frequências e Cobrança.

## Instalação (uma linha)

Em um servidor Linux com acesso à internet:

```bash
curl -fsSL https://raw.githubusercontent.com/BrunoTv01/radiar/main/install.sh | sudo bash
```

Abra `http://IP-DO-SERVIDOR:8080`.

O instalador instala o Docker se não houver, baixa este repositório para `/opt/radiar`, constrói a imagem e sobe o contêiner com reinício automático.

Outra porta:

```bash
curl -fsSL https://raw.githubusercontent.com/BrunoTv01/radiar/main/install.sh | sudo RADIAR_PORTA=80 bash
```

**Atualizar:** rode o mesmo comando de novo.
**Remover:** `cd /opt/radiar && sudo docker compose down`

## Instalação manual

```bash
git clone https://github.com/BrunoTv01/radiar.git
cd radiar
docker compose up -d --build
```

## Comandos úteis

| Ação | Comando |
|---|---|
| Status | `docker ps --filter name=radiar` |
| Logs | `docker logs -f radiar` |
| Saúde | `curl http://localhost:8080/saude` |
| Parar / iniciar | `docker stop radiar` / `docker start radiar` |

## Dados

Nesta versão os dados ficam no navegador de cada usuário (armazenamento local). Para levar os dados para outro computador: **Início → Meus Arquivos → Gerar cópia de segurança / Restaurar**.

## Observações técnicas

- Os cálculos de cobertura usam um modelo simplificado (espaço livre + atenuação além do horizonte, sem relevo): servem para triagem, não para laudo.
- O catálogo de antenas traz modelos genéricos gerados por parâmetros; cadastre as antenas reais em **Banco de dados → Criar Antena**.
- Funciona sem internet depois de instalado.

## Firewall

```bash
sudo ufw allow 8080/tcp
# ou
sudo firewall-cmd --add-port=8080/tcp --permanent && sudo firewall-cmd --reload
```
