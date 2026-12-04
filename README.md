# Radiar — Gestão do Espectro

Aplicação web para estudos de radiodifusão e gestão do espectro: Início (portal), Banco de dados (catálogo de antenas), Rede (objetos FM/TV/AM com análises), Mapa (contornos e medições), Licenciamento, Planejamento, Frequências e Cobrança.

## Instalação (uma linha)

Em um servidor Linux com acesso à internet:

```bash
curl -fsSL https://raw.githubusercontent.com/BrunoTv01/radiar/main/install.sh | sudo bash
```

Abra `http://IP-DO-SERVIDOR:8080`.

Essa linha faz tudo sozinha:

1. instala `curl` e `tar` se faltarem;
2. **instala o Docker** se o servidor não tiver (instalador oficial `get.docker.com`, com plano B pelo pacote da distribuição) e o deixa iniciando com o sistema;
3. instala o plugin `docker compose`;
4. baixa este repositório para `/opt/radiar`, constrói a imagem e sobe o contêiner com reinício automático;
5. testa se está respondendo e mostra o endereço de acesso.

Funciona em Ubuntu, Debian, Rocky, Alma, CentOS, Fedora, openSUSE e Alpine.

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

## Relevo e funções de engenharia

As funções que usam relevo (Atualizar elevação, Calcular HMNT por radial, Perfil do Terreno / Deygout) baixam a base **SRTM (~150 m)** das *AWS Terrain Tiles* (`s3.amazonaws.com/elevation-tiles-prod`) diretamente no navegador de quem usa. Por isso o computador do usuário precisa de acesso à internet para essas funções; o resto funciona offline.

Também disponíveis no menu Rede: Mapear Interferência, Downlink (dBu/dBm), Uplink (dBm), Analisar Instalação (coubicação e intermodulação), Importar Plano Básico (com mapeamento de colunas), distância da Fronteira, Limitar Contorno Protegido, Criar Contorno da Cobertura e exportação de contornos e predições em **Shapefile** (.zip com .shp/.shx/.dbf/.prj).

Os itens ITU‑R P.1546, P.1812 e Longley‑Rice abrem a escolha do modelo de propagação: simplificado (espaço livre + horizonte) ou Okumura‑Hata/COST‑231. Os algoritmos oficiais dessas recomendações não estão implementados.

## Mapa

- **Fundo:** OpenStreetMap, OpenTopoMap, satélite (Esri) ou só grade, em *Opções de Visualização* (com cor, formato, tamanho e rótulo por tipo de objeto).
- **Predições:** cada mapa de Downlink/Uplink/Interferência fica salvo (Predição atual, Renomear, Enviar para outra rede, Arquivar, Eliminar).
- **Opções Vetoriais:** carregue Shapefile (.shp ou .zip), KML/KMZ ou GeoJSON em graus (WGS84/SIRGAS 2000).
- **Buscar Imagens WMS:** sobreponha qualquer serviço WMS que aceite EPSG:3857.
- **Imprimir Mapa:** gera uma página A4 paisagem (PNG ou imprimir/salvar em PDF pelo navegador).
- **3D:** relevo SRTM em perspectiva, colorido pela predição atual.

Mapas de fundo, WMS e relevo vêm da internet direto para o navegador de quem usa.

## Firewall

```bash
sudo ufw allow 8080/tcp
# ou
sudo firewall-cmd --add-port=8080/tcp --permanent && sudo firewall-cmd --reload
```
